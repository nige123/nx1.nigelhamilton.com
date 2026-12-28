# Copyright Nige Ltd. Author: Nigel Hamilton.

#| The Raku regexes nx1 takes from outside: from a command line, or from
#| a program calling a tool. A Raku regex can hold code, in a block, a
#| declaration, a variable or a call, and a pattern handed to nx1 must
#| never run any. So this grammar reads only the parts that match text:
#| letters, quoted text, escapes, classes, groups, counts, anchors and
#| the adverbs. Whatever it cannot read is not taken, and never reaches
#| the regex engine.
unit grammar NX1::Text::Pattern::Grammar;

token TOP         { <.gap> <choice> <.gap> }
token gap         { \s* }

#| ways to match, apart or together: a | b, a || b, a & b
token choice      { <sequence> [ <.gap> <.either> <.gap> <sequence> ]* }
token either      { '||' || '|' || '&&' || '&' }
token sequence    { <piece> [ <.gap> <piece> ]* }
token piece       { <adverb> || <anchor> || <atom> [ <.gap> <count> ]? }

token atom        { <group> || <look> || <class> || <quoted> || <escape> || <earlier> || '.' || \w+ }
token group       { <.kept-as>? [ '(' <.gap> <choice> <.gap> ')' || '[' <.gap> <choice> <.gap> ']' ] }
token kept-as     { '$<' \w+ '>' <.gap> '=' <.gap> }

#| <alpha>, <-[a..z]>, <+digit -[0]>, <:Lu>: the characters that may be there
token class       { '<' <[.?!]>? <.gap> <[+-]>? <.gap> <kind> [ <.gap> <[+-]> <.gap> <kind> ]* <.gap> '>' }
token kind        { <listed> || <property> || <named> }
token listed      { '[' \s* '-'? [ '\\' . || <-[ \] \\ \- ]> ]* '-'? \s* ']' }      # a - only at an end: a..z is a range
token property    { ':' '!'? \w+ }
token named       {
    [  'alpha' || 'digit' || 'alnum'  || 'upper' || 'lower' || 'space' || 'punct'
    || 'xdigit' || 'graph' || 'print' || 'cntrl' || 'blank' || 'ident' || 'ws' || 'wb' || 'ww' ]
    <!before \w>
}

#| <?before ...>, <!after ...>: what stands beside the match without being in it
token look        { '<' <[?!]> [ 'before' || 'after' ] \s+ <choice> <.gap> '>' }

#| 'text' is itself, whatever is in it; "text" too, with nothing put into it
token quoted      { <.single> || <.double> }
token single      { "'" [ '\\' . || <-[ ' \\ ]> ]* "'" }
token double      { '"' [ '\\' . || <-[ " \\ $ @ % & { ]> ]* '"' }

token escape      { '\\' \S }
token earlier     { '$' \d+ }

token anchor      { '^^' || '^' || '$$' || <.end-of-text> || '<<' || '>>' || '«' || '»' }
token end-of-text { '$' <?before \s || <[ ) \] | & > ]> || $ > }

#| how many: *, +, ?, ** 3, ** 2..5, each greedy or not, and what parts them
token count       { [ '**' <.gap> <.number> || <[ * + ? ]> ] <[ ? ! : ]>? [ <.gap> '%' '%'? <.gap> <atom> ]? }
token number      { \d+ [ '..' [ \d+ || '*' ] ]? }

token adverb      {
    ':' '!'?
    [ 'ignorecase' || 'ignoremark' || 'sigspace' || 'ratchet' || 'i' || 'm' || 's' || 'r' ]
    <!before \w>
}
