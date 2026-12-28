# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Document;
use NX1::Editor;
use NX1::Move::Added;
use NX1::Move::Shelf;
use NX1::Text::Difference;
use NX1::Text::Stretch;
use NX1::UI::Asker;
use NX1::UI::Keymap;
use NX1::UI::Screen;
use NX1::Words;

#| The move that does a move by name. It asks for the name, and the
#| first part of one will do when no other starts that way. One of
#| nx1's own is done as its key would do it. One the person has added
#| is given the lines selected, or all of them, and what it writes
#| takes their place as one change, which undo takes back.
unit class NX1::UI::Moves::ByName;

my constant MOVES-NAMED-AT-MOST = 4;    # how many the status line names when several fit

has NX1::Document   $.document;     # the file being edited: an added move is told its name
has NX1::Editor     $.editor;       # the text, and the cursor in it
has NX1::UI::Screen $.screen;       # where remarks are made
has NX1::UI::Asker  $.asker;        # asks for the move's name
has &.do-at-a-key;                  # does one of nx1's own moves, the way its key would

#| ask which move, and do it
method do-a-move {
    my $typed = $!asker.ask(phrase('ask.move-to-do'));
    return $!asker.cancelled without $typed;
    return $!asker.cancelled if $typed.trim eq '';

    my $name  = $typed.trim;
    my @meant = moves-meant-by($name);
    return $!screen.remark(phrase('remark.no-such-move', :$name)) unless @meant.elems;
    return $!screen.remark(phrase('remark.several-moves', :$name, moves => some-of(@meant))) if @meant.elems > 1;

    self!do(@meant[0]);
}

#| do a move by its whole name: nx1's own, or one that was added
method !do (Str $name) {
    return &!do-at-a-key($name) if is-nx1s-own($name);
    self!do-added(added-move-named($name));
}

#| Give an added move its lines and put what it writes in their place.
#| One that ends badly changes nothing, and what it said is the remark.
method !do-added (NX1::Move::Added $move) {
    my @lines    = $!editor.buffer.lines;
    my $stretch  = self!stretch-to-work-on(@lines);
    my $new-text = try $move.new-text-for($stretch.text-in(@lines), told => self!told-about($stretch));
    return $!screen.remark(phrase('remark.move-failed', name => $move.name, complaint => $!.message)) without $new-text;

    my $change = change-between(@lines, $stretch.put-into(@lines, $new-text));
    return $!screen.remark(phrase('remark.move-unchanged', name => $move.name)) without $change;

    $!editor.swap-lines($change.line, $change.before.elems, $change.after);
    my $count = max($change.before.elems, $change.after.elems);
    $!screen.remark(phrase-counting('remark.move-changed', $count, name => $move.name));
}

#| the lines an added move works on: the ones selected, or all of them
method !stretch-to-work-on (@lines) {
    return $!editor.lines-selected if $!editor.has-selection;
    return NX1::Text::Stretch.all-of(@lines);
}

#| what an added move is told about the text
method !told-about (NX1::Text::Stretch $stretch) {
    return %(
        'file'       => $!document.path,
        'first-line' => $stretch.first + 1,
        'last-line'  => $stretch.last + 1,
        'line'       => $!editor.cursor.line + 1,
        'column'     => $!editor.cursor.column + 1,
    );
}

#| The moves a typed name could mean: the one called exactly that, or
#| every one that starts that way. nx1's own come before those added.
sub moves-meant-by (Str $typed) {
    my @names = (|all-moves(), |added-moves().map({ .name })).unique;
    my @exact = @names.grep({ $_ eq $typed });
    return @exact if @exact.elems;
    return @names.grep({ .starts-with($typed) }).Array;
}

sub is-nx1s-own (Str $name --> Bool) {
    return so all-moves().grep({ $_ eq $name });
}

#| a few of some moves, to say on one line
sub some-of (@moves --> Str) {
    my @named = @moves.head(MOVES-NAMED-AT-MOST);
    return @named.join(', ') if @named.elems == @moves.elems;
    return @named.join(', ') ~ ', ...';
}
