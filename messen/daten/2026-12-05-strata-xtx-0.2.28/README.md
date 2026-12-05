# Measurements of 5 Dec 2026: Strata 0.2.28 and my own build `0.2.28-xtx3`, in use since 5 Dec, 17:40

Strata 0.2.28 ships control 0.1.75.0 and no new engine package for the RX 7900: the engine for this model stays 0.1.73, as in 0.2.25, 0.2.26 and 0.2.27. Its notes name a download service, using model files of your own and changes for Qwen4, and nothing for Flash-Next on this card. "Release 0.2.28" in these files is therefore the 0.2.25 engine package with the 0.2.28 control. My patch applied unchanged to the 0.2.28 source, so the build is `0.2.28-xtx3`. Card in my quiet power setting unless a file or a run says `max`; NAS services running, my agent and its memory service paused.

"plain" is the original Flash-Next IQ3_XXS (`faber`), "steered" the variant with control vector and image input that my agent works with (`liber`).

| File | What |
|---|---|
| `checks/build-test.json` | `0.2.28-xtx3` (`t-fo-*`) against the build in use (`0.2.25-xtx3`), plain and steered, two rounds; `t-fo-aus` = `0.2.28-xtx3` with the gfx1100 prompt switches off |
| `checks/comparison-block.json`, `-verdict.json`, `-loads.json` | in the format of the Strata release notes: `alt` = 0.2.27 package, `neu` = 0.2.28 package, `xtx` = `0.2.28-xtx3`, each steered and plain, a fresh load each time, four quiet rounds plus one at full power, prose and a 4K document, reading 16K and 32K with hidden numbers; per load the writing speed, so that slow loads show. This is the repeat (16:10 to 17:34) |
| `checks/comparison-block-first-run.json`, `-first-run-verdict.json` | the first run of the same block (14:07 to 15:31), which stopped the switch-over because of two slow loads |
| `checks/task-set-and-250k.json`, `task-set-summary.json` | task set and 250K prompts on `0.2.28-xtx3` |
| `checks/rescue-steered.json`, `checks/soak-90min.txt` | self-rescue and 90 minutes of continuous load, steered |
| `strata-bench-alternating/`, `strata-bench-alternating-max/` | `tools/strata_bench.py --long`, plain, three rounds alternating between the 0.2.28 package and `0.2.28-xtx3`, and one round at full power |
| `strom-*.json`, `kaltstart-*.json`, `wartezeit*.json`, `zwei.json`, `memory-*.json`, `needles-*-faber.json`, `needles-*-liber.json`, `bench/`, `../tiefe-20261205-0.2.28.jsonl` | the operating measurements on `0.2.28-xtx3` after the switch-over |

There is no needle test of the unchanged 0.2.28 release: its engine is the one measured on 4 Dec (`../2026-12-04-strata-xtx-0.2.25/release-0.2.25/`).

## Comparison in the format of the release notes

| Median of four quiet rounds, tokens/s | 0.2.27 package | 0.2.28 package | `0.2.28-xtx3` |
|---|---:|---:|---:|
| steered, prose | 65.4 | 65.3 | 68.6 |
| steered, 4K document | 66.2 | 67.0 | 70.8 |
| plain, prose | 69.3 | 68.5 | 71.2 |
| plain, 4K document | 69.7 | 71.6 | 79.8 |
| reading the 4K document, steered / plain | 765 / 824 | 763 / 828 | 997 / 1,074 |
| reading 32K, steered / plain | 2,531 / 2,430 | 2,532 / 2,434 | 3,215 / 3,241 |

All 120 hidden numbers were found, 20 in every variant; no error lines in any engine log. At full power (one round) `0.2.28-xtx3` wrote 71.0 steered and 72.9 plain. The 0.2.27 and 0.2.28 packages are the same engine with a different control, and they measure the same.

## Slow loads: two in the first run of the block, none in the repeat

A slow load is one whose median writing speed is below 90 % of the fastest load of the same row.

| Where | slow loads | writing speed per load, steered, tokens/s |
|---|---:|---|
| `0.2.28-xtx3`, first run of the block | 2 of 4 quiet loads | 56.8, 59.8, 67.5, 68.0 |
| 0.2.27 package, first run of the block | 3 of 4 quiet loads | see `checks/comparison-block-first-run.json` |
| `0.2.28-xtx3`, repeat | 0 of 10 | 67.6, 68.2, 68.7, 68.8 (quiet), 71.0 (full power) |
| 0.2.28 package, repeat | 0 of 10 | 67.2, 65.1, 63.6, 66.1 (quiet), 65.0 (full power) |
| 0.2.27 package, repeat | 1 of 10 (plain: 56.7 against about 70) | 66.0, 61.1, 65.2, 65.7 (quiet), 65.0 (full power) |
| `0.2.25-xtx3`, the build in use, in the build test | 1 of 2 steered (47.0 against 65.1), 1 of 2 plain (57.7 against 65.2) | |

My chain switches over only when the own build shows no slow load, so the first run stopped it and I ran the block again. The slow loads again showed on the own build and on an unchanged package alike, and they came and went between two runs of the same binaries 40 minutes apart. Cause still unknown. The night before, the same block for 0.2.27 had stopped for the same reason (two slow loads each, steered and plain, on the own build), which is why `0.2.27-xtx3` never went into use.

## Checks before it went into use

| Check | Result |
|---|---|
| comparison with `0.2.25-xtx3`, two rounds | steered 16K / 58K / 128K reading 2,388 / 3,400 / 3,516 against 2,425 / 3,384 / 3,550 (median of two rounds), all hidden numbers found, image input, tool call and control vector as before, no error lines |
| task set, 102 graded tasks | steered 98, plain 94 (on `0.2.25-xtx3`: 96 and 97). Plain failed two code tasks and one prompt-injection task that it had passed before; a repeat of plain the same evening (21:12 to 21:35, build already in use) passed all three and scored 97, see `repeat` in `task-set-summary.json`; over my builds since 0.2.15 both variants land between 94 and 98 from run to run |
| 250K prompt (247,954 tokens) | 72.7 to 73.2 s, the hidden number found every time |
| self-rescue, steered | passed: the forced non-finite output ended in a 503 with the engine's own message, the next request answered in 1.6 s |
| 90 minutes of continuous load, steered | 1,288 requests, 0 errors, 184 of 184 hidden numbers, no non-finite values; available RAM never below 6.0 GiB |
| switch-over (17:40), acceptance | passed for steered and plain; steered 58K 3,450 and 3,393, plain 3,489 and 3,466 tokens/s |

## Operating measurements after the switch-over

| What | steered | plain |
|---|---:|---:|
| writing, answers of 1,500 tokens | 67.9 tokens/s | 72.4 tokens/s |
| power while writing, whole UPS / card | 361 / 225 W | 385 / 231 W |
| first answer after loading, warm (cold disk) | 18.5 s (19.5 s) | 19.5 s (20.5 s) |
| available RAM, loaded and idle | 8.3 GiB | 4.6 GiB |
| 250K needle | 76.5 s, found | 76.3 s, found |

Both variants come to 1.5 Wh per 1,000 written tokens. Idle draw of the whole UPS branch was 57 to 60 W.

## Outliers and repeats

One cold start of each variant took longer (plain 22.5 s, steered 21.5 s); each was repeated and the repeat is in the median, the slow run is kept under `ausreisser_laeufe`. In `zwei.json` two model switches of about 23 s were repeated in the same way; one of 28 s stayed in the series. While reading prompts the UPS reading differs from run to run (493 W plain, 445 W steered here; 411 and 484 W on 4 Dec) while the card alone stays at 287 to 299 W.
