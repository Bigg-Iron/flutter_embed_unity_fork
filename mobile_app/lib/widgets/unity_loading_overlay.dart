import 'dart:async';

import 'package:flutter/material.dart';

/// Covers the Unity view with a scrim + spinner until the first
/// `scene_loaded` message arrives from Unity, so users see deliberate
/// loading feedback instead of a blank/black surface while the native
/// Unity player starts up.
///
/// Fades out via [AnimatedOpacity] rather than being removed from the tree,
/// so the underlying [EmbedUnity] platform view is never rebuilt.
class UnityLoadingOverlay extends StatefulWidget {
  const UnityLoadingOverlay({super.key, required this.visible});

  final bool visible;

  @override
  State<UnityLoadingOverlay> createState() => _UnityLoadingOverlayState();
}

class _UnityLoadingOverlayState extends State<UnityLoadingOverlay> {
  bool _showSlowHint = false;
  Timer? _slowHintTimer;

  @override
  void initState() {
    super.initState();
    _maybeScheduleSlowHint();
  }

  @override
  void didUpdateWidget(UnityLoadingOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.visible && !oldWidget.visible) {
      setState(() {
        _showSlowHint = false;
      });
      _maybeScheduleSlowHint();
    }
  }

  @override
  void dispose() {
    _slowHintTimer?.cancel();
    super.dispose();
  }

  void _maybeScheduleSlowHint() {
    _slowHintTimer?.cancel();
    _slowHintTimer = Timer(const Duration(seconds: 6), () {
      if (mounted && widget.visible) {
        setState(() {
          _showSlowHint = true;
        });
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      ignoring: !widget.visible,
      child: AnimatedOpacity(
        opacity: widget.visible ? 1 : 0,
        duration: const Duration(milliseconds: 300),
        child: ColoredBox(
          color: Theme.of(context).colorScheme.surface,
          child: Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                const Text('Starting Unity…'),
                if (_showSlowHint) ...[
                  const SizedBox(height: 8),
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 32),
                    child: Text(
                      'Still loading? This screen needs a real Unity export '
                      'linked in — see mobile_app/README.md.',
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
