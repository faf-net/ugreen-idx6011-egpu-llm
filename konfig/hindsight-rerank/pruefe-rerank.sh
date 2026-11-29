#!/bin/bash
# Prüft den Sortierdienst (Reranker) von Hindsight nach Updates von llama.cpp oder Hindsight.
# Aufruf auf dem Wirt, im Ordner des Hindsight-Stacks:  ./pruefe-rerank.sh [--referenz-neu]
# Die Containernamen und die Bank lassen sich über APP, RR und HS_BANK setzen.
# Besteht, wenn: der Dienst auf der Intel-Grafik läuft (nicht auf der zweiten Karte), acht feste
# Abfragen im Mittel unter GRENZE_S Sekunden bleiben und der erste Treffer in mindestens
# MIN_GLEICH von acht Abfragen derselbe ist wie in der gespeicherten Referenz.
set -u
cd "$(dirname "$0")"
GRENZE_S=${GRENZE_S:-6}; MIN_GLEICH=${MIN_GLEICH:-6}; REF=pruefung/referenz.json
APP=${APP:-hindsight-app}; RR=${RR:-hindsight-rerank}; rc=0
mkdir -p pruefung
geraet=$(docker exec "$RR" sh -c '/app/llama-server --list-devices 2>&1' | grep -i vulkan | head -1)
case "$geraet" in *Intel*) echo "GERÄT    ok    $geraet" ;; *) echo "GERÄT    FEHLER  erwartet Intel-Grafik, gefunden: ${geraet:-nichts}"; rc=1 ;; esac
docker cp abfragen.py "$APP":/tmp/abfragen.py >/dev/null || exit 2
aus=$(docker exec -e HS_BANK="${HS_BANK:-default}" "$APP" python3 /tmp/abfragen.py) || { echo "ABFRAGE  FEHLER  Gedächtnisabfrage schlägt fehl"; exit 1; }
echo "$aus" | grep -v '^JSON'
neu=$(echo "$aus" | grep '^JSON' | cut -c5-)
if [ "${1:-}" = "--referenz-neu" ] || [ ! -f "$REF" ]; then echo "$neu" > "$REF"; echo "REFERENZ neu geschrieben: $REF"; exit $rc; fi
python3 - "$REF" "$GRENZE_S" "$MIN_GLEICH" <<PY || rc=1
import json, sys
ref = json.load(open(sys.argv[1])); neu = json.loads('''$neu'''); zeit = float('''$(echo "$aus" | sed -n 's/.*Mittel \([0-9.]*\) s.*/\1/p')''')
gleich = sum(a[:1] == b[:1] for a, b in zip(ref, neu)); top5 = sum(len(set(a[:5]) & set(b[:5])) for a, b in zip(ref, neu)) / len(ref)
ok_z = zeit <= float(sys.argv[2]); ok_g = gleich >= int(sys.argv[3])
print("ZEIT     %s  Mittel %.1f s (Grenze %s s)" % ("ok   " if ok_z else "FEHLER", zeit, sys.argv[2]))
print("TREFFER  %s  erster Treffer gleich in %d von %d, Top 5 im Mittel %.1f von 5" % ("ok   " if ok_g else "FEHLER", gleich, len(ref), top5))
sys.exit(0 if ok_z and ok_g else 1)
PY
[ $rc = 0 ] && echo "BESTANDEN" || echo "NICHT BESTANDEN - Rückweg: in compose.yml bei hindsight HINDSIGHT_API_RERANKER_PROVIDER=local (dazu die drei Schalter aus Stufe 1, siehe compose-ausschnitt.yaml), dann docker compose up -d hindsight"
exit $rc
