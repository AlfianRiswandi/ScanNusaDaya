plugins {
    id("com.android.application")
    id("kotlin-android")
    id("com.google.gms.google-services")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.scannusadaya"
    compileSdk = 35 // ganti sesuai flutter.compileSdkVersion jika perlu
    ndkVersion = "27.0.12077973"

    defaultConfig {
        applicationId = "com.example.scannusadaya"
        minSdk = 23
        targetSdk = 35 // ganti sesuai flutter.targetSdkVersion
        versionCode = 1 // ganti sesuai flutter.versionCode
        versionName = "1.0" // ganti sesuai flutter.versionName
        multiDexEnabled = true
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
        isCoreLibraryDesugaringEnabled = true  // <--- Kotlin DSL
    }

    kotlinOptions {
        jvmTarget = "11"
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("debug")
        }
    }
}

dependencies {
    implementation(platform("com.google.firebase:firebase-bom:34.0.0"))
    implementation("com.google.firebase:firebase-analytics")
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.0.3") // <--- Kotlin DSL
}

flutter {
    source = "../.."
}
