# Qwen4-35B-A3B against Flash-Next 125B at 256K context

**English** · [Deutsch](README.de.md)

As of 5 Dec 2026. RX 7900 XTX in the dock of a NAS with 62 GB of RAM, NAS services running, my agent parked. All run with 262,144 tokens of context and K/V in 8 bits; I no longer measure below that, because a smaller context is ruled out for my use.

- **Flash-Next 125B IQ3_XXS, uncensored (control vector)**: my working model, strata-xtx 0.2.25-xtx3 on Strata 0.2.25.
- **Qwen4-35B-A3B Heretic** (synthetic0x) as IQ4_XS, Q4_K_M and Q8_0 on llama.cpp b12973 with Vulkan, embedding table in RAM. IQ4_XS is otherwise fully on the card; Q4_K_M keeps the expert weights of seven layers in RAM, Q8_0 those of 23 layers.
- **Qwen4-35B-A3B Heretic IQ4_XS on Strata 0.2.27** (engine strata-q4-lite 0.1.74), fully on the card, no image input and no draft head.
- **Qwen4-35B-A3B UD-IQ4_XS** (Unsloth, original) on llama.cpp and on Strata 0.2.27. Reference only.

![Decode and prefill at 256K](../../../bilder/qwen4-en.png)

## Result

| | Flash-Next 125B | Qwen4 IQ4_XS, llama.cpp | Qwen4 IQ4_XS, Strata | Qwen4 Q4_K_M | Qwen4 Q8_0 |
|---|---:|---:|---:|---:|---:|
| **German, graded blind (of 60)** | **56** | 38 to 41 | – | 43 | 44 |
| Task set (of 102) | 97 | 99 | – | 94 | – |
| Decode quiet / full, tokens/s | 72.1 / 73.7 | 87.9 / 91.0 | 85.7 / 88.8 | 52.4 / 52.2 | 25.1 / 25.0 |
| Prefill 1K / 8K / 32K, tokens/s | 545 / 1,389 / 3,185 | 1,771 / 2,783 / 2,277 | 870 / 2,185 / 2,442 | 698 / 800 / 759 | 153 / 162 / 166 |
| Prefill 128K, tokens/s (wait) | 3,347 (39 s) | 1,253 (102 s) | 2,276 (56 s) | 574 (223 s) | – |
| Prefill 200K, tokens/s (wait) | 3,327 (60 s) | 997 (201 s) | 2,189 (91 s) | 507 (395 s) | – |
| VRAM at most | 23.3 GiB | 23.6 GiB | 20.0 GiB | 23.3 GiB | 22.3 GiB |
| Agent run in German, median | 11.6 s | 7.0 s | – | 12.5 s | – |

All Qwen4 columns are the Heretic version. A dash means: not measured.

- **German decides, and a bigger quant does not change that.** Twelve German tasks, answers anonymised and shuffled per task, graded 1 to 5 by a language model that did not have the key (none of the tested models; every error quoted verbatim, not calibrated against hand grades). Three rounds of three participants each: Flash-Next got 56 points every time, Heretic IQ4_XS 39, 41 and 38 for the same answers; the original as IQ4_XS 40, Q4_K_M 43, Q8_0 44. Q8_0 too puts English words into German sentences, forms words wrongly and gets gender and word order wrong; one Q4_K_M answer has Chinese characters in the middle of a word. One run per task and one grading per version; the grading itself varies by about three points.
- **Task set level.** 97, 99 and 94 of 102; one or two tasks are run-to-run spread. Verdicts corrected by hand are listed in the file. I did not repeat the task set for Q8_0 and for the Strata runs.
- **Strata reads a good twice as fast as llama.cpp with Qwen4.** 200,000 tokens in 91 instead of 201 seconds, with 3.5 GiB less VRAM. Flash-Next stays ahead at 60 seconds; Qwen4 in turn writes about 19 % faster. Up to about 8,000 tokens llama.cpp is the faster reader.
- **Beyond IQ4_XS it gets slow on 24 GB.** At 256K context the expert weights of seven layers of Q4_K_M no longer fit on the card, and more than half of those of Q8_0: decode falls to 52 and 25 tokens/s, prefill to about 500 to 800 and 160 tokens/s. The split for Q8_0 is a single trial and not tuned.
- **The original (UD-IQ4_XS) does not quite fit on the card at 256K on llama.cpp.** It spills VRAM and collapses from 32K on (128K: 21 minutes). With the expert weights of three layers in RAM it reads 198K at 871 tokens/s but then writes at only 72 (single run). On Strata this does not happen: 21.3 GiB, 200K in 92 seconds, decode at 84 tokens/s.
- In the agent run (27 runs with tool calls in German) no foreign script and no English words; Heretic IQ4_XS and Q4_K_M each left out a required number twice, the original once.

For my use Qwen4-35B-A3B does not replace the 125B model: very good German and 256K of context are both knock-out criteria, and every version measured fails on German.

Data: [`speed-and-tasks.json`](speed-and-tasks.json) (no answer texts). Speed: median of three runs, engine timings; task set graded automatically and re-read by hand.
