plugins {
    id("com.android.application")
    id("kotlin-android")
    // Plugin Flutter harus diterapkan terakhir
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.barang"
    compileSdk = 36 // Sesuaikan dengan SDK terbaru

    ndkVersion = "27.0.12077973" // Opsional, jika pakai NDK

    defaultConfig {
        applicationId = "com.example.barang"
        minSdk = flutter.minSdkVersion // Minimum Flutter support
        targetSdk = 34
        versionCode = 1
        versionName = "1.0"
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_11
        targetCompatibility = JavaVersion.VERSION_11
    }

    kotlinOptions {
        jvmTarget = "11"
    }

    buildTypes {
        release {
            // Untuk Flutter awal, matikan shrinking agar tidak error
            isMinifyEnabled = false
            isShrinkResources = false
            // Jika ingin release sebenarnya, bisa aktifkan dan tambahkan ProGuard file:
            // proguardFiles(
            //     getDefaultProguardFile("proguard-android-optimize.txt"),
            //     "proguard-rules.pro"
            // )
        }
        debug {
            isMinifyEnabled = false
            isShrinkResources = false
        }
    }
}

flutter {
    // Pastikan path ini menuju folder Flutter project
    source = "../.."
}
