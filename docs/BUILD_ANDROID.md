# Android build
Local tools verified: Godot 4.7.2 stable official Linux binary and Android export templates 4.7.2.stable; OpenJDK 17.0.21.1; Android SDK build-tools 36.0.0, API 36 target, min 24. Compatibility renderer. No Gradle plugin or external runtime dependency. Local development machine Ubuntu x86_64.

Configure the Godot editor's Android Java SDK path, Android SDK path and a test signing key. Preserve the same test key for in-place upgrades; never commit the key/password. Run from project root:

```sh
godot --headless --path . --editor --import --quit
godot --headless --path . --script tests/rules.gd
godot --headless --path . --script tests/sim.gd
mkdir -p build
godot --headless --path . --export-debug 'Android arm64' build/Touch-Nations-0.1.0-arm64.apk
apksigner verify --print-certs build/Touch-Nations-0.1.0-arm64.apk
aapt dump badging build/Touch-Nations-0.1.0-arm64.apk
sha256sum build/Touch-Nations-0.1.0-arm64.apk
```

Package com.mundymorningstudios.touchnations, version 0.1.0 / 1. Use the arm64 APK on Samsung S26 Ultra. The x86_64 QA preset is solely for emulator testing. Debug-signed non-store test build. No runtime permissions, internet permission absent; optional haptics use standard VIBRATE manifest permission (no runtime prompt).

CI workflow manually triggered, pinned Godot release and verified package digests, JDK 17 and API/build-tools 36. A CI-generated debug key is NOT the persistent local development signing key; CI artifacts are clean-build QA only and cannot update a locally signed build without matching key. Never uninstall a user's app just to update CI. No paid CI use, no store publication.
