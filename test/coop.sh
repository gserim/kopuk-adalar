#!/bin/bash
# Birlikte oyunu ayrı süreçlerle dener: test/coop.sh <godot> <kişi> "<oda sahibi ayarları>" "<1. arkadaş>" "<2. arkadaş>" ...
# Ortam: HIZ (oyun hızı, 2), SURE (sn sınırı, 300), PORT, VEKIL ("kayip=0.05 gecikme=40 dalga=15": bozuk ağ taklidi, test/ag_vekil.py)
G=$1; N=$2; S=$3; shift 3
D=${KLASOR:-$(mktemp -d /tmp/coop_XXXX)}; mkdir -p $D; P=${PORT:-28460}; H=${HIZ:-2}; T=${SURE:-300}; pid=()
calistir() { XDG_DATA_HOME=$D/$1 timeout $((T+60)) $G --headless --path . --audio-driver Dummy -- --test modul=test_coop hiz=$H sinir=$T iz=$D/$1.iz ${@:2} > $D/$1.log 2>&1 & pid+=($!); }
calistir sunucu kisim=sunucu kisi=$N port=$P $S
sleep 2
A=127.0.0.1:$P
if [ -n "$VEKIL" ]; then python3 test/ag_vekil.py $((P+1)) $P $VEKIL > $D/vekil.log 2>&1 & V=$!; A=127.0.0.1:$((P+1)); sleep 0.5; fi
i=0; for k in "$@"; do i=$((i+1)); calistir arkadas$i kisim=istemci adres=$A $k; done
wait ${pid[@]}
[ -n "$V" ] && kill $V
grep -hE "SONUC|KAZANC|^AG|ESIT|HATA|ZAMAN|CIKIYOR|OLUYOR|KURULAMADI|GELEN YOK|SCRIPT ERROR" -A1 $D/*.log | grep -vE "^--|^$" | cut -c1-330 | head -${SATIR:-60}
for f in $D/arkadas*.iz; do [ -s $f ] && python3 test/coop_karsilastir.py $D/sunucu.iz $f; done
