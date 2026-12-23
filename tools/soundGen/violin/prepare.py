# Makes the notes that libs/score.lua plays as a violin out of recordings of a real one:   python3 prepare.py IN OUT
# From VSCO 2 Community Edition (github.com/sgossner/VSCO-2-CE, CC0): Strings/Solo Violin/Arco Vib/*_p.wav as solo_<note>.wav and
# Strings/Violin Section/Trem/*_v1.wav as trem_<note>.wav, by the note that is heard. Needs ffmpeg.
# What rumbles under the note and hisses over it goes. Slow swells are evened out, as the score has its own, and so is every drift away
# from the note; the vibrato stays.
import array, glob, math, operator, os, subprocess, sys, wave
RATE, LONG = 44100, {"solo": 5.5, "trem": 4.5}
STEP = {"C": 0, "Db": 1, "D": 2, "Eb": 3, "E": 4, "F": 5, "Gb": 6, "G": 7, "Ab": 8, "A": 9, "Bb": 10, "B": 11}

def drift(a, f):  # every 10 ms, how far it is from f, as a ratio: its pitch over the third of a second around it
    times = max(1, round(300 * f / RATE))
    lag, found = times * RATE / f, []
    for at in range(0, len(a) - 900 - int(lag * 1.05) - 3, 441):
        here = a[at:at + 900]
        def like(k):
            there = a[at + k:at + k + 900]
            return sum(map(operator.mul, here, there)) / math.sqrt(sum(map(operator.mul, there, there)) + 1)
        r = {k: like(k) for k in range(int(lag * 0.965) - 1, int(lag * 1.035) + 3)}
        k = max(list(r)[1:-1], key=r.get)
        found.append((k + 0.5 * (r[k - 1] - r[k + 1]) / ((r[k - 1] - 2 * r[k] + r[k + 1]) or 1)) / lag)
    return [1 / (sum(found[max(0, i - 17):i + 18]) / len(found[max(0, i - 17):i + 18])) for i in range(len(found))]

for path in sorted(glob.glob(sys.argv[1] + "/*.wav")):
    kind, note = os.path.basename(path)[:-4].split("_")
    f = 440 * 2 ** ((STEP[note[:-1]] + 12 * int(note[-1]) - 57) / 12)
    cut = f"highpass=f={f * 0.75:.0f}:p=2,highpass=f={f * 0.75:.0f}:p=2,afftdn=nr=18:nf=-62:tn=1,lowpass=f=9000:p=2,lowpass=f=11000:p=2"
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-ac", "1", "-ar", str(RATE), "-f", "s16le", "-c:a", "pcm_s16le", "-af", cut + ",volume=16dB", "-"],
                         check=True, capture_output=True).stdout
    a = array.array("h", raw)
    hop, half = 1102, 11025
    total = [0.0]
    for x in a: total.append(total[-1] + x * x)
    loud = [math.sqrt((total[min(len(a), i + half)] - total[max(0, i - half)]) / (min(len(a), i + half) - max(0, i - half))) for i in range(0, len(a), hop)]
    top = max(loud)
    start = next(i for i, v in enumerate(loud) if v > 0.35 * top) * hop
    out = array.array("h")
    for i in range(start, min(len(a), start + int(LONG[kind] * RATE))):
        k, u = divmod(i, hop)
        level = loud[k] + (loud[min(k + 1, len(loud) - 1)] - loud[k]) * u / hop
        out.append(int(max(-32767, min(32767, a[i] * 3277 / max(level, 0.2 * top)))))
    off, straight, at = drift(out, f), array.array("h"), 1.0
    while at < min(len(out) - 3, len(off) * 441):
        k, u = int(at), at % 1
        p, b, c, d = out[k - 1:k + 3]
        straight.append(int(max(-32767, min(32767, b + 0.5 * u * (c - p + u * (2 * p - 5 * b + 4 * c - d + u * (3 * (b - c) + d - p)))))))
        at += 1 / off[int(at / 441)]
    w = wave.open(f"{sys.argv[2]}/{kind}_{note}.wav", "wb")
    w.setnchannels(1); w.setsampwidth(2); w.setframerate(RATE); w.writeframes(straight.tobytes()); w.close()
