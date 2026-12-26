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

CI workflow manually triggered, pinned Godot release and verified package digests, runner preinstalled JDK 17 (patch version logged at build time) and API/build-tools 36. A CI-generated debug key is NOT the persistent local development signing key; CI artifacts are clean-build QA only and cannot update a locally signed build without matching key. Never uninstall a user's app just to update CI. No paid CI use, no store publication.

CI first attempt failed before building: Adoptium API temporarily offline due to security incident. Switched to hosted runner preinstalled JDK 17 instead of retrying that API. The actual game source and released APK are unchanged.

Second CI attempt reached the Android SDK setup but the runner did not expose sdkmanager in PATH. Workflow now resolves the SDK path and, if absent, installs official command-line tools 24.0 (verified repository SHA-1) before installing pinned API/build tools.

Successful Ubuntu run: https://github.com/mrmundysr-sudo/Touch_Nations/actions/runs/51732870312. Hosted JDK 17.0.21.1; CI artifact Touch-Nations-arm64-CI (28,249,717-byte ZIP, seven-day retention), separate signer. Locally signed released APK is 28,467,236 bytes. No paid runners.

Current polish installer: `godot --headless --path . --export-debug "Android arm64" build/Touch-Nations-0.1.1-arm64.apk`. Version code 2 retains original local signing certificate; CI artifact name still distinct and uses CI test key.

0.1.2 illustrated tabletop: same Android signing certificate/package, versionCode 3, export path build/Touch-Nations-0.1.2-arm64.apk. Generated tile SVG source is committed; no need to rerun generator during builds.

0.1.5 plain-English update: versionCode 6, same package/locally signed certificate. Export `build/Touch-Nations-0.1.5-arm64.apk` using the existing arm64 preset. CI includes `tests/clarity.gd`. Existing schema-1 saves remain supported; no rule, random or AI balance changes.
