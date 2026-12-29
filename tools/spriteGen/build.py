"""Draws a mob with LibreSprite from its script here: a layered .ase to open and edit there, and the sheet it makes.
Run from the repository root: python3 tools/spriteGen/build.py [name...]; with no name, all of them.

LibreSprite can't add layers or frames without its window, so this first writes an empty .ase that has them, and the
script fills it in. Redrawing replaces the .ase: once you edit one by hand, stop running this for it."""
import json, os, shutil, struct, subprocess, sys, tempfile, zlib
from concurrent.futures import ThreadPoolExecutor

APP = "/Applications/libresprite.app/Contents/MacOS/libresprite"
ROOT = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "../.."))

# out: where the .ase and .png go. size: the cell; origin: in it, as the game's code has it. layers: bottom first.
# tags: each animation's frames and how long one lasts (ms). The game counts frames from 1, in this order.
# rows: how many files the script saves, one after another in the sheet: Tock with 0 to 3 plates, the frog without and
# with its throat puffed. wide: this many frames across, instead of all of a file's
# A boss moves: its tags have a fourth number, how many pictures to draw from their keys, over and over, or if below 0 once from the
# first key to the last. joins: how to get from one animation to another, "from>to" (its last key if it runs once, else its first, to
# the first of the other; "from/2>to/1" names other keys, from 0); base: every other tag gets one from this one, but those in apart. Its pictures are trimmed, and the .lua beside
# it says where everything is (libs/figure.lua reads it); its .ase has only the keys. KEYS=1 draws only those, all in one plain sheet,
# into the system's folder for temporary files, to look at while drawing
JOIN = 3 # pictures in a join
PARTS = 6 # LibreSprites at once
MOBS = {
    "fly": dict(
        out="sprites/enemies/fly", size=(44, 44), origin=(22, 25),
        layers="wingFar legsFar legsNear abdomen thorax head eye wingNear",
        wide=8, tags=[("fly", 4, 22), ("aim", 16, 22), ("tired", 16, 22), ("caught", 1, 130), ("dart", 4, 20), ("sit", 8, 100), ("rub", 8, 36), ("legs up", 3, 40),
            ("wary", 4, 50), ("settle", 3, 50)]),
    "beetle": dict(
        out="sprites/enemies/beetle", size=(80, 60), origin=(40, 54),
        layers="legsFar belly wings feelers head eye neck shell spots legsNear",
        tags=[("crawl", 8, 45), ("dazed", 4, 150), ("back", 4, 70), ("raise", 3, 40), ("scrape", 4, 75), ("charge", 6, 45), ("skid", 1, 500)]),
    # libs/caterpillar.lua moves it on with these, picture by picture
    "caterpillar": dict(
        out="sprites/enemies/caterpillar", size=(80, 60), origin=(40, 54), wide=8,
        layers="thorns body claws head eye pincer",
        tags=[("inch", 16, 80)]),
    "bombardier": dict(
        out="sprites/enemies/bombardier", size=(336, 360), origin=(256, 216), wide=6, script="bombardier-beetle", **{"with": "critters"},
        layers="jet legsFar pod mouth belly chest shell head feelers legsNear eye",
        tags=[("walk", 6, 90)] + [(k + d, 5, ms) for d in ("", " up", " high", " down", " low") for k, ms in (("aim", 150), ("fire", 90))] + [("spent", 4, 130)]),
    "skater": dict(
        out="sprites/cradlewood/skater", size=(260, 90), origin=(120, 70),
        layers="legsFar abdomen chest cape feelers head eye lance arm legsNear",
        tags=[("glide", 8, 100), ("rest", 2, 400), ("dip", 1, 450), ("windup", 2, 60), ("lunge", 1, 300), ("lance", 1, 100)]),
    "bagling": dict(
        out="sprites/cradlewood/bagling", size=(120, 130), origin=(60, 40),
        layers="bag silk body feelers head eyes arm",
        tags=[("hang", 4, 260), ("drop", 1, 300), ("dazed", 6, 120)]),
    # how it is tipped and turned: libs/beetle.lua counts these
    "beetle-turns": dict(
        out="sprites/enemies/beetle-turns", size=(80, 80), origin=(40, 54), wide=8, script="beetle",
        layers="legsFar belly wings feelers head eye neck shell spots legsNear", tags=[("rock", 28, 60), ("tumble", 24, 40), ("shield", 7, 17), ("skid", 4, 40)]),
    # the first 73 frames, then the attacks, whose frames the tongue's boxes in sprites/player/frog.lua go by, then the flip off a diagonal poke
    "frog": dict(
        out="sprites/player/frog", size=(176, 168), origin=(80, 102), wide=16, rows=2,
        layers="smear armBack legBack body puff legFront eye armFront wrap tongue",
        tags=[("idle", 11, 155), ("run", 16, 31), ("rise", 5, 54), ("apex", 3, 57), ("fall", 8, 42), ("land", 5, 32), ("wall", 4, 60)]
        + [(d, 4, 40) for d in ("dash", "dashUpForward", "dashUp", "dashDownForward", "dashDown")] + [("dead", 1, 500)]
        + [(kind + " " + d, n, 40) for kind, n in (("swipe", 7), ("poke", 4)) for d in ("forward", "upForward", "up", "downForward", "down")] + [("flip", 8, 37), ("turn over", 12, 42)]),
    "tock": dict(
        out="sprites/enemies/tock", size=(320, 256), origin=(156, 190), rows=4, **{"with": "critters"}, base="stand",
        apart="sleep, back, bent, fly, unfold, swoop, dead, air, claw, turn, up more, up, down, down more", joins=["stand>claw", "claw>crouch", "claw>unfold", "crouch>unfold", "unfold>land", "swoop/0>unfold", "unfold>fly", "unfold>up more", "down>unfold", "fly>swoop", "fly>crouch", "land>dazed", "toss>dazed", "toll>dazed", "run>dazed", "rear>toll", "back>bent", "bent>dead"],
        layers="tock",
        tags=[("stand", 8, 100, 16), ("sleep", 2, 700, 10), ("claw", 4, 110, -10), ("brace", 3, 90, -8), ("run", 8, 45, 16), ("dazed", 4, 200, 12), ("back", 4, 80, 12),
              ("bent", 2, 200, -5), ("fly", 6, 25, 6), ("unfold", 2, 60, -4), ("swoop", 3, 40, -9), ("windup", 3, 60, -8), ("toss", 3, 60, -7), ("crouch", 3, 100, -8), ("land", 2, 120, -6),
              ("rear", 3, 100, -8), ("toll", 2, 60, -5), ("sorry", 2, 250, 8), ("air", 4, 80, -18), ("dead", 1, 800, 1),
              ("turn", 3, 40, -6), ("up more", 6, 25, 6), ("up", 6, 25, 6), ("down", 6, 25, 6), ("down more", 6, 25, 6)]),
    "hush": dict(
        out="sprites/enemies/hush", size=(640, 440), origin=(270, 320), **{"with": "critters"}, base="sit", apart="afloat, rise, leap, lash, swipe, bite, let",
        layers="armFar footFar body sac jaw tongue head loll haunch eye crown arm",
        joins=["draw in>lash", "lash>pant", "swipe>pant", "crouch>leap", "leap>land", "land>pant", "swell>pant", "suck>bite", "bite>pant", "let>rest", "let>pant", "wide>suck", "dazed>rest"],
        tags=[("afloat", 4, 350, 20), ("rise", 3, 130, -14), ("sit", 6, 200, 28), ("swell", 4, 180, -16), ("pant", 4, 160, 18), ("draw in", 2, 150, -9), ("lash", 2, 90, -5), ("rear", 2, 150, -9), ("swipe", 3, 70, -8),
              ("crouch", 2, 150, -9), ("leap", 3, 300, -16), ("land", 2, 150, -8), ("wide", 2, 150, -8), ("suck", 2, 90, 6), ("bite", 2, 60, -4), ("dazed", 4, 200, 18), ("let", 3, 400, -14), ("rest", 4, 400, 24)]),
    # the guardians of the Tangle: libs/spiders.lua counts these. The Suitor's first four rows are without his present
    "weaver": dict(
        out="sprites/enemies/weaver", size=(420, 380), origin=(210, 180), **{"with": "critters spiders"},
        layers="legsFar pins abdomen legsNear ruff knit needles arms face eyes slit",
        joins=["pierce>stuck", "stuck>knit", "hem>stitch", "stitch>knit", "hug>dazed", "dazed>knit", "knit>rope", "yank>knit", "dazed>limp", "knit>limp", "limp>hold", "knit>hold", "low pierce>low stuck", "low stuck>stand",
               "low hem>low stitch", "low stitch>stand", "low hug>slump", "slump>stand", "stand>tear", "tear>slump", "knit>stand", "dazed>slump", "stand>walk", "slump>limp"],
        tags=[("knit", 8, 130, 18), ("stand", 4, 200, 14), ("walk", 8, 90, 16), ("raise", 4, 100, -9), ("pierce", 2, 60, -4), ("stuck", 4, 130, 12), ("hem", 3, 110, -7), ("stitch", 4, 45, 8),
              ("wide", 4, 100, -9), ("hug", 2, 60, -5), ("rope", 6, 150, 14), ("yank", 4, 110, -11), ("tear", 6, 50, 14), ("dazed", 4, 180, 14), ("limp", 2, 700, 8), ("hold", 4, 300, 14),
              ("low raise", 4, 100, -9), ("low pierce", 2, 60, -4), ("low stuck", 4, 130, 12), ("low hem", 3, 110, -7), ("low stitch", 4, 45, 8), ("low wide", 4, 100, -9), ("low hug", 2, 60, -5), ("slump", 4, 180, 14)]),
    "suitor": dict(
        out="sprites/enemies/suitor", size=(260, 240), origin=(130, 135), rows=2, **{"with": "critters spiders"},
        layers="fan legsFar belly legsNear head eyes gift hands",
        joins=["aim>dive", "dive>stuck", "stuck>hover", "hover>show", "show>stuck", "offer>stuck", "hover>reel", "reel>skid", "skid>stuck", "hover>cling", "cling>ball", "ball>stuck", "hover>grief", "stuck>grief", "grief>cling",
               "stuck>limp", "hover>limp", "grief>limp", "limp>hold", "hover>hold"],
        tags=[("hover", 8, 110, 20), ("show", 4, 130, 12), ("aim", 4, 90, -12), ("dive", 2, 40, 4), ("offer", 4, 120, -11), ("reel", 4, 60, 10), ("skid", 2, 50, 6), ("cling", 2, 120, 6),
              ("ball", 2, 50, 4), ("stuck", 4, 130, 12), ("grief", 4, 260, 14), ("limp", 2, 700, 8), ("hold", 4, 300, 14)]),
    "spider-house": dict(
        out="sprites/enemies/spider-house", size=(160, 280), origin=(80, 180), wide=9, **{"with": "critters spiders"},
        layers="back light front",
        tags=[("chair", 2, 500), ("lamp", 4, 160), ("other lamp", 4, 160), ("needle", 8, 20), ("slit", 8, 60), ("stitch", 2, 60), ("burst", 10, 20),
              ("present", 12, 40), ("knot", 2, 300), ("net", 2, 500), ("shutter", 1, 500)]),
    # the optional bosses of the Hollow: libs/latch.lua and libs/rime.lua count these. Latch is put together from his rings, with his doors.
    # Rime's rows are with none of her 3 coats of amber to all
    "latch": dict(
        out="sprites/enemies/latch", size=(176, 176), origin=(88, 88), rows=4, **{"with": "critters"},
        layers="latch", joins=["calm>jaws", "bite>calm", "bite>dazed", "calm>dazed", "jaws>dazed", "dazed>limp"],
        tags=[("calm", 2, 250, 16), ("jaws", 3, 120, -10), ("bite", 3, 60, -7), ("dazed", 2, 200, 14), ("limp", 1, 500, 1), ("door", 4, 60, -10),
              ("ring", 192, 50, 192), ("ring limp", 24, 500, 24), ("tail", 96, 300, 96), ("lunging", 24, 100, 24), ("turning", 24, 100, 24), ("falling", 24, 100, 24)]),
    "rime": dict(
        out="sprites/enemies/rime", size=(330, 330), origin=(165, 210), rows=4, across=8000, **{"with": "critters sheet"}, base="flap", apart="hang, stir, wrap, call, limp, bell, stuck, back, forth, turn, plunge, tumble",
        layers="moth", joins=["rear>plunge", "plunge/0>pant", "plunge/0>flap", "breath>call", "call>flap", "spread>wrap", "wrap>pant", "wrap>flap", "glide>pant", "limp>pant", "stir>flap",
            "flap>bell", "bell>flap", "bell>stuck", "stuck>flap", "stuck>tumble", "pant>tumble", "tumble/4>limp", "tumble/4>pant"],
        tags=[("hang", 2, 700, 12), ("stir", 4, 160, -16), ("flap", 6, 70, 18), ("rear", 3, 90, -10), ("glide", 2, 120, 7), ("breath", 2, 200, -9), ("call", 2, 80, 6), ("bell", 2, 90, -8), ("stuck", 2, 160, 10),
              ("spread", 3, 100, -12), ("wrap", 2, 60, -6), ("pant", 4, 180, 16), ("limp", 2, 500, 10),
              ("back", 6, 70, 18), ("forth", 6, 70, 18), ("turn", 3, 40, -6), ("plunge", 3, 60, -9), ("tumble", 12, 40, 24)]),
    "rime-amber": dict(
        out="sprites/enemies/rime-amber", size=(64, 80), origin=(32, 4), **{"with": "critters"},
        layers="amber", tags=[("spike", 3, 200, -14), ("dust", 4, 70, 12)]),
    # what those three fight with: libs/flourish.lua and each of them play these by name
    **{name: dict(out="sprites/enemies/" + name, size=size, origin=origin, layers="light", script="magic", **{"with": "critters"},
        tags=[(tag, n, 40, -n) for tag, n in [("wave", 72), ("spark", 72), ("star", 6), ("mote", 4), ("puff", 6), ("shadow", 5)] + own]) for name, size, origin, own in [
        ("tock-magic", (280, 240), (140, 120), [("target", 14), ("locked", 3), ("toll", 9), ("circle", 20), ("lock", 12), ("key", 24), ("flying", 24), ("tally", 6), ("aim", 2), ("wisp", 4)]),
        ("latch-magic", (240, 320), (120, 240), [("arc", 8), ("crack", 10), ("beam", 7)]),
        ("rime-magic", (240, 240), (120, 120), [("arc", 8), ("target", 10)])]},
    # the optional bosses of the Cradlewood: libs/briar.lua, vesper.lua, molt.lua and stilt.lua count these
    "briar": dict(
        out="sprites/enemies/briar", size=(256, 200), origin=(128, 124), **{"with": "critters"}, base="flap", apart="perch, stoop, buffet, knock, throw, bow",
        layers="tail wingFar legs body head wingNear", joins=["poise>stoop", "stoop>pant", "skim>pant", "buffet>pant", "knock>pant", "perch>spread", "limp>pant", "perch>bow", "throw>flap"],
        tags=[("perch", 2, 500, 14), ("flap", 6, 60, 18), ("poise", 3, 90, -10), ("stoop", 2, 70, 6), ("skim", 2, 70, 6), ("wind", 2, 200, -8), ("throw", 3, 60, -8), ("call", 2, 120, 8), ("bow", 2, 140, -8), ("knock", 4, 140, -20),
              ("spread", 2, 120, -8), ("buffet", 2, 60, -6), ("pant", 4, 180, 16), ("limp", 2, 500, 10)]),
    "briar-thorns": dict(
        out="sprites/enemies/briar-thorns", size=(56, 64), origin=(28, 44), **{"with": "critters"},
        layers="thorn", tags=[("thorn", 1, 200, 1), ("shoot", 4, 120, -13), ("hung", 3, 500, 3)]),
    "vesper": dict(
        out="sprites/enemies/vesper", size=(280, 240), origin=(140, 176), **{"with": "critters"}, base="stand", apart="asleep, pounce, land, cuff, pant, limp",
        layers="tail wingFar legs wingBack body head wingNear", joins=["asleep>stand", "crouch>pounce", "pounce>land", "land>pant", "spread>cuff", "cuff>pant", "low>pant", "high>pant", "sky>pant", "pant>spread", "limp>pant", "low>high", "stand>pant"],
        tags=[("asleep", 2, 700, 14), ("stand", 2, 500, 14), ("low", 2, 160, 10), ("high", 2, 160, 10), ("sky", 2, 160, 10), ("crouch", 2, 200, -9), ("pounce", 3, 100, -14), ("land", 2, 90, -6), ("spread", 2, 120, -9), ("cuff", 2, 60, -6),
              ("pant", 4, 180, 18), ("limp", 2, 500, 12)]),
    "molt": dict(
        out="sprites/enemies/molt", size=(216, 168), origin=(108, 116), rows=5, **{"with": "critters"}, base="walk", apart="leap, hook, limp, run",
        layers="wingFar legsFar armFar body legsNear wingNear armNear", joins=["low>run", "sit>leap", "raise>hook", "run>pant", "leap>pant", "hook>pant", "hover>pant", "limp>pant", "hover>low", "low>hover"],
        tags=[("walk", 4, 90, 14), ("low", 3, 120, -9), ("run", 3, 50, 9), ("sit", 2, 200, -8), ("leap", 3, 200, -12), ("raise", 2, 120, -8), ("hook", 3, 120, -7), ("hover", 2, 40, 6), ("pant", 2, 260, 14), ("limp", 2, 300, 10)]),
    "stilt": dict(
        out="sprites/enemies/stilt", size=(120, 104), origin=(56, 52), **{"with": "critters"}, base="calm", apart="limp",
        layers="handFar body mast handNear", joins=["drop>pant", "strain>pant", "limp>pant", "strain>drop"],
        tags=[("asleep", 2, 700, 12), ("calm", 2, 400, 14), ("strain", 2, 80, 4), ("drop", 2, 200, -7), ("pant", 2, 240, 14), ("limp", 2, 400, 12)]),
    "stilt-legs": dict(
        out="sprites/enemies/stilt-legs", size=(256, 28), origin=(12, 14), wide=1, **{"with": "critters"},
        layers="leg", tags=[("thigh", 1, 200), ("shin", 1, 200), ("lit", 1, 200)]),
    # the optional bosses of the Tangle: libs/withy.lua, snarl.lua, eddy.lua, dirge.lua and cleave.lua count these. Snarl's rows are his three rats
    "withy": dict(
        out="sprites/enemies/withy", size=(240, 270), origin=(120, 248), **{"with": "critters"}, base="hunch", apart="limp, shoot, lash",
        layers="legsFar body head legsNear", joins=["bow>pole", "bow>lash", "lash>pant", "limp>pant", "limp>pole"],
        tags=[("pole", 2, 700, -5), ("bow", 3, 160, -13), ("hunch", 2, 200, 12), ("pant", 2, 260, 14), ("lash", 2, 200, -6), ("limp", 2, 400, 10), ("shoot", 3, 200, 3)]),
    "snarl": dict(
        out="sprites/enemies/snarl", size=(150, 110), origin=(75, 84), rows=3, **{"with": "critters"}, base="run", apart="ball",
        layers="legsFar body legsNear head", joins=["crouch>leap", "rear>bite", "rear>crouch", "bite>pant", "leap>pant", "limp>pant", "crouch>pant"],
        tags=[("asleep", 2, 500, 12), ("run", 4, 70, 14), ("crouch", 2, 200, 6), ("rear", 2, 200, 8), ("leap", 2, 200, 6), ("ball", 1, 200, 1), ("bite", 2, 60, -7), ("pant", 2, 160, 10), ("limp", 2, 500, 10)]),
    "eddy": dict(
        out="sprites/enemies/eddy", size=(240, 180), origin=(120, 140), **{"with": "critters"}, base="hop", apart="island, up, twirl, limp",
        layers="tail legsFar body legsNear moss head", joins=["crouch>slide", "crouch>twirl", "slide>pant", "twirl>pant", "juggle>pant", "slap>pant", "limp>pant", "up>hop", "stand>juggle"],
        tags=[("island", 2, 900, 2), ("stand", 2, 240, 10), ("crouch", 2, 200, -8), ("hop", 4, 100, 16), ("slide", 2, 80, 8), ("twirl", 4, 60, 16), ("juggle", 4, 120, 20), ("dive", 1, 200, 1), ("up", 1, 200, 1), ("slap", 2, 120, -8), ("pant", 4, 160, 16), ("limp", 2, 500, 10)]),
    "dirge": dict(
        out="sprites/enemies/dirge", size=(240, 200), origin=(120, 158), **{"with": "critters"}, base="stand", apart="limp, roar",
        layers="armFar legs body armNear head", joins=["raise>sing", "raise>pant", "sing>pant", "inhale>roar", "roar>pant", "drop>swat", "swat>pant", "limp>pant"],
        tags=[("asleep", 2, 700, 14), ("stand", 2, 250, 10), ("sing", 3, 200, 15), ("inhale", 2, 300, -11), ("roar", 2, 70, 6), ("raise", 2, 200, -9), ("drop", 1, 200, 1), ("swat", 2, 120, -8), ("pant", 4, 200, 16), ("limp", 2, 500, 10)]),
    "fleet": dict(
        out="sprites/enemies/fleet", size=(640, 460), origin=(340, 300), rows=2, **{"with": "critters stoat"},
        layers="tail legsFar bristle body legsNear jaw head face eye cage",
        base="calm", apart="flow, climb, cling, ball, throw, paw, other, teeth, limp, sleep, lamp, skid, bow",
        joins=["coil>throw", "throw>flow", "throw>climb", "flow>skid", "skid>calm", "skid>pant", "rear>paw", "paw>other", "other>teeth", "teeth>pant", "teeth>calm", "limp>calm", "run>coil", "run>rear", "calm>bow", "limp>bow", "bow>sleep", "run>skid", "pant>run", "limp>run"],
        tags=[("calm", 2, 600, 12), ("run", 8, 40, 16), ("flow", 8, 30, 16), ("coil", 2, 200, -7), ("throw", 2, 80, -5), ("climb", 4, 35, 10), ("cling", 2, 200, 8), ("rear", 2, 200, -7), ("paw", 2, 60, -5),
              ("other", 2, 60, -5), ("teeth", 2, 60, -5), ("ball", 4, 40, 12), ("skid", 2, 120, -6), ("pant", 4, 160, 16), ("limp", 2, 400, 12), ("bow", 3, 300, -14), ("sleep", 2, 900, 14), ("lamp", 2, 200, 8)]),
    "heron-boss": dict(
        out="sprites/enemies/heron", across=8192, size=(640, 590), origin=(244, 572), **{"with": "critters heron"},
        layers="wingFar legFar tail body glow legNear neck plumes wing crest bill head eye",
        base="calm", apart="struck, slam, sweep, kick, fly, fall, pierced, spear, asleep, limp, crouch",
        joins=["fold>struck", "struck>calm", "struck>fold", "lift>slam", "slam>calm", "raise>sweep", "sweep>calm", "draw up>kick", "kick>calm", "crouch>fly", "fly>calm", "pierced>calm", "calm>limp", "struck>limp", "asleep>calm", "calm>crouch"],
        tags=[("calm", 2, 700, 10), ("step", 4, 120, 10), ("still", 2, 400, 4), ("fold", 3, 200, -6), ("struck", 3, 60, -7), ("lift", 3, 200, -6), ("slam", 2, 100, -4), ("raise", 3, 200, -6),
            ("sweep", 4, 120, -8), ("draw up", 2, 200, -4), ("kick", 3, 80, -6), ("crouch", 2, 200, -4), ("fly", 6, 95, 12), ("fall", 2, 60, 2), ("pierced", 2, 200, 4), ("limp", 2, 500, 6),
            ("wide", 2, 300, 6), ("bow", 2, 500, -5), ("asleep", 2, 900, 6), ("spear", 2, 60, -4)]),
    "swallower": dict(
        out="sprites/enemies/swallower", size=(300, 240), origin=(130, 120), rows=2, **{"with": "critters"},
        layers="crown throat tongue jaw head eye bloom", base="calm", apart="small, tuft",
        joins=["gather>strike", "strike>shut", "gape>strike", "limp>retch", "shut>gather", "taste>gather"],
        tags=[("calm", 2, 700, 12), ("taste", 4, 110, 12), ("gather", 3, 250, -9), ("gape", 3, 200, -8), ("strike", 2, 80, 6), ("shut", 2, 400, 12), ("limp", 2, 900, 12), ("retch", 3, 120, -9),
            ("small", 4, 90, 12), ("tuft", 3, 200, 3)]),
    "swallower-skin": dict(out="sprites/enemies/swallower-skin", size=(128, 64), origin=(0, 32), layers="skin", tags=[("alive", 1, 200), ("shed", 1, 200)]),
    "cleave": dict(
        out="sprites/enemies/cleave", size=(320, 240), origin=(160, 200), **{"with": "critters"}, base="stand", apart="limp, dash, leap, fall, reap",
        layers="wingFar legsFar bladeFar abdomen legsNear chest wingNear head bladeNear",
        joins=["ready>dash", "dash>slash", "ready>leap", "leap>fall", "fall>slash", "wide>slash", "wide>reap", "slash>pant", "reap>pant", "limp>pant", "sit>slash", "sit>pant", "pant>sit"],
        tags=[("sit", 2, 700, 12), ("stand", 2, 300, 10), ("ready", 2, 160, -8), ("dash", 1, 200, 1), ("slash", 2, 120, -8), ("leap", 1, 200, 1), ("fall", 1, 200, 1), ("wide", 2, 130, -8), ("reap", 2, 60, -7), ("pant", 4, 200, 16), ("limp", 2, 500, 10)]),
}

