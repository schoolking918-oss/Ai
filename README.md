# Build an AI — native Android source

Native Java Android app with OpenGL ES 1.x procedural 3D robot and platform, touch rotation, 15 modules across five slots, four stats, timed tap training, coins, three lab tiers, and local save. No HTML, WebView, external assets or paid services.

## Build
Open this folder in Android Studio with JDK 17, Android SDK 35 and Gradle 8.9 (Android Gradle Plugin 8.7.3). Sync, then run on a device or use Build > Build APK(s). Debug APK output: app/build/outputs/apk/debug/app-debug.apk. A Gradle wrapper is not included. Install Gradle 8.9 or generate the wrapper with `gradle wrapper --gradle-version 8.9`, then run `gradle :app:assembleDebug` (or `./gradlew :app:assembleDebug` after wrapper generation).

This is a source project, not a compiled APK. No Android SDK or device was available for build or device testing in the creation environment. The robot and lab are simple procedural geometry, not high-detail Tripo assets. No external cinematic videos or store graphics are included. Training is a timed tap challenge; stats affect rewards. Internet is not required for gameplay.
