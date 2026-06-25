import 'package:intl/intl.dart';

/// Message-protocol constants shared with the Unity-side example scenes
/// (`example_unity_2022_3_project` / `example_unity_6000_0_project` in this
/// repo). Keeping these in one place makes it obvious which strings have to
/// match Unity-side script names if the protocol ever changes.
abstract final class UnityMessages {
  // Messages received from Unity via EmbedUnity.onMessageFromUnity.
  static const String touch = 'touch';
  static const String sceneLoaded = 'scene_loaded';
  static const String arSupported = 'ar:true';
  static const String arNotSupported = 'ar:false';

  // Game objects / methods addressed from Flutter via sendToUnity.
  static const String flutterLogoGameObject = 'FlutterLogo';
  static const String setRotationSpeedMethod = 'SetRotationSpeed';

  static const String sceneSwitcherGameObject = 'SceneSwitcher';
  static const String switchToSceneMethod = 'SwitchToScene';
  static const String defaultSceneName = 'FlutterEmbedExampleScene';
  static const String arSceneName = 'FlutterEmbedExampleSceneAR';

  // When converting between strings and numbers in a message protocol,
  // always use a fixed locale, to prevent unexpected parsing errors when
  // the user's locale is different to the locale used by the developer
  // (eg the decimal separator might be different).
  static final NumberFormat fixedLocaleNumberFormatter =
      NumberFormat.decimalPatternDigits(locale: 'en_gb', decimalDigits: 2);
}
