<!-- Copyright Nige Ltd. Author: Nigel Hamilton. -->
# Source map

Where to go to change a thing. Read this before you search the code.
`t/50-source-map.rakutest` keeps it true: every path named here is in the
repo, and every source file in the repo is named here.

## To change...

Keyed by what someone wants to change, in the words they would use.

| To change | Go to | Its tests | Changes with it |
|---|---|---|---|
| which key does what, or add a key; the keys that answer a question or close the help | `lib/NX1/UI/Keymap.rakumod` | `t/10-screen-parts.rakutest`, `t/09-words.rakutest` | its `move.` words in `lib/NX1/Words/English.rakumod`; `README.md` |
| how a key is written (`PgUp`, `Esc`), or the letter that answers yes, no or all | `lib/NX1/Words/English.rakumod` (its `key.` and `choice.` words) | `t/10-screen-parts.rakutest`, `t/20-interface.rakutest` | the marks `^` and `M-` are in `lib/NX1/Settings.rakumod` |
| what a key does to the text (move, type, cut, paste, undo) | `lib/NX1/Editor.rakumod` | `t/05-editor.rakutest` | |
| what the command line takes for a move by name: its file, its lines, its options, and `--` | `lib/NX1/CLI/Request.rakumod` | `t/32-moves-on-the-command-line.rakutest` | the usage in `lib/NX1/Words/English.rakumod`; `README.md` |
| what a move done on a file from the command line does, in order: read, change, write, keep; and what `nx1 undo` takes back | `lib/NX1/Move/OnAFile.rakumod` | `t/26-moves-by-name.rakutest` | `README.md` |
| what `nx1 replace` swaps, and when it will not | `lib/NX1/Move/Replace.rakumod` | `t/26-moves-by-name.rakutest` | its `replace.` words in `lib/NX1/Words/English.rakumod` |
| what a move a person adds is: how it is run, what it is told, how it says what it does | `lib/NX1/Move/Added.rakumod`; the running of a filter is in `lib/NX1/Programs.rakumod` | `t/26-moves-by-name.rakutest` | `README.md`; `nx1 help moves` in `lib/NX1/Words/English.rakumod` |
| where added moves are looked for, and what a move may be called | `lib/NX1/Move/Shelf.rakumod`; the folder's name and the `nx1-` prefix are in `lib/NX1/Settings.rakumod` | `t/26-moves-by-name.rakutest` | `README.md` |
| doing a move by name inside nx1: asking for it, which lines an added move is given | `lib/NX1/UI/Moves/ByName.rakumod` | `t/20-interface.rakutest` | `README.md` |
| what the receipt for a change shows, as a screen and as JSON | `lib/NX1/CLI/Receipt.rakumod` | `t/32-moves-on-the-command-line.rakutest` | the schema's name in `lib/NX1/Settings.rakumod`; `README.md` |
| what `nx1 show` prints: on a terminal, into a pipe, as JSON | `lib/NX1/CLI/Show.rakumod` | `t/32-moves-on-the-command-line.rakutest` | `README.md` |
| which lines `nx1 show` takes, and what it says as JSON | `lib/NX1/Move/Show.rakumod` | `t/32-moves-on-the-command-line.rakutest`, `t/33-mcp.rakutest` | the schema's name in `lib/NX1/Settings.rakumod` |
| what `nx1 find` looks for and what a hit is | `lib/NX1/Move/Find.rakumod` | `t/32-moves-on-the-command-line.rakutest`, `t/33-mcp.rakutest` | the editor's own search is `lib/NX1/Text/Search.rakumod` |
| what `nx1 find` prints: on a terminal, into a pipe | `lib/NX1/CLI/Find.rakumod` | `t/32-moves-on-the-command-line.rakutest` | its `find.` words in `lib/NX1/Words/English.rakumod`; `README.md` |
| which files `nx1 find` looks through when it is given a folder: what is left out, how many at most | `lib/NX1/Document/Folder.rakumod`; the limits are in `lib/NX1/Settings.rakumod` | `t/34-safer-moves.rakutest` | `README.md`; the `mcp.takes.file` words |
| what `nx1 track` lists, and what it says as JSON | `lib/NX1/Move/Track.rakumod` | `t/34-safer-moves.rakutest`, `t/33-mcp.rakutest` | the schema's name in `lib/NX1/Settings.rakumod`; `README.md` |
| what `nx1 track` prints: on a terminal, into a pipe | `lib/NX1/CLI/Track.rakumod` | `t/34-safer-moves.rakutest` | its `track.` words in `lib/NX1/Words/English.rakumod` |
| trying a change without making it (`--try`), or who made a change and why (`--by`, `--because`) | `lib/NX1/Move/OnAFile.rakumod`; kept in `lib/NX1/Document/Journal/Entry.rakumod`; shown by `lib/NX1/CLI/Receipt.rakumod` | `t/34-safer-moves.rakutest` | `lib/NX1/CLI/Request.rakumod` for the options; `lib/NX1/MCP/Tools.rakumod` for the tools; `README.md` |
| which lines a section named with `--section` is | `lib/NX1/Text/Sections.rakumod` (`stretch-of-section-named`); what closes a section is in `lib/NX1/Settings.rakumod` | `t/34-safer-moves.rakutest` | its `section.` words in `lib/NX1/Words/English.rakumod`; `README.md` |
| how a file is written so that it is never left half written | `lib/NX1/Document.rakumod` (`write-to`) | `t/34-safer-moves.rakutest`, `t/07-document.rakutest` | the editor's save goes the same way |
| how long an added move or track may run before it is stopped | `lib/NX1/Programs.rakumod`; the seconds and the script that watches are in `lib/NX1/Settings.rakumod` | `t/34-safer-moves.rakutest`, `t/35-tracks.rakutest` | `README.md` |
| what a track a person adds is: how it is run, which of its lines are steps | `lib/NX1/Track/Added.rakumod`; a step's form is `lib/NX1/Track/Grammar.rakumod` | `t/35-tracks.rakutest` | the `nx1 help tracks` page in `lib/NX1/Words/English.rakumod`; `README.md` |
| where added tracks are looked for | `lib/NX1/Track/Shelf.rakumod`; the folder's name is in `lib/NX1/Settings.rakumod` | `t/35-tracks.rakutest` | `README.md` |
| what `nx1 walk` does: opening the editor at the first step, or printing the steps | `lib/NX1/CLI/Walk.rakumod`; the editor is opened in `lib/NX1/CLI.rakumod` | `t/35-tracks.rakutest` | the schema's name in `lib/NX1/Settings.rakumod`; `README.md` |
| stepping through a track's steps in the editor, across files, and what the status line says at each | `lib/NX1/UI/Moves/Steps.rakumod`; taken up by name in `lib/NX1/UI/Moves/ByName.rakumod` | `t/20-interface.rakutest` | its `remark.` words in `lib/NX1/Words/English.rakumod` |
| what is shown when the person steps back to a change made from the command line, and taking that one change back | `lib/NX1/UI/Moves/Reviewing.rakumod`; the key is `AT-A-CHANGE` in `lib/NX1/UI/Keymap.rakumod`; the two lines under the status line are drawn by `lib/NX1/UI/Hints.rakumod` | `t/20-interface.rakutest` | its `review.` and `remark.` words in `lib/NX1/Words/English.rakumod` |
| which Raku regexes are taken from outside, and which are refused | `lib/NX1/Text/Pattern/Grammar.rakumod` | `t/28-pattern.rakutest` | `README.md`; the `mcp.takes.regex` words |
| how a pattern is matched and swapped, and what it says when refused | `lib/NX1/Text/Pattern.rakumod` | `t/28-pattern.rakutest` | its `pattern.` words in `lib/NX1/Words/English.rakumod` |
| which messages `nx1 mcp` answers, and how | `lib/NX1/MCP/Server.rakumod`; the protocol versions and error numbers are in `lib/NX1/Settings.rakumod` | `t/33-mcp.rakutest` | `README.md` |
| the tools `nx1 mcp` offers: what each takes, and what it does when called | `lib/NX1/MCP/Tools.rakumod` | `t/33-mcp.rakutest` | its `mcp.` words in `lib/NX1/Words/English.rakumod`; the `nx1 help mcp` page there |
| how JSON a program sends is read | `lib/NX1/JSON/Grammar.rakumod`, `lib/NX1/JSON/Values.rakumod` | `t/27-json.rakutest` | |
| what `nx1 moves` lists | `lib/NX1/CLI/Moves.rakumod` | `t/32-moves-on-the-command-line.rakutest` | `README.md` |
| how the changes made from the command line are kept: where, how many, how they are written | `lib/NX1/Document/Journal.rakumod`, `lib/NX1/Document/Journal/Entry.rakumod` | `t/26-moves-by-name.rakutest` | |
| the changes made from the command line being walked in the editor | `lib/NX1/UI/Moves/Files.rakumod` (on opening a file); `lib/NX1/Text/History.rakumod` | `t/20-interface.rakutest` | `README.md` |
| which lines a stretch names, and how new text goes in their place | `lib/NX1/Text/Stretch.rakumod` | `t/25-stretch.rakutest` | |
| which lines count as changed between a text before and after | `lib/NX1/Text/Difference.rakumod` | `t/25-stretch.rakutest` | |
| where nx1 keeps files of its own: what it remembers, what a person sets up | `lib/NX1/Folders.rakumod` | `t/16-welcome.rakutest`, `t/26-moves-by-name.rakutest` | `README.md` |
| writing out, saving, reading a file in, or what is said on opening a file | `lib/NX1/UI/Moves/Files.rakumod` | `t/20-interface.rakutest` | `lib/NX1/UI/Keymap.rakumod` to bind a new move |
| asking what to search for, replacing, or going to a line | `lib/NX1/UI/Moves/Finding.rakumod` | `t/20-interface.rakutest` | `lib/NX1/UI/Keymap.rakumod` to bind a new move |
| going on to the next one, or back: which track is in hand (matches ahead, changes behind), and what the status line says at each step | `lib/NX1/UI/Moves/Walking.rakumod` | `t/20-interface.rakutest` | its `remark.` words in `lib/NX1/Words/English.rakumod`; `README.md` |
| what a track is: its steps in the order of the text, or in the order they were made; and going round | `lib/NX1/Text/Track.rakumod` | `t/18-track.rakutest` | |
| which places count as changed, and where each is after later changes | `lib/NX1/Text/History.rakumod`, `lib/NX1/Text/Change.rakumod` | `t/18-track.rakutest` | |
| what Tab does: completing a word, going on to the next one, when it is a tab; when a word is on offer | `lib/NX1/UI/Moves/Completing.rakumod` | `t/20-interface.rakutest` | `README.md` |
| what counts as a word to complete, and how far around the cursor words are looked for | `lib/NX1/Text/Completion.rakumod`; its reach is in `lib/NX1/Settings.rakumod` | `t/19-completion.rakutest` | |
| how a word on offer is drawn ahead of the cursor | `lib/NX1/UI/View.rakumod`; its colour is in `lib/NX1/Settings.rakumod` | `t/11-view.rakutest`, `t/20-interface.rakutest` | |
| folding a section away and opening it; what happens to folds and the cursor after other keys | `lib/NX1/UI/Moves/Folding.rakumod` | `t/20-interface.rakutest` | `README.md` |
| what a section is: how indentation says where one ends | `lib/NX1/Text/Sections.rakumod` | `t/22-folding.rakutest` | |
| which lines a fold hides, and which row a line is on with lines hidden | `lib/NX1/UI/Folds.rakumod` | `t/22-folding.rakutest`, `t/11-view.rakutest` | |
| what a folded line says after its text | `lib/NX1/UI/View.rakumod`; its `fold.` words in `lib/NX1/Words/English.rakumod` | `t/11-view.rakutest` | |
| going to another file from the file list: its keys, and asking about unsaved text | `lib/NX1/UI/Moves/Browsing.rakumod` | `t/20-interface.rakutest` | `README.md` |
| which names the file list shows, their order, and where each leads | `lib/NX1/FileList.rakumod` | `t/23-file-list.rakutest` | |
| nx1's blue: the colour of the title bar, the hint keys, the status line and the cursor | `lib/NX1/Settings.rakumod` (`BLUE`, `BLUE-CURSOR`) | `t/10-screen-parts.rakutest` | `README.md` |
| a page shown in place of the text (the help, the file list) | `lib/NX1/UI/Screen.rakumod` (`turn-to`, `turn-back`) | `t/20-interface.rakutest` | |
| what counts as the token at the cursor, which a jump looks for | `lib/NX1/Text/Token.rakumod` | `t/24-token.rakutest` | `README.md` |
| what jmp is told to do: search for the token, or show its recent jmps | `lib/NX1/Jmp.rakumod` | `t/17-jmp.rakutest`, `t/20-interface.rakutest` | jmp's own command line: `jmp in <words>` |
| selecting whole lines, and cutting or copying what is selected | `lib/NX1/Editor.rakumod`; when a selection is let go, in `lib/NX1/UI.rakumod` | `t/05-editor.rakutest`, `t/20-interface.rakutest` | `README.md` |
| jumping: handing the terminal to jmp and taking it back | `lib/NX1/UI/Moves/Jumping.rakumod` | `t/20-interface.rakutest`, `t/40-in-a-terminal.rakutest` | `README.md` |
| which jmp is run, and how it is looked for | `lib/NX1/Jmp.rakumod`; its name and `NX1_JMP` are in `lib/NX1/Settings.rakumod` | `t/17-jmp.rakutest` | `README.md` |
| what happens when something else changes the file under nx1: reading it again, asking before writing over it | `lib/NX1/UI/Moves/Files.rakumod`; how the change is noticed is in `lib/NX1/Document.rakumod` | `t/20-interface.rakutest`, `t/07-document.rakutest` | `README.md` |
| leaving, the help screen, showing where the cursor is; who does which move | `lib/NX1/UI.rakumod` | `t/20-interface.rakutest`, `t/10-screen-parts.rakutest` | `lib/NX1/UI/Keymap.rakumod` to bind a new move |
| what the welcome shows and when: the name typed, the strapline, the keys, the wave | `lib/NX1/Welcome.rakumod`; its timings and colours in `lib/NX1/Settings.rakumod` | `t/16-welcome.rakutest` | its words in `lib/NX1/Words/English.rakumod` |
| the texticon: the shapes of the arrow and of the letters n, x and 1 | `lib/NX1/Welcome/Texticon.rakumod` | `t/16-welcome.rakutest` | |
| when the welcome plays: once on a machine, and where that is remembered | `lib/NX1/Welcome/Once.rakumod` | `t/16-welcome.rakutest`, `t/40-in-a-terminal.rakutest` | `README.md` |
| what ends the welcome, or how less motion is asked for | `lib/NX1/Welcome/Player.rakumod` | `t/16-welcome.rakutest` | `README.md` |
| which files are highlighted, and as which language | `lib/NX1/Syntax.rakumod` | `t/14-highlighter.rakutest` | the endings are in `lib/NX1/Settings.rakumod` (`SYNTAX-ENDINGS`); `README.md` |
| how a line of Raku is read: pod, heredocs, when `/` is a regex and `<` a quote | `lib/NX1/Syntax/Raku.rakumod` | `t/13-syntax-raku.rakutest` | |
| Raku's keywords, named values and quoting words, or what counts as a type's name | `lib/NX1/Syntax/Raku/Lexicon.rakumod` | `t/13-syntax-raku.rakutest` | |
| where a Raku string or regex ends | `lib/NX1/Syntax/Raku/Ends.rakumod` | `t/13-syntax-raku.rakutest` | |
| where a bracketed stretch, or one between two of the same mark, ends in any language | `lib/NX1/Syntax/Ends.rakumod` | `t/13-syntax-raku.rakutest`, `t/21-syntax-others.rakutest` | |
| how a line of Perl is read: pod, heredocs, when `/` is a regex | `lib/NX1/Syntax/Perl.rakumod` | `t/21-syntax-others.rakutest` | |
| Perl's keywords, built-in functions and quoting words | `lib/NX1/Syntax/Perl/Lexicon.rakumod` | `t/21-syntax-others.rakutest` | |
| how a line of JSON is read: keys, strings, values | `lib/NX1/Syntax/JSON.rakumod` | `t/21-syntax-others.rakutest` | |
| how a line of YAML is read: keys, comments, blocks of text | `lib/NX1/Syntax/YAML.rakumod` | `t/21-syntax-others.rakutest` | |
| how a line of Markdown is read: headings, code, emphasis, links | `lib/NX1/Syntax/Markdown.rakumod` | `t/21-syntax-others.rakutest` | |
| the colour a kind of highlight is drawn in | `lib/NX1/Settings.rakumod` (`HIGHLIGHT-COLOURS`) | `t/15-row.rakutest` | `README.md` |
| highlighting for another language | a reader beside `lib/NX1/Syntax/JSON.rakumod` that does `lib/NX1/Syntax/Reader.rakumod`; its endings in `lib/NX1/Settings.rakumod`; its class named in `lib/NX1/Syntax/Highlighter.rakumod` | `t/14-highlighter.rakutest`, `t/21-syntax-others.rakutest` | `README.md` |
| how colour and the lit match are laid over a row | `lib/NX1/UI/Row.rakumod` | `t/15-row.rakutest`, `t/11-view.rakutest` | |
| where unsaved text goes when nx1 has to stop, and what that file is called | `lib/NX1/Document/Rescue.rakumod` | `t/12-rescue.rakutest` | `README.md`; the name's parts are in `lib/NX1/Settings.rakumod` |
| how a question is asked on the status line, and which keys answer it | `lib/NX1/UI/Asker.rakumod`, `lib/NX1/UI/Prompt.rakumod` | `t/20-interface.rakutest`, `t/10-screen-parts.rakutest` | |
| what the status line looks like, or the order of the screen's parts | `lib/NX1/UI/Screen.rakumod` | `t/20-interface.rakutest` | |
| when the screen is drawn, or how keys typed ahead are handled | `lib/NX1/UI/Keys.rakumod` | `t/20-interface.rakutest` | |
| any sentence nx1 says: the status line, a question, the usage, the help's words | `lib/NX1/Words/English.rakumod` | `t/09-words.rakutest`, `t/30-command-line.rakutest` | `README.md` when a command or key is named |
| a number nx1 limits itself by (the tab width, the rows of hints) or a mark it draws | `lib/NX1/Settings.rakumod` | `t/03-columns.rakutest`, `t/10-screen-parts.rakutest` | `README.md` |
| what `nx1 update` does, and in what order it proves the new file | `lib/NX1/Update.rakumod` | `t/31-update.rakutest` | `README.md` |
| what `nx1 update` shows | `lib/NX1/CLI/Update.rakumod`; its words are in `lib/NX1/Words/English.rakumod` | `t/31-update.rakutest` | `README.md` |
| where an update comes from, and which file is for which system | `lib/NX1/Update/Release.rakumod`; the URL, `NX1_UPDATE_FROM` and the table of files are in `lib/NX1/Settings.rakumod` | `t/31-update.rakutest` | the names of the files in `.github/workflows/binaries.yml` |
| what the command line takes | `lib/NX1/CLI/Request.rakumod` | `t/30-command-line.rakutest` | the usage in `lib/NX1/Words/English.rakumod`, `README.md` |
| how a file is read and written: line endings, the last line break, files that are not UTF-8 | `lib/NX1/Document.rakumod` | `t/07-document.rakutest`, `t/20-interface.rakutest` | `README.md` |
| how search finds a match | `lib/NX1/Text/Search.rakumod` | `t/04-search.rakutest` | |
| how replace goes from match to match | `lib/NX1/Editor/Replacement.rakumod` | `t/06-replacement.rakutest` | |
| what undo takes back, and what joins into one undo | `lib/NX1/Text/History.rakumod`, `lib/NX1/Text/Change.rakumod` | `t/05-editor.rakutest` | |
| how wide a character is on screen, or how a tab or control character is drawn | `lib/NX1/Text/Columns.rakumod` | `t/03-columns.rakutest` | |
| how the text scrolls, and how a long line is shown | `lib/NX1/UI/View.rakumod` | `t/11-view.rakutest` | |
| how the rows are shared between title, text, status line and hints | `lib/NX1/UI/Layout.rakumod` | `t/10-screen-parts.rakutest` | |
| the title bar | `lib/NX1/UI/Title.rakumod` | `t/10-screen-parts.rakutest` | |
| the key hints at the foot of the screen | `lib/NX1/UI/Hints.rakumod`, `lib/NX1/UI/Keymap.rakumod` | `t/10-screen-parts.rakutest` | their `hint.` words in `lib/NX1/Words/English.rakumod` |
| the help screen | `lib/NX1/UI/Help.rakumod` | `t/10-screen-parts.rakutest`, `t/20-interface.rakutest` | |
| the bytes a key arrives as, or a key a terminal sends differently | `lib/NX1/Terminal/Decoder.rakumod` | `t/08-decoder.rakutest` | |
| how the terminal is taken over, drawn on, read and given back | `lib/NX1/Terminal.rakumod` | `t/40-in-a-terminal.rakutest` | the stand-in in `t/lib/NX1Test.rakumod` |
| the version | `lib/NX1/Version.rakumod` | `t/52-meta.rakutest`, `t/30-command-line.rakutest` | `META6.json`, `CHANGES.md` |
| how the standalone binary is built | `rakupp/build.sh` | the suite with `NX1_TEST_BIN` set | `README.md` |
| which systems a release has a binary for, the Raku++ version they are built with, and what proves each file | `.github/workflows/binaries.yml` | the workflow's own steps | `README.md`; the compile line matches `rakupp/build.sh` |

