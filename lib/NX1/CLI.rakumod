# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::CLI::ByName;
use NX1::CLI::Find;
use NX1::CLI::Moves;
use NX1::CLI::Page;
use NX1::CLI::Request;
use NX1::CLI::Show;
use NX1::CLI::Track;
use NX1::CLI::Update;
use NX1::CLI::Walk;
use NX1::Document;
use NX1::Folders;
use NX1::MCP::Server;
use NX1::Move::Shelf;
use NX1::Track::Shelf;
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
        when 'help'       { say phrase('cli.usage') }
        when 'help-moves' { say phrase('cli.help-moves', folder => with-home-as-tilde(moves-folder().Str)) }
        when 'help-tracks' { say phrase('cli.help-tracks', folder => with-home-as-tilde(tracks-folder().Str)) }
        when 'help-mcp'   { say phrase('cli.help-mcp') }
        when 'walk'       { walk-the-steps($request) }
        when 'mcp'        { serve-as-tools() }
        when 'version'    { say phrase('cli.version', version => NX1::Version::VERSION) }
        when 'welcome'    { play-the-welcome-again() }
        when 'update'     { update-nx1() }
        when 'moves'      { show-the-moves($request) }
        when 'show'       { show-the-file($request) }
        when 'find'       { find-in-the-file($request) }
        when 'track'      { show-the-track($request) }
        when 'edit'       { edit($request) }
        when 'nothing'    { stop-with($request.complaint) }
        default           { do-by-name($request) }
    }
}

#| `nx1 mcp`: serve the moves as tools to the program that started nx1.
#| A person who types it at a terminal is shown what it is for instead
#| of being left before a program that waits and says nothing.
sub serve-as-tools {
    return say phrase('cli.help-mcp') if $*IN.t;
    serve-mcp();
}

#| open the editor on what was asked for
sub edit (NX1::CLI::Request $request) {
    my $ui = editor-on($request.path);
    $ui.start-at($request.place) with $request.place;
    $ui.run;
}

#| `nx1 walk`: open the editor at the first step a track lists, with its
#| steps in hand as the next one; or say the steps, where no editor is
#| wanted or none can open
sub walk-the-steps (NX1::CLI::Request $request) {
    my @steps = steps-asked-for($request);
    return if said-without-the-editor($request, @steps);

    my $ui = editor-on('');
    $ui.take-up-steps($request.move, @steps);
    $ui.run;
}

#| the editor, with a file read into it and the person welcomed, ready
#| to take keys; ends nx1 where there is no terminal to draw on
sub editor-on (Str $path) {
    my $terminal = NX1::Terminal.new(uses-colour => colour-is-wanted());
    stop-with(phrase('cli.needs-a-terminal')) unless $terminal.is-a-terminal;
    stop-at-once($terminal) unless welcome-the-first-time($terminal, uses-colour => colour-is-wanted());

    my $ui = NX1::UI.new(
        terminal    => $terminal,
        document    => NX1::Document.new(:$path),
        uses-colour => colour-is-wanted(),
    );
    $ui.open-document;
    return $ui;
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
