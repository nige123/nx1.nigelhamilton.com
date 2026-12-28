# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Folders;
use NX1::Move::Shelf;
use NX1::Programs;
use NX1::Settings;
use NX1::Track::Added;

#| Where the tracks a person has added are found: the programs in the
#| tracks folder of nx1's config, each a track under its file's name.
unit module NX1::Track::Shelf;

my constant TRACKS-FOLDER = NX1::Settings::TRACKS-FOLDER;

#| where a person puts a track of their own
sub tracks-folder (--> IO::Path) is export {
    return config-folder().add(TRACKS-FOLDER);
}

#| the added track of a name; none when nobody has added one. A track is
#| named as a move is: small letters, digits and hyphens.
sub added-track-named (Str $name) is export {
    return NX1::Track::Added unless is-a-move-name($name);

    my $program = tracks-folder().add($name);
    return NX1::Track::Added unless is-a-program($program);
    return NX1::Track::Added.new(:$name, :$program);
}

#| every added track, in order of name
sub added-tracks is export {
    my $folder = tracks-folder();
    return () unless $folder.d;

    my @names = (try $folder.dir).grep({ .defined }).map({ .basename }).sort;
    return @names.map({ added-track-named($_) }).grep({ .defined }).List;
}