## Every module

One line each: the one idea it holds.

| Module | Holds |
|---|---|
| `bin/nx1` | the command: hands the arguments to `NX1::CLI` |
| `lib/NX1/CLI.rakumod` | what was asked for on the command line, and what answers it |
| `lib/NX1/CLI/ByName.rakumod` | a move done by name from the command line: the doing of it, and what is then said |
| `lib/NX1/CLI/Find.rakumod` | `nx1 find` on the command line: where some text is, as a screen or as lines |
| `lib/NX1/CLI/Track.rakumod` | `nx1 track` on the command line: the changes kept for a file, as a screen, as lines or as JSON |
| `lib/NX1/CLI/Walk.rakumod` | `nx1 walk` on the command line: a track's steps, to open the editor on or to print |
| `lib/NX1/CLI/Moves.rakumod` | `nx1 moves` on the command line: the screen it shows |
| `lib/NX1/CLI/Page.rakumod` | how the command line speaks: a screen's lines, and a complaint in one line |
| `lib/NX1/CLI/Receipt.rakumod` | the receipt for a move done on a file: as a screen, and as JSON |
| `lib/NX1/CLI/Request.rakumod` | what a command line asks for: a file to edit, a move by name, the help, the version, the welcome, an update |
| `lib/NX1/CLI/Show.rakumod` | `nx1 show` on the command line: a file's lines, as a screen or as lines |
| `lib/NX1/CLI/Update.rakumod` | `nx1 update` on the command line: the screen it shows |
| `lib/NX1/Document.rakumod` | the file being edited: its path, line ending and encoding, read and written faithfully |
| `lib/NX1/Document/Journal.rakumod` | a file's journal: the changes made to it from the command line, kept to be taken back and walked |
| `lib/NX1/Document/Journal/Entry.rakumod` | one entry in a journal: a change, the move that made it, when, and whether it has been seen |
| `lib/NX1/Document/Folder.rakumod` | the text files under a folder, for a move that looks through all of them |
| `lib/NX1/Document/Rescue.rakumod` | keeps unsaved text in a file of its own when nx1 has to stop |
| `lib/NX1/Editor.rakumod` | one sitting at a text: the text, the cursor, what was cut, and every change so far |
| `lib/NX1/Editor/Replacement.rakumod` | a track through every match of some words, once each, replacing or passing by |
| `lib/NX1/Folders.rakumod` | where nx1 keeps files of its own: its state folder and its config folder |
| `lib/NX1/JSON.rakumod` | JSON, written and read: what nx1 prints for a program, and what a program sends |
| `lib/NX1/JSON/Grammar.rakumod` | JSON as a grammar: what a line a program sends is made of |
| `lib/NX1/JSON/Values.rakumod` | what JSON says, as Raku has it: the actions the grammar calls |
| `lib/NX1/MCP/Server.rakumod` | `nx1 mcp`: answers a program's messages, a line each, over standard input and output |
| `lib/NX1/MCP/Tools.rakumod` | nx1's moves as tools a program can call: what each takes and says |
| `lib/NX1/Jmp.rakumod` | jmp, the program nx1 hands the terminal to: which it is, whether it is here, the running of it |
| `lib/NX1/Move/Added.rakumod` | an added move: a program that reads lines and writes what they become |
| `lib/NX1/Move/Find.rakumod` | the move that says where some words, or a pattern, are in a file |
| `lib/NX1/Move/OnAFile.rakumod` | a move done on a file with no screen: read, changed, written back, and the change kept |
| `lib/NX1/Move/Outcome.rakumod` | how a move on a file ended: the change made, or what went wrong |
| `lib/NX1/Move/Replace.rakumod` | the move that swaps one stretch of text for another, by name |
| `lib/NX1/Move/Shelf.rakumod` | the shelf: the moves a person has added, and where they are kept |
| `lib/NX1/Move/Track.rakumod` | the track of a file: every change kept for it, for a person or a program to look over |
| `lib/NX1/Move/Show.rakumod` | the move that shows a file's lines and its stamp |
| `lib/NX1/Programs.rakumod` | the other programs nx1 runs: where one is along the path, what one said, and one run as a filter |
| `lib/NX1/Settings.rakumod` | every number nx1 limits itself by, and every fixed mark it draws |
| `lib/NX1/Syntax.rakumod` | which syntax a file is written in |
| `lib/NX1/Syntax/Ends.rakumod` | where a stretch in brackets or between two marks ends, in any language |
| `lib/NX1/Syntax/Highlight.rakumod` | a stretch of a line that is a kind of thing, to be coloured |
| `lib/NX1/Syntax/Highlighter.rakumod` | what to highlight in any line of a text, keeping the state each line starts in |
| `lib/NX1/Syntax/JSON.rakumod` | reads one line of JSON for what to highlight in it |
| `lib/NX1/Syntax/Markdown.rakumod` | reads one line of Markdown for what to highlight in it |
| `lib/NX1/Syntax/Perl.rakumod` | reads one line of Perl for what to highlight in it |
| `lib/NX1/Syntax/Perl/Lexicon.rakumod` | Perl's words: keywords, functions, values, quoting words, and what starts at a place |
| `lib/NX1/Syntax/Raku.rakumod` | reads one line of Raku for what to highlight in it |
| `lib/NX1/Syntax/Raku/Ends.rakumod` | where a quote, a double-quoted string or a regex ends in a line of Raku |
| `lib/NX1/Syntax/Reader.rakumod` | what every reader of a line shares: the line, its states, its highlights |
| `lib/NX1/Syntax/Raku/Lexicon.rakumod` | Raku's words: keywords, values, types, quoting words, and what starts at a place |
| `lib/NX1/Syntax/YAML.rakumod` | reads one line of YAML for what to highlight in it |
| `lib/NX1/Terminal.rakumod` | the terminal: taken over, drawn on, read from and given back |
| `lib/NX1/Terminal/Decoder.rakumod` | turns the bytes a terminal sends into keys |
| `lib/NX1/Terminal/Key.rakumod` | one press at the keyboard, by name, or a run of typed characters |
| `lib/NX1/Text/Buffer.rakumod` | the text as its lines: text goes in and comes out at a place |
| `lib/NX1/Text/Change.rakumod` | one change to the text, kept so it can be taken back |
| `lib/NX1/Text/Columns.rakumod` | how wide text is on screen: tabs, wide characters, control characters |
| `lib/NX1/Text/Completion.rakumod` | the words around the cursor that carry on from the one being typed |
| `lib/NX1/Text/Difference.rakumod` | the difference between a text before and after: one change, kept to the fewest lines |
| `lib/NX1/Text/History.rakumod` | the changes in order, for undo and redo, and whether the text is saved |
| `lib/NX1/Text/Pattern.rakumod` | a Raku regex given as words: what it matches in a text, and swapping it |
| `lib/NX1/Text/Pattern/Grammar.rakumod` | the Raku regexes nx1 takes from outside: only those that run no code |
| `lib/NX1/Text/Place.rakumod` | a place in the text: a line and a column |
| `lib/NX1/Text/Search.rakumod` | finds words in the text: the next match, and every match |
| `lib/NX1/Text/Sections.rakumod` | the sections of a text, told by how its lines are indented |
| `lib/NX1/Text/Span.rakumod` | a stretch of text between two places, lit up on the screen |
| `lib/NX1/Text/Stretch.rakumod` | a stretch: some whole lines of a text, their text, and new text in their place |
| `lib/NX1/Text/Token.rakumod` | the token at a place: the word the cursor is on |
| `lib/NX1/Text/Track.rakumod` | places in the text walked a step at a time: ahead in the order of the text, or behind in the order made |
| `lib/NX1/UI.rakumod` | the interface: takes each key and has its move done |
| `lib/NX1/UI/Asker.rakumod` | asks on the status line: a line of words, or yes, no or all |
| `lib/NX1/UI/Moves/Completing.rakumod` | the move that completes the word being typed, and what is on offer |
| `lib/NX1/UI/Moves/Files.rakumod` | the moves on files: open, write out, save, read in |
| `lib/NX1/UI/Moves/Finding.rakumod` | the moves that find: search, replace, go to line |
| `lib/NX1/UI/Moves/Folding.rakumod` | the moves that fold sections away, and keep the folds true after every key |
| `lib/NX1/UI/Moves/Browsing.rakumod` | the move that goes to another file, chosen from the file list |
| `lib/NX1/UI/Moves/ByName.rakumod` | the move that does a move by name: nx1's own, or one the person has added |
| `lib/NX1/UI/Moves/Jumping.rakumod` | the move that jumps: gives the terminal to jmp and takes it back |
| `lib/NX1/UI/Moves/Walking.rakumod` | the moves that track a track: the next one, the one before, the other track |
| `lib/NX1/UI/Moves/Steps.rakumod` | walks the steps of a track the person added, going to each step's file |
| `lib/NX1/UI/Moves/Reviewing.rakumod` | shows a change made while the person was away at its step, and takes that one change back |
| `lib/NX1/UI/Folds.rakumod` | the sections folded away: what each hides, and which row a line is on |
| `lib/NX1/UI/Help.rakumod` | the help and the hints, made from the keymap |
| `lib/NX1/UI/Hints.rakumod` | the two rows of key hints, laid out to fit the screen |
| `lib/NX1/UI/Keymap.rakumod` | which key does what, and how a key is written |
| `lib/NX1/UI/Keys.rakumod` | the keys waiting to be acted on, handed out one at a time |
| `lib/NX1/UI/Layout.rakumod` | how the terminal's rows are shared out |
| `lib/NX1/UI/Paint.rakumod` | a stretch of a row drawn in a colour, or lit up |
| `lib/NX1/UI/Prompt.rakumod` | a question on the status line and the answer being typed |
| `lib/NX1/UI/Row.rakumod` | one row of the text area, with its colours and its lit match |
| `lib/NX1/UI/Screen.rakumod` | what is on show, and how it is drawn |
| `lib/NX1/UI/Title.rakumod` | the title bar |
| `lib/NX1/UI/View.rakumod` | the window on the text: what each row shows, following the cursor |
| `lib/NX1/Update.rakumod` | `nx1 update`: nx1 replaces its own file with the latest release's, once the new file is proven |
| `lib/NX1/Update/Checksum.rakumod` | a file's sha256, as the system's own program says it |
| `lib/NX1/Update/Outcome.rakumod` | how an update ended: what happened, the versions, what went wrong |
| `lib/NX1/Update/OwnFile.rakumod` | nx1's own file: whether nx1 runs as one, and where it is |
| `lib/NX1/Update/Release.rakumod` | nx1's latest release: the file for this system, its sha256, the fetching of it |
| `lib/NX1/Version.rakumod` | the version, and whether one version is newer than another |
| `lib/NX1/Track/Step.rakumod` | a step on a track: a file, a line, a column and what is there |
| `lib/NX1/Track/Grammar.rakumod` | a step as a program prints one: `file:line[:column]: text` |
| `lib/NX1/Track/Added.rakumod` | an added track: a program that lists steps, and the running of it |
| `lib/NX1/Track/Shelf.rakumod` | the shelf of tracks: the ones a person has added, and where they are kept |
| `lib/NX1/Welcome.rakumod` | the welcome: what the screen shows at each moment since it began |
| `lib/NX1/Welcome/Canvas.rakumod` | a canvas the size of the screen that text is put on in colour |
| `lib/NX1/Welcome/Once.rakumod` | the welcome once on a machine, and how that is remembered |
| `lib/NX1/Welcome/Player.rakumod` | plays the welcome on a terminal until a key or its end |
| `lib/NX1/Welcome/Texticon.rakumod` | nx1's texticon: an arrow and then its name in block letters; and in one row for the title bar |
| `lib/NX1/Words.rakumod` | how the code asks for one of nx1's sentences |
| `lib/NX1/Words/English.rakumod` | nx1's sentences, in English |
| `rakupp/build.sh` | builds the standalone `build/nx1` with Raku++ |

