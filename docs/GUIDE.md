# Anima guide

This guide explains in detail how Anima works: notes, time, meetings, LFOs, snapshots, outputs and saving. You don't need to read it all before playing. To install Anima and get to know its pages, start from the [readme](../README.md); for a guided first session, from the [walkthrough](../WALKTHROUGH.md).

- [Notes and scale](#notes-and-scale)
- [Time and direction](#time-and-direction)
- [Meetings](#meetings)
- [Chance and ratchet](#chance-and-ratchet)
- [LFOs](#lfos)
- [Generating a figure](#generating-a-figure)
- [Snapshots, sequences and undo](#snapshots-sequences-and-undo)
- [Outputs](#outputs)
- [Saving and loading](#saving-and-loading)
- [Importing from Animator](#importing-from-animator)
- [If you hear nothing](#if-you-hear-nothing)

Controls are on the norns pages, on the Grid or in **PARAMETERS > EDIT**. Pad coordinates are (column, row), counted from the top left.

## Notes and scale

Every cell of the plane has a fixed note. Moving right climbs one scale degree per column, moving up climbs three degrees per row. The note of a step therefore depends on where the line is.

In **EDIT > COMPOSITION** you choose:

- **scale:** the scale of the whole plane.
- **global transpose:** from −12 to +12 semitones.
- **max notes:** how many notes can start at the same instant, from 1 to 10. It starts at 6.
- **slop:** a random delay for each note, up to the chosen number of milliseconds. It makes the playing less rigid.

Each voice also has its own transposition, from −48 to +48 semitones, on the Lines page.

## Time and direction

Anima follows the norns clock. Each line advances at its own **rate**: `x2`, `x1`, `/2`, `/3`, `/4`, `/6`, `/8`, `/5`, `/7`. The first seven have a pad on the Grid. `/5` and `/7` are chosen from the screen or from EDIT, and then no rate pad is lit.

The **direction** can be:

- `forward`: from the first step to the last, then over again.
- `reverse`: the other way round.
- `pendulum`: back and forth.
- `random`: any step.

A tap on **K2** returns the voice to its first step; on Canvas, with `all`, it returns every voice. During playback the return happens on the beat. In Material K2 switches the step on or off, so go to another page to realign.

Lines with different lengths or rates shift against one another. This is how meetings change over time without you touching anything.

## Meetings

A meeting happens when two or more lines play the same lit cell at the same instant. A line that is muted, excluded by a solo or set to output `off` takes no part.

Each voice has one harmonic response and one rhythmic response. You choose them on the Intersections page or on the Grid, and they can be combined.

| Harmony | What happens to the note |
| --- | --- |
| **octave up / down** | It moves up or down one octave |
| **fifth** | A fifth is added |
| **triad** | It becomes a triad: `major`, `minor`, `diminished` or `sus4` |
| **seventh** | It becomes a seventh chord: `maj7`, `min7` or `dominant 7` |

| Rhythm | What happens to the line |
| --- | --- |
| **mute** | It stays silent at that meeting |
| **retrigger** | It repeats the note, as many times as the ratchet says |
| **reverse** | It turns back; with `random` this has no effect |
| **reset self** | It starts again from its first step |
| **reset others** | It makes the other lines of the meeting start again |
| **reset all** | It makes every line start again |

Chords are built on the cell's note with fixed intervals, so they can leave the scale.

Canvas marks every meeting for about half a second. In **EDIT > COMPOSITION > meetings on screen** choose `crosshair`, two strokes across the screen, or `ripple`, a square that spreads.

## Chance and ratchet

**Chance** is the probability that a step sounds. **Ratchet** is the number of strikes the step is divided into, from 0 to 4. With 1 the step plays normally, with 0 it is silent. Each has a value and a switch: you can prepare the value and switch it on when you need it.

- On the Lines page, E3 changes the value and switches it on, K3 switches it on or off.
- On the Grid, on the Lines page, column 6 is ratchet and column 7 is chance.

Used together, chance applies to each strike. With ratchet 4 and chance 50%, anything from zero to four strikes can sound, and skipped ones leave a gap without moving the others. The notes of a chord pass or skip together.

The retrigger of meetings uses the same number of strikes, even when ratchet is off. On the screen this appears as `2 int`. If ratchet is already on, the meeting does not add a second burst.

## LFOs

### Each voice's LFOs

Each voice has two LFOs, and each can move up to two targets: probability, velocity, length, rate, octave, transposition and ratchet.

You set them up in **EDIT > LFO**:

1. With `section` choose the voice, from `track 1` to `track 8`.
2. With `oscillator` choose LFO 1 or LFO 2.
3. Set shape, time and cycle length. Time can follow the clock, `clock beats`, or run by itself, `free seconds`.
4. Choose `target 1` and `target 2`, with a minimum and a maximum for each.
5. Switch on `LFO master`.

The shapes are `sine`, `triangle`, `ramp up`, `ramp down`, `square` and `sample & hold`. The menu shows only the chosen LFO; the others keep working.

You can also switch the master on from the Intersections page or from column 14 on the Grid. Until you choose a target, switching it on changes nothing.

**A first experiment.** On `track 1`, LFO 1:

1. Choose `triangle` and a cycle of 8 beats.
2. Assign `target 1` to `probability %`, from 20 to 100, and `target 2` to `ratchet repeats`, from 1 to 4.
3. Switch on `LFO master`.
4. On the Lines page, switch on chance and ratchet for the first voice.

The line thins out and thickens every 8 beats.

### How they behave

- The LFO **replaces** the manual value, it is not added to it. Switch it off and the earlier value returns.
- The value is read at the start of each step. The screen shows the wave in real time, so it can run ahead of the next note.
- An LFO on chance or ratchet does not switch them on: their switches stay separate.
- If two targets point to the same parameter, the last one in menu order wins.
- Octave is added to the voice's transposition.

On the Lines page `LFO 62%` marks a moving value. The other active targets appear at the bottom: **O** octave, **T** transposition, **L** length in milliseconds, **V** velocity.

### Freeze

Freeze stops a moving value and holds it until you release it. The other values keep moving.

| What to freeze | On the Grid, press for about half a second | On norns |
| --- | --- | --- |
| Ratchet | Lines, column 6 | Grid only |
| Chance | Lines, column 7 | Grid only |
| All the voice's targets | Intersections, column 14 | Intersections, `LFO hold`, then K3 |

Repeat the gesture to release. A frozen value blinks on the Grid; the screen shows `HOLD`, or an asterisk next to the letter. `LFO hold 1/2` means that one target out of two is held.

Freeze is temporary. Recalling a snapshot, loading a doodle or changing the lines clears it.

### The general LFOs

With `section = general LFO` you find two more LFOs, which move the whole figure horizontally, `All Move X`, or vertically, `All Move Y`. Each has shape, depth, offset and frequency. Since all lines move together, the notes change and the meetings do not.

## Generating a figure

On Canvas, a tap on **K3** creates a new figure with `all`, or a single line if you have chosen a voice. Anima looks for lines that really meet, works out how often they will, and keeps the result closest to what you asked for. During playback the figure enters on the beat.

In **EDIT > GENERATE** you decide how it searches:

| Item | What it decides |
| --- | --- |
| **lines** | How many lines, from 1 to 4 |
| **meetings per bar** | How many meetings per bar, from 0 to 5 |
| **shortest / longest line** | Minimum and maximum length |
| **rates** | `keep` leaves the current rates, `all x1` makes them equal, `mixed` varies them |
| **intersections** | `keep` leaves the current responses, `harmony` picks harmonic ones, `harmony + rhythm` rhythmic ones too |
| **hits V1–V8** | How many lit steps for each voice |

`rates` and `intersections` apply when you generate the whole figure. A line generated alone keeps its rate and its responses.

The number of meetings is a target. With few lines or slow rates, high values may be out of reach.

A generated figure has at most four lines and **replaces all those present**. If you had drawn something you need, K1 + K3 brings it back.

## Snapshots, sequences and undo

### Snapshots

A snapshot keeps lines, steps, voice settings and LFOs. There are eight.

- **On norns:** on the Memory page, E3 chooses the number, K1 + K3 stores and K3 recalls.
- **On the Grid:** on Canvas, pads 1–8 of the bottom row recall; with **(15,8)** held they overwrite.

The timbre of n.b. voices and of the internal synth is shared by all snapshots. To find them again after switching off, save the doodle.

### Snapshot sequences

Pads **(10,8)** and **(11,8)** record two sequences of recalls:

1. Tap an empty pad: recording starts.
2. Recall snapshots in the order and with the timing you want.
3. Tap the same pad again: the sequence starts looping.

Another tap stops or restarts it. With **(15,8)** held you clear it and record another. One sequence plays at a time.

With `pattern quantize` on, recalls wait for the next quarter of a beat. `quantization div` lengthens the wait, from one to eight quarters of a beat.

### Undo and redo

Anima remembers the last 16 edits made by hand: lines created, moved or deleted, steps, generations and Clear. One continuous encoder movement counts as a single edit.

- **On norns:** K1 + K3 undoes. The Memory page has Undo and Redo.
- **On the Grid:** on Canvas, **(13,8)** undoes; with **(15,8)** held it redoes.

Recalling a snapshot or loading a doodle empties the memory of edits. An overwritten snapshot cannot be recovered.

## Outputs

Each voice chooses its output in Lines or in **EDIT > TRACK**, where you also find device, channel and port.

| Output | How it works |
| --- | --- |
| **internal synth** | Molly the Poly, with one sound shared by all voices |
| **n.b.** | An n.b. voice installed on norns, chosen with `n.b. voice` |
| **MIDI** | Device and channel for each voice |
| **crow 1/2, crow 3/4** | Pitch on the first output, a 5 V gate on the second |
| **Just Friends** | Notes over i2c; the envelope is Just Friends' own |
| **ER-301** | CV and trigger over i2c, on the chosen port |
| **n.b. + MIDI, internal synth + MIDI** | Both destinations together |
| **crow cv (original)** | Up to two notes together, on pairs 1/2 and 3/4, with a short pulse in place of the gate |
| **off** | The voice is silent and takes no part in meetings |

Crow pairs are monophonic: if two voices use the same one, the latest note takes over. For chords, choose a polyphonic output.

Note length is set for each voice, from 5 to 4000 milliseconds. It does not apply to Just Friends, ER-301 and `crow cv (original)`, which handle the end of the note themselves.

If a note hangs, use **COMPOSITION > all notes off**.

## Saving and loading

A project is called a doodle. In **EDIT > SAVE/LOAD**:

- **save doodle** saves lines, snapshots, LFOs and sounds.
- **load doodle** opens a project again.

Files are kept in `dust/data/anima/`. Each doodle has two with the same name, `.doodle` and `.pset`: if you copy or move them, keep them together.

## Importing from Animator

Anima opens projects made with [Animator](https://github.com/crimclark/animator), the script it grew out of.

1. In **EDIT > SAVE/LOAD** choose **load Animator original**. It opens `dust/data/animator/`.
2. Choose the `.doodle`. Its `.pset` must be in the same folder, with the same name.
3. Save with **save doodle**: Anima makes its own copy and leaves the original files alone.

The imported project plays by Animator's rules, and the page title shows `ORIG`. In this mode the original's meeting responses, velocities and lengths apply; voice LFOs, chance, ratchet and Anima's own responses do not act.

To use them, set **COMPOSITION > playback** to `anima`. The project will play differently; to go back, choose `Animator original`.

## If you hear nothing

- **Is Anima playing?** If the title says `canvas stop`, press K1 + K2.
- **Are any steps lit?** A line whose steps are all off advances in silence.
- **Is the voice muted, or another one in solo?** Check on the Lines page.
- **Is the output the right one?** `n.b.` also needs a voice chosen in `n.b. voice`.
- **Is chance very low, or ratchet at zero?** Either can silence steps.
- **Are notes missing from chords?** Raise `max notes` in COMPOSITION.
