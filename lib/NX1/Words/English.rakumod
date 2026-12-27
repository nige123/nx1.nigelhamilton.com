# Copyright Nige Ltd. Author: Nigel Hamilton.

#| nx1's sentences in English. Each is a template: a [-slot-] is filled in by
#| whoever asks for the sentence. The keys are grouped by the part of the
#| program that says them.
unit module NX1::Words::English;

my constant USAGE = q:to"USAGE";

    nx1 - Edit files faster - jmp to the next one

    Usage:

        nx1                             -- start a new buffer
        nx1 <file>                      -- edit a file
        nx1 +<line> <file>              -- edit a file, starting at a line
        nx1 +<line>,<column> <file>     -- ... and at a column of it

        nx1 help                        -- show this help
        nx1 version                     -- show the version
        nx1 welcome                     -- play the welcome again
        nx1 update                      -- replace nx1 with its latest release

    A file that is itself called help, version, welcome or update: nx1 ./help

    Inside nx1, Ctrl-G shows every key and Ctrl-X leaves.

    USAGE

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
    'remark.at-change'         => 'change [-number-] of [-count-] · next: line [-line-]',
    'remark.at-last-change'    => 'change [-number-] of [-count-], the last · next: round to line [-line-]',
    'remark.no-changes'        => 'Nothing has been changed yet, so there is no next one: ^W searches',
    'remark.only-changes-to-walk'  => 'Only your changes to walk so far: ^W searches for more',
    'remark.walking-matches.one'   => 'Next one: the 1 match of "[-needle-]"',
    'remark.walking-matches.many'  => 'Next one: the [-count-] matches of "[-needle-]"',
    'remark.walking-changes.one'   => 'Next one: the 1 place changed',
    'remark.walking-changes.many'  => 'Next one: the [-count-] places changed',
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
    'hint.previous-one'       => 'Previous',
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
    'move.next-one'           => 'On to the next one: the next match, or place changed',
    'move.previous-one'       => 'Back to the one before',
    'move.other-trail'        => 'Walk the other trail: your changes, or the matches',
    'move.replace'            => 'Replace some words with others',
    'move.go-to-line'         => 'Go to a line, and a column of it',
    'move.fold'               => 'Fold the section here away, or open it again',
    'move.fold-all'           => 'Fold every section away, or open them all',
    'move.show-location'      => 'Say where the cursor is; copy, while lines are selected',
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
