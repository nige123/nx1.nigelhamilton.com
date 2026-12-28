# Copyright Nige Ltd. Author: Nigel Hamilton.

#| nx1's sentences in English. Each is a template: a [-slot-] is filled in by
#| whoever asks for the sentence. The keys are grouped by the part of the
#| program that says them.
unit module NX1::Words::English;

my constant USAGE = q:to"USAGE";

    nx1 - Edit files faster - jmp to the next one

        nx1 <file>                      -- edit a file; with no file, a new one
        nx1 +<line>[,<column>] <file>   -- ... starting at a line, and a column
        nx1 walk <name>                 -- ... at each step a track of yours lists

        nx1 show <file> [<lines>]       -- print a file's lines, numbered
        nx1 find <file> <text>          -- where some text is; --regex for a Raku regex
        nx1 replace <file> <old> <new>  -- swap one stretch of text for another
        nx1 undo <file>                 -- take the last such change back
        nx1 track <file>                -- track changes to it: when, who and why
        nx1 moves       nx1 mcp         -- every move and track by name; the moves as tools

        nx1 help    nx1 version    nx1 welcome    nx1 update

    A file named like a command: nx1 ./help. For a program to read: --json
    Inside nx1, Ctrl-G shows every key and Ctrl-X leaves.

    USAGE

my constant HELP-TRACKS = q:to"TRACKS";

    nx1 help tracks: a track is a list of places to go to next, from a program

        nx1 walk <name> [<words>]       -- open nx1 at the first step; ^N is the next
        ^] and its name                 -- inside nx1: take the track up as the next one

    To add a track of your own, put a program in [-folder-]
    and make it runnable. It prints a step a line, as grep -n does:

        #!/bin/sh
        # nx1-track: every TODO under here
        grep -rn TODO "${1:-.}"

        nx1 walk todo lib               -- lib/Shop.rakumod:40: TODO take the tax off

    A step is <file>:<line>: <what is there>, with :<column> after the line if
    there is one; other lines are passed over. A compiler's errors and a test
    run's failures are steps already. nx1 moves lists your tracks.

    TRACKS

my constant HELP-MCP = q:to"MCP";

    nx1 help mcp: nx1's moves as tools, for a program that speaks MCP

    The program starts nx1 itself. Give it this command, and it finds the tools:
        nx1 mcp

    show      a file's lines, numbered, with a stamp of the file as read
    find      where some text is, or where a Raku regex matches
    replace   swap one stretch of text for another, or what a regex matches
    undo      take the last such change back
    track     the changes kept for a file: when, by what, who and why
    moves     every move by name
    ...and every move you have added, each a tool under its own name.

    A change answers with the lines that went and came; try makes none, because
    says why, section names the lines. Hand a stamp back and the change is made
    only if the file is still as read. Every change is kept under the program's
    name: nx1 undo takes it back, and in nx1 ^P steps back to each for review.

    MCP

my constant HELP-MOVES = q:to"MOVES";

    nx1 help moves: a move is a thing nx1 does to a file, by name

        nx1 <move> <file> [<lines>]     -- from the command line: 12, or 10-40
        ^] and its name                 -- inside nx1: on the lines selected, or all

    To add a move of your own, put a program in [-folder-]
    and make it runnable. It reads the lines and writes what they become:

        #!/bin/sh
        # nx1-move: sort the lines
        sort

        nx1 sort-lines notes.md 3-9     -- and nx1 undo notes.md takes it back

    It is told NX1_FILE, NX1_FIRST_LINE and NX1_LAST_LINE. If it ends badly
    nothing changes, and the first thing it said is shown. nx1 moves lists them.
    --try shows what a move would change; --section='sub total' names its lines.

    MOVES

my constant HELP-INTRO = q:to"INTRO";
    nx1: Edit files faster - jmp to the next one.

    A key written ^X is Ctrl held with X. Every key here is held with
    Ctrl, or has a name of its own: none needs Alt. ^C, or Esc twice,
    cancels a question.

    The arrows, PgUp and PgDn move through this help.
    ^X closes it.
    INTRO

