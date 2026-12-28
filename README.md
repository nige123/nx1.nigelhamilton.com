<!-- Copyright Nige Ltd. Author: Nigel Hamilton. -->
# nx1

**Edit files faster - jmp to the next one.**

`nx1` is an extensible terminal editor for people, that AI can use too.
It is there so that both can edit files fast and in a safe way, people
first.

- **Flow.** One key jumps to the next thing: the next match, the change
  before this one, a hit in
  [jmp](https://github.com/nige123/jmp.nigelhamilton.com). Tab finishes
  the word you are typing.
- **Safe.** A change a program makes is exact, is refused if the file
  has moved on, is kept so that it can be taken back, and is on a trail
  you step back along to read what was done. Unsaved text is never
  silently lost.
- **Extensible.** Any program that reads lines and writes lines is a
  move you can add. It then works at a key, by name from the command
  line, and as a tool over MCP.

It is written in Raku, has no dependencies, and compiles to a single
standalone file with [Raku++](https://github.com/ash/rakupp).

```text
  nx1                             notes.txt                          Modified
The quick brown fox
jumps over the lazy dog.



                               [ Read 2 lines ]
^G Help      ^N Next One  ^W Search    ^T Files     ^K Cut       ^Z Undo
^X Exit      ^P Back      ^\ Replace   ^J Jump      ^U Paste     ^Y Redo
```

## Install

From the ecosystem:

```bash
zef install nx1
```

From a checkout:

```bash
zef install .
```

Or run it from a checkout without installing:

```bash
raku -Ilib bin/nx1 notes.txt
```

## Standalone binary

`nx1` builds into one native file with Raku++ (`rakupp`), so a machine needs
neither Rakudo nor zef. Each
[release](https://github.com/nige123/nx1.nigelhamilton.com/releases) has
one for Linux and one for macOS, with a checksum beside it:

```bash
curl -L -o nx1 https://github.com/nige123/nx1.nigelhamilton.com/releases/latest/download/nx1-linux-x86_64
chmod +x nx1
./nx1 notes.txt
```

| File | Runs on | Needs |
|---|---|---|
| `nx1-linux-x86_64` | Linux x86_64 with glibc 2.38 or newer: Ubuntu 24.04, Debian 13, Fedora 41 | libc and libm |
| `nx1-macos-universal` | macOS 11 or newer, Apple silicon and Intel in one file | libSystem and libc++ |

The Linux file does not run on Ubuntu 22.04 or Debian 12, whose glibc is
older.

### Updating

```bash
nx1 update
```

nx1 replaces its own file with the latest release's. It fetches the new
file to beside the old one, and puts it in place only once it is the file
released (by its sha256), runs on this machine, and is newer. If any of
that fails, nx1 is as it was, and says what to do. It needs `curl`, and
`sha256sum` or `shasum`.

An nx1 that runs from its source has no file to replace: update that one
with zef or `git pull`.

To build it yourself:

```bash
rakupp/build.sh            # compiles build/nx1
build/nx1 notes.txt
```

Raku++ does not cross-compile, so each system builds its own file, in
`.github/workflows/binaries.yml`. A file is kept only once it has run
alone, away from Raku++ and the source, and passed the whole suite. Built
with Raku++ 5.12.0.

## Use

```text
nx1                             start a new buffer
nx1 <file>                      edit a file
nx1 +<line> <file>              edit a file, starting at a line
nx1 +<line>,<column> <file>     ... and at a column of it

nx1 show <file> [<lines>]       print a file's lines, numbered
nx1 find <file> <text>          say where some text is; --regex for a Raku regex
nx1 replace <file> <old> <new>  swap one stretch of text for another
nx1 undo <file>                 take the last such change back
nx1 moves                       every move by name, yours included
nx1 mcp                         serve the moves as tools, for a program

nx1 help                        show the command line
nx1 help moves                  how to add a move of your own
nx1 help mcp                    the tools a program is offered
nx1 version                     show the version
nx1 welcome                     play the welcome again
nx1 update                      replace nx1 with its latest release
```

A file that is itself called `help`, `show` or any other of these words
is edited as `nx1 ./help`. [Moves by name](#moves-by-name) has the rest.

## Keys

Every key is held with Ctrl, or has a name of its own: none needs Alt.
`^X` is Ctrl held with X. **Ctrl-G shows every key** inside nx1; these are
the ones to start with:

| Key | Does |
|---|---|
| `^G` | show the help |
| `^X` | leave, asking first about unsaved changes |
| `^S` | save |
| `^O` | save as: write the text to a file, asking for its name |
| `^T` | go to another file, chosen from a list of the folder |
| `^R` | read another file in at the cursor |
| `^W` | search |
| `^N` / `^P` | on to the next one, or back: the next match, or the next place changed |
| `^B` | walk the other trail: your changes, or the matches |
| `^\` | replace: yes, no, or all, at each match |
| `^_` | go to a line (`12`), or a line and column (`12,5`) |
| `^J` | jump with jmp: search in files for the word at the cursor |
| `^]` | what next: do a move by name, one of nx1's own or one you have added |
| `Tab` | finish the word being typed; again for the next one; a tab where there is nothing to finish |
| `^F` / `^Q` | fold the section here away, or every section; again to open |
| `Shift-Down` / `Shift-Up` | select whole lines: the cursor's line first, then a line more each press; `^Down` / `^Up` do the same |
| `^K` | cut the lines selected, or the cursor's line; cut again to take the next with it |
| `^C` | copy the lines selected; with none selected it says where the cursor is |
| `^^` | copy the lines selected, or the cursor's line (Ctrl with 6); copy again to take the next with it |
| `^U` | paste what was cut or copied |
| `^Z` / `^Y` | undo / redo |
| `^C` | say where the cursor is |
| arrows, `Home`, `End`, `PgUp`, `PgDn` | move; `^Left` and `^Right` move by a word |

`Home` and `End` also answer to `^A` and `^E`, and most moves to a
function key, which the help lists.

## Selecting a block

`Shift-Down` selects the cursor's line, and each `Shift-Down` after it takes
in the line below; `Shift-Up` takes in the line above, or gives one back.
`^Down` and `^Up` do the same, for a terminal that keeps the shifted arrows
to itself. The lines selected are lit. `^C` (or `^^`) copies them and `^K` cuts
them, and `^U` pastes them wherever the cursor then is. Any other key lets the selection go.

## The file list

`^T` shows the folder the file is in, a name to a row: the way up first,
then the folders, then the files. The arrows choose a name and `Enter`
opens it: a folder is listed in its turn, and a file is gone to, in place
of the one you were editing. `Backspace` goes up a folder, a letter goes
to the next name that starts with it, and `^X` closes the list. Unsaved
text is asked about before it is left.

## The next one, and the trail

`^N` goes on to the next one and `^P` back to the one before (`F8` and
`F7` do the same). There are two things to walk, and they point
different ways:

- **The matches lie ahead.** After a search, `^N` is the next match down
  the text, and the status line says where you are and what comes next:
  `match 3 of 12 · next: line 108`. At the last one it says so, and the
  next step goes round to the first.
- **The changes lie behind: they are the trail.** With nothing searched
  for, `^P` steps back to the latest change, then to the one made before
  it, and so on to the first: `change 4 of 5 · back: line 12`. `^N`
  comes forward again. A place moves with its line as you edit above it,
  and a change you undo is no longer on the trail.

The trail holds the changes of this sitting, and before them the ones
made to the file from the command line or by a program since you last
looked: open the file and nx1 says how many places were changed, and `^P`
steps back through them. `^B` puts the matches down and takes up the trail, or the other
way round.

## Completion

While you type a word, nx1 offers the rest of it in grey ahead of the
cursor, from the words in the text around you: the nearest line first,
up to 2000 lines either way. `Tab` takes what is offered. `Tab` again
swaps it for the next one, and after the last comes the word as you typed
it. A name in kebab-case, or a word with an apostrophe, is one word, and
capitals are told apart.

Where there is nothing to complete, `Tab` is a tab. `Shift-Tab` is always
a tab.
Where colour is not wanted nothing is shown ahead of the cursor, and
`Tab` still completes.

## Folding

`^F` (or `F12`) folds away the section at the cursor: the lines indented
under its line, or under the line that opens the section it is in. The
line stays, and says how much it hides:

    sub draw-the-name {  ··· 11 lines
    }

`^F` on a folded line opens it again. `^Q` folds every outermost
section away, or opens them all when any is folded.

- Moving the cursor steps over a fold.
- A search, a jump to a line or an undo that lands inside a fold opens it.
- A fold opens when its own line is changed, and moves with its line when
  lines are put in or taken out above it.
- Sections are told by indentation, so folding works in any language.
  Folds are only how the text is shown: nothing about them is saved.

## The welcome

The first time nx1 runs on a machine it plays a short welcome: an arrow
comes in from the left, nx1's name is typed after it in block letters,
and then what nx1 is for and the few keys to know. It finishes with the
name in solid blue. Any key ends it and
starts the editor; the key is not typed into your text. After that it plays only when asked for:

    nx1 welcome

nx1 remembers that it has played in `$XDG_STATE_HOME/nx1/welcomed`
(`~/.local/state/nx1/welcomed` where that is not set). Set `NX1_MOTION` to
`0`, `no` or `off` and the welcome is shown whole and still; set `NO_COLOR`
and it is drawn without colour. A window smaller than 48 columns by 16
rows is too small for it, and nx1 keeps it for another time.

## With jmp

[jmp](https://github.com/nige123/jmp.nigelhamilton.com) opens the file and
line you choose in your editor. To make that editor nx1, set this in
`~/.jmp`:

    editor.command.template   = nx1 +[-line-number-] [-filename-]

It works the other way round too. Inside nx1, `^J` (or `F4`) hands the
terminal to jmp:

- **On a word**, jmp searches in files for it, as `jmp in <word>` does:
  put the cursor on a name and `^J` shows everywhere it is used. A name
  in kebab-case is one word, and the word that ends just before the
  cursor counts too.
- **Anywhere else** (a blank line, a space between words), jmp opens on
  your recent jmps.

Choose a place and jmp opens it in your editor. Leave jmp and you are
back in nx1, with your text as you left it.

- If the file nx1 holds was changed while you were away, nx1 reads it
  again. If you had unsaved changes of your own, nx1 keeps them, says the
  file has changed, and asks before saving writes over it.
- jmp opens on your recent jmps. Where there are none yet it has nothing
  to show, and nx1 comes straight back: make one with `jmp in <words>`.
- nx1 runs the `jmp` on your path. Set `NX1_JMP` to run another: a
  checkout's `dev/jmp-dev`, say.

## Moves by name

ed was for people, sed was for scripts, and nx1 is the next one: an
editor for whoever is making the changes, at the keys or from a program.
A **move** is a thing nx1 does. Most have a key. Some also have a name
you can ask for from the command line, with no screen at all:

```text
nx1 show notes.md 10-40         print lines 10 to 40, numbered
nx1 find notes.md cat           say where "cat" is: line, column, text
nx1 replace notes.md cat dog    swap "cat" for "dog", where it is there once
nx1 undo notes.md               take that back
nx1 moves                       list every move by name
```

`nx1 replace` takes the text to go exactly as it stands, line breaks and
all. Text that is not there, or is there several times, changes nothing
and says so: add more of the text around the one you mean, or `--all` to
swap every one. Text that starts with a hyphen goes after a `--`.

`nx1 find` looks for words the way the editor's search does, capitals
not told apart. With `--regex`, `find` and `replace` take a Raku regex
in place of the text, and it means exactly what it says:

```text
nx1 find notes.md --regex '<< cat >>'               the word, not "concatenate"
nx1 find lib/Shop.rakumod --regex 'sub \s+ <[\w-]>+'
nx1 replace notes.md --regex '\d ** 4 \- \d\d' DATE --all
```

A regex is read by a grammar before Raku sees it, and one that could run
code is refused: no block, no variable, no call. What it may hold is
text, quoted text, escapes, classes, groups, counts, anchors and the
adverbs (`:i`). What takes the place of a match goes in as it is.

Each change says which lines changed, what went and what came, and ends
with the way to take it back:

```text
nx1 replace: notes.md

changed    line 12
- the cat sat
+ the dog sat

next:  nx1 undo notes.md     takes it back
```

Changes made this way are **kept**, 50 to a file, in nx1's own folder
(`~/.local/state/nx1/changes`), never beside your file. `nx1 undo` takes
the last one back, as long as the lines it changed are still as it left
them. And the next time you open the file in nx1, it says how many
changes were made from the command line, and `^P` steps back through
them, the latest first: the quick way to read what a script or an agent
did.

### Adding a move of your own

Any program that reads lines and writes lines is a move. Put it in
`~/.config/nx1/moves`, make it runnable, and its file's name is the
move's name:

```sh
#!/bin/sh
# nx1-move: sort the lines
sort "$@"
```

```text
nx1 sort-lines notes.md         sort the whole file
nx1 sort-lines notes.md 3-9     sort lines 3 to 9
nx1 sort-lines notes.md 3-9 -r  ... and hand -r to the move
```

Inside nx1, `^]` asks what next at a `>`, as a shell does. Type a move's
name and it is done: on the lines selected, or on all of them when none are. The start of a name will do
when no other move starts that way, and `^Z` takes the change back.
nx1's own moves can be done by name there too (`^G` lists them).

- **It is a filter.** The lines come in on standard input, each ended by
  a line break. What the move writes takes their place. So `sort`,
  `fmt`, `jq .` and `column -t` are each a move in three lines.
- **Ending badly changes nothing.** If the move ends with anything but
  0, the text is left as it was and the first thing the move said on
  standard error is shown.
- **It is told about the text**: `NX1_FILE`, `NX1_FIRST_LINE` and
  `NX1_LAST_LINE`; and inside nx1, `NX1_LINE` and `NX1_COLUMN`, where the
  cursor is.
- **It says what it does** in a comment in its own file: the words after
  `nx1-move:` are what `nx1 moves` shows for it.
- **A name is small letters, digits and hyphens.** A program anywhere on
  your path called `nx1-<name>` is a move too; one in the moves folder
  comes first. nx1's own names cannot be taken.
- `XDG_CONFIG_HOME` and `XDG_STATE_HOME` move the two folders, as they do
  for other programs.

### For a program

A script or a coding agent asks for the same moves and adds `--json`,
which gives one line with the same facts:

```text
nx1 show notes.md 10-40 --json
{"file":"notes.md","first":10,"lines":212,"schema":"nx1-show/1","stamp":"...","text":["..."]}

nx1 replace notes.md cat dog --stamp=... --json
{"after":["the dog sat"],"before":["the cat sat"],"file":"notes.md","first":12,"happened":"changed","kept":true,"move":"replace","schema":"nx1-change/1","stamp":"..."}

nx1 moves --json                every move, what it does, how it is asked for
```

- **The stamp** says "only if the file is still as I read it". `nx1 show
  --json` gives it; hand it back as `--stamp=...` and a file that anything
  has written to since is left alone. Every change gives the new stamp.
- **A move that could not be done** prints nothing on standard output,
  one line on standard error, and ends with 1. The file is as it was.
- **Into a pipe**, `nx1 show` prints each line alone: its number, a tab,
  its text.
- **Into a pipe**, `nx1 find` prints each place alone: its line, its
  column and its text, parted by tabs. Text that is not there is no
  failure: nothing is printed.
- The schemas are `nx1-show/1`, `nx1-find/1`, `nx1-change/1` and
  `nx1-moves/1`. A part may be added to one; none is renamed or taken
  away without a new number.

### As tools, over MCP

`nx1 mcp` serves the same moves as tools to a program that speaks the
Model Context Protocol. The program starts nx1 itself; give it the
command `nx1 mcp` and it finds the tools:

```json
{ "command": "nx1", "args": ["mcp"] }
```

- **The tools** are `show`, `find`, `replace`, `undo` and `moves`, and
  every move you have added, each under its own name with what it says
  it does. Add a filter to `~/.config/nx1/moves` and the program has a
  new tool the next time it asks.
- **Each answers** with the line of JSON the command gives with
  `--json`. A tool that could not be done answers with the one-line
  complaint and is marked as failed; the file is as it was.
- **A stamp** from `show` is handed back to `replace` as `stamp`, and a
  regex is asked for with `regex`. A regex that could run code is
  refused, as on the command line.
- nx1 answers on standard input and output, a message a line, and writes
  nothing else there. Typed at a terminal, `nx1 mcp` says what it is for.

## Syntax highlighting

Five languages are highlighted, each told by what the file's name ends in:

| Language | Files | What is highlighted |
|---|---|---|
| Raku | `.raku` `.rakumod` `.rakutest` `.rakudoc` (and `.p6` `.pm6` `.pl6` `.t6`) | comments and pod, strings and heredocs, regexes, numbers and named values, keywords, the names of types |
| Perl | `.pl` `.pm` `.pod` `.psgi` `.cgi` | comments and pod, strings and heredocs, regexes, numbers, keywords and built-in functions, the names of packages |
| JSON | `.json` | keys, strings, and numbers, `true`, `false` and `null` |
| YAML | `.yml` `.yaml` | keys, comments, quoted strings, blocks of text, values that are not strings, anchors, aliases and tags |
| Markdown | `.md` `.markdown` `.mkd` | headings, quotes, list marks, code and fenced blocks of code, emphasis, links |

A file whose name says nothing is told by how it opens: a script line
that names Raku or Perl, or `use v6` near the top. A test called `.t` is
Raku's when it says `use v6`, and otherwise Perl's.

The colours are the terminal's own, so they follow its theme. Set
`NO_COLOR` to anything and nx1 draws the text plain.

The highlighting is a reading by eye, a line at a time, and not a parse.
Pod, heredocs, fenced code and YAML's blocks of text are followed from
line to line; a string or a regex that runs over several lines is
highlighted on its first line only.

## What nx1 does with your file

- **Line endings are kept.** A file whose lines end `\r\n` (from Windows) is
  written back that way; one that ends `\n` stays `\n`.
- **A file ends with a line break.** If the last line has words on it and
  no line break after it, one is added when the file is written.
- **Bytes that are not UTF-8 are kept.** A file that is not valid UTF-8 is
  read as Latin-1, a character for each byte, and written back byte for
  byte. The status line says so when the file is opened. A character typed
  into such a file that has no Latin-1 byte cannot be saved in it, and nx1
  says so and does not write the file.
- **Accents written as two characters are saved as one.** Raku holds text
  in composed form, so a file that writes `é` as `e` followed by a combining
  accent is written back with the single character `é`. The text reads the
  same; the bytes differ. The status line says so when such a file is
  opened.
- **Writing over another file is asked about** first.
- **A move from the command line writes the file at once.** There is
  nobody to ask, so it is the change itself that is kept, to be taken
  back with `nx1 undo`. If you have the file open in nx1 with changes of
  your own, they stay: nx1 asks before saving writes over the file.
- **Unsaved text is rescued.** If nx1 is stopped (the terminal closes, it
  is killed, or it fails), the text is written to the file's name with
  `.save` on the end (`nx1.save` for a buffer with no name), never over a
  file that is already there, and nx1 says where it went.

## Not yet

More is to come. These are not in this release: selecting part of a
line, more than one file at a time, highlighting for more languages,
walking jmp's hits or a command's errors as the next one, folding
Markdown by its headings, line numbers, soft wrapping of long lines, a config file, the mouse, suspending with
`^Z`, and reading from standard input. For moves by name: a time limit
on an added move, moves that take a place within a line, what a regex
captured in what replaces it, and finding in more than one file. Windows is not supported: nx1 asks
`stty` for the terminal.

## Requirements

- Rakudo (developed and tested on 2026.09), or the standalone binary
- Linux or macOS, in a terminal that speaks the usual escape sequences
  (xterm and everything like it)
- `stty` on the `PATH`, as every Linux and macOS has

nx1 is developed on Linux. On macOS the suite passes, under Raku++ and
against the compiled file, with a stand-in terminal; nx1 has not yet been
driven there in a real terminal, because the test that does so needs the
util-linux `script` command.

## Developing

`SOURCE-MAP.md` says where to go to change a thing. The suite runs under
both compilers, and against the compiled file:

```bash
prove --ext .rakutest -e 'raku -Ilib' t/
prove --ext .rakutest -e 'rakupp -Ilib' t/

rakupp/build.sh
NX1_TEST_BIN=$PWD/build/nx1 prove --ext .rakutest -e 'rakupp -Ilib' t/
```

The interface is tested with a stand-in terminal that plays a script of
keys, and `t/40-in-a-terminal.rakutest` runs the real nx1 in a
pseudo-terminal where the util-linux `script` command is to be had.

## Licence

Apache Licence 2.0. See `LICENSE`.
