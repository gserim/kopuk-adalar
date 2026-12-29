#!/usr/bin/env python3
"""Kötü ağ taklidi: UDP paketlerini geciktirir ve düşürür. ag_vekil.py dinlenen_kapi hedef_kapi kayip=0.05 gecikme=40 dalga=15"""
import heapq, random, select, socket, sys, time

ayar = {"kayip": 0.0, "gecikme": 0.0, "dalga": 0.0}
ayar.update({k: float(v) for k, v in (q.split("=") for q in sys.argv[3:])})
on = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
on.bind(("127.0.0.1", int(sys.argv[1])))
hedef = ("127.0.0.1", int(sys.argv[2]))
kanal, sira, no = {}, [], 0
while True:
    simdi = time.monotonic()
    while sira and sira[0][0] <= simdi:
        _, _, s, b, a = heapq.heappop(sira)
        try:
            s.sendto(b, a)
        except OSError:
            pass
    hazir, _, _ = select.select([on] + [k for k in kanal.values()], [], [], min(0.05, max(0.0, sira[0][0] - simdi)) if sira else 0.05)
    for s in hazir:
        try:
            b, a = s.recvfrom(65536)
        except OSError:
            continue
        if s is on:
            if a not in kanal:
                kanal[a] = socket.socket(socket.AF_INET, socket.SOCK_DGRAM)
                kanal[a].bind(("127.0.0.1", 0))
            cikis, kime = kanal[a], hedef
        else:
            cikis, kime = on, next(k for k, v in kanal.items() if v is s)
        if random.random() < ayar["kayip"]:
            continue
        no += 1
        heapq.heappush(sira, (time.monotonic() + (ayar["gecikme"] + random.uniform(-1, 1) * ayar["dalga"]) / 1000.0, no, cikis, b, kime))
