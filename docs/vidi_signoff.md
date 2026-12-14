# Vidi Animations — Device Sign-Off Checklist

Target test devices: **Samsung M566B** and **Xiaomi 24094RAD4G** (test on the Xiaomi rather than an emulator for CPU/frame-rate checks).

## Device-Testable Sign-Off Items

- [ ] **Word Matrix**: Vidi is completely absent (no `VidiView` in the widget tree, no ticker, no motion) for the entire activity.
- [ ] **Story Reading**: Vidi is completely absent for the entire activity.
- [ ] **Rapid Naming**: Vidi is completely absent for the entire activity.
- [ ] **No performance reaction**: No pose anywhere reacts to whether an answer was right or wrong (no sad, frowning, slumped, or crossed-wing poses).
- [ ] **Didn't catch that**: Reads clearly as Vidi's problem (wing cupped to ear, leaning closer, apologetic), never the child's — verified with someone who has not seen the brief.
- [ ] **Reduce motion**: With system "Remove animations" / `MediaQuery.disableAnimations` enabled, every animation falls back to a static pose and hub flight + feather delivery jump straight to the end state.
- [ ] **Hub flight timing & skip**: Post-activity flight on the journey-map hub completes in under 1 second (~850 ms) and any tap skips straight to the end state (`perched` on next node, feather delivered).
- [ ] **Primary button never blocked**: The primary action button remains tappable at all times while any animation plays (never wrapped in `IgnorePointer` or delayed).
- [ ] **Legibility at 48 px and 300 px**: Vidi's silhouette reads clearly at ~48 px on a hub card/node and at ~300 px on a celebration screen.
- [ ] **Both flight directions**: Flight looks natural left-to-right and right-to-left (second view), including on doubling-back sections.
- [ ] **Bank, do not rotate**: Vidi tilts subtly into turns (clamped within ±15°) and never appears sideways or upside down on steep curves (such as Spelling -> Letter Identification).

## Performance & Build Checks

- [ ] **APK size before and after**: Record release APK size before and after adding `rive` + `assets/rive/vidi.riv`.
- [ ] **Frame rate on Xiaomi**: Profile hub flight sequence on Xiaomi 24094RAD4G (target smooth frames with no jank).
- [ ] **Primary button latency**: Confirm on Xiaomi 24094RAD4G that the primary button is immediately responsive during flight and celebration.
