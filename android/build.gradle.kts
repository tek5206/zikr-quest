allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)

    // Bazı eski eklentiler (ör. flutter_timezone) kendi Kotlin derleme
    // hedefini (1.8) güncel Android Gradle Plugin'in beklediği Java
    // hedefinden (11/17) farklı bırakıyor; bu da "Inconsistent JVM Target
    // Compatibility" hatasına yol açıyor. Her alt-projenin Java ve Kotlin
    // derleme görevlerini aynı (17) hedefe zorlayarak bunu önlüyoruz —
    // uygulamamızın kendi app/build.gradle.kts'indeki JVM_17 ayarıyla
    // tutarlı. afterEvaluate içinde yapılıyor ki Android Gradle Plugin'in
    // kendi compileOptions ayarını uyguladığı andan SONRA çalışıp onu
    // geçersiz kılsın (aksi halde AGP bizim ayarımızı üzerine yazıyor).
    // NOT: bu, aşağıdaki evaluationDependsOn(":app") satırından ÖNCE
    // kaydedilmeli — o satır çağrıldığı an ":app" projesini hemen
    // (senkron olarak) değerlendirip tamamlıyor, bu yüzden afterEvaluate
    // kaydı ondan sonra gelirse ":app" için "already evaluated" hatası
    // alınıyor.
    afterEvaluate {
        tasks.withType<JavaCompile>().configureEach {
            sourceCompatibility = "17"
            targetCompatibility = "17"
        }
        tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
            compilerOptions.jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17)
        }
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
