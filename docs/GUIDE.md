# Anima 0.5.6: detailed guide

## Update 0.5.6: Grid lock-up while loading

Replace only `dust/code/anima/` with the folder from this archive. Keep `dust/data/anima/`: doodles and PSETs you have already saved remain usable. Leave the old version first. If the Grid is already in an inconsistent state, disconnect and reconnect it once, then start the new Anima from SELECT and recall the doodle that caused the problem.

Loading a doodle and recalling a snapshot now send a single complete update, which avoids the burst of frames while parameters are being read. Changing script explicitly releases the Grid callback. The three Grid pages, presses, key combinations and playback do not change. The mode chosen and saved in `COMPOSITION > playback` remains valid.

Anima extends Animator with per-track LFOs, freeze and undo/redo. The local test suite covers software behavior; check your own hardware setup before using it live.

## Installation and earlier doodles

1. Extract the ZIP and copy the **anima** folder into `dust/code/` with Maiden. The main file must end up at `dust/code/anima/anima.lua`.
2. If you are updating an earlier version of Anima, replace only `dust/code/anima/` and keep `dust/data/anima/`.
3. Load **anima** from the SELECT menu.
4. In PARAMETERS > EDIT > SAVE/LOAD, choose **load Animator original** to open one of your earlier saves. Its `.pset` must sit next to the `.doodle`.
5. Save with **save doodle**: the copy is written to `dust/data/anima/`. The original pair of files stays in the Animator folder.

The format includes the configuration and activation of the LFOs for every snapshot. In old doodles the new LFOs start switched off. n.b., MIDI and Crow assignments stay as they were saved. The sound parameters of n.b. voices remain shared between snapshots.

## Importing a doodle from the original Animator

EDIT > SAVE/LOAD includes **load Animator original**, which opens `dust/data/animator/`. The `.pset` must sit next to the `.doodle`, with the same name. When you save after importing, Anima creates its own pair of files without changing the source.

The import recovers lines and snapshots. It uses the rates and intersections recorded in the snapshot arrays, even when Animator's loader has overwritten the old internal copies of the tracks. Anima's extensions start neutral: forward direction, no mute or solo, chance and ratchet off, no additional transposition, per-track LFOs off and without targets.

The imported project uses **EDIT > COMPOSITION > playback = Animator original**. The screen shows `ORIG`. This mode preserves:

- the exact divisions, including **/5 and /7**;
- the cumulative octave and the shared mute of the whole crossing;
- the original resets, channels, duplicate note suppression and note limit;
- the original velocity ranges and random note durations;
- the original note release, even when notes overlap.

The seven rate pads on the Grid stay as they are. `/5` and `/7` are available in EDIT and shown on the screen; with these values, none of the seven pads indicates the selected rate.

To use per-track LFOs, chance/ratchet and the new intersection responses, choose **playback = anima**. This changes intersection behavior and articulation, so keep `Animator original` for a faithful comparison. The per-track velocity and duration controls apply in Anima playback; original mode uses the ranges recovered from the old `.pset`.

The synth remains **MollyThePoly**. Its timbre and global effects are read from the `.pset` and shared by the whole doodle. A `.doodle` alone does not contain the timbre. Tempo and clock source can be recovered only if they were actually present in the save.

## Grid pages

Hold the corner **(16,8)** and choose:

- **(13,8):** Canvas;
- **(14,8):** Lines;
- **(15,8):** Intersections.

Release the pads. The corner alone does not change page. While it is held, the three selectors take priority over undo and over the controls of track 8.

Bottom row of the **Canvas**:

| Pad | Function |
| --- | --- |
| 1–8 | Snapshots |
| 9 | Empty |
| 10–11 | Two sequences of snapshot recalls |
| 12 | Empty |
| 13 | Undo |
| 14 | Empty |
| 15 | ALT |
| 16 | Page navigation |

To overwrite a snapshot, **hold ALT (15,8) and press its pad**. Then save the doodle to keep it on disk.

