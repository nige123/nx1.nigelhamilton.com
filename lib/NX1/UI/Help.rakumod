# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Settings;
use NX1::UI::Keymap;
use NX1::Words;

#| The help: a few words on how the keys are written, then every move with
#| the keys that do it. It is made from the keymap, so it cannot fall out
#| of step with what the keys really do.
unit module NX1::UI::Help;

# Settings get short names of their own here. Raku++ reads a full name such
# as NX1::Settings::HELP-KEYS-COLUMN as a call when an operator follows it.
my constant KEYS-COLUMN = NX1::Settings::HELP-KEYS-COLUMN;

#| the lines of the help
sub help-lines is export {
    my @lines = phrase('help.intro').lines;
    @lines.push('');
    @lines.append(all-moves().map({ line-for($_) }));
    return @lines;
}

#| one move: its keys, then what it does
sub line-for (Str $move --> Str) {
    my $keys = labels-for($move).join('  ');
    return '  ' ~ $keys ~ ' ' x max(2, KEYS-COLUMN - $keys.chars) ~ phrase('move.' ~ $move);
}

#| The hints at the foot of the screen for some moves: each move's first
#| key and a word or two for it.
sub hints-for (@moves) is export {
    return @moves.map(-> $move { Pair.new(labels-for($move)[0], phrase('hint.' ~ $move)) }).List;
}

#| the hint for a key that answers: the first key to accept, to cancel or
#| to close the help, and a word for it
sub hint-to (Str $answer) is export {
    return Pair.new(label-for(keys-to($answer)[0]), phrase('hint.' ~ $answer));
}