# the places: what grows, hangs and stands in them. libs/decor.lua counts their frames in this order
def each(ms, frames, *names):
    return [(name, frames, ms) for name in names]
PLACES = {
    "flora": dict(
        out="sprites/places/flora", size=(96, 96), origin=(48, 72), wide=15,
        layers="back stem leaf bloom",
        tags=each(120, 15, *("%s %d" % (k, n + 1) for k, count in (
            ("lampwort", 2), ("glowcap", 2), ("cap", 2), ("airplant", 2), ("fern", 3), ("flower", 3), ("twigs", 3), ("stub", 2), ("wicker", 2),
            ("edge", 2), ("cover", 3), ("willow fern", 2), ("willow twigs", 3), ("willow edge", 2), ("lichen", 3)) for n in range(count)))),
    "shelf": dict(
        out="sprites/places/shelf", size=(64, 56), origin=(16, 10),
        layers="twig bough back leaf", tags=each(200, 5, "oak", "willow", "bare")),
    "trail": dict(
        out="sprites/places/trail", size=(72, 112), origin=(36, 6), wide=8,
        layers="back leaf", tags=each(120, 4, "willow 1", "willow 2", "willow 3", "lichen 1", "lichen 2")),
    "thorns": dict(
        out="sprites/places/thorns", size=(200, 200), origin=(100, 100), wide=9,
        layers="far cane hook", tags=each(200, 3, *("%s%s %d" % (kind, d, n) for kind in ("", "splinter ", "cutgrass ") for d in ("floor", "ceiling", "wall") for n in (1, 2, 3)))),
    # libs/blade.lua counts these
    "blades": dict(
        out="sprites/places/blades", size=(232, 232), origin=(116, 116), wide=9,
        layers="back wood edge", tags=[("lash", 9, 60), ("lash above", 9, 60), ("reaper", 10, 80), ("grey reaper", 10, 80),
            ("stakes 1", 4, 120), ("stakes 2", 4, 120), ("chestnut", 5, 200), ("teasel", 1, 200), ("willow teasel", 1, 200)]),
    # the stakes at every height as they come up and sink: libs/blade.lua counts these
    "stakes": dict(
        out="sprites/places/stakes", size=(72, 88), origin=(36, 64), wide=12, script="blades", layers="back wood edge", tags=each(40, 12, "stakes 1", "stakes 2")),
    # the spikes out of the wall behind, to bounce on: libs/blade.lua counts these
    "teasel": dict(
        out="sprites/places/teasel", size=(72, 72), origin=(36, 36), wide=9, layers="shadow wood outer inner", tags=[("spikes", 9, 40)]),
    # libs/toy.lua counts these
    "toys": dict(
        out="sprites/places/toys", size=(80, 96), origin=(40, 72), wide=15, layers="back stem leaf bloom",
        tags=each(120, 15, "reed 1", "reed 2", "reed 3", "seed clock", "bare clock") + [("puffball", 13, 90), ("heap", 3, 200),
            ("brown leaf", 4, 90), ("green leaf", 4, 90)] + each(60, 15, *("shy fern %d" % n for n in range(1, 13))) + each(80, 15, *("bells %d" % n for n in range(1, 8)))
            + [("chime", 5, 80)] + each(60, 15, "acorn", "husk", "hollow stem") + [("seed", 2, 200)]),
    "cutreeds": dict(
        out="sprites/places/cutreeds", size=(88, 88), origin=(44, 44), wide=16, script="toys", layers="back stem leaf bloom",
        tags=each(60, 16, *("reed %d piece %d" % (n, k) for n in (1, 2, 3) for k in range(1, 8)))),
    # libs/veil.lua counts these
    "veil": dict(
        out="sprites/places/veil", size=(112, 96), origin=(56, 48), wide=4, layers="back leaf",
        tags=[("oak", 4, 200), ("willow", 4, 200), ("roots", 4, 200), ("bramble", 4, 200), ("grass", 4, 200)]),
    # libs/veil.lua counts these
    "front": dict(
        out="sprites/places/front", size=(240, 340), origin=(120, 170), wide=5, layers="back leaf",
        tags=[("stands", 4, 200), ("hangs", 3, 200), ("snags", 2, 200)]),
    # libs/moss.lua counts these
    "moss": dict(
        out="sprites/places/moss", size=(64, 64), origin=(32, 32), wide=5, layers="back leaf",
        tags=[("clump", 8, 200), ("tassel", 4, 200), ("far", 4, 200), ("stone", 2, 200), ("far tassel", 2, 200), ("branch", 4, 200)]),
    # libs/thicket.lua counts these
    "thicket": dict(
        out="sprites/places/thicket", size=(256, 256), origin=(128, 232), wide=6, layers="back mid front",
        tags=[("great leaves", 3, 200), ("fronds", 2, 200), ("curled ferns", 3, 200), ("roots", 2, 200), ("mound", 2, 200), ("husk", 1, 200), ("shelves", 1, 200),
            ("ivy", 3, 200), ("hanging roots", 1, 200)]),
    # libs/brush.lua counts these
    "brush": dict(
        out="sprites/places/brush", size=(128, 128), origin=(64, 96), wide=6, layers="back leaf",
        tags=[("sprig", 4, 200), ("broad leaves", 2, 200), ("grass", 3, 200), ("fern", 2, 200), ("mushrooms", 2, 200), ("stone", 2, 200), ("fallen branch", 1, 200),
            ("root", 2, 200), ("heap", 3, 200), ("vine", 3, 200), ("thin roots", 2, 200), ("long leaves", 2, 200), ("bellflowers", 2, 200)]),
    "brush-sway": dict(
        out="sprites/places/brush-sway", size=(128, 128), origin=(64, 96), wide=15, script="brush", layers="back leaf",
        tags=each(120, 15, *("%s %d" % (k, n + 1) for k, count in (("sprig", 4), ("broad leaves", 2), ("grass", 3), ("fern", 2), ("vine", 3), ("thin roots", 2),
            ("long leaves", 2), ("bellflowers", 2)) for n in range(count))) + [("still", 10, 200)]),
    # libs/grove.lua counts these
    "grove": dict(
        out="sprites/places/grove", size=(192, 184), origin=(96, 112), wide=15, layers="back leaf bloom",
        tags=each(120, 15, "ferns 1", "ferns 2", "spires", "sapling", "tall caps 1", "tall caps 2")),
    "hanging": dict(
        out="sprites/places/hanging", size=(64, 72), origin=(32, 10),
        layers="inside light cage top", tags=each(180, 4, "pod", "cage")),
    "pods": dict(
        out="sprites/places/pods", size=(96, 64), origin=(48, 20), wide=4, script="hanging",
        layers="inside light cage top", tags=each(180, 4, *("swing %d" % n for n in range(-9, 10)))),
    "cagehalves": dict(
        out="sprites/places/cagehalves", size=(128, 72), origin=(64, 10), wide=8, script="hanging",
        layers="inside light cage top", tags=each(60, 16, "left", "right")),
    "bough": dict(
        out="sprites/places/bough", size=(152, 112), origin=(76, 22),
        layers="twig bough leaf", tags=each(200, 3, "snag", "wall")),
    "gates": dict(
        out="sprites/places/gates", size=(144, 144), origin=(72, 132),
        layers="hole wood reed", tags=each(200, 1, "sealed", "open", "tied", "broom", "board", "threads 1", "threads 2")),
    # libs/root.lua counts these
    "doorroots": dict(
        out="sprites/places/doorroots", size=(160, 144), origin=(44, 124), wide=5,
        layers="wood", tags=[("held", 1, 200)] + [(last + thing, n, ms) for last in ("low ", "high ") for thing, n, ms in (("alone", 1, 200), ("strains", 3, 90), ("falls", 8, 60))] + each(200, 1, "sprig", "dry sprig")),
    # libs/windfall.lua counts these
    "windfall": dict(
        out="sprites/places/windfall", size=(240, 184), origin=(120, 140), wide=4,
        layers="wood", tags=each(300, 1, "whole", "hit", "hit twice", "open", "lump 1", "lump 2", "lump 3", "bark 1", "bark 2", "twig 1", "twig 2", "splinter", "leaf")),
    # libs/obstacle.lua counts these
    "obstacles": dict(
        out="sprites/places/obstacles", size=(176, 160), origin=(88, 40), wide=8,
        layers="back wood moss", tags=each(200, 1, *(wood + thing for wood in ("", "grey ") for thing in (
            "log", "trunk", "stump 1", "stump 2", "stump 3", "swinging", "bole", "drifting"))) + each(120, 4, "leaf", "willow leaf")
        + [(wood + thing, n, 100) for wood in ("", "grey ") for thing, n in (("ram", 1), ("rollers", 4), ("hub", 1), ("wheel log", 1))]
        + [("flower", 3, 300), ("cap", 3, 200)]),
    # libs/obstacle.lua counts these
    "obstacles-moves": dict(
        out="sprites/places/obstacles-moves", size=(176, 160), origin=(88, 40), wide=8, script="obstacles", layers="back wood moss",
        tags=[("leaf", 12, 40), ("willow leaf", 12, 40), ("flower", 8, 40), ("cap", 7, 40)]),
    "shrine": dict(
        out="sprites/shrine/lantern", size=(96, 128), origin=(68, 20), wide=9,
        layers="post plants rope inside weave", tags=each(200, 1, "post") + each(120, 9, "empty", "dim", "lit 1", "lit 2", "lit 3", "lit 4")),
    "cradle": dict(
        out="sprites/cradlewood/cradle", size=(96, 100), origin=(48, 16),
        layers="inside weave rim knot", tags=each(200, 1, "tied", "open")),
}
for place in PLACES.values():
    place["with"] = "swamp"
