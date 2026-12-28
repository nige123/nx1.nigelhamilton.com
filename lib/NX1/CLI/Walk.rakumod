# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::CLI::Page;
use NX1::CLI::Request;
use NX1::Folders;
use NX1::JSON;
use NX1::Settings;
use NX1::Track::Added;
use NX1::Track::Shelf;
use NX1::Words;

#| `nx1 walk`: the steps a track of the person's lists. On a terminal the
#| editor opens at the first, and the next one steps through them; into
#| a pipe the steps are printed as the track's program prints them; as
#| JSON they are a list for a program.
unit module NX1::CLI::Walk;

#| the steps of the track a command line named; ends nx1 with 1 when
#| there is no such track, or it could not be run
sub steps-asked-for (NX1::CLI::Request $request) is export {
    my $name = $request.move;
    my $track = added-track-named($name);
    stop-with(phrase('cli.no-such-track', :$name, folder => with-home-as-tilde(tracks-folder().Str))) without $track;

    my $steps = try $track.steps($request.words);
    stop-with(phrase('walk.failed', :$name, complaint => $!.message)) without $steps;
    return $steps.list;
}

#| Say the steps in place of opening the editor on them, when that is
#| what was asked or all that can be done: as JSON, into a pipe, or
#| when there are none. True once said.
sub said-without-the-editor (NX1::CLI::Request $request, @steps --> Bool) is export {
    return said-as-json($request.move, @steps) if $request.as-json;
    return said-a-line-each(@steps) unless $*OUT.t;
    return False if @steps.elems;

    show-page((phrase('walk.no-steps', name => $request.move),));
    return True;
}

sub said-as-json (Str $name, @steps --> Bool) {
    say steps-as-json($name, @steps);
    return True;
}

sub said-a-line-each (@steps --> Bool) {
    .Str.say for @steps;
    return True;
}

#| the steps as JSON, for a program
sub steps-as-json (Str $name, @steps --> Str) is export {
    return json-of(%(
        schema => NX1::Settings::SCHEMA-OF-STEPS,
        track  => $name,
        steps  => @steps.map({ facts-of($_) }).List,
    ));
}

sub facts-of ($step) {
    return %(
        file   => $step.path,
        line   => $step.line,
        column => $step.column,
        text   => $step.text,
    );
}
