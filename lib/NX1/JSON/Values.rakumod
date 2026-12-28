# Copyright Nige Ltd. Author: Nigel Hamilton.

#| What a line of JSON says, as Raku has it: a thing with named parts is
#| a hash, a list an array, words a Str, a number a number, true and
#| false a Bool, and null a value that is not defined. These are the
#| actions the JSON grammar calls as it reads.
unit class NX1::JSON::Values;

# what a letter after a backslash stands for; any other stands for itself
my constant STANDS-FOR = %(
    'n' => "\n",
    't' => "\t",
    'r' => "\r",
    'b' => "\b",
    'f' => "\f",
);
my constant WORDS = %(
    'true'  => True,
    'false' => False,
);

my constant FIRST-ASTRAL = 0x10000;     # where the characters written as a pair start
my constant FIRST-HIGH   = 0xD800;      # the first of the first halves of a pair
my constant FIRST-LOW    = 0xDC00;      # the first of the second halves
my constant HALF-HOLDS   = 0x400;       # how many characters a first half stands for
my constant NOT-A-LETTER = "\x[FFFD]";  # what stands in for half a pair on its own

method TOP ($/)    { make $<value>.made }
method value ($/)  { make ($<thing> // $<list> // $<words> // $<number> // $<word>).made }
method thing ($/)  { make %( $<part>.map({ .made }) ) }
method part ($/)   { make Pair.new($<words>.made, $<value>.made) }
method list ($/)   { make [ $<value>.map({ .made }) ] }
method words ($/)  { make $<piece>.map({ .made }).join }
method piece ($/)  { make ($<plain> // $<astral> // $<escape>).made }
method plain ($/)  { make ~$/ }
method number ($/) { make +~$/ }
method word ($/)   { make WORDS{~$/} }

method astral ($/) {
    my $high = :16(~$<high>) - FIRST-HIGH;
    my $low  = :16(~$<low>) - FIRST-LOW;
    make chr(FIRST-ASTRAL + $high * HALF-HOLDS + $low);
}

method escape ($/) {
    return make STANDS-FOR{~$<simple>} // ~$<simple> if $<simple>;
    make (try chr(:16(~$<hex>))) // NOT-A-LETTER;
}
