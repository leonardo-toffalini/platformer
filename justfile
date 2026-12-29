mac_love := "/Applications/love.app/Contents/MacOS/love"
love := if path_exists(mac_love) == "true" { "tools/froggy.sh" } else { "love" } # LÖVE under the game's own name

# list the recipes
default:
    @just --list

# run the game; "demo" plays from the start, or name a pane (its letter or a title word like thorns) to start there.
# "just run level 2" is the second level, "just run level 2 mirror" a pane of it.
# "just run intro" (or "just run intro chimney") is the old training room with every move unlocked
run *target="demo": _check-love
    {{love}} . {{target}}

# the same without focus or sound, for testing while someone uses the machine: "just quiet cradlewood mirror"
quiet *target="demo": _check-love
    tools/quiet.sh . {{target}}

# a level opened on its map, all of it explored, false walls too: "just map", "just map tangle"
map level="hollow": _check-love
    {{love}} . map {{ if level == "hollow" { "" } else { level } }}

# the second level, from its start or from a pane: "just cradlewood mirror"
cradlewood *target="demo": _check-love
    {{love}} . cradlewood {{target}}

# the third level, from its start or from a pane: "just tangle fork"
tangle *target="demo": _check-love
    {{love}} . tangle {{target}}

# the fourth level, up to its guardian
meadow *target="demo": _check-love
    {{love}} . meadow {{target}}

# the fifth level, up to its guardian
reeds *target="demo": _check-love
    {{love}} . reeds {{target}}

# a study of the Moss Grotto's layers, to walk through; not part of the game
grotto: _check-love
    {{love}} . grotto

# a level of plain gray shapes, made in the level editor: "just sketch cave" starts one by that name, or opens it again
sketch name: _check-love
    {{love}} . sketch {{name}}

# list the panes you can start in; "just panes cradlewood" for the second level
panes level="hollow":
    @grep -o 'id = "[0-9A-Z]*".*title = "[^"]*"' maps/{{level}}/layout.lua | sed -E 's/id = "([0-9A-Z]*)".*title = "(.*)"/\1  \2/'

# run the tests in tests/ (plain LuaJIT, no LÖVE window)
test:
    @command -v luajit >/dev/null 2>&1 || { echo "LuaJIT is needed: brew install luajit, or your package manager's luajit" >&2; exit 1; }
    luajit tests/run.lua

# a test room with every kind of thorn: on both walls, floor thorns of three heights, and ceiling thorns
thorntest: _check-love
    {{love}} . thorntest

# a test room with every obstacle that doesn't hurt: felled logs, stumps, swinging and drifting logs, boles, folding leaves
platformtest: _check-love
    {{love}} . platformtest

# go straight to Tock's fight; dying starts it over
tock: (run "N")

# go straight to the fights of the Hollow's optional bosses
latch: (run "W17")
rime: (run "Y3")

# go straight to the fights of the Cradlewood's optional bosses
briar: _check-love
    {{love}} . cradlewood 2Q
vesper: _check-love
    {{love}} . cradlewood 4Q
molt: _check-love
    {{love}} . cradlewood 5P
stilt: _check-love
    {{love}} . cradlewood T

# go straight to the fights of the Tangle's optional bosses
withy: _check-love
    {{love}} . tangle P
snarl: _check-love
    {{love}} . tangle L
eddy: _check-love
    {{love}} . tangle U10
dirge: _check-love
    {{love}} . tangle G13
cleave: _check-love
    {{love}} . tangle M

# go straight to the fight of the wet meadow's guardian
swallower: _check-love
    {{love}} . meadow B

# go straight to the fight of the wet meadow's optional boss
fleet: _check-love
    {{love}} . meadow N

# the sixth level, so far its guardian and the ways to and from her
sparse *target="demo": _check-love
    {{love}} . sparse {{target}}

# go straight to the heron's fight
heron: _check-love
    {{love}} . sparse H

# go straight to Hush's fight
hush: _check-love
    {{love}} . cradlewood hush

# go straight to the spider pair's fight
web: _check-love
    {{love}} . tangle B

# stop with install steps for this OS when LÖVE is missing
[private]
_check-love:
    #!/bin/sh
    if [ -x "{{love}}" ] || command -v "{{love}}" >/dev/null 2>&1; then exit 0; fi
    echo "LÖVE 11.5 is needed but was not found ({{love}})." >&2
    case "{{os()}}" in
      macos)
        echo "Install it with Homebrew:  brew install --cask love" >&2
        echo "or download love-11.5-macos.zip from https://love2d.org and move love.app into /Applications." >&2 ;;
      linux)
        if command -v apt-get >/dev/null 2>&1; then echo "Install it with:  sudo apt-get install love" >&2
        elif command -v dnf >/dev/null 2>&1; then echo "Install it with:  sudo dnf install love" >&2
        elif command -v pacman >/dev/null 2>&1; then echo "Install it with:  sudo pacman -S love" >&2
        elif command -v zypper >/dev/null 2>&1; then echo "Install it with:  sudo zypper install love" >&2
        else echo "Install it with your package manager, or get the AppImage from https://love2d.org" >&2; fi
        echo "Without a display (a server or container), run through a virtual one: xvfb-run -a just run" >&2 ;;
      windows)
        echo "Download the installer from https://love2d.org, then add its folder (with love.exe) to PATH." >&2 ;;
      *)
        echo "Download it from https://love2d.org" >&2 ;;
    esac
    exit 1