The two patterns record the order and timing of snapshot recalls: press an empty pattern, recall snapshots, then press the pattern again to finish recording and start the loop. Further taps stop and restart it. The old slots 3–4 are preserved in imported data but cannot be reached from the new Grid layout.

## Undo and redo

On the Canvas, press **(13,8)** to undo. **ALT + (13,8)** restores the undone edit. The pad is lit when an operation is available in the chosen direction.

The history holds up to 16 manual edits: creating and deleting lines, switching steps, clear and moves. One continuous encoder movement is grouped. The clock and LFOs add no operations. Restoring a deleted line also restores its assignments; on the remaining tracks, any later changes made in the menu are kept.

Recalling a snapshot or loading a doodle empties the history. Undo does not recover an overwritten snapshot and does not change n.b. timbres. The history lasts only for the current session.

## Lines, Grid page 2

Each row corresponds to its track:

| Column | Function |
| --- | --- |
| 1 | Tap: mute. Long press: solo |
| 2–5 | Forward, reverse, pendulum, random |
| 6 | Tap: ratchet. Long press: freeze its modulated value |
| 7 | Tap: probability. Long press: freeze its modulated value |
| 8 | Separator |
| 9–15 | ×2, ×1, ÷2, ÷3, ÷4, ÷6, ÷8 |

Below the title `LINES`, the screen has five rows:

1. Movement and current rate. `MUTE` and `SOLO` appear only when active.
2. The track's output; for n.b. the selected voice appears too, for example `n.b.: fluid 1` or `n.b. + MIDI: fluid 1`.
3. Probability with its source `BASE`, `LFO` or `HOLD`, and `off` when it applies.
4. Ratchet with its source `BASE`, `LFO` or `HOLD`, and `off` / `INT` when they apply.
5. In grey, only the other LFO targets assigned to the track: **O** = octave, **T** = transposition in semitones, **L** = note duration in milliseconds, **V** = velocity. Example: `O+1 T-12 L120 V96`. An asterisk marks a frozen value, for example `O+1*`. If there are no such active targets, the row stays empty.

Voice names that are too long are shortened with `...` to stay on the screen.

A long press takes about **450 ms**, as for solo. It locks or unlocks the value and stays in effect after release. A tap keeps its usual behavior, and a long press does not also perform the tap. The freeze takes effect at 450 ms and holds the value of the last sampled step. It does not switch probability or ratchet on by itself: their switches remain separate. Retrigger at intersections is activated independently, as explained below.

## Intersections, Grid page 3

| Columns | Function |
| --- | --- |
| 1–5 | Octave up, octave down, added fifth, triad, seventh chord |
| 6 | Unlit separator |
| 7–12 | Mute, retrigger, reverse, reset self, reset others, reset all |
| 13 | Empty |
| **14** | **Tap: track LFO on/off. Long press: freeze all its targets** |
| 15 | Hold to show the drawing of that single track on the norns screen |

Available pads are dim and the selected action is bright. Press a selected action again to switch it off: there is no "none" pad. Empty rows stay dark. **Active: full, steady brightness**, like the other selected pads. **Frozen: a clear on/off blink, twice per second**, independent of the clock and also present when stopped. Off and not frozen: dim. The blink marks a frozen value even if its use is switched off; the screen then shows `off`. LFO pad 14 blinks when at least one of the track's targets is frozen.

The preview on column 15 keeps the drawing visible during playback while intersections can still be edited on the Grid. E1 selects the track and E2/E3 move it. On the Canvas, E2/E3 move all the lines.

The last rows of the screen show information about the selected track:

- `LFO ON`, `LFO off`, or `LFO HOLD 1/2`: one target frozen out of two assigned. The count refers to distinct parameters, not to the number of oscillators.
- A row such as `/3  P75%  R2`: the LFO's current rate, probability and ratchet, or the base values if they are not modulated. `Poff` and `Roff` mark controls that are switched off; `R2 int` means retrigger only at intersections, with two repeats.
- `LFO ON no targets` means that the master is on but there is no active target. A long press in this state does not create a false freeze.

