import 'dart:async';

import 'package:flutter/material.dart';

import '../vidi/vidi.dart';
import 'hub_flight_math.dart';

/// A screening node on the SpecialVidhya journey-map hub.
class JourneyNode {
  const JourneyNode({
    required this.id,
    required this.label,
    required this.relativePosition,
  });

  final String id;
  final String label;

  /// Normalized `(0..1, 0..1)` position inside the map canvas.
  final Offset relativePosition;
}

/// Journey-map hub displaying Vidi perched on the current node, a winding
/// snake path (including a steep doubling-back section between Spelling and
/// Letter Identification), a feather tray at the top, and an always-tappable
/// primary action button.
class JourneyMapHub extends StatefulWidget {
  const JourneyMapHub({
    super.key,
    required this.controller,
    this.onStartActivity,
    this.flightDuration = const Duration(milliseconds: 850),
  });

  final VidiController controller;
  final VoidCallback? onStartActivity;

  /// Must remain under 1 second per the brief.
  final Duration flightDuration;

  static const List<JourneyNode> defaultNodes = [
    JourneyNode(
      id: 'hello',
      label: 'Mic Check',
      relativePosition: Offset(0.22, 0.84),
    ),
    JourneyNode(
      id: 'spelling',
      label: 'Spelling',
      relativePosition: Offset(0.78, 0.66),
    ),
    JourneyNode(
      id: 'letters',
      label: 'Letter ID',
      relativePosition: Offset(0.20, 0.48),
    ),
    JourneyNode(
      id: 'word_matrix',
      label: 'Word Matrix',
      relativePosition: Offset(0.76, 0.30),
    ),
    JourneyNode(
      id: 'story',
      label: 'Story Reading',
      relativePosition: Offset(0.32, 0.14),
    ),
  ];

  @override
  State<JourneyMapHub> createState() => JourneyMapHubState();
}

