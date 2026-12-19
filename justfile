love := "/Applications/love.app/Contents/MacOS/love"

# list the recipes
default:
    @just --list

# run the game; "demo" plays from the start, or name a pane (its letter or a title word like thorns) to start there.
# "just run intro" (or "just run intro chimney") is the old training room with every move unlocked
run *target="demo":
    {{love}} . {{target}}

# list the panes you can start in
panes:
    @grep -o 'id = "[A-Z]".*title = "[^"]*"' maps/hollow/layout.lua | sed -E 's/id = "(.)".*title = "(.*)"/\1  \2/'

# go straight to Tock's fight; dying starts it over
tock: (run "doorkeeper")
