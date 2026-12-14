import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:rive/rive.dart';

import 'vidi_controller.dart';
import 'vidi_placeholder.dart';

/// Loads `assets/rive/vidi.riv` once and caches the decoded [File] (or `null`
/// if the artwork has not been dropped in yet).
class VidiAssetCache {
  VidiAssetCache._();

  static const String assetPath = 'assets/rive/vidi.riv';
  static Future<File?>? _cachedFuture;

  /// Returns the cached Rive [File] if `assets/rive/vidi.riv` exists, or `null`
  /// when running in placeholder mode.
  static Future<File?> load() {
    return _cachedFuture ??= _loadInternal();
  }

  static Future<File?> _loadInternal() async {
    try {
      // Check bundle presence first so missing artwork falls back silently.
      await rootBundle.load(assetPath);
      return await File.asset(assetPath, riveFactory: Factory.flutter);
    } on FlutterError {
      return null;
    } catch (_) {
      return null;
    }
  }

  /// Clears the cached asset (for tests).
  @visibleForTesting
  static void reset() {
    _cachedFuture = null;
  }
}

/// Renders Vidi from `assets/rive/vidi.riv` when available, or falls back to
/// [VidiPlaceholder] until the Rive rig is delivered.
///
/// Always wrapped in a [RepaintBoundary] and respects
/// [MediaQuery.disableAnimationsOf].
class VidiView extends StatefulWidget {
  const VidiView({
    super.key,
    required this.controller,
    this.size = 120,
    this.showDebugLabel = true,
  });

  final VidiController controller;
  final double size;
  final bool showDebugLabel;

  @override
  State<VidiView> createState() => _VidiViewState();
}

class _VidiViewState extends State<VidiView> {
  RiveWidgetController? _riveController;
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _initRive();
  }

  Future<void> _initRive() async {
    final file = await VidiAssetCache.load();
    if (!mounted) return;
    if (file != null) {
      try {
        final riveController = RiveWidgetController(
          file,
          stateMachineSelector: const StateMachineNamed(
            VidiController.stateMachineName,
          ),
        );
        widget.controller.attachStateMachine(riveController.stateMachine);
        _riveController = riveController;
      } catch (_) {
        _riveController = null;
      }
    }
    setState(() => _loaded = true);
  }

  @override
  void didUpdateWidget(VidiView oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller && _riveController != null) {
      oldWidget.controller.detachStateMachine();
      widget.controller.attachStateMachine(_riveController!.stateMachine);
    }
  }

  @override
  void dispose() {
    if (_riveController != null) {
      widget.controller.detachStateMachine();
      _riveController!.dispose();
      _riveController = null;
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    if (_loaded && _riveController != null) {
      _riveController!.active = !reduceMotion;
      if (reduceMotion) {
        _riveController!.stateMachine.advanceAndApply(0);
      }
      return RepaintBoundary(
        child: SizedBox(
          width: widget.size,
          height: widget.size,
          child: RiveWidget(controller: _riveController!),
        ),
      );
    }

    return RepaintBoundary(
      child: ListenableBuilder(
        listenable: widget.controller,
        builder: (context, _) {
          return VidiPlaceholder(
            pose: widget.controller.pose,
            count: widget.controller.count,
            facingRight: widget.controller.facingRight,
            size: widget.size,
            animate: !reduceMotion,
            showDebugLabel: widget.showDebugLabel,
          );
        },
      ),
    );
  }
}
