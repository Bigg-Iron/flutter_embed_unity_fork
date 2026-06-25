import 'package:flutter/material.dart';

/// Controls for the Unity demo scene (tap counter, AR toggle, rotation
/// speed, pause/resume). Laid out as a vertical side rail in landscape /
/// tablet widths, or as a bottom panel in portrait phone widths - see
/// [asSideRail].
class UnityControlPanel extends StatelessWidget {
  const UnityControlPanel({
    super.key,
    required this.asSideRail,
    required this.numberOfTaps,
    required this.isArSupported,
    required this.isArSceneActive,
    required this.onArChanged,
    required this.rotationSpeed,
    required this.onRotationChanged,
    required this.onPause,
    required this.onResume,
  });

  final bool asSideRail;
  final int numberOfTaps;
  final bool? isArSupported;
  final bool isArSceneActive;
  final ValueChanged<bool>? onArChanged;
  final double rotationSpeed;
  final ValueChanged<double> onRotationChanged;
  final VoidCallback onPause;
  final VoidCallback onResume;

  String get _arStatusMessage => switch (isArSupported) {
        null => 'checking...',
        true => 'supported',
        false => 'not supported on this device',
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    final tapCounter = Text(
      'Flutter logo touched $numberOfTaps times',
      textAlign: TextAlign.center,
      style: theme.textTheme.titleSmall,
    );

    final arRow = Row(
      mainAxisSize: asSideRail ? MainAxisSize.max : MainAxisSize.min,
      children: [
        Expanded(
          child: Text('Activate AR ($_arStatusMessage)', softWrap: true),
        ),
        Switch(value: isArSceneActive, onChanged: onArChanged),
      ],
    );

    final speedRow = Row(
      children: [
        const Text('Speed'),
        Expanded(
          child: Slider(
            min: -200,
            max: 200,
            value: rotationSpeed,
            onChanged: onRotationChanged,
          ),
        ),
      ],
    );

    final pauseResumeButtons = asSideRail
        ? Column(
            children: [
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onPause,
                  child: const Text('Pause'),
                ),
              ),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: onResume,
                  child: const Text('Resume'),
                ),
              ),
            ],
          )
        : Row(
            children: [
              Expanded(
                child: ElevatedButton(
                  onPressed: onPause,
                  child: const Text('Pause'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton(
                  onPressed: onResume,
                  child: const Text('Resume'),
                ),
              ),
            ],
          );

    final children = [
      tapCounter,
      const SizedBox(height: 12),
      arRow,
      speedRow,
      const SizedBox(height: 8),
      pauseResumeButtons,
    ];

    if (asSideRail) {
      return SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: children,
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Column(mainAxisSize: MainAxisSize.min, children: children),
    );
  }
}
