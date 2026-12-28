# Copyright Nige Ltd. Author: Nigel Hamilton.

use NX1::JSON;
use NX1::MCP::Tools;
use NX1::Settings;
use NX1::Version;
use NX1::Words;

#| `nx1 mcp`: nx1's moves served as tools to a program that speaks the
#| Model Context Protocol. The program starts nx1, sends a message a
#| line on standard input, and reads each answer as a line on standard
#| output, until it closes them. nx1 says who it is, lists its tools,
#| and does the one called. Nothing else is ever written to standard
#| output, which belongs to the program.
unit module NX1::MCP::Server;

# Settings get short names of their own here. Raku++ reads a full name such
# as NX1::Settings::MCP-NOT-JSON as a call when an operator follows it.
my constant PROTOCOLS        = NX1::Settings::MCP-PROTOCOLS;
my constant PROTOCOL-OFFERED = NX1::Settings::MCP-PROTOCOL-OFFERED;
my constant SERVER-NAME      = NX1::Settings::MCP-SERVER-NAME;
my constant NOT-JSON         = NX1::Settings::MCP-NOT-JSON;
my constant NOT-A-REQUEST    = NX1::Settings::MCP-NOT-A-REQUEST;
my constant NO-SUCH-METHOD   = NX1::Settings::MCP-NO-SUCH-METHOD;
my constant BAD-PARAMS       = NX1::Settings::MCP-BAD-PARAMS;
my constant VERSION          = NX1::Version::VERSION;

my constant JSON-RPC = '2.0';       # the kind of message, said in every one

# The name the program gave when it said hello. Each change it makes is
# kept under it, so the person can read who changed what.
my $program = '';

#| answer the program's messages until it stops sending them
sub serve-mcp ($in = $*IN, $out = $*OUT) is export {
    for $in.lines -> $line {
        my $reply = reply-to($line);
        next if $reply eq '';
        $out.put($reply);
        $out.flush;         # the program is waiting on this line
    }
}

#| The reply to one message, as a line of JSON; '' for a message that
#| wants none: a notification, or an answer to something nx1 never asked.
sub reply-to (Str $line --> Str) is export {
    return '' if $line.trim eq '';
    return complaint-to(Any, NOT-JSON, phrase('mcp.not-json')) unless is-json($line);

    my $message = value-of-json($line);
    return complaint-to(Any, NOT-A-REQUEST, phrase('mcp.not-a-request')) unless $message ~~ Associative;
    return '' unless $message<method>:exists;
    return complaint-to($message<id>, NOT-A-REQUEST, phrase('mcp.not-a-request')) unless $message<method> ~~ Str;
    return '' unless $message<id>:exists;

    return answer-to($message);
}

sub answer-to ($message --> Str) {
    my $id      = $message<id>;
    my $params  = $message<params> ~~ Associative ?? $message<params> !! %();
    given $message<method> {
        when 'initialize' { return result-to($id, greeting-for($params)) }
        when 'ping'       { return result-to($id, %()) }
        when 'tools/list' { return result-to($id, %( tools => tools-offered() )) }
        when 'tools/call' { return call-answered($id, $params) }
        default           { return complaint-to($id, NO-SUCH-METHOD, phrase('mcp.no-such-method', method => $message<method>)) }
    }
}

#| who nx1 is and what it can do, in the version of the protocol the
#| program asked for when nx1 speaks it
sub greeting-for ($params) {
    $program   = name-given-in($params<clientInfo>);
    my $asked  = ($params<protocolVersion> // '').Str;
    my $speaks = PROTOCOLS.grep({ $_ eq $asked }).elems ?? $asked !! PROTOCOL-OFFERED;
    return %(
        protocolVersion => $speaks,
        capabilities    => %( tools => %() ),
        instructions    => phrase('mcp.instructions'),
        serverInfo      => %(
            name    => SERVER-NAME,
            version => VERSION,
        ),
    );
}

sub name-given-in ($about-the-program --> Str) {
    return '' unless $about-the-program ~~ Associative;
    return ($about-the-program<name> // '').Str;
}

#| A tool called: what it said, and whether it failed. A tool nx1 does
#| not have is the program's mistake, and is said as one.
sub call-answered ($id, $params --> Str) {
    my $name = $params<name>;
    return complaint-to($id, BAD-PARAMS, phrase('mcp.no-such-tool', tool => ($name // '').Str)) unless names-a-tool($name);

    my $given = $params<arguments> ~~ Associative ?? $params<arguments> !! %();
    my $said  = call-tool($name, $given, by => $program);
    return result-to($id, %(
        content => ( %( type => 'text', text => $said.key ), ),
        isError => $said.value,
    ));
}

sub names-a-tool ($name --> Bool) {
    return False unless $name ~~ Str;
    return has-tool($name);
}

sub result-to ($id, $result --> Str) {
    return json-of(%(
        jsonrpc => JSON-RPC,
        id      => $id,
        result  => $result,
    ));
}

sub complaint-to ($id, Int $code, Str $message --> Str) {
    return json-of(%(
        jsonrpc => JSON-RPC,
        id      => $id,
        error   => %( :$code, :$message ),
    ));
}
