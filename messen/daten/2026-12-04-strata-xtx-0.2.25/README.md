# Measurements of 3/4 Dec 2026: Strata 0.2.25 and my own build `0.2.25-xtx3`, in use since 4 Dec, 03:33

Strata 0.2.25 ships engine and control 0.1.73 for the RX 7900. Its notes name no change for this card and the Flash-Next engine; the news is Ling, Intel cards and Inkling. My patch applied unchanged, so the build is `0.2.25-xtx3`. The whole procedure ran by itself for the first time, from the release check to the switch-over: release out at 22:58, chain started at 23:03, every check passed, switched over at 03:33, operating measurements done at 05:11. Card in my quiet power setting unless a file or a run says `max`; NAS services running, only my agent paused.

"plain" is the original Flash-Next IQ3_XXS (`faber`), "steered" the variant with control vector and image input that my agent works with (`liber`).

| File | What |
|---|---|
| `release-0.2.25/needles-32k-128k.json`, `needles-250k.json` | `tools/needle_bench.py` on the unchanged 0.2.25 package, plain, measured on 4 Dec 08:45 to 08:54 after the switch-over (the chain itself no longer runs the old release test) |
| `checks/build-test.json` | `0.2.25-xtx3` (`t-fo-*`) against the build in use (`0.2.23-xtx3`, engine 0.1.70; `0.2.24-xtx3` had been taken back on 2 Dec), plain and steered, two rounds; `t-fo-aus` = `0.2.25-xtx3` with the gfx1100 prompt switches off |
| `checks/comparison-block.json`, `-verdict.json`, `-loads.json` | in the format of the Strata release notes: `alt` = 0.2.24 package, `neu` = 0.2.25 package, `xtx` = `0.2.25-xtx3`, each steered and plain, a fresh load each time, four quiet rounds plus one at full power, prose and a 4K document, reading 16K and 32K with hidden numbers; per load the writing speed, so that slow loads show |
| `checks/task-set-and-250k.json`, `task-set-summary.json` | task set and 250K prompts on `0.2.25-xtx3` |
| `checks/steered-after-fresh-load.json` | writing speed of the model with control vector after fresh loads in later tests on 4 Dec, and the repeat by hand |
| `checks/rescue-steered.json`, `checks/soak-90min.txt` | self-rescue and 90 minutes of continuous load, steered |
| `strata-bench-alternating/`, `strata-bench-alternating-max/` | `tools/strata_bench.py --long`, plain, three rounds alternating between the 0.2.25 package and `0.2.25-xtx3`, and one round at full power |
| `strom-*.json`, `kaltstart-*.json`, `wartezeit*.json`, `zwei.json`, `memory-*.json`, `needles-*-faber.json`, `needles-*-liber.json`, `bench/`, `../tiefe-20261204-0.2.25.jsonl` | the operating measurements on `0.2.25-xtx3` after the switch-over |

## Comparison in the format of the release notes

| Median of four quiet rounds, tokens/s | 0.2.24 package | 0.2.25 package | `0.2.25-xtx3` |
|---|---:|---:|---:|
| steered, prose | 65.2 | 65.6 | 67.9 |
| steered, 4K document | 66.2 | 68.4 | 71.8 |
| plain, prose | 70.6 | 69.6 | 71.3 |
| plain, 4K document | 75.4 | 72.5 | 78.8 |
| reading the 4K document, steered / plain | 767 / 827 | 769 / 831 | 992 / 1,073 |
| reading 32K, steered / plain | 2,530 / 2,435 | 2,537 / 2,430 | 3,269 / 3,289 |

All 48 hidden numbers were found in every variant; no error lines in any engine log. At full power (one round) `0.2.25-xtx3` wrote 69.8 steered and 74.1 plain.

## Slow loads: none in the comparison block, but not gone

With 0.2.24 about one load in six wrote 14 to 24 % slower until it was unloaded (see the 2 Dec folder). This time:

