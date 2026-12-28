<!-- Copyright Nige Ltd. Author: Nigel Hamilton. -->
# Changes

## Release 3 (2026-12-28)

### Summary

Moves by name, and tracks. What nx1 does to a file it now also does from the command line and as tools over MCP, with no screen, for a script or a coding agent; any filter you have is a move you can add; the changes made that way are tracked, with who made each and why, and in the editor you step back to each, see it, and can take it back; and any program that lists places is a track of your own to walk, a step at a time.

### Highlights

- `nx1 show <file> [<lines>]` prints a file's lines, numbered. `nx1 find <file> <text>` says where some text is. `nx1 replace <file> <old> <new>` swaps one stretch of text for another, exactly, where it is there once. `nx1 undo <file>` takes the last such change back.
- `--regex` gives `find` and `replace` a Raku regex. It is read by a grammar first, and one that could run code is refused.
- Every change gives a receipt: which lines changed, what went and what came, and the way to take it back. `--json` gives the same facts on one line for a program, with a stamp that says "only if the file is still as I read it".
- A move of your own is any program that reads lines and writes lines, put in `~/.config/nx1/moves`: `nx1 sort-lines notes.md 3-9`. `nx1 moves` lists them, and `nx1 help moves` shows how to add one.
- `nx1 mcp` serves the moves as tools to a program that speaks the Model Context Protocol, the ones you added included. `nx1 help mcp` lists them.
- Inside nx1, `^]` asks what next at a `>` and does a move by name, on the lines selected or all of them, as one change that `^Z` takes back.
- nx1 tracks changes. A track is a line of places that `^N` and `^P` walk, and the changes are one: `^P` steps back to the latest change, then the one before it; `^N` comes forward. Open a file that was changed from the command line and nx1 says how many changes were made, and `^P` steps back through them.

- A track of your own is a list of places from a program: put one that prints `file:line: text` lines in `~/.config/nx1/tracks` and `nx1 walk <name>` opens nx1 at its first step, with `^N` the next one, from file to file. `^]` takes a track up by name inside nx1. `nx1 help tracks` shows how to add one.
- Stepping back to a change a program made shows it: the move, who asked and why, and under the status line the lines that went and came. `^Z` there takes that one change back.
- `nx1 track <file>` tracks changes without the editor: it lists the ones kept for a file, when, by what move, who and why. `--by=` and `--because=` say who and why; over MCP the program's own name is kept with each change.
- `--try` does a change without writing it, and says what it would do.
- `--section=<words>` names a section by what is on its first line, in place of counting lines.
- `nx1 find` takes a folder, and looks through every text file under it.
- A file is written whole or not at all: it is never left half written. An added move still running after 30 seconds is stopped.

### Upgrading

- `walk` and `track` are commands when they come first, with the others. A file of one of those names is edited as `nx1 ./walk`.
- `^B` goes round the tracks there are to walk (the changes, the matches, one of your own) and no longer only swaps two.
- A program that reads `nx1-change/1` may now see `"happened":"would-change"`, for a change asked for with `--try`.
- `^]` now does a move by name. It used to do what `Tab` does: `Tab` still completes.
- With nothing searched for, `^N` and `^P` walk the changes in the order they were made, and no longer in the order they come in the text. Matches of a search are walked as before.
- `show`, `find`, `replace`, `undo`, `moves` and `mcp` are commands when they come first. A file of one of those names is edited as `nx1 ./show`.

## Release 2 (2026-12-27)

### Summary

Edit files faster - jmp to the next one. Every key is now held with Ctrl, nx1 has a file list, a block of lines can be selected and copied, Ctrl-J searches with jmp for the word at the cursor, and `nx1 update` brings in the next release.

### Highlights

- Every key is held with Ctrl, or has a name of its own: none needs Alt. `^N` goes on to the next one and `^P` back, `^B` swaps between matches and changes, `^F` folds a section and `^Q` every section.
- `^T` shows the files of the folder, to go to another one.
- `^J` jumps with jmp, searching in files for the word at the cursor; away from a word it shows jmp's recent jumps.
- `Shift-Down` and `Shift-Up` (or `^Down` and `^Up`) select a block of whole lines; `^C` copies it, `^K` cuts it and `^U` pastes it.
- `nx1 update` replaces the standalone file with the latest release's, once the new file is proven: it is the file released, it runs here, and it is newer.
- The title bar, the hints and the cursor are nx1's blue, and the title bar carries its name.
- The welcome is an arrow from the left and then the name in block letters, finishing in solid blue.
- `bin/nx1` runs from a checkout without `-Ilib`.

### Upgrading

- Release 1 has no `nx1 update`: replace its file with release 2's by hand, once. From release 2 on, `nx1 update` does it.
- The keys held with Alt are gone. `M-.` and `M-,` are now `^N` and `^P`, which also do what `M-W` and `M-Q` did; `M-T` is `^B`; `M-F` and `M-O` are `^F` and `^Q`; `M-J` is `^J`; `M-6` is `^^`; `M-U` and `M-E` are `^Z` and `^Y`.

## Release 1 (2026-12-27)

### Summary

The first release: a small text editor for the terminal, written in Raku. nx1 is "next one": a key goes on to the next match or the next place changed, and Tab finishes the word being typed. It runs on Rakudo and compiles to one standalone file with Raku++.

### Highlights

- Open a file, or start a new buffer; `nx1 +<line>,<column> <file>` starts at a place.
- Keys for moving, typing, cutting and pasting lines, searching, replacing, going to a line, reading a file in, writing out and leaving.
- Undo and redo of every change; a run of typing is undone in one go.
- A file keeps its line endings and its encoding. Bytes that are not UTF-8 go back to disk as they came.
- Wide characters, tabs and control characters are drawn at their true width; a line too long for the screen slides sideways.
- `M-.` goes on to the next one and `M-,` back: the matches of the last search, or the places changed in this sitting. The status line says which it is, of how many, and where the next one is.
- Tab finishes the word being typed with a word from the text around it, and again for the next one. The first completion is offered in grey ahead of the cursor as you type.
- `M-F` folds the section at the cursor away, and `M-O` every section; sections are told by indentation.
- Raku, Perl, JSON, YAML and Markdown are highlighted in the terminal's own colours; `NO_COLOR` turns it off.
- A welcome the first time nx1 runs on a machine: its name typed in block letters by a cursor that stays on as the 1, the keys to know, and `nx1 welcome` to play it again.
- Works as jmp's editor: `nx1 +<line> <file>`.
- `M-J` jumps with jmp from inside nx1, and comes back.
- A file that something else has changed is read again, or asked about before it is written over.
- The screen follows the terminal when it is resized.
- If nx1 is stopped (the terminal closes, or it is killed), unsaved text is kept in a `.save` file beside the original.
- No dependencies. Apache Licence 2.0.
