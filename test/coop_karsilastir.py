#!/usr/bin/env python3
"""Oda sahibi ile arkadaşın aynı andaki görüntüsünü karşılaştırır: coop_karsilastir.py sunucu.iz arkadas.iz"""
import bisect, json, sys

def oku(f):
    l = []
    for s in open(f):
        try:
            l.append(json.loads(s))
        except ValueError:
            pass
    return l

s, c = oku(sys.argv[1]), oku(sys.argv[2])
zaman = [q["t"] for q in s]
sapma, can, durum, eksik, fazla, n, oda, kendi = [], [], [0, 0], 0, 0, 0, 0, []

def ara(k, tur, no, t):
    a, b = s[k - 1], s[k]
    pa = a[tur].get(no) if tur == "d" else a[tur][no]
    pb = b[tur].get(no) if tur == "d" else b[tur][no]
    if not pa or not pb:
        return None
    u = (t - a["t"]) / max(1e-6, b["t"] - a["t"])
    return pa[0] + (pb[0] - pa[0]) * u, pa[1] + (pb[1] - pa[1]) * u, pb[2], pb[3] if len(pb) > 3 else ""

for q in c:
    k = bisect.bisect_left(zaman, q["tg"])
    kn = bisect.bisect_left(zaman, q["t"])
    if k <= 0 or k >= len(s) or kn >= len(s):
        continue
    n += 1
    oda += q["oda"] != s[kn]["oda"] and q["oda"] != s[kn - 1]["oda"]
    for i, p in enumerate(q["o"]):
        h = ara(k if i != q["ben"] else kn, "o", i, q["tg"] if i != q["ben"] else q["t"])
        e = ((p[0] - h[0]) ** 2 + (p[1] - h[1]) ** 2) ** 0.5
        (kendi if i == q["ben"] else sapma).append(e)
        can.append(abs(p[2] - h[2]))
    eksik += len([d for d in s[kn - 1]["d"] if d not in q["d"] and d in s[max(0, kn - 4)]["d"]])
    fazla += len([d for d in q["d"] if d not in s[kn - 1]["d"] and d not in s[max(0, kn - 4)]["d"]])
    for no, p in q["d"].items():
        h = ara(k, "d", no, q["tg"])
        if h:
            sapma.append(((p[0] - h[0]) ** 2 + (p[1] - h[1]) ** 2) ** 0.5)
            durum[p[3] in (h[3], s[kn - 1]["d"].get(no, [0, 0, 0, ""])[3])] += 1
o = lambda l: "ort %.1f, %%95 %.1f, en çok %.0f" % (sum(l) / len(l), sorted(l)[int(len(l) * 0.95)], max(l)) if l else "-"
print("KARSILASTIR örnek=%d  başkalarının konumu (px): %s  kendi konumu: %s  durum aynı: %%%.1f  oda farklı: %d  eksik canavar: %d fazla: %d" % (n, o(sapma), o(kendi), 100.0 * durum[1] / max(1, sum(durum)), oda, eksik, fazla))