for name in ("doorroots", "windfall"):
    PLACES[name]["with"] = "swamp strands"
# the same for the three levels past the great tree, whose looks are in libs/looks.lua: most sheets hold three kits, one
# after another, for the Tangle, the Flagmead and the Rushes
KITS = ("tangle ", "meadow ", "reed ")
WILDS = {
    "flora": dict(wide=16, tags=each(120, 4, *(kit + "%s %d" % (k, n + 1) for kit in KITS for k, count in (
        ("lamp", 1), ("glow", 1), ("cap", 1), ("orchid", 1), ("leaves", 2), ("flower", 3), ("shoots", 3), ("stub", 1), ("sheaf", 1), ("edge", 2), ("cover", 2)) for n in range(count)))),
    "shelf": dict(wide=10, tags=each(200, 5, "twig", "flag", "rush", "root", "straw", "paper")),
    "trail": dict(wide=8, tags=each(120, 4, *("%s %d" % (k, n) for k in ("web", "grass", "blades", "rootlets") for n in (1, 2)))),
    "thorns": dict(wide=9, tags=each(200, 3, *("%s%s %d" % (kind, d, n) for kind in ("blackthorn ", "thistle ", "broken ") for d in ("floor", "ceiling", "wall") for n in (1, 2, 3)))),
    "blades": dict(wide=9, script="blades", tags=[(kit + thing, n, ms) for kit in KITS for thing, n, ms in (
        ("lash", 9, 60), ("lash above", 9, 60), ("reaper", 10, 80), ("stakes 1", 4, 120), ("stakes 2", 4, 120), ("chestnut", 5, 200), ("teasel", 1, 200))]),
    "obstacles": dict(wide=8, tags=[(kit + thing, n, 150) for kit in KITS for thing, n in (("log", 1), ("trunk", 1), ("stump 1", 1), ("stump 2", 1), ("stump 3", 1),
        ("swinging", 1), ("bole", 1), ("drifting", 1), ("leaf", 4), ("ram", 1), ("rollers", 4), ("hub", 1), ("wheel log", 1), ("flower", 3), ("cap", 3))]),
    "gates": dict(wide=6, tags=each(200, 2, "silk", "buds", "weed")),
    "hanging": dict(wide=8, script="hanging", tags=each(180, 4, *(kit + thing for kit in KITS for thing in ("pod", "cage")))),
    "bough": dict(wide=6, script="bough", tags=each(200, 3, *(kit + thing for kit in KITS for thing in ("snag", "wall")))),
}
WILDS = {k + "-wilds": {**PLACES[k], **v, "out": "sprites/places/%s-wilds" % k, "with": "swamp wilds" + (" " + k if k in ("thorns", "obstacles") else "")} for k, v in WILDS.items()}
PLACES.update(WILDS)
MOBS.update(PLACES)

