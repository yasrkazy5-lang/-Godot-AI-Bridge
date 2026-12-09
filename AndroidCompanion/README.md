# Android Companion

Open this directory in Android Studio with JDK 17 and Android SDK 35, or run gradle assembleDebug.

The companion expects an Android ARM64 executable at app/src/main/assets/arm64-v8a/cloudflared. That binary is not bundled. It reports an error if absent. Do not substitute a Linux desktop binary: Android uses Bionic and requires an Android-compatible build.

This source has not yet been compiled or device-tested. The companion is not part of the installable addon ZIP.
