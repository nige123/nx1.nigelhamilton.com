# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::Text::Place;
use NX1::Words;

#| What the command line asked for: to edit a file (perhaps starting at a
#| line), the help, the version, the welcome, or an update of nx1 itself. A command line that makes no sense
#| asks for nothing, and carries the complaint to make about it.
unit class NX1::CLI::Request;

#| 'edit', 'help', 'version', 'welcome', 'update', or 'nothing' when the command made no sense
has Str $.wants = 'edit';

#| the file to edit; '' for a new buffer
has Str $.path = '';

#| where to start in the file, as a Place; none means the top
has $.place;

#| what to tell the person when nothing can be done
has Str $.complaint = '';

#| the request in a command line's arguments
method from (@args) {
    my $only = @args.elems == 1 ?? @args[0].Str !! '';
    return self.new(wants => 'help')    if $only eq 'help' | '--help' | '-h';
    return self.new(wants => 'version') if $only eq 'version' | '--version';
    return self.new(wants => 'welcome') if $only eq 'welcome';
    return self.new(wants => 'update')  if $only eq 'update';

    my @options = @args.grep({ .starts-with('-') });
    return complaining(phrase('cli.no-such-option', option => @options[0])) if @options.elems;

    my @files = @args.grep({ not names-a-place($_) });
    return complaining(phrase('cli.one-file')) if @files.elems > 1;

    my @places = @args.grep({ names-a-place($_) });
    return NX1::CLI::Request.new(
        path  => (@files[0] // '').Str,
        place => place-named-by(@places),
    );
}

sub complaining (Str $complaint) {
    return NX1::CLI::Request.new(wants => 'nothing', :$complaint);
}

#| does an argument say where to start: +12, or +12,5?
sub names-a-place ($argument --> Bool) {
    return so $argument ~~ /^ '+' \d+ [ ',' \d+ ]? $/;
}

#| the place the last such argument names; no place when there is none
sub place-named-by (@places) {
    return NX1::Text::Place unless @places.elems;
    return NX1::Text::Place.named-by(@places[@places.end].substr(1));
}
