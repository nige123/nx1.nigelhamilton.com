# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Text::Buffer;
use NX1::Text::Sections;

#| The folds: the sections of the text that are folded away. A fold is
#| remembered by the line that opens its section; the lines under it are
#| hidden, and how many there are is worked out from the text each time
#| it is looked at, so a section that grows or shrinks stays folded whole.
#|
#| With lines hidden, a line is no longer on the row of its own number:
#| the folds say which row a line is on, and which line is on a row.
unit class NX1::UI::Folds;

has @!openers;      # the lines that open the folded sections
has @!hidden;       # as last looked at: opener => last hidden line, down the text, none inside another

#| fold away the section a line opens
method fold (Int $line) {
    @!openers.push($line) unless self.is-folded($line);
}

#| open the fold a line opens
method open (Int $line) {
    @!openers = @!openers.grep({ $_ != $line });
}

#| open every fold
method open-all {
    @!openers = ();
}

#| is the section this line opens folded away?
method is-folded (Int $line --> Bool) {
    return so @!openers.grep({ $_ == $line });
}

#| is anything folded away at all?
method has-any (--> Bool) {
    return @!openers.elems > 0;
}

#| Look at the text as it stands: work out what each fold hides. A fold
#| whose line no longer opens a section hides nothing, and is forgotten.
method look-at (NX1::Text::Buffer $buffer) {
    @!openers = @!openers.grep({ $_ < $buffer.line-count and opens-a-section($buffer, $_) }).sort;
    @!hidden  = ();
    for @!openers -> $opener {
        next if @!hidden.elems and $opener <= @!hidden[@!hidden.end].value;     # folded inside the one before
        @!hidden.push(Pair.new($opener, last-line-of-section($buffer, $opener)));
    }
}

#| how many lines are hidden under a line; 0 for a line that hides none
method hidden-under (Int $line --> Int) {
    my $fold = @!hidden.first({ .key == $line });
    return 0 without $fold;
    return $fold.value - $fold.key;
}

#| the line that opens the fold hiding a line; no line for one on show
method opener-hiding (Int $line) {
    my $fold = @!hidden.first({ .key < $line <= .value });
    return Int without $fold;
    return $fold.key;
}

#| the row a line is on, counting only the lines on show; a hidden line
#| is on the row of the line that hides it
method row-of (Int $line --> Int) {
    my $hidden-above = 0;
    for @!hidden -> $fold {
        last if $fold.key >= $line;
        $hidden-above += min($fold.value, $line) - $fold.key;
    }
    return $line - $hidden-above;
}

#| the line that is on a row
method line-on (Int $row --> Int) {
    my $line = $row;
    for @!hidden -> $fold {
        last if $fold.key >= $line;
        $line += $fold.value - $fold.key;
    }
    return $line;
}

#| Some lines of the text were changed: so many, from a line on, became
#| so many. A fold opened by one of them opens, and the folds below move
#| with their lines.
method lines-changed (Int $first, Int $were, Int $are) {
    my @untouched = @!openers.grep({ $_ < $first or $_ >= $first + $were });
    @!openers = @untouched.map({ $_ < $first ?? $_ !! $_ + $are - $were });
}
