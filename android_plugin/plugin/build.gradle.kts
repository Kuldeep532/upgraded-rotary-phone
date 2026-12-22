plugins {
    id("com.android.library")
    id("org.jetbrains.kotlin.android")
}

android {
    namespace = "com.kuldeep.kittentts"
    compileSdk = 35

    defaultConfig {
        minSdk = 23
        manifestPlaceholders["godotPluginName"] = "KittenTTSAndroid"
        manifestPlaceholders["godotPluginClass"] = "com.kuldeep.kittentts.KittenTTSAndroid"
        consumerProguardFiles("consumer-rules.pro")
    }

    compileOptions {
        sourceCompatibility = JavaVersion.VERSION_17
        targetCompatibility = JavaVersion.VERSION_17
    }
    kotlinOptions {
        jvmTarget = "17"
    }
}

dependencies {
    implementation("org.godotengine:godot:4.3.0.stable")
    implementation("com.microsoft.onnxruntime:onnxruntime-android:1.20.0")
}

val copyDebugAar by tasks.registering(Copy::class) {
    from(layout.buildDirectory.file("outputs/aar/plugin-debug.aar"))
    into("../../addons/KittenTTSAndroid/bin/debug")
    rename { "KittenTTSAndroid-debug.aar" }
}

val copyReleaseAar by tasks.registering(Copy::class) {
    from(layout.buildDirectory.file("outputs/aar/plugin-release.aar"))
    into("../../addons/KittenTTSAndroid/bin/release")
    rename { "KittenTTSAndroid-release.aar" }
}

tasks.named("assemble").configure {
    finalizedBy(copyDebugAar, copyReleaseAar)
}
