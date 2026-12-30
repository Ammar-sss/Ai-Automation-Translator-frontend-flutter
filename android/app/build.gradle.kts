import java.util.Properties
import java.io.FileInputStream

plugins {
    id("com.android.application")
    // The Flutter Gradle Plugin must be applied after the Android and Kotlin Gradle plugins.
    id("dev.flutter.flutter-gradle-plugin")
}

val keystoreProperties = Properties()
val keystorePropertiesFile = rootProject.file("key.properties")
if (keystorePropertiesFile.exists()) {
    keystoreProperties.load(FileInputStream(keystorePropertiesFile))
}

android {
    namespace = "com.smarttranslator.app"
    compileSdk = 37
    ndkVersion = flutter.ndkVersion

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }

    buildFeatures {
        resValues = true
    }

    defaultConfig {
        applicationId = "com.smarttranslator.app"
        minSdk = flutter.minSdkVersion
        targetSdk = 37
        versionCode = flutter.versionCode
        versionName = flutter.versionName
        resValue("string", "app_name", "Smart Translator")
        missingDimensionStrategy("default", "dev")
    }

    flavorDimensions += "default"

    productFlavors {
        create("dev") {
            dimension = "default"
            applicationIdSuffix = ".dev"
            resValue("string", "app_name", "Smart Translator Dev")
        }
        create("staging") {
            dimension = "default"
            applicationIdSuffix = ".staging"
            resValue("string", "app_name", "Smart Translator Staging")
        }
        create("prod") {
            dimension = "default"
            resValue("string", "app_name", "Smart Translator")
        }
    }

    signingConfigs {
        create("release") {
            val keyAliasVal = (keystoreProperties["keyAlias"] as String?) ?: System.getenv("KEY_ALIAS")
            val keyPasswordVal = (keystoreProperties["keyPassword"] as String?) ?: System.getenv("KEY_PASSWORD")
            val storeFileVal = (keystoreProperties["storeFile"] as String?) ?: System.getenv("KEYSTORE_PATH")
            val storePasswordVal = (keystoreProperties["storePassword"] as String?) ?: System.getenv("KEYSTORE_PASSWORD")

            if (!storeFileVal.isNullOrEmpty() && file(storeFileVal).exists()) {
                keyAlias = keyAliasVal
                keyPassword = keyPasswordVal
                storeFile = file(storeFileVal)
                storePassword = storePasswordVal
            }
        }
    }

    buildTypes {
        release {
            signingConfig = signingConfigs.getByName("release")
            isMinifyEnabled = true
            isShrinkResources = true
            proguardFiles(
                getDefaultProguardFile("proguard-android-optimize.txt"),
                "proguard-rules.pro"
            )
        }
    }
}

android.applicationVariants.all {
    val variant = this
    if (variant.buildType.name == "debug") {
        variant.outputs.all {
            val output = this
            val copyTaskName = "copyDebugApkToStandardPath${variant.name.replaceFirstChar { it.uppercase() }}"
            tasks.register(copyTaskName) {
                doLast {
                    val outputDir = file("${layout.buildDirectory.get()}/outputs/flutter-apk")
                    val apkFile = output.outputFile
                    if (apkFile.exists()) {
                        apkFile.copyTo(File(outputDir, "app-debug.apk"), overwrite = true)
                    }
                }
            }
            variant.assembleProvider.get().finalizedBy(copyTaskName)
        }
    }
}

gradle.taskGraph.whenReady {
    val hasReleaseTask = allTasks.any { task ->
        task.name.contains("Release", ignoreCase = true)
    }
    if (hasReleaseTask) {
        val releaseSigning = android.signingConfigs.getByName("release")
        if (releaseSigning.storeFile == null ||
            !releaseSigning.storeFile!!.exists() ||
            releaseSigning.keyAlias.isNullOrEmpty() ||
            releaseSigning.keyPassword.isNullOrEmpty() ||
            releaseSigning.storePassword.isNullOrEmpty()
        ) {
            throw GradleException(
                "Release signing configuration is missing or incomplete. " +
                    "Provide android/key.properties or KEY_ALIAS, KEY_PASSWORD, KEYSTORE_PATH, and KEYSTORE_PASSWORD."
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
    implementation("androidx.credentials:credentials:1.5.0")
    implementation("androidx.credentials:credentials-play-services-auth:1.5.0")
    implementation("com.google.android.libraries.identity.googleid:googleid:1.1.1")
}
