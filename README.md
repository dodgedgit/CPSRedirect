# CPS Redirect VPN (Android / sing-box v1.14.1)

Standalone Android (`arm64-v8a`) application that redirects Growtopia (`com.rtsoft.growtopia`) DNS requests to CreativePS servers (`51.75.87.53` and `15.235.28.24`) using an embedded `sing-box` `v1.14.1` (`libbox`) engine.

## Cloud Build via GitHub Actions (No PC Required)

1. Extract this archive and push all files (including the `.github/workflows/build-apk.yml` folder) to a new GitHub repository.
2. Open the **Actions** tab in your GitHub repository.
3. Select **Build & Verify CPS Redirect APK** and watch the workflow:
   - Compile `libbox.aar` (`arm64-v8a`) from `SagerNet/sing-box` `v1.14.1`
   - Inspect generated Java bytecode signatures with `javap`
   - Run JVM unit tests (`ConfigAndLifecycleTest`) and Android Lint
   - Package `app-debug.apk` and upload it under **Artifacts** (`CPS-Redirect-arm64-APK`).

## Device Testing Checklist

- Install Growtopia (`com.rtsoft.growtopia`) and `app-debug.apk` on an `arm64-v8a` Android device.
- Open **CPS Redirect** and verify **App routing** displays `Isolated (com.rtsoft.growtopia)`.
- Tap **CONNECT** and approve the Android VPN prompt.
- Confirm the status badge turns green (`ENGINE ACTIVE`) while **DNS redirection** displays `Unverified (Open Growtopia)`.
- Launch **Growtopia** and tap **Play Online**.
- Return to **CPS Redirect** and confirm **DNS redirection** transitions to `Verified` once `sing-box` logs the `cps-hosts` query redirection.
