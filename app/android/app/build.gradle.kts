import java.util.Properties

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

// Release signing (docs/05 §9): the keystore never enters the repo. Locally
// it comes from android/key.properties (gitignored), in CI from secrets via
// environment variables. Without either, release builds use the debug key,
// which is fine for testing but cannot be uploaded to Play.
val keyProps = Properties().apply {
    val f = rootProject.file("key.properties")
    if (f.exists()) f.inputStream().use { load(it) }
}
fun signing(name: String, env: String): String? =
    keyProps.getProperty(name) ?: System.getenv(env)
val releaseStore = signing("storeFile", "HIT10_KEYSTORE")

// AdMob app id (docs/05 T-26, T-28): Google's test id unless the release
// build passes the real one.
val admobAppId = System.getenv("ADMOB_APP_ID")
    ?: (project.findProperty("ADMOB_APP_ID") as String?)
    ?: "ca-app-pub-3940256099942544~3347511713"

// Play Games project id for the cloud save (docs/05 T-35): empty unless
// the release build passes it; the game then never calls Play Games.
val playGamesAppId = System.getenv("PLAY_GAMES_APP_ID")
    ?: (project.findProperty("PLAY_GAMES_APP_ID") as String?)
    ?: ""

// The Firebase project (docs/05 T-32) also as the string resources that
// google-services.json would make. Firebase Analytics starts on Android
// before Dart runs and reads `google_app_id` then: without it, it logs
// "Missing google_app_id. Firebase Analytics disabled" and sends nothing
// for the whole run, whatever the player agreed to (Crashlytics, which
// reads the options later, did work). With the resources Android starts
// Firebase itself; the Dart side passes the same values and reuses that
// app. Only builds that pass the project get them, so test APKs still
// send nothing.
fun firebase(name: String): String =
    System.getenv(name) ?: (project.findProperty(name) as String?) ?: ""
val firebaseResources = if (firebase("FIREBASE_APP_ID").isEmpty()) emptyMap() else mapOf(
    "google_app_id" to firebase("FIREBASE_APP_ID"),
    "google_api_key" to firebase("FIREBASE_API_KEY"),
    "project_id" to firebase("FIREBASE_PROJECT_ID"),
    "gcm_defaultSenderId" to firebase("FIREBASE_SENDER_ID"),
)

android {
    namespace = "io.github.dombearx.hit10"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        // flutter_local_notifications needs library desugaring.
        isCoreLibraryDesugaringEnabled = true
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // Fixed forever after the first release (docs/05 §9).
        applicationId = "io.github.dombearx.hit10"
        minSdk = flutter.minSdkVersion
        targetSdk = flutter.targetSdkVersion
        // Uses the version code from pubspec.yaml. When using split APKs, 1000 * ABI_VERSION
        // is added automatically by Flutter. (https://developer.android.com/studio/build/configure-apk-splits#configure-APK-versions)
        // You can force using the value of versionCode by specifying the `-P force-version-code-ignoring-abi=true`
        // flag during build.
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        manifestPlaceholders["admobAppId"] = admobAppId
        // A string resource, not a placeholder: a number in a manifest
        // meta-data value would be read as an integer.
        resValue("string", "play_games_app_id", playGamesAppId)
        firebaseResources.forEach { (name, value) -> resValue("string", name, value) }
    }

    buildFeatures {
        resValues = true
    }

    signingConfigs {
        if (releaseStore != null) {
            create("release") {
                storeFile = file(releaseStore)
                storePassword = signing("storePassword", "HIT10_KEYSTORE_PASSWORD")
                keyAlias = signing("keyAlias", "HIT10_KEY_ALIAS")
                keyPassword = signing("keyPassword", "HIT10_KEY_PASSWORD")
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.findByName("release")
                ?: signingConfigs.getByName("debug")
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
