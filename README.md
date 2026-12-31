# Anima

> Every place keeps a note.  
> A line is a way of crossing.  
> Each voice walks alone, at its own pace.  
> When two share a place in the same instant,  
> each alters the other.

**Anima** is a polyphonic sequencer for monome norns. Its sequences are lines on a plane of 16 columns by 7 rows, and the music changes at the points where they meet.

You can play it in two ways:

- **With norns alone.** Anima generates a figure of up to four lines. You move it, sculpt it and transform it with three keys and three encoders.
- **With a 16×8 Grid.** You draw up to eight lines by hand and control them from the pads. Screen, keys and encoders work the same way, so what you learn with one setup holds for the other.

Anima grew out of [Animator by Crim](https://github.com/crimclark/animator) and can import its projects. Discussion and support are [on Lines](https://llllllll.co/t/anima/75862).

![Canvas in motion: four lines, and two strokes across the screen when they meet](docs/images/pages/meeting-crosshair.gif)

## Install

You need **norns** and the **Molly the Poly** synth. The Grid is optional, as are MIDI, Crow, Just Friends, ER-301 and n.b. voices.

1. If Molly the Poly is not installed, enter this in the [Maiden](https://monome.org/docs/norns/maiden/) REPL:

   ```text
   ;install https://github.com/markwheeler/molly_the_poly
   ```

2. Restart norns to load the synth, then install Anima:

   ```text
   ;install https://github.com/giovannilami/anima
   ```

3. Choose **anima** in the SELECT menu.

To install by hand, copy `anima.lua`, `lib/` and `assets/` into `dust/code/anima/`.

## First sounds

If you want to use a Grid, connect it before starting the script. Anima checks for one at start and opens accordingly.

| | norns alone | With a Grid |
| --- | --- | --- |
| **At start** | Stopped, with four lines already generated | Running and empty, ready to be drawn on |
| **To begin** | **K1 + K2**: play | Hold one pad and press another on the same row, column or diagonal |
| **To change** | Turn E1 to `V2`, then E3: you move a single line, and its meetings with it | Tap the line's cells to switch them on and off |
| **To start again** | Tap **K3** for a new voice; with E1 on `all`, for a new figure | Tap **K3** for a generated figure to correct by hand |

**K1 + K3** undoes the last edit. A Grid connected later works at once.

## How it thinks

- **Every cell has a note**, set by the scale. Moving a line therefore changes the notes it plays.
- **A line is a voice.** It has its own steps, lit or silent, and a playhead that travels through them at its own rate and in its own direction.
- **A meeting happens** when two playheads reach the same lit cell at the same moment. Two lines can cross in the drawing and never meet.
- **At each meeting the voice responds** as you have chosen: it changes octave, becomes a chord, falls silent, repeats, turns back or restarts.

To change the meetings, move a single line. Moving them all together changes the notes and keeps the meetings.

## The norns pages

There are five pages, the same with and without a Grid. These gestures work almost everywhere:

| Gesture | What it does |
| --- | --- |
| **K1 + E1** | Changes page |
| **E1** | Chooses the voice |
| **E2 / E3** | Choose and edit |
| **K1 + K2** | Plays and stops |
| **K1 + K3** | Undoes; in Memory, stores the snapshot |
| **K2**, tap | Returns the voice to its first step; in Material, switches the step on or off |
| **K3**, tap | The page's action: generate, switch or recall |

K2 and K3 act on release, after a short tap. If you hold them and turn an encoder they become modifiers, and the tap does not fire.

### Canvas: the whole figure

| Control | What it does |
| --- | --- |
| **E1** | `all` or one voice |
| **E2 / E3** | Moves vertically / horizontally |
| **K2** | Realigns all lines, or the chosen voice |
| **K3** | Generates the figure, or only the chosen voice |
| **K1 + E2** | Meetings per bar to look for, 0–5 |
| **K1 + E3** | Lines to generate, 1–4 |

The bottom right shows the average meetings per bar forecast for the figure. Your request is a target: with few lines or slow rates, high values may be out of reach.

Every meeting leaves a mark you can read at a glance. Choose it in **EDIT > COMPOSITION > meetings on screen**: `crosshair` draws two strokes across the screen, `ripple` a square that spreads.

![Meetings with ripple](docs/images/pages/meeting-ripple.gif)

### Material: sculpting a line

![Material page: steps as blocks, crosses on shared cells and a map of the figure](docs/images/pages/material.png)

The blocks are the steps, taller where the note is higher. The small crosses mark cells shared with other lines, and the map at the bottom shows where the line sits.

| | Alone | With K1 | With K2 | With K3 |
| --- | --- | --- | --- | --- |
| **E2** | Step | Length | Rate | Chance |
| **E3** | Moves by one scale degree | Moves by one row | Hits | Angle |

K2 switches the step on or off, K3 generates a new line for the voice. Hits is the number of lit steps in the next generation. A shared cell switches on and off for every line that passes through it.

### Lines: how each voice plays

![Lines page: rate, direction, chance, ratchet and mute of voice 2](docs/images/pages/lines.png)

E2 chooses the parameter and E3 its value: rate, direction, chance, ratchet, mute, solo, transposition, velocity, length and output. K3 switches chance, ratchet, mute and solo.

`75% off` is a value that is ready but switched off, `LFO 62%` is moving, `HOLD 62%` is frozen.

### Intersections: what happens at meetings

![Intersections page: harmony and rhythm of voice 2, with its rate, chance and ratchet below](docs/images/pages/intersections.png)

Each voice has two responses, which you can combine:

- **Harmony:** octave up, octave down, fifth, triad, seventh chord.
- **Rhythm:** mute, retrigger, reverse, reset self, reset others, reset all.

On the same page you switch on the voice's LFO, or freeze its values.

### Memory: keeping and finding again

![Memory page: snapshots, undo, redo and clear](docs/images/pages/memory.png)

E2 chooses the row, E3 one of eight snapshots. **K1 + K3 stores, K3 recalls.** Below are Undo, Redo and Clear, which removes the lines but keeps the sounds. To find your snapshots again after switching off, save the doodle.

## The Grid

The Grid has three pages: **Canvas**, **Lines** and **Intersections**. They are the same as on norns and change together with the screen. Material and Memory exist only on norns: while they are open, the pads stay on Canvas.

To change page from the pads, hold the corner **(16,8)** and press **13** for Canvas, **14** for Lines or **15** for Intersections. Coordinates are (column, row), counted from the top left.

![Grid navigation: hold the bottom-right pad and choose Canvas on 13, Lines on 14 or Intersections on 15](docs/images/grid-navigation.svg)

The colors in these maps separate groups of controls. On a real Grid only the brightness changes.

### Canvas on the Grid

![Canvas Grid: seven drawing rows, eight snapshots, two pattern recorders, undo, ALT and navigation](docs/images/grid-canvas.svg)

Rows 1–7 are the drawing sheet.

- **Draw:** hold one pad and press the other end, on the same row, column or 45-degree diagonal. You can have up to eight lines.
- **Switch steps:** tap a cell of the line.
- **Delete:** hold both ends of the line.

| Row 8 | What it does |
| --- | --- |
| **1–8** | Recalls a snapshot; with **15** held, overwrites it |
| **10–11** | Records and loops a sequence of snapshots; with **15** held, clears it and starts another |
| **13** | Undoes; with **15** held, redoes |
| **15** | ALT |
| **16** | Page selection |

To record a sequence, tap 10 or 11, recall some snapshots, then tap the same pad again: the loop starts. With `pattern quantize` on, as it is by default, these actions wait for the division set in COMPOSITION.

### Lines on the Grid

![Lines Grid: mute and solo, four directions, ratchet, chance and seven rates on each voice's row](docs/images/grid-lines.svg)

Each row is a voice.

| Column | Tap | Long press |
| --- | --- | --- |
| **1** | Mute | Solo |
| **2–5** | Forward, reverse, pendulum, random | |
| **6** | Ratchet | Freezes the value |
| **7** | Chance | Freezes the value |
| **9–15** | Rate: ×2, ×1, ÷2, ÷3, ÷4, ÷6, ÷8 | |

### Intersections on the Grid

![Intersections Grid: five harmonic actions, six rhythmic actions, LFO and line preview on each row](docs/images/grid-intersections.svg)

| Column | What it does |
| --- | --- |
| **1–5** | Octave up, octave down, fifth, triad, seventh chord |
| **7–12** | Mute, retrigger, reverse, reset self, reset others, reset all |
| **14** | Tap: the voice's LFO. Long press: freezes all its values |
| **15** | Hold to see only that line on the screen; E2 and E3 move it |

Press a lit action again to remove it. A frozen value blinks.

## The EDIT menu

**PARAMETERS > EDIT** holds what you prepare before playing:

- **SAVE/LOAD:** saves and loads doodles, imports from Animator.
- **COMPOSITION:** scale, transposition, maximum number of notes, meeting mark.
- **GENERATE:** lines, meetings, lengths, rates and actions of the generation. `generate figure` and `undo` can be mapped to MIDI.
- **TRACK 1–8:** output and values of each voice.
- **LFO:** two LFOs for each voice, and two general ones that move the whole figure.
- **SYNTH:** the internal sound, shared by all voices.

### LFOs

Each voice LFO can move two destinations among chance, velocity, length, rate, octave, transposition and ratchet. While it is on it replaces the manual value, without erasing it.

### Outputs

Each voice chooses its own: internal synth, n.b., MIDI, Crow, Just Friends, ER-301 or a combination with MIDI. A pair of Crow outputs is monophonic: for chords, use a polyphonic destination.

### Saving

Doodles are kept in `dust/data/anima/`. Each save is made of two files, `.doodle` and `.pset`: keep them together.

### Importing from Animator

Choose **load Animator original** in SAVE/LOAD. The original files are not modified. An imported project plays by Animator's rules, and the screen shows `ORIG`. To use LFOs, chance and the new responses to meetings, set **COMPOSITION > playback** to `anima`.

## Further reading

- [Walkthrough](WALKTHROUGH.md): Anima step by step, with one way of working.
- [Detailed guide](docs/GUIDE.md): LFOs, ratchet, freeze, outputs and importing.
- [Changelog](docs/CHANGELOG.md): what has changed.
- [Verification](docs/VERIFICATION.md): what the tests in `tests/` check. Devices are simulated: try your own setup before playing live.

The page images are generated by the code that draws the screen. They are not photographs of the instrument.

## Development

Developed by Giovanni Lami with AI assistance (ChatGPT / OpenAI Codex and Claude / Anthropic) for implementation, debugging, tests and documentation. Musical direction, feature decisions and evaluation on the instrument are by Giovanni Lami. The original Animator concept and inherited code remain credited to Crim and the contributors identified below.

## Credits and licensing

Anima is based on [Animator by Crim](https://github.com/crimclark/animator); the original position-LFO implementation credits @justmat in `lib/hnds.lua`. This derivative was developed by Giovanni Lami.

On 16 November 2026, Crim (Tim Clark) kindly confirmed by email that he was happy for me to fork Animator, make updates and share Anima on Lines. Regarding sharing and licensing, he wrote:

> Feel free to share it on Lines and don't worry about the license.

He also welcomed the new features introduced in Anima. Many thanks to Crim for his encouragement and for creating Animator, which remains the foundation of this project. The original code and contributions remain credited to their respective authors. No specific license was designated in that exchange.
