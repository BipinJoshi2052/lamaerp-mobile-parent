plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Notifications need android/app/google-services.json, which isn't in git: see FinalLamaErp's
// documentation/mobile-parent-app/push-notifications-setup.md. Without the file the app still builds
// and runs, with no notifications.
val firebaseFile = file("google-services.json")
if (firebaseFile.exists()) {
    apply(plugin = "com.google.gms.google-services")
    // The plugin stops the build when the file doesn't list the app being built. An app that hasn't
    // been added in Firebase yet is built without notifications instead.
    val listed = firebaseFile.readText()
    val apps = mapOf(
        "Parent" to "np.com.softwaresharktech.lamaerp_mobile_parent",
        "Staff" to "np.com.softwaresharktech.lamaerp_staff",
    )
    for ((flavor, id) in apps) {
        if ("\"$id\"" in listed) continue
        logger.warn("google-services.json doesn't list $id: this app is built without notifications.")
        tasks.matching { it.name.startsWith("process$flavor") && it.name.endsWith("GoogleServices") }
            .configureEach { enabled = false }
    }
}

android {
    namespace = "np.com.softwaresharktech.lamaerp_mobile_parent"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
        // flutter_local_notifications (used by push_service.dart for local/foreground
        // notifications) requires this on Android.
        isCoreLibraryDesugaringEnabled = true
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "np.com.softwaresharktech.lamaerp_mobile_parent"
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

    // Two apps from one project. "parent" is the school's own app for parents and students. "staff" is
    // LamaERP Staff (lib/main_staff.dart); its name, icon and permissions are in src/staff.
    flavorDimensions += "app"
    productFlavors {
        create("parent") {
            dimension = "app"
        }
        create("staff") {
            dimension = "app"
            applicationId = "np.com.softwaresharktech.lamaerp_staff"
        }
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

dependencies {
    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")
}

flutter {
    source = "../.."
}
