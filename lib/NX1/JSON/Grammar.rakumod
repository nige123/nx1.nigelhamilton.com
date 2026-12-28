# Copyright Nige Ltd. Author: Nigel Hamilton.

#| JSON, as a grammar: what a line of JSON a program sends is made of.
#| Things with named parts, lists, words in quotes, numbers, and the
#| three words true, false and null.
unit grammar NX1::JSON::Grammar;

token TOP     { \s* <value> \s* }
token value   { <thing> || <list> || <words> || <number> || <word> }

token thing   { '{' \s* [ <part> [ \s* ',' \s* <part> ]* ]? \s* '}' }
token part    { <words> \s* ':' \s* <value> }
token list    { '[' \s* [ <value> [ \s* ',' \s* <value> ]* ]? \s* ']' }

token words   { '"' <piece>* '"' }
token piece   { <plain> || <astral> || <escape> }
token plain   { <-["\\\x[0]..\x[1f]]>+ }

#| a character too far up Unicode for one \u, written as a pair of them
token astral  { '\\u' <high> '\\u' <low> }
token high    { <[dD]> <[89abAB]> <xdigit> <xdigit> }
token low     { <[dD]> <[c..fC..F]> <xdigit> <xdigit> }

token escape  { '\\' [ <simple> || 'u' <hex> ] }
token simple  { <["\\/bfnrt]> }
token hex     { <xdigit> <xdigit> <xdigit> <xdigit> }

token number  { '-'? \d+ [ '.' \d+ ]? [ <[eE]> <[+-]>? \d+ ]? }
token word    { 'true' || 'false' || 'null' }
