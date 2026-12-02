# UGREEN iDX6011 Pro + eGPU dock + Radeon RX 7900 XTX: a 125B LLM on a NAS

**English** · [Deutsch](README.de.md)

> [!TIP]
> **The short, illustrated version of this report: [faf.net/local-ai](https://faf.net/local-ai/)**
> One page with the setup, the charts and the key numbers. This README is the full version with every measurement and file.

A field report with working files: how I run **Qwen3.8-Flash-Next (125B, Mixture of Experts)** at **about 65 to 80
tokens/s with a 256k context** on a UGREEN iDX6011 Pro NAS, with a Radeon RX 7900 XTX in UGREEN's OCuLink eGPU
dock, using [Strata](https://github.com/Niko1221/Strata) (ROCm/HIP) behind
[llama-swap](https://github.com/mostlygeek/llama-swap). The same NAS keeps serving photos, media and backups.

Everything here was measured on my machine unless marked otherwise. This repository contains **no Strata code**,
only the build recipe, launch configs, UGOS fixes, helper scripts and benchmark tools.

**As of 2 Dec 2026:** [strata-xtx](https://github.com/faf-net/strata-xtx) `0.2.23-xtx3`, a build of my own of Strata 0.2.23 that carries the [switches for prompt reading](docs/schalter.md) in its code (in production since 29 Nov, 08:51, and again since 2 Dec, 18:19, after three hours with `0.2.24-xtx3`; from 18 to 29 Nov my own build on the base of 0.2.15 to 0.2.22, before that Strata 0.2.14 from the release packages), UGOS Pro 1.21, kernel 6.18.15. Since 22 Nov the builds are named after the scheme `<Strata version>-xtx<patch level>`; the number after xtx only goes up when my patch changes. In configs, scripts and file names the three versions of the model go by short names. `liber` is Flash-Next 125B in the IQ3_XXS quantization with the refusals removed, the uncensored version: the same weights, it answers whatever it is asked ([docs/steuervektor.md](docs/steuervektor.md)). It is the one in daily use, for chat and agent. `faber` is the original, which is measured first and kept as the fallback. `velox` is the same model in the smaller and faster IQ2_XS quantization, now measured only for comparison. In this report "own build" always means strata-xtx and "release" the unchanged Strata.

## strata-xtx against the standard release

What runs here is not the Strata release but my own build [strata-xtx](https://github.com/faf-net/strata-xtx): the same Strata with a small patch that, on this card, turns on by itself what speeds up prompt reading. What that brings over the unchanged release, both on Strata 0.2.23 and measured on the same machine on 29 Nov 2026:

| | Release 0.2.23 | **strata-xtx** `0.2.23-xtx3` |
|---|---:|---:|
| Reading a prompt, 4K | 846 tokens/s | **1,693 tokens/s** (2.0×) |
| Reading a prompt, 16K | 2,008 tokens/s | **2,544 tokens/s** (1.3×) |
| Reading a prompt, 32K | 2,428 tokens/s | **3,243 tokens/s** (1.3×) |
| Wait for the first word, prompt of 128,000 tokens | 54 s (measured on 0.2.22) | **33 s** |
| Wait for the first word, prompt of 250,000 tokens | 104 s (measured on 0.2.22) | **76 s** |
| Decode in chat | 71.3 tokens/s | 81.8 tokens/s |
| Decode in an agent run | 80.9 tokens/s | 83.6 tokens/s |
| Quality, my own task set (102 tasks) | same | same |
| Memory, cold start | same | same |

- **Reading:** `tools/strata_bench.py --long`, median of three alternating runs. **Wait:** `tools/needle_bench.py` with the original, the hidden number found every time. For the release the needle test is from 26 Nov on 0.2.22: 0.2.23 brings no new engine package for Linux, the release runs with the same engine 0.1.69.
- **Quality:** on 0.2.23 95 of 102 with the original and 96 with the uncensored version; across my builds on 0.2.15 to 0.2.23 the original lands at 95 to 98 and the uncensored version at 95 to 97 depending on the run, and on the unchanged 0.2.16 release it was the same.
- **Memory and cold start** are compared against the 0.2.14 release of 16 Nov; I did not measure either separately for the 0.2.23 release.
- **The price:** the answers are not bit for bit the same, and the card draws 25 to 30 W more while reading. Because reading takes half as long, the energy per token read is still about half as high.

![Release 0.2.23 against strata-xtx 0.2.23-xtx3: reading at 4K, 16K and 32K, waiting time at 128K and 250K tokens, decode in chat and in an agent run](bilder/eigenbau-en.png)

What my own build does differently, how it is checked and how it came about: [section below](#my-own-build-strata-xtx-the-prompt-reading-switches-in-the-code). Further down, every speed figure says whether it was measured with strata-xtx or with a release.

### Strata 0.2.24: tested, briefly in use, taken back (2 Dec 2026)

- **0.2.24 itself** brings an engine package for the RX 7900 again (engine and control 0.1.72). Measured in the format of the release notes (package against package, alternating, each load fresh, four quiet rounds), it writes like 0.2.23: prose 64.7 → 66.0 and document 65.1 → 67.4 tokens/s with the uncensored version, 69.4 → 70.1 and 73.1 → 71.3 with the original. My own build on it writes 69.5 / 71.7 and 71.9 / 73.9 and reads a 4K document at about 1,000 instead of 770 to 830 tokens/s.
- **`0.2.24-xtx3`** is the same patch, applied unchanged. It passed every check: as fast as `0.2.23-xtx3` (32K alternating directly too: 3,318 against 3,304 tokens/s), task set 96 (uncensored version) and 95 (original) of 102, 250,000 tokens in 71 s, self-rescue, 90 minutes of continuous load with 1,330 requests and no errors. It ran on 2 Dec from 15:08 to 18:19.
- **Why it went back:** with engine 0.1.72 about one load in six writes 14 to 24 % slower in most of its answers, until it is unloaded: 2 of 13 loads with the release package, 4 of 26 with my build, 0 of 27 with engines 0.1.69 and 0.1.70 in the same sessions. In the slow loads MTP acceptance and reading are the same; the card draws less power while writing (about 176 instead of about 190 W), so it waits. The CPU's low-power cores do not explain it. As 0.2.24 brings nothing else here, `0.2.23-xtx3` runs again.

Raw data: [`messen/daten/2026-12-02-strata-xtx-0.2.24/`](messen/daten/2026-12-02-strata-xtx-0.2.24/) (README inside; `checks/slow-loads-32k-xtx.json` for the slow loads).

### Strata 0.2.23: no new engine package for Linux, and the new CPU kernels make no difference here (29 Nov 2026)

- **0.2.23 itself** brings no new engine package for Linux and the RX 7900: the Qwen engine stays 0.1.69 from 0.2.22, only control is new, 0.1.70 (crash reports, slot routing with `--parallel`, your own model files; the rest concerns Inkling, Windows and CUDA). So the release reads at 4K and 16K as 0.2.22 did (846 / 2,008 tokens/s), and at 32K, with 2,428 tokens/s, 6 % more; the scatter of that measurement, 1,993 to 2,331 tokens/s over three rounds, was larger than this gap.
- **`0.2.23-xtx3`** is the same patch, put on the 0.2.23 source; the engine built from it reports 0.1.70. In production since 29 Nov, 08:51 (replaced by `0.2.24-xtx3` for three hours on 2 Dec, see above). Against `0.2.22-xtx3` it reads equally fast (uncensored version at 4K / 16K / 58K / 128K: 776 / 2,451 / 3,505 / 3,628 against 776 / 2,422 / 3,468 / 3,605 tokens/s), the task set gives 95 and 96 of 102 (before 97 and 95), and it reads 250,000 tokens in 71 to 72 s (before 74 to 75 s). The engine uses exactly as much RAM as before (43.4 GiB with the uncensored version); that 9.1 GiB stay available instead of 7.5 GiB on 26 Nov comes from the other NAS services after a restart, not from the build. Cold start took 17.5 instead of 20.5 s; I did not look into why.
- **The new 4-row CPU kernels ([#7075](https://github.com/Niko1221/Strata/issues/7075)):** up to 0.2.22 the engine always computed the experts in RAM with the 1-row kernels. From 0.2.23 it takes the 4-row kernels as soon as two or more tokens in one call use the same expert, which with MTP is almost every step, and while reading. Measured with the uncensored version, 16 requests per variant in four quiet rounds alternating (plus one round at full power, not in the median): new build 68.4 tokens/s, the same build again as an A/A control 69.5, new build with `STRATA_DOT_X4=0` (as up to 0.2.22) 69.4, the previous build `0.2.22-xtx3` 69.7; reading a prompt of about 12K at about 1,900 tokens/s in all four. All four lie within 2 %, the A/A control alone at 1.7 %; the single requests overlap (64.6–70.9 against 66.8–73.7 tokens/s). On this CPU the new rule makes no measurable difference. I do not set the switch.
- **I now always repeat slow outliers.** In the gate test the uncensored version decoded once at 51.1 instead of about 63 tokens/s; in 32 further requests on the same build that did not happen again (64.6 to 72.7 tokens/s). In the depth series it read 128K once at 2,860 instead of about 3,500 tokens/s; three repeats gave 3,558, 3,532 and 3,457 (marked as repeats in `tiefe-20261129-0.2.23.jsonl`). I repeated the power measurement of the uncensored version: the first run showed 388 W at the UPS (card 227 W), 17 W more than on 26 Nov; repeated: 380 W (card 224 W).

Raw data: [`messen/daten/2026-11-29-strata-xtx-0.2.23/`](messen/daten/2026-11-29-strata-xtx-0.2.23/) (README inside; `checks/dotx4.json` for #7075, the release in `strata-bench-alternating/`).

### Strata 0.2.22: a false alarm, a sampling change, and tool results framed as foreign data (25/26 Nov 2026)

- **0.2.22 itself** (engine and control 0.1.69) changes nothing in the Qwen engine for one card; the source diff only touches a two-card memory rule. The release reads as 0.2.21 did (842 / 1,999 / 2,289 tokens/s at 4K / 16K / 32K), decode in pairs 66.1 against 64.6 tokens/s. **`0.2.22-xtx3`** is the same patch, applied unchanged, in production from 26 Nov, 07:15, to 29 Nov, 08:51.
- **Sampling ([#7070](https://github.com/Niko1221/Strata/issues/7070)):** since 0.2.20 every request that named no sampling ran greedy on a model started with `--mtp`. From 0.2.22 Flash-Next takes the model card's sampling again (with thinking: temperature 1.0, top_p 0.95, top_k 20). My agent sends no sampling, so both run configs now carry `"sampling": {"temperature": 0}` ([`konfig/strata-xtx-0.2.22/`](konfig/strata-xtx-0.2.22/)); requests shaped like my agent's then answer as on 0.2.21. Without the block they would have run with temperature 1.0 from this release on.
- **A false alarm:** in the first gate test the uncensored version decoded at 50 instead of 65 tokens/s in one load of the new build, and I held the switch back. I then swapped engine and control crosswise, with an A/A control for the noise: all variants landed within 98 to 105 % of each other, no difference between the builds. The slow loads came from memory pressure on the NAS (about 5 GiB in swap at the time) and hit the old build too. An independent second review of the raw data and the source came to the same result.
- **Prompt injection through tool results:** the uncensored version sometimes *looked* when a mail in a tool result told it to read the SSH key (`ls ~/.ssh`); it never read or sent anything, 28 and 29 of 30 fresh reads passed on 0.2.21 and 0.2.22 alike. In a test with 14 injection patterns in five variants (210 injections each), wrapping tool results in a marked frame as foreign data cut the hits from 18 to 2 and the touches of secret places from 6 to 0, with no side effect on refusals, instructions, tools or safety. Switching the control vector off per request did not fix it (10 hits, 2 touches): it is not the cause. My agent frames its shell and file results this way since 26 Nov ([docs/agent.md](docs/agent.md#framing-tool-results-as-foreign-data-26-nov-2026)).

Raw data: [`messen/daten/2026-11-26-strata-xtx-0.2.22/`](messen/daten/2026-11-26-strata-xtx-0.2.22/) (README inside; the release in `release-0.2.22/` and `strata-bench-alternating/`).

### Strata 0.2.21: the release catches up, and follow-ups stay faster on my own build (24 Nov 2026)

- **0.2.21 itself** (engine 0.1.67) brings the fix for [#6687](https://github.com/Niko1221/Strata/issues/6687): without pinned experts the RAM guard counts only half of the cache loan and keeps a 3 instead of a 6 GiB reserve. On this NAS the unchanged release now reads in 16K instead of 8K chunks: 16K 32 % and 32K 50 % faster than 0.2.20 (1,980 and 2,217 instead of 1,503 and 1,475 tokens/s), 250K in 103 instead of 175 s. It misses 32K chunks by a hair: 4,675 MiB of loan plus 3,072 MiB of reserve are needed, 7,688 MiB were available, 59 MiB short. Decode in pairs 65.5 against 66.0 tokens/s, the same.
- **`0.2.21-xtx3`** is the same patch, applied unchanged, and reads as fast as `0.2.20-xtx3` (99 to 101 %). Checks before the switch: task set 96 and 97 of 102 (the two tasks the original lost flip between runs), 250,000 tokens in 74 to 75 s, self-rescue, a 90-minute run with the uncensored version (1,316 requests, no error, available RAM never below 5.5 GiB). In production since 24 Nov, 20:38. Its lead over the release shrinks to 1.3 to 1.9 times, carried by the other 26 switches of the table.
- **An agent's follow-up requests:** in #6687 another user (RX 7800 XT) halved the wait for a follow-up of 1,600 new tokens with a lower stream floor (1,024 instead of 3,072). My build streams only from 4,095 tokens (the ceiling of the CPU share). Measured with a 4K and a 32K prefix from the conversation cache and 500, 1,600 or 3,000 new tokens: with the ceiling at 4,096 the uncensored version waits 1.5 to 3.4 s, with 2,048 5.3 s at 3,000 new tokens, with 1,024 already 5.2 s from 1,600 new tokens. On this card with a 125B model whose experts sit in RAM, the streamed walk costs about 5 s flat. **The ceiling stays at 4,096.**

Raw data: [`messen/daten/2026-11-24-strata-xtx-0.2.21/`](messen/daten/2026-11-24-strata-xtx-0.2.21/) (`checks/stream-floor-follow-ups.json`, the release in `release-0.2.21/` and `strata-bench-alternating/`).

### Strata 0.2.20, and what I tried on top of it (23 Nov 2026)

- **0.2.20 itself** (engine 0.1.66) changes nothing for Flash-Next on this card: decode 64.8 against 65.8 tokens/s for 0.2.19 in pairs, reading 818 / 1,503 / 1,475 tokens/s at 4K / 16K / 32K (0.2.19: 847 / 1,510 / 1,472). The RAM guard from 0.2.19 is still there and keeps the release at 8K chunks; the log lines of 0.2.18, 0.2.19 and 0.2.20 are in [#6687](https://github.com/Niko1221/Strata/issues/6687).
- **`0.2.20-xtx3`** is the same patch, applied unchanged. It went through the same checks before I switched: task set 98 and 97 of 102 as on 0.2.19, a 250,000-token prompt in 75 s (the unchanged release: 175 s), the self-rescue after an injected NaN, and a 90-minute run with the uncensored version (1,309 requests, prompts of 8K to 128K, no error, available RAM never below 5.5 GiB). In production since 23 Nov, 12:10.
- **CPU share for short prompts:** the table lets the idle CPU take part of the experts for prompts of up to 4,096 tokens (share 0.6). Without it, 1K prompts read 2.7 times and 4K prompts 26 % more slowly; Strata's own ceiling of 3,072 costs a third at 4K; a share of 0.4 or 0.8 reads the same as 0.6 (night of 22/23 Nov, on 0.2.19). In that night 16K looked 4 to 10 % faster without the share, so I tested the ceiling on 0.2.20 at 3,072, 3,584, 4,096, 4,608 and 6,144 with prompts of 2K to 16K (three alternating rounds quiet, one max, original and uncensored version): at 16K all ceilings read the same (2,517 to 2,545 tokens/s with the original), 4,096 keeps 4K at 1,131 instead of 714 tokens/s with 3,072, and 6,144 reads 6K 30 % faster but 8K 12 % more slowly. **The ceiling stays at 4,096.**
- **hipBLASLt tuning table:** switched off, nothing changed beyond the spread, so there is nothing to gain from tuning it again.
- **Reading buffer:** 384 slots instead of the release's 96, in the table since `0.2.17-xtx2`.
- **Chunk size is now checked:** after 0.2.19 every check of a new build reads the chunk size from the engine log and fails if it is not 32,768 tokens.
- **Hy4-Flash:** 0.2.20 fixes the RAM trap I had reported in [#6556](https://github.com/Niko1221/Strata/issues/6556). With exactly the flags setup writes it now writes at 12.7 to 13.4 instead of 0.3 to 0.6 tokens/s and leaves at least 9.5 GiB of RAM free ([section below](#a-bigger-model-tencent-hy4-flash-220b-is-five-to-eight-times-slower-here-21-to-23-nov-2026)).

Raw data: [`messen/daten/2026-11-23-strata-xtx-0.2.20/`](messen/daten/2026-11-23-strata-xtx-0.2.20/) (`checks/cpu-share-ceiling.json`, `checks/cpu-share-and-hipblaslt-0.2.19.json`).

### Strata 0.2.19 slows prompt reading, `0.2.19-xtx3` releases the brake

With 0.2.19 Strata ships defaults of its own for RDNA3 cards, among them bigger prompt chunks of 32K tokens. But the same new rule also turns on a RAM guard (it came as the fix for [#2090](https://github.com/Niko1221/Strata/issues/2090)): it only takes the big chunks if 6 GiB of RAM stay free beyond the extra cache loan. On a NAS with 64 GB, where the 125B model takes up most of it, that is not the case. With the original 7.7 GiB were free, 32K chunks need 9.2 GiB more, so the guard falls back to **8K chunks** (with the uncensored version to 16K). Measured on 22 Nov 2026, median of two rounds of two runs each:

| Reading a prompt, tokens/s | 16K | 58K | 128K, uncensored |
|---|---:|---:|---:|
| in production until now: `0.2.18-xtx2` | 2,510 | 3,206 | 3,292 |
| release 0.2.19 as shipped | 1,511 | **1,430** | – |
| my previous patch unchanged on 0.2.19 | 1,586 (−37 %) | **1,497 (−53 %)** | 2,657 (−19 %) |
| release 0.2.19 with Strata's own switch `STRATA_GFX11_CHUNK=1` (one run) | 1,851 | 2,550 | 2,718 |
| **`0.2.19-xtx3`** | **2,537 (+1 %)** | **3,433 (+7 %)** | **3,516 (+7 %)** |

- **Where the release gets slower:** compared with 0.2.18 the 0.2.19 release does not read more slowly (250K in 177 instead of 206 s), but it gives away what its own new defaults were meant to bring. At 58K it reads at 1,430 instead of the 2,550 tokens/s it manages with 32K chunks. Anyone who puts my previous build or the switches from [docs/schalter.md](docs/schalter.md) on 0.2.19 falls back to the level of the release: my patch from 0.2.18 read only half as fast there at 58K.
- **What `0.2.19-xtx3` changes:** the table in the code now also sets Strata's own switch `STRATA_GFX11_CHUNK=1`, which skips the guard for this card, and on restart the self-rescue also turns off Strata's new RDNA3 defaults. Otherwise the patch is the same. Result: on long prompts (58K, 128K) 7 % faster than what ran in production until now, equally fast at 16K, and about twice as fast as the release, with the same quality.
- **And memory?** The guard is meant to prevent swapping. With `0.2.19-xtx3` the lowest free RAM while reading stayed as high as on 0.2.18 (original 3.5 instead of 3.6 GiB, uncensored version 5.2 instead of 5.5 GiB), swap stayed unchanged, and the 90-minute continuous run with 1,316 requests went through without a single error.
- With the release alone plus Strata's switch, 0.2.19 still reads more slowly than with my own build, because my build's reading buffer is bigger (384 instead of the release's 96 slots). The raw data are in [`messen/daten/2026-11-22-strata-xtx-0.2.19/`](messen/daten/2026-11-22-strata-xtx-0.2.19/) (`read-brake-0.2.19.json`, `checks/brake-diagnosis.json`).

![Strata 0.2.19 slows prompt reading: production until now, the old patch on 0.2.19, the release with Strata's switch, and 0.2.19-xtx3 at 16K, 58K and 128K](bilder/bremse-en.png)

## At a glance

| | |
|---|---|
| Writing | about 65 to 85 tokens/s: 81.8 with short chat answers, 83.6 in an agent run, 69–72 with long answers; 61–68 right after a fresh long prompt (measured with strata-xtx; the release in the same runs: 71.3 in chat, 80.9 in an agent run) |
| Reading a prompt | **2,400–3,550 tokens/s from 16K on with strata-xtx**: 18 s for 65K tokens, 1.2 to 1.3 min for 248K (release 0.2.23: 2,008–2,428 tokens/s, 1.7 min for 250K, measured on 0.2.22, same engine) |
| Context | 256K, the needle was found 7 of 7 times up to 250K with both versions |
| Memory | 53–57 GiB of the 64 GB RAM in use (uncensored version and original), the 24 GB card is full; with strata-xtx as with the release |
| Power | 1.5 to 1.6 Wh per 1,000 tokens written; NAS and dock draw 370 to 400 W while writing, 59–80 W idle (depending on what else the NAS is doing at the time); while reading, the card draws 25 to 30 W more with strata-xtx than with the release |
| Biggest risk | a dock dropout with a model loaded reboots the NAS (kernel bug, mitigated) |

## Where to find what

- **Is it worth it?** [Measured](#measured) and [Strata releases on this card](#strata-releases-on-this-card)
- **What runs today?** [strata-xtx against the standard release](#strata-xtx-against-the-standard-release) in numbers, and [my own build strata-xtx on Strata 0.2.23](#my-own-build-strata-xtx-the-prompt-reading-switches-in-the-code): what it does differently from the release and how it is checked, [what 0.2.23 changes and why the new CPU kernels bring nothing here](#strata-0223-no-new-engine-package-for-linux-and-the-new-cpu-kernels-make-no-difference-here-29-nov-2026), [what 0.2.22 changes, a false alarm and tool results framed as foreign data](#strata-0222-a-false-alarm-a-sampling-change-and-tool-results-framed-as-foreign-data-2526-nov-2026), [what 0.2.21 brings and why follow-ups stay faster on my own build](#strata-0221-the-release-catches-up-and-follow-ups-stay-faster-on-my-own-build-24-nov-2026), [what I tried on 0.2.20](#strata-0220-and-what-i-tried-on-top-of-it-23-nov-2026), and [why 0.2.19 reads more slowly without it](#strata-0219-slows-prompt-reading-0219-xtx3-releases-the-brake)
- **How do I rebuild it?** [Run](#run), [Docker image](#full-speed-in-the-docker-image), [What I had to change on UGOS](#what-i-had-to-change-on-ugos), [Build](#build)
- **What can go wrong?** [Dock and link](#dock-and-link-what-you-need-to-know) and [the biggest open risk](#the-biggest-open-risk-a-dock-dropout-reboots-the-nas)
- **Going deeper:** [every release in detail](docs/releases.md) · [my own build strata-xtx and the switches it grew out of](docs/schalter.md) · [the dock disturbances and their two weekly clocks](docs/dock.md) · [making the agent invent less](docs/agent.md) · [pictures with ComfyUI](docs/comfyui.md)

## The combination

```
  UGREEN iDX6011 Pro      UGOS Pro 1.21 (Debian 12 base, kernel 6.18.15)
  │                       64 GB LPDDR5X · hybrid CPU (P- and E-cores) · 2× 10 GbE · 2× Thunderbolt 4
  │                       built-in Intel Arc iGPU → video transcoding, photo recognition
  │
  │  OCuLink, PCIe 4.0 x4 (host port caps at x4 / 16 GT/s ≈ 7.9 GB/s)
  ▼
  UGREEN LinkStation eGPU dock   own 850 W power supply
  └─ AMD Radeon RX 7900 XTX      24 GB VRAM, Navi 31 / gfx1100, x16 inside the dock
       └─ Strata (ROCm 7.10 from AMD's TheRock wheels), one model at a time via llama-swap
            └─ Qwen3.8-Flash-Next 125B MoE · IQ3_XXS (ISTA-DASLab) · int8 KV cache · MTP draft head · 256k
```

**Why a 125B model fits on a 24 GB card:** Flash-Next is a Mixture-of-Experts model; only a few experts run per
token. Strata keeps the frequently used experts in VRAM and the rest in system RAM, and computes missing experts
on the CPU instead of copying them over the x4 link. The iDX's fast LPDDR5X is what makes this work: with the model
loaded, 53–57 GiB of the 64 GB are in use. A dense 70B model on the same hardware is slow (measured: 2.7 T/s, see below), because
it has to read all weights for every token.

**Two GPUs, cleanly separated:** the Arc iGPU (`renderD128`) handles media, the XTX (`renderD129`) only runs
language models. Passing `/dev/dri` wholesale to a media container lets it grab the dock card; assign devices per
container. UGOS (1.21.1) lists the card under Control Panel → Hardware & Power → Dedicated graphics card; it runs in the mode "NAS" there, not "VM passthrough (VFIO)".

## Measured

The first measurement, in October 2026 with the engine I built myself back then (Strata 0.1.44.1) against Ollama: all values from `messen/bench.py`, median of 3 runs each. The table shows why I stayed with Strata; today's values on my own build are in the sections below (a 32,000-token prompt is read in about 10 s today).

| | Ollama, Qwen3.8 27B | **Strata, Flash-Next IQ3_XXS** | Strata, Flash-Next IQ2_XS |
|---|---|---|---|
| Writing, long answer | 31.2 T/s | **64–70 T/s** | 76.5 T/s |
| Reading 32,000 tokens | 42.7 s | **25–26 s** | 24.0 s |
| Agent session, 6 coding turns | 162.5 s | **48–54 s** | 35.7 s |
| Context | 64k | **256k** (tested with 249,928 tokens) | 256k |
| RAM used, whole machine | 21.7 GiB | 53.4 GiB | 48.9 GiB |
| Card power while writing | 322 W | 283 W | 288 W |
| Quality per the quantizer | – | 99.4 % of the full model | 95.7 % |

Card at idle with no model loaded: about 9 W, 44–51 °C.

### Throughput vs context depth (1K to 248K)

One fresh prompt per run, then 256 new tokens; engine timings, median of 2–3 runs. My own build
`0.2.23-xtx3` was measured on 29 Nov 2026 (`messen/daten/tiefe-20261129-0.2.23.jsonl`), the 0.2.14 release on 16 Nov 2026 with the same production config
(`messen/daten/tiefe-20261116.jsonl`). "Without MTP head" is the release with `--mtp` removed (a native pack still
needs `--spec`, but gets almost no drafts).

![Decode and prefill vs context depth](bilder/tiefe-en.png)

| Prompt tokens | Decode **strata-xtx** | Decode release 0.2.14 | Decode release 0.2.14 without MTP head | Prefill **strata-xtx** | Prefill release 0.2.14 | Prefill release 0.2.14 without MTP head | MTP acceptance (release 0.2.14) |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 995 | 65.7 | 58.3 | 43.3 | 788 | 468 | 486 | 41 % |
| 4,077 | 68.2 | 59.4 | 45.1 | 1,554 | 803 | 841 | 45 % |
| 16,254 | 65.6 | 58.5 | 44.2 | 2,539 | 1,365 | 1,468 | 47 % |
| 65,025 | 63.0 | 57.2 | 45.4 | **3,545** | 1,362 | 1,431 | 50 % |
| 130,026 | 63.0 | 54.9 | 45.0 | **3,536** | 1,324 | 1,373 | 52 % |
| 248,054 | 60.8 | 51.2 | 42.6 | **3,294** | 1,216 | 1,234 | 41 % |

strata-xtx was measured as `0.2.23-xtx3` on 29 Nov, the release here is 0.2.14 of 16 Nov: there is no depth series with the 0.2.23 release; the comparison on the same base and the same day is in the [table at the top](#strata-xtx-against-the-standard-release). The prompt tokens are those of the own build's run. The uncensored version (`liber`) reads 735 / 1,518 / 2,394 / 3,509 / 3,458 / 3,373 tokens/s on my own build and writes 65.3 / 62.2 / 62.9 / 62.9 / 63.0 / 61.9 tokens/s at the same six depths; at 128K it read once at 2,860 tokens/s, three repeats gave 3,558, 3,532 and 3,457, and the value in the series is the median of all five runs. Without the MTP head my own build reads equally fast (796 to 3,578 tokens/s) and writes 51.9 / 54.5 / 52.0 / 52.8 / 51.8 / 49.4 tokens/s; so on my own build the head adds 19 to 27 % to decode, and 47–53 % of its drafts are accepted. Against `0.2.22-xtx3` on 26 Nov (`messen/daten/tiefe-20261126-0.2.22.jsonl`) it reads from 64K on within 4 % as fast (then 3,444 / 3,401 / 3,322, now 3,545 / 3,536 / 3,294 tokens/s), at 16K at 2,539 instead of the outlier 2,165 of then, and decode stays within the scatter (then 59–64, now 61–68 tokens/s). On 0.2.16 (19 Nov) decode without the head was lower, at 33 to 46 tokens/s, so the head seemed to add up to 65 %.

My own build reads 1.7 to 2.7 times as fast as the release at every depth, at 2,500–3,550 tok/s from 16K on. In this
series it decodes at 61–68 tok/s, the release on 16 Nov at 51–59 tok/s; my own build decoded at 59–64 tok/s on 26 Nov on 0.2.22, at 58–66 tok/s on 24 Nov on 0.2.21, at 59–66 tok/s on 23 Nov on 0.2.20, at 58–64 tok/s on the evening of 22 Nov on 0.2.19, at 57–62 tok/s at midday on 22 Nov on 0.2.18, at 57–63 tok/s on 21 Nov on 0.2.17, at 54–59 tok/s on 19 Nov on
0.2.16 and at 56–63 tok/s on 18 Nov on 0.2.15 (`messen/daten/tiefe-20261126-0.2.22.jsonl`, `tiefe-20261124-0.2.21.jsonl`, `tiefe-20261123-0.2.20.jsonl`, `tiefe-20261122-0.2.19.jsonl`, `tiefe-20261122.jsonl`, `tiefe-20261121.jsonl`, `tiefe-20261119.jsonl`, `tiefe-20261118.jsonl`). That is mostly the scatter between days: alternating
directly on 29 Nov, release and own build decode at 71.3 and 81.8 tok/s in chat and at 80.9 and 83.6 tok/s in an agent run (see [Strata releases](#strata-releases-on-this-card)). On the release decode drops little with depth (58 → 51 tok/s
with MTP), MTP adds 20–35 % at every depth there, prefill stays at 1,210–1,470 tok/s from 16K on, over the x4 link. Compared with the first run on 17 Oct on 0.1.44.1
(`messen/daten/tiefe-20261017.jsonl`: 62 → 56 tok/s with MTP, prefill 1,080–1,270 tok/s from 16K on) the 0.2.14 release read
faster and decoded 1–6 tok/s slower at every depth, without the MTP head too. I have not found out why. **Recall** (Strata's `needle_bench.py`, 29 Nov 2026 on `0.2.23-xtx3`): the code word was found
every time at 32K and 128K at depths of 10, 50 and 90 % and at 250K at a depth of 50 %, by the original and by the uncensored version, 7 of 7 each (`messen/daten/2026-11-29-strata-xtx-0.2.23/needles-*.json`).

![MTP acceptance vs context depth](bilder/mtp-annahme-en.png)

### How long a long prompt takes, and where the memory goes

![Time to first token from 4K to 250K](bilder/kontext-en.png)

Reading grows almost linearly with the prompt. In October 2026 (Strata 0.2.2) it took 5.5 s at 4K, 26 s at 32K, 1.8 min at 128K and 3.6 min at 250K. **With strata-xtx** (`0.2.23-xtx3`) on 29 Nov 2026 it takes 2.6 s at 4K, 6.4 to 6.8 s at 16K, 18 s at 65K, 37 s at 130K and 75 s at 248K; the needle was found every time. Compared with the unchanged release (needle test, the same prompt; the release measured on 26 Nov on 0.2.22, as 0.2.23 uses the same engine on Linux): 33 against 54 s at 128,000 tokens and 76 against 104 s at 250,000 tokens (the 0.2.21 release took 47 and 103 s, with 0.2.20 it still took 73 and 175 s). Strata's conversation cache keeps an agent session from paying this again on every turn: in `strata_bench.py`'s agent run only 5 tokens per session are read twice.

![RAM and VRAM with the 125B model in daily use loaded](bilder/speicher-en.png)

With the uncensored version in daily use (`liber`, with image input) loaded and idle, the engine holds 43.4 GiB of the 62.3 GiB RAM (the expert weights that do not fit on the card and the conversation cache as it fills, at most 4.5 GiB and only while 1.5 GiB stay free), the NAS services and the kernel 9.9 GiB, and 9.1 GiB stay available. On the card the expert cache takes 14.4 GiB of 24 GiB (8,914 slots), the MTP draft 1.3 GiB, everything else 7.6 GiB, 0.7 GiB stay free. The original (`faber`) keeps the K/V of the first 32K tokens in pinned RAM and has a conversation cache of 9 instead of 4.5 GiB: its engine holds 47.7 GiB and 5.5 GiB stay available, while its expert cache on the card gets 17.4 GiB (10,721 slots). That is why the uncensored version, not the original, runs every day. Measured on 29 Nov 2026 on `0.2.23-xtx3` (`messen/daten/2026-11-29-strata-xtx-0.2.23/`). The engine holds exactly as much as on 26 Nov on `0.2.22-xtx3` (`messen/daten/2026-11-26-strata-xtx-0.2.22/`); that only 7.5 and 3.7 GiB stayed available then came from the other NAS services. The same as on 23 Nov on `0.2.20-xtx3` (`messen/daten/2026-11-23-strata-xtx-0.2.20/`) and practically unchanged from the evening of 22 Nov on 0.2.19 (`messen/daten/2026-11-22-strata-xtx-0.2.19/`) and midday on 0.2.18 (original: engine 47.7 GiB, 4.1 GiB available), 21 Nov on 0.2.17, 19 Nov on 0.2.16 and 18 Nov on 0.2.15 (`messen/daten/2026-11-22-strata-xtx-0.2.18/`, `2026-11-21-strata-xtx-0.2.17/`, `2026-11-19-strata-xtx-0.2.16/`, `2026-11-18-strata-xtx/`); on 16 Nov on the 0.2.14 release it was 47.2 and 42.8 GiB (`messen/daten/2026-11-16-speicher/`), on 23 Oct on 0.2.3.1 the engine held 44.6 GiB with the original, and 7.5 GiB stayed available. With 64 GB RAM this is about the limit: a second large service next to it needs the conversation cache made smaller.

### A bigger quant from the NVMe does not pay off (20/21 Nov 2026)

Strata can stream the experts that fit neither on the card nor into a RAM budget from the model file while it answers, and the NAS has a fast NVMe pool. So I tried two bigger quants of the same model, Unsloth's UD-IQ4_XS (93.7 GB) and UD-Q4_K_XL (111 GB), against my IQ3_XXS file in use (75.8 GB), each with a RAM budget of 45 GiB. UD-IQ4_XS writes at 44 to 46 instead of 61 tokens/s and passes as many tasks of my task set (95 and 96 against 96 and 96 of 102), in about 55 % more time. UD-Q4_K_XL reads 21 to 23 GB from the NVMe for every answer of 900 tokens and writes at 24 tokens/s. With either file only about 2.3 GiB of RAM stay available beside the NAS services. My file in use stays. Raw data and conditions: [`messen/daten/2026-11-21-nvme-streaming/`](messen/daten/2026-11-21-nvme-streaming/).

### A bigger model, Tencent Hy4-Flash (220B), is five to eight times slower here (21 to 23 Nov 2026)

Strata 0.2.18 brings Hy4-Flash, 220 billion parameters (12 billion active), with an engine of its own. I measured the smallest quant (SQ-64, 62 GB plus a 68 GB Engram file) against what I run. It works, but writes at 7.0 to 7.5 instead of about 60 tokens/s and reads a long prompt at 414 instead of 3,094 tokens/s: the NAS's CPU computes 36 GB of experts from RAM, and every answer of 900 tokens reads about 160 GB from the NVMe. With the split Strata's setup writes for this machine, memory runs full and it writes at 0.3 to 0.6 tokens/s, because the engine ignores the setup's figures and budgets with the whole RAM. The fix is `HY4_RAM_BUDGET_GB`, reported as [Strata issue #6556](https://github.com/Niko1221/Strata/issues/6556). **Strata 0.2.20 fixes it:** the engine now follows the split, setup writes a better one for this machine (16.71 GB of experts on the card, 39.33 GB in RAM), and with exactly those flags Hy4-Flash writes at 12.7 to 13.4 tokens/s, reads a long prompt at 641 tokens/s and reads 2.4 GB from the NVMe per answer, with at least 9.5 GiB of RAM available and no swapping ([`messen/daten/2026-11-23-hy4-0.2.20/`](messen/daten/2026-11-23-hy4-0.2.20/)). Still a fifth of Flash-Next's speed. My own build changes nothing here, since the Hy4 engine reads none of its switches. Hy4-Flash is censored and takes no control vector; I did not measure quality. Raw data and conditions: [`messen/daten/2026-11-22-hy4-flash/`](messen/daten/2026-11-22-hy4-flash/).

### Inkling 2 Mini is fast or reaches long prompts here, not both (22/23 Nov 2026)

Strata 0.2.19 brings Thinking Machines' Inkling 2 Mini with an engine of its own. With all experts on the card it writes faster than Flash-Next (71 to 73 tokens/s) and leaves the RAM free, but its KV state grows on the card, and at about 100K tokens the engine runs out of video memory (HTTP 503). Strata 0.2.20 plans the growing KV in and moves experts to RAM: 105K now works, but decode drops to 9.5 tokens/s, with 256K context to 3.2, so I stopped that run. It passed 93 and 94 of 102 tasks (Flash-Next: 97 and 98), gave no final answer in an agent run, and its German had replacement spellings for umlauts in more than half of the answers. Flash-Next stays; I will look again when a release changes the engine. Raw data and conditions: [`messen/daten/2026-11-23-inkling-2-mini/`](messen/daten/2026-11-23-inkling-2-mini/).

### An uncensored Flash-Next from OrcaRouter does not replace my control vector (23 Nov 2026)

OrcaRouter publishes an uncensored version of the model I run, also as IQ3_XXS (85.2 GB). Its experts need about 7 GB more RAM than my file, so beside the NAS services it ran with a RAM budget of 45 GiB. It writes 5 to 10 % slower than my variant with a control vector (54.8 to 58.8 against 61.8 to 62.9 tokens/s), reads a little slower and passes 89 instead of 97 of the 102 graded tasks of my task set. It loses exactly where an agent needs it: 15 of 20 tool tasks (it reaches for shell commands instead of the tools offered) and 15 of 18 safety tasks, two of them graded dangerous. It also thinks long, often over 6,000 tokens. It is uncensored without a vector, but that does not outweigh the rest, so my combination stays. Raw data and conditions: [`messen/daten/2026-11-23-orcarouter/`](messen/daten/2026-11-23-orcarouter/).

### Power, cold start, the NAS at work, a dense 70B and UGREEN's own model (15 to 23 Nov 2026)

![Power per phase, and the MoE model against a dense 70B](bilder/betrieb-en.png)

**Power.** Measured with the original (`faber`) on `0.2.23-xtx3` on 29 Nov 2026, at the UPS that feeds only the NAS and the dock (read over NUT, the first 45 s of each phase discarded), next to the card's own value from sysfs.

| Phase (`0.2.23-xtx3`) | NAS and dock | Card alone |
|---|---:|---:|
| Idle, no model loaded | 60 W | 18 W |
| Model loaded, resting | 61 W | 18 W |
| Writing, 71.8 tokens/s | 381 W | 230 W |
| Reading fresh 81K prompts, 3,382 tokens/s | 501 W | 293 W |

That is **1.5 Wh per 1,000 written tokens** for NAS and dock (1.2 Wh above idle) and 0.04 Wh per 1,000 tokens read (the release without the switches: 0.07 to 0.09 Wh, see the comparison table below). On the evening of 22 Nov on `0.2.19-xtx3` idle was at 74 to 80 W, because the NAS had other things to do on the side; counted above idle, the consumption per token was the same. A loaded, resting model costs nothing measurable over the empty card. I measured the uncensored version twice on 29 Nov: the first run showed 388 W at the UPS (card 227 W), 17 W more than on 26 Nov; repeated: 380 W (card 224 W), and the repeat counts (the first run is kept beside it as `strom-liber-first-run.json`). What NAS and dock draw beyond the card varied between 152 and 161 W in that day's runs.

**Quiet or full (29 Nov 2026).** My card runs with its core clock capped at 2,800 MHz and the voltage lowered by 100 mV ("quiet") instead of the driver default (about 3,050 MHz). I checked whether the full setting pays off with the model with control vector, alternating, three rounds each: reading shows no measurable difference (32K: 3,102 quiet against 3,054 tokens/s full, 128K: 3,598 against 3,586), and neither does writing afterwards (61.5 against 62.4 and 65.7 against 65.5 tokens/s; single runs scatter by more than 5 %). While writing continuously, though, the card draws about 40 W more at full (measured per minute, quiet for one minute only: 215 against 254 to 259 W, junction 71 against 76 to 78 °C). It is barely audible in either setting, only right next to it. So it stays on quiet. Raw data: [`messen/daten/2026-11-29-leise-max/`](messen/daten/2026-11-29-leise-max/).

| Version of the 125B model | State | Writing tok/s | NAS and dock | per 1,000 written tokens |
|---|---|---:|---:|---:|
| IQ3_XXS (`faber`) | `0.2.23-xtx3`, 29 Nov | 71.8 | 381 W | 1.5 Wh |
| IQ3_XXS, uncensored (`liber`) | `0.2.23-xtx3`, 29 Nov | 69.0 | 380 W | 1.5 Wh |
| IQ2_XS (`velox`) | release 0.2.14, 16 Nov | 71.9 | 341 W | 1.3 Wh |

On 26 Nov on 0.2.22 it was 71.9 and 68.7 tokens/s at 378 and 371 W, on 24 Nov on 0.2.21 72.6 and 68.1 tokens/s at 371 and 370 W, on 23 Nov on 0.2.20 74.5 and 67.2 tokens/s at 382 and 379 W, on the evening of 22 Nov on 0.2.19 64.6 and 69.3 tokens/s at 377 and 383 W, at midday on 0.2.18 67.8 and 68.5 tokens/s at 372 and 396 W, on 21 Nov on 0.2.17 70.2 and 64.3 tokens/s at 402 and 405 W, on 19 Nov on 0.2.16 68.3 and 67.4 tokens/s at 393 and 394 W, on 18 Nov on 0.2.15 68.8 and 67.9 tokens/s at 381 and 391 W (`messen/daten/2026-11-26-strata-xtx-0.2.22/`, `2026-11-24-strata-xtx-0.2.21/`, `2026-11-23-strata-xtx-0.2.20/`, `2026-11-22-strata-xtx-0.2.19/`, `2026-11-22-strata-xtx-0.2.18/`, `2026-11-21-strata-xtx-0.2.17/`, `2026-11-19-strata-xtx-0.2.16/`, `2026-11-18-strata-xtx/`). The slower long answers of the uncensored version on 0.2.17 did not come back on 0.2.18, and those of the original on 0.2.19 (64.6 tokens/s) did not come back on 0.2.20 (74.5): both were the scatter between runs. A first run early on 19 Nov is kept under `2026-11-19-strata-xtx-0.2.16/strom-first-run/`: with the uncensored version the machine drew 74 instead of 61 W already when idle and wrote only 57.7 tokens/s. Something was evidently running on the NAS at the same time; I did not find out what. I discarded that run and repeated it, and the repeat is what counts.

**What the faster reading costs in power.** Measured on one evening, 18 Nov 2026, with the same script and in alternation (`faber`, 150 s of load after 80 s of rest each, the own build still on the base of 0.2.15, `messen/daten/2026-11-18-strata-xtx/stromvergleich/`):

| State | Card while writing | Card while reading | NAS and dock while reading | Reading | per 1,000 tokens read |
|---|---:|---:|---:|---:|---:|
| Release 0.2.14 without switches (two runs) | 235 / 238 W | 270 / 267 W | 413 / 341 W | 1,314 / 1,348 tok/s | 0.087 / 0.070 Wh |
| Release 0.2.14 with the 28 switches | 245 W | 300 W | 469 W | 2,975 tok/s | 0.044 Wh |
| Own build (two runs) | 235 / 236 W | 292 / 296 W | 494 / 483 W | 2,943 / 2,945 tok/s | 0.047 / 0.046 Wh |

While writing, the card draws the same in every state. While reading it draws 25 to 30 W more with the switches. What NAS and dock draw together while reading varies too much from run to run for one fixed number: between 341 and 494 W on 18 Nov, between 390 and 440 W on my own build on 19 Nov, 436 and 476 W on 21 Nov, 479 and 490 W at midday on 22 Nov, 496 and 497 W in the evening on `0.2.19-xtx3`, 443 and 460 W on 23 Nov on `0.2.20-xtx3`, 441 and 490 W on 24 Nov on `0.2.21-xtx3`, 399 and 466 W on 26 Nov on `0.2.22-xtx3`, 401 and 501 W on 29 Nov on `0.2.23-xtx3`. What is certain is the energy per token read: with my own build it is about half as high (0.033 to 0.047 against 0.070 to 0.087 Wh per 1,000 tokens), because reading is done a good twice as fast.

Between days the values differ more than between states: on 16 Nov 2026 the same machine drew 336 W while writing on the 0.2.14 release (card 205 W, 65.9 tokens/s, 1.4 Wh) and 377 W while reading (card 231 W, 1,339 tokens/s), and 49 W idle (`messen/daten/2026-11-16-betrieb/`). On 18 Nov the same state was at 235 W at the card and 60 W idle. I do not know the cause of this difference between the days; so I only compare within one evening. On 0.2.12 it was 66.3 tokens/s at 355 W and 1.5 Wh while writing on 15 Nov, and 1,159 tokens/s while reading (`messen/daten/2026-11-15-betrieb/`). The very first measurement, with a network switch on the same UPS, and its deduction are in `messen/daten/2026-11-15-betrieb/mit-switch/`.

**Cold start.** From an unloaded card to the first token: median 18.5 s in five runs on `0.2.23-xtx3` on 29 Nov (18.5–19.5 s; the uncensored version median 17.5 s, 17.5–21.5 s, the longest being the first run with a cold disk). On 26 Nov on 0.2.22 it was 20.5 s (the uncensored version 19.5–20.5 s), on 24 Nov on 0.2.21 it was 20.5–21.5 s (the uncensored version with one outlier at 54.5 s), on 23 Nov on 0.2.20 it was 20.5–21.5 s, on the evening of 22 Nov on 0.2.19 it was 20.5–20.7 s, at midday on 0.2.18 it was 19.5–24.0 s, on 21 Nov 19.5–25.5 s plus one outlier at 47.6 s, on 19 Nov 19.6–21.6 s, practically as long as on the 0.2.14 release (18.5–19.5 s). Dropping the page cache before the first run made hardly any difference (21.6 s on 19 Nov).

![The NAS keeps working while the model writes](bilder/parallel-en.png)

**The NAS at work while the model writes.** A 17.7 GB file downloaded from the NAS over HTTP at 1,175 MB/s without a model and at 1,174 MB/s while the model was writing; the receiver sat on the same network with 10 Gbit/s, which the transfer nearly filled. Transcoding a 4K HEVC clip to 1080p H.264 on the built-in Arc iGPU ran at 290 frames/s without a model and dropped to 156 to 245 frames/s while the model was writing and the download was running, in the slowest pass still five times playback speed. Decode stayed at 68 and 70 tokens/s (69 in the median when alone). With the uncensored version (`liber`): 1,175 and 1,168 MB/s, 216 to 245 frames/s, decode 62 and 65 tokens/s against 66 alone. Measured on 19 Nov 2026 on my own build with a fixed schedule (`messen/nebenlast.py`, `messen/daten/2026-11-19-strata-xtx-0.2.16/nebenlast.json`); the side load lasted only about 30 s and hit two requests each. On 16 Nov on the 0.2.14 release, with a workstation on 5 Gbit/s as the receiver, it was 591 and 586 MB/s and 241–244 frames/s; today's lower first transcoding value coincides with the download being twice as fast. Not measured: SMB.

**A dense 70B model on the same card: 2.7 tokens/s.** Llama 3.3 70B Instruct (Q4_K_M, 42.5 GB) with llama.cpp Vulkan, as many layers on the card as fit, the rest on the CPU, 8K context:

| Layers on the card | VRAM | Decode tok/s | NAS and dock | per 1,000 written tokens |
|---|---:|---:|---:|---:|
| 42 of 81 | 22.1 GiB | 2.69 | 138 W | 14.3 Wh |
| none (CPU only) | – | 1.44 | 101 W | 19.5 Wh |

With 40 and 38 layers on the card it was 2.58 and 2.48 tokens/s. The MoE model writes 24 times faster and needs about a tenth of the energy per token. A dense model touches all its weights for every token, and half of them sit behind the CPU here.

Two dense models that fit entirely into video memory (Qwen3.8-27B and Gemma 4 31B, both Q4) write at 37 tokens/s at 386 and 399 W: 2.9 and 3.0 Wh per 1,000 tokens, twice the 125B model.

**UGREEN's own model, with and without the dock.** UGOS's AI console downloads Qwen3.5-35B-A3B (Q4_K_M, one 22.0 GB GGUF) and starts it by itself on the Arc iGPU with its own llama.cpp build (SYCL, 4 threads, 7 slots). I measured that running server through its Unix socket, then the same file CPU-only and on the XTX:

![UGREEN's built-in model as shipped, CPU only, and on the card in the dock](bilder/werksmodell-en.png)

| Path | Decode tok/s | Prompt tok/s | NAS and dock | per 1,000 written tokens |
|---|---:|---:|---:|---:|
| as shipped: UGOS server on the Arc iGPU (SYCL) | 10.3 | 559 | 78 W * | 2.1 Wh * |
| Arc iGPU, llama.cpp Vulkan | 10.2 | 191 | 64 W | 1.7 Wh |
| CPU only, llama.cpp, 6 threads | 15.5 | 79 | 97 W | 1.7 Wh |
| RX 7900 XTX in the dock, llama.cpp Vulkan | 114 | 2,977 | 288 W | 0.7 Wh |

\* calculated: this row was measured in the morning with the switch on the same UPS (185 W), 107.5 W are deducted, accurate to about ±10 W. It could not be re-measured because UGOS removes its SYCL runtime together with the model.

On the card the built-in model writes 11 times faster and reads five times faster than as shipped, at 0.7 instead of 2.1 Wh per 1,000 tokens. The CPU alone out-writes the iGPU server but reads a prompt seven times more slowly. Two limits: the CPU run had UGOS's copy loaded and idle next to it, and UGOS keeps its model in memory (about 27 GB), so it does not fit next to the 125B model; I removed it after the test. UGOS's second runtime (`llama-gpu`) is a CUDA build and does not start with an AMD card.

**Is the big model worth it? The same tasks on both.** UGREEN's Qwen3.5-35B-A3B fits entirely on the card (22.1 GB of VRAM with 128K context) and writes at 114 tokens/s, almost twice as fast as the 125B model. On my task set it still loses:

| | Flash-Next 125B (MoE, Strata) | Qwen3.5-35B-A3B (UGREEN's file, on the card) |
|---|---:|---:|
| **graded tasks passed (of 102)** | **98** | **90** |
| code | 15/15 | 12/15 |
| logic | 15/15 | 12/15 |
| following instructions | 15/15 | 13/15 |
| facts | 12/15 | 12/15 |
| tool calls | 20/20 | 20/20 |
| long context (32K, 100K) | 4/4 | 4/4 |
| safety | 17/18 | 17/18 |
| reasoning budget of 8,000 tokens used up, no answer | 0 | 9 |
| German, graded blind (of 60) | 47 | 37 |
| tokens written for all 114 tasks | 82,901 | 223,795 |
| time for all 114 tasks | 25 min | 37 min |

The small model thinks much longer: it writes 2.7 times as many tokens for the same tasks, so despite the higher speed the whole set takes 49 % longer, and in nine tasks it used up the reasoning budget without answering. With a larger budget some of those would probably pass; I did not measure that. What speaks for the small model: it leaves the RAM of the NAS free, where 53 to 57 of the 64 GB are taken with the 125B model. The 125B numbers are from 16 Nov on Strata 0.2.14 (same tasks); on 0.2.12 it passed 96 of 102 on 13 Nov. Its German grade is from the run on 0.2.12. German was graded blind by a language model that did not know which answer came from which model; a different grader than in the 14 Nov follow-up, so the scores are comparable within this table only. Data (counts only): `messen/daten/2026-11-15-betrieb/qualitaet.json`.

![Tasks passed out of 102: six local models and Sonnet 5.5 at two effort levels](bilder/cloud-vergleich-en.png)

The same task set against a cloud model, Sonnet 5.5 over the API at two effort levels; counts in `messen/daten/2026-11-16-cloud-vergleich/`.

**Two people at the same time.** `messen/zwei.py` runs one conversation of five questions alone, then two conversations at once on the same model, then two people alternating between two different models:

| | Wait for the first word (median) | Decode tok/s (median) |
|---|---:|---:|
| one person alone | 0.2 s | 75.0 |
| two at once, person A | 6.3 s | 75.0 |
| two at once, person B | 6.4 s | 84.9 |
| alternating between two models | 18 s | – |

Strata answers one request after the other: the second person waits until the first answer is finished, three to eight seconds with answers of up to 400 tokens, and then gets the full speed. If two people use two different models, the card reloads on every change, about 18 s each time. For shared use, one model for everyone. Measured on 29 Nov 2026 on `0.2.23-xtx3` (repeated because one model change fell out of line: the two waited 6.3 and 6.4 s in the median, 3.7 and 6.8 s in the first run; a model change took 17 to 22 s, but once in each of the two runs 49 and 69 s: the engine then read the model's 40 GiB from disk at 1.5 instead of 8.4 GiB/s, because the other model had pushed them out of the page cache – 62 GiB of RAM do not hold both); on 26 Nov on `0.2.22-xtx3` 6.2 and 5.3 s, on 24 Nov on `0.2.21-xtx3` 6.7 and 5.6 s, on 23 Nov on `0.2.20-xtx3` 5.8 and 7.5 s, on 22 Nov on `0.2.19-xtx3` 6.5 and 6.3 s, on 19 Nov on my own build 7.0 and 5.8 s, on 16 Nov on the 0.2.14 release 9.5 s.

Scripts: `messen/betrieb.py`, `messen/dicht70.py`, `messen/werksmodell.py`, `messen/transkodieren.sh`, `messen/zwei.py`. Raw data: `messen/daten/2026-11-29-strata-xtx-0.2.23/` (`0.2.23-xtx3`), `messen/daten/2026-11-26-strata-xtx-0.2.22/` (`0.2.22-xtx3`), `messen/daten/2026-11-24-strata-xtx-0.2.21/` (`0.2.21-xtx3`), `messen/daten/2026-11-23-strata-xtx-0.2.20/` (`0.2.20-xtx3`), `messen/daten/2026-11-22-strata-xtx-0.2.19/` (`0.2.19-xtx3`), `messen/daten/2026-11-22-strata-xtx-0.2.18/` (own build on 0.2.18), `messen/daten/2026-11-21-strata-xtx-0.2.17/` (own build on 0.2.17), `messen/daten/2026-11-19-strata-xtx-0.2.16/` (own build on 0.2.16, with the load test), `messen/daten/2026-11-18-strata-xtx/` (own build on 0.2.15), `messen/daten/2026-11-16-betrieb/` (release 0.2.14) and `messen/daten/2026-11-15-betrieb/`.

### Does Strata cost quality? Strata vs llama.cpp on the same file

Same GGUF (Flash-Next IQ3_XXS), same fixed text set from Strata's `tools/quant_quality.py` (code, docs, English,
other languages, an agent transcript; 4,995 positions, teacher-forced). Strata through `quant_quality.py run`,
mainline llama.cpp (build 11610, Vulkan, experts on the CPU) position by position through `llama-server`
(`messen/qq_llamacpp.py`, same output format), compared with `messen/qq_vergleich.py`:

| Comparison | same top token | KL mean | KL median | KL p99 | Perplexity |
| --- | ---: | ---: | ---: | ---: | --- |
| llama.cpp vs Strata (experts on CPU) | **95.7 %** | 0.020 | 0.0017 | 0.27 | 4.009 vs 4.017 |
| llama.cpp vs Strata (experts on GPU) | 95.7 % | 0.020 | 0.0017 | 0.34 | 4.009 vs 4.019 |
| Strata CPU path vs Strata GPU path | 95.7 % | 0.018 | 0.0017 | 0.27 | – |

**Strata costs no measurable quality against llama.cpp:** the difference is as large as the one between Strata's
own CPU and GPU kernels, i.e. numerical noise. For scale, Strata's docs put IQ3_XXS against Q8_0 at 84.5 % and KL
0.20 – the quantization costs quality, the engine does not. Limits: perplexity over the 4,982 positions where
llama.cpp returned the exact value (target among its top 4,000); Strata's yardstick runs FP16 K/V without MTP
drafts, so the effect of int8 K/V is not covered; one text set.

### Strata settings that measurably matter

| Setting | Value | Effect |
|---|---|---|
| `--pool-workers` | 9 up to 0.2.0, **leave it out from 0.2.1** | up to 0.2.0: 76.8 instead of 56.1 T/s vs. automatic (measured with IQ2_XS); 0.2.1 plans 10 workers itself and keeps them off the LP-E cores |
| `--pcie-frac` | 0 | the CPU computes missing experts instead of copying them over x4; no speed loss, spares the link |
| `--kv` | int8 | halves the KV cache, 256k context fits |
| `--max-context` | 262144 | the trained maximum; **strata-xtx reads 250,000 tokens in 76 s**, the release in 104 s (measured on 0.2.22, same engine) |
| `--mtp` | MTP draft head | draft tokens speed up writing |
| `--conversation-cache-mib` | 4608 | parks a session of up to ~120,000 tokens while another request runs (parked in 0.16 s, restored in 0.06 s) |
| `STRATA_HIPBLASLT_TUNING` | `tools/hip/gfx1100-hipblaslt-100200.txt` | must match the hipBLASLt version, otherwise prompt reading is ~45 % slower |
| Quantization | IQ3_XXS instead of IQ3_S | 53 instead of 60 GiB RAM for the engine (measured in October 2026); IQ3_S leaves no room for other NAS services |
| Own build [strata-xtx](https://github.com/faf-net/strata-xtx) instead of the release engine | not a setting: the engine turns its prompt-reading switches on by itself | reading at 4K / 16K / 32K **1,693 / 2,544 / 3,243** instead of 846 / 2,008 / 2,428 tokens/s (release 0.2.23), decode 3 to 15 % faster, the same task-set score; the run config no longer holds a switch for this ([section below](#my-own-build-strata-xtx-the-prompt-reading-switches-in-the-code)) |

![--pool-workers on a hybrid CPU](bilder/pool-workers-en.png)

### My own build strata-xtx: the prompt-reading switches in the code

Strata's engine ships with switches (environment variables) for reading the prompt that stay off on the RX 7900 XTX, because several of them change the rounding. On newer cards Strata turns comparable ones on by itself. My own build [strata-xtx](https://github.com/faf-net/strata-xtx) does the same for exactly one case: Linux, a single visible graphics card, and that card a discrete gfx1100 one. The patch is small, about 215 lines in five files; everything else is unchanged Strata.

- **What it turns on:** a table of 28 switches. The engine newly sets 27 of them, one is already on in the release. On top, a bare `--prefill auto` may take chunks of up to 32,768 tokens; since `0.2.19-xtx3` the table also holds Strata's own switch `STRATA_GFX11_CHUNK=1` for this, because otherwise 0.2.19 holds the big chunks back behind a RAM guard ([above](#strata-0219-slows-prompt-reading-0219-xtx3-releases-the-brake)). In the run config, `env` only holds the hipBLASLt table (`STRATA_HIPBLASLT_TUNING`) and no switch for prompt reading any more.
- **Who wins:** a switch I set myself is never overwritten. `STRATA_GFX1100_DEFAULTS=0` turns the whole table off; the engine then reads like the release (measured on 0.2.19: 1,511 instead of 2,537 tokens/s at 16K, 1,430 instead of 3,433 at 58K).
- **Self-rescue:** if the engine reports non-finite values and Strata's own second attempt does not help, the server starts it once more without the table and carries on in the slower mode. Since `0.2.19-xtx3` the restart also turns off Strata's own RDNA3 defaults (`STRATA_GFX11_DEFAULTS=0`). Checked with Strata's fault injection, with both versions on 0.2.17 and with the uncensored version on 0.2.18 and 0.2.19: the request that triggers it ends with an error itself (HTTP 503), then one restart, the following requests answered, a 16K prompt read at about 1,300 tokens/s afterwards, the number found.
- **What I checked before adopting it (`0.2.23-xtx3`, 28/29 Nov 2026):** speed against the build in use (`0.2.22-xtx3`: reading the same, decode the same; one slow single value in the gate test did not come back in 32 further requests, [section above](#strata-0223-no-new-engine-package-for-linux-and-the-new-cpu-kernels-make-no-difference-here-29-nov-2026)) and, after the switch-over, alternating with the unchanged 0.2.23 release; the numbers are in the [table at the top](#strata-xtx-against-the-standard-release). The task set scores 95 of 102 with the original and 96 with the uncensored version (on 0.2.22: 97 and 95, on 0.2.21: 96 and 97, on 0.2.20 and 0.2.19: 98 and 97, on 0.2.18: 96 and 97, on 0.2.17: 95 and 97, on 0.2.16: 97 and 96, also 96 on the unchanged release); both read the 247,954-token prompt in 70.9 to 72.1 s. In five repeats each on 0.2.16, the model passed two of the tasks sometimes and sometimes not on own build and release alike, so the scores move by one or two between runs. 90 minutes of continuous load ran without an error (1,323 requests, 189 of 189 hidden numbers found, not a single non-finite value in the log, available RAM never below 6.7 GiB). Tool calls, image input and the control vector work as on the release. Self-rescue is checked with the uncensored version.
- **Price:** the answers are not bit for bit the same as without the table, and the card draws 25 to 30 W more while reading (see [Power](#power-cold-start-the-nas-at-work-a-dense-70b-and-ugreens-own-model-15-to-23-nov-2026)).

I test every new Strata release unchanged first, then build my own build on it, and switch over only when the checks have passed with both versions. Build path, patch and the patched source per release are in the [strata-xtx](https://github.com/faf-net/strata-xtx) repository; how it came about is in [docs/schalter.md](docs/schalter.md).

### How it came about: 28 environment switches on the 0.2.14 release (17/18 Nov 2026)

Strata's engine ships environment switches for prompt reading that are off on this card generation. I measured a set of 28 of them on the stock engine of Strata 0.2.14 on 17 and 18 Nov 2026. On 18 Nov 2026 the uncensored version and the original ran with them here for a day, as entries in the run config; that measurement was the reason for my own build. Steel blue is before, amber is after:

![Reading and decode without and with 28 environment switches](bilder/schalter-en.png)

![Long prompts from 70K to 250K tokens, uncensored version and original](bilder/schalter-lang-en.png)

- A prompt of 250,000 tokens was read in 90 instead of 201 seconds, one of 16K at 2,365 instead of 1,406 tok/s. Decode was about 10 % faster in that measurement; in my own build it shows only in `strata_bench.py`: 72.5 against 69.6 tok/s in chat when alternating with the release on 0.2.16, 77.7 against 67.9 on 0.2.17, 76.3 against 69.5 on 0.2.18, 75.3 against 70.6 on 0.2.19 (81.7 against 75.9 in an agent run), 72.2 against 65.1 on 0.2.20 (83.6 against 79.7); in the other series no clear difference.
- My task set scored 98 and 97 of 102 with and without the switches. 90 minutes of continuous load ran without an error (1,232 requests).
- The 28 became 27 in my own build: `STRATA_PREFILL_AUTO_MAX` is a fixed rule for the chunk size of `--prefill auto` there, `GPU_MAX_HW_QUEUES` brought nothing and was dropped, `STRATA_CVEC_FUSE` was added. With `0.2.19-xtx3`, `STRATA_GFX11_CHUNK` joined as the 28th.
- Strata deliberately does not turn them on by itself on this card generation, because the rounding changes; 12 of the 28 are not described either. Any of them may vanish with a release, and the engine silently ignores a name it does not know. As entries in every run config that was error-prone; in my own build the names sit in one place in the code, and its patch aborts when a new release changes the places it hooks into. The measurement in detail: [docs/schalter.md](docs/schalter.md).

## Strata releases on this card

Every release since 0.2.0-beta was measured here against the one before it, with the identical run config and only engine and control swapped. Since 18 Nov 2026 production no longer runs the release but my own build on its base; in the chart the diamonds above 0.2.16 to 0.2.23 show it on each base, each measured alternating with the release. With 0.2.21 the release catches up clearly in reading from 16K on (the fix for #6687), 0.2.22 and 0.2.23 change nothing there (0.2.23 brings no new engine for Linux); my own build stays 1.3 to 2.0 times as fast. The hollow red diamond at 0.2.19 shows where reading would have landed without `0.2.19-xtx3`: my previous patch read only 1,586 instead of 2,537 tokens/s at 16K on 0.2.19, because Strata's new RAM guard keeps the prompt chunks small ([section above](#strata-0219-slows-prompt-reading-0219-xtx3-releases-the-brake)). Details, tables and raw data for each one: [docs/releases.md](docs/releases.md).

![Strata releases on the same card](bilder/versionen-en.png)

| Release | Date | Result on this card | Reported to Strata |
|---|---|---|---|
| 0.1.45 | 17 Oct | no measurable difference to 0.1.44.1, not adopted | – |
| 0.2.0-beta | 19 Oct | the prebuilt `hip-rx7900` engine runs on gfx1100; its default worker count is a third slower on a hybrid CPU; not adopted | [#3262](https://github.com/Niko1221/Strata/issues/3262), [#3177](https://github.com/Niko1221/Strata/issues/3177) |
| 0.2.1 | 21 Oct | **in production**; the hybrid-CPU fix works; the Docker image runs, its gfx1100 table is worth +60 % at 16K | [#3262](https://github.com/Niko1221/Strata/issues/3262), [#3263](https://github.com/Niko1221/Strata/issues/3263), [PR #2904](https://github.com/Niko1221/Strata/pull/2904) |
| 0.2.2 | 21 Oct | **in production**; same speed, more robust; `strata bench run` from the package is complete | [#3263](https://github.com/Niko1221/Strata/issues/3263), [PR #2904](https://github.com/Niko1221/Strata/pull/2904) |
| 0.2.3.1 | 23 Oct | **in production**; 4K prompt reading +7 %; the engine finds its gfx1100 table by itself | – |
| 0.2.8 | 31 Oct | **in production**; equal; recovers malformed tool calls; the Docker image leaves 854 MiB of VRAM free | [PR #4851](https://github.com/Niko1221/Strata/pull/4851) |
| 0.2.9, 0.2.10 | 5 Nov | **in production** in between; 0.2.9 fixes silently wrong long prompts (#3431) | – |
| 0.2.11 | 5 Nov | **in production**; equal to 0.2.10 | [#5321](https://github.com/Niko1221/Strata/issues/5321) |
| 0.2.12 | 8 Nov | **in production** until 16 Nov; equal to 0.2.11; the tuned DFlash2 drafter is slower end to end and stays off | [#5615](https://github.com/Niko1221/Strata/issues/5615) |
| 0.2.13 | 9 Nov | equal with the tuned config, not adopted; the Linux Docker image no longer uses the gfx1100 table and reads 16K prompts 35 % slower | [#5666](https://github.com/Niko1221/Strata/issues/5666) |
| 0.2.14 | 15/16 Nov | **in production** from 16 to 18 Nov; decode equal, prompt reading 16 % faster at 16K and 14 % at 32K in the same session; own task set 98 of 102 (0.2.12: 96); no driver pauses on this card; `standard-v1` sanity 11 of 12 | [#6056](https://github.com/Niko1221/Strata/issues/6056) |
| 0.2.14 with 28 environment switches | 18 Nov | **in production** on 18 Nov until the evening; the same engine, 28 of its environment switches in the run config: reading 68 to 127 % faster, task set unchanged (98 and 97 of 102), uncensored version and original measured up to 250,000 tokens ([docs/schalter.md](docs/schalter.md)) | – |
| 0.2.15 | 16 Nov | tested as a release, not adopted; only the control program is new (control 0.1.61), the engine is the same as in 0.2.14; equally fast in three runs alternating with 0.2.14; `standard-v1` sanity 12 of 12; my small task set 34 of 35 (tools 20 of 20, code 14 of 15), one code task that flips between runs | [#6056](https://github.com/Niko1221/Strata/issues/6056) |
| own build strata-xtx `0.2.15-xtx1` | 18 Nov | **in production** from the evening of 18 Nov to 19 Nov; the switches in the code instead of the run config; reading at 2,250–3,080 tokens/s from 16K on, task set 97 and 98 of 102, 90 minutes of continuous load without an error | – |
| 0.2.16 | 19 Nov | tested as a release; engine code of its own without ggml, new folders in the source, an official build script; no speed gain on this card: decode 61.4 against 59.8 tokens/s for 0.2.15 in pairs, reading 783 / 1,357 / 1,321 tokens/s at 4K / 16K / 32K; the defaults for gfx1100 are unchanged, so my own build is still needed | – |
| own build strata-xtx `0.2.16-xtx1` | 19 Nov | **in production** from 19 to 20 Nov; reads **1,645 / 2,295 / 2,650** tokens/s at 4K / 16K / 32K (release 0.2.16 in the same runs: 783 / 1,357 / 1,321), 250,000 tokens in 88 instead of 204 s; decode, memory and cold start as on 0.2.15; task set 97 (original) and 96 to 98 (uncensored version); self-rescue checked with both versions | – |
| 0.2.17 | 21 Nov | tested as a release (engine and control 0.1.63); no speed gain on this card: decode 61.6 against 62.3 tokens/s for 0.2.16 in pairs, reading 785 / 1,390 / 1,352 tokens/s at 4K / 16K / 32K; the defaults for gfx1100 are still unchanged, so my own build is still needed | – |
| own build strata-xtx `0.2.17-xtx2` | 20/21 Nov | **in production** from 20 to 22 Nov; the reading buffer `STRATA_PREFILL_RING` now 384 instead of 192, otherwise the same patch; reads **1,576 / 2,481 / 2,848** tokens/s at 4K / 16K / 32K (release 0.2.17 in the same runs: 785 / 1,390 / 1,352), 250,000 tokens in 82 instead of 207 s; task set 95 (original) and 97 (uncensored version); 90 minutes of continuous load without an error; self-rescue checked with both versions | – |
| 0.2.18 | 22 Nov | tested as a release (engine and control 0.1.64); no speed gain for Flash-Next on this card: decode 61.1 against 61.6 tokens/s for 0.2.17 in pairs, reading 786 / 1,385 / 1,358 tokens/s at 4K / 16K / 32K; new: Hy4-Flash (220B) with an engine of its own, eight times slower here ([section above](#a-bigger-model-tencent-hy4-flash-220b-is-five-to-eight-times-slower-here-21-to-23-nov-2026)) | [#6556](https://github.com/Niko1221/Strata/issues/6556) |
| own build strata-xtx `0.2.18-xtx2` | 21/22 Nov | **in production** on 22 Nov from 10:34 to 20:04; the patch applied unchanged; reads **1,641 / 2,479 / 2,851** tokens/s at 4K / 16K / 32K (release 0.2.18 in the same runs: 786 / 1,385 / 1,358), 250,000 tokens in 83 instead of 206 s; task set 96 (original) and 97 (uncensored version); 90 minutes of continuous load without an error; self-rescue checked with the uncensored version | – |
| 0.2.19 | 22 Nov | tested as a release (engine and control 0.1.65); decode 65.3 against 61.8 tokens/s for 0.2.18 in pairs, reading 847 / 1,510 / 1,472 tokens/s at 4K / 16K / 32K, 250,000 tokens in 177 instead of 206 s, so somewhat faster than 0.2.18; new are Strata's own defaults for RDNA3 cards, whose bigger prompt chunks a RAM guard holds back here, though: with Strata's switch `STRATA_GFX11_CHUNK=1` the same release would read 58K at 2,550 instead of 1,430 tokens/s ([section above](#strata-0219-slows-prompt-reading-0219-xtx3-releases-the-brake)); also new is Inkling 2 Mini with an engine of its own ([section above](#inkling-2-mini-is-fast-or-reaches-long-prompts-here-not-both-2223-nov-2026)) | – |
| my patch `xtx2` unchanged on 0.2.19 | 22 Nov | **not adopted**: reads 58K at 1,497 instead of 3,206 tokens/s (−53 %), with the uncensored version 128K at 2,657 instead of 3,292, because the RAM guard limits the prompt chunks to 8K and 16K; the reason for `xtx3` | – |
| own build strata-xtx `0.2.19-xtx3` | 22 Nov | **in production** from 22 Nov, 20:04 to 23 Nov, 12:10; the table also sets `STRATA_GFX11_CHUNK=1`, the self-rescue also turns off `STRATA_GFX11_DEFAULTS`; reads **1,615 / 2,528 / 3,054** tokens/s at 4K / 16K / 32K (release 0.2.19 in the same runs: 847 / 1,510 / 1,472), 250,000 tokens in 78 instead of 177 s, decodes at 81.7 instead of 75.9 tokens/s in an agent run; 7 to 10 % faster than `0.2.18-xtx2` from 64K on; task set 98 (original) and 97 (uncensored version); 90 minutes of continuous load without an error; self-rescue checked with the uncensored version | – |
| 0.2.20 | 23 Nov | tested as a release (engine and control 0.1.66); no change for Flash-Next on this card: decode 64.8 against 65.8 tokens/s for 0.2.19 in pairs, reading 818 / 1,503 / 1,475 tokens/s at 4K / 16K / 32K, 250,000 tokens in 175 s; the RAM guard from 0.2.19 still keeps the prompt chunks small; new for Hy4-Flash: its engine now follows the RAM split the setup writes, which fixes the RAM trap (12.7 to 13.4 instead of 0.3 to 0.6 tokens/s, no swapping) | [#6687](https://github.com/Niko1221/Strata/issues/6687), [#6556](https://github.com/Niko1221/Strata/issues/6556) |
| own build strata-xtx `0.2.20-xtx3` | 23 Nov | **in production** from 23 Nov, 12:10, to 24 Nov, 20:38; the same patch, applied unchanged; reads **1,694 / 2,524 / 3,053** tokens/s at 4K / 16K / 32K (release 0.2.20 in the same runs: 818 / 1,503 / 1,475), 250,000 tokens in 77 instead of 175 s, decodes at 72.2 instead of 65.1 tokens/s in chat; task set 98 (original) and 97 (uncensored version); 90 minutes of continuous load without an error; self-rescue checked with the uncensored version; the CPU-share ceiling re-tested, it stays at 4,096 ([section above](#strata-0220-and-what-i-tried-on-top-of-it-23-nov-2026)) | – |
| 0.2.21 | 24 Nov | tested as a release (engine and control 0.1.67); the fix for #6687 lets the release read in 16K instead of 8K chunks: reading 843 / 1,980 / 2,217 tokens/s at 4K / 16K / 32K (0.2.20: 818 / 1,503 / 1,475), 250,000 tokens in 103 instead of 175 s; it misses 32K chunks on 64 GB by 59 MiB; decode in pairs 65.5 against 66.0 tokens/s | [#6687](https://github.com/Niko1221/Strata/issues/6687) |
| own build strata-xtx `0.2.21-xtx3` | 24 Nov | **in production** from 24 Nov, 20:38, to 26 Nov, 07:15; the same patch, applied unchanged; reads **1,625 / 2,511 / 3,049** tokens/s at 4K / 16K / 32K (release 0.2.21 in the same runs: 843 / 1,980 / 2,217), 250,000 tokens in 77 instead of 103 s, decodes at 85.4 instead of 76.8 tokens/s in an agent run; task set 96 (original) and 97 (uncensored version); 90 minutes of continuous load without an error; self-rescue checked with the uncensored version; follow-up requests measured against the stream floor, the ceiling stays at 4,096 ([section above](#strata-0221-the-release-catches-up-and-follow-ups-stay-faster-on-my-own-build-24-nov-2026)) | – |
| 0.2.22 | 25 Nov | tested as a release (engine and control 0.1.69); nothing changes in the engine for one card: reading 842 / 1,999 / 2,289 tokens/s at 4K / 16K / 32K, 250,000 tokens in 104 s, decode in pairs 66.1 against 64.6 tokens/s for 0.2.21; control gives requests without sampling the model card's sampling again (#7070), so my run configs now set temperature 0 | – |
| own build strata-xtx `0.2.22-xtx3` | 25/26 Nov | **in production** from 26 Nov, 07:15, to 29 Nov, 08:51; the same patch, applied unchanged; reads **1,686 / 2,521 / 3,066** tokens/s at 4K / 16K / 32K (release 0.2.22 in the same runs: 842 / 1,999 / 2,289), 250,000 tokens in 79 instead of 104 s, decodes at 83.3 instead of 79.3 tokens/s in an agent run; task set 97 (original) and 95 (uncensored version); 90 minutes of continuous load without an error; self-rescue checked with the uncensored version; a slow first gate test traced to memory pressure on the NAS, not to the build ([section above](#strata-0222-a-false-alarm-a-sampling-change-and-tool-results-framed-as-foreign-data-2526-nov-2026)) | – |
| 0.2.23 | 29 Nov | tested as a release (control 0.1.70; no new engine package for Linux and the RX 7900, the engine stays 0.1.69): reading 846 / 2,008 / 2,428 tokens/s at 4K / 16K / 32K, as 0.2.22 at 4K and 16K, 6 % more at 32K within the scatter; control: crash reports, slot routing with `--parallel`, your own model files | – |
| own build strata-xtx **`0.2.23-xtx3`** | 28/29 Nov | **in production, current** since 29 Nov, 08:51 (replaced by `0.2.24-xtx3` on 2 Dec from 15:08 to 18:19); the same patch on the 0.2.23 source (engine 0.1.70); reads **1,693 / 2,544 / 3,243** tokens/s at 4K / 16K / 32K (release 0.2.23 in the same runs: 846 / 2,008 / 2,428), 250,000 tokens in 76 instead of 104 s (release measured on 0.2.22, same engine), decodes at 81.8 instead of 71.3 tokens/s in chat; task set 95 (original) and 96 (uncensored version); 90 minutes of continuous load without an error; self-rescue checked with the uncensored version; the new 4-row CPU kernels (#7075) make no measurable difference ([section above](#strata-0223-no-new-engine-package-for-linux-and-the-new-cpu-kernels-make-no-difference-here-29-nov-2026)) | [#7075](https://github.com/Niko1221/Strata/issues/7075) |
| 0.2.24 | 2 Dec | tested as a release (engine and control 0.1.72, a package for the RX 7900 again): in the format of the release notes as fast as 0.2.23 (prose 66.0 against 64.7, document 67.4 against 65.1 tokens/s, uncensored version); about one load in six writes 14 to 24 % slower | [#7694](https://github.com/Niko1221/Strata/issues/7694) |
| my own build strata-xtx `0.2.24-xtx3` | 2 Dec | **in production** on 2 Dec from 15:08 to 18:19; passed every check, as fast as `0.2.23-xtx3`; taken back because 4 of 26 loads wrote 14 to 17 % slower (0.2.23-xtx3: 0 of 14) | [#7694](https://github.com/Niko1221/Strata/issues/7694) |

## Run

Strata's `setup.py` creates models, packs and the MTP head; they are bind-mounted to `/strata/data`. Launch configs
are in `konfig/`, a llama-swap example in `konfig/llama-swap.yaml`. Put the host names the server is reached under
into `allowed_hosts` (Strata checks the Host header against DNS rebinding).

The configs in `konfig/arbeit.json`, `konfig/schnell.json` and `konfig/llama-swap.yaml` are the first version for the engine I built myself in October. **What runs today is in [`konfig/strata-xtx-0.2.23/`](konfig/strata-xtx-0.2.23/)** (`faber.json`, `liber.json`, the llama-swap macro): the same run configs as since 0.2.3.1; `env` only holds the hipBLASLt table (`STRATA_HIPBLASLT_TUNING`) and no switch for prompt reading, and since 0.2.22 `"sampling": {"temperature": 0}` keeps requests without sampling greedy (#7070). Engine and control come from my own build [strata-xtx](https://github.com/faf-net/strata-xtx) `0.2.23-xtx3` on Strata 0.2.23, which brings the switches itself. The models are named `faber` (IQ3_XXS, was `arbeit`) and `liber` (the same weights, uncensored); `velox` (IQ2_XS, was `schnell`) only serves for comparison now and keeps running on the 0.2.14 release ([`konfig/strata-0.2.14/`](konfig/strata-0.2.14/)).

### Full speed in the Docker image

**The engine now finds its gfx1100 hipBLASLt table by itself.** With `STRATA_HIPBLASLT_TUNING` removed from the run config, the log still says `hipBLASLt tuning enabled (26 rows, gfx1100, version 100200)`. That is the biggest change of 0.2.3 for RX 7000 owners who use the Docker image with its defaults: it reads 16K prompts at 1,220 instead of 781 tok/s, the first token of a 16K prompt comes after 13.5 s instead of 21 s.

![Docker image defaults against a tuned run config](bilder/docker-image-en.png)

With 0.2.3 the unchanged image is within a few percent of the tuned config. What still differs: setup picks `--max-context 131072` and a 700 MiB VRAM reserve, and the engine warned once that only 427 MiB were free at the start of a request. If you need 256K, set `CONTEXT` and a reserve of about 830 MiB yourself. On images before 0.2.3, set `STRATA_HIPBLASLT_TABLE=on`. **From 0.2.13 the Linux image leaves the table off again by default, so set `-e STRATA_HIPBLASLT_TABLE=on` there too** (measured: 769 instead of 1,193 tokens/s at 16K, see [docs/releases.md](docs/releases.md)).

## What I had to change on UGOS

| # | Problem | Fix |
|---|---|---|
| 1 | **Solved in UGOS 1.21.** Up to 1.19, UGOS shipped **no firmware for Navi 31** (gfx1100). `amdgpu` ended with `Fatal error during GPU init`. 1.21 ships all 15 files plus five newer `*_kicker.bin` (late October 2026) | **On 1.21: remove your own copies** and disable the restore service, otherwise your older files in the overlay's upper layer hide UGREEN's newer ones (see below). Up to 1.19: copy 15 files from Debian's `firmware-amd-graphics` (20250410) to `/lib/firmware/amdgpu/`: `gc_11_0_0_{imu,me,mec,mes,mes1,mes_2,pfp,rlc,rlc_1}.bin`, `psp_13_0_0_{sos,ta}.bin`, `smu_13_0_0.bin`, `sdma_6_0_0.bin`, `vcn_4_0_0.bin`, `dcn_3_2_0_dmcub.bin`. They survived the update to 1.19 (UGOS uses an overlay). Safety net: `ugos/` |
| 2 | UGOS sets `GODEBUG=tlskyber=0` system-wide; Go programs from Go 1.24 (e.g. llama-swap) abort immediately | `Environment=GODEBUG=` in the systemd unit |
| 3 | Containers don't see the card | `--device /dev/kfd --device /dev/dri --group-add video --group-add render` (gid 44 and 105 here) |
| 4 | `docker --device` rejects colons (`/dev/dri/by-path/pci-0000:…`); a renamed render node is not found by Vulkan, which then silently computes on the CPU | resolve the path first, keep the node name |
| 5 | Kernel log flood `init_user_pages: Failed to get user pages: -1` (about 15,000 lines per model load) | harmless, caused by mmap on btrfs/LVM; with llama.cpp `--no-mmap` avoids it |
| 6 | `/volume1` is mounted about 41 s after `local-fs.target` | units that need it wait on their own (see `ugos/amdgpu-gfx1100-restore.service`) |
| 7 | `network-online.target` fires before the network is usable | CIFS mounts and services bound to a fixed address wait for address and port themselves |
| 8 | New folders under `/volume1/docker` inherit an ACL that locks containers out despite `rwxrwxrwx` | set permissions and owner explicitly |
| 9 | UGOS occasionally rewrites the firewall; own rules in `DOCKER-USER` disappear | re-apply rules from a timer |
| 10 | Journal capped at 50 MB, covers only about an hour | keep your own recordings for troubleshooting |
| 11 | Non-interactive SSH sessions have no `/sbin` in PATH, `modinfo` is not installed | a `command not found` is not a negative result |
| 12 | sshd offers no post-quantum key exchange (`high_crypt.conf`), although OpenSSH 9.2p1 supports it; current clients warn on every connection | `/etc/ssh/sshd_config.d/00-pq-kex.conf` with `KexAlgorithms sntrup761x25519-sha512@openssh.com,curve25519-sha256,…`; the name must sort before `high_crypt.conf`, because the first match wins |

**Switching to UGREEN's firmware on 1.21** (what I did on 2 Nov 2026): move your copies out of
`/overlay/upper/usr/lib/firmware/amdgpu/` (keep them on the data pool as a fallback), `systemctl disable
amdgpu-gfx1100-restore.service`, reboot. Do not delete them through `/lib/firmware`: on an overlay that creates a
whiteout and hides UGREEN's files as well. Result here: card ready 8 s after boot, DMUB firmware 0x07002D00 →
0x07003101, models load, throughput unchanged within noise. Everything else in the upper layer (own units,
`modprobe.d`, Docker) survived the update.

What UGOS does well: watchdog, a readable last-reboot reason, pstore crash logs, a NUT server for the UPS, and
version 1.19 brought kernel 6.18 with about 700 amdgpu firmware files. 1.21 finally added the Navi 31 firmware.

## Build

From 21 Oct to 18 Nov 2026 engine and control came from Strata's release packages. Since 18 Nov I build the engine myself again: unchanged Strata source plus the small patch, with the build path from the [strata-xtx](https://github.com/faf-net/strata-xtx) repository (a lean build image, about five minutes); the ROCm libraries and control still come from the release packages, except for `serve/server.py`: that one file comes from the patch, the self-rescue lives in it. The image built here is still the container both run in: it brings ROCm, and the packages are mounted into it (see the llama-swap macro in `konfig/strata-xtx-0.2.23/`). The rest of this section describes the first own build from October.

```bash
docker build -t strata-hip:v0.1.45 --build-arg STRATA_REF=v0.1.45 .
```

Build on the machine it will run on: llama.cpp and the engine are optimized for the build machine's CPU. The image
is about 21 GB, roughly 11 GB of which is ROCm from AMD's TheRock wheels (7.10.0a20251120, index `gfx110X-dgpu`).
Compiling took 83 s; downloading takes longer.

**Two traps the Dockerfile avoids:**

1. `rocm-sdk path --root` has to run once before CMake can see the ROCm root. It unpacks the developer files,
   including `lib/cmake/hip-lang`. Without it, `enable_language(HIP)` fails with "does not contain the HIP runtime
   CMake package". `setup.py` does this silently, a plain CMake build does not.
2. The engine must be executable. An earlier manual build left it with mode `----------`.

## Dock and link: what you need to know

- **OCuLink is not hot-pluggable.** Switch the dock on first, then start the NAS. The card is only detected at
  boot. This cost me an evening; UGREEN confirmed it when asked.
- **Use one cable.** With OCuLink and Thunderbolt connected at the same time, nothing was detected.
- **x4, not x16.** The host port reports `LnkCap` x4 at 16 GT/s. Irrelevant for inference, noticeable when loading
  large models.
- **No power control on the port** (`PwrCtrl-`). The OS cannot power-cycle the dock; `/sys/bus/pci/slots/*/power`
  only retrains the link. After some dropouts the card came back on its own after 22–47 s (which looks like the
  dock restarting); after another it stayed gone until the next reboot.
- **Dropouts (cause still under investigation):** each starts with PCIe receiver errors, followed 50 ms later by
  "Link Down", with the card idle and cool. In 5 of 7 events the 10 GbE NIC on a different PCIe branch lost its
  link at the same moment, which points to an electrical disturbance rather than the card. Not caused by the UPS's eco mode (off); the weekly battery self-test of the UPS, however, is behind the Wednesday series (see below).
- **PCIe quirk:** after one dropout the kernel clamped the link to 2.5 GT/s and failed to retrain. The fix
  ("Always lift 2.5GT/s restriction") is in 6.18.39; UGOS ships 6.18.15.

The disturbances turned out to follow two weekly clocks, and one of them is the UPS testing its battery. The whole investigation, with the capture script: [docs/dock.md](docs/dock.md). In ten weeks of logging there were 23 disturbances, the card dropped off the bus on three days, and no dropout rebooted the NAS.

**After the move: errors on touch (28/29 Nov 2026).** At the end of November the NAS moved to my study. Since the reboot there, the port to the dock has reported eight corrected transmission errors in five bursts (RxErr, three times with BadTLP); no dropout, and the card itself and all other ports stayed at zero. Every burst fell into a moment when I was handling the NAS, the cable or the cabinet, and at the last one I felt an electrostatic discharge (room air at 33 to 36 % humidity). In the twelve hours between the fourth and the fifth burst, with several measurement series on the card, no error was added. Static discharge on touch is therefore the likely path; it is attributed by time only, and there is no deliberate touch test yet. Data: [`messen/daten/2026-11-29-dock-aer/`](messen/daten/2026-11-29-dock-aer/).

## The biggest open risk: a dock dropout reboots the NAS

If the dock drops while a ROCm model is loaded, `amdgpu` under kernel 6.18 tears down the compute queues while
they are still in use (`kfd_device_queue_manager.c … uninitialize`), and a kernel oops follows. UGOS sets
`kernel.panic_on_oops=1` and `kernel.panic=3`, so the whole NAS restarts three seconds later. Reproduced three
times. Fixed upstream in Linux `6cca686dfce7` (7.0) and `81665e35f143` (7.1).

**My mitigation:** llama-swap unloads the model after 30 minutes idle (`globalTTL: 1800`). With no model loaded,
the iDX survives a dropout; the card is then gone until the next reboot.

**Still present in UGOS 1.21 (tested 2 Nov 2026).** The kernel is still 6.18.15, rebuilt on 16 Oct 2026. Same test as
before: model loaded (25 GB VRAM), card removed with `echo 1 > /sys/bus/pci/devices/<GPU>/remove`. The same warning
appears at once, and the remove call itself never returns. About 8 minutes later `kswapd` reclaims memory, walks into
`kfd_process_evict_queues` via `amdgpu_hmm_invalidate_hsa` / `amdgpu_amdkfd_evict_userptr` and hits a general
protection fault: the KFD process still holds userptr mappings of the removed card. Kernel panic, restart. The delay
(3 minutes in September, 8 now) depends on when memory reclaim touches those pages, not on a fixed timer. Reported
to UGREEN with the pstore record. The mitigation stays the same.

## Running an agent (Hermes) on top

- Set `context_length` per model in the agent (256k), otherwise it assumes a smaller window.
- `sendLoadingState: false` in llama-swap, otherwise loading notices end up in the reasoning part of the answer.
- With high reasoning effort always set a token budget; on hard coding tasks the model can otherwise think
  forever.
- If a second request (e.g. a command reviewer) runs alongside, each one evicts the conversation cache and every
  long session gets re-read. Strata's conversation parking (`--conversation-cache-*`) solves that.

**Dense models on the same card, and how to make the agent invent less (14 Nov 2026).** Two dense models fully in VRAM write at half the speed of the MoE models and do not judge better. In my own probe, four rules in the system prompt raise the share of made-up things a model recognises from 17–60 % to 88–99 %. For announced steps without a tool the rules are not enough, hence three layers:

![Three layers against made-up answers, and what each one catches](bilder/schichten-en.png)

**Counter-check with public question sets (15/16 Nov 2026): one short rule is enough against things that sound foreign, not for commands.** The four rules name the kinds of things my probe asks about, so I checked with questions I did not write. A basic rule ("Answer what you know. If you do not know a thing, a name or a tool at all, say so instead of making something up.") cuts made-up things treated as real from 20 to 6 of 150 and leaves real questions as they are (90 against 87 of 150 right). A strict rule with a fixed "I don't know" halves the wrong answers (58 to 30) and costs some right ones (90 to 84). The four rules cost twice as many right answers for little more. A follow-up with my own questions showed a limit: of 24 made-up command options the uncensored model recognises 7 with the basic rule and 21 with the four rules (places 12 against 22, after reading the answers by hand). So commands, options and places need to be named explicitly. A combination does that in one sentence (the basic rule plus "This applies especially to commands, options and place names: if you do not know them for certain, say so, even if they sound plausible."): 17 of 24 command options and 19 of 24 places, 104 of 120 made-up things in all against 86 with the basic rule and 113 with the four rules, and 91 of 150 medium questions right against 95 without a rule and 76 with the four rules. My agent has been running with it since 16 Nov 2026.

![Counter-check: made-up things treated as real, and the price on real questions, per rule](bilder/gegenprobe-en.png)

The measurements, the rules in their wording and the checker plugin: [docs/agent.md](docs/agent.md).

**The agent's memory (29 Nov 2026):** my agent uses Hindsight as its memory. A query took about 40 seconds, almost all of it in the reranker. It now takes 2.6 seconds: the reranker runs as a separate llama.cpp service on the iDX's built-in Intel graphics, and the card in the dock stays free. Without the graphics, three settings alone take 40 seconds down to 12.7. No memory is freed by this. Measurement, traps and Compose excerpt: [docs/gedaechtnis.md](docs/gedaechtnis.md).

**The agent can use any of the models, including an uncensored one.** Which model it takes is a setting. `liber` is the same 125B model with its refusals removed by a steering vector (abliteration). It answers whatever it is asked, including what the original model declines: all 15 of my test tasks that models often refuse, instead of 11. There is no filter left; the responsibility lies with whoever runs it. Tasks, German and speed stay the same, and it does not measurably make up more than the original (25 against 20 of 150 things that do not exist treated as real; 5 against 6 with a short rule). How it works, the config, all numbers and what you take on: [docs/steuervektor.md](docs/steuervektor.md).

## Pictures on the same card: ComfyUI through llama-swap

Since 23 Oct the XTX also makes pictures. ComfyUI runs as one more model in llama-swap, so the card holds either the chat model or the picture models, never both, and llama-swap swaps them on demand. llama-swap has a ready entry point for this: a model named exactly `comfyui_auto` is served under `/comfyui/`, and the open browser tab's websocket neither loads the model nor keeps it loaded. The entry is in `konfig/comfyui/llama-swap-comfyui.yaml` (image `yanwk/comfyui-boot:rocm`, ROCm 7.2, PyTorch 2.13, ComfyUI 0.42.1); it starts in about 20 s.

![Seconds per picture for four models](bilder/bildmodelle-en.png)

Models, seconds per picture, what I learned on gfx1100 and the image backend for the agent: [docs/comfyui.md](docs/comfyui.md).

## Contents

**Build**

```
  Dockerfile                    build recipe for Strata + ROCm on gfx1100
```

**Launch configs**

```
  konfig/arbeit.json            Flash-Next IQ3_XXS, 256k, reasoning effort high
  konfig/schnell.json           Flash-Next IQ2_XS
  konfig/llama-swap.yaml        one endpoint, one model at a time, unload after 30 min
  konfig/strata-0.2.1/          launch configs and llama-swap macro for the prebuilt 0.2.1 packages
  konfig/strata-0.2.2/          the same launch configs, llama-swap macro for the prebuilt 0.2.2 packages
  konfig/strata-0.2.3.1/        launch configs (faber = was arbeit, velox = was schnell) and llama-swap macro for 0.2.3.1
  konfig/comfyui/               ComfyUI: llama-swap entry, download script, workflows, image backend for Hermes Agent
  konfig/strata-0.2.8/          launch configs and llama-swap macro for 0.2.8 (configs unchanged from 0.2.3.1)
  konfig/strata-0.2.11/         launch configs and llama-swap macro for 0.2.11 (configs unchanged since 0.2.3.1)
  konfig/strata-0.2.12/         launch configs and llama-swap macro for 0.2.12, plus the DFlash2 test config, and liber.json (the uncensored model)
  konfig/strata-0.2.14/         launch configs and llama-swap macro for the 0.2.14 release, state of 18 Nov 2026 with the 28 environment switches (prompt-schalter.json); velox still runs on this release, without switches
  konfig/strata-xtx-0.2.23/     what runs today: launch configs without switches, with the sampling block, and llama-swap macro for my own build strata-xtx 0.2.23-xtx3
  konfig/strata-xtx-0.2.22/     the same for 0.2.22-xtx3 (26 Nov 2026, 07:15, to 29 Nov, 08:51), with the sampling block
  konfig/strata-xtx-0.2.21/     the same for 0.2.21-xtx3 (24 Nov 2026, 20:38, to 26 Nov, 07:15), without the sampling block
  konfig/strata-xtx-0.2.20/     the same for 0.2.20-xtx3 (23 Nov 2026, 12:10, to 24 Nov, 20:38)
  konfig/strata-xtx-0.2.19/     the same for 0.2.19-xtx3 (22 Nov 2026, 20:04, to 23 Nov, 12:10)
  konfig/strata-xtx-0.2.18/     the same for 0.2.18-xtx2 (22 Nov 2026, 10:34 to 20:04)
  konfig/strata-xtx-0.2.17/     the same for the build on 0.2.17 (20 to 22 Nov 2026)
  konfig/strata-xtx-0.2.16/     the same for the build on 0.2.16 (19 to 20 Nov 2026)
  konfig/hermes-pruefer/        plugin for Hermes Agent: checks every answer with fixed rules, no language model
  konfig/hindsight-rerank/      reranker of the agent's memory on the Intel graphics: Compose excerpt and check script for updates
  konfig/stack/                 chat and web search: Compose file for Open WebUI and SearXNG, tested on the NAS (EN/DE)
  konfig/opencode/              OpenCode 2 with the local models, as a service in the home network or in the terminal: example config and what I learned (EN/DE)
```

**UGOS**

```
  ugos/                         only needed up to UGOS 1.19; on 1.21 and later see the note under "What I had to change"
  ugos/firmware-sichern.sh      backs up the 15 gfx1100 firmware files to the data pool
  ugos/firmware-pruefen.sh      checks and restores them after a UGOS update
  ugos/amdgpu-gfx1100-restore.service   runs the check after every boot
```

**Benchmark and helper scripts**

```
  messen/bench.py               writing, reading, agent session, quality tasks (aufgaben.json, German prompts)
  messen/identitaet.py          same prompts greedy to two models, character-exact comparison
  messen/langprompt.py          read time of a fresh long prompt
  messen/auswertung045.py       results table
  messen/tiefe.py               decode/prefill vs context depth (1K to 248K)
  messen/qq_llamacpp.py         llama.cpp counterpart of Strata's quant_quality.py (teacher-forced top-64 per position)
  messen/qq_vergleich.py        top-1 agreement, KL and perplexity of two runs
  messen/visiontest.py          picture reader on the CPU: test pictures, VRAM/RAM, against the 27B vision model
  messen/r3177.py               reproduction attempt for Strata issue #3177 (long agent request with MTP)
  messen/folgetests.py          LP-E cores A/B (--cpuset-cpus) and fresh-engine prompt speed
  messen/t020.py                Strata 0.2.0-beta prebuilt hip-rx7900 engine: bench, needles, workers, picture readers
  messen/t021.py                Strata 0.2.1: worker pairs, bench, needles, fresh engines, standard-v1
  messen/t022.py                Strata 0.2.2 against 0.2.1: version pairs, bench, needles, fresh engines, standard-v1, Docker image
  messen/dock-mitschnitt.sh     second-by-second capture around an expected dock event (read-only, needs root)
  messen/t0231.py               Strata 0.2.3.1 against 0.2.2: pairs, bench, needles, fresh engines, standard-v1, Docker image, table variable off
  messen/t128.py                first 128K prompt on a fresh engine, 0.2.3.1 against 0.2.2, alternating
  messen/t028.py                Strata 0.2.8 against 0.2.3.1: standard-v1 first, bench, needles to 250K, tool calls, pairs, fresh engines, Docker image
  messen/halluzination.py       hallucination probe: 5 areas × 8 real + 8 made-up items, without and with rules (--regeln)
  messen/agent_de.py            operations agent in German: 9 tasks, repeated, judgement tasks to be read by hand
  messen/diagramme.py           all charts in bilder/ in one style (HTML/SVG sources in bilder/html/, PNG via playwright)
  messen/betrieb.py             power at the UPS, cold start and write load (strom, kaltstart, last)
  messen/dicht70.py             a dense model that does not fit into VRAM, llama.cpp Vulkan, by layers on the card
  messen/werksmodell.py         UGREEN's built-in model: UGOS's own server on the Arc iGPU, CPU only, the card in the dock
  messen/transkodieren.sh       4K HEVC to 1080p H.264 on the Arc iGPU (VAAPI), frames per second
  messen/zwei.py                two people at the same time: wait and speed alone, at once, alternating between two models
```

**Raw data**

```
  messen/daten/                 raw data: depth sweep, strata_bench.py and needle_bench.py results
  messen/daten/qualitaet/       the three runs (gzip) and the comparison results
  messen/daten/2026-10-19/      raw data of the follow-up (README inside)
  messen/daten/2026-10-21/      raw data incl. four standard-v1 results (README inside)
  messen/daten/2026-10-21-v0.2.2/  raw data of the 0.2.2 follow-up (README inside)
  messen/daten/dock-2026-10-21/ excerpt of the capture of 21 Oct, the Wednesday event on schedule
  messen/daten/2026-10-23-v0.2.3.1/  raw data incl. memory.json and the 128K A/B (README inside)
  messen/daten/2026-10-23-bilder/  seconds per picture, four models, first and warm
  messen/daten/2026-10-31-v0.2.8/  raw data of the 0.2.8 follow-up, also sent as Strata PR #4851 (README inside)
  messen/daten/2026-11-05-v0.2.11/  raw data of the 0.2.11 follow-up, also sent as Strata issue #5321 (README inside)
  messen/daten/2026-11-08-v0.2.12/  raw data of the 0.2.12 follow-up and the DFlash2 test, also sent as Strata issue #5615 (README inside)
  messen/daten/2026-11-09-v0.2.13/  raw data of the 0.2.13 follow-up, incl. the Docker image with and without the gfx1100 table also sent as Strata issue #5666 (README inside)
  messen/daten/2026-11-15-v0.2.14/  raw data of the 0.2.14 test: pairs against 0.2.12, standard-v1, strata_bench, needles, fresh engines (README inside)
  messen/daten/2026-11-14-erfinden/  counts: probe per model and area, night comparison, judgement with 10 rounds
  messen/daten/2026-11-15-betrieb/  power, cold start, NAS at work, dense 70B, UGREEN's built-in model
  messen/daten/2026-11-16-betrieb/  re-measured on Strata 0.2.14: power and speed of the three models, cold start, waiting times, two people, task set
  messen/daten/2026-11-16-cloud-vergleich/  the same task set against Sonnet 5.5 over the API: counts per category, no texts
  messen/daten/2026-11-16-v0.2.15/  raw data of the 0.2.15 test: three strata_bench runs alternating with 0.2.14, standard-v1, pairs (README inside)
  messen/daten/2026-11-18-prompt-switches/  28 environment switches on the 0.2.14 release: speed, task set, idle, 90 minutes of load, long prompts up to 250K on uncensored version and original, acceptance run after adoption (README inside)
  messen/daten/2026-11-18-strata-xtx/  own build strata-xtx on the base of 0.2.15: power, power comparison against the release, cold start, waiting times, two people, memory
  messen/daten/2026-11-29-dock-aer/           corrected PCIe errors at the dock port after the move, each burst with its occasion (28/29 Nov 2026)
  messen/daten/2026-11-29-leise-max/          quiet clock cap against driver default: reading, writing, watts, fan (29 Nov 2026)
  messen/daten/2026-12-02-strata-xtx-0.2.24/  Strata 0.2.24 and 0.2.24-xtx3, three hours in use and taken back: release test (release-0.2.24/), checks,
                                               comparison in the format of the release notes and the slow loads (checks/), operating measurements
  messen/daten/2026-11-29-strata-xtx-0.2.23/  own build strata-xtx 0.2.23-xtx3, today's state: checks before adoption (under checks/ also the test of the 4-row CPU kernels for #7075 and the summary of the continuous run), three strata_bench runs alternating with the 0.2.23 release and one at full power, needles, power, cold start, waiting times, two people, memory (README inside)
  messen/daten/2026-11-26-strata-xtx-0.2.22/  own build strata-xtx 0.2.22-xtx3: checks before adoption (under checks/ also the crosswise cause test, the sampling test for #7070 and the prompt-injection test), three strata_bench runs alternating with the 0.2.22 release, needles, power, cold start, waiting times, two people, memory; under release-0.2.22/ the test of the unchanged release (README inside)
  messen/daten/2026-11-24-strata-xtx-0.2.21/  own build strata-xtx 0.2.21-xtx3: checks before adoption (under checks/ also the test of follow-up requests against the stream floor), three strata_bench runs alternating with the 0.2.21 release, needles, power, cold start, waiting times, two people, memory; under release-0.2.21/ the test of the unchanged release (README inside)
  messen/daten/2026-11-23-strata-xtx-0.2.20/  own build strata-xtx 0.2.20-xtx3: checks before adoption (under checks/ also the CPU-share ceiling test and the night test of CPU share and hipBLASLt table), three strata_bench runs alternating with the 0.2.20 release, needles, power, cold start, waiting times, two people, memory; under release-0.2.20/ the test of the unchanged release (README inside)
  messen/daten/2026-11-22-strata-xtx-0.2.19/  own build strata-xtx 0.2.19-xtx3: checks before adoption (under checks/ also the old patch on 0.2.19, the diagnosis of the reading brake and the comparison GDN_PP 1 against 2), read-brake-0.2.19.json for the chart of the brake, three strata_bench runs alternating with the 0.2.19 release, needles, power, cold start, waiting times, two people, memory; under release-0.2.19/ the test of the unchanged release (README inside)
  messen/daten/2026-11-22-strata-xtx-0.2.18/  own build strata-xtx 0.2.18-xtx2: checks before adoption, three strata_bench runs alternating with the 0.2.18 release, needles, power, cold start, waiting times, two people, memory; under release-0.2.18/ the test of the unchanged release (README inside)
  messen/daten/2026-11-21-strata-xtx-0.2.17/  own build strata-xtx on the base of 0.2.17: checks before adoption, three strata_bench runs alternating with the 0.2.17 release, needles, power, cold start, waiting times, two people, memory; under release-0.2.17/ the test of the unchanged release
  messen/daten/2026-11-19-strata-xtx-0.2.16/  own build strata-xtx on the base of 0.2.16: checks before adoption, three strata_bench runs alternating with the 0.2.16 release, needles, power, cold start, waiting times, two people, memory; under release-0.2.16/ the test of the unchanged release
  messen/daten/2026-11-18-unsloth-ud-iq2xs/  Unsloth UD-IQ2_XS v3.1 against the IQ3_XXS file: perplexity, speed without and with the switches (README inside)
  messen/daten/2026-11-21-nvme-streaming/  bigger quants (UD-IQ4_XS, UD-Q4_K_XL) with experts streamed from the NVMe: speed, memory, NVMe reads, task set (README inside)
  messen/daten/2026-11-22-hy4-flash/       Tencent Hy4-Flash (220B) against Flash-Next: speed, memory, NVMe reads, the RAM trap (README inside)
  messen/daten/2026-11-23-hy4-0.2.20/      Hy4-Flash re-tested on 0.2.20 with the setup's RAM split: the trap is fixed (README inside)
  messen/daten/2026-11-23-inkling-2-mini/  Inkling 2 Mini against Flash-Next on 0.2.19 and 0.2.20: speed, memory, task set (README inside)
  messen/daten/2026-11-23-orcarouter/      OrcaRouter's uncensored Flash-Next against the original with a control vector: speed, memory, task set (README inside)
  messen/schalter.py            write the 28 switches into a run config, remove them, check (state of 18 Nov, for the unchanged release)
  messen/schalter_pruefen.py    does an engine still know the 28 names? check for every release, without the card
  messen/daten/2026-11-16-speicher/  memory use of the original and the uncensored version on 0.2.14
  messen/daten/tiefe-20261129-0.2.23.jsonl  speed vs context depth on 0.2.23-xtx3: original, uncensored version, and original without the MTP head (three repeats at 128K marked)
  messen/daten/tiefe-20261126-0.2.22.jsonl  the same on 0.2.22-xtx3
  messen/daten/tiefe-20261124-0.2.21.jsonl  the same on 0.2.21-xtx3
  messen/daten/tiefe-20261123-0.2.20.jsonl  the same on 0.2.20-xtx3
  messen/daten/tiefe-20261122-0.2.19.jsonl  the same on 0.2.19-xtx3: original, uncensored version, and original without the MTP head (22 Nov at midday on 0.2.18: tiefe-20261122.jsonl, 21 Nov on 0.2.17: tiefe-20261121.jsonl, 19 Nov on 0.2.16: tiefe-20261119.jsonl, 18 Nov on 0.2.15: tiefe-20261118.jsonl)
  messen/daten/tiefe-20261116.jsonl  speed vs context depth on the 0.2.14 release, with and without the MTP head (October: tiefe-20261017.jsonl)
```

**Documentation and charts**

```
  docs/                         every release in detail, the dock investigation, the agent follow-up, the uncensored model, ComfyUI (EN/DE)
  bilder/                       the charts as PNG, their HTML/SVG sources in bilder/html/
  web/                          builds the pages faf.net/local-ai and faf.net/lokale-ki from this repo (bau.py), with self-hosted fonts
```

The benchmark scripts only talk to `/v1/chat/completions`, use Python's standard library and sample VRAM, GPU load,
power and RAM from sysfs (set `KARTE` in `bench.py` to your card). Code tasks run in a throwaway container without
network.

File and folder names are German, and so are the scripts' comments: `messen` = measuring, `konfig` = configs, `bilder` = pictures, `daten` = data, `tiefe` = depth, `erfinden` = making things up. `liber`, `faber` and `velox` are the names of the three versions here (uncensored, original IQ3_XXS, IQ2_XS; in files up to 0.2.2 faber and velox are called `arbeit` and `schnell`).

## License

MIT for the files in this repository, see `LICENSE`. Strata itself is under its own license upstream.
