# Copyright Nige Ltd. Author: Nigel Hamilton.

#| Every number nx1 paces or limits itself by, and every fixed mark it draws.
#| Change one here and it changes everywhere it is used.
unit module NX1::Settings;

# --- the text ---

#| a tab runs to the next stop, and the stops are this many columns apart
our constant TAB-WIDTH = 4;

#| a line too long for the screen is shown a stretch at a time; when the
#| cursor crosses into the next stretch, this many columns of the last one
#| stay on show so the eye keeps its place
our constant SIDEWAYS-OVERLAP = 8;

#| the mark at the edge of a line that carries on out of sight
our constant CARRIES-ON-LEFT  = '<';
our constant CARRIES-ON-RIGHT = '>';

#| what stands in for a character with no shape of its own (a byte order
#| mark, a lone accent), so the cursor and the text stay in step
our constant SHAPELESS = '·';

# --- the screen ---

#| the rows the title bar and the status line take
our constant TITLE-ROWS  = 1;
our constant STATUS-ROWS = 1;

#| the rows of key hints at the foot of the screen
our constant HINT-ROWS = 2;

#| a terminal shorter than this drops the key hints and keeps the text
our constant FEWEST-ROWS-WITH-HINTS = 8;

#| a key hint narrower than this says too little, so fewer are shown
our constant NARROWEST-HINT = 13;

#| the size a terminal is taken to be when it will not say
our constant USUAL-ROWS    = 24;
our constant USUAL-COLUMNS = 80;

#| how many lines a page up or down moves, until the screen says how tall it is
our constant USUAL-PAGE-ROWS = 20;

#| what goes round a remark on the status line
our constant REMARK-OPENS  = '[ ';
our constant REMARK-CLOSES = ' ]';

#| what stands for the start of a file's name that is too long for the title bar
our constant CUT-SHORT = '...';

#| the gap at each end of the title bar
our constant TITLE-MARGIN = '  ';

#| in the help, the keys sit in a column this wide, with their move's words after it
our constant HELP-KEYS-COLUMN = 22;

#| how a key held with Ctrl, Alt or Shift is written: ^X, Alt-U. No move
#| needs Alt; it is written only to say that such a key does nothing.
our constant CTRL-MARK  = '^';
our constant ALT-MARK   = 'Alt-';
our constant SHIFT-MARK = 'Shift-';

# --- syntax highlighting ---

#| The syntax a file is written in, by what its name ends in. A file whose
#| ending says nothing is told by how it opens: a script's first line, or
#| `use v6`. A test called `.t` is Raku's when it says `use v6`, and
#| otherwise Perl's.
our constant SYNTAX-ENDINGS = (
    'raku'     => <raku rakumod rakutest rakudoc p6 pm6 pl6 t6>,
    'perl'     => <pl pm pod psgi cgi>,
    'json'     => <json>,
    'markdown' => <md markdown mkd>,
    'yaml'     => <yml yaml>,
);

#| how many of a file's opening lines are looked at to tell its syntax
our constant LINES-THAT-TELL-THE-SYNTAX = 10;

#| The colour each kind of highlight is drawn in; a kind left out is drawn
#| plain. These are the terminal's own colours, so they follow its theme.
our constant HIGHLIGHT-COLOURS = %(
    'comment'  => "\e[36m",       # cyan
    'pod'      => "\e[36m",       # cyan
    'string'   => "\e[32m",       # green
    'code'     => "\e[32m",       # green
    'regex'    => "\e[31m",       # red
    'value'    => "\e[35m",       # magenta
    'emphasis' => "\e[35m",       # magenta
    'keyword'  => "\e[33m",       # yellow
    'heading'  => "\e[1;33m",     # yellow, bold
    'type'     => "\e[94m",       # bright blue
    'key'      => "\e[94m",       # bright blue
    'link'     => "\e[4;94m",     # bright blue, underlined
);

#| how many lines' highlights are remembered before all are forgotten
our constant READINGS-KEPT = 5000;

