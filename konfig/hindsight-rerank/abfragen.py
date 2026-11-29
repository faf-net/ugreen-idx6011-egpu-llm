"""Acht feste Abfragen an das Gedächtnis (Hindsight), für pruefe-rerank.sh.

Läuft im Container von Hindsight. Die Abfragen sind Beispiele: durch eigene ersetzen, die zum
eigenen Gedächtnis passen. Die Bank kommt aus HS_BANK (Vorgabe "default").
Ausgabe: eine Zeile mit den Zeiten und eine Zeile "JSON[...]" mit den Treffer-Kennungen je Abfrage.
"""
import json, os, time, urllib.request

BANK = os.environ.get("HS_BANK", "default")
SCHLUESSEL = os.environ.get("HINDSIGHT_API_TENANT_API_KEY")
ABFRAGEN = [
    "Welche Geräte hängen an der USV?",
    "Wo steht der Server und was läuft darauf?",
    "Welches Sprachmodell ist das Standardmodell und wofür?",
    "Welche Aufgaben sind für diese Woche geplant?",
    "Wie ist das Heimnetz aufgebaut?",
    "Welche Vorlieben beim Essen sind bekannt?",
    "Welche Probleme gab es mit der Grafikkarte?",
    "Wann ist der nächste Termin?",
]


def abfrage(text):
    kopf = {"content-type": "application/json"}
    if SCHLUESSEL:
        kopf["Authorization"] = "Bearer " + SCHLUESSEL
    rq = urllib.request.Request(
        "http://127.0.0.1:8888/v1/default/banks/%s/memories/recall" % BANK,
        data=json.dumps({"query": text, "max_tokens": 1500}).encode(), headers=kopf)
    return json.load(urllib.request.urlopen(rq, timeout=300))


zeiten, treffer = [], []
for runde in range(2):  # erste Runde wärmt an, die zweite zählt
    for text in ABFRAGEN:
        t = time.time()
        r = abfrage(text)
        if runde == 1:
            zeiten.append(time.time() - t)
            treffer.append([str(x.get("id")) for x in r["results"]])
print("Zeiten: %s | Mittel %.1f s" % (" ".join("%.1f" % x for x in zeiten), sum(zeiten) / len(zeiten)))
print("JSON" + json.dumps(treffer))
