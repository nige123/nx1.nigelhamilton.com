# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Jmp;
use NX1::UI::Deeds::Files;
use NX1::UI::Screen;
use NX1::Words;

#| The deed that jumps: nx1 gives the terminal to jmp, the person finds a
#| place there and edits it, and nx1 takes the terminal back when they
#| leave jmp. The text nx1 holds stays as it was underneath.
unit class NX1::UI::Deeds::Jumping;

#| the terminal: NX1::Terminal, or a stand-in with the same methods
has $.terminal;

has NX1::UI::Screen       $.screen;     # where remarks are made
has NX1::UI::Deeds::Files $.files;      # reads the file again if jmp's editor changed it

#| jump with jmp, and come back
method jump {
    return self!say-there-is-no-jmp unless jmp-is-here();

    $!terminal.close;
    my $ended-well = run-jmp();

    # jmp says what went wrong on the screen nx1 is about to cover
    $!terminal.wait-for-enter(phrase('jmp.press-enter')) unless $ended-well;
    $!terminal.open;

    $!files.catch-up-with-the-disk;
}

method !say-there-is-no-jmp {
    $!screen.remark(phrase('remark.no-jmp', command => jmp-command()));
}
