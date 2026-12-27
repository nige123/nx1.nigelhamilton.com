# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Programs;
use NX1::Settings;

#| jmp, the program nx1 hands the terminal to for jumping: which jmp it is,
#| whether it is here to run, and the running of it. jmp finds the place
#| and opens the person's editor there; nx1 only steps aside for it.
unit module NX1::Jmp;

# Settings get short names of their own here. Raku++ reads a full name such
# as NX1::Settings::JMP-COMMAND as a call when an operator follows it.
my constant JMP-COMMAND    = NX1::Settings::JMP-COMMAND;
my constant JMP-VARIABLE   = NX1::Settings::JMP-VARIABLE;
my constant JMP-SEARCH     = NX1::Settings::JMP-SEARCH;

#| the jmp to run: the one NX1_JMP names, or the jmp on the person's path
sub jmp-command (--> Str) is export {
    my $named = (%*ENV{JMP-VARIABLE} // '').trim;
    return JMP-COMMAND if $named eq '';
    return $named;
}

#| Is there a jmp to run? One named with its folder is looked for there;
#| one named alone is looked for along the path, as a shell would.
sub jmp-is-here (--> Bool) is export {
    my $command = jmp-command();
    return is-a-program($command.IO) if $command.contains('/');
    return program-on-the-path($command).defined;
}

#| Run jmp with the terminal as its own, and wait for the person to leave
#| it: on its recent jmps, or searching in files for a token when there is
#| one. True when it ended well; False when it stopped with an error,
#| which it will have said on the screen.
sub run-jmp (Str :$looking-for = '' --> Bool) is export {
    my $ran = run jmp-command(), |words-to-look-for($looking-for);
    return $ran.exitcode == 0;
}

#| what jmp is told on its command line: to search in files for a token,
#| or nothing, which shows its recent jmps
sub words-to-look-for (Str $token) {
    return () if $token eq '';
    return (JMP-SEARCH, $token);
}
