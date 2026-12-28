# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Folders;
use NX1::Move::Added;
use NX1::Programs;
use NX1::Settings;

#| The shelf: the moves a person has added, and where they are kept. A
#| move is a program in nx1's moves folder, called by the move's name; or
#| one anywhere along the path called nx1-<name>. The folder is looked in
#| first, so a move there stands in for one of the same name on the path.
unit module NX1::Move::Shelf;

# Settings get short names of their own here. Raku++ reads a full name such
# as NX1::Settings::ADDED-MOVE-PREFIX as a call when an operator follows it.
my constant ADDED-MOVE-PREFIX = NX1::Settings::ADDED-MOVE-PREFIX;
my constant MOVES-FOLDER      = NX1::Settings::MOVES-FOLDER;

#| where a person puts a move of their own
sub moves-folder (--> IO::Path) is export {
    return config-folder().add(MOVES-FOLDER);
}

#| can a move be called this? Small letters, digits and hyphens, so that
#| it is never taken for a file with an ending, or for an option.
sub is-a-move-name (Str $name --> Bool) is export {
    return so $name ~~ /^ <[a..z0..9]> <[a..z0..9-]>* $/;
}

#| the added move of a name; none when nobody has added one
sub added-move-named (Str $name) is export {
    return NX1::Move::Added unless is-a-move-name($name);

    my $in-the-folder = moves-folder().add($name);
    return NX1::Move::Added.new(:$name, program => $in-the-folder) if is-a-program($in-the-folder);

    my $on-the-path = program-on-the-path(ADDED-MOVE-PREFIX ~ $name);
    return NX1::Move::Added without $on-the-path;
    return NX1::Move::Added.new(:$name, program => $on-the-path);
}

#| every added move, in order of name
sub added-moves is export {
    my %program-of;
    %program-of{.key} //= .value for |moves-in-the-folder(), |moves-on-the-path();
    return %program-of.sort.map({ move-of($_) }).List;
}

#| the move a name paired with its program makes
sub move-of (Pair $named) {
    return NX1::Move::Added.new(
        name    => $named.key,
        program => $named.value,
    );
}

#| the moves in the moves folder: each name, paired with its program
sub moves-in-the-folder {
    return programs-in(moves-folder()).grep({ is-a-move-name(.basename) }).map({ Pair.new(.basename, $_) }).List;
}

#| the moves along the path: each program called nx1-<name>
sub moves-on-the-path {
    my @programs = folders-on-the-path().map({ |programs-in($_, starting => ADDED-MOVE-PREFIX) });
    return @programs.map({ Pair.new(name-on-the-path($_), $_) }).grep({ is-a-move-name(.key) }).List;
}

#| the name of a move on the path: what follows nx1- in its program's name
sub name-on-the-path (IO::Path $program --> Str) {
    return $program.basename.substr(ADDED-MOVE-PREFIX.chars);
}

#| the programs in a folder, whose names start a given way; none in a
#| folder that is not there
sub programs-in (IO::Path $folder, Str :$starting = '') {
    return () unless $folder.d;

    my @named = (try $folder.dir).grep({ .defined and .basename.starts-with($starting) });
    return @named.grep({ is-a-program($_) }).List;
}
