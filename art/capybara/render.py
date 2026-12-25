import numpy as np, sys
from PIL import Image

# ---------- noise ----------
def hash3(ix, iy, iz):
    h = (ix * 374761393 + iy * 668265263 + iz * 2147483647) & 0xFFFFFFFF
    h = ((h ^ (h >> 13)) * 1274126177) & 0xFFFFFFFF
    return (h & 0xFFFF) / 65535.0
def vnoise(p):
    f = np.floor(p); t = p - f; i = f.astype(np.int64)
    u = t * t * (3 - 2 * t)
    acc = 0
    for dx in (0, 1):
        for dy in (0, 1):
            for dz in (0, 1):
                w = (u[..., 0] if dx else 1 - u[..., 0]) * (u[..., 1] if dy else 1 - u[..., 1]) * (u[..., 2] if dz else 1 - u[..., 2])
                acc = acc + w * hash3(i[..., 0] + dx, i[..., 1] + dy, i[..., 2] + dz)
    return acc
def fbm(p):
    return vnoise(p * 6.0) * 0.6 + vnoise(p * 13.0) * 0.3 + vnoise(p * 27.0) * 0.1

# ---------- sdf helpers ----------
def length(v): return np.sqrt((v * v).sum(-1))
def sd_ellipsoid(p, c, r):
    q = (p - c) / r
    k0 = length(q); k1 = length(q / r)
    return k0 * (k0 - 1.0) / np.maximum(k1, 1e-6)
def sd_sphere(p, c, r): return length(p - c) - r
def sd_rbox(p, c, b, r):
    q = np.abs(p - c) - (np.array(b) - r)
    return length(np.maximum(q, 0)) + np.minimum(np.max(q, -1), 0) - r
def smin(a, b, k):
    h = np.clip(0.5 + 0.5 * (b - a) / k, 0, 1)
    return b * (1 - h) + a * h - k * h * (1 - h)
def smax(a, b, k): return -smin(-a, -b, k)
def rotx(p, a):
    c, s = np.cos(a), np.sin(a)
    return np.stack([p[..., 0], c * p[..., 1] - s * p[..., 2], s * p[..., 1] + c * p[..., 2]], -1)
def sd_torus_xz(p, c, R, r, sx=1.0, sz=1.0, tilt=0.0, sy=1.0):
    q = rotx(p - c, tilt)
    qx = q[..., 0] / sx; qz = q[..., 2] / sz
    d = np.sqrt(qx * qx + qz * qz) - R
    return np.sqrt(d * d + (q[..., 1] / sy) ** 2) * min(1.0, sy) - r

FUR, FUR_D, BAND, BAND2, EYE, NOSE, BLUSH, BELLY, WHITE, PAW = range(10)

def sd_capsule(p, a, b, r):
    pa = p - a; ba = b - a
    h = np.clip((pa @ ba) / (ba @ ba), 0, 1)
    return length(pa - h[..., None] * ba) - r

ARM_R = [np.array(v, float) for v in ((0.72, -0.55, 0.3), (1.45, -0.45, 0.72), (1.42, 0.12, 0.92))]
ARM_L = [np.array(v, float) for v in ((-0.78, -0.7, 0.1), (-0.62, -1.15, 0.62), (-0.18, -1.12, 0.92))]