## Seams and traps

What reads this repo from outside, and what must not move without telling its reader.

- Every move has a key held with Ctrl, or a key with a name of its own: no move is on a key held with Alt. `t/10-screen-parts.rakutest` pins it.
- Ctrl-J and a pasted line break are the same byte. `lib/NX1/Terminal/Decoder.rakumod` takes it as Ctrl-J (jump) only when it arrives alone, and as Enter among other bytes: take that away and a paste starts jmp at every line.
- A file goes back to disk the way it came: its line ending (`\n` or `\r\n`) and its encoding are kept, and bytes that are not UTF-8 are never rewritten. `t/07-document.rakutest` pins this; a change to how files are read or written is a change to people's files.
- `nx1 +<line>[,<column>] <file>` is the form other programs use to open a file at a place (it is what jmp's editor template takes). `t/30-command-line.rakutest` pins it, with the output and exit codes of `nx1 version` and `nx1 help`.
- nx1 runs `jmp` with no arguments and the terminal as its own, and takes leaving with exit code 0 as having gone well: anything else and nx1 waits for Enter, so that what jmp said can be read. jmp opens the file in the person's editor itself; nx1 opens nothing.
- Every nx1 already installed reads the latest release by the names of its files: `nx1-linux-x86_64`, `nx1-macos-universal`, and `.sha256` beside each, as `.github/workflows/binaries.yml` builds them and `RELEASED-FILES` in `lib/NX1/Settings.rakumod` lists them. Rename one and `nx1 update` stops working for everyone who has it. `nx1 version` says `nx1 - version <n>`, and an update reads the last word of it from the new file.
- `META6.json` lists every module under `provides`: a module added, moved or removed changes its line there too, or zef will not install it. `t/52-meta.rakutest` checks.
- zef installs every file in `bin/` as a Raku command. Only `bin/nx1` lives there.
- What nx1 says on the status line is a remark, by that one name everywhere: the editor leaves a remark, the interface and the screen `remark`, and the words are `remark.<what>`.
- Folds are the view's, not the text's: nothing about them is written to a file. The editor tells which lines each change touched (`take-line-changes`), and `lib/NX1/UI/Moves/Folding.rakumod` takes that after every key: a change that goes round it leaves folds on the wrong lines.
- Ctrl-C says where the cursor is, and copies while lines are selected: `ON-A-SELECTION` in `lib/NX1/UI/Keymap.rakumod` is the table of keys that change their move then. In a question Ctrl-C still cancels.
- Tab completes, and is a tab only where there is nothing to complete: Shift-Tab is always a tab.
- A move done by name is anything with a `name` that says what some text becomes: `new-text-for($text, :%told, :@words)`, which dies in words a person can read when it cannot. `lib/NX1/Move/Replace.rakumod` and `lib/NX1/Move/Added.rakumod` are the two there are; another is done by `lib/NX1/Move/OnAFile.rakumod` from the command line, and by `lib/NX1/UI/Moves/ByName.rakumod` in the editor, with no change to either.
- An added move is a filter, and that is a promise to everyone who has written one: it reads its lines on standard input, each ended by `\n`; what it writes takes their place; ending with anything but 0, it changes nothing and its first words are the complaint. It is told `NX1_FILE`, `NX1_FIRST_LINE` and `NX1_LAST_LINE` (and `NX1_LINE` and `NX1_COLUMN` in the editor). It lives in `moves` in nx1's config folder, or along the path as `nx1-<name>`.
- Programs read what `nx1 show`, `nx1 find`, `nx1 replace`, `nx1 undo`, `nx1 moves` and an added move print with `--json`: the schemas `nx1-show/1`, `nx1-find/1`, `nx1-change/1`, `nx1-moves/1`, `nx1-track/1` and `nx1-steps/1`. A part is added to one; a part is never renamed or taken away without a new number. Into a pipe, `nx1 show` prints each line as its number, a tab and its text. A move that could not be done prints nothing on standard output, one line on standard error, and ends with 1. `t/32-moves-on-the-command-line.rakutest` pins these.
- The words `help`, `version`, `welcome`, `update`, `moves`, `mcp`, `walk`, `show`, `find`, `replace`, `undo` and `track` are commands when they come first: a file of one of those names is edited as `nx1 ./show`. The name of an added move is a command only when a file follows it.
- A regex from a command line or a program never reaches Raku's regex engine until `lib/NX1/Text/Pattern/Grammar.rakumod` has read it. Under Raku++ a regex put into another from a string runs any code in it, so this grammar is what stands between a pattern and the person's machine: it takes only what matches text. Widen it with care, and add what it must refuse to `t/28-pattern.rakutest`. Never match with words from outside any other way.
- `nx1 mcp` writes only answers to standard output, a line each, flushed: the program that started it reads nothing else there. A tool answers with the same line of JSON as the command with `--json`, so the schemas above are what a program reads either way; a tool that fails answers with the command's one-line complaint and `isError`. The tools' names, and the names of what they take (`file`, `lines`, `sought`, `old`, `new`, `all`, `regex`, `stamp`, `words`), are read by programs: add, never rename.
- A track of changes is in the order they were made, and `^P` steps back along it; a track of matches is in the order of the text. `lib/NX1/Text/Track.rakumod` knows the two orders, and `lib/NX1/UI/Moves/Walking.rakumod` chooses.
- An added track prints steps, and that is a promise to everyone who has written one: a line `file:line: text` or `file:line:column: text` is a step, any other line is passed over, and how the program ended does not matter when it listed steps. It is the form `grep -n` and compilers print, so it must stay that.
- A change tried with `--try` writes nothing and keeps nothing: `happened` is `would-change`. A program that reads `nx1-change/1` must not take `would-change` for a change made.
- A file that is there already is written to a file beside it and renamed over it, so a reader never sees half of it. A link to a file is followed first, so the link stays; a second name for the same file (a hard link) is left on the old text.
- `^Z` takes back a change made from the command line only for the one key after it was shown at its step, and only while its lines stand as they were made: `lib/NX1/UI/Moves/Reviewing.rakumod`. Any other key and `^Z` is undo as ever.
- A file's stamp is when it was last written, how big it is and which file on the disk it is (its inode). It says "still as it was read", not "the same text": writing the same text again gives another stamp.
- The journal of a file is in nx1's state folder, never beside the file, and holds the lines each change took and gave: a file's text may be read there after the file is gone.
- A move is a method's name. The keymap binds a key to it by that name, the help reads `move.<name>` from the words, and a hint reads `hint.<name>`: rename a move in all of them at once. The tests name any that are out of step.
- `t/lib/NX1Test.rakumod` holds a stand-in for `NX1::Terminal`. The UI asks a terminal for `rows`, `columns`, `open`, `close`, `wait-for-enter`, `next-keys`, `show` and `redraw-everything`: a method added to one is added to the other.
- Raku++ reads a full name such as `NX1::Settings::REVERSE` as a call when an operator follows it. Each module gives the settings it uses short names at its top, and uses those.
- nx1 runs on Rakudo and compiles with Raku++. Run the suite under both before a release; `README.md` says how.
