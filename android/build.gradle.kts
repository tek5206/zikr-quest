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
    // hedefini (1.8) bırakıyor; bu da Android Gradle Plugin'in o modül
    // için kullandığı Java hedefinden (varsayılan: 11) farklı olduğundan
    // "Inconsistent JVM Target Compatibility" hatasına yol açıyor.
    //
    // ÖNEMLİ: burada Java tarafına DOKUNMUYORUZ — JavaCompile görevinin
    // sourceCompatibility/targetCompatibility'sini elle "17" gibi bir
    // değere zorlamak denendi ama AGP'nin o görev için özel olarak
    // kurduğu Android bootclasspath'ini (android.jar) bozdu ve "package
    // android.app does not exist" gibi bambaşka bir hataya yol açtı.
    // Bunun yerine sadece Kotlin tarafını, AGP'nin zaten kullandığı Java
    // hedefiyle (11) eşleştiriyoruz — Java'nın kendi varsayılan/doğru
    // yapılandırmasına hiç dokunmadan.
    //
    // NOT: bu, aşağıdaki evaluationDependsOn(":app") satırından ÖNCE
    // kaydedilmeli — o satır çağrıldığı an ":app" projesini hemen
    // (senkron olarak) değerlendirip tamamlıyor, bu yüzden afterEvaluate
    // kaydı ondan sonra gelirse ":app" için "already evaluated" hatası
    // alınıyor.
    //
    // İKİ KATMANLI afterEvaluate (kasıtlı): dıştaki afterEvaluate bu
    // noktada (root script çalışırken) kuyruğa ilk giren oluyor, ama
    // Kotlin eklentisinin KENDİ afterEvaluate'i alt projenin build.gradle'ı
    // çalışırken daha SONRA kuyruğa giriyor — yani o bizden sonra çalışıp
    // jvmTarget'ı tekrar 1.8'e döndürüyor. İçteki afterEvaluate çağrısı,
    // dıştaki çalışırken kuyruğun SONUNA yeni bir eylem ekliyor; Gradle bu
    // kuyruğu boşalana kadar işlemeye devam ettiğinden, içteki kod garanti
    // şekilde en son çalışıp bizim 11 değerimizi kalıcı kılıyor.
    // :app kendi build.gradle.kts'inde Java ve Kotlin'i tutarlı şekilde
    // zaten 17'ye ayarlıyor (sourceCompatibility/targetCompatibility ve
    // kotlin.compilerOptions.jvmTarget) — burada onu 11'e zorlarsak bu
    // sefer :app için Java=17/Kotlin=11 uyuşmazlığı yaratırız. Bu yüzden
    // bu düzeltme yalnızca diğer alt-projelere (üçüncü parti eklentilere)
    // uygulanıyor.
    if (path != ":app") {
        afterEvaluate {
            afterEvaluate {
                tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
                    compilerOptions.jvmTarget.set(org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_11)
                }
            }
        }
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
