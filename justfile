love := "/Applications/love.app/Contents/MacOS/love"

# list the recipes
default:
    @just --list

# run the game; "demo" plays from the start, or name a pane (A-F or a title word like chimney) to start there
run target="demo":
    {{love}} . {{target}}

# list the panes you can start in
panes:
    @grep -o 'id = "[A-Z]".*title = "[^"]*"' maps/intro/layout.lua | sed -E 's/id = "(.)".*title = "(.*)"/\1  \2/'