On both pages the numbers follow the LFO **in real time**, with a visual refresh of about 10 times per second, independent of the track's rate. Frozen values stay still while the others keep changing. LFOs in free seconds remain visible even when stopped; synchronized ones follow the norns clock when it advances.

The readings show the current point of the wave, while notes are still sampled at step boundaries. With slow rates, the visible value can therefore run ahead of the next note's value. Freeze still holds the value of the last sampled step, so it keeps the articulation you heard. Refreshing the display does not alter notes, probability or the Grid blink.

## Setting up the LFOs

EDIT has a single **LFO** section that brings all oscillators together. At the top, choose:

- **section = general LFO:** the two original LFOs that move all lines on X/Y;
- **section = track 1 … track 8:** the LFOs of a single track;
- **oscillator = LFO 1 or LFO 2:** the oscillator to configure.

The menu shows only the controls for the current choice. Changing section or oscillator neither stops nor changes the other LFOs. Groups TRACK 1–8 keep the track parameters, with no further LFO groups in the main list. When you choose a track, you find:

- **LFO master:** the same switch as pad 14 on Grid page 3;
- two independent LFOs, each with its own `enabled`;
- shape: sine, triangle, ramp up, ramp down, square, sample & hold;
- time: `clock beats` or `free seconds`;
- cycle length in beats or seconds;
- two targets per LFO, with independent Min/Max limits.

The targets are probability, velocity, duration in ms, rate, octave, transposition in semitones and ratchet count. **Ratchet/retrigger ranges from 0 to 4:** when active, 0 is a rest, 1 a single note and 2–4 the number of repeats. Zero is also available in the LFO's Min/Max limits, and it applies to the intersection retrigger action too. The line keeps advancing during rests. If ratchet is off, the step plays normally even with a stored value of zero. For rate, the limits show the musical divisions directly. Octave is an additional shift on top of the track's transposition.

### Ratchet: pad, manual value and LFO

This table assumes that the intersection `retrigger` action is not active, and that an enabled LFO is actually assigned to `ratchet repeats`:

| Ratchet pad (Grid page 2) | LFO on ratchet | Result |
| --- | --- | --- |
| Off | Off | A normal note, no ratchet |
| On | Off | Uses `ratchet repeats` from EDIT > TRACK |
| On | On | Uses the LFO value between Min and Max, replacing the manual value |
| Off | On | A normal note: the LFO does not switch ratchet on |

Example: EDIT ratchet = 3, LFO Min 1 / Max 4. With the pad on and the LFO active, 1–4 repeats are used, **not 3 plus the LFO value**. Switching off the LFO master, or disabling the last assignment to ratchet, returns to the manual 3. Min 0 introduces rests. Freeze holds the sampled number until it is released; it does not switch the master off.

**Explicit exception: `retrigger` on page 3 is an independent action.** At a crossing it uses the same number of repeats (manual, modulated or frozen) even when continuous ratchet on page 2 is off. To exclude both forms of ratchet, switch off the pad on page 2 and deselect `retrigger` on page 3. If the pad is on, the crossing does not add a second burst: it uses the current number once.

### Chance on individual repeats

With chance and ratchet active, probability is evaluated **separately for each strike of the burst**, including the first. A skipped first strike does not cancel the following ones. Example: ratchet 4, chance 50% → zero to four strikes can sound, two on average over many bursts. Skipped places stay silent: the rhythm is not compressed and later notes keep their position.

- Chance off: every repeat passes.
- Chance 0%: no strikes. Chance 100%: every strike.
- Without ratchet: the normal probability decision for the step applies.
- The same rule covers intersection retrigger, with the continuous ratchet pad off.
- Each strike of a chord shares one decision for all its notes. The two outputs of a combination, such as n.b. + MIDI, also pass or skip together.

