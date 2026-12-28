# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Programs;
use NX1::Settings;
use NX1::Words;

#| An added move: a program a person has put where nx1 looks for moves.
#| It is a filter. It reads the lines it is to work on and writes what
#| they become; ending badly, it changes nothing and says why. Any
#| program that does that is a move, in whatever language it is written.
unit class NX1::Move::Added;

# Settings get short names of their own here. Raku++ reads a full name such
# as NX1::Settings::ABOUT-MARK as a call when an operator follows it.
my constant ABOUT-MARK           = NX1::Settings::ABOUT-MARK;
my constant MOVE-VARIABLE-PREFIX = NX1::Settings::MOVE-VARIABLE-PREFIX;
my constant NOT-RUN              = NX1::Settings::NOT-RUN;
my constant TOLD-TO-STOP         = NX1::Settings::TOLD-TO-STOP;

# how a shell says a program was not there to run, or may not be run
my constant NOT-FOUND   = 127;
my constant MAY-NOT-RUN = 126;

has Str      $.name;        # what it is called: sort-lines
has IO::Path $.program;     # the file that is run

#| What it does, in its own words: what follows `nx1-move:` in a comment
#| near the top of its file. '' for a move that does not say.
method about (--> Str) {
    return said-near-the-top($!program, ABOUT-MARK);
}

#| The text that takes the place of some text: what the program writes
#| when it is given the text to read. It is told about the text, and
#| handed any words that came after the move's name. Dies, in words a
#| person can read, when the program ends badly: nothing is to change then.
method new-text-for (Str $text, :%told, :@words --> Str) {
    my ($ended, $wrote, $said) = filter-through($text, ($!program.Str, |@words), variables-for(%told));

    die phrase('added.could-not-run', program => $!program.Str) if $ended == NOT-RUN | NOT-FOUND | MAY-NOT-RUN;
    die phrase('added.took-too-long', seconds => seconds-a-move-may-run()) if $ended == TOLD-TO-STOP;
    die what-it-said($said, $ended) if $ended != 0;
    die phrase('added.wrote-no-text') without $wrote;
    return $wrote;
}

#| what it is told, as the variables it reads: first-line is NX1_FIRST_LINE
sub variables-for (%told) {
    return %told.map({ Pair.new(MOVE-VARIABLE-PREFIX ~ .key.uc.subst('-', '_', :g), .value.Str) }).Hash;
}

#| what a move that ended badly said: the first line of it, or how it
#| ended when it said nothing
sub what-it-said (Str $said, Int $ended --> Str) {
    my $first = $said.lines.first({ .trim ne '' });
    return phrase('added.said-nothing', :$ended) without $first;
    return $first.trim;
}
