import 'package:flutter/material.dart';
import 'package:flutter_embed_unity/flutter_embed_unity.dart';

import 'unity_messages.dart';
import 'widgets/unity_control_panel.dart';
import 'widgets/unity_loading_overlay.dart';

/// Width above which the control panel is shown as a side rail next to the
/// Unity view, rather than a panel below it. Covers landscape phones and
/// portrait/landscape tablets.
const double _sideRailBreakpoint = 700;

class UnityStageScreen extends StatefulWidget {
  const UnityStageScreen({super.key});

  @override
  State<UnityStageScreen> createState() => _UnityStageScreenState();
}

class _UnityStageScreenState extends State<UnityStageScreen>
    with WidgetsBindingObserver {
  bool _isUnityReady = false;
  bool? _isUnityArSupportedOnDevice;
  bool _isArSceneActive = false;
  double _rotationSpeed = 30;
  int _numberOfTaps = 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Pause/resume the Unity player alongside the Flutter app lifecycle, so
    // it doesn't keep rendering/using device resources in the background.
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.inactive:
      case AppLifecycleState.hidden:
        pauseUnity();
        break;
      case AppLifecycleState.resumed:
        if (_isUnityReady) {
          resumeUnity();
        }
        break;
      case AppLifecycleState.detached:
        break;
    }
  }

  void _handleMessageFromUnity(String data) {
    if (data == UnityMessages.touch) {
      setState(() {
        _numberOfTaps += 1;
      });
    } else if (data == UnityMessages.sceneLoaded) {
      setState(() {
        _isUnityReady = true;
      });
      _sendRotationSpeedToUnity(_rotationSpeed);
    } else if (data == UnityMessages.arSupported) {
      setState(() {
        _isUnityArSupportedOnDevice = true;
      });
    } else if (data == UnityMessages.arNotSupported) {
      setState(() {
        _isUnityArSupportedOnDevice = false;
      });
    }
  }

  void _sendRotationSpeedToUnity(double rotationSpeed) {
    sendToUnity(
      UnityMessages.flutterLogoGameObject,
      UnityMessages.setRotationSpeedMethod,
      UnityMessages.fixedLocaleNumberFormatter.format(rotationSpeed),
    );
  }

  void _handleArChanged(bool value) {
    sendToUnity(
      UnityMessages.sceneSwitcherGameObject,
      UnityMessages.switchToSceneMethod,
      value ? UnityMessages.arSceneName : UnityMessages.defaultSceneName,
    );
    setState(() {
      _isArSceneActive = value;
    });
  }

  void _showAboutSheet(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('About this demo', style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            const Text(
              'This screen embeds a Unity scene via the flutter_embed_unity '
              'plugin. If the area above is stuck on the loading spinner, no '
              'exported Unity library is linked into this app yet - see '
              'mobile_app/README.md for how to add one.',
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final unityView = Stack(
      children: [
        Positioned.fill(
          child: EmbedUnity(onMessageFromUnity: _handleMessageFromUnity),
        ),
        Positioned.fill(
          child: UnityLoadingOverlay(visible: !_isUnityReady),
        ),
      ],
    );

    UnityControlPanel buildControlPanel(bool asSideRail) {
      return UnityControlPanel(
        asSideRail: asSideRail,
        numberOfTaps: _numberOfTaps,
        isArSupported: _isUnityArSupportedOnDevice,
        isArSceneActive: _isArSceneActive,
        onArChanged: _isUnityArSupportedOnDevice == true ? _handleArChanged : null,
        rotationSpeed: _rotationSpeed,
        onRotationChanged: (value) {
          setState(() {
            _rotationSpeed = value;
          });
          _sendRotationSpeedToUnity(value);
        },
        onPause: pauseUnity,
        onResume: resumeUnity,
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Unity Mobile'),
        actions: [
          IconButton(
            icon: const Icon(Icons.info_outline),
            tooltip: 'About this demo',
            onPressed: () => _showAboutSheet(context),
          ),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final asSideRail = constraints.maxWidth >= _sideRailBreakpoint;

            if (asSideRail) {
              return Row(
                children: [
                  Expanded(flex: 2, child: unityView),
                  SizedBox(
                    width: 320,
                    child: Material(
                      elevation: 4,
                      child: buildControlPanel(true),
                    ),
                  ),
                ],
              );
            }

            return Column(
              children: [
                Expanded(child: unityView),
                buildControlPanel(false),
              ],
            );
          },
        ),
      ),
    );
  }
}
