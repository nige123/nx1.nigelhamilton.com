# Copyright Nige Ltd. Author: Nigel Hamilton.

#| A step, as a program prints one: a file, a line, perhaps a column,
#| and what is there. It is the line grep -n prints, and the one a
#| compiler prints for an error:
#|
#|     lib/Shop.rakumod:40: TODO take the tax off
#|     lib/Shop.rakumod:40:9: Undeclared name
unit grammar NX1::Track::Grammar;

token TOP    { <file> ':' <line> [ ':' <column> ]? ':'? \h* <text> }
token file   { <-[:]>+ }
token line   { \d+ }
token column { \d+ <?before ':' || $> }       # digits that start the text are the text's own
token text   { \N* }
