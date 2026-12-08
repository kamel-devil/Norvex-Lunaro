// settings.gradle

// Configure Flutter SDK and plugins
pluginManagement {
    val flutterSdkPath = run {
        val properties = java.util.Properties()
        file("local.properties").inputStream().use { properties.load(it) }
        val flutterSdkPath = properties.getProperty("flutter.sdk")
        require(flutterSdkPath != null) { "flutter.sdk not set in local.properties" }
        flutterSdkPath
    }


    includeBuild("$flutterSdkPath/packages/flutter_tools/gradle")

    repositories {
        google()
        mavenCentral()
        gradlePluginPortal()
    }
}

plugins {
    id("dev.flutter.flutter-plugin-loader") version "1.0.0"
    id("com.android.application") version "9.3.1" apply false
    id("org.jetbrains.kotlin.android") version "2.4.20" apply false
    id("com.google.gms.google-services") version "4.4.1" apply false
}

include(":app")

// Apply compatibility fixes to local copies of the affected Android plugins.
fun patchAndroidPlugin(name: String, original: String, replacement: String) {
    val plugin = findProject(":$name") ?: return
    val originalDirectory = plugin.projectDir
    val originalScript = originalDirectory.resolve("build.gradle")
    if (!originalScript.isFile) return

    val script = originalScript.readText()
    if (original !in script) return

    val patchedDirectory = settingsDir.resolve(
        ".gradle/patched-plugins/${originalDirectory.parentFile.name}",
    )
    originalDirectory.copyRecursively(patchedDirectory, overwrite = true)
    patchedDirectory.resolve("build.gradle").writeText(script.replace(original, replacement))
    plugin.projectDir = patchedDirectory
}

patchAndroidPlugin(
    "flutter_inappwebview_android",
    "getDefaultProguardFile('proguard-android.txt')",
    "getDefaultProguardFile('proguard-android-optimize.txt')",
)
patchAndroidPlugin("flutter_keyboard_visibility", "compileSdkVersion 31", "compileSdkVersion 36")