def scene(p, want_mat=False):
    body = sd_ellipsoid(p, np.array([0, -1.3, -0.35]), np.array([1.08, 1.15, 0.98]))
    skull = sd_ellipsoid(p, np.array([0, 0.42, -0.05]), np.array([0.92, 0.82, 0.95]))
    muzzle = sd_rbox(p, np.array([0, 0.12, 0.8]), (0.62, 0.48, 0.6), 0.36)
    head = smin(skull, muzzle, 0.35)
    fur = smin(body, head, 0.45)
    for sx in (-1, 1):
        ear = sd_ellipsoid(p, np.array([0.56 * sx, 1.17, -0.42]), np.array([0.24, 0.2, 0.13]))
        fur = smin(fur, ear, 0.08)
    # arms: raised waving arm (viewer left) and arm across the belly
    arms = 1e9
    for A in (ARM_R, ARM_L):
        arms = np.minimum(arms, smin(sd_capsule(p, A[0], A[1], 0.2), sd_capsule(p, A[1], A[2], 0.18), 0.06))
    bicep = sd_ellipsoid(p, np.array([1.1, -0.42, 0.55]), np.array([0.25, 0.2, 0.22]))
    arms = smin(arms, bicep, 0.08)
    fur = smin(fur, arms, 0.12)
    paws = np.minimum(sd_ellipsoid(p, ARM_R[2] + np.array([0, 0.05, 0]), np.array([0.22, 0.2, 0.2])), sd_sphere(p, ARM_L[2], 0.2))
    # feet
    for sx in (-1, 1):
        foot = sd_ellipsoid(p, np.array([0.5 * sx, -2.35, 0.25]), np.array([0.3, 0.17, 0.36]))
        fur = smin(fur, foot, 0.1)
    for sx in (-1, 1):
        dent = sd_ellipsoid(p, np.array([0.13 * sx, 0.53, 1.35]), np.array([0.065, 0.03, 0.07]))
        fur = smax(fur, -dent, 0.03)
    mq = p - np.array([0, 0.16, 1.42])
    mouth = sd_torus_xz(np.stack([mq[..., 0], mq[..., 2], mq[..., 1]], -1), np.zeros(3), 0.22, 0.04, 1.0, 1.0, 0)
    mouth = np.where(p[..., 1] < 0.08, mouth, 1.0)
    fur = smax(fur, -mouth, 0.025)
    d = fur + (fbm(p) - 0.5) * 0.012
    eyes = np.minimum(sd_sphere(p, np.array([-0.42, 0.74, 0.66]), 0.145), sd_sphere(p, np.array([0.42, 0.74, 0.66]), 0.145))
    glints = np.minimum(sd_sphere(p, np.array([-0.38, 0.8, 0.79]), 0.042), sd_sphere(p, np.array([0.47, 0.8, 0.79]), 0.042))
    nose = sd_ellipsoid(p, np.array([0, 0.5, 1.28]), np.array([0.22, 0.07, 0.1]))
    band = sd_torus_xz(p, np.array([0, 1.1, -0.08]), 0.62, 0.08, 1.0, 1.03, 0.18, 1.6)
    ax = ARM_R[2] - ARM_R[1]; ax = ax / np.linalg.norm(ax)
    q = p - (ARM_R[1] + (ARM_R[2] - ARM_R[1]) * 0.62)
    along = q @ ax; radial = length(q - along[..., None] * ax)
    wrist = np.sqrt((radial - 0.19) ** 2 + (along / 1.5) ** 2) - 0.06
    band = np.minimum(band, wrist) + (fbm(p * 1.3) - 0.5) * 0.01
    D = np.minimum(np.minimum(np.minimum(d, eyes), np.minimum(nose, band)), np.minimum(glints, paws))
    if not want_mat:
        return D
    m = np.full(p.shape[:-1], FUR)
    m = np.where(paws <= D + 1e-4, PAW, m)
    m = np.where(nose <= D + 1e-4, NOSE, m)
    m = np.where(eyes <= D + 1e-4, EYE, m)
    m = np.where(glints <= D + 1e-4, WHITE, m)
    m = np.where(band <= D + 1e-4, BAND, m)
    return D, m

def normal(p):
    e = 1e-3
    ex = np.array([e, 0, 0]); ey = np.array([0, e, 0]); ez = np.array([0, 0, e])
    n = np.stack([scene(p + ex) - scene(p - ex), scene(p + ey) - scene(p - ey), scene(p + ez) - scene(p - ez)], -1)
    return n / np.maximum(length(n)[..., None], 1e-9)

def march(ro, rd, maxd=12):
    t = np.zeros(rd.shape[:-1]); hit = np.zeros_like(t, bool); alive = np.ones_like(t, bool)
    for _ in range(160):
        idx = np.where(alive)[0]
        if len(idx) == 0: break
        p = ro[idx] + rd[idx] * t[idx, None]
        d = scene(p)
        t[idx] += d * 0.9
        h = d < 1e-3
        hit[idx[h]] = True
        alive[idx[h | (t[idx] > maxd)]] = False
    return t, hit

def soft_shadow(p, l, k=10):
    res = np.ones(p.shape[0]); t = np.full(p.shape[0], 0.03)
    for _ in range(48):
        d = scene(p + l * t[:, None])
        res = np.minimum(res, k * d / t)
        t += np.clip(d, 0.02, 0.25)
    return np.clip(res, 0, 1)

def ao(p, n):
    occ = 0; sca = 1.0
    for i in range(5):
        h = 0.02 + 0.1 * i
        occ += (h - scene(p + n * h)) * sca; sca *= 0.75
    return np.clip(1 - 2.2 * occ, 0, 1)

