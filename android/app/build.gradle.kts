plugins {
    id("com.android.application")
    id("kotlin-android")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.siopay"
    compileSdk = 36
    ndkVersion = "29.0.13599879"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    kotlinOptions {
        jvmTarget = JavaVersion.VERSION_17.toString()
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.siopay"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = 23
        targetSdk = 36
        versionCode = flutter.versionCode
        versionName = flutter.versionName

    }

      signingConfigs {
        create("release") {
            storeFile = file("upload-keystore.jks")
            storePassword = "123456"
            keyAlias = "siopayApp"
            keyPassword = "123456"
        }
    }

    buildTypes {
        getByName("release") {
            signingConfig = signingConfigs.getByName("release")
            isMinifyEnabled = false
            isShrinkResources = false
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }

    // signingConfigs {
    //     // release {
    //     //     keyAlias keystoreProperties['keyAlias']
    //     //     keyPassword keystoreProperties['keyPassword']
    //     //     storeFile keystoreProperties['storeFile'] ? file(keystoreProperties['storeFile']) : null
    //     //     storePassword keystoreProperties['storePassword']
    //     // }
    // }

    // buildTypes {
    //     release {
            
    //         signingConfig signingConfigs.debug
    //         // minifyEnabled false
    //         // shrinkResources false
    //         // proguardFiles getDefaultProguardFile('proguard-android.txt'), 'proguard-rules.pro'
    //         // ndk {
    //         //     abiFilters "arm64-v8a", "armeabi-v7a"
    //         // } 
    //     }
    // }
}

flutter {
    source = "../.."
}
