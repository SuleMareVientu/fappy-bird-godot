# Fappy Bird (Godot Port)

A faithful recreation of the 2014 Unity Android game *Fappy Bird* built from scratch in **Godot**, updated for modern Android devices (`arm64-v8a` + `x86_64`) with edge-to-edge fullscreen support.

See [PORTING_SPEC.md](PORTING_SPEC.md) for the repository layout and exact decompiled Unity-to-Godot constants, animation curves, coordinates, and audio specifications.

## Quick Start

### Run on Desktop / Editor

Open `godot_project/project.godot` in **Godot 4.8** (GL Compatibility).

### Export Minimal Android Release APK

```bat
export_android_apk.bat
```

- Uses `custom_templates\android_release.apk` and `signing\fappy_open_release.keystore` automatically.
- Output: `builds\fappy_bird_godot_release.apk` (~18.5 MB for `arm64-v8a` + `x86_64`).

### Rebuild / Upgrade the Custom Godot Android Template

Requires Android SDK (`ANDROID_HOME`), JDK 17+ (`JAVA_HOME`), and Python 3 (a local `.venv` with `scons` and `zstandard` is created automatically):

```bat
build_minimal_godot_android.bat 4.8-stable
```

Pass `--keep-src` to retain `tools\godot_src\` for incremental rebuilds.

### Run Automated Verification Tests

```bat
godot --headless --path godot_project --check-only --quit
godot --headless --path godot_project --script res://tests/verify_physics.gd
```
