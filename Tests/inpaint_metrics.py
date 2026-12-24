"""Inpaint quality: hide known pixels, inpaint via iphoto-cli, compare with ground truth."""
import glob, os, subprocess, sys, tempfile, time
import cv2
import numpy as np

cli, cmt, ckpt, python, engine, lama, photo_dir = sys.argv[1:8]
engine_args = ["--engine", engine, "--checkpoint", lama if engine == "lama" else ckpt, "--cmt", cmt]

try:  # optional perceptual metric: pip install lpips
    import torch, lpips
    perceptual = lpips.LPIPS(net="alex", spatial=True, verbose=False)
except ImportError:
    perceptual = None
tmp = tempfile.mkdtemp(prefix="inpaint_suite_")
failures = 0


def check(ok, name, detail=""):
    global failures
    failures += not ok
    print("  %s: %s%s" % ("PASS" if ok else "FAIL", name, "" if ok else " — " + detail))


def psnr(a, b, region=None):
    diff = a.astype(np.float64) - b.astype(np.float64)
    mse = np.mean((diff if region is None else diff[region]) ** 2)
    return 100.0 if mse == 0 else 10 * np.log10(255.0 ** 2 / mse)


def ssim(a, b, region):
    a, b = (cv2.cvtColor(x, cv2.COLOR_BGR2GRAY).astype(np.float64) for x in (a, b))
    blur = lambda x: cv2.GaussianBlur(x, (11, 11), 1.5)
    ma, mb = blur(a), blur(b)
    va, vb, cov = blur(a * a) - ma * ma, blur(b * b) - mb * mb, blur(a * b) - ma * mb
    c1, c2 = (0.01 * 255) ** 2, (0.03 * 255) ** 2
    s = (2 * ma * mb + c1) * (2 * cov + c2) / ((ma * ma + mb * mb + c1) * (va + vb + c2))
    return float(np.mean(s[region]))


def ring_of(hole):
    grown = cv2.dilate(hole.astype(np.uint8), np.ones((31, 31), np.uint8)).astype(bool)
    return grown & ~hole


def kl(img, hole):
    """Brightness histogram inside the hole vs. its surroundings."""
    gray = cv2.cvtColor(img, cv2.COLOR_BGR2GRAY)
    p, q = (np.histogram(gray[r], bins=32, range=(0, 256))[0] + 1.0 for r in (hole, ring_of(hole)))
    p, q = p / p.sum(), q / q.sum()
    return float(np.sum(p * np.log(p / q)))


