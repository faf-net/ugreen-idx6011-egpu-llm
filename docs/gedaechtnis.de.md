# Das Gedächtnis des Agenten schneller machen: Sortiermodell auf der Intel-Grafik

*Gemessen am 29.11.2026 auf der iDX6011 Pro. English: [gedaechtnis.md](gedaechtnis.md).*

Mein Agent (Hermes Agent) nutzt Hindsight als Gedächtnis. Bei jeder Abfrage sucht Hindsight Kandidaten heraus und lässt sie von einem Sortiermodell (Reranker, `bge-reranker-v2-m3`) nach Bedeutung ordnen. Dieser Schritt brauchte bei mir rund 40 Sekunden. Jetzt sind es 2,6 Sekunden, ohne Änderung am Programm und ohne die große Grafikkarte zu belasten.

## Ergebnis

| Stufe | Änderung | Dauer je Abfrage |
|---|---|---|
| Ausgang | Sortiermodell in Hindsight, Voreinstellungen | 39 bis 44 s |
| 1 | 6 Threads, Kandidaten nach Länge sortiert, Stapel 4 | 12,7 s |
| 2 | Sortiermodell als llama.cpp-Dienst auf der eingebauten Intel-Grafik, Q8-Datei | 2,6 s |

Acht feste Abfragen, 50 Kandidaten je Abfrage, rund 1.300 Einträge im Gedächtnis, gemessen im laufenden Dienst, während das große Sprachmodell auf der RX 7900 XTX geladen war.

## Warum es langsam war

**Auffüllen.** Hindsight schickt die Kandidaten in Stapeln von 32 durch das Modell und füllt jeden Stapel auf die Länge des längsten Eintrags auf. Ein langer Eintrag macht 31 kurze genauso teuer. Zwei Schalter beheben das: `HINDSIGHT_API_RERANKER_LOCAL_BUCKET_BATCHING=true` sortiert nach Länge, `HINDSIGHT_API_RERANKER_LOCAL_BATCH_SIZE=4` verkleinert die Stapel. Die Bewertungen bleiben gleich.

**Zu viele Threads auf gemischten Kernen.** Der Core Ultra 7 255H hat 6 schnelle, 8 mittlere und 2 langsame Kerne. Hindsight nimmt alle 16, die schnellen warten dann auf die langsamen. Mit `OMP_NUM_THREADS=6` war es deutlich schneller. Auf einem Server mit acht gleich schnellen Kernen galt das Gegenteil: Dort waren weniger Threads langsamer.

## Die Intel-Grafik

Die iDX hat neben der Karte im Dock eine eingebaute Intel-Grafik, die neben Video und Fotos noch Luft hat. llama.cpp kann das Sortiermodell darauf rechnen (Vulkan), und Hindsight kann einen solchen Dienst über seine Cohere-kompatible Schnittstelle ansprechen.

| Sortiermodell | Dauer | verfügbarer Arbeitsspeicher |
|---|---|---|
| in Hindsight (Stufe 1) | 12,7 s | 4.178 MiB |
| llama.cpp auf dem Prozessor, FP16 | 8,3 s | nicht gemessen |
| llama.cpp auf der Intel-Grafik, FP16 (1,16 GB) | 4,8 s | 2.995 MiB (vorher 3.986) |
| llama.cpp auf der Intel-Grafik, Q8 (636 MB) | 2,6 s | 4.086 MiB |

Die kleine Datei ist schneller als die große und stimmt mit dem bisherigen Modell überein: erster Treffer in 8 von 8 Abfragen gleich, von den ersten fünf im Mittel 4,9.

## Was nicht stimmt, obwohl es naheliegt

- **Es wird kein Arbeitsspeicher frei.** Hindsight braucht rund 0,8 GiB weniger, der neue Dienst rund 1 GiB (gerundete Werte aus docker stats), und die Intel-Grafik nimmt ihren Speicher aus dem Hauptspeicher. Unterm Strich bleibt es gleich.
- **Die Rangfolge ist nicht bitgleich.** llama.cpp bewertet etwas anders als die Umsetzung in Hindsight: Von den ersten zehn Treffern sind im Mittel 9,1 gleich (Rangkorrelation 0,967). Vorn stimmt es, weiter hinten weicht es leicht ab.
- **Es gibt keinen Rückfall.** Fällt der Dienst aus, schlägt die Gedächtnisabfrage fehl.

## Zwei Fallen

- **Nicht den Anbieter `tei` nehmen.** Er fragt beim Start `/info` ab. Das hat llama.cpp nicht, und Hindsight startet dann gar nicht. Der Anbieter `cohere` mit `/v1/rerank` als Adresse funktioniert.
- **Die Grafik über ihren PCI-Pfad binden**, nicht über `renderD128`. Sonst kann der Dienst nach einem Neustart auf der anderen Karte landen und dem Sprachmodell Speicher wegnehmen.

## Nachbauen und nach Updates prüfen

Der Compose-Ausschnitt liegt unter [`konfig/hindsight-rerank/`](../konfig/hindsight-rerank/). Das Skript `pruefe-rerank.sh` dort prüft nach jedem Update von Hindsight oder llama.cpp drei Dinge: ob der Dienst auf der Intel-Grafik rechnet, ob acht feste Abfragen im Mittel unter sechs Sekunden bleiben und ob der erste Treffer in mindestens sechs von acht Abfragen noch derselbe ist wie in der gespeicherten Referenz. Die Abfragen in `abfragen.py` sind Beispiele; für ein eigenes Gedächtnis ersetzt man sie durch passende.