my constant SENTENCES = %(

    # the command line
    'cli.usage'              => USAGE,
    'cli.version'            => 'nx1 - version [-version-]',
    'cli.welcome-needs-room' => 'the welcome needs a window of at least [-columns-] columns by [-rows-] rows',
    'cli.needs-a-terminal'   => 'nx1 needs a terminal to draw on and a keyboard to read: run it without a pipe or redirect',
    'cli.one-file'           => 'nx1 edits one file at a time: nx1 <file>',
    'cli.no-such-option'     => 'nx1 has no option [-option-]: nx1 help shows what it takes (a file of that name is nx1 ./[-option-])',

    'cli.help-moves'         => HELP-MOVES,
    'cli.help-mcp'           => HELP-MCP,
    'cli.help-tracks'         => HELP-TRACKS,
    'cli.walk-needs-a-name'  => 'nx1 walk needs the name of a track: nx1 walk <name> (nx1 moves lists yours, and a file of that name is nx1 ./walk)',
    'cli.no-such-track'       => 'nx1 walk: there is no track called [-name-] in [-folder-]: nx1 help tracks shows how to add one',
    'walk.failed'            => 'nx1 walk [-name-]: [-complaint-]',
    'walk.no-steps'          => '[-name-] lists no steps: there is nowhere to go next',
    'cli.no-such-page'       => 'nx1 help has no page on [-page-]: nx1 help, nx1 help moves, nx1 help tracks or nx1 help mcp',
    'cli.find-needs-words'   => 'nx1 find needs a file and what to look for: nx1 find <file> <text>',
    'cli.needs-a-file'       => 'nx1 [-move-] needs a file: [-usage-] (a file of that name is nx1 ./[-move-])',
    'cli.replace-needs-both' => 'nx1 replace needs the text to go and the text to come: nx1 replace <file> <old> <new>',
    'cli.no-such-lines'      => 'nx1 [-move-]: [-words-] names no lines: 12 is a line, and 10-40 a run of them',
    'cli.too-many-words'     => 'nx1 [-move-] takes no more than this: [-usage-]',

    # a move by name, done on a file from the command line: what can stop it
    'on-a-file.failed'         => 'nx1 [-move-]: [-path-]: [-complaint-]',
    'on-a-file.no-such-file'   => 'there is no such file',
    'on-a-file.has-changed'    => 'it has changed since it was read: read it again, then make the change',
    'on-a-file.no-such-lines'  => 'it has no [-lines-]',
    'on-a-file.lines-or-section' => 'name the lines or a section, not both',
    'section.not-found'        => 'no line of it holds "[-words-]"',
    'section.opens-none'       => '"[-words-]" is in it, on no line that opens a section: a section is the lines indented under a line',
    'section.found-several'    => '"[-words-]" opens sections at lines [-lines-]: give more of the line meant',
    'folder.holds-too-many'    => 'the folder holds more than [-count-] text files: name a folder inside it',
    'added.could-not-run'      => '[-program-] could not be run',
    'added.said-nothing'       => 'it ended with [-ended-] and said nothing',
    'added.took-too-long'      => 'it was still running after [-seconds-] seconds, and was stopped (NX1_MOVE_SECONDS gives a move longer)',
    'added.wrote-no-text'      => 'what it wrote is not text in UTF-8',
    'track.title.one'          => 'nx1 track: [-path-], 1 change kept',
    'track.title.many'         => 'nx1 track: [-path-], [-count-] changes kept, the oldest first',
    'track.title-none'         => 'nx1 track: no change made to [-path-] from the command line is kept',
    'track.added-at'           => 'added at line [-line-]',
    'track.by'                 => 'by [-by-]',
    'track.unseen'             => '(not yet stepped back to in nx1)',
    'track.next'               => 'next:  nx1 undo [-path-]     takes back the last, [-move-]',
    'find.needs-words'         => 'there is nothing to look for',
    'find.title.one'           => 'nx1 find: [-path-], 1 place for [-words-]',
    'find.title.many'          => 'nx1 find: [-path-], [-count-] places for [-words-]',
    'find.title-none'          => 'nx1 find: [-path-] has no [-words-]',
    'find.next'                => 'next:  nx1 +[-line-],[-column-] [-path-]     opens it at the first',

    # nx1 as tools for a program: what each tool does and takes, and what
    # is said to a program that asks wrongly
    'mcp.instructions'         => 'nx1 edits text files a line-true change at a time. show a file before changing it, and hand its stamp back with the change. Each change is kept for the person to step back through in nx1, and undo takes the last one back.',
    'mcp.about.show'           => 'Show a file\'s lines, numbered from first, with a stamp of the file as read.',
    'mcp.about.find'           => 'Say where some text is in a file: each hit\'s line, column and text. Words are found whatever their capitals; with regex, sought is a Raku regex and means exactly what it says.',
    'mcp.about.replace'        => 'Swap one stretch of text in a file for another. old must be there exactly once, unless all is set; with regex, old is a Raku regex and what it matches goes. Answers with the lines that went and came.',
    'mcp.about.undo'           => 'Take back the last change made to a file by one of these tools, if the lines it left are still as it left them.',
    'mcp.about.track'          => 'List the changes kept of a file, oldest first: when each was made, by which move, who made it and why, and the lines that went and came.',
    'mcp.about.moves'          => 'List every move nx1 does to a file by name, the person\'s own included.',
    'mcp.about.added'          => 'A move added by the person: [-about-]. It works on the lines named, or all of them, and undo takes it back.',
    'mcp.about.added-unsaid'   => 'A move added by the person, which does not say what it does. It works on the lines named, or all of them, and undo takes it back.',
    'mcp.takes.file'           => 'The path of the file. For find it may be a folder: every text file under it is looked through.',
    'mcp.takes.lines'          => 'The lines to work on: "12" is a line and "10-40" a run of them. Left out, all of them.',
    'mcp.takes.sought'         => 'What to look for.',
    'mcp.takes.old'            => 'The text to go, exactly as it stands in the file.',
    'mcp.takes.new'            => 'The text to take its place, as it is.',
    'mcp.takes.all'            => 'Swap it wherever it is, and not only where it is once.',
    'mcp.takes.regex'          => 'Read what is looked for as a Raku regex. It may not hold code: no block, variable or call.',
    'mcp.takes.stamp'          => 'The stamp show gave: the change is made only if the file is still as it was read.',
    'mcp.takes.section'        => 'Work on one section in place of naming lines: some words from the line that opens it, such as "sub add-up". The section is the lines indented under that line, and the line that closes them.',
    'mcp.takes.try'            => 'Only say what would change: nothing is written or kept.',
    'mcp.takes.because'        => 'Why the change is made, in a few words. It is kept with the change for the person to read.',
    'mcp.takes.words'          => 'Words for the move itself, as its program takes them.',
    'mcp.needs-text'           => 'the tool needs [-name-], as text',
    'mcp.no-such-lines'        => '[-words-] names no lines: "12" is a line, and "10-40" a run of them',
    'mcp.not-json'             => 'the message is not JSON',
    'mcp.not-a-request'        => 'the message is not a request: it has no method',
    'mcp.no-such-method'       => 'nx1 has no method [-method-]',
    'mcp.no-such-tool'         => 'nx1 has no tool [-tool-]: tools/list names them',
    'pattern.is-empty'         => 'the pattern is empty',
    'pattern.not-a-regex'      => 'Raku does not take the pattern: [-says-]',
    'pattern.not-taken'        => 'the pattern is not a Raku regex nx1 takes, at: [-not-read-] (it takes text, classes, groups and counts, and nothing that runs code)',
    'replace.needs-old'        => 'the text to go is empty',
    'replace.not-found'        => '"[-old-]" is not in it',
    'replace.found-several'    => '"[-old-]" is in it [-count-] times: give more of the text around the one meant, or add --all',
    'undo.nothing-kept'        => 'no change made from the command line is kept for it',
    'undo.text-has-moved-on'   => 'the lines that [-move-] changed have been changed since, so it is left as it is',

    # ... and the receipt for one that was done
    'receipt.title'            => 'nx1 [-move-]: [-path-]',
    'receipt.title-tried'      => 'nx1 [-move-]: [-path-], tried only: nothing is changed',
    'receipt.tried'            => 'next:  the same without --try     makes the change',
    'receipt.changed'          => 'changed    [-lines-]',
    'receipt.changed-to.one'   => 'changed    [-lines-], now 1 line',
    'receipt.changed-to.many'  => 'changed    [-lines-], now [-count-] lines',
    'receipt.added.one'        => 'added      1 line at line [-line-]',
    'receipt.added.many'       => 'added      [-count-] lines at line [-line-]',
    'receipt.removed'          => 'removed    [-lines-]',
    'receipt.went'             => '- [-text-]',
    'receipt.came'             => '+ [-text-]',
    'receipt.more.one'         => '  ... and 1 more line',
    'receipt.more.many'        => '  ... and [-count-] more lines',
    'receipt.took-back'        => 'took back  [-move-], made [-made-at-]',
    'receipt.not-kept'         => 'not kept   the change could not be written down, so nx1 undo cannot take it back',
    'receipt.next-undo'        => 'next:  nx1 undo [-path-]     takes it back',
    'receipt.unchanged'        => 'Nothing changed: [-move-] left it as it was.',
    'receipt.done'             => 'Done: [-move-] changed it.',
    'receipt.undone'           => 'Back as it was before [-move-].',

    # `nx1 show`
    'show.title'               => 'nx1 show: [-path-], [-lines-] of [-count-]',
    'show.title-all.one'       => 'nx1 show: [-path-], its 1 line',
    'show.title-all.many'      => 'nx1 show: [-path-], all [-count-] lines',
    'show.title-empty'         => 'nx1 show: [-path-], which is empty',

    # `nx1 moves`
    'moves.title'              => 'nx1 moves: what nx1 does to a file by name',
    'moves.built-in'           => 'built in',
    'moves.added'              => 'added by you',
    'moves.none-added'         => '  none yet',
    'moves.tracks'              => 'tracks added by you',
    'moves.usage.walk'         => 'nx1 walk [-name-]',
    'moves.about.show'         => 'print a file\'s lines, numbered',
    'moves.about.find'         => 'say where some text is',
    'moves.about.replace'      => 'swap one stretch of text for another',
    'moves.about.track'        => 'track changes: each one kept, when, by what, who and why',
    'moves.about.undo'         => 'take back the last change made from here',
    'moves.usage.show'         => 'nx1 show <file> [<lines>]',
    'moves.usage.find'         => 'nx1 find <file> <text>',
    'moves.usage.replace'      => 'nx1 replace <file> <old> <new>',
    'moves.usage.track'        => 'nx1 track <file>',
    'moves.usage.undo'         => 'nx1 undo <file>',
    'moves.usage.added'        => 'nx1 [-name-] <file> [<lines>]',
    'moves.says-nothing'       => '(it does not say: # nx1-move: what it does)',
    'moves.next'               => 'next:  nx1 help moves     how to add a move of your own',

    # `nx1 update`: the screen, and then what can go wrong, each with what to do
    'update.title'           => 'nx1 update: this is version [-version-]',
    'update.fetching'        => 'fetching [-name-] ...',
    'update.row.was'         => 'was        version [-version-]',
    'update.row.now'         => 'now        version [-version-]',
    'update.row.file'        => 'file       [-file-]',
    'update.row.checked'     => 'checked    it is the file released, by its sha256, and it runs here',
    'update.updated'         => 'nx1 is now version [-version-]. On to the next one.',
    'update.already-latest'  => 'nx1 is already its latest release, version [-version-]. Nothing to do.',
    'update.kept'            => 'Left as it is: this nx1 is version [-version-] and not the file released, and the latest release, version [-latest-], is no newer.',
    'update.failed'          => 'nx1 update: [-complaint-]',
    'update.runs-from-source'    => 'this nx1 runs from its source, so there is no file to replace: update it the way it was installed, with zef or git pull',
    'update.needs-curl'          => 'curl is not on the path: install curl, then nx1 update',
    'update.needs-sha256'        => 'neither sha256sum nor shasum is on the path: install one, then nx1 update',
    'update.no-file-for-system'  => 'no file of nx1 is released for [-system-]: build it from its source, as the README says',
    'update.cannot-write'        => 'nx1 may not write in [-folder-]: run it with the right to, as in sudo nx1 update',
    'update.cannot-reach'        => 'the latest release could not be read at [-from-]: check the network, then nx1 update',
    'update.cannot-fetch'        => '[-name-] could not be fetched, so nx1 is as it was: check the network, then nx1 update',
    'update.checksum-differs'    => 'the file fetched is not the file released (its sha256 differs), so nx1 is as it was: nx1 update tries again',
    'update.does-not-run'        => 'the latest release does not run on this system, so nx1 is as it was: build it from its source, as the README says',
    'update.cannot-replace'      => 'the new file could not be put at [-file-], so nx1 is as it was',

    # the welcome, the first time nx1 runs
    'welcome.strapline'       => 'Edit files faster - jmp to the next one',
    'welcome.first-step'      => 'Press any key to start',

    # the title bar
    'title.modified'         => 'Modified',
    'title.help'             => 'The keys',

    # what nx1 remarks on the status line
    'remark.welcome'           => 'Welcome to nx1. ^G shows every key',
    'remark.new-file'          => 'New File',
    'remark.read.one'          => 'Read 1 line',
    'remark.read.many'         => 'Read [-count-] lines',
    'remark.kept-as-latin1'    => '(not UTF-8: each byte is kept just as it is)',
    'remark.will-recompose'    => '(accents made of two characters will be saved as one)',
    'remark.wrote.one'         => 'Wrote 1 line',
    'remark.wrote.many'        => 'Wrote [-count-] lines',
    'remark.read-in.one'       => 'Read in 1 line',
    'remark.read-in.many'      => 'Read in [-count-] lines',
    'remark.replaced.one'      => 'Replaced 1 occurrence',
    'remark.replaced.many'     => 'Replaced [-count-] occurrences',
    'remark.cancelled'         => 'Cancelled',
    'remark.unbound-key'       => '[-key-] does nothing here. ^G shows every key',
    'remark.not-found'         => '"[-needle-]" not found',
    'remark.only-match'        => 'This is the only occurrence',
    'remark.at-match'          => 'match [-number-] of [-count-] · next: line [-line-]',
    'remark.at-last-match'     => 'match [-number-] of [-count-], the last · next: round to line [-line-]',
    'remark.only-change'       => 'This is the only place changed',
    'remark.at-reviewed-change' => 'change [-number-] of [-count-] · [-move-][-who-] · ^Z takes it back',
    'remark.took-back-change'  => 'Took back the [-move-][-who-] · ^Z puts it back',
    'review.by'                => ' by [-by-]',
    'review.because'           => ': [-because-]',
    'review.went'              => ' - ',
    'review.came'              => ' + ',
    'review.no-lines'          => '(no lines)',
    'review.and-more'          => '   (and [-count-] more)',
    'remark.at-change'         => 'change [-number-] of [-count-] · back: line [-line-]',
    'remark.at-first-change'   => 'change 1 of [-count-], the first made · back: round to the latest, line [-line-]',
    'remark.no-changes'        => 'Nothing has been changed yet, so there is no track to step back along: ^W searches',
    'remark.only-changes-to-walk'  => 'Only your changes to walk so far: ^W searches for more',
    'remark.walking-matches.one'   => 'Next one: the 1 match of "[-needle-]"',
    'remark.walking-matches.many'  => 'Next one: the [-count-] matches of "[-needle-]"',
    'remark.walking-steps.one'     => 'Next one: the 1 step of [-name-]',
    'remark.walking-steps.many'    => 'Next one: the [-count-] steps of [-name-]',
    'remark.at-step'               => '[-name-] step [-number-] of [-count-][-said-] · next step: [-where-]',
    'remark.only-step'             => '[-name-]: this is its only step[-said-]',
    'remark.step-says'             => ' · [-said-]',
    'remark.walking-changes.one'   => 'The track of changes: 1 place · ^P steps back to it',
    'remark.walking-changes.many'  => 'The track of changes: [-count-] places · ^P steps back, the latest first',
    'remark.selected.one'      => '1 line selected · ^C copies it, ^K cuts it',
    'remark.selected.many'     => '[-count-] lines selected · ^C copies them, ^K cuts them',
    'remark.nothing-to-fold'   => 'No section here to fold: a section is the lines indented under a line',
    'remark.folded.one'        => 'Folded 1 line away · [-key-] opens it',
    'remark.folded.many'       => 'Folded [-count-] lines away · [-key-] opens them',
    'remark.folded-all.one'    => 'Folded 1 section away · [-key-] opens it',
    'remark.folded-all.many'   => 'Folded [-count-] sections away · [-key-] opens them all',
    'remark.opened-fold'       => 'Opened the fold',
    'remark.opened-all-folds'  => 'Opened every fold',
    'remark.completed'         => '[-word-] · [-number-] of [-count-] · Tab for the next one',
    'remark.completed-only'    => '[-word-] · the only one that fits',
    'remark.back-to-typed'     => 'Back to what you typed · Tab goes round again',
    'remark.not-a-line'        => 'That is not a line number: try 12, or 12,5 for a column too',
    'remark.location'          => 'line [-line-] of [-lines-], column [-column-] of [-columns-]',
    'remark.no-jmp'            => 'Cannot find [-command-]: zef install jmp, or name yours in NX1_JMP',
    'remark.read-again'        => 'Read [-path-] again: it changed on disk',
    'remark.changes-to-walk.one'   => '1 place changed from the command line: ^P steps back to it',
    'remark.changes-to-walk.many'  => '[-count-] places changed from the command line: ^P steps back',
    'remark.no-such-move'      => 'No move or track called [-name-]: ^G shows the keys, and nx1 moves the ones added',
    'remark.several-moves'     => '[-name-] could be [-moves-]: type more of it',
    'remark.move-changed.one'  => '[-name-] changed 1 line · ^Z takes it back',
    'remark.move-changed.many' => '[-name-] changed [-count-] lines · ^Z takes it back',
    'remark.move-unchanged'    => '[-name-] left the lines as they were',
    'remark.move-failed'       => '[-name-]: [-complaint-]',
    'remark.changed-on-disk'   => '[-path-] has changed on disk. Saving will ask before writing over it',

    # what a line that hides a folded section says after its text
    'fold.hides.one'         => '··· 1 line',
    'fold.hides.many'        => '··· [-count-] lines',

    # what is said, once the terminal is given back, after nx1 has had to stop
    'rescue.kept'            => 'nx1 had to stop. Your unsaved text is in [-path-]',
    'rescue.failed'          => 'nx1 had to stop, and could not keep your unsaved text in [-path-]',

    # ... and what the editor remarks about a key it could not do
    'remark.nothing-to-cut'   => 'Nothing to cut here',
    'remark.cut-selection'    => 'Cut the lines selected · ^U pastes them',
    'remark.copied-selection' => 'Copied the lines selected · ^U pastes them',
    'remark.nothing-to-copy'  => 'Nothing to copy here',
    'remark.nothing-to-paste' => 'Nothing has been cut or copied yet',
    'remark.nothing-to-undo'  => 'Nothing to undo',
    'remark.nothing-to-redo'  => 'Nothing to redo',
    'remark.undid'            => 'Undid the last change',
    'remark.redid'            => 'Made the change again',

    # said on the terminal itself, while jmp has had it
    'jmp.press-enter'         => 'jmp stopped early. Press Enter to go back to nx1',

    # questions on the status line
    'ask.save-before-leaving' => 'Save the changes before leaving?',
    'ask.save-before-going'   => 'Save the changes before going to another file?',
    'ask.file-to-write'       => 'File name to write:',
    'ask.write-over'          => '"[-path-]" is already there. Write over it?',
    'ask.write-over-changed'  => '"[-path-]" has changed on disk since it was read. Write over it?',
    'ask.file-to-read'        => 'File to read in:',
    'ask.search'              => 'Search:',
    'ask.search-again'        => 'Search [[-needle-]]:',
    'ask.replace-what'        => 'Search (to replace):',
    'ask.replace-with'        => 'Replace with:',
    'ask.replace-this'        => 'Replace this one?',
    'ask.move-to-do'          => '>',
    'ask.line-and-column'     => 'Go to line (12, or 12,5 for a column too):',

    # files
    'file.is-a-directory'     => '"[-path-]" is a directory',
    'file.cannot-read'        => 'Cannot read [-path-]: [-reason-]',
    'file.cannot-write'       => 'Cannot write [-path-]: [-reason-]',
    'file.not-in-encoding'    => 'Not saved: this file is not UTF-8, and a character typed here has no byte in it',

    # the key hints: a word or two each
    'hint.show-help'          => 'Help',
    'hint.leave'              => 'Exit',
    'hint.write-out'          => 'Save As',
    'hint.read-file'          => 'Insert File',
    'hint.where-is'           => 'Search',
    'hint.go-to-file'         => 'Files',
    'hint.previous-one'       => 'Back',
    'hint.open'               => 'Open',
    'hint.up-a-folder'              => 'Up a folder',
    'hint.close-list'         => 'Close',
    'hint.replace'            => 'Replace',
    'hint.cut-line'           => 'Cut',
    'hint.paste'              => 'Paste',
    'hint.undo'               => 'Undo',
    'hint.redo'               => 'Redo',
    'hint.show-location'      => 'Location',
    'hint.go-to-line'         => 'Go To Line',
    'hint.next-one'           => 'Next One',
    'hint.jump'               => 'Jump',
    'hint.do-a-move'          => 'What Next',
    'hint.accept'             => 'Accept',
    'hint.cancel'             => 'Cancel',
    'hint.yes'                => 'Yes',
    'hint.no'                 => 'No',
    'hint.all'                => 'All',
    'hint.close-help'         => 'Close',

    # the letter that gives each answer to a yes-or-no question
    'choice.yes'              => 'y',
    'choice.no'               => 'n',
    'choice.all'              => 'a',

    # how a key is written where it has a name of its own
    'key.up'                  => 'Up',
    'key.down'                => 'Down',
    'key.left'                => 'Left',
    'key.right'               => 'Right',
    'key.page-up'             => 'PgUp',
    'key.page-down'           => 'PgDn',
    'key.home'                => 'Home',
    'key.end'                 => 'End',
    'key.enter'               => 'Enter',
    'key.tab'                 => 'Tab',
    'key.shift-tab'           => 'Shift-Tab',
    'key.delete'              => 'Del',
    'key.backspace'           => 'Bksp',
    'key.escape'              => 'Esc',
    'key.space'               => 'Space',

    # the help: how the keys are written, then what each move does
    'help.intro'              => HELP-INTRO,
    'move.show-help'          => 'Show this help',
    'move.leave'              => 'Leave nx1, asking first about unsaved changes',
    'move.write-out'          => 'Write the text to a file, asking for its name',
    'move.save'               => 'Save the file without asking',
    'move.read-file'          => 'Read another file in at the cursor',
    'move.go-to-file'         => 'Go to another file, chosen from a list of the folder',
    'move.where-is'           => 'Search for some words',
    'move.next-one'           => 'On to the next one: the next match; or forward along the track of changes',
    'move.previous-one'       => 'Back to the one before: the match before; or the change made before, latest first. One made from the command line is shown: ^Z takes it back',
    'move.other-track'        => 'Take up the next track to walk: the changes made, the matches, one of yours',
    'move.replace'            => 'Replace some words with others',
    'move.go-to-line'         => 'Go to a line, and a column of it',
    'move.fold'               => 'Fold the section here away, or open it again',
    'move.fold-all'           => 'Fold every section away, or open them all',
    'move.show-location'      => 'Say where the cursor is; copy, while lines are selected',
    'move.do-a-move'          => 'What next? Do a move by name, one of these or one you have added; or take up a track',
    'move.jump'               => 'Jump with jmp: search for the word at the cursor',
    'move.select-down'        => 'Select this line; again to take in the line below',
    'move.select-up'          => 'Select this line; again to take in the line above',
    'move.cut-line'           => 'Cut the lines selected, or this line (again for the next)',
    'move.copy-line'          => 'Copy the lines selected (^C does too), or this line (again for the next)',
    'move.paste'              => 'Paste what was cut or copied',
    'move.undo'               => 'Undo the last change',
    'move.redo'               => 'Redo the change just undone',
    'move.go-left'          => 'Back one character',
    'move.go-right'         => 'On one character',
    'move.go-up'            => 'Up one line',
    'move.go-down'          => 'Down one line',
    'move.go-word-left'     => 'Back one word',
    'move.go-word-right'    => 'On one word',
    'move.go-to-line-start' => 'To the start of the line',
    'move.go-to-line-end'   => 'To the end of the line',
    'move.go-page-up'       => 'Up one page',
    'move.go-page-down'     => 'Down one page',
    'move.go-to-start'      => 'To the first line',
    'move.go-to-end'        => 'To the last line',
    'move.break-line'         => 'Start a new line',
    'move.complete'           => 'Complete the word; again for the next one; else a tab',
    'move.insert-tab'         => 'Put in a tab, whatever is on offer',
    'move.erase-before'       => 'Rub out the character before the cursor',
    'move.erase-after'        => 'Rub out the character under the cursor',
    'move.redraw'             => 'Draw the screen again',
);

#| the sentence for a key, as its template; undefined when there is none
our sub sentence-for (Str $key) {
    return SENTENCES{$key};
}

#| every key that has a sentence
our sub every-key {
    return SENTENCES.keys.sort.List;
}