def synthetic():
    rng = np.random.default_rng(7)
    y, x = np.mgrid[0:512, 0:512].astype(np.float32)
    gradient = np.dstack([x / 2, y / 2, (x + y) / 4]).astype(np.uint8)
    stripes = np.dstack([np.where((x // 32) % 2 == 0, 200, 60)] * 3).astype(np.uint8)
    noise = cv2.GaussianBlur(rng.integers(0, 256, (512, 512, 3)).astype(np.uint8), (0, 0), 3)
    large = cv2.resize(gradient, (3000, 2000))
    large = cv2.add(large, rng.integers(0, 25, large.shape).astype(np.uint8))
    return [("gradient", gradient), ("stripes", stripes), ("texture", noise), ("highres", large)]


def external():
    dirs = [os.path.join(cmt, "samples", "test_img"), os.environ.get("INPAINT_IMAGES", "")]
    paths = sorted(p for d in dirs if d for p in glob.glob(os.path.join(d, "*")))
    images = [(os.path.basename(p), cv2.imread(p)) for p in paths]
    return [(n, i) for n, i in images if i is not None]


def masks(h, w):
    unit = min(h, w)
    blob = np.zeros((h, w), np.uint8)
    cv2.circle(blob, (w // 2, h // 2), unit // 8, 255, -1)
    stroke = np.zeros((h, w), np.uint8)
    cv2.line(stroke, (w // 6, h // 3), (w * 5 // 6, h * 2 // 3), 255, max(unit // 25, 3))
    thin = np.zeros((h, w), np.uint8)
    cv2.line(thin, (w // 6, h * 3 // 4), (w * 5 // 6, h // 4), 255, max(unit // 200, 2))
    return [("blob", blob), ("stroke", stroke), ("thin", thin)]


def lpips_hole(res, gt, mask):
    """Perceptual distance inside the hole, on a crop twice the mask size."""
    ys, xs = np.nonzero(mask)
    h, w = mask.shape
    side = max(2 * max(np.ptp(xs) + 1, np.ptp(ys) + 1), 256)
    cw, ch = min(side, w), min(side, h)
    x = min(max((xs.min() + xs.max() + 1 - cw) // 2, 0), w - cw)
    y = min(max((ys.min() + ys.max() + 1 - ch) // 2, 0), h - ch)
    scale = min(1.0, 1024 / max(cw, ch))
    size = (int(cw * scale), int(ch * scale))

    def tensor(im):
        small = cv2.resize(im[y:y + ch, x:x + cw], size, interpolation=cv2.INTER_AREA)
        return torch.from_numpy(small[..., ::-1].copy()).permute(2, 0, 1)[None].float() / 127.5 - 1

    with torch.no_grad():
        dist = perceptual(tensor(res), tensor(gt))[0, 0].numpy()
    hole = cv2.resize(mask[y:y + ch, x:x + cw], size, interpolation=cv2.INTER_NEAREST) > 0
    return float(dist[hole].mean())


def photos():
    return [(os.path.basename(p), cv2.imread(p)) for p in sorted(glob.glob(os.path.join(photo_dir, "*.png")))]


def photo_masks(h, w):
    small = np.zeros((h, w), np.uint8)
    cv2.circle(small, (w // 2, h // 2), min(h, w) // 25, 255, -1)
    return [("object", small)] + masks(h, w)


scores, targets = [], []
cases = [(n, g, masks, False) for n, g in synthetic() + external()] + [(n, g, photo_masks, True) for n, g in photos()]
for name, gt, make_masks, is_photo in cases:
    for kind, mask in make_masks(*gt.shape[:2]):
        case = "%s/%s" % (name, kind)
        hole = mask > 0
        damaged = gt.copy()
        damaged[hole] = (255, 0, 255)  # visible "object": any leftover is a failure
        src, msk, out = (os.path.join(tmp, f) for f in ("in.png", "mask.png", "out"))
        cv2.imwrite(src, damaged)
        cv2.imwrite(msk, mask)
        if os.path.exists(out + ".png"):
            os.remove(out + ".png")
        start = time.time()
        run = subprocess.run([cli, "inpaint", src, "--mask", msk, "--output", out, "--python", python]
                             + engine_args, capture_output=True, text=True)
        secs = time.time() - start
        res = cv2.imread(out + ".png")
        if run.returncode != 0 or res is None:
            check(False, case, run.stderr.strip()[-300:])
            continue
        if res.shape != gt.shape:
            check(False, case + " Größe", "%s statt %s" % (res.shape, gt.shape))
            continue
        mean_fill = gt.copy()
        mean_fill[hole] = gt[ring_of(hole)].mean(axis=0)
        ns = cv2.inpaint(damaged, mask, 3, cv2.INPAINT_NS)
        cmt_db, mean_db, ns_db = (psnr(x, gt, hole) for x in (res, mean_fill, ns))
        scores.append((cmt_db, mean_db, ns_db))
        if is_photo:
            targets.append((cmt_db - ns_db, secs, lpips_hole(res, gt, mask) if perceptual else 0.0))
        print("%-22s %5.1f%% Loch | PSNR Loch Modell %5.2f  Mean %5.2f  NS %5.2f | gesamt %5.2f | "
              "SSIM %.3f | KL %.3f | %.1fs" % (case, 100 * hole.mean(), cmt_db, mean_db, ns_db,
                                              psnr(res, gt), ssim(res, gt, hole), kl(res, hole), secs))
        outside = int(np.abs(res.astype(int) - damaged.astype(int))[~hole].max())
        check(outside <= 1, case + " außerhalb der Maske unverändert", "max. Abweichung %d" % outside)
        r, g, b = (res[..., i].astype(int) for i in (2, 1, 0))
        left = float(np.mean(((r > 180) & (b > 180) & (g < 90))[hole]))
        check(left < 0.05, case + " Objekt entfernt", "%.0f%% der Markierung übrig" % (100 * left))

if scores:
    cmt_avg, mean_avg, ns_avg = np.mean(scores, axis=0)
    print("\nMittel PSNR im Loch: Modell %.2f dB | Mean-Fill %.2f dB | Navier-Stokes %.2f dB"
          % (cmt_avg, mean_avg, ns_avg))
    check(cmt_avg >= mean_avg, "Modell im Mittel mindestens so gut wie Mean-Fill",
          "%.2f < %.2f dB" % (cmt_avg, mean_avg))
if targets:
    lead, secs, dist = np.array(targets).T
    print("\nZiele auf %d Foto-Fällen (%s):" % (len(targets), engine))
    check(lead.mean() >= 2.0, "mindestens 2 dB vor Navier-Stokes (%.2f dB)" % lead.mean(), "zu wenig")
    check(np.median(secs) <= 10.0, "Median je Bearbeitung höchstens 10 s (%.1f s)" % np.median(secs), "zu langsam")
    if perceptual:
        check(dist.mean() <= 0.30, "LPIPS im Loch höchstens 0,30 (%.3f)" % dist.mean(), "zu unähnlich")
    else:
        print("  SKIP: LPIPS (pip install lpips)")
else:
    print("\nSKIP: Foto-Ziele (keine Fotos gefunden)")
print("\nErgebnis: %d fehlgeschlagen" % failures)
sys.exit(1 if failures else 0)
