import 'package:flutter/foundation.dart';
import 'package:rive/rive.dart';

import 'vidi_pose.dart';

/// Controls Vidi's pose, countdown number, and facing direction.
///
/// Wraps Rive's `"Vidi"` [StateMachine] inputs (`pose`, `count`, `facingRight`)
/// and exposes strictly event-style methods. Vidi never accepts scores,
/// correctness flags, or performance metrics.
class VidiController extends ChangeNotifier {
  VidiController({
    VidiPose initialPose = VidiPose.idle,
    int initialCount = 3,
    bool facingRight = true,
  })  : _pose = initialPose,
        _count = initialCount.clamp(0, 3),
        _facingRight = facingRight;

  static const String stateMachineName = 'Vidi';
  static const String poseInputName = 'pose';
  static const String countInputName = 'count';
  static const String facingRightInputName = 'facingRight';

  VidiPose _pose;
  int _count;
  bool _facingRight;

  StateMachine? _stateMachine;
  NumberInput? _poseInput;
  NumberInput? _countInput;
  BooleanInput? _facingRightInput;

  /// Current pose.
  VidiPose get pose => _pose;

  /// Current countdown value (3, 2, 1, or 0 for "Go").
  int get count => _count;

  /// Whether Vidi is facing left-to-right (`true`) or right-to-left (`false`).
  bool get facingRight => _facingRight;

  /// Attaches a Rive [StateMachine] and syncs all current inputs.
  void attachStateMachine(StateMachine stateMachine) {
    if (identical(_stateMachine, stateMachine)) return;
    _stateMachine = stateMachine;
    // Rive 0.14 deprecates SM inputs in favor of Data Binding, but the Vidi
    // rig spec explicitly uses state machine inputs: pose, count, facingRight.
    // ignore: deprecated_member_use
    _poseInput = stateMachine.number(poseInputName);
    // ignore: deprecated_member_use
    _countInput = stateMachine.number(countInputName);
    // ignore: deprecated_member_use
    _facingRightInput = stateMachine.boolean(facingRightInputName);
    _syncInputs();
  }

  /// Detaches the current [StateMachine] without disposing it (the view owns
  /// the Rive controller lifecycle).
  void detachStateMachine() {
    _stateMachine = null;
    _poseInput = null;
    _countInput = null;
    _facingRightInput = null;
  }

  void _syncInputs() {
    _poseInput?.value = _pose.index.toDouble();
    _countInput?.value = _count.toDouble();
    _facingRightInput?.value = _facingRight;
  }

  void _setPose(VidiPose nextPose) {
    if (_pose == nextPose) return;
    _pose = nextPose;
    _poseInput?.value = nextPose.index.toDouble();
    notifyListeners();
  }

  /// Updates [facingRight] from horizontal movement direction.
  void setFacingRight(bool value) {
    if (_facingRight == value) return;
    _facingRight = value;
    _facingRightInput?.value = value;
    notifyListeners();
  }

  // Event-style API — never accepts scores or correctness flags.

  /// Default quiet alive state on home and instruction screens.
  void idle() => _setPose(VidiPose.idle);

  /// App open and "Hello Vidi" mic check.
  void greet() => _setPose(VidiPose.wavingHello);

  /// Every instruction and prompt (replaces "Vidi is talking" label).
  void talk() => _setPose(VidiPose.talking);

  /// Throughout audio recording.
  void listen() => _setPose(VidiPose.listening);

  /// 3-2-1-Go countdown before an activity (`n` clamped to `0..3`).
  void countdown(int n) {
    final clamped = n.clamp(0, 3);
    final changed = _pose != VidiPose.countingDown || _count != clamped;
    _pose = VidiPose.countingDown;
    _count = clamped;
    _poseInput?.value = VidiPose.countingDown.index.toDouble();
    _countInput?.value = clamped.toDouble();
    if (changed) notifyListeners();
  }

  /// "Got your answer! Vidi is checking your answer."
  void think() => _setPose(VidiPose.thinking);

  /// Quiet answers or "please check the microphone" (Vidi's problem, never the child's).
  void didntCatch() => _setPose(VidiPose.didntCatchThat);

  /// Before starting and on "Try again".
  void encourage() => _setPose(VidiPose.encouraging);

  /// Well Done screens.
  void celebrate() => _setPose(VidiPose.celebrating);

  /// Directing attention to Next, story panel, or picture row.
  void point() => _setPose(VidiPose.pointing);

  /// Results wait ("Results are being prepared") and splash.
  void rest() => _setPose(VidiPose.resting);

  /// End of the whole screening.
  void farewell() => _setPose(VidiPose.wavingGoodbye);

  /// Reading activity instruction screen only (never during the activity).
  void read() => _setPose(VidiPose.reading);

  /// Save failures and scoring failures (calm concern).
  void reportProblem() => _setPose(VidiPose.somethingWentWrong);

  /// Resting on the current journey-map hub node.
  void perch() => _setPose(VidiPose.perched);

  /// Leaving a finished hub node.
  void takeOff() => _setPose(VidiPose.takeOff);

  /// Travelling along the hub path.
  void fly() => _setPose(VidiPose.flyingLoop);

  /// Holding position when a node unlocks or before movement starts.
  void hover() => _setPose(VidiPose.hovering);

  /// Arriving at the next hub node.
  void land() => _setPose(VidiPose.landing);

  /// Handing over a feather toward the top tray.
  void giveFeather() => _setPose(VidiPose.givingFeather);

  @override
  void dispose() {
    detachStateMachine();
    super.dispose();
  }
}
