# Copyright Nige Ltd. Author: Nigel Hamilton.

#| A highlight: a stretch of one line that is a kind of thing, to be drawn
#| in that kind's colour.
unit class NX1::Syntax::Highlight;

has Int $.from;     # the column of its first character
has Int $.to;       # the column after its last
has Str $.kind;     # what it is: 'comment', 'string', 'keyword', 'key', 'heading' and the rest;
                    # each kind's colour is in NX1::Settings
