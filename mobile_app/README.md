# unity_mobile_app

A standalone, mobile-optimized Flutter app built on the [`flutter_embed_unity`](../flutter_embed_unity) plugin in this repo (consumed here via a local path dependency, see `pubspec.yaml`). It targets Android and iOS phones/tablets.

This app is a clean rewrite of the plugin's `flutter_embed_unity/example` app with mobile UX polish added on top: a loading state while Unity starts, lifecycle-aware pause/resume, safe-area handling, and a responsive layout that adapts to orientation and screen size. See [Mobile UX features](#mobile-ux-features) below.

## Status: scaffold only - no Unity export is linked in

This app is fully wired up to *use* `flutter_embed_unity`, but it does not ship with an exported Unity project. Producing that export requires running the Unity Editor (with the `EmbedUnity` Unity-side package imported) on a separate machine - it can't be done from this repository alone. Until you link one in:

- The app **builds and runs** on Android (the platform plugin bundles a compile-time-only Unity classes stub, so it doesn't need a real export to compile) and on iOS.
- The `EmbedUnity` widget will not render anything - the loading overlay (`lib/widgets/unity_loading_overlay.dart`) will spin forever, since the `scene_loaded` message that dismisses it is sent by a Unity-side script and never arrives.

To make this app actually show Unity content, see [Linking a Unity export](#linking-a-unity-export) below.

## Running this app

```bash
cd mobile_app
flutter pub get
flutter run
```

`flutter analyze` and `flutter test` both pass cleanly against the current scaffold.

## Mobile UX features

The brief for this app was to focus on **mobile UI/UX polish**, specifically: loading/splash states while Unity initializes, orientation handling, safe-area/notch handling, and responsive layout for phones and tablets.

- **Loading state** - `UnityStageScreen` (`lib/unity_stage_screen.dart`) stacks `EmbedUnity` underneath `UnityLoadingOverlay` (`lib/widgets/unity_loading_overlay.dart`). The overlay shows a spinner and fades out via `AnimatedOpacity` once Unity sends the `scene_loaded` message, rather than being removed from the widget tree - this avoids rebuilding (and re-attaching) the underlying Unity platform view. If loading takes more than 6 seconds, a hint pointing back at this README is shown, since that's the expected symptom of running without a linked Unity export.
- **Orientation & responsive layout** - the control panel (tap counter, AR toggle, rotation speed, pause/resume) is shown as a bottom panel in portrait phone layouts, and switches to a side rail next to the Unity view once the available width crosses `_sideRailBreakpoint` (700 logical pixels) in `lib/unity_stage_screen.dart` - covering landscape phones and most tablet orientations. This is recalculated live via `LayoutBuilder`, so rotating the device or resizing the window (e.g. in a multi-window/foldable context) updates the layout immediately.
- **Safe area handling** - the whole body is wrapped in `SafeArea` so the Unity view and controls stay clear of notches, status bars, and gesture/navigation bars. `SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge)` is set in `main()` so the app draws behind the system bars (current Android default behaviour) instead of leaving bare bars.
- **App lifecycle handling** - `UnityStageScreen` implements `WidgetsBindingObserver.didChangeAppLifecycleState` to call the plugin's `pauseUnity()` / `resumeUnity()` functions when the app is backgrounded/foregrounded, so the embedded Unity player doesn't keep rendering or using device resources while the app isn't visible.

## App structure

```
lib/
  main.dart                       # App entry point, theme, edge-to-edge system UI
  unity_messages.dart             # Flutter <-> Unity message protocol constants
  unity_stage_screen.dart         # Main screen: layout, lifecycle, message handling
  widgets/
    unity_loading_overlay.dart    # Spinner shown until Unity reports scene_loaded
    unity_control_panel.dart      # Tap counter / AR toggle / speed slider / pause+resume
```

The Flutter-Unity message protocol (game object and method names, message strings) intentionally matches the one used by [`flutter_embed_unity/example`](../flutter_embed_unity/example) and the Unity-side example projects in this repo (`example_unity_2022_3_project`, `example_unity_6000_0_project`), so either of those Unity projects can be exported and linked into this app without modifying its Unity-side scripts. See `lib/unity_messages.dart` for the exact constants.

## Linking a Unity export

This app's native projects already have the gradle/Xcode wiring needed for a Unity export, but commented out - see the `--- Unity export wiring ---` comments in:

- `android/build.gradle.kts` (the `flatDir` repository pointing at `unityLibrary/libs`)
- `android/settings.gradle.kts` (`include(":unityLibrary")`)
- `android/app/build.gradle.kts` (`implementation(project(":unityLibrary"))`)

To link a real export:

1. Open one of this repo's Unity example projects (`example_unity_2022_3_project` or `example_unity_6000_0_project`) in the matching version of the Unity Editor.
2. Export it into `mobile_app/android/unityLibrary` (for Android) and/or `mobile_app/ios/unityLibrary` (for iOS) using the `Flutter Embed -> Export project to Flutter app` menu, as described in the [main README's "Export your Unity project" section](../flutter_embed_unity/README.md#export-your-unity-project).
3. **Android**: uncomment the three blocks listed above. If your Unity project uses ARFoundation/XR, also uncomment `include(":unityLibrary:xrmanifest.androidlib")` in `android/settings.gradle.kts` - `MainActivity.kt` already extends `FakeUnityPlayerActivity` so no further Android code changes are needed for XR.
4. **iOS**: follow the [main README's "Link exported Unity project to your Flutter project" -> iOS steps](../flutter_embed_unity/README.md#ios) in Xcode - adding `Unity-Iphone.xcodeproj` to the workspace, embedding `UnityFramework.framework` on the Runner target, and reordering the "Thin Binary" build phase below "Embed Frameworks". These are manual Xcode steps and can't be scripted from outside Xcode.
5. Run `flutter run` again. The loading overlay should now disappear shortly after launch once Unity sends `scene_loaded`.

For full details, version compatibility tables, and troubleshooting, see the [`flutter_embed_unity` README](../flutter_embed_unity/README.md).

## Getting Started (default Flutter template content)

A few resources to get you started if this is your first Flutter project:

- [Learn Flutter](https://docs.flutter.dev/get-started/learn-flutter)
- [Write your first Flutter app](https://docs.flutter.dev/get-started/codelab)
- [Flutter learning resources](https://docs.flutter.dev/reference/learning-resources)

For help getting started with Flutter development, view the
[online documentation](https://docs.flutter.dev/), which offers tutorials,
samples, guidance on mobile development, and a full API reference.
