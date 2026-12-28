# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Programs;
use NX1::Settings;
use NX1::Track::Grammar;
use NX1::Track::Step;
use NX1::Words;

#| An added track: a program a person has put where nx1 looks for tracks.
#| It prints the places to go to next, a step a line, as grep -n and
#| compilers do: failing tests, things to do, whatever it can list. Any
#| program that does that is a track, in whatever language it is written.
unit class NX1::Track::Added;

# Settings get short names of their own here. Raku++ reads a full name such
# as NX1::Settings::TRACK-ABOUT-MARK as a call when an operator follows it.
my constant TRACK-ABOUT-MARK = NX1::Settings::TRACK-ABOUT-MARK;
my constant NOT-RUN         = NX1::Settings::NOT-RUN;
my constant TOLD-TO-STOP    = NX1::Settings::TOLD-TO-STOP;

# how a shell says a program was not there to run, or may not be run
my constant NOT-FOUND   = 127;
my constant MAY-NOT-RUN = 126;

has Str      $.name;        # what it is called: todo
has IO::Path $.program;     # the file that is run

#| what it lists, in its own words: what follows `nx1-track:` in a
#| comment near the top of its file; '' for a track that does not say
method about (--> Str) {
    return said-near-the-top($!program, TRACK-ABOUT-MARK);
}

#| The steps it lists now, in the order it prints them. Lines that are
#| not steps are passed over: a program may say other things too. Dies,
#| in words a person can read, when the program cannot be run or is
#| stopped for running too long. A program that ends badly but lists
#| steps is believed: grep ends badly when it finds nothing, and a test
#| run when a test fails.
method steps (@words) {
    my ($ended, $wrote, $said) = filter-through('', ($!program.Str, |@words), %());

    die phrase('added.could-not-run', program => $!program.Str) if $ended == NOT-RUN | NOT-FOUND | MAY-NOT-RUN;
    die phrase('added.took-too-long', seconds => seconds-a-move-may-run()) if $ended == TOLD-TO-STOP;
    die phrase('added.wrote-no-text') without $wrote;

    return $wrote.lines.map({ step-in($_) }).grep({ .defined }).List;
}

#| the step a line names; none for a line that names no step
sub step-in (Str $line) {
    my $read = NX1::Track::Grammar.parse($line);
    return NX1::Track::Step unless $read;
    return NX1::Track::Step.new(
        path   => ~$read<file>,
        line   => max(1, +~$read<line>),
        column => max(1, +~($read<column> // 1)),
        text   => (~$read<text>).trim,
    );
}
