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

#| in the help, the keys sit in a column this wide, with their deed's words after it
our constant HELP-KEYS-COLUMN = 22;

#| how a key held with Ctrl, Alt or Shift is written, nano's way: ^X, M-U
#| (M is for Meta, the Alt key's older name)
our constant CTRL-MARK  = '^';
our constant ALT-MARK   = 'M-';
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

#| The welcome, in milliseconds from its start. The name is typed a letter
#| at a time, then the strapline a character at a time. Then the keys to
#| know are shown, and the name rides a wave until a key is pressed or the
#| welcome has run its length.
our constant WELCOME-TYPING-STARTS   = 400;
our constant WELCOME-LETTER-EVERY    = 350;
our constant WELCOME-STRAPLINE-AT    = 1800;
our constant WELCOME-CHARACTER-EVERY = 30;
our constant WELCOME-KEYS-AT         = 3200;
our constant WELCOME-ENDS-AT         = 12000;

#| with motion turned down, the whole welcome is shown still for this long
our constant WELCOME-STILL = 6000;

#| The wave the name rides: how long one swell takes, and how far behind
#| the letter before it each letter is, as a share of a swell.
our constant WAVE-PERIOD = 1800;
our constant WAVE-LAG    = 0.25;

#| the 1 of the name beats: lit for this long, then in the colours that
#| run through the name for as long
our constant ONE-BEATS = 500;

#| what is lit in the name, the 1 and the arrow in the x, is drawn in
#| this: bold, in the terminal's own bright white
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

#| the deeds whose keys the welcome shows, two to a row, each in a column this wide
our constant WELCOME-DEEDS      = <show-help where-is next-one leave>;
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

#| what parts the folders of the path a command is looked for along
our constant PATH-SEPARATOR = ':';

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

#| the other screen, so the person's shell comes back as they left it; and
#| no wrapping at the right edge, so a wide row is cut and never spills
our constant ENTER-SCREEN = "\e[?1049h\e[?7l";
our constant LEAVE-SCREEN = "\e[?7h\e[?1049l";

our constant HIDE-CURSOR  = "\e[?25l";
our constant SHOW-CURSOR  = "\e[?25h";
our constant CLEAR-SCREEN = "\e[2J";
our constant CLEAR-ROW    = "\e[2K";
