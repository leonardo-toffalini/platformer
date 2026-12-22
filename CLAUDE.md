# Working on this game

## Test windows must not disturb the user
The user is doing something else on this machine while you work. Whenever you open the game to try, check or screenshot
something, open it without focus and without sound:

- `just quiet`, with the same arguments as `just run`: `just quiet cradlewood mirror`.
- `tools/quiet.sh DIR [arguments]` for a copy of the game with a test script added to it. What it prints comes when it closes.

Don't use `just run`, `just cradlewood`, `just tock`, `just hush` or the other recipes that open the game, `love` itself, or `open` without
`-g`: those take the focus and play sound. They are for the user, or for when the user asks you to open the game for them.

- Always give it an end: `perl -e 'alarm 50; exec @ARGV' tools/quiet.sh DIR`, or `love.event.quit()` in the test script. Stopping
  the script closes the game.
- Drive it from inside with `Input.override` (`libs/input.lua`), not with real keys or clicks, and take pictures with
  `love.graphics.captureScreenshot("x.png")`; they land in `~/Library/Application Support/LOVE/quiet-<folder name>/`.
- Don't turn on full screen in a test: it takes over the screen even from the background. Ask the user first.
- Your shell's environment variables don't reach the game; it gets `QUIET=1`, which also keeps it away from the user's saved settings.
- Prefer `just test` where it can answer the question: it opens no window at all.
