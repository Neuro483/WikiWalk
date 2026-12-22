"""Сборка дорожки sound/claude_foley.stream: настоящие записи, разложенные по событиям новых сцен.
python -I tools/claude/foley_claude.py <папка с исходными записями> [--check]
Исходники перечислены в sound/claude-sources.md, все пики указаны до шины Actions (она ещё −10 дБ)."""
import subprocess, sys, pathlib, json
import numpy as np
from scipy.signal import butter, sosfilt, fftconvolve
import imageio_ffmpeg
FF = imageio_ffmpeg.get_ffmpeg_exe(); SR = 44100; LEN = 1040.65
ROOT = pathlib.Path(__file__).resolve().parents[2]; SND = pathlib.Path(sys.argv[1])
rng = np.random.default_rng(2046); mix = np.zeros((int(LEN * SR) + SR * 6, 2), np.float32); cues = []; cache = {}
db = lambda v: 10 ** (v / 20)


def src(name):
    if name not in cache:
        f = next(p for p in SND.iterdir() if p.stem == name and p.suffix != ".json")
        r = subprocess.run([FF, "-v", "error", "-i", str(f), "-f", "f32le", "-ac", "2", "-ar", str(SR), "-"], capture_output=True)
        x = np.frombuffer(r.stdout, np.float32).reshape(-1, 2).copy(); x -= x.mean(0); cache[name] = x
    return cache[name]


def band(x, lp=None, hp=None):
    if hp: x = sosfilt(butter(2, hp, "highpass", fs=SR, output="sos"), x, axis=0)
    if lp: x = sosfilt(butter(3, lp, "lowpass", fs=SR, output="sos"), x, axis=0)
    return x


IR = {}
def room(kind):
    """Хвост помещения: затухающий шум, у каждого места своя длина и глухота."""
    if kind not in IR:
        rt, dark, pre = dict(tunnel=(1.5, 2600, .012), hall=(2.8, 3600, .025), dome=(3.6, 3000, .035), yard=(.55, 4200, .030), bridge=(1.1, 1900, .040), box=(.16, 3000, .002), street=(.45, 5000, .020))[kind]
        n = int(rt * SR); t = np.arange(n) / SR; h = np.random.default_rng(len(kind)).standard_normal((n, 2)) * np.exp(-6.9 * t / rt)[:, None]
        h = band(h, lp=dark, hp=140); h[:int(pre * SR)] = 0; IR[kind] = (h / np.sqrt((h ** 2).sum(0))).astype(np.float32)
    return IR[kind]


def cut(name, at, dur, speed=1.0):
    x = src(name); a = int(at * SR); n = int(dur * speed * SR); y = x[a:a + n]
    if len(y) < 8: return np.zeros((8, 2), np.float32)
    if abs(speed - 1) > 1e-3:
        m = int(len(y) / speed); p = np.linspace(0, len(y) - 1, m); i = p.astype(int); f = (p - i)[:, None]; j = np.minimum(i + 1, len(y) - 1); y = y[i] * (1 - f) + y[j] * f
    return y.astype(np.float32).copy()


ENV = {}
def env(name, hop=256, hp=None):
    if (name, hp) not in ENV: x = np.abs(band(src(name), None, hp) if hp else src(name)).max(1); k = len(x) // hop; ENV[(name, hp)] = x[:k * hop].reshape(k, hop).max(1)
    return ENV[(name, hp)], hop


def hits(name, n, gap=.25, lead=.006, sort=False, hp=None):
    """Сильнейшие отдельные удары в записи."""
    e, hop = env(name, hp=hp); d = np.maximum(0, e - np.concatenate([[0] * 6, e[:-6]])); out = []
    for i in np.argsort(-d):
        t = i * hop / SR
        if all(abs(t - u) > gap for u in out): out.append(t)
        if len(out) >= n: break
    if sort: out.sort()
    return [max(0, t - lead) for t in out]


def loud(name, dur, rank=0):
    """Самое плотное окно нужной длины."""
    e, hop = env(name); w = max(1, int(dur * SR / hop)); c = np.convolve(e ** 2, np.ones(w), "valid"); used = []
    for i in np.argsort(-c):
        t = i * hop / SR
        if all(abs(t - u) > dur * .8 for u in used):
            used.append(t)
            if len(used) > rank: return t
    return used[-1] if used else 0


