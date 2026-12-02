"""Clean images downloaded from ForgeGUI before they go into a game.

What it does to every PNG/JPG/WEBP it is given:
  1. Removes the green-screen fringe ForgeGUI leaves on edges
     (strips green tint, makes pure green pixels transparent).
  2. Crops to the visible content with a small padding.
  3. Deletes exact duplicate files.
  4. With --fill, also cuts the coloured fill out of a bar image
     (e.g. a red health bar) into <name>_fill.png. Only wide images
     (bars) get a fill; frames, slots and icons are left alone. so it can be scripted.
Then it re-checks every output and prints a report.
Exit code 0 and the line "FORGEGUI_CLEAN OK" mean every file passed.

Usage:
  python tools/forgegui_clean.py <file-or-folder> [...] [--out cleaned] [--fill]
Needs: pip install pillow numpy
"""
import argparse, hashlib, os, sys

try:
    import numpy as np
    from PIL import Image
except ImportError:
    sys.exit("Missing packages. Run: pip install pillow numpy  (then run this again)")

EXTS = (".png", ".jpg", ".jpeg", ".webp")
PAD = 4


def green_left(a):
    r, g, b, al = (a[..., i].astype(int) for i in range(4))
    return int(((g - np.maximum(r, b) > 40) & (al > 20)).sum())


def clean(img):
    a = np.array(img.convert("RGBA")).astype(int)
    r, g, b, al = a[..., 0], a[..., 1], a[..., 2], a[..., 3]
    # If the image has no transparency at all, key out a green background.
    if (al < 250).mean() < 0.01:
        bg = (g > 150) & (g - np.maximum(r, b) > 80)
        al = np.where(bg, 0, al)
    strong = (g - np.maximum(r, b) > 60) & (al > 0)
    al = np.where(strong, 0, al)
    spill = (g > np.maximum(r, b)) & (al > 0)
    g = np.where(spill, np.maximum(r, b), g)
    a[..., 1], a[..., 3] = g, al
    out = Image.fromarray(a.clip(0, 255).astype("uint8"), "RGBA")
    box = out.getchannel("A").point(lambda v: 255 if v > 20 else 0).getbbox()
    if box:
        out = out.crop((max(box[0] - PAD, 0), max(box[1] - PAD, 0),
                        min(box[2] + PAD, out.width), min(box[3] + PAD, out.height)))
    return out


def extract_fill(img):
    """Cut the most saturated colour block (the bar fill) out on its own."""
    if img.width < img.height * 2.2:  # only wide images are bars
        return None
    a = np.array(img).astype(int)
    ch, al = [a[..., 0], a[..., 1], a[..., 2]], a[..., 3]
    best = loose = None
    for c in range(3):  # find the strongest pure colour (red, green or blue fill)
        o1, o2 = [ch[k] for k in range(3) if k != c]
        m = (ch[c] > 110) & (ch[c] > 2 * o1) & (ch[c] > 2 * o2) & (al > 200)
        if best is None or m.sum() > best.sum():
            best = m
            loose = (ch[c] > 60) & (ch[c] > 1.6 * o1) & (ch[c] > 1.6 * o2) & (al > 200)
    if best.sum() < 200:
        return None
    ys, xs = np.where(best)
    x0, x1 = np.percentile(xs, 1), np.percentile(xs, 99)
    y0, y1 = np.percentile(ys, 1), np.percentile(ys, 99)
    box = (int(x0) + 6, int(y0) + 4, int(x1) - 6, int(y1) - 4)
    # an empty bar only has small coloured trims; a real fill covers its box
    if loose[box[1]:box[3], box[0]:box[2]].mean() < 0.5:
        return None
    if box[2] - box[0] < 10 or box[3] - box[1] < 4:
        return None
    return img.crop(box)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("paths", nargs="+")
    ap.add_argument("--out", default=None, help="output folder (default: <input folder>/cleaned)")
    ap.add_argument("--fill", action="store_true", help="also cut bar fills into <name>_fill.png")
    args = ap.parse_args()

    files = []
    for p in args.paths:
        if os.path.isdir(p):
            files += [os.path.join(p, f) for f in sorted(os.listdir(p)) if f.lower().endswith(EXTS)]
        elif p.lower().endswith(EXTS):
            files.append(p)
    if not files:
        sys.exit("No images found.")

    seen, failed, report = {}, 0, []
    for f in files:
        digest = hashlib.md5(open(f, "rb").read()).hexdigest()
        if digest in seen:
            report.append(f"SKIP duplicate  {f} (same as {seen[digest]})")
            continue
        seen[digest] = f
        out_dir = args.out or os.path.join(os.path.dirname(f) or ".", "cleaned")
        os.makedirs(out_dir, exist_ok=True)
        name = os.path.splitext(os.path.basename(f))[0]
        res = clean(Image.open(f))
        dst = os.path.join(out_dir, name + ".png")
        res.save(dst)
        outputs = [dst]
        if args.fill:
            fill = extract_fill(res)
            if fill is not None:
                fdst = os.path.join(out_dir, name + "_fill.png")
                fill.save(fdst)
                outputs.append(fdst)
        for o in outputs:
            chk = np.array(Image.open(o).convert("RGBA"))
            gl = green_left(chk)
            transparent = (chk[..., 3] < 10).any()
            ok = gl == 0 and (transparent or o.endswith("_fill.png"))
            failed += not ok
            report.append(f"{'PASS' if ok else 'FAIL'}  {o}  size={chk.shape[1]}x{chk.shape[0]}  "
                          f"green_px={gl}  transparent={'yes' if transparent else 'no'}")

    print("\n".join(report))
    if failed:
        print(f"FORGEGUI_CLEAN FAILED ({failed} file(s)) - fix these before importing")
        sys.exit(1)
    print("FORGEGUI_CLEAN OK")


if __name__ == "__main__":
    main()
