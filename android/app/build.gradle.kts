import java.io.File

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Play Store upload signing: enabled only when all four values are provided through the
// environment (e.g. GitHub Actions secrets) and the keystore file actually exists.
// Otherwise release builds keep using the debug keystore so local/CI test builds work
// without any secrets.
val releaseKeystorePath = System.getenv("ANDROID_KEYSTORE_PATH").orEmpty().trim()
val releaseStorePassword = System.getenv("ANDROID_STORE_PASSWORD").orEmpty().trim()
val releaseKeyAlias = System.getenv("ANDROID_KEY_ALIAS").orEmpty().trim()
val releaseKeyPassword = System.getenv("ANDROID_KEY_PASSWORD").orEmpty().trim()
val releaseKeystoreFile: File? = releaseKeystorePath.takeIf { it.isNotEmpty() }?.let { file(it) }
val hasReleaseSigning = releaseKeystoreFile != null &&
    releaseKeystoreFile.exists() &&
    releaseStorePassword.isNotEmpty() &&
    releaseKeyAlias.isNotEmpty() &&
    releaseKeyPassword.isNotEmpty()

android {
    namespace = "com.tyu262.ring30"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.tyu262.ring30"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
    }

    signingConfigs {
        if (hasReleaseSigning) {
            create("release") {
                storeFile = releaseKeystoreFile
                storePassword = releaseStorePassword
                keyAlias = releaseKeyAlias
                keyPassword = releaseKeyPassword
            }
        }
    }

    buildTypes {
        release {
            // Real Play Store upload keystore when configured via env vars and the
            // keystore exists; otherwise the debug keystore so `flutter run --release`
            // and CI test builds keep working without secrets.
            signingConfig = signingConfigs.getByName(if (hasReleaseSigning) "release" else "debug")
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
