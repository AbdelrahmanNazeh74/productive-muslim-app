import java.util.Properties

plugins {
    id("com.android.application")
    id("kotlin-android")
    id("dev.flutter.flutter-gradle-plugin")
    id("com.google.gms.google-services") apply false
    id("com.google.firebase.crashlytics") apply false
}

// google-services.json is not in source control, so a fresh clone must build
// without it. Firebase itself is configured from lib/firebase_options.dart.
if (file("google-services.json").exists()) {
    apply(plugin = "com.google.gms.google-services")
    apply(plugin = "com.google.firebase.crashlytics")
}

// ── Load android/key.properties (never committed to source control) ───────────
// Create this file before running a release build. See docs/ANDROID_SIGNING.md.
val keyPropertiesFile = rootProject.file("key.properties")
val keyProperties = Properties().apply {
    if (keyPropertiesFile.exists()) {
        load(keyPropertiesFile.inputStream())
    }
}

android {
    namespace = "com.productivemuslim.app"
    compileSdk = 36
    ndkVersion = flutter.ndkVersion

    compileOptions {
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    signingConfigs {
        create("release") {
            val storeFilePath = keyProperties.getProperty("storeFile")
            if (storeFilePath != null) {
                storeFile = file(storeFilePath)
            }
            storePassword = keyProperties.getProperty("storePassword")
                ?: System.getenv("KEYSTORE_PASSWORD") ?: ""
            keyAlias = keyProperties.getProperty("keyAlias")
                ?: System.getenv("KEY_ALIAS") ?: "productive_muslim"
            keyPassword = keyProperties.getProperty("keyPassword")
                ?: System.getenv("KEY_PASSWORD") ?: ""
        }
    }

    defaultConfig {
        applicationId = "com.productivemuslim.app"
        minSdk = flutter.minSdkVersion
        targetSdk = 36
        // ── Google Sign-In / Firebase ─────────────────────────────────────────
        // After adding google-services.json, register your SHA-1 fingerprint in
        // the Firebase Console (Project Settings → Your Android App → Add SHA-1).
        // To get the debug SHA-1:
        //   keytool -list -v -keystore ~/.android/debug.keystore -alias androiddebugkey \
        //           -storepass android -keypass android
        // For release SHA-1, use your production keystore instead.
        // No code change needed here — Firebase reads SHA-1 from the console, not gradle.
        versionCode = flutter.versionCode
        versionName = flutter.versionName

        // What google-services.json would add, for builds without it. Firebase
        // needs these to start before Flutter does, as when a message arrives
        // while the app is closed. They are the public ids that
        // lib/firebase_options.dart also holds.
        if (!file("google-services.json").exists()) {
            mapOf(
                "google_app_id" to "1:533062204398:android:2a465e0e8e1f90e1d06cff",
                "google_api_key" to "AIzaSyAzlunofNVcR4HB63EWZlLp3COczdj4OA0",
                "gcm_defaultSenderId" to "533062204398",
                "project_id" to "productive-muslim-app",
                "google_storage_bucket" to "productive-muslim-app.firebasestorage.app",
                // Crashlytics refuses to start without an id from its plugin,
                // and takes the rest of Firebase down with it.
                "com.google.firebase.crashlytics.mapping_file_id" to
                    "00000000000000000000000000000000",
            ).forEach { (name, value) -> resValue("string", name, value) }
        }
    }

    buildFeatures {
        resValues = true
    }

    buildTypes {
        debug {
            // applicationIdSuffix removed: google-services.json only registers
            // com.productivemuslim.app; adding a suffix breaks processGoogleServices.
            // Register com.productivemuslim.app.debug in Firebase Console to restore it.
            versionNameSuffix = "-debug"
        }
        release {
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro",
            )
            // Without the owner's key the build still works, signed for
            // testing only. The Play Store refuses such a build.
            signingConfig = signingConfigs.getByName(
                if (keyPropertiesFile.exists() ||
                    System.getenv("KEYSTORE_PASSWORD") != null
                ) "release" else "debug"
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
    implementation(platform("com.google.firebase:firebase-bom:33.5.1"))
    implementation("com.google.firebase:firebase-crashlytics")
}
