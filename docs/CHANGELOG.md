# Changelog

## Unreleased

- One set of norns pages with and without a Grid: Canvas, Material, Lines, Intersections and Memory, with the gestures of debito. Grid pads keep their commands; pads and screen share page and voice.
- Keys and encoders change with a Grid too: K3 on Canvas generates instead of clearing (Clear is in Memory), E2/E3 on Lines and Intersections edit parameters instead of moving the line, and K2 resets on the beat.
- Play without a Grid. If none is connected at start, Anima opens stopped with a generated figure of up to four lines.
- Generate lines for a requested number of meetings per bar, forecast from their real timing, and place them on the beat.
- Fix: moving one line across others no longer leaves their silent steps switched on.
- Fix: `reset all` now restarts every line, each at its own next step. It used to miss lines at x1 and most slower ones, so doodles that use it will play differently. Original Animator playback is unchanged.
- Mark meetings on Canvas so they read at a glance: lines across the whole screen (`crosshair`) or a spreading square (`ripple`), chosen in EDIT > COMPOSITION.
- Open with a short poetic description and the credit to Animator by crim; the commands are in the documentation.
- Rewrite the detailed guide and the test notes for people using Anima for the first time.
- Rewrite the README around the two ways to play, with norns alone or with a Grid.
- Provide all documentation in English: walkthrough, detailed guide and verification notes.
- Add a 2.8-second opening clip, drawn from the real meetings of four Anima lines. Any key, encoder or Grid press skips it and keeps its normal action.

## Publication preparation

- Replace the composite screen guide with five separate 2:1 illustrations and expand each page's explanation.
- Keep save, load and original Animator import in SAVE/LOAD; remove the private development importer.
- Add an explicit statement of AI-assisted development and preserve original-author credits.

## 0.5.6

- Batch Grid and screen updates during doodle load and snapshot recall; send one complete frame when the operation finishes.
- Retire callbacks owned by the previous script and release the Grid handler safely during cleanup.

## 0.5.5

- Import original Animator projects, including original playback behavior for supported clock divisions, intersections, note articulation and output handling.
- Preserve imported original projects and add the `/5` and `/7` divisions in EDIT.

## 0.5.4

- Evaluate probability independently for each hit in a ratchet or intersection-retrigger burst, including the first hit.
- Keep burst spacing when individual hits are skipped; share each decision across chord notes and layered outputs.

## 0.5.3

- Add live LFO values and source labels to Lines and Intersections displays.
- Isolate sample-and-hold display reads from musical random decisions.

## 0.5.2

- Coordinate local and global freezes by destination; show held values in the interface.
- Add a 2 Hz freeze indicator and live effective values on Intersections.

## 0.5.1

- Organize modulation controls in one EDIT > LFO group with selectors for global and per-track oscillators.
- Allow ratchet counts from 0 to 4, with zero representing a rest when ratchet or retrigger is active.

## 0.5.0

- Add two independent LFOs per track, each with up to two destinations.
- Add parameter freeze gestures and session undo/redo for manual Grid and encoder edits.
- Add legacy format migration and preserve the three-page Grid workflow.