# --- the file list ---

#| the first name in every file list: the folder above
our constant WAY-UP = '../';

#| what ends a folder's name in the file list
our constant FOLDER-MARK = '/';

# --- selecting ---

#| what a blank line shows when it is among the lines selected, so that
#| there is something of it to light
our constant BLANK-WHEN-LIT = ' ';

# --- folding ---

#| the gap between a line's text and the words that say how much it hides
our constant FOLD-GAP = '  ';

# --- completion ---

#| a word is completed once this many of its characters have been typed
our constant FEWEST-LETTERS-TO-COMPLETE = 2;

#| how many lines above the cursor, and as many below, are looked through
#| for words to complete with
our constant COMPLETION-REACH = 2000;

#| what is on offer ahead of the cursor is drawn in this: the terminal's
#| own dark grey, so it is not taken for text that is there
our constant OFFERED = "\e[90m";

# --- the welcome ---

#| The welcome, in milliseconds from its start. The arrow comes in from
#| the left edge and reaches its place as typing starts. The name is typed
#| a letter at a time, then the strapline a character at a time. Then the
#| keys to know are shown, and the name, which colours have run through
#| until then, settles to solid blue and stays so until a key is pressed
#| or the welcome has run its length.
our constant WELCOME-TYPING-STARTS   = 900;
our constant WELCOME-LETTER-EVERY    = 350;
our constant WELCOME-STRAPLINE-AT    = 1800;
our constant WELCOME-CHARACTER-EVERY = 30;
our constant WELCOME-KEYS-AT         = 3200;
our constant WELCOME-ENDS-AT         = 12000;

#| with motion turned down, the whole welcome is shown still for this long
our constant WELCOME-STILL = 6000;

#| the arrow before the name is lit: bold, in the terminal's own bright white
our constant WELCOME-LIT = "\e[1;97m";

#| The colours that run through the name: the terminal's own bright red,
#| yellow, green, cyan, blue and magenta. Each is a band this many columns
#| wide, and the bands move along a column in this many milliseconds.
our constant RAINBOW      = ("\e[91m", "\e[93m", "\e[92m", "\e[96m", "\e[94m", "\e[95m");
our constant RAINBOW-BAND = 3;
our constant RAINBOW-STEP = 90;

#| the smallest window the welcome is played in
our constant WELCOME-FEWEST-ROWS    = 16;
our constant WELCOME-FEWEST-COLUMNS = 48;

#| the moves whose keys the welcome shows, two to a row, each in a column this wide
our constant WELCOME-MOVES      = <show-help where-is next-one leave>;
our constant WELCOME-KEY-COLUMN = 20;

#| nx1 remembers that a machine has seen the welcome in this file, in this
#| folder of the person's state directory
our constant STATE-FOLDER  = 'nx1';
our constant WELCOMED-FILE = 'welcomed';

# --- jmp ---

#| the program nx1 hands the terminal to for jumping
our constant JMP-COMMAND = 'jmp';

#| the variable that names another jmp to run in its place: a checkout's
#| dev/jmp-dev, say
our constant JMP-VARIABLE = 'NX1_JMP';

#| jmp's command for searching in files: `jmp in <token>`
our constant JMP-SEARCH = 'in';

#| what parts the folders of the path a command is looked for along
our constant PATH-SEPARATOR = ':';

#| how a program that was not there to run is said to have ended
our constant NOT-RUN = -1;

# --- moves by name, and the moves a person adds ---

#| nx1's own folder in the person's config directory, and the folder in
#| it where the moves they add are kept
our constant CONFIG-FOLDER = 'nx1';
our constant MOVES-FOLDER  = 'moves';

#| ... and the tracks they add, the programs that list places to go to
#| next, in this one. A track says what it lists after this mark, in a
#| comment near the top of its file.
our constant TRACKS-FOLDER    = 'tracks';
our constant TRACK-ABOUT-MARK = 'nx1-track:';

