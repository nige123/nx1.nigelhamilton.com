# Copyright Nige Ltd. Author: Nigel Hamilton.

#| nx1's sentences in English. Each is a template: a [-slot-] is filled in by
#| whoever asks for the sentence. The keys are grouped by the part of the
#| program that says them.
unit module NX1::Words::English;

my constant USAGE = q:to"USAGE";

    nx1 - a small text editor for the terminal, with nano's keys

    Usage:

        nx1                             -- start a new buffer
        nx1 <file>                      -- edit a file
        nx1 +<line> <file>              -- edit a file, starting at a line
        nx1 +<line>,<column> <file>     -- ... and at a column of it

        nx1 help                        -- show this help
        nx1 version                     -- show the version
        nx1 welcome                     -- play the welcome again

    A file that is itself called help, version or welcome: nx1 ./help

    Inside nx1, Ctrl-G shows every key and Ctrl-X leaves.

    USAGE

my constant HELP-INTRO = q:to"INTRO";
    nx1 is a small text editor with nano's keys.

    A key written ^X is Ctrl held with X. One written M-U is Alt held
    with U, or Esc pressed and let go, then U. Esc twice cancels a
    question, as ^C does.

    The arrows, or ^P ^N ^B ^F, move through this help.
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

    # the welcome, the first time nx1 runs
    'welcome.strapline'       => 'a small text editor with nano\'s keys',
    'welcome.first-step'      => 'Press any key to start',

    # the title bar
    'title.program'          => 'nx1 [-version-]',
    'title.modified'         => 'Modified',
    'title.new-buffer'       => 'New Buffer',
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
    'remark.nothing-to-find'   => 'Nothing to look for yet: ^W asks what',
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
    'remark.nothing-to-fold'   => 'No section here to fold: a section is the lines indented under a line',
    'remark.folded.one'        => 'Folded 1 line away · M-F opens it',
    'remark.folded.many'       => 'Folded [-count-] lines away · M-F opens them',
    'remark.folded-all.one'    => 'Folded 1 section away · M-O opens it',
    'remark.folded-all.many'   => 'Folded [-count-] sections away · M-O opens them all',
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
    'hint.write-out'          => 'Write Out',
    'hint.read-file'          => 'Read File',
    'hint.where-is'           => 'Where Is',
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

    # the help: how the keys are written, then what each deed does
    'help.intro'              => HELP-INTRO,
    'deed.show-help'          => 'Show this help',
    'deed.leave'              => 'Leave nx1, asking first about unsaved changes',
    'deed.write-out'          => 'Write the text to a file, asking for its name',
    'deed.save'               => 'Save the file without asking',
    'deed.read-file'          => 'Read another file in at the cursor',
    'deed.where-is'           => 'Search for some words',
    'deed.find-next'          => 'Go to the next match',
    'deed.find-previous'      => 'Go to the match before',
    'deed.next-one'           => 'On to the next one: the next match, or place changed',
    'deed.previous-one'       => 'Back to the one before',
    'deed.other-trail'        => 'Walk the other trail: your changes, or the matches',
    'deed.replace'            => 'Replace some words with others',
    'deed.go-to-line'         => 'Go to a line, and a column of it',
    'deed.fold'               => 'Fold the section here away, or open it again',
    'deed.fold-all'           => 'Fold every section away, or open them all',
    'deed.show-location'      => 'Say where the cursor is',
    'deed.jump'               => 'Jump with jmp: find a place, and edit there',
    'deed.cut-line'           => 'Cut the line (again to cut the next with it)',
    'deed.copy-line'          => 'Copy the line (again to copy the next with it)',
    'deed.paste'              => 'Paste what was cut or copied',
    'deed.undo'               => 'Undo the last change',
    'deed.redo'               => 'Redo the change just undone',
    'deed.move-left'          => 'Back one character',
    'deed.move-right'         => 'On one character',
    'deed.move-up'            => 'Up one line',
    'deed.move-down'          => 'Down one line',
    'deed.move-word-left'     => 'Back one word',
    'deed.move-word-right'    => 'On one word',
    'deed.move-to-line-start' => 'To the start of the line',
    'deed.move-to-line-end'   => 'To the end of the line',
    'deed.move-page-up'       => 'Up one page',
    'deed.move-page-down'     => 'Down one page',
    'deed.move-to-start'      => 'To the first line',
    'deed.move-to-end'        => 'To the last line',
    'deed.break-line'         => 'Start a new line',
    'deed.complete'           => 'Complete the word; again for the next one; else a tab',
    'deed.insert-tab'         => 'Put in a tab, whatever is on offer',
    'deed.erase-before'       => 'Rub out the character before the cursor',
    'deed.erase-after'        => 'Rub out the character under the cursor',
    'deed.redraw'             => 'Draw the screen again',
);

#| the sentence for a key, as its template; undefined when there is none
our sub sentence-for (Str $key) {
    return SENTENCES{$key};
}

#| every key that has a sentence
our sub every-key {
    return SENTENCES.keys.sort.List;
}
