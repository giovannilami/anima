# Tests

Anima includes a set of automated tests, useful if you want to change the code. You don't need them to play.

The tests use Anima's real code and the norns parameters. Grid, MIDI, Crow, n.b. voices and time are simulated.

## What they check

| Area | What is verified |
| --- | --- |
| **norns pages** | Gestures, moving lines, steps, generation, meeting marks, use with and without a Grid |
| **Grid** | The three pages, page changes, long presses, brightness, preview of a line |
| **Sound** | Meetings, chords, resets, mute, solo, chance and ratchet, strike by strike too |
| **LFOs and freeze** | Shapes, limits, synchronization, held values, EDIT menu |
| **Memory** | Snapshots, sequences, undo and redo |
| **Saving** | Saving, loading and write errors |
| **Outputs** | Notes on and off at every destination, stopping and closing the script |
| **Animator** | Importing, and comparison with the original behavior |

A final test performs thousands of random gestures and checks that the figure stays consistent.

## How to run them

You need Lua 5.3 and a copy of the norns source:

```text
bash tests/run.sh lua /path/to/norns
```

On Linux, first create the folder `/private/tmp`, where the tests write their temporary files.

Comparisons with Animator and Crow are optional and also need their sources:

```text
bash tests/run.sh lua /path/to/norns /path/to/animator /path/to/crow/output.lua
```

## What they do not check

The tests do not listen to the sound and do not use real devices. Before a concert, try Anima with your norns, your Grid and your outputs.