# mobs that are only concepts so far. The cells are cut for looking at, not packed for the game
def concept(size, origin, layers, tags, wide=8, gif=4):
    return dict(out="", size=size, origin=origin, layers=layers, tags=tags, wide=wide, gif=gif, **{"with": "critters"})
CONCEPTS = {
    "bombardier-beetle": concept((240, 100), (160, 88), "jet legsFar pod mouth belly chest shell head feelers legsNear eye", wide=4, tags=
        [("walk", 6, 90), ("aim", 5, 120), ("fire", 5, 90)]),
    "mole-cricket": concept((230, 210), (115, 122), "earth legsFar tail abdomen wings handFar chest feelers head cap eye lamp legsNear hand clods",
        [("ridge", 6, 90), ("lamp", 3, 140), ("burst", 4, 80), ("dazzled", 4, 200), ("walk", 6, 80), ("dig", 3, 110),
         ("swim", 6, 70), ("leap", 11, 60), ("splash", 4, 80)]),
    "grass-snake": concept((320, 180), (140, 168), "body tongue jaw head eye flowers",
        [("sway", 6, 150), ("draw back", 2, 160), ("strike", 3, 80), ("play dead", 4, 260), ("slide", 6, 90)]),
    "water-shrew": concept((200, 90), (100, 78), "tail legsFar body jaw head face whiskers eye legsNear shell fly",
        [("run", 8, 45), ("sniff", 4, 130), ("bite", 3, 90), ("eat", 4, 120), ("tuck", 4, 90), ("whirl", 6, 35), ("dizzy", 4, 130)]),
    "sundew": concept((190, 130), (95, 122), "back stalks pads hairs drops",
        [("open", 6, 160), ("fold", 5, 180), ("shut", 2, 400), ("unfold", 3, 200)]),
    "whirligig-beetle": concept((100, 72), (50, 46), "wake legs under shell head eye",
        [("circle", 4, 110), ("fast", 4, 50), ("scattered", 4, 90)]),
    "backswimmer": concept((150, 140), (75, 68), "oarFar hull belly head eye legs oarNear drops",
        [("hang", 6, 130), ("strike", 4, 80), ("fall", 3, 120)]),
    "water-tiger": concept((170, 180), (80, 12), "fan legsFar body legsNear head eye jaws",
        [("hang", 6, 170), ("open", 2, 220), ("swing", 3, 80), ("locked", 4, 160)]),
    "leech": concept((130, 76), (65, 68), "body suckers",
        [("loop", 6, 130), ("feel", 4, 160), ("reach", 2, 120), ("drink", 4, 220), ("roll", 4, 110)]),
    "crayfish": concept((240, 136), (122, 104), "clawFar legsFar tail shell feelers eye legsNear clawNear",
        [("walk", 6, 100), ("open", 2, 150), ("snip", 2, 90), ("flick", 3, 80), ("on its back", 4, 130)]),
    "stickleback": concept((150, 140), (75, 70), "nest lights tail spines body fins face eye drops",
        [("swim", 6, 100), ("leap", 6, 90), ("nest", 4, 200)]),
    "crested-newt": concept((210, 130), (112, 122), "crest legsFar body head eye legsNear poison",
        [("strut", 8, 95), ("rear", 3, 110), ("sway", 6, 140), ("poison", 6, 160)]),
    "horsefly": concept((150, 120), (72, 62), "wingFar abdomen legsFar chest legsNear beak head eye wingNear",
        [("circle", 4, 30), ("look", 4, 60), ("whine", 2, 60), ("dive", 2, 30), ("stuck", 4, 90)]),
    "mayfly": concept((130, 110), (70, 60), "tails wingFar body legs head eye wingNear",
        [("rise", 6, 70), ("bounced", 3, 90), ("drift", 4, 180)]),
    "caddisfly-larva": concept((160, 66), (68, 58), "door larva head eye hand case goods light bell",
        [("peek", 6, 200), ("walk", 6, 110), ("hide", 3, 90), ("shut", 2, 300)]),
    "pond-turtle": concept((240, 180), (118, 112), "legsFar tail neck head eye under shell garden legsNear",
        [("bask", 4, 300), ("walk", 8, 120), ("tuck", 2, 180), ("swim", 6, 130), ("dive", 3, 140)]),
    "bullfrog": concept((520, 290), (170, 262), "armFar footFar body sac jaw tongue head haunch eye crown arm", wide=4, gif=2, tags=
        [("afloat", 4, 350), ("sit", 4, 260), ("swell", 4, 180), ("lash", 3, 70)]),
    "water-scorpion": concept((400, 260), (160, 206), "armFar legsFar tail back cover chest head eye legsNear thorn arm", wide=4, gif=2, tags=
        [("hide", 4, 300), ("guard", 4, 160), ("raise", 2, 120), ("stroke", 2, 60), ("spent", 4, 180)]),
    "dragonfly": concept((330, 200), (185, 118), "wingsFar tail chest light legs head eye wingsNear shell", wide=4, gif=2, tags=
        [("hover", 4, 40), ("dive", 4, 40), ("carry", 4, 40), ("empty shell", 1, 800)]),
    "flying-squirrel": dict(concept((230, 190), (125, 160), "tail skinFar body skinNear limbs head nut",
        [("glide", 6, 90), ("throw", 4, 150), ("asleep", 4, 350), ("sprout", 5, 130)]), **{"with": "critters sheet"}),
    "barn-owl": dict(concept((300, 230), (150, 205), "tail wingFar legs body wingNear head face",
        [("fly", 6, 90), ("listen", 6, 260), ("strike", 3, 110)], wide=6, gif=3), **{"with": "critters sheet"}),
    "spider-pair": concept((400, 480), (200, 200), "legsFar belly chest eyes thorns legsNear gift", wide=6, gif=2, tags=
        [("she waits", 4, 260), ("she raises", 2, 160), ("she stabs", 2, 80), ("he runs", 8, 55), ("he pounces", 2, 90), ("he is stuck", 4, 110)]),
}
# the heron: one script, and a sprite for each of her moves
HERON = "wingFar legFar tail body glow legNear neck plumes wing crest bill head eye fx"
for move, tags in {
    "heron": [("stand", 4, 380), ("step", 4, 220)],
    "heron-stab": [("still", 1, 700), ("fold", 2, 160), ("draw back", 1, 220), ("stab", 2, 50), ("stuck", 4, 190), ("free", 2, 150)],
    "heron-stomp": [("stand", 1, 300), ("lift", 2, 110), ("hold", 3, 170), ("slam", 1, 90), ("wave", 4, 100)],
    "heron-gust": [("open", 3, 150), ("beat", 8, 75)],
    "heron-sweep": [("raise", 2, 200), ("reach", 1, 160), ("sweep", 4, 75), ("fold", 1, 160)],
    "heron-canopy": [("open", 2, 150), ("night", 5, 320)],
    "heron-lure": [("drop", 5, 170), ("wait", 3, 380)],
    "heron-shake": [("shake", 6, 60), ("settle", 2, 240)],
    "heron-take-off": [("crouch", 2, 190), ("leap", 3, 95)],
    "heron-fly-by": [("fly", 6, 95)],
    "heron-feathers": [("shed", 6, 95)],
    "heron-dive": [("turn", 2, 170), ("fall", 4, 55)],
}.items():
    CONCEPTS[move] = dict(concept((920, 850), (330, 825), HERON, tags, wide=4, gif=1), script="heron")
