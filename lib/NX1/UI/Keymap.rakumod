# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Settings;
use NX1::Words;

#| Which key does what. A move is the name of a method: one of the editor's
#| (go-left, cut-line) or one of the UI's (write-out, where-is). Every
#| move has a key held with Ctrl, or a key with a name of its own (an
#| arrow, Tab, F8): none needs Alt, which not every keyboard and terminal
#| passes on.
unit module NX1::UI::Keymap;

# Settings get short names of their own here. Raku++ reads a full name such
# as NX1::Settings::CTRL-MARK as a call when an operator follows it.
my constant CTRL-MARK  = NX1::Settings::CTRL-MARK;
my constant ALT-MARK   = NX1::Settings::ALT-MARK;
my constant SHIFT-MARK = NX1::Settings::SHIFT-MARK;

# Every move and the keys that do it, in the order the help lists them.
# The first key of each is the one its hint shows.
my constant BINDINGS = (
    'show-help'          => <ctrl-g f1>,
    'leave'              => <ctrl-x f2>,
    'write-out'          => <ctrl-o f3>,
    'save'               => <ctrl-s>,
    'read-file'          => <ctrl-r f5>,
    'go-to-file'         => <ctrl-t>,
    'jump'               => <ctrl-j f4>,
    'do-a-move'          => ('ctrl-]',),

    'where-is'           => <ctrl-w f6>,
    'next-one'           => <ctrl-n f8>,
    'previous-one'       => <ctrl-p f7>,
    'other-track'        => <ctrl-b>,
    'replace'            => ('ctrl-\\',),
    'go-to-line'         => <ctrl-_>,
    'show-location'      => <ctrl-c f11>,
    'fold'               => <ctrl-f f12>,
    'fold-all'           => <ctrl-q>,

    'select-down'        => <shift-down ctrl-down>,
    'select-up'          => <shift-up ctrl-up>,
    'cut-line'           => <ctrl-k f9>,
    'copy-line'          => <ctrl-^>,
    'paste'              => <ctrl-u f10>,
    'undo'               => <ctrl-z>,
    'redo'               => <ctrl-y>,

    'go-left'          => <left>,
    'go-right'         => <right>,
    'go-up'            => <up>,
    'go-down'          => <down>,
    'go-word-left'     => <ctrl-left>,
    'go-word-right'    => <ctrl-right ctrl-space>,
    'go-to-line-start' => <home ctrl-a>,
    'go-to-line-end'   => <end ctrl-e>,
    'go-page-up'       => <page-up>,
    'go-page-down'     => <page-down ctrl-v>,
    'go-to-start'      => <ctrl-home>,
    'go-to-end'        => <ctrl-end>,

    'break-line'         => <enter>,
    'complete'           => <tab>,
    'insert-tab'         => <shift-tab>,
    'erase-before'       => <backspace>,
    'erase-after'        => <delete ctrl-d>,
    'redraw'             => <ctrl-l>,
);

# the moves that only take the cursor somewhere: the ones that work in the
# help and the file list too, and that step over a fold
my constant CURSOR-MOVES = <
    go-left          go-right       go-up       go-down
    go-word-left     go-word-right  go-page-up  go-page-down
    go-to-line-start go-to-line-end go-to-start go-to-end
>;

# the hints under the text, two to a column: read down, then across
my constant EDITING-HINTS = <
    show-help leave      next-one  previous-one  where-is  replace
    go-to-file jump      cut-line  paste         undo      redo
>;

# The keys that answer a question on the status line, or close the help,
# by what they are to: these work while the text's own keys do not.
my constant ANSWER-KEYS = %(
    'accept'     => <enter>,
    'cancel'     => <ctrl-c escape>,
    'close-help' => <ctrl-x ctrl-g ctrl-c escape f1>,
    'close-list' => <ctrl-x ctrl-t ctrl-c escape>,
    'up-a-folder'      => <backspace left>,
);

# While lines are selected, a key here does this move in place of its
# own: Ctrl-C copies the selection, as it does nearly everywhere else.
my constant ON-A-SELECTION = %(
    'ctrl-c' => 'copy-line',
);

# While a change made from the command line is shown for review, a key
# here does this move in place of its own: undo takes that change back.
my constant AT-A-CHANGE = %(
    'ctrl-z' => 'take-back-change',
);

# what a key is held with, as its name starts, and the mark that is written for it
my constant HELD-MARKS = (
    'ctrl-'  => CTRL-MARK,
    'alt-'   => ALT-MARK,
    'shift-' => SHIFT-MARK,
);

#| the keys of a binding, as a list even when there is only one
sub keys-of ($binding) {
    return $binding.value.list;
}

#| a binding the other way round: each of its keys, paired with its move
sub move-by-key ($binding) {
    return keys-of($binding).map(-> $key { Pair.new($key, $binding.key) }).Slip;
}

my %move-for = BINDINGS.map(-> $binding { move-by-key($binding) });

#| the move a key does; '' for a key that does nothing
sub move-for (Str $key --> Str) is export {
    return %move-for{$key} // '';
}

#| the move a key does while lines are selected, where that is not its
#| usual one; '' when it is
sub move-on-a-selection (Str $key --> Str) is export {
    return ON-A-SELECTION{$key} // '';
}

#| is this a move that only takes the cursor somewhere?
#| the move a key does while a change is shown for review, when that is
#| another than its own; '' when it is not
sub move-at-a-change (Str $key --> Str) is export {
    return AT-A-CHANGE{$key} // '';
}

sub goes-somewhere (Str $move --> Bool) is export {
    return so CURSOR-MOVES.grep({ $_ eq $move });
}

#| every move, in the order the help lists them
sub all-moves is export {
    return BINDINGS.map({ .key }).List;
}

#| the keys that do a move, as their labels
sub labels-for (Str $move) is export {
    my $binding = BINDINGS.first({ .key eq $move });
    return () without $binding;
    return keys-of($binding).map({ label-for($_) }).List;
}

#| the moves hinted at under the text
sub editing-hints is export {
    return EDITING-HINTS.List;
}

#| the keys to accept an answer, to cancel, or to close the help
sub keys-to (Str $answer) is export {
    return ANSWER-KEYS{$answer}.list;
}

#| is this one of the keys to accept, to cancel, or to close the help?
sub is-key-to (Str $answer, Str $key --> Bool) is export {
    return so keys-to($answer).grep({ $_ eq $key });
}

#| A key as it is written in the hints and the help: ^X for Ctrl-X. A key
#| with a name of its own (Up, PgDn) has its label in the words; a letter
#| is written as a capital.
sub label-for (Str $key --> Str) is export {
    my $held = HELD-MARKS.first({ $key.starts-with(.key) });
    return $held.value ~ label-for($key.substr($held.key.chars)) with $held;

    return phrase('key.' ~ $key) if has-phrase('key.' ~ $key);
    return $key.uc;
}
