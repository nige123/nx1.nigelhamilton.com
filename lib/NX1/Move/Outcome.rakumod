# Copyright Nige Ltd. Author: Nigel Hamilton.

#| How a move on a file ended: whether the file changed, the change made,
#| and what went wrong when it could not be done.
unit class NX1::Move::Outcome;

has Str  $.move;                    # the move asked for: replace, undo, sort-lines
has Str  $.path;                    # the file it was done on
has Str  $.happened;                # 'changed', 'would-change', 'unchanged' or 'failed'
has      $.change;                  # the change made, as an NX1::Text::Change
has Str  $.stamp     = '';          # the file's stamp once the move was done
has Bool $.is-kept   = True;        # was the change kept, so that undo can take it back?
has Str  $.took-back = '';          # for an undo: the move it took back
has Str  $.made-at   = '';          # ... and when that was made
has Str  $.by        = '';          # who made the change, when they said
has Str  $.because   = '';          # ... and why
has Str  $.complaint = '';          # what to tell the person when it failed

method has-failed  (--> Bool) { $!happened eq 'failed' }
#| was it only tried, to see what it would change, and nothing written?
method was-only-tried (--> Bool) { $!happened eq 'would-change' }

#| is there a change to show: one made, or one that would be?
method has-changed (--> Bool) {
    return True if $!happened eq 'changed';
    return self.was-only-tried;
}
