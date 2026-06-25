plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.example.unity_mobile_app"
    compileSdk = flutter.compileSdkVersion
    // Unity 6000.3 LTS (the default Android implementation of flutter_embed_unity) requires
    // NDK r27c or higher - see https://docs.unity3d.com/6000.1/Documentation/Manual/android-supported-dependency-versions.html
    ndkVersion = "27.0.12077973"

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.example.unity_mobile_app"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        // Unity 6000.3 LTS requires minSdk 25+ - see the flutter_embed_unity README.
        minSdk = 25
        targetSdk = flutter.targetSdkVersion
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    buildTypes {
        release {
            // TODO: Add your own signing config for the release build.
            // Signing with the debug keys for now, so `flutter run --release` works.
            signingConfig = signingConfigs.getByName("debug")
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

// --- Unity export wiring (see mobile_app/README.md "Linking a Unity export" section) ---
// Once you have exported a Unity project into android/unityLibrary, uncomment the
// dependency below (and the corresponding `include(":unityLibrary")` in settings.gradle.kts
// and the `flatDir` repository in the top level build.gradle.kts) to link it into this app.
// dependencies {
//     implementation(project(":unityLibrary"))
// }