#| a program anywhere along the path is an added move too, when its name
#| starts with this: nx1-sort-lines is the move sort-lines
our constant ADDED-MOVE-PREFIX = 'nx1-';

#| An added move says what it does in a comment in its own file: the
#| words after this mark, looked for in this much of the file's start.
our constant ABOUT-MARK         = 'nx1-move:';
our constant ABOUT-WITHIN-BYTES = 2048;

#| what an added move is told about the text, as variables whose names
#| start with this: NX1_FILE, NX1_FIRST_LINE, NX1_LAST_LINE
our constant MOVE-VARIABLE-PREFIX = 'NX1_';

#| The programs that run an added move as a filter. The shell gives it
#| the lines to read and takes what it writes, each in a file of its
#| own, so a move that writes before it has read cannot jam.
our constant SHELL          = 'sh';
our constant SET-VARIABLES  = 'env';
our constant FILTER-FOLDER  = 'nx1-move-';

#| The shell's part in running a filter. It joins the program to the
#| three files, and sets a watch on it: a program still running after so
#| many seconds is stopped, so a move that hangs cannot hold nx1 up for
#| ever. The shell's own complaints go nowhere, since the screen may be
#| the editor's.
our constant FILTER-SCRIPT = q:to"SCRIPT";
    exec 2> /dev/null
    in=$1; out=$2; err=$3; seconds=$4; shift 4
    "$@" < "$in" > "$out" 2> "$err" &
    move=$!
    ( trap 'kill $nap; exit' TERM; sleep "$seconds" & nap=$!; wait $nap; kill "$move" ) < /dev/null > /dev/null 2>&1 &
    watch=$!
    wait "$move"; ended=$?
    kill "$watch"
    exit "$ended"
    SCRIPT

#| How long an added move may run, in seconds, and the variable a person
#| sets to give their moves longer. A move stopped by the watch ends
#| the way the shell says a program was told to stop.
our constant MOVE-SECONDS          = 30;
our constant MOVE-SECONDS-VARIABLE = 'NX1_MOVE_SECONDS';
our constant TOLD-TO-STOP          = 143;

#| A move that looks through a folder looks through no more files than
#| this, and takes a file to be text when no zero byte is in this much
#| of its start.
our constant FOLDER-HOLDS-AT-MOST = 5000;
our constant TEXT-TOLD-WITHIN     = 8000;

#| what closes a section, on the line under it: that line belongs with it
our constant SECTION-CLOSERS = <} ) ]>;

#| A file that is there already is written whole: to a file beside it
#| with this before and after its name, which then takes its place.
our constant BESIDE-PREFIX = '.';
our constant BESIDE-SUFFIX = '.nx1-';

#| the changes made to a file from the command line are kept in this
#| folder of nx1's state, this many to a file, so they can be taken back
our constant JOURNAL-FOLDER = 'changes';
our constant JOURNAL-KEEPS  = 50;
our constant JOURNAL-HEADER = 'nx1 changes 1';

#| how many lines of a change, before and after, the command line shows
our constant RECEIPT-SHOWS-LINES = 12;

#| the schemas of what the command line prints for a program to read
our constant SCHEMA-OF-A-CHANGE = 'nx1-change/1';
our constant SCHEMA-OF-A-SHOW   = 'nx1-show/1';
our constant SCHEMA-OF-MOVES    = 'nx1-moves/1';
our constant SCHEMA-OF-A-FIND   = 'nx1-find/1';
our constant SCHEMA-OF-A-TRACK  = 'nx1-track/1';
our constant SCHEMA-OF-STEPS   = 'nx1-steps/1';

# --- nx1 as tools for a program: the Model Context Protocol, over
# --- standard input and output, a message a line

#| The versions of the protocol nx1 speaks, and the one it offers a
#| program that asks for a version it does not know.
our constant MCP-PROTOCOLS        = <2025-11-25 2025-06-18 2025-03-26 2024-11-05>;
our constant MCP-PROTOCOL-OFFERED = '2025-06-18';

