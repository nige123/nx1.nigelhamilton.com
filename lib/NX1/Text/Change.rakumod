# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Text::Buffer;
use NX1::Text::Place;

#| One change to the text, kept so it can be taken back: the lines it
#| touched as they were before and as they were after, and where the cursor
#| stood each time. Whole lines are kept, not the characters that moved, so
#| taking a change back is the same swap whatever the change was.
unit class NX1::Text::Change;

has Int $.line;             # the first line it touched
has @.before;               # those lines, before
has @.after;                # and after
has $.cursor-before;        # where the cursor stood, as a Place
has $.cursor-after;
has Int $.serial is rw = 0; # its number in the history, which tells changes apart

#| put the text back as it was
method take-back-in (NX1::Text::Buffer $buffer) {
    $buffer.replace-lines($!line, @!after.elems, @!before);
}

#| make the change again
method make-again-in (NX1::Text::Buffer $buffer) {
    $buffer.replace-lines($!line, @!before.elems, @!after);
}

#| put some lines back as they were: the same swap, in lines held alone
method take-back-in-lines (@lines) {
    @lines.splice($!line, @!after.elems, @!before);
}

#| the change that undoes this one: what came goes, and what went comes
method the-other-way {
    return NX1::Text::Change.new(
        line          => $!line,
        before        => @!after,
        after         => @!before,
        cursor-before => $!cursor-after,
        cursor-after  => $!cursor-before,
    );
}

#| Where a place that was in the text before this change is after it: the
#| same place when it is above the change, as many lines down or up as
#| the change added or took when it is below, and no place at all when
#| the change took its line for its own.
method where-it-leaves (NX1::Text::Place $place) {
    return $place if $place.line < $!line;
    return NX1::Text::Place if $place.line < $!line + @!before.elems;
    return NX1::Text::Place.at($place.line + @!after.elems - @!before.elems, $place.column);
}

#| did it stay within one line, before and after?
method keeps-to-one-line (--> Bool) {
    return False unless @!before.elems == 1;
    return @!after.elems == 1;
}

#| this change and the one that followed it on the same line, as one: how a
#| run of typing becomes a single thing to undo
method followed-by (NX1::Text::Change $next) {
    my @before = @!before;
    my @after  = $next.after;
    return NX1::Text::Change.new(
        line          => $!line,
        before        => @before,
        after         => @after,
        cursor-before => $!cursor-before,
        cursor-after  => $next.cursor-after,
    );
}