# the stoat, in the same way; what she fights with also in her winter coat, a fifth faster
STOAT = {
    "stoat": [("look", 4, 260), ("run", 8, 40)],
    "stoat-dash": [("wind up", 3, 70), ("dash", 3, 35), ("skid", 2, 90)],
    "stoat-wall": [("climb", 4, 35), ("cling", 2, 90), ("kick", 2, 45)],
    "stoat-dodge": [("back", 5, 40), ("under", 3, 50)],
    "stoat-slash": [("paw", 2, 65), ("other paw", 2, 65), ("teeth", 3, 80)],
    "stoat-flurry": [("hang", 4, 130), ("spin", 4, 35), ("land", 2, 130)],
    "stoat-pounce": [("crouch", 1, 200), ("leap", 4, 60), ("land", 2, 110)],
    "stoat-wheel": [("tuck", 1, 160), ("roll", 8, 30)],
    "stoat-burrow": [("dive", 3, 45), ("tail", 4, 130), ("peek", 2, 130), ("burst", 1, 140)],
    "stoat-dig": [("dig", 4, 45)],
    "stoat-dance": [("dance", 10, 75)],
}
STOAT.update({n.replace("stoat", "stoat-white", 1): [(t, k, ms * 4 // 5) for t, k, ms in tags] for n, tags in STOAT.items()})
STOAT.update({
    "stoat-bow": [("bow", 3, 150), ("hold", 1, 700)],
    "stoat-winter": [("change", 7, 90), ("white", 1, 700)],
    "stoat-tired": [("pant", 4, 130)],
    "stoat-asleep": [("sleep", 4, 450)],
})
for move, tags in STOAT.items():
    CONCEPTS[move] = dict(concept((400, 260), (210, 210), "tail legsFar body legsNear jaw head face eye cage fx", tags, wide=4, gif=2), script="stoat")
# what each mob in the game can do that no real animal can: drawn around the mob, whose own script comes first. For
# looking at: whoever builds a power in libs/ picks what to pack for the game
def power(mob, size, origin, layers, tags, gif=3):
    return dict(concept(size, origin, layers, tags, gif=gif), script="powers/" + mob, **{"with": "critters powers/kit " + {
        "newt": "crested-newt", "whirligig": "whirligig-beetle", "snake": "grass-snake"}.get(mob, mob)})
CONCEPTS.update({
    "newt-partner": power("newt", (372, 160), (112, 148), "back crest legsFar body head eye legsNear fire",
        [("call", 3, 120), ("she rises", 4, 120), ("dance", 8, 130), ("join", 4, 100), ("alone", 4, 150)]),
    "leech-frog": power("leech", (130, 100), (65, 90), "body suckers light",
        [("full", 4, 90), ("take shape", 5, 110), ("sit", 4, 160), ("hop", 6, 75), ("give back", 4, 130)]),
    "mayfly-day": power("mayfly", (140, 130), (72, 74), "sun tails wingFar body legs head eye wingNear",
        [("dawn", 4, 70), ("noon", 4, 70), ("dusk", 4, 70), ("spend the day", 6, 130), ("night", 6, 150)]),
    "whirligig-well": power("whirligig", (270, 130), (135, 96), "behind well front",
        [("ring", 6, 90), ("open", 4, 90), ("well", 6, 70), ("close", 3, 100)]),
    "horsefly-thief": power("horsefly", (170, 140), (86, 66), "ring wingFar abdomen legsFar chest legsNear beak head eye going wingNear",
        [("drink", 6, 110), ("full", 6, 50), ("let go", 4, 90)]),
    "snake-skin": power("snake", (520, 190), (140, 178), "skin snake", gif=2, tags=
        [("dead", 2, 400), ("slip out", 5, 130), ("get up", 2, 130), ("sway", 6, 150), ("strike", 1, 300), ("crumple", 4, 130)]),
    "fly-mirage": power("fly", (170, 110), (85, 56), "others fly light",
        [("scatter", 3, 60), ("three", 16, 55), ("gone", 4, 90)], gif=4),
    "beetle-blows": power("beetle", (150, 96), (44, 86), "legsFar belly wings feelers head eye neck shell spots legsNear blow", gif=4, tags=
        [("guard", 2, 200), ("one", 3, 150), ("two", 3, 150), ("three", 3, 150), ("full", 1, 200), ("give back", 5, 80)]),
    "skater-wave": power("skater", (290, 150), (130, 134), "water skater foam",
        [("lift", 4, 120), ("ride", 8, 90), ("break", 4, 100)]),
    "bagling-dream": power("bagling", (170, 160), (54, 72), "thread bag silk body feelers head eyes arm dream",
        [("sleep", 4, 260), ("dream", 4, 180), ("flutter", 8, 90), ("wake", 3, 200)]),
})
for name, mob in CONCEPTS.items():
    mob["out"] = "concept/mobs/sprites/" + name
MOBS.update(CONCEPTS)
# for the game, only what the power adds to its picture: the game draws the mob itself
for name, concept_of, layer in [("snake-husk", "snake-skin", "skin"), ("sky-well", "whirligig-well", "well"), ("moth-dream", "bagling-dream", "dream")]:
    MOBS[name] = dict(MOBS[concept_of], layers=layer, out="sprites/enemies/" + name, gif=None)
# the sheets libs/mob.lua draws from. Those that are concepts are in the game as they are: they are copied to sprites/enemies
IN_GAME = ["caterpillar", "mole-cricket", "water-shrew", "horsefly", "mayfly", "crested-newt", "leech", "whirligig-beetle", "grass-snake",
    "leech-frog", "newt-partner", "mayfly-day", "beetle-blows", "horsefly-thief", "skater-wave", "snake-husk", "sky-well", "moth-dream"]

def blank(path, w, h, layers, ms, tags, cels=None):
    text = lambda s: struct.pack("<H", len(s)) + s.encode()
    chunk = lambda kind, d: struct.pack("<IH", len(d) + 6, kind) + d
    pixels, body = zlib.compress(b"\0" * (w * h * 4)), b""
    for f, d in enumerate(ms):
        c = []
        if f == 0:
            c = [chunk(0x2004, struct.pack("<HHHHHHB3x", 3, 0, 0, 0, 0, 0, 255) + text(n)) for n in layers]
            c.append(chunk(0x2018, struct.pack("<H8x", len(tags)) + b"".join(
                struct.pack("<HHB8x3sx", a, b, 0, b"\x60\x90\xc0") + text(n) for n, a, b in tags)))
        c += [chunk(0x2005, struct.pack("<HhhBH7x", i, 0, 0, 255, 2) + struct.pack("<HH", w, h) + (cels[f * len(layers) + i] if cels else pixels)) for i in range(len(layers))]
        c = (len(c), b"".join(c))
        body += struct.pack("<IHHH2xI", len(c[1]) + 16, 0xF1FA, c[0], d, 0) + c[1]
    head = struct.pack("<IHHHHHIHIIB3xHBB", 128 + len(body), 0xA5E0, len(ms), w, h, 32, 1, 100, 0, 0, 0, 0, 1, 1)
    with open(path, "wb") as out:
        out.write(head.ljust(128, b"\0") + body)

def run(cwd, *args):
    r = subprocess.run([APP, "-b", *args], cwd=cwd, stdin=subprocess.DEVNULL, capture_output=True, text=True, timeout=300)
    return r.stdout + r.stderr

def pack(tmp, name, files, out, mob, keys, joins, count, marks):
    for i, f in enumerate(files): # under short names, so that the list of pictures comes out in this order
        os.rename(f, os.path.join(tmp, "%03d.ase" % i))
    run(tmp, *("%03d.ase" % i for i in range(len(files))), "--trim", "--shape-padding", "1", "--sheet", out + ".png", "--sheet-type", "rows", "--sheet-width", str(mob.get("across", 4096)), "--data", "sheet.json", "--format", "json-array")
    with open(os.path.join(tmp, "sheet.json")) as f:
        frames = json.load(f)["frames"]
    def place(f):
        doc, _, n = f["filename"][:-4].partition(" ")
        return int(doc), int(n or 0)
    frames.sort(key=place)
    rows = mob.get("rows", 1)
    assert len(frames) == count * rows and not any(f["rotated"] for f in frames), name + ": the sheet lacks frames"
    with open(out + ".lua", "w") as lua:
        lua.write("-- written by tools/spriteGen/build.py, read by libs/figure.lua\nreturn {\n  count = %d, ox = %d, oy = %d,\n  tags = { -- name, first key, keys, first picture, pictures, once\n" % (count, *mob["origin"]))
        for tag, (at, n, first, drawn, once) in keys.items():
            lua.write('    { "%s", %d, %d, %d, %d, %s },\n' % (tag, at + 1, n, first, drawn, "true" if once else "false"))
        lua.write("  },\n  joins = {" + ", ".join('["%s>%s"] = %d' % (j["a"], j["b"], j["at"]) for j in joins) + "}, joined = %d,\n  at = { -- each picture's place in the sheet, and its corner in its cell\n" % JOIN)
        for f in frames:
            a, b = f["frame"], f["spriteSourceSize"]
            lua.write("    %d,%d,%d,%d,%d,%d,\n" % (a["x"], a["y"], a["w"], a["h"], b["x"], b["y"]))
        lua.write("  },\n")
        if marks:
            assert len(marks) == count, name + ": some pictures have no marks"
            lua.write("  marks = { " + ", ".join("{ " + ", ".join(map(str, m)) + " }" for m in marks) + " },\n")
        lua.write("}\n")
    with open(out + ".png", "rb") as png:
        print(name, count, "frames x", rows, "from", sum(k[1] for k in keys.values()), "keys, sheet %dx%d" % struct.unpack(">II", png.read(24)[16:]))

NODE = shutil.which("node")
# LibreSprite's app, as far as kit.js uses it
STAND_IN = """var CELS = {}, app = { activeSprite: {
  layer: function (l) { return { cel: function (i) { return { image: { putImageData: function (d) { CELS[i + "," + l] = Buffer.from(d); } } }; } }; },
  saveAs: function (name) {
    var out = [], none = Buffer.alloc(W * H * 4), n = 0, i, l;
    for (i in CELS) n = Math.max(n, parseInt(i) + 1);
    for (i = 0; i < n; i++) for (l = 0; l < LAYERS.length; l++) { var z = require("zlib").deflateSync(CELS[i + "," + l] || none), s = Buffer.alloc(4); s.writeUInt32LE(z.length); out.push(s, z); }
    require("fs").writeFileSync(name + ".cels", Buffer.concat(out));
  } } };
"""

def drawn(tmp, mob, name, ms, tags, more):
    """one run of LibreSprite over these frames, in a folder of its own"""
    here, layers = os.path.dirname(os.path.abspath(__file__)), mob["layers"].split()
    os.makedirs(tmp, exist_ok=True)
    blank(os.path.join(tmp, "blank.ase"), *mob["size"], layers, ms, tags)
    with open(os.path.join(tmp, "draw.js"), "w") as js:
        js.write("var W = %d, H = %d, OX = %d, OY = %d, LAYERS = %s, NAME = \"%s\";\nvar %s;\n" % (*mob["size"], *mob["origin"], layers, name, more))
        for part in ["kit.js"] + [w + ".js" for w in mob.get("with", "").split()] + [mob.get("script", name) + ".js"]:
            with open(os.path.join(here, part)) as f:
                js.write(f.read())
    saved = ["less%d.ase" % i for i in range(mob.get("rows", 1) - 1, 0, -1)] + ["sprite.ase"]
    if NODE: # the same script, many times as fast; LibreSprite's own files all the same
        with open(os.path.join(tmp, "draw.js")) as js, open(os.path.join(tmp, "node.js"), "w") as fast:
            fast.write(STAND_IN + js.read())
        r = subprocess.run([NODE, "node.js"], cwd=tmp, capture_output=True, text=True, timeout=300)
        log = r.stdout + r.stderr
        for f in saved if r.returncode == 0 else []:
            with open(os.path.join(tmp, f + ".cels"), "rb") as raw:
                d, at, cels = raw.read(), 0, []
            while at < len(d):
                n = struct.unpack_from("<I", d, at)[0]
                cels.append(d[at + 4:at + 4 + n])
                at += 4 + n
            blank(os.path.join(tmp, f), *mob["size"], layers, ms, tags, cels)
    else:
        log = run(tmp, "blank.ase", "--script", "draw.js")
    if os.environ.get("SHOW"):
        print(log)
    if "drew %d" % len(ms) not in log:
        sys.exit(name + ": the script did not draw its %d frames:\n%s" % (len(ms), log))
    for line in log.splitlines():
        if line.startswith("marks "):
            with open(os.path.join(tmp, "marks"), "w") as f:
                f.write(line[6:])
    return [os.path.join(tmp, f) for f in saved]

def tagged(tags):
    ms, at = [], []
    for tag, n, each, *_ in tags:
        at.append((tag, len(ms), len(ms) + n - 1))
        ms += [each] * n
    return ms, at

def build(name):
    mob = MOBS[name]
    (w, h), out = mob["size"], os.path.join(ROOT, mob["out"])
    ms, tags = tagged(mob["tags"])
    moving = len(mob["tags"][0]) > 3
    with tempfile.TemporaryDirectory() as tmp:
        if moving and not os.environ.get("KEYS"):
            files = move(tmp, name, mob, out)
        else:
            files = drawn(os.path.join(tmp, "keys"), mob, name, ms, tags, "TAGS = null")
        if os.environ.get("KEYS"):
            out = os.path.join(tempfile.gettempdir(), name + "-keys")
            run(tmp, files[-1], "--sheet", out + ".png", "--sheet-type", "rows", "--sheet-width", str(w * 6))
            print(out + ".png", len(ms), "keys")
            return
        shutil.copyfile(files[-1], out + ".ase")
        if moving:
            return
        run(tmp, *files, "--sheet", out + ".png", "--sheet-type", "rows", "--sheet-width", str(w * mob.get("wide", len(ms))))
        if mob.get("gif"):
            run(tmp, files[-1], "--scale", str(mob["gif"]), "--save-as", out + ".gif")
    if name in IN_GAME and name in CONCEPTS:
        shutil.copy(out + ".png", os.path.join(ROOT, "sprites/enemies", name + ".png"))
    if name in ("veil", "front"):
        spans(out, w, h)
    with open(out + ".png", "rb") as png:
        print(name, len(ms), "frames, sheet %dx%d" % struct.unpack(">II", png.read(24)[16:]))

# how far each frame reaches to the sides of its middle, in pixels of the sheet, for every 16 rows from the top (-1: nothing there)
def spans(out, w, h):
    raw = open(out + ".png", "rb").read()
    sw, sh, depth, kind = struct.unpack(">IIBB", raw[16:26])
    assert (depth, kind) == (8, 6), "the sheet isn't RGBA"
    at, data = 8, b""
    while at < len(raw):
        n, tag = struct.unpack(">I4s", raw[at:at + 8])
        data += raw[at + 8:at + 8 + n] if tag == b"IDAT" else b""
        at += n + 12
    data, rows, last, n = zlib.decompress(data), [], bytearray(sw * 4), sw * 4 + 1
    for y in range(sh):
        f, line = data[y * n], bytearray(data[y * n + 1:(y + 1) * n])
        for i in range(sw * 4):
            a, b, c = line[i - 4] if i > 3 else 0, last[i], last[i - 4] if i > 3 else 0
            p = a + b - c
            line[i] = (line[i] + (0, a, b, (a + b) // 2, min((abs(p - a), 0, a), (abs(p - b), 1, b), (abs(p - c), 2, c))[2])[f]) & 255
        rows.append(line[3::4])
        last = line
    with open(out + "-spans.lua", "w") as f:
        f.write("-- written by tools/spriteGen/build.py: how far each frame reaches to the sides, for every 16 rows of it\nreturn {\n")
        for y in range(0, sh, h):
            for x in range(0, sw, w):
                f.write("  { %s },\n" % ", ".join(str(max([max(w // 2 - i, i + 1 - w // 2) for r in rows[y + b:min(y + b + 16, y + h)] for i in range(w) if r[x + i]], default=-1)) for b in range(0, h, 16)))
        f.write("}\n")

def move(tmp, name, mob, out):
    """all the pictures between its keys, drawn by several LibreSprites side by side; and its keys. Gives the files of the keys"""
    keys, count, base, at = {}, 0, mob.get("base"), 0
    for tag, n, _, d in mob["tags"]:
        keys[tag] = (at, n, count + 1, abs(d), d < 0)
        at, count = at + n, count + abs(d)
    pairs = [(base, t) for t in keys if base and t != base and t not in mob.get("apart", "").split(", ")] + [tuple(j.split(">")) for j in mob.get("joins", [])]
    joins = []
    for a, b in pairs:
        (a, last), (b, first) = [(t.split("/") + [None])[:2] for t in (a, b)]
        joins.append({"a": a, "b": b, "at": count + 1, "to": keys[b][0] + int(first or 0), "n": JOIN, "from": keys[a][0] + (int(last) if last else keys[a][1] - 1 if keys[a][4] else 0)})
        count += JOIN
    more = "TAGS = %s, JOINS = %s" % (json.dumps([dict(at=k[0], keys=k[1], n=k[3], once=k[4]) for k in keys.values()]), json.dumps(joins))
    size = max(12, -(-count // PARTS))
    with ThreadPoolExecutor(PARTS) as pool:
        jobs = [pool.submit(drawn, os.path.join(tmp, "%02d" % i), mob, name, [30] * (min(count, a + size) - a), [], more + ", PART = [%d, %d]" % (a, a + size)) for i, a in enumerate(range(0, count, size))]
        whole = pool.submit(drawn, os.path.join(tmp, "keys"), mob, name, *tagged(mob["tags"]), "TAGS = null")
        files = [f for row in zip(*(j.result() for j in jobs)) for f in row] # a row after another
        plain = whole.result()
    marks = []
    for i in range(0, count, size):
        f = os.path.join(tmp, "%02d" % (i // size), "marks")
        if os.path.exists(f):
            with open(f) as noted:
                marks += json.load(noted)
    pack(tmp, name, files, out, mob, keys, joins, count, marks)
    return plain

# where each concept's frames are, for tools/mobConceptGen
with open(os.path.join(ROOT, "concept/mobs/sprites/cells.lua"), "w") as lua:
    lua.write("-- written by tools/spriteGen/build.py: each sheet's cell, its origin in it, frames across, and the first frame of each tag\nreturn {\n")
    for name, mob in CONCEPTS.items():
        first, at = [], 1
        for tag, n, ms in mob["tags"]:
            first.append('["%s"] = %d' % (tag, at))
            at += n
        lua.write('  ["%s"] = { w = %d, h = %d, ox = %d, oy = %d, wide = %d, tags = { %s } },\n' % (name, *mob["size"], *mob["origin"], mob["wide"], ", ".join(first)))
    lua.write("}\n")
# and for the game (libs/mob.lua), with how many frames each tag has and how long one lasts, in seconds
with open(os.path.join(ROOT, "sprites/enemies/cells.lua"), "w") as lua:
    lua.write("-- written by tools/spriteGen/build.py: each sheet's cell, its origin in it, frames across, and each tag's first frame, how many it has, and the seconds one lasts\nreturn {\n")
    for name in IN_GAME:
        mob, at, tags = MOBS[name], 1, []
        for tag, n, ms in mob["tags"]:
            tags.append('["%s"] = { %d, %d, %g }' % (tag, at, n, ms / 1000))
            at += n
        lua.write('  ["%s"] = { w = %d, h = %d, ox = %d, oy = %d, wide = %d, tags = { %s } },\n' % (name, *mob["size"], *mob["origin"], mob["wide"], ", ".join(tags)))
    lua.write("}\n")
for name in sys.argv[1:] or MOBS:
    build(name)
