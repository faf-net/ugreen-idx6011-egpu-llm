# Measurements of 28/29 Nov 2026: my own build strata-xtx `0.2.23-xtx3` on Strata 0.2.23

Strata 0.2.23 ships no new engine package for Linux and the RX 7900: the Qwen engine stays 0.1.69 from 0.2.22, only control is new (0.1.70: crash reports #7245, slot routing with `--parallel` #7226, your own model files; the rest concerns Inkling, Windows and CUDA). So "release 0.2.23" here means engine 0.1.69 with control 0.1.70, both from the release packages (checksums checked against the release's `SHA256SUMS.txt`). My own build comes from the 0.2.23 source and reports engine 0.1.70. The one source change that touches this card is #7075: the 4-row kernels for the experts in RAM are now on as soon as two or more tokens in one call use the same expert (off up to 0.2.22). My patch applied unchanged, so the build is `0.2.23-xtx3`. It runs here since 29 Nov 2026, 08:51. Card in my quiet power setting unless a folder or a run says `max`; NAS services running, only my agent paused.

"plain" is the original Flash-Next IQ3_XXS (`faber`), "steered" the variant with control vector and image input that my agent works with (`liber`).

| File | What |
|---|---|
| `../tiefe-20261129-0.2.23.jsonl` | `messen/tiefe.py`, 1K to 248K tokens: plain, steered, and plain without the MTP head. At 128K the steered version read once at 2,860 tokens/s; the three repeats are in the file as runs 3 to 5 with the field `wiederholung` |
| `checks/build-test.json` | `0.2.23-xtx3` against the build in use (`0.2.22-xtx3`), plain and steered, two rounds: load, tool call, decode, reading 4K to 128K with a hidden number, image input, control vector, memory, error lines |
| `checks/dotx4.json` | #7075: steered, four variants (new build twice as an A/A control, new build with `STRATA_DOT_X4=0`, the previous build `0.2.22-xtx3`), fresh load each time, 4 × 500 tokens per load plus two reads of a prompt of about 12K tokens, four quiet rounds plus one at full power. Slow outliers below 90 % of the load's median would have been repeated (field `wiederholung`); none occurred. The one-word check after loading (`ok`) has only 20 tokens and fails in every variant, the old build included, because the model thinks first; it says nothing about the builds |
| `checks/task-set-and-250k.json`, `task-set-summary.json` | task set and 250K prompts on `0.2.23-xtx3` |
| `checks/rescue-steered.json` | restart without the table after injected non-finite values, steered |
| `checks/soak-90min.txt` | summary line of 90 minutes of continuous load with the steered version |
| `strata-bench-alternating/`, `strata-bench-alternating-max/` | `tools/strata_bench.py --long`, three rounds alternating between the unchanged release 0.2.23 and `0.2.23-xtx3`, and one round at full power |
| `strom-liber-first-run.json` | the first power run of the steered model, replaced by the repeat in `strom-liber.json` |
| `needles-*.json`, `strom-*.json`, `kaltstart-*.json`, `wartezeit*.json`, `zwei.json`, `memory-*.json`, `bench/` | the operating measurements behind the charts |
| `zwei.json`, `zwei-first-run.json` | two people at once and alternating between two models; repeated because one model change took 49 s: the repeat had one of 69 s. Both slow changes read the model from disk (engine log: 1.5 instead of 8.4 GiB/s), the other model had pushed it out of the page cache; the median change took 17.7 s |

There is no needle test of the unchanged release on 0.2.23: it runs the same engine package as 0.2.22, so the chart takes the release's needle times from 26 Nov (`../2026-11-26-strata-xtx-0.2.22/release-0.2.22/`) and says so in its footnote.

## My own build against the unchanged release, both 0.2.23

| Median of three alternating runs | Release 0.2.23 | `0.2.23-xtx3` |
|---|---:|---:|
| 4K / 16K / 32K prompt, tokens/s | 846 / 2,008 / 2,428 | 1,693 / 2,544 / 3,243 |
| chat / agent decode, tokens/s (median of the three run medians) | 71.3 / 80.9 | 81.8 / 83.6 |
| one round at full power: 4K / 16K / 32K | 848 / 2,002 / 2,431 | 1,668 / 2,529 / 3,220 |
| one round at full power: chat / agent decode | 73.0 / 78.4 | 80.7 / 85.9 |
| needle at 128K / 250K (50 % depth), seconds | 54 / 104 (measured on 0.2.22) | plain 33.2 / 76.2 · steered 32.9 / 75.7 |

The release reads at 4K and 16K as on 0.2.22 (842 / 1,999); at 32K it reads 6 % more (2,428 against 2,289), less than the scatter of that measurement (0.2.22 in three rounds: 1,993 to 2,331). My build is 2.0 times as fast at 4K and 1.3 times at 32K.

## The new CPU kernels (#7075)

| Steered, temperature 0, median of 16 requests per variant (four quiet rounds) | decode, tokens/s | MTP acceptance | reading about 12K, tokens/s |
|---|---:|---:|---:|
| new build, default (4-row kernels from two tokens per expert) | 68.35 (100 %) | 57 % | 1,904 |
| the same again (A/A control) | 69.5 (101.7 %) | 58 % | 1,901 |
| new build with `STRATA_DOT_X4=0` (as up to 0.2.22) | 69.4 (101.5 %) | 61 % | 1,895 |
| previous build `0.2.22-xtx3` | 69.65 (101.9 %) | 57 % | 1,895 |

All four lie within 2 %, the A/A control alone at 1.7 %; the single requests overlap (64.6–70.9 against 66.8–73.7 tokens/s). On this CPU the new rule makes no measurable difference, so I do not set the switch.

## Outliers and repeats

I now repeat slow outliers instead of leaving them in. In `checks/build-test.json` the steered model on the new build decoded once at 51.1 tokens/s (about 63 otherwise); the 32 requests of the same build in `checks/dotx4.json` stayed at 64.6 to 72.7 tokens/s. In the depth series the steered model read 128K once at 2,860 tokens/s; three repeats gave 3,558, 3,532 and 3,457. The power measurement of the steered model was repeated as well: the first run showed 388 W at the UPS (card 227 W), 17 W more than on 26 Nov; repeated: 380 W (card 224 W). `strom-liber.json` is the repeat, `strom-liber-first-run.json` the first run. What NAS and dock draw beyond the card varied between 152 and 161 W in that day's runs. The plain model's `strom-faber.json` is from the same later session.

## Checks before it went into use (28/29 Nov)

| Check | Result |
|---|---|
| comparison with the build in use (`0.2.22-xtx3`), two rounds | reading equal (steered 4K / 16K / 58K / 128K: 776 / 2,451 / 3,505 / 3,628 against 776 / 2,422 / 3,468 / 3,605), all hidden numbers found, image input, tool call and control vector as before, chunk size 32,768 in the engine log, no error lines |
| task set, 102 graded tasks | plain 95, steered 96 (on 0.2.22-xtx3: 97 and 95) |
| 250K prompt | 70.9 to 72.1 s with both models, the hidden number found every time |
| self-rescue, steered | one restart without the table, the following requests answered, a 16K prompt afterwards read at 1,356 tokens/s |
| 90 minutes of continuous load, steered | 1,323 requests, 0 errors, 189 of 189 hidden numbers, no non-finite values, available RAM never below 6.7 GiB |
| switch-over and acceptance (29 Nov, 08:51) | passed; steered 58K 3,440 and 3,378, 128K 3,537 tokens/s |
