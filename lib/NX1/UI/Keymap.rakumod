# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Settings;
use NX1::Words;

#| Which key does what. A deed is the name of a method: one of the editor's
#| (move-left, cut-line) or one of the UI's (write-out, where-is). The keys
#| are nano's, so hands that know nano know nx1.
unit module NX1::UI::Keymap;

# Settings get short names of their own here. Raku++ reads a full name such
# as NX1::Settings::CTRL-MARK as a call when an operator follows it.
my constant CTRL-MARK  = NX1::Settings::CTRL-MARK;
my constant ALT-MARK   = NX1::Settings::ALT-MARK;
my constant SHIFT-MARK = NX1::Settings::SHIFT-MARK;

# Every deed and the keys that do it, in the order the help lists them.
# The first key of each is the one its hint shows.
my constant BINDINGS = (
    'show-help'          => <ctrl-g f1>,
    'leave'              => <ctrl-x f2>,
    'write-out'          => <ctrl-o f3>,
    'save'               => <ctrl-s>,
    'read-file'          => <ctrl-r f5>,

    'where-is'           => <ctrl-w f6>,
    'find-next'          => <alt-w>,
    'find-previous'      => <alt-q>,
    'next-one'           => <alt-. f8>,
    'previous-one'       => <alt-, f7>,
    'other-trail'        => <alt-t>,
    'replace'            => ('ctrl-\\', 'alt-r'),
    'go-to-line'         => <ctrl-_ alt-g>,
    'show-location'      => <ctrl-c f11>,
    'fold'               => <alt-f f12>,
    'fold-all'           => <alt-o>,
    'jump'               => <alt-j f4>,

    'cut-line'           => <ctrl-k f9>,
    'copy-line'          => <alt-6>,
    'paste'              => <ctrl-u f10>,
    'undo'               => <alt-u>,
    'redo'               => <alt-e>,

    'move-left'          => <left ctrl-b>,
    'move-right'         => <right ctrl-f>,
    'move-up'            => <up ctrl-p>,
    'move-down'          => <down ctrl-n>,
    'move-word-left'     => <ctrl-left alt-space>,
    'move-word-right'    => <ctrl-right ctrl-space>,
    'move-to-line-start' => <home ctrl-a>,
    'move-to-line-end'   => <end ctrl-e>,
    'move-page-up'       => <page-up ctrl-y>,
    'move-page-down'     => <page-down ctrl-v>,
    'move-to-start'      => ('ctrl-home', 'alt-\\'),
    'move-to-end'        => <ctrl-end alt-/>,

    'break-line'         => <enter>,
    'complete'           => <tab ctrl-]>,
    'insert-tab'         => <shift-tab>,
    'erase-before'       => <backspace>,
    'erase-after'        => <delete ctrl-d>,
    'redraw'             => <ctrl-l>,
);

# the hints under the text, two to a column: read down, then across
my constant EDITING-HINTS = <
    show-help leave      write-out read-file  where-is      replace
    cut-line  paste      undo      redo       next-one      go-to-line
>;

# The keys that answer a question on the status line, or close the help,
# by what they are to: these work while the text's own keys do not.
my constant ANSWER-KEYS = %(
    'accept'     => <enter>,
    'cancel'     => <ctrl-c escape>,
    'close-help' => <ctrl-x ctrl-g ctrl-c escape f1>,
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

#| a binding the other way round: each of its keys, paired with its deed
sub deed-by-key ($binding) {
    return keys-of($binding).map(-> $key { Pair.new($key, $binding.key) }).Slip;
}

my %deed-for = BINDINGS.map(-> $binding { deed-by-key($binding) });

#| the deed a key does; '' for a key that does nothing
sub deed-for (Str $key --> Str) is export {
    return %deed-for{$key} // '';
}

#| every deed, in the order the help lists them
sub all-deeds is export {
    return BINDINGS.map({ .key }).List;
}

#| the keys that do a deed, as their labels
sub labels-for (Str $deed) is export {
    my $binding = BINDINGS.first({ .key eq $deed });
    return () without $binding;
    return keys-of($binding).map({ label-for($_) }).List;
}

#| the deeds hinted at under the text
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

#| A key as it is written in the hints and the help, nano's way: ^X for
#| Ctrl-X, M-U for Alt-U. A key with a name of its own (Up, PgDn) has its
#| label in the words; a letter is written as a capital.
sub label-for (Str $key --> Str) is export {
    my $held = HELD-MARKS.first({ $key.starts-with(.key) });
    return $held.value ~ label-for($key.substr($held.key.chars)) with $held;

    return phrase('key.' ~ $key) if has-phrase('key.' ~ $key);
    return $key.uc;
}
