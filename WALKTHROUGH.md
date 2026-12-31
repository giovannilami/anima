# Working with Anima

Anima plays lines on a plane of 16 columns by 7 rows. Each line has a playhead that travels through its steps. A step's position decides its note. When two playheads reach the same lit cell together there is a **meeting**, and there the line can change octave, become a chord, fall silent or restart.

You can play with a Grid, with norns alone, or with both: the norns pages are always the same.

## First minutes without a Grid

1. Start Anima. After the intro you are in Canvas, stopped, with four lines already generated.
2. **K1 + K2**: play. The same gesture stops.
3. Turn **E1** to `V2`, then turn **E3**. You are moving a single line: its notes change, and so do the points where it meets the others.
4. Tap **K3**: Anima looks for a new line for that voice. With E1 on `all`, K3 makes a whole new figure.
5. If it was better before, **K1 + K3** undoes.
6. **K1 + E1**, one click: you are in Material, where you sculpt the steps.

## First minutes with a Grid

Anima opens empty and already running. Hold one pad and press another on the same row, column or diagonal: a line appears. Tap its cells to light them. Or tap K3 on norns, start from a generated figure, and correct it by hand.

To change page, hold the corner **(16,8)** and press 13 for Canvas, 14 for Lines or 15 for Intersections: norns changes page too. It works the other way as well, with K1+E1. Material and Memory have no Grid page: while they are open, the pads stay on Canvas.

## Gestures that work everywhere

| Gesture | What it does |
| --- | --- |
| K1 + E1 | Changes page: Canvas, Material, Lines, Intersections, Memory |
| E1 | Chooses the voice (not used in Memory) |
| K1 + K2 | Plays or stops; playback starts on the beat |
| K2, tap | Returns the voice to its start, or all voices if Canvas is set to `all`. In Material it switches the step on or off |
| K1 + K3 | Undoes. In Memory it stores the snapshot |

K2 and K3 act when you release them after a short tap. If you hold them and turn an encoder they become modifiers, and the tap does not fire. Hold K1 for a moment before turning or pressing: a short tap opens the norns menu.

## The pages

### Canvas: the whole figure

![Canvas](docs/images/pages/canvas.png)

| Control | What it does |
| --- | --- |
| E1 | `all` or one voice |
| E2 / E3 | Moves vertically / horizontally |
| K3, tap | Generates the figure (`all`) or only the voice |
| K1 + E2 | Meetings per bar to look for, 0–5 |
| K1 + E3 | Number of lines to generate, 1–4 |

With `all`, the figure moves as one: the notes change, the meetings do not. To change the meetings, move a single voice. When a meeting happens, two lines cross the whole screen at that cell and fade. In **EDIT > COMPOSITION > meetings on screen** you can choose `ripple` instead: a square that spreads from the cell. The bottom right shows the forecast average of meetings per bar, calculated without chance, mute and LFOs.

### Material: sculpting a line

![Material](docs/images/pages/material.png)

The blocks are the steps, taller where the note is higher. The bracket marks the selected step, the small square above marks the playhead. The crosses mark cells shared with other lines. The small map shows where the line sits among the others.

| | Alone | K1 held | K2 held | K3 held |
| --- | --- | --- | --- | --- |
| **E2** | Step | Length | Rate | Chance |
| **E3** | Moves by one degree | Moves by one row, three degrees | Hits | Angle |

A tap on K2 switches the step on or off; a tap on K3 generates a new line for the voice.

- The note depends on the position, so E3 moves the whole line and not the single step.
- A shared cell switches on and off for every line that passes through it.
- Hits applies to the next generation. It does not touch up the current line.
- If you shorten a line and lengthen it again, its steps come back.
- With a Grid, touching a cell brings Material to that line and step.

### Lines: how each voice plays

![Lines](docs/images/pages/lines.png)

E2 chooses the row, E3 changes the value: rate, direction, chance, ratchet, mute, solo, transposition, velocity, length, output and, when needed, n.b. voice. **K3** switches chance, ratchet, mute and solo, like the pads. `75% off` means that the value is ready but switched off. `LFO` marks a moving value, `HOLD` a frozen one.

### Intersections: what happens at meetings

![Intersections](docs/images/pages/intersections.png)

One choice for harmony and one for rhythm, which can be combined. The voice's LFO follows, then `LFO hold`, which freezes its values: K3 switches both. Rate, chance and ratchet stay visible at the bottom.

### Memory: keeping and finding again

![Memory](docs/images/pages/memory.png)

E2 chooses the row and E3 the snapshot, from 1 to 8. **K1 + K3 stores, K3 recalls.** These are the same eight snapshots as pads 1–8. Undo and Redo step through the last 16 edits. Clear removes the lines, keeps the sounds and can be undone.

Snapshots survive switching off only if you save the doodle in **PARAMETERS > EDIT > SAVE/LOAD**.

## One way of working

1. In Canvas, ask for few meetings (K1+E2 at 1 or 2) and generate until the figure interests you.
2. In Intersections, give two voices different responses, for example a triad and a retrigger.
3. Store the first snapshot.
4. Move a single voice with E3 and listen to where the meetings shift.
5. In Material, take steps away instead of adding them, then try lengths that differ: at equal rates, 5 and 7 chase each other for longer than 4 and 8.
6. Store the variation in another snapshot and move between the two.

## What is in EDIT

- **GENERATE:** lines, meetings, minimum and maximum length, rates (`keep`, `all x1`, `mixed`), actions at crossings (`keep`, `harmony`, `harmony + rhythm`) and hits for each voice. The `generate figure` and `undo` triggers can be mapped to MIDI.
- **TRACK 1–8:** output, MIDI, n.b. and the values from Lines and Intersections.
- **LFO:** each track's LFOs and the two general ones, which move the whole figure.
- **COMPOSITION:** scale, transposition, maximum number of notes.

## Good to know

- During playback, new lines and resets enter on the beat. An asterisk in the title means that something is about to enter.
- Generation creates at most four lines. By hand, with a Grid, you can reach eight.
- The number of meetings is a target: with few lines or slow rates, high values may not be reached.
- If you connect a Grid while the script is running, the pads work at once. The generated figure and the stopped start depend on what is connected at start.

Details about Grid, LFOs, ratchet, outputs and importing from Animator are in the [detailed guide](docs/GUIDE.md).
