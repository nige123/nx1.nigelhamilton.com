# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::CLI::Request;
use NX1::CLI::Update;
use NX1::Document;
use NX1::Settings;
use NX1::Terminal;
use NX1::UI;
use NX1::Version;
use NX1::Welcome::Once;
use NX1::Welcome::Player;
use NX1::Words;

#| The command line: what was asked for, and what answers it.
unit module NX1::CLI;

#| run nx1 with a command line's arguments
sub run-nx1 (@args) is export {
    my $request = NX1::CLI::Request.from(@args);
    given $request.wants {
        when 'help'    { say phrase('cli.usage') }
        when 'version' { say phrase('cli.version', version => NX1::Version::VERSION) }
        when 'welcome' { play-the-welcome-again() }
        when 'update'  { update-nx1() }
        when 'nothing' { stop-with($request.complaint) }
        default        { edit($request) }
    }
}

#| open the editor on what was asked for
sub edit (NX1::CLI::Request $request) {
    my $terminal = NX1::Terminal.new(uses-colour => colour-is-wanted());
    stop-with(phrase('cli.needs-a-terminal')) unless $terminal.is-a-terminal;
    stop-at-once($terminal) unless welcome-the-first-time($terminal, uses-colour => colour-is-wanted());

    my $document = NX1::Document.new(path => $request.path);
    my $ui       = NX1::UI.new(
        terminal    => $terminal,
        document    => $document,
        uses-colour => colour-is-wanted(),
    );
    $ui.open-document;
    $ui.start-at($request.place) with $request.place;
    $ui.run;
}

#| `nx1 welcome`: play the welcome again, and go back to the shell
sub play-the-welcome-again {
    my $terminal = NX1::Terminal.new(uses-colour => colour-is-wanted());
    stop-with(phrase('cli.needs-a-terminal')) unless $terminal.is-a-terminal;

    $terminal.open;
    my $fits = welcome-fits($terminal);
    play-the-welcome($terminal, uses-colour => colour-is-wanted()) if $fits;
    $terminal.close;
    stop-with(welcome-needs-room()) unless $fits;
}

#| the complaint about a window too small for the welcome
sub welcome-needs-room (--> Str) {
    return phrase(
        'cli.welcome-needs-room',
        rows    => NX1::Settings::WELCOME-FEWEST-ROWS,
        columns => NX1::Settings::WELCOME-FEWEST-COLUMNS,
    );
}

#| nx1 was told to stop before there was any text: give the terminal back and go
sub stop-at-once ($terminal) {
    $terminal.close;
    exit 1;
}

#| Colour is wanted unless NO_COLOR is set to something: the way a person
#| tells every program at once that they want none.
sub colour-is-wanted (--> Bool) {
    return (%*ENV<NO_COLOR> // '') eq '';
}

#| stop with a one-line complaint on standard error
sub stop-with (Str $complaint) {
    note $complaint;
    exit 1;
}
