# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Editor;
use NX1::Jmp;
use NX1::Text::Token;
use NX1::UI::Moves::Files;
use NX1::UI::Screen;
use NX1::Words;

#| The move that jumps: nx1 gives the terminal to jmp, the person finds a
#| place there and edits it, and nx1 takes the terminal back when they
#| leave jmp. With the cursor on a token, jmp searches in files for that
#| token; otherwise it shows its recent jmps. The text nx1 holds stays as
#| it was underneath.
unit class NX1::UI::Moves::Jumping;

#| the terminal: NX1::Terminal, or a stand-in with the same methods
has $.terminal;

has NX1::Editor           $.editor;     # the text, and the cursor in it
has NX1::UI::Screen       $.screen;     # where remarks are made
has NX1::UI::Moves::Files $.files;      # reads the file again if jmp's editor changed it

#| jump with jmp, looking for the token at the cursor, and come back
method jump {
    return self!say-there-is-no-jmp unless jmp-is-here();

    $!terminal.close;
    my $ended-well = run-jmp(looking-for => token-at($!editor.buffer, $!editor.cursor));

    # jmp says what went wrong on the screen nx1 is about to cover
    $!terminal.wait-for-enter(phrase('jmp.press-enter')) unless $ended-well;
    $!terminal.open;

    $!files.catch-up-with-the-disk;
}

method !say-there-is-no-jmp {
    $!screen.remark(phrase('remark.no-jmp', command => jmp-command()));
}
