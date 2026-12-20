love := if os() == "macos" { "/Applications/love.app/Contents/MacOS/love" } else { "love" }

# list the recipes
default:
    @just --list

# run the game; "demo" plays from the start, or name a pane (its letter or a title word like thorns) to start there.
# "just run intro" (or "just run intro chimney") is the old training room with every move unlocked
run *target="demo":
    {{love}} . {{target}}

# the second level, from its start or from a pane: "just cradlewood mirror"
cradlewood *target="demo":
    {{love}} . cradlewood {{target}}

# list the panes you can start in; "just panes cradlewood" for the second level
panes level="hollow":
    @grep -o 'id = "[0-9A-Z]*".*title = "[^"]*"' maps/{{level}}/layout.lua | sed -E 's/id = "([0-9A-Z]*)".*title = "(.*)"/\1  \2/'

# go straight to Tock's fight; dying starts it over
tock: (run "doorkeeper")
