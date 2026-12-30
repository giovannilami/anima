# Local verification: Anima 0.5.6

134 scenarios passed with Lua 5.3 and the real norns ParamSet.

- 17 snapshots, persistence of settings and assignments.
- 12 Grid pages, preview, lighting, navigation, nested updates and protection from the callbacks of a previous script.
- 9 playback/intersections, including retrigger=0 rests that use up no notes or Crow voices.
- 4 robust saves and handling of write errors.
- 10 modulation: ranges, sampling, local/general freeze, removal of targets, zero and snapshot recall.
- 3 LFO menu, with the original norns EDIT menu.
- 7 undo/redo and gestures.
- 18 timed simulations of freeze, playback, outputs and screen (details below).
- 29 routing/release on simulated destinations.
- 2 full starts with simulated n.b. present and absent, including cleanup of the visual timer.
- 6 additional checks through the full start: loading eight-track doodles, fast snapshot recalls and release of the Grid connection, each with n.b. present and absent.
- 3 cleanup and handling of old timers.
- 1 handling of the two patterns and preservation of the old slots.
- 7 comparisons of Crow output with the original Animator code.
- 4 original import: exact divisions, neutral controls, original intersection/articulation algorithm and recall between two pulses.
- 2 original imports through the full start: save, reload and return to an Anima doodle, with n.b. present and absent.

## Grid fix while loading (0.5.6)

The log from the instrument reports incomplete libmonome writes and `Resource temporarily unavailable` during `pset >> read`. The test with the real ParamSet reproduces 280 Grid frames in a single load when many settings change. Each parameter action could publish an intermediate page; an interrupted USB write can explain the inconsistent lighting and the need to reconnect the device. The later error `no entry for arc 6` does not show that Anima was using an Arc.

Doodles and snapshots now apply the same musical actions inside an update that temporarily suspends Grid, screen and count. A frame is published only on completion, with the snapshot already selected. The lock can be nested and is released even if an action raises an error; it does not roll parameters back after an error. Changing script disables the old callbacks and detaches only the Grid handler owned by Anima.

The simulation ran 40 loads with many changed parameters and 40 alternating recalls of snapshots 1/8, on eight tracks, with n.b. both present and absent. Each load and each snapshot press publishes exactly one complete frame; releases keep the normal redraw. The same anti-burst checks fail on the 0.5.5 code and pass on 0.5.6. All transmitted coordinates are checked to be within 16×8 and levels within 0–15. The end of the script and recovery of the lock after an error are also verified.

This simulation measures the calls the code actually sends to the Grid, not a physical USB device. Recovery of the connection after interrupted writes, and the preset modified on norns, still need a test on the instrument. Layout, gestures, assignments, LFOs and musical rules do not change.

## Defects reproduced before the fix

In 0.5.1, a general freeze also made unassigned probability appear frozen, the local pad did not release a ratchet frozen by the general one, and a master without targets still reported a successful freeze. The three reproductions fail on 0.5.1 and pass with the fix. There is now a single locked value per target, shared by the two gestures.

## Simulations with virtual time

These use the project's real Animator, ParamSet, Grid, LFO module, output queue and UI. Time, physical devices and timers are simulated. Presses really cross the 450 ms threshold while playback continues.

| Test | Verified outcome |
| --- | --- |
| 72 combinations: 6 shapes × 45/120/240 BPM × x2/x1 × free/synchronized time | The sampled ratchet stays identical during freeze, including zero; release does not change the EDIT value |
| Slow /8 step | The value of the last step is frozen, which differs from the wave's instantaneous point |
| Ratchet freeze, then general, then local release | Ratchet resumes and velocity stays frozen; no hidden priority |
| Two LFOs on ratchet | The last assignment wins; freeze keeps the final result |
| Real repeat queue | Each complete burst emits exactly three notes when the value 3 is frozen |
| Ratchet pad on/off, LFO on/off, manual value change | The LFO value replaces the manual one; pad off prevents continuous ratchet |
| Intersection retrigger with ratchet pad off | It remains an independent action; deselecting it returns to a single note |
| Probability frozen at 50% | The percentage is fixed, outcomes keep varying; with the control off, every step passes |
| Blink at 45 and 240 BPM and when stopped | Alternates 15/0 at 2 Hz; active without freeze = 15; off without freeze = 2 |
| Canvas and page selector | The visual timer does not redraw these views and adds no flicker to navigation |
| Screen | Five Lines rows with output/voice, flags only when active and a grey footer with O/T/L/V; HOLD count and page 3 readings |
| Timer refresh with playback stopped | Values change even without notes or encoders, without altering musical samples or sending Grid frames; no refresh on Canvas, navigation or preview |
| Freeze during live reading | Frozen values stable, other values moving; the last musical sample stays frozen |
| Display open/closed comparison: 6 shapes × 2 time modes | Notes, times, velocity and the next random draw are identical, including sample & hold |
| Navigation during a press and change of parameter owner | No leftover freeze or tap; the visual timer closes without stopping the output one |

## Original compatibility

The comparison uses `count()` from the original checkout without modifying its playback. The reference sequences are built by applying the saved `divs` and `intersects` arrays, to avoid reproducing the old loader's error. Notes, channels, velocity, frequencies, note-offs, playheads, counters and resets are compared for 512 original pulses per scene.

Frequency is compared to the microhertz; the output queue keeps its own 5 ms resolution. The small numerical differences in the MIDI→Hz formula do not change the note. The random draws used by articulation match. Checking the physical sound still requires norns and the installed engine.

The tests can take an external `.doodle`/`.pset` pair and converted copies, to compare projects without including personal data in the code or in the script's archives.

## Chance per ratchet strike

Eight new scenarios verify the change with the real playback and queue:

- On all 10 outputs, from the internal synth to original Crow, the decision sequence skip/play/skip/play performs four draws and two strikes.
- A skipped first strike lets those at +1/4 and +3/4 of the step sound, without compressing the intervals or removing the whole burst.
- Triads and n.b./internal + MIDI combinations share each decision and keep complete chords on both destinations.
- Chance at 0%, 100% and off keeps rests, full playback and bypass.
- Track stop, panic and cleanup also cancel future draws.
- LFO, freeze and manual changes during a burst keep its sampled percentage; the following step applies the new value.
- Intersection retrigger applies chance per strike even with continuous ratchet off: two triads pass and two are skipped.
- Zero chance does not use up the note limit or the other line's Crow assignment.

The width of the longest strings was also checked with the real `norns.ttf` font at 8 px: movement with MUTE/SOLO, combined outputs, probability, ratchet, Intersections readings and all four additional frozen values fit in the 120 px available (measured maximum: 102 px). Longer n.b. names are shortened using the display's own measurements.

The 72 combinations are part of one of the 18 timed scenarios and are not added to the total of 134. The syntax of all Lua files is checked separately.

These checks do not replace an audio, MIDI and Crow test on the instrument. n.b. voices and devices are simulated. The EDIT menu is the real norns code, exercised with a simulated screen and encoders.
