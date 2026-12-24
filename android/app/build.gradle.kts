import java.net.URI
import java.util.Base64

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

android {
    namespace = "com.julnow.julnow_mobile"
    compileSdk = flutter.compileSdkVersion
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    defaultConfig {
        // TODO: Specify your own unique Application ID (https://developer.android.com/studio/build/application-id.html).
        applicationId = "com.julnow.julnow_mobile"
        // You can update the following values to match your application needs.
        // For more information, see: https://flutter.dev/to/review-gradle-config.
        minSdk = flutter.minSdkVersion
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

// Host of API_URL when it is http:// to a 192.168.x.x or 10.x.x.x address, else null
fun privateHttpHost(): String? {
    // Flutter passes every --dart-define here, base64 and comma separated
    val apiUrl = (findProperty("dart-defines") as String?).orEmpty()
        .split(",")
        .map { String(Base64.getDecoder().decode(it)) }
        .lastOrNull { it.startsWith("API_URL=") }
        ?.removePrefix("API_URL=") ?: return null
    val uri = runCatching { URI(apiUrl) }.getOrNull() ?: return null
    val host = uri.host ?: return null
    if (uri.scheme != "http" || !Regex("""(192\.168|10\.\d{1,3})\.\d{1,3}\.\d{1,3}""").matches(host)) return null
    return host.takeIf { ip -> ip.split(".").all { it.toInt() <= 255 } }
}

// Writes res/xml/network_security_config.xml for release builds
abstract class NetworkConfigTask : DefaultTask() {
    @get:Input
    @get:Optional
    abstract val httpHost: Property<String>

    @get:OutputDirectory
    abstract val outputDir: DirectoryProperty

    @TaskAction
    fun write() {
        val allowed = httpHost.orNull?.let {
            """
    <domain-config cleartextTrafficPermitted="true">
        <domain includeSubdomains="false">$it</domain>
    </domain-config>"""
        }.orEmpty()
        val file = outputDir.file("xml/network_security_config.xml").get().asFile
        file.parentFile.mkdirs()
        file.writeText(
            """<?xml version="1.0" encoding="utf-8"?>
<network-security-config>
    <base-config cleartextTrafficPermitted="false" />$allowed
</network-security-config>
""",
        )
    }
}

androidComponents {
    onVariants(selector().withBuildType("release")) { variant ->
        val task = tasks.register<NetworkConfigTask>("${variant.name}NetworkConfig") {
            httpHost.set(privateHttpHost())
        }
        variant.sources.res?.addGeneratedSourceDirectory(task, NetworkConfigTask::outputDir)
    }
}

flutter {
    source = "../.."
}