class JourneyMapHubState extends State<JourneyMapHub>
    with TickerProviderStateMixin {
  final GlobalKey _vidiKey = GlobalKey();
  final GlobalKey _featherTrayKey = GlobalKey();

  late final AnimationController _flightController;
  late final AnimationController _featherController;

  int _currentNodeIndex = 0;
  int _featherCount = 0;
  bool _isAnimatingSequence = false;
  bool _pendingFeatherIncrement = false;
  int _sequenceToken = 0;

  double _bankAngle = 0.0;
  Offset? _flightPosition;
  OverlayEntry? _featherOverlay;
  Timer? _stepTimer;
  Completer<void>? _stepCompleter;

  int get currentNodeIndex => _currentNodeIndex;
  int get featherCount => _featherCount;
  bool get isAnimatingSequence => _isAnimatingSequence;
  double get currentBankAngle => _bankAngle;

  @override
  void initState() {
    super.initState();
    assert(
      widget.flightDuration < const Duration(seconds: 1),
      'Hub flight duration must stay under 1 second.',
    );
    _flightController = AnimationController(
      vsync: this,
      duration: widget.flightDuration,
    );
    _featherController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 450),
    );
    widget.controller.perch();
  }

  @override
  void dispose() {
    _cancelStepTimer();
    _removeFeatherOverlay();
    _flightController.dispose();
    _featherController.dispose();
    super.dispose();
  }

  void _cancelStepTimer() {
    _stepTimer?.cancel();
    _stepTimer = null;
    if (_stepCompleter != null && !_stepCompleter!.isCompleted) {
      _stepCompleter!.complete();
    }
    _stepCompleter = null;
  }

  Future<void> _waitStep(Duration duration) {
    _cancelStepTimer();
    final completer = Completer<void>();
    _stepCompleter = completer;
    _stepTimer = Timer(duration, () {
      _stepTimer = null;
      if (!completer.isCompleted) {
        completer.complete();
      }
    });
    return completer.future;
  }

  void _removeFeatherOverlay() {
    _featherOverlay?.remove();
    _featherOverlay = null;
  }

  /// Triggers the hovering pose when a node unlocks or the child taps before
  /// movement starts.
  void triggerHover() {
    if (_isAnimatingSequence) return;
    widget.controller.hover();
  }

  /// Runs the full post-activity chain:
  /// `celebrating -> takeOff -> flyingLoop -> landing -> givingFeather -> perched`
  /// and delivers a feather into the top tray.
  Future<void> playPostActivityChain({int? targetNodeIndex}) async {
    final nodes = JourneyMapHub.defaultNodes;
    final nextIndex =
        (targetNodeIndex ?? (_currentNodeIndex + 1)) % nodes.length;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);

    final token = ++_sequenceToken;

    if (reduceMotion) {
      setState(() {
        _currentNodeIndex = nextIndex;
        _featherCount += 1;
        _isAnimatingSequence = false;
        _pendingFeatherIncrement = false;
        _flightPosition = null;
        _bankAngle = 0.0;
      });
      widget.controller.perch();
      return;
    }

    setState(() {
      _isAnimatingSequence = true;
      _pendingFeatherIncrement = true;
    });

    // 1. Celebrating
    widget.controller.celebrate();
    await _waitStep(const Duration(milliseconds: 220));
    if (!mounted || token != _sequenceToken) return;

    // 2. Take-off
    widget.controller.takeOff();
    await _waitStep(const Duration(milliseconds: 160));
    if (!mounted || token != _sequenceToken) return;

    // 3. Flying loop along path (< 1 second)
    widget.controller.fly();
    await _runPathFlight(
      fromIndex: _currentNodeIndex,
      toIndex: nextIndex,
      token: token,
    );
    if (!mounted || token != _sequenceToken) return;

    // 4. Landing at next node
    setState(() {
      _currentNodeIndex = nextIndex;
      _flightPosition = null;
      _bankAngle = 0.0;
    });
    widget.controller.land();
    await _waitStep(const Duration(milliseconds: 150));
    if (!mounted || token != _sequenceToken) return;

    // 5. Giving feather -> OverlayEntry to tray -> increment only on land
    widget.controller.giveFeather();
    await _deliverFeatherToTray(token: token);
    if (!mounted || token != _sequenceToken) return;

    // 6. Settle into perched
    setState(() {
      _isAnimatingSequence = false;
    });
    widget.controller.perch();
  }

  Future<void> _runPathFlight({
    required int fromIndex,
    required int toIndex,
    required int token,
  }) async {
    final renderObject = context.findRenderObject();
    final size = renderObject is RenderBox ? renderObject.size : const Size(360, 520);
    final mapSize = Size(size.width, (size.height - 120).clamp(240.0, 900.0));

    final points = JourneyMapHub.defaultNodes
        .map(
          (n) => Offset(
            n.relativePosition.dx * mapSize.width,
            n.relativePosition.dy * mapSize.height,
          ),
        )
        .toList();

    final segmentPath = buildJourneyMapPath([points[fromIndex], points[toIndex]]);
    final metrics = segmentPath.computeMetrics().toList();
    if (metrics.isEmpty) return;
    final metric = metrics.first;

    void tick() {
      if (!mounted || token != _sequenceToken) return;
      final sample = samplePathSegment(
        metric,
        startDistance: 0,
        endDistance: metric.length,
        t: _flightController.value,
        currentFacingRight: widget.controller.facingRight,
      );
      widget.controller.setFacingRight(sample.facingRight);
      setState(() {
        _flightPosition = sample.position;
        _bankAngle = sample.bankAngle;
      });
    }

    _flightController.addListener(tick);
    try {
      await _flightController.forward(from: 0);
    } finally {
      _flightController.removeListener(tick);
    }
  }

  Future<void> _deliverFeatherToTray({required int token}) async {
    final overlay = Overlay.maybeOf(context);
    final startBox = _vidiKey.currentContext?.findRenderObject() as RenderBox?;
    final endBox =
        _featherTrayKey.currentContext?.findRenderObject() as RenderBox?;

    if (overlay == null || startBox == null || endBox == null) {
      _completeFeatherLanding(token);
      return;
    }

    final startOffset =
        startBox.localToGlobal(Offset(startBox.size.width * 0.7, startBox.size.height * 0.4));
    final endOffset =
        endBox.localToGlobal(Offset(endBox.size.width * 0.5, endBox.size.height * 0.5));

    final tween = Tween<Offset>(begin: startOffset, end: endOffset);
    _removeFeatherOverlay();

    _featherOverlay = OverlayEntry(
      builder: (context) {
        return AnimatedBuilder(
          animation: _featherController,
          builder: (context, child) {
            final pos = tween.evaluate(
              CurvedAnimation(
                parent: _featherController,
                curve: Curves.easeInOutCubic,
              ),
            );
            return Positioned(
              left: pos.dx - 14,
              top: pos.dy - 14,
              child: IgnorePointer(
                child: child!,
              ),
            );
          },
          child: const _FlyingFeatherBadge(),
        );
      },
    );

    overlay.insert(_featherOverlay!);
    await _featherController.forward(from: 0);
    _removeFeatherOverlay();
    _completeFeatherLanding(token);
  }

  void _completeFeatherLanding(int token) {
    if (!mounted || token != _sequenceToken) return;
    if (_pendingFeatherIncrement) {
      setState(() {
        _featherCount += 1;
        _pendingFeatherIncrement = false;
      });
    }
  }

  /// Skips any active flight or feather animation straight to the end state.
  void skipToEndState() {
    if (!_isAnimatingSequence) {
      triggerHover();
      return;
    }
    _sequenceToken += 1;
    _cancelStepTimer();
    _flightController.stop();
    _featherController.stop();
    _removeFeatherOverlay();

    final nodes = JourneyMapHub.defaultNodes;
    final nextIndex = (_currentNodeIndex + 1) % nodes.length;
    setState(() {
      _currentNodeIndex = nextIndex;
      if (_pendingFeatherIncrement) {
        _featherCount += 1;
        _pendingFeatherIncrement = false;
      }
      _isAnimatingSequence = false;
      _flightPosition = null;
      _bankAngle = 0.0;
    });
    widget.controller.perch();
  }

  @override
  Widget build(BuildContext context) {
    final nodes = JourneyMapHub.defaultNodes;
    final currentNode = nodes[_currentNodeIndex];

    return GestureDetector(
      behavior: HitTestBehavior.translucent,
      onTap: skipToEndState,
      child: Column(
        children: [
          // Top feather tray
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Journey Map',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                Container(
                  key: _featherTrayKey,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFFFF3CD),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFFFC107)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.auto_awesome,
                        color: Color(0xFFFF9F1C),
                        size: 18,
                      ),
                      const SizedBox(width: 6),
                      Text(
                        'Feathers: $_featherCount',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          // Map area
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                final size = constraints.biggest;
                final points = nodes
                    .map(
                      (n) => Offset(
                        n.relativePosition.dx * size.width,
                        n.relativePosition.dy * size.height,
                      ),
                    )
                    .toList();
                final path = buildJourneyMapPath(points);
                final vidiPos = _flightPosition ?? points[_currentNodeIndex];
                const vidiSize = 64.0;

                return Stack(
                  clipBehavior: Clip.none,
                  children: [
                    CustomPaint(
                      size: size,
                      painter: _JourneyPathPainter(path: path),
                    ),
                    for (var i = 0; i < nodes.length; i++)
                      Positioned(
                        left: points[i].dx - 44,
                        top: points[i].dy - 24,
                        width: 88,
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            CircleAvatar(
                              radius: 18,
                              backgroundColor: i == _currentNodeIndex
                                  ? const Color(0xFF39A96B)
                                  : const Color(0xFFE0ECE4),
                              child: Text(
                                '${i + 1}',
                                style: TextStyle(
                                  color: i == _currentNodeIndex
                                      ? Colors.white
                                      : Colors.black87,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              nodes[i].label,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    Positioned(
                      left: vidiPos.dx - vidiSize / 2,
                      top: vidiPos.dy - vidiSize * 0.95,
                      child: Transform.rotate(
                        angle: _bankAngle,
                        child: KeyedSubtree(
                          key: _vidiKey,
                          child: VidiView(
                            controller: widget.controller,
                            size: vidiSize,
                          ),
                        ),
                      ),
                    ),
                  ],
                );
              },
            ),
          ),

          // Primary CTA — NEVER wrapped in IgnorePointer or blocked.
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: FilledButton(
                    onPressed: widget.onStartActivity ??
                        () => playPostActivityChain(),
                    child: Text('Start ${currentNode.label}'),
                  ),
                ),
                const SizedBox(width: 12),
                OutlinedButton(
                  onPressed: () => playPostActivityChain(),
                  child: const Text('Complete & Fly'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _JourneyPathPainter extends CustomPainter {
  const _JourneyPathPainter({required this.path});

  final Path path;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = const Color(0xFFB7DFC5)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 8
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(_JourneyPathPainter oldDelegate) =>
      oldDelegate.path != path;
}

class _FlyingFeatherBadge extends StatelessWidget {
  const _FlyingFeatherBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 28,
      height: 28,
      decoration: BoxDecoration(
        color: const Color(0xFFFFD100),
        shape: BoxShape.circle,
        border: Border.all(color: const Color(0xFFFF5A1F), width: 2),
      ),
      child: const Icon(
        Icons.auto_awesome,
        size: 16,
        color: Color(0xFFFF5A1F),
      ),
    );
  }
}