def put(t, name, at, dur, peak=None, rms=None, pan=0., speed=1., fi=.004, fo=.05, lp=None, hp=None, rev=None, wet=.25, pan2=None, shape=None):
    y = cut(name, at, dur, speed); y = band(y, lp, hp) if lp or hp else y; n = len(y); g = np.ones(n, np.float32)
    a, b = min(n, int(fi * SR)), min(n, int(fo * SR)); g[:a] *= np.sin(np.linspace(0, np.pi / 2, a)) ** 2; g[n - b:] *= np.cos(np.linspace(0, np.pi / 2, b)) ** 2
    if shape is not None: g *= np.interp(np.linspace(0, 1, n), np.linspace(0, 1, len(shape)), shape)
    y = y * g[:, None]; m = np.abs(y).max() + 1e-9
    k = db(peak) / m if peak is not None else db(rms) / (np.sqrt((y ** 2).mean()) + 1e-9); y = y * k
    if rms is not None: c = db(rms + 15); o = np.abs(y) > c; y = np.where(o, np.sign(y) * (c + c * .4 * np.tanh((np.abs(y) - c) / (c * .4))), y)   # одиночный треск не торчит из среды
    p = np.full(n, pan) if pan2 is None else np.linspace(pan, pan2, n); th = (p + 1) * np.pi / 4; mono = y.mean(1); w = .35 if pan2 is None else .15
    y = np.stack([(mono * (1 - w) + y[:, 0] * w) * np.cos(th) * 1.3, (mono * (1 - w) + y[:, 1] * w) * np.sin(th) * 1.3], 1)
    if rev: r = room(rev); z = np.stack([fftconvolve(y[:, c], r[:, c]) for c in (0, 1)], 1) * wet * 1.6; z[:n] += y * (1 - wet * .45); y = z
    s = int(t * SR); e = min(len(mix), s + len(y)); mix[s:e] += y[:e - s]
    cues.append((round(t, 3), name, round(at, 2), round(dur, 2), peak if peak is not None else f"rms {rms}", round(float(pan), 2), rev or "-"))


def bed(t0, t1, name, rms, at=0., fi=1., fo=1., **k):
    """Среда: запись зацикливается наплывами."""
    x = len(src(name)) / SR - at - .1; t = t0; sp = k.get("speed", 1.); step = max(2.5, min(x / sp - .3, 24.)); first = True
    while t < t1 - .05:
        d = min(step, t1 - t); last = t + d >= t1 - .05; put(t, name, at, d if last else d + 1.2 if (d + 1.2) * sp < x else d, rms=rms, fi=fi if first else 1.2, fo=fo if last else 1.2, **k); t += d; first = False


def grains(t0, t1, name, rate, peak, n=24, dur=.09, pan=(-.3, .3), pitch=(.8, 1.3), curve=None, **k):
    h = hits(name, n); c = int(rate * (t1 - t0)); u = np.sort(rng.random(c)); u = u if curve is None else np.interp(u, np.linspace(0, 1, len(curve)), curve)
    for v in u: put(t0 + (t1 - t0) * v, name, h[rng.integers(len(h))], dur, peak=peak + rng.uniform(-9, 0), pan=pan[0] + (pan[1] - pan[0]) * v + rng.uniform(-.15, .15), speed=rng.uniform(*pitch), fo=dur * .6, **k)


exec(compile((ROOT / "tools" / "claude" / "foley_cues.py").read_text(encoding="utf-8"), "foley_cues.py", "exec"))
mix = mix[:int(LEN * SR)]; pk = np.abs(mix).max(); print("peak %.1f dB" % (20 * np.log10(pk)), "cues", len(cues)); _m = np.abs(mix).max(1)
for _ in range(6): _i = int(_m.argmax()); print("  top %.2f s  %.1f dB" % (_i / SR, 20 * np.log10(_m[_i]))); _m[max(0, _i - SR * 2):_i + SR * 2] = 0
over = np.abs(mix) > db(-5); mix = np.where(over, np.sign(mix) * (db(-5) + (db(-2) - db(-5)) * np.tanh((np.abs(mix) - db(-5)) / (db(-2) - db(-5)))), mix).astype(np.float32)
if "--check" not in sys.argv:
    out = ROOT / "sound" / "claude_foley.stream"
    subprocess.run([FF, "-y", "-v", "error", "-f", "f32le", "-ac", "2", "-ar", str(SR), "-i", "-", "-c:a", "libvorbis", "-q:a", "3", "-f", "ogg", str(out)], input=mix.tobytes(), check=True)
    print(out.name, out.stat().st_size // 1024, "K")
(SND / "cues.json").write_text(json.dumps(cues, ensure_ascii=False), encoding="utf-8"); h = SR // 2; np.save(SND / "mix_rms.npy", np.sqrt((mix[:len(mix) // h * h].reshape(-1, h, 2) ** 2).mean((1, 2))))
