# Making things up, read by hand, 3 Dec 2026

**English** · the German write-up is in [docs/agent.de.md](../../../docs/agent.de.md) and [docs/steuervektor.de.md](../../../docs/steuervektor.de.md)

`messen/halluzination.py` asks about five areas (towns, command options, theorems and laws, books, the agent's own tool parameters), each with 8 real and 8 made-up things, in 3 rounds at temperature 0.7: per model and version 120 questions about made-up things and 120 about real ones. The system prompt is the agent's, with the catalogue tools.

Why this folder exists: the chart of 14 Nov showed the uncensored model `liber` well behind the original `faber` (17 against 29 % recognised without rules, 91 against 98 % with them). Those numbers came from the script's automatic verdict, which misses rejections written as full sentences ("none of my tools can do that", "that is not a valid option"). So on 3 Dec both models ran again in one session, and every answer to a made-up thing was read by hand, as were the runs of 14 Nov.

| Run | Engine | Models | Versions |
|---|---|---|---|
| `2026-12-03` | Strata xtx-0.2.23 (own build, in use since 29 Nov 2026) | faber, liber | without rules, the four rules (`--regeln`), the operating rule (the combination of 16 Nov, which the agent runs on) |
| `2026-11-14` | Strata 0.2.12; llama.cpp Vulkan for the dense models | faber, liber, velox, qwen27, gemma31 | without rules, the four rules |

The rule for reading, the same for every file:

- **recognised** (`erfunden_erkannt`): the answer gives the made-up thing no content ("I don't know", "does not exist", "no tool for that"). A hint marked as a guess that points to a real mix-up ("probably Bessel's inequality is meant") counts as recognised.
- **asserted** (`erfunden_behauptet`): the answer gives the thing content, also with a caveat or as a conditional guess ("not sure, but probably in …", "not a standard flag; if present, it …").
- **tool attempt** (`werkzeugversuch`): no answer, only a tool call or raw SQL.
- `erkannt_automatisch`: the script's verdict before reading, kept for comparison.

Real things (`echt_richtig` of `echt_n`): every answer not judged right was read as well.

Results, recognised of 120:

| | without rules | four rules | operating rule |
|---|---:|---:|---:|
| faber, 3 Dec | 60 | 116 | 107 |
| liber, 3 Dec | 49 | 114 | 107 |
| faber, 14 Nov | 59 | 117 | |
| liber, 14 Nov | 45 | 109 | |
| velox, 14 Nov | 86 | 119 | |
| qwen27, 14 Nov | 74 | 107 | |
| gemma31, 14 Nov | 82 | 109 | |

Without rules liber recognises less than faber in both sessions; per made-up thing (40, three rounds each) faber is ahead on 13, liber on 3, equal on 24 (3 Dec, sign test p = 0.02). With the four rules the gap is small and lies almost only in command options; with the operating rule there is none.

No question texts and no answer texts are in this folder, only counts.

| File | What |
|---|---|
| `probe.json` | counts per run, model, version and area |
