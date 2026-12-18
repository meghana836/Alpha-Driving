# Alpha Driving

A lightweight 3D city-driving prototype for Android, built with Godot 4.

## Prototype features
- Third-person chase camera
- Low-poly city streets and buildings
- Touch steering, accelerator, brake and reverse controls
- Basic vehicle movement and steering physics
- Checkpoint missions and score feedback
- Simple traffic vehicle props

## Open the project
1. Install Godot 4.x.
2. In Godot Project Manager, choose **Import**.
3. Select this repository's `project.godot`.
4. Run the project with F6/F5.

## Export an Android APK
1. Install Godot's Android export templates.
2. Install/configure the Android SDK and Java SDK in Godot Editor Settings.
3. In Project > Export, add an Android preset.
4. Set package name to `com.alpha.driving`.
5. Export a debug APK for device testing. Create a signed release build before distribution.

## Current scope
This repository contains a starter prototype, not a finished commercial game or a compiled APK. The city, vehicles and traffic are simple placeholder geometry. Parking missions, full traffic AI, detailed car models, audio, garage progression and device testing remain future development tasks.

## Performance
Uses Godot's Compatibility renderer and primitive low-poly meshes to target modest Android hardware. Actual performance must be profiled on target phones.