| Where | loads below 90 % of the fastest load of the same run |
|---|---:|
| `0.2.25-xtx3` (0.1.73), comparison block | 0 of 10 (steered 66.2 to 69.8, plain 70.7 to 74.1 per load) |
| 0.2.25 package (0.1.73), comparison block | 0 of 10 |
| 0.2.24 package (0.1.72), comparison block | 1 of 10 (steered 55.2 against about 65) |
| `0.2.25-xtx3` in use, loads of the operating measurements | 0 |
| `0.2.23-xtx3` (0.1.70), the build in use, in the build test | plain wrote 51.0 to 59.6 in both of its loads, against 64.4 to 68.7 for `0.2.25-xtx3` (its own round 2 first gave 51.9 and 59.5, marked as an outlier and repeated); during the first load of the build in use a download was running on the NAS, during the second not |
| `0.2.25-xtx3` in use, four fresh loads in later tests on 4 Dec (05:52 to 08:13) | steered wrote 54.5 to 59.1 with a 900-token story, where the same script gave 66.1 and 62.7 on 23 Nov; repeated by hand at about 07:16: 63.5 to 67.1, including one fresh load (`checks/steered-after-fresh-load.json`) |

So the slow loads are not tied to one engine version: they showed on 0.1.70, 0.1.72 and 0.1.73. Cause still unknown; the repeat by hand on 4 Dec does not support a simple warm-up after loading. The plain row of the build test is also why the chain chose the full instead of the short operating measurement: the gate saw plain at +24 % against the build in use. That is the slow loads of the old build, not a gain of 0.2.25; steered differed by less than 2.5 % in every reading and writing figure.

## Checks before it went into use

| Check | Result |
|---|---|
| comparison with `0.2.23-xtx3`, two rounds | steered 16K / 58K / 128K reading 2,400 / 3,464 / 3,608 against 2,397 / 3,449 / 3,623 (median of two rounds), all hidden numbers found, image input, tool call and control vector (`layers 4..44 (41 steered)`) as before, no error lines |
| task set, 102 graded tasks | steered 96, plain 97 (on 0.2.24-xtx3: 97 and 95, on 0.2.23-xtx3: 97 and 96) |
| 250K prompt (247,954 tokens) | 71.0 to 71.9 s, the hidden number found every time |
| self-rescue, steered | passed: the forced non-finite output ended in a 503 with the engine's own message, the next request answered in 1.6 s |
| 90 minutes of continuous load, steered | 1,330 requests, 0 errors, 190 of 190 hidden numbers, no non-finite values; available RAM never below 5.7 GiB |
| switch-over (03:33), acceptance | passed for steered and plain; steered 58K 3,446 and 3,418, plain 3,494 and 3,463 tokens/s |

## Operating measurements after the switch-over

| What | steered | plain |
|---|---:|---:|
| writing, 11 answers of 1,500 tokens | 71.4 tokens/s | 72.5 tokens/s |
| power while writing, whole UPS / card | 362 / 230 W | 379 / 233 W |
| first answer after loading, warm (cold disk) | 18.5 s (18.5 s) | 18.6 s (23.5 s) |
| available RAM, loaded and idle | 7.9 GiB | 4.4 GiB |
| 250K needle | 78.9 s, found | |

Idle draw of the whole UPS branch was 58 to 61 W; since 3 Dec only the NAS and the card dock hang on the UPS.

## Outliers and repeats

In the depth series (`../tiefe-20261204-0.2.25.jsonl`) a few runs at 1K and 4K were discarded and repeated (steered 1K run 1; without MTP 1K runs 1 to 3 and 4K runs 1 to 2); only the repeats are in the file, the `lauf` numbers show the gaps.

The plain power run was repeated at 09:09, because the UPS reading during prompt reading looked low (397 W); the repeat gave 411 W, the same energy per token read (0.03 Wh per 1,000) and 1.45 Wh per 1,000 written tokens as before; `strom-faber-first-run.json` is the first run. One faber cold start took 34.5 s; the repeat took 18.5 s, and the median of the warm starts is 18.6 s (`kaltstart-faber.json`). The card drew more while writing than on 2 Dec at the same speed (steered 230 against 198 W, the UPS 362 against 341 W, about 1.41 against 1.32 Wh per 1,000 written tokens). On 3 Dec the dock was set upright again and moved away from the UPS; I have not separated that from the version.