If chance is modulated, the percentage sampled **at the start of the step** is used, with a new draw for each repeat. The LFO does not resample the percentage in the middle of the burst. Later changes to EDIT, LFO master or freeze apply to the following steps. Freezing chance locks the percentage, while the outcomes stay random.

Intersections are resolved at the start of the step: with ratchet/retrigger active and chance between 1 and 99%, the line takes part in the crossing and probability then filters the strikes. Skipped repeats do not retroactively cancel the intersection's actions. A chance already at 0% instead excludes the line before the crossing, without using up the note limit.

The two LFOs can control up to four parameters. If you assign the same target more than once, the last assignment in menu order wins. To begin with, it is best to assign different targets.

In a new project LFO 1 is set to enabled, LFO 2 is disabled, all targets are `none` and the master is off. Switching the master on produces no change until you choose a target.

### First try: probability and ratchet

1. Create a line with active steps.
2. In EDIT > LFO choose `section = track 1`, `oscillator = LFO 1`, then `shape = triangle`, `time = clock beats`, `cycle beats = 8`.
3. Set target 1 to `probability %`, Min 20 and Max 100.
4. Set target 2 to `ratchet repeats`, Min 0 and Max 4: the cycle will also include silent steps. To avoid rests, use Min 1.
5. On Grid page 2, switch on probability and ratchet for track 1.
6. On Grid page 3, press **(14,1)** to switch modulation on.
7. On Grid page 2, hold the probability pad **(7,1)**: probability locks while ratchet keeps moving. Another long press resumes probability.
8. On Grid page 3, a long press on **(14,1)** freezes all targets; repeat it to resume them. A tap switches modulation off and returns to the base values.

To try rate and octave, select `oscillator = LFO 2` in the same track section and set enabled, target 1 rate with range ×1–÷8, and target 2 octave between −1 and +1. Use a different cycle for independent movements.

### What is frozen and saved

Freeze holds the sampled value for the track; it does not stop the other targets. The local and the general freeze act on the same per-parameter lock: you can release ratchet from its own pad even after freezing it with pad 14. If only some targets are frozen, a long press on 14 also freezes the rest without changing those already locked; when all are frozen, a long press on 14 releases them all. Unassigned parameters are never frozen.

Removing the last active assignment to a parameter releases its freeze, even when stopped; assigning it again does not bring the old lock back. Changing Min/Max while frozen leaves the value locked until you release it. Freezing probability holds the percentage, not a sequence of outcomes: at 50%, each step still gets a new random decision. The oscillators keep running behind the freeze, so releasing it rejoins the current phase. Synchronized cycles follow the norns clock position, free ones the system's elapsed time.

Musical values are sampled at step boundaries. The division stays fixed for a whole interval and each ratchet burst keeps its own articulation. Switching something on or changing a parameter may therefore wait for the end of the current interval.

LFOs do not overwrite manual values. Master off restores the base values from the following steps. Snapshots save the configuration, ranges and switches of the LFOs. Freeze is temporary: recalling a snapshot, loading and structural edits to the lines clear it. It is not saved as a timbre or as a new base value.

The two global X/Y LFOs from the earlier Animator are in the same EDIT > LFO section: choose `section = general LFO`, then LFO 1 or LFO 2. Doodles do not recall which section the menu shows; they do preserve every oscillator's configuration, including those not visible. Selective snapshot recall is postponed.

## Outputs and compatibility check

n.b., MIDI, the internal synth, the two combinations with MIDI, Crow in fixed pairs, `crow cv (original)`, JF and ER-301 remain available. Outputs keep their own characteristics: for example, velocity and duration do not change the fixed pulse of original Crow. Anima does not reconfigure a clock coming in on Crow 1.

After your first try, save two snapshots with different LFO configurations, save the doodle, reload the script and check the recall. Also try undo/redo, and navigation while holding a control of track 8. Local tests cover these paths with the real norns parameters and simulated devices; the response of your instrument and your installed voices still has to be confirmed.
