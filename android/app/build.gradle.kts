plugins {
    id("com.android.application")
    // START: FlutterFire Configuration
    id("com.google.gms.google-services")
    // END: FlutterFire Configuration
    id("org.jetbrains.kotlin.android")
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.hrms.nexwage"
    compileSdk = 36

    defaultConfig {
        applicationId = "com.hrms.nexwage"
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        versionCode = 6
        versionName = "1.0.6"
    }

    signingConfigs {
        create("release") {
            storeFile = file("nexWage.jks")
            storePassword = "nex123"
            keyAlias = "nexWage"
            keyPassword = "nex123"
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
          //  signingConfig = signingConfigs.getByName("debug")
            isMinifyEnabled = true
            isShrinkResources = true
            multiDexEnabled = true
            proguardFiles(
                getDefaultProguardFile("proguard-android.txt"),
                "proguard-rules.pro"
            )
        }
    }

    compileOptions {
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
    // If Gradle asks for a newer 2.x version during build, update 2.1.4 to that version
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}