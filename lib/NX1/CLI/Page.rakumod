# Copyright Nige Ltd. Author: Nigel Hamilton.

#| How the command line speaks. A screen's lines are said with a blank
#| row above and below on a terminal, where a person reads them, and
#| just as they are into a pipe. What went wrong is one line on standard
#| error, and nx1 ends with 1.
unit module NX1::CLI::Page;

#| say a screen's lines
sub show-page (@lines) is export {
    my $on-a-terminal = $*OUT.t;
    say '' if $on-a-terminal;
    .say for @lines;
    say '' if $on-a-terminal;
}

#| stop with a one-line complaint on standard error
sub stop-with (Str $complaint) is export {
    note $complaint;
    exit 1;
}
