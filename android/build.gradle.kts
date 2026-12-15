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

    // Bazı eski eklentiler (ör. vibration) kendi compileSdk'lerini düşük bir
    // sürüme (33) sabitliyor, ama bağımlılıkları (androidx.fragment,
    // androidx.window vb.) en az 34 istiyor — bu da "requires ... to
    // compile against version 34 or later" hatasına yol açıyor. Her
    // alt-projenin compileSdk'sini, :app'in zaten kullandığı güncel
    // sürüme (36) zorluyoruz.
    //
    // plugins.withId ile ANINDA uygulamak işe yaramadı: eklentiler kendi
    // build.gradle'larında compileSdk'yi (ör. 33) bizim atamamızdan SONRA,
    // kendi android {} bloğu içinde tekrar elle yazıyor — bu yüzden bizim
    // değerimiz o eklentinin kendi script'i tamamlanmadan önce ezilip
    // gidiyordu. afterEvaluate, eklentinin kendi android {}
    // bloğu (ve içindeki sabit compileSdk ataması) tamamen çalışıp
    // bittikten SONRA tetiklendiğinden burada tek seviye afterEvaluate
    // yeterli — JVM-target düzeltmesindeki gibi başka bir eklentinin
    // KENDİ afterEvaluate'iyle yarışmıyoruz, çünkü compileSdk bir daha
    // geç bir afterEvaluate'te değiştirilmiyor.
    if (path != ":app") {
        plugins.withId("com.android.library") {
            afterEvaluate {
                extensions.configure(com.android.build.api.dsl.LibraryExtension::class.java) {
                    compileSdk = 36
                }
            }
        }
        plugins.withId("com.android.application") {
            afterEvaluate {
                extensions.configure(com.android.build.api.dsl.ApplicationExtension::class.java) {
                    compileSdk = 36
                }
            }
        }
    }

    // Bazı eski eklentiler kendi Kotlin derleme hedefini (1.8) bırakıyor;
    // bu da Android Gradle Plugin'in o modül için kullandığı Java
    // hedefinden farklı olduğundan "Inconsistent JVM Target Compatibility"
    // hatasına yol açıyor. Ayrıca bu Java hedefi eklentiden eklentiye
    // DEĞİŞKEN (ör. flutter_timezone 11, audioplayers_android 17
    // kullanıyor) — bu yüzden sabit bir sayı zorlamak yerine, her alt
    // projenin KENDİ gerçek Java hedefini (zaten doğru kurulmuş olan,
    // AGP'nin Android bootclasspath'iyle uyumlu hali) okuyup Kotlin'i
    // ona eşitliyoruz. Java tarafına hiç dokunmuyoruz — elle "17" gibi
    // bir değere zorlamak denendi ama AGP'nin android.jar bootclasspath
    // bağlantısını bozup "package android.app does not exist" gibi
    // bambaşka bir hataya yol açmıştı.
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
    // şekilde en son çalışıp bizim değerimizi kalıcı kılıyor.
    // :app kendi build.gradle.kts'inde Java ve Kotlin'i zaten tutarlı
    // şekilde (17/17) ayarlıyor, bu yüzden ona dokunmuyoruz.
    if (path != ":app") {
        afterEvaluate {
            afterEvaluate {
                val javaTarget = tasks.withType<JavaCompile>().firstOrNull()?.targetCompatibility
                if (javaTarget != null) {
                    tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
                        compilerOptions.jvmTarget.set(
                            org.jetbrains.kotlin.gradle.dsl.JvmTarget.fromTarget(javaTarget)
                        )
                    }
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
