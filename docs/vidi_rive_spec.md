# Vidi Rive Rig Specification (`assets/rive/vidi.riv`)

Drop the exported runtime file at `assets/rive/vidi.riv`. No Flutter code changes are required when replacing the placeholder.

## State Machine & Inputs

- **State Machine Name**: `Vidi`
- **Inputs**:
  - `pose` (**Number**, integer values `0..19` matching `VidiPose.index`)
  - `count` (**Number**, `3`, `2`, `1`, `0` where `0` = `"Go"` forward point)
  - `facingRight` (**Boolean**, `true` for left-to-right, `false` for right-to-left)

## Required Named Layers

Use these exact plain layer names (renaming later breaks animation targets):

- `head`
- `crest` (crest feather as its own layer)
- `beak_open`
- `beak_closed`
- `wing_left` (with at least one joint so it can bend)
- `wing_right` (with at least one joint so it can bend)
- `eye_left_open`
- `eye_left_half`
- `eye_left_closed`
- `eye_right_open`
- `eye_right_half`
- `eye_right_closed`
- `body`
- `tail`
- `foot_left`
- `foot_right`

## Blink-and-Breathe Micro-Loop

- Build a **separate additive/parallel layer** in the `"Vidi"` state machine for a subtle blink (`eye_*_open -> half -> closed -> open`) and gentle chest/body breathe loop.
- Reused across `idle`, `listening`, `perched`, and calm poses (disabled automatically by Flutter when `MediaQuery.disableAnimations` is true).

## Opposite Flight Direction (Second View)

- Include a dedicated **right-to-left view** driven by `facingRight == false` rather than a naive horizontal mirror of the left-to-right rig (asymmetrical crest, lighting, and wing overlap must read cleanly in both directions).

## Colours as Named Variables

Define palette colours as named Rive variables (not baked into shapes) so the theme can be adjusted in one place:

| Variable Name | Reference Hex | Usage |
| :--- | :--- | :--- |
| `body_green` | `#69D193` | Head, body, shoulders |
| `body_dark_green` | `#39A96B` | Body rim / shading |
| `belly_white` | `#FFFFFF` | Belly & eye sclera |
| `beak_yellow` | `#FFCC00` | Upper beak |
| `beak_shadow` | `#F0A500` | Lower beak |
| `crest_orange` | `#FF5A1F` | Primary crest feather |
| `crest_gold` | `#FFC300` | Secondary crest feathers |
| `wing_blue` | `#1982C4` | Mid-wing feathers |
| `wing_yellow` | `#FFD100` | Outer wing tips |
| `wing_orange` | `#FF9F1C` | Lower wing accent |
| `foot_orange` | `#FF9F1C` | Feet |
| `cheek_pink` | `#F7A1B5` | Cheek blush |
| `iris_blue` | `#0077CC` | Eye iris |

## Pose Table (`pose` Input Index -> State)

| `pose` | Enum Name | Playback | Notes |
| :---: | :--- | :--- | :--- |
| 0 | `idle` | Loop | Alive but quiet; blink & breathe only |
| 1 | `wavingHello` | Loop / One-shot | Greeting, invitation to speak |
| 2 | `talking` | Loop | Beak moving, one wing gesturing |
| 3 | `listening` | Loop | Head tilted, leaning slightly in; calm (can run for minutes) |
| 4 | `countingDown` | Driven by `count` | 3 feathers -> 2 -> 1 -> forward point on `0` ("Go") |
| 5 | `thinking` | Loop | Looking up, wing to chin; work in progress |
| 6 | `didntCatchThat` | One-shot -> Hold | Wing cupped to ear, leaning closer; Vidi's problem, never disappointed |
| 7 | `encouraging` | One-shot -> Hold | Wing raised, warm |
| 8 | `celebrating` | One-shot -> Hold | Wings up, small hop |
| 9 | `pointing` | One-shot -> Hold | Clear directional point |
| 10 | `resting` | Loop | Eyes closed, perched; patient, not asleep-and-gone (up to 15 min) |
| 11 | `wavingGoodbye` | One-shot -> Hold | Warm farewell |
| 12 | `reading` | Loop | Holding a small book (instruction screen only) |
| 13 | `somethingWentWrong` | One-shot -> Hold | Calm concern; never upset or blaming child |
| 14 | `perched` | Loop | Feet gripping hub node; blink & breathe |
| 15 | `takeOff` | One-shot | Small crouch, then push (2-3 beats max) |
| 16 | `flyingLoop` | Loop | Seamless wing cycle; must read clearly at ~60 px |
| 17 | `hovering` | Loop | Holding position, wings beating |
| 18 | `landing` | One-shot | Wings spread/braking, feet reaching, folding into perched |
| 19 | `givingFeather` | One-shot | Holding out a feather toward the top tray |

## Sign-Off & Delivery

- Check silhouette legibility at **48 px** (hub card) and **300 px** (celebration screen) before export.
- Deliver **both** the editable Rive source file (`.rev`) and the compiled runtime asset (`vidi.riv`).
