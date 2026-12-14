# Vidi Character Rig — Illustrator & Rive Brief

## Goal
Redraw **Vidi**, the green parrot mascot for **SpecialVidhya** (a child-facing reading screening app), as **one rigged vector character** in Rive — not a folder of separate pose drawings.

## Character Consistency & Guardrails
- **Match the existing Vidi**: Keep the exact silhouette, proportions, and friendly palette children already recognise (green body/head, white belly, yellow beak, orange-and-gold crest, blue/yellow/orange wing feathers, orange feet, pink cheeks, bright blue eyes).
- **Never sad or disapproving**: Vidi never reacts to right/wrong answers. Avoid frowns, tears, crossed wings, or slumped postures. Even *"Didn't catch that"* (wing cupped to ear) and *"Something went wrong"* must look calm and apologetic on Vidi's part, never blaming the child.

## Deliverable Format
- **True vector artwork** rigged in **Rive** (`.rev` source file + exported `vidi.riv`).
- **One rig** producing all 20 poses (14 core screening poses + 6 journey-map flight poses) via a single `"Vidi"` state machine, plus a reusable blink-and-breathe micro-loop layer.
- **Second view for opposite flight direction**: Include a proper right-to-left view (do not rely on mirroring the left-to-right rig).

## Required Separate, Plainly Named Layers
- `head` and `crest` (crest feather on its own layer)
- `beak_open` and `beak_closed`
- `wing_left` and `wing_right` (each with at least one joint so it can bend)
- `eye_left_open`, `eye_left_half`, `eye_left_closed`
- `eye_right_open`, `eye_right_half`, `eye_right_closed`
- `body`, `tail`, `foot_left`, `foot_right`

## Technical Requirements
- **Named colour variables**: Store all colours as Rive variables, not baked fills, so palette tweaks happen in one place.
- **Scale check**: Verify the silhouette reads clearly at **48 px** (hub card) and **300 px** (celebration screen) before sign-off.
- **Source delivery**: Deliver the editable Rive source file alongside the exported `.riv` asset.
