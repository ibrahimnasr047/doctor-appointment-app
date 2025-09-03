plugins {
    id("com.android.application")
    id("org.jetbrains.kotlin.android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.project"

    // Use Flutter’s values where provided
    compileSdk = flutter.compileSdkVersion

    // Force the higher NDK required by plugins
    ndkVersion = "27.0.12077973"

    defaultConfig {
        applicationId = "com.example.project"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // replace with your real signing when ready
            signingConfig = signingConfigs.getByName("debug")
        }
    }

    compileOptions {
        // Kotlin DSL syntax
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = "17"
    }
}

flutter {
    source = "../.."
}

dependencies {
    // add your other libs if any
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.4")
}
