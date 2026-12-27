<!-- Copyright Nige Ltd. Author: Nigel Hamilton. -->
# Changes

## Release 1 (2026-12-27)

### Summary

The first release: a small text editor for the terminal with nano's keys, written in Raku. nx1 is "next one": a key goes on to the next match or the next place changed, and Tab finishes the word being typed. It runs on Rakudo and compiles to one standalone file with Raku++.

### Highlights

- Open a file, or start a new buffer; `nx1 +<line>,<column> <file>` starts at a place.
- nano's keys for moving, typing, cutting and pasting lines, searching, replacing, going to a line, reading a file in, writing out and leaving.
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
