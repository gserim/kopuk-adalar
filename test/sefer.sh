#!/bin/bash
# Botla oyunun tamamını tek kayıtla oynatır: test/sefer.sh <godot> <kahraman> [bölüm başına deneme] [harca=1: kampta alışveriş yapar]
G=$1; k=$2; D=${3:-4}; H=$4; f=$(mktemp -u /tmp/sefer_XXXX.json); n=0
for b in ayaz egrelti kizil demirkale; do for c in 1 2 3; do for d in $(seq $D); do n=$((n+1))
o=$(timeout 500 $G --headless --path . --fixed-fps 60 -- --test $H kayit=$f sinir=900 bolge=$b bolum=$c kahraman=$k tohum=$((n*7+3)) 2>&1 | grep -E "HARCA|OLCUM|SONUC|SCRIPT ERROR")
echo "$k $b $c deneme$d $(echo $o | grep -oE 'arti=[0-9]+|hayvan=[0-9]+|boss_sure=[0-9]+|yenen=[0-9.+]+|toplam_altin=[0-9]+|elmas=[0-9]+|silah=[0-9.]+|kazandi=\w+| sure=[0-9]+|seviye=[0-9]+|SCRIPT ERROR.{0,80}' | tr '\n' ' ')"
echo $o | grep -q kazandi=true && break; done; done; done; rm -f $f
