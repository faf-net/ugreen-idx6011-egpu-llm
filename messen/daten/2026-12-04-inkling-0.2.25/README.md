# Inkling 2 Mini on Strata 0.2.25: fast and long at once

**English** · [Deutsch](README.de.md)

As of 4 Dec 2026. RX 7900 XTX in the dock of a NAS with 62 GB RAM, NAS services running, my agent paused, card in my quiet mode unless a row says full. Strata 0.2.25 with the release package `strata-inkling` 0.1.73 `hip-rx7900`, the split as the release's own `inkling_fit` computes it (backend `hip`), the packs the release pins (SQv2-20, Vision-v2, drafter DFlash 2; SQ-15 and SQ-10 unchanged). The earlier run on 0.2.19 and 0.2.20 is in [`../2026-11-23-inkling-2-mini/`](../2026-11-23-inkling-2-mini/).

## What changed

On 0.2.20 Strata planned the whole K/V in video memory and moved experts to RAM to make room; the SQ-20 pack then wrote 9.5 tokens/s at 128K and 3.2 at 256K ([#6853](https://github.com/Niko1221/Strata/issues/6853)). 0.2.25 keeps every expert on the card (15.68 GB at 128K and at 256K, 0 in RAM) and lets the K/V grow in 2 MiB pieces as the context fills.

| Pack, context | Writing, quiet | Writing, full | Reading 16K / 105K / 197K, tokens/s | Peak video memory |
|---|---:|---:|---:|---:|
| SQ-20, 128K | 74.1 · 76.2 | 79.0 · 77.0 | 2,403 / 1,704 / – | 22.7 GiB |
| SQ-20, 256K | 74.6 · 76.4 | 79.4 · 78.1 | 2,421 / 1,712 / 1,212 | 23.9 GiB |
| SQ-15, 256K | 76.1 · 75.1 | – | 2,443 / 1,704 / 1,277 | 21.9 GiB |
| SQ-10, 256K | 90.7 · 103.5 | – | 2,177 / 1,586 / 1,202 | 18.5 GiB |
| SQ-20, 128K, drafting off | 76.3 · 77.1 | – | 2,425 (16K) | 19.4 GiB |

- The hidden number was found in every prompt, no `out of memory` in any engine log. Once, at 256K right after the 197K prompt, the picture reader fell back to the CPU for lack of video memory and still answered correctly.
- DFlash 2 makes no difference on this card.
- A follow-up question after 105K writes at 40 to 44 tokens/s, after 197K at 18.
- Agent run (12 tool calls, each reading a 4K file, context up to 45K): 40 s at 128K, 42 s at 256K, the right answer both times; Flash-Next with control vector needs 83 s for the same run.
- Task set: 96 of 102 at 128K and at 256K, as many as Flash-Next with control vector on the same day.
- In German it is weaker: in my blind comparison of the twelve German tasks Flash-Next with control vector won six, Inkling three, three were even. So it does not replace the 125B model here.

Data: [`speed-and-tasks.json`](speed-and-tasks.json) (no answer texts).