def render(S, out, bg_top, bg_bot, cam=(3.3, 1.5, 5.2), target=(0.15, -0.45, 0.3), fov=0.40, shift=(0, 0)):
    ys, xs = np.mgrid[0:S, 0:S]
    u = (xs + 0.5) / S * 2 - 1 + shift[0]; v = 1 - (ys + 0.5) / S * 2 + shift[1]
    ro = np.array(cam, float); ta = np.array(target, float)
    fw = ta - ro; fw /= np.linalg.norm(fw)
    rt = np.cross(fw, [0, 1, 0]); rt /= np.linalg.norm(rt); up = np.cross(rt, fw)
    rd = fw[None] + (u.reshape(-1, 1) * rt + v.reshape(-1, 1) * up) * fov
    rd /= length(rd)[:, None]
    ro_a = np.broadcast_to(ro, rd.shape)
    t, hit = march(ro_a, rd)
    # background
    g = (ys.reshape(-1) / S)[:, None]
    col = np.array(bg_top) * (1 - g) + np.array(bg_bot) * g
    idx = np.where(hit)[0]
    p = ro + rd[idx] * t[idx, None]
    D, m = scene(p, True)
    n = normal(p)
    base = np.zeros((len(idx), 3))
    pal = {FUR: (0.72, 0.49, 0.31), BAND: (0.96, 0.42, 0.36), EYE: (0.10, 0.07, 0.06), NOSE: (0.42, 0.26, 0.18), WHITE: (1.0, 1.0, 1.0), PAW: (0.64, 0.43, 0.28)}
    for k, c in pal.items(): base[m == k] = c
    # fur tone variation: lighter muzzle/belly, darker top
    fm = (m == FUR)
    muz = np.clip((p[:, 2] - 0.65) * 1.6, 0, 1) * np.clip((0.55 - p[:, 1]) * 2.0 + 0.6, 0, 1)
    base[fm] = base[fm] * (1 - 0.25 * muz[fm, None]) + np.array([0.86, 0.68, 0.50]) * 0.25 * muz[fm, None]
    belly = np.clip(1 - length((p[:, [0, 1]] - [0, -1.45]) / [0.62, 0.62]), 0, 1)
    belly = belly * (p[:, 2] > -0.2)
    base[fm] = base[fm] * (1 - 0.6 * belly[fm, None]) + np.array([0.88, 0.72, 0.55]) * 0.6 * belly[fm, None]
    # ear inner darker
    for sx in (-1, 1):
        ei = np.clip(1 - length((p - [0.56 * sx, 1.15, -0.32]) / [0.15, 0.13, 0.2]), 0, 1)
        base[fm] = base[fm] * (1 - 0.7 * ei[fm, None]) + np.array([0.48, 0.30, 0.22]) * 0.7 * ei[fm, None]
    # cheeks blush
    for sx in (-1, 1):
        bl = np.clip(1 - length((p - [0.6 * sx, 0.35, 0.85]) / 0.24), 0, 1) ** 1.2
        base[fm] = base[fm] * (1 - 0.65 * bl[fm, None]) + np.array([0.97, 0.56, 0.50]) * 0.65 * bl[fm, None]
    # headband stripe
    bm = (m == BAND)
    qb = rotx(p - np.array([0, 1.1, -0.08]), 0.18)
    stripe = bm & (np.abs(qb[:, 1]) < 0.03) & (p[:, 1] > 0.7)
    base[stripe] = (0.98, 0.95, 0.90)
    # lighting
    L1 = np.array([-0.55, 0.75, 0.6]); L1 /= np.linalg.norm(L1)
    L2 = np.array([0.8, 0.2, 0.5]); L2 /= np.linalg.norm(L2)
    V = -rd[idx]
    sh = soft_shadow(p + n * 0.01, L1)
    a = ao(p, n)
    dif1 = np.clip((n @ L1) * 0.8 + 0.2, 0, 1) * sh   # wrap lighting
    dif2 = np.clip(n @ L2, 0, 1)
    sky = 0.5 + 0.5 * n[:, 1]
    fres = (1 - np.clip((n * V).sum(-1), 0, 1)) ** 3
    H = L1 + V; H /= length(H)[:, None]
    gloss = np.where(m == EYE, 120.0, 14.0); spa = np.where(m == EYE, 0.6, 0.10)
    spec = np.clip((n * H).sum(-1), 0, 1) ** gloss * spa * sh
    light = (dif1[:, None] * np.array([1.0, 0.95, 0.88]) * 1.05 + dif2[:, None] * np.array([0.6, 0.68, 0.75]) * 0.42
             + sky[:, None] * np.array([0.55, 0.6, 0.65]) * 0.35 * a[:, None])
    c = base * light * (0.55 + 0.45 * a[:, None]) + spec[:, None] + fres[:, None] * 0.12 * np.array(bg_top)
    # subsurface-ish warmth
    c += base * 0.08 * (1 - dif1[:, None]) * np.array([1.0, 0.5, 0.3])
    col[idx] = c
    img = np.clip(col, 0, 1) ** (1 / 1.0)
    img = (img.reshape(S, S, 3) * 255).astype(np.uint8)
    Image.fromarray(img).save(out)

if __name__ == '__main__':
    S = int(sys.argv[1]); out = sys.argv[2]
    render(S, out, (0.84, 0.94, 0.88), (0.66, 0.86, 0.76), shift=(0.0, 0.0))
