<!-- Copyright Nige Ltd. Author: Nigel Hamilton. -->
# nx1

**Edit files faster - jmp to the next one.**

`nx1` is a small text editor for the terminal. One key takes you on to
the next match or the next place you changed, Tab finishes the word you
are typing, and [jmp](https://github.com/nige123/jmp.nigelhamilton.com) is
a key away. It is written in Raku, has no dependencies, and compiles to a
single standalone file with [Raku++](https://github.com/ash/rakupp).

```text
  nx1                             notes.txt                          Modified
The quick brown fox
jumps over the lazy dog.



                               [ Read 2 lines ]
^G Help      ^N Next One  ^W Search    ^T Files     ^K Cut       ^Z Undo
^X Exit      ^P Previous  ^\ Replace   ^J Jump      ^U Paste     ^Y Redo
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

nx1 help                        show the command line
nx1 version                     show the version
nx1 welcome                     play the welcome again
```

A file that is itself called `help`, `version` or `welcome` is edited as
`nx1 ./help`.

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

## The next one

`^N` goes on to the next one and `^P` back to the one before (`F8` and
`F7` do the same). What "one" is depends on what you are working down:

- After a search, it is the matches. The status line says where you are
  and what comes next: `match 3 of 12 · next: line 108`.
- With nothing searched for, it is the places you have changed in this
  sitting, in the order they come in the text: `change 2 of 5 · next:
  line 40`. A place moves with its line as you edit above it, and a
  change you undo is no longer a place.

At the last one the status line says so, and the next step goes round to
the first. `^B` puts the matches down and takes up your changes, or the
other way round.

## Completion

While you type a word, nx1 offers the rest of it in grey ahead of the
cursor, from the words in the text around you: the nearest line first,
up to 2000 lines either way. `Tab` takes what is offered. `Tab` again
swaps it for the next one, and after the last comes the word as you typed
it. A name in kebab-case, or a word with an apostrophe, is one word, and
capitals are told apart.

Where there is nothing to complete, `Tab` is a tab. `Shift-Tab` is always
a tab, and `^]` does what `Tab` does.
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
- **Unsaved text is rescued.** If nx1 is stopped (the terminal closes, it
  is killed, or it fails), the text is written to the file's name with
  `.save` on the end (`nx1.save` for a buffer with no name), never over a
  file that is already there, and nx1 says where it went.

## Not yet

More is to come. These are not in this release: selecting part of a
line, more than one file at a time, highlighting for more languages,
walking jmp's hits or a command's errors as the next one, folding
Markdown by its headings, line numbers, soft wrapping of long lines, a config file, the mouse, suspending with
`^Z`, and reading from standard input. Windows is not supported: nx1 asks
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
