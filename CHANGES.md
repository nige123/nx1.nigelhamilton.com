<!-- Copyright Nige Ltd. Author: Nigel Hamilton. -->
# Changes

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
