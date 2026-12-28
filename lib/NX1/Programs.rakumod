# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Settings;

#| The other programs nx1 runs: where one is along the path, and what one
#| said and how it ended when it is run for its answer.
unit module NX1::Programs;

# Settings get short names of their own here. Raku++ reads a full name such
# as NX1::Settings::PATH-SEPARATOR as a call when an operator follows it.
my constant PATH-SEPARATOR = NX1::Settings::PATH-SEPARATOR;
my constant NOT-RUN        = NX1::Settings::NOT-RUN;
my constant SHELL          = NX1::Settings::SHELL;
my constant SET-VARIABLES  = NX1::Settings::SET-VARIABLES;
my constant FILTER-SCRIPT  = NX1::Settings::FILTER-SCRIPT;
my constant FILTER-FOLDER  = NX1::Settings::FILTER-FOLDER;
my constant MOVE-SECONDS   = NX1::Settings::MOVE-SECONDS;
my constant ABOUT-WITHIN-BYTES = NX1::Settings::ABOUT-WITHIN-BYTES;
my constant SECONDS-ASKED  = NX1::Settings::MOVE-SECONDS-VARIABLE;

#| where a program named alone is along the path, as a shell would find
#| it; none when it is not there
sub program-on-the-path (Str $name) is export {
    my $found = folders-on-the-path().map({ .add($name) }).first({ is-a-program($_) });
    return IO::Path without $found;
    return $found;
}

#| is this a file that can be run?
sub is-a-program (IO::Path $file --> Bool) is export {
    return False unless $file.f;        # asking a file that is not there whether it runs is a failure
    return $file.x;
}

#| Run a program for its answer: how it ended, and what it said on its
#| standard output. What it said on standard error is not shown. A program
#| that is not there to run ends with NOT-RUN and says nothing.
sub answer-of (*@command) is export {
    my $ran = try run |@command, :out, :err;
    return (NOT-RUN, '') without $ran;

    my $said = $ran.out.slurp(:close);
    $ran.err.slurp(:close);
    return ($ran.exitcode, $said);
}

#| Run a program as a filter: it reads some text, and what it writes is
#| the answer. It is told things as variables of its own. The answer is
#| how it ended, what it wrote, and what it said went wrong. A program
#| that could not be given the text ends with NOT-RUN.
sub filter-through (Str $text, @command, %told) is export {
    my $folder = $*TMPDIR.add(FILTER-FOLDER ~ $*PID ~ '-' ~ (^1_000_000).pick);
    return (NOT-RUN, '', '') without try $folder.mkdir;

    my $answer = answer-of-the-filter($folder, $text, @command, %told);
    try .unlink for $folder.dir;
    try $folder.rmdir;
    return $answer;
}

#| the filter run in a folder of its own: its text, its answer and its
#| complaint are each a file there, which the shell joins it to
sub answer-of-the-filter (IO::Path $folder, Str $text, @command, %told) {
    my $in  = $folder.add('in');
    my $out = $folder.add('out');
    my $err = $folder.add('err');
    return (NOT-RUN, '', '') without try $in.spurt($text);

    my @variables = %told.sort.map({ .key ~ '=' ~ .value });
    my @joined-to = $in.Str, $out.Str, $err.Str, seconds-a-move-may-run().Str;
    my $ran = try run SHELL, '-c', FILTER-SCRIPT, SHELL, |@joined-to, SET-VARIABLES, |@variables, |@command;
    return (NOT-RUN, '', '') without $ran;

    my $wrote = try $out.slurp;
    my $said  = (try $err.slurp) // '';
    return ($ran.exitcode, $wrote, $said);
}

#| What a program says of itself: the words after a mark, in a comment
#| near the top of its file. '' for a program that does not say, or
#| cannot be read.
sub said-near-the-top (IO::Path $program, Str $mark --> Str) is export {
    my $handle = try $program.open(:bin);
    return '' without $handle;

    my $bytes = $handle.read(ABOUT-WITHIN-BYTES);
    $handle.close;
    my $line = $bytes.decode('latin1').lines.first({ .contains($mark) });
    return '' without $line;
    return $line.substr($line.index($mark) + $mark.chars).trim;
}

#| how long a filter may run before it is stopped: what the person has
#| asked for in NX1_MOVE_SECONDS, or nx1's own limit
sub seconds-a-move-may-run (--> Int) is export {
    my $asked = %*ENV{SECONDS-ASKED} // '';
    return MOVE-SECONDS unless $asked ~~ /^ \d+ $/;
    return MOVE-SECONDS if +$asked == 0;
    return +$asked;
}

#| the folders a command is looked for in
sub folders-on-the-path is export {
    my @folders = (%*ENV<PATH> // '').split(PATH-SEPARATOR).grep({ $_ ne '' });
    return @folders.map({ .IO }).List;
}
