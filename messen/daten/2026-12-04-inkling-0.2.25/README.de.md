# Inkling 2 Mini auf Strata 0.2.25: schnell und lang zugleich

[English](README.md) · **Deutsch**

Stand 04.12.2026. RX 7900 XTX im Dock eines NAS mit 62 GB RAM, NAS-Dienste laufen, mein Agent geparkt, Karte im leisen Modus, wo nicht „voll“ steht. Strata 0.2.25 mit dem Release-Paket `strata-inkling` 0.1.73 `hip-rx7900`, die Aufteilung so, wie sie `inkling_fit` des Release selbst rechnet (Backend `hip`), die Packs, die das Release festlegt (SQv2-20, Vision-v2, Entwurfshelfer DFlash 2; SQ-15 und SQ-10 unverändert). Der frühere Lauf auf 0.2.19 und 0.2.20 liegt in [`../2026-11-23-inkling-2-mini/`](../2026-11-23-inkling-2-mini/README.de.md).

## Was sich geändert hat

Auf 0.2.20 plante Strata den ganzen K/V im Grafikspeicher ein und schob dafür Experten in den Arbeitsspeicher; das Pack SQ-20 schrieb dann bei 128K mit 9,5 und bei 256K mit 3,2 Token/s ([#6853](https://github.com/Niko1221/Strata/issues/6853)). 0.2.25 lässt alle Experten auf der Karte (15,68 GB bei 128K und bei 256K, 0 im Arbeitsspeicher) und lässt den K/V in Stücken von 2 MiB wachsen, wie sich der Kontext füllt.

| Pack, Kontext | Schreiben leise | Schreiben voll | Einlesen 16K / 105K / 197K, Token/s | Grafikspeicher höchstens |
|---|---:|---:|---:|---:|
| SQ-20, 128K | 74,1 · 76,2 | 79,0 · 77,0 | 2.403 / 1.704 / – | 22,7 GiB |
| SQ-20, 256K | 74,6 · 76,4 | 79,4 · 78,1 | 2.421 / 1.712 / 1.212 | 23,9 GiB |
| SQ-15, 256K | 76,1 · 75,1 | – | 2.443 / 1.704 / 1.277 | 21,9 GiB |
| SQ-10, 256K | 90,7 · 103,5 | – | 2.177 / 1.586 / 1.202 | 18,5 GiB |
| SQ-20, 128K, ohne Entwurfshelfer | 76,3 · 77,1 | – | 2.425 (16K) | 19,4 GiB |

- Die versteckte Zahl wurde in jedem Prompt gefunden, kein `out of memory` in einem Engine-Protokoll. Einmal, bei 256K direkt nach dem Prompt mit 197K, las Inkling ein Bild mangels Grafikspeicher auf der CPU und antwortete trotzdem richtig.
- DFlash 2 bringt auf dieser Karte nichts.
- Eine Folgefrage nach 105K schreibt mit 40 bis 44 Token/s, nach 197K mit 18.
- Agentenlauf (12 Werkzeugaufrufe, je eine Datei mit 4K, Kontext bis 45K): 40 s bei 128K, 42 s bei 256K, beide Male die richtige Antwort; Flash-Next mit Steuervektor braucht für denselben Lauf 83 s.
- Aufgabensatz: 96 von 102 bei 128K und bei 256K, so viel wie Flash-Next mit Steuervektor am selben Tag.
- Im Deutschen ist es schwächer: Im blinden Vergleich der zwölf Deutsch-Aufgaben gewann Flash-Next mit Steuervektor sechs, Inkling drei, drei waren gleich. Das 125B-Modell ersetzt es hier deshalb nicht.

Daten: [`speed-and-tasks.json`](speed-and-tasks.json) (ohne Antworttexte).
