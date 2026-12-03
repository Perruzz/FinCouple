plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
    // Applicato sotto, solo se è presente google-services.json.
    id("com.google.gms.google-services") apply false
}

// Firebase (Auth, Firestore, Storage) usa android/app/google-services.json del
// progetto personale. Il file è escluso da Git: senza di esso l'app compila
// comunque e funziona in modalità Demo/Locale (vedi README).
if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
} else {
    logger.warn(
        "FinCouple: android/app/google-services.json non trovato, " +
            "build senza Firebase (solo modalità Demo/Locale).",
    )
}

android {
    namespace = "com.fincouple.app"
    // flutter_local_notifications 23 richiede compileSdk 37.
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // Desugaring richiesto dalle notifiche programmate (java.time su API < 26).
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Deve coincidere con il package registrato in Firebase (google-services.json).
        applicationId = "com.fincouple.app"
        // API 24 (Android 7.0): minimo richiesto da local_auth e dalle notifiche.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // App per uso privato (sideload): l'APK release è firmato con la chiave
            // di debug così `flutter build apk --release` funziona subito.
            // Per una firma dedicata vedi la sezione "Firma APK" del README.
            signingConfig = signingConfigs.getByName("debug")
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
        }
    }
}

kotlin {
    compilerOptions {
        jvmTarget = org.jetbrains.kotlin.gradle.dsl.JvmTarget.JVM_17
    }
}

flutter {
    source = "../.."
}

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}
