# Qwen4-35B-A3B gegen Flash-Next 125B bei 256K Kontext

[English](README.md) · **Deutsch**

Stand 05.12.2026. RX 7900 XTX im Dock eines NAS mit 62 GB RAM, NAS-Dienste laufen, mein Agent geparkt. Alle Teilnehmer mit 262.144 Token Kontext und K/V in 8 Bit; darunter messe ich nicht mehr, weil ein kleinerer Kontext für meinen Betrieb ausscheidet.

- **Flash-Next 125B IQ3_XXS, unzensiert (Steuervektor)**: mein Arbeitsmodell, strata-xtx 0.2.25-xtx3 auf Strata 0.2.25.
- **Qwen4-35B-A3B Heretic** (synthetic0x) als IQ4_XS, Q4_K_M und Q8_0 auf llama.cpp b12973 mit Vulkan, Einbettungstabelle im RAM. IQ4_XS liegt sonst ganz auf der Karte; bei Q4_K_M liegen die Experten-Gewichte von sieben, bei Q8_0 von 23 Schichten im RAM.
- **Qwen4-35B-A3B Heretic IQ4_XS auf Strata 0.2.27** (Engine strata-q4-lite 0.1.74), ganz auf der Karte, ohne Bildeingang und ohne Entwurfskopf.
- **Qwen4-35B-A3B UD-IQ4_XS** (Unsloth, Original) auf llama.cpp und auf Strata 0.2.27. Nur als Bezug.

![Schreiben und Einlesen bei 256K](../../../bilder/qwen4-de.png)

## Ergebnis

| | Flash-Next 125B | Qwen4 IQ4_XS, llama.cpp | Qwen4 IQ4_XS, Strata | Qwen4 Q4_K_M | Qwen4 Q8_0 |
|---|---:|---:|---:|---:|---:|
| **Deutsch, blind benotet (von 60)** | **56** | 38 bis 41 | – | 43 | 44 |
| Aufgabensatz (von 102) | 97 | 99 | – | 94 | – |
| Schreiben leise / voll, Token/s | 72,1 / 73,7 | 87,9 / 91,0 | 85,7 / 88,8 | 52,4 / 52,2 | 25,1 / 25,0 |
| Einlesen 1K / 8K / 32K, Token/s | 545 / 1.389 / 3.185 | 1.771 / 2.783 / 2.277 | 870 / 2.185 / 2.442 | 698 / 800 / 759 | 153 / 162 / 166 |
| Einlesen 128K, Token/s (Wartezeit) | 3.347 (39 s) | 1.253 (102 s) | 2.276 (56 s) | 574 (223 s) | – |
| Einlesen 200K, Token/s (Wartezeit) | 3.327 (60 s) | 997 (201 s) | 2.189 (91 s) | 507 (395 s) | – |
| Grafikspeicher höchstens | 23,3 GiB | 23,6 GiB | 20,0 GiB | 23,3 GiB | 22,3 GiB |
| Agentenlauf auf Deutsch, Median | 11,6 s | 7,0 s | – | 12,5 s | – |

Alle Qwen4-Spalten sind die Heretic-Fassung. Ein Strich heißt: nicht gemessen.

- **Deutsch entscheidet, und eine größere Quant-Stufe ändert das nicht.** Zwölf Deutsch-Aufgaben, Antworten anonymisiert und je Aufgabe gemischt, mit 1 bis 5 benotet von einem Sprachmodell, das den Schlüssel nicht kannte (keines der getesteten Modelle; jeder Fehler mit wörtlichem Zitat, nicht gegen Handnoten kalibriert). Drei Runden mit je drei Teilnehmern: Flash-Next bekam jedes Mal 56 Punkte, Heretic IQ4_XS für dieselben Antworten 39, 41 und 38; das Original als IQ4_XS 40, Q4_K_M 43, Q8_0 44. Auch Q8_0 setzt englische Wörter in deutsche Sätze, bildet Wörter falsch und macht Genus- und Wortstellungsfehler; bei Q4_K_M stehen in einer Antwort chinesische Schriftzeichen mitten im Wort. Je Fassung ein Lauf je Aufgabe und eine Benotung; die Streuung der Benotung liegt bei etwa drei Punkten.
- **Aufgabensatz gleichauf.** 97, 99 und 94 von 102; ein bis zwei Aufgaben sind Streuung von Lauf zu Lauf. Von Hand berichtigte Wertungen stehen in der Datei. Für Q8_0 und die Strata-Läufe habe ich den Aufgabensatz nicht wiederholt.
- **Strata liest mit Qwen4 gut doppelt so schnell wie llama.cpp.** 200.000 Token in 91 statt 201 Sekunden, bei 3,5 GiB weniger Grafikspeicher. Flash-Next bleibt mit 60 Sekunden vorn; Qwen4 schreibt dafür rund 19 % schneller. Bis etwa 8.000 Token ist llama.cpp beim Einlesen schneller.
- **Über IQ4_XS hinaus wird es auf 24 GB langsam.** Bei 256K Kontext passen von Q4_K_M die Experten-Gewichte von sieben Schichten nicht mehr auf die Karte, von Q8_0 mehr als die Hälfte: Schreiben fällt auf 52 und 25 Token/s, Einlesen auf rund 500 bis 800 und 160 Token/s. Die Aufteilung für Q8_0 ist eine einzelne Probe und nicht ausgereizt.
- **Das Original (UD-IQ4_XS) passt auf llama.cpp bei 256K nicht ganz auf die Karte.** Es lagert Grafikspeicher aus und bricht ab 32K ein (128K: 21 Minuten). Mit den Experten-Gewichten von drei Schichten im RAM liest es 198K mit 871 Token/s, schreibt dann aber nur noch mit 72 (Einzellauf). Auf Strata tritt das nicht auf: 21,3 GiB, 200K in 92 Sekunden, Schreiben mit 84 Token/s.
- Im Agentenlauf (27 Läufe mit Werkzeugaufrufen auf Deutsch) keine fremden Schriftzeichen und keine englischen Einsprengsel; bei Heretic IQ4_XS und Q4_K_M fehlte je zweimal, beim Original einmal eine verlangte Zahl.

Für meinen Betrieb ersetzt Qwen4-35B-A3B das 125B-Modell nicht: Sehr gutes Deutsch und 256K Kontext sind beides Ausschlusskriterien, und am Deutsch scheitern alle gemessenen Fassungen.

Daten: [`speed-and-tasks.json`](speed-and-tasks.json) (ohne Antworttexte). Tempo: Median aus drei Läufen, Zeiten der Engine; Aufgabensatz automatisch bewertet und von Hand gegengelesen.