#| The name nx1 gives itself to the program.
our constant MCP-SERVER-NAME = 'nx1';

# what JSON-RPC calls each way a message can be wrong
our constant MCP-NOT-JSON       = -32700;
our constant MCP-NOT-A-REQUEST  = -32600;
our constant MCP-NO-SUCH-METHOD = -32601;
our constant MCP-BAD-PARAMS     = -32602;

# --- updating ---

#| where the files of nx1's latest release are
our constant RELEASES-URL = 'https://github.com/nige123/nx1.nigelhamilton.com/releases/latest/download';

#| the variable that names another place to update from: a mirror, or a
#| folder of files as file:///..., which is how the tests update
our constant UPDATE-VARIABLE = 'NX1_UPDATE_FROM';

#| the file released for each system, by what `uname -s` and `uname -m` say
our constant RELEASED-FILES = %(
    'Linux x86_64'  => 'nx1-linux-x86_64',
    'Darwin arm64'  => 'nx1-macos-universal',
    'Darwin x86_64' => 'nx1-macos-universal',
);

#| a released file's sha256 is beside it, in a file with this ending
our constant CHECKSUM-ENDING = '.sha256';

#| the new file is fetched to beside the old, with this ending, so that
#| putting it in place is one rename and never half done
our constant NEW-FILE-ENDING = '.new';

#| the programs that say a file's sha256, tried in order: Linux has the
#| first, macOS the second
our constant CHECKSUM-TOOLS = ('sha256sum', 'shasum -a 256');

#| the program that fetches, and how long it may take, in seconds: to
#| reach the release, and in all
our constant FETCHER              = 'curl';
our constant FETCH-CONNECT-WITHIN = 15;
our constant FETCH-WITHIN         = 600;

#| where Linux says which file a running program is
our constant LINUX-OWN-FILE = '/proc/self/exe';

#| a file anyone may run and only its owner may change
our constant RUNS-FOR-ALL = 0o755;

#| back to the start of the line, and wipe it: how one line of progress
#| is written over, and then cleared away
our constant WIPE-THE-LINE = "\r\e[2K";

# --- the keys ---

#| the most bytes read from the keyboard at once: room for a long paste
our constant KEY-CHUNK-BYTES = 4096;

#| how long a read waits for a key, in tenths of a second, before nx1 looks
#| up to see whether the terminal has changed size or it was told to stop
our constant IDLE-TENTHS = 1;

#| this many failed reads in a row mean the terminal has gone away
our constant READS-TO-GIVE-UP-AFTER = 50;

# --- the file ---

#| unsaved text is rescued to the file's name with this on the end
our constant RESCUE-SUFFIX = '.save';

#| the name a rescued buffer takes when it has no file of its own
our constant RESCUE-NAME = 'nx1';

# --- what the terminal is told ---

our constant REVERSE = "\e[7m";
our constant PLAIN   = "\e[0m";

#| nx1's blue: the title bar, the keys in the hints and what the status
#| line says are bold white on it, and the cursor is the same blue. It is
#| colour 33 of the 256 every terminal has, which is #0087ff. Where
#| colour is not wanted the interface is drawn in reverse, and the cursor
#| is left as the terminal has it.
our constant BLUE         = "\e[1;97;48;5;33m";

#| the same blue as ink: what the name in the welcome finishes in
our constant BLUE-INK     = "\e[1;38;5;33m";
our constant BLUE-CURSOR  = "\e]12;#0087ff\a";
our constant PLAIN-CURSOR = "\e]112\a";

#| the other screen, so the person's shell comes back as they left it; and
#| no wrapping at the right edge, so a wide row is cut and never spills
our constant ENTER-SCREEN = "\e[?1049h\e[?7l";
our constant LEAVE-SCREEN = "\e[?7h\e[?1049l";

our constant HIDE-CURSOR  = "\e[?25l";
our constant SHOW-CURSOR  = "\e[?25h";
our constant CLEAR-SCREEN = "\e[2J";
our constant CLEAR-ROW    = "\e[2K";
