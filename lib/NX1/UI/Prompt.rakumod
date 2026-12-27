# Copyright Nige Ltd. Author: Nigel Hamilton.

#| A question on the status line and the answer being typed after it. It
#| takes the same moving and rubbing-out as the text does, under the same
#| names, so the same keys work in both.
unit class NX1::UI::Prompt;

has Str $.question;
has Str $.answer is rw = '';
has Int $!column;               # where in the answer typing goes

submethod TWEAK {
    $!column = $!answer.chars;  # an answer offered is carried on from its end
}

#| the status line: the question, then the answer so far
method line (--> Str) {
    return $!question ~ ' ' ~ $!answer;
}

#| the column of the status line the cursor is at, counted from 0
method cursor-column (--> Int) {
    return $!question.chars + 1 + $!column;
}

method type (Str $text) {
    $!answer  = $!answer.substr(0, $!column) ~ $text ~ $!answer.substr($!column);
    $!column += $text.chars;
}

method erase-before {
    return if $!column == 0;

    $!column--;
    self.erase-after;
}

method erase-after {
    return if $!column >= $!answer.chars;
    $!answer = $!answer.substr(0, $!column) ~ $!answer.substr($!column + 1);
}

method move-left          { $!column-- if $!column > 0 }
method move-right         { $!column++ if $!column < $!answer.chars }
method move-to-line-start { $!column = 0 }
method move-to-line-end   { $!column = $!answer.chars }
