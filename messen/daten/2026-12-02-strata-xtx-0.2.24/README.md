# Measurements of 2 Dec 2026: Strata 0.2.24 and my own build `0.2.24-xtx3`, in use for three hours and taken back

Strata 0.2.24 ships an engine package for the RX 7900 again (engine and control 0.1.72). My patch applied unchanged, so the build is `0.2.24-xtx3`. It passed every check and ran here on 2 Dec 2026 from 15:08 to 18:19. I took it back to `0.2.23-xtx3` because with engine 0.1.72 about one load in six writes 14 to 24 % slower in most of its answers, until it is unloaded. Card in my quiet power setting unless a file or a run says `max`; NAS services running, only my agent paused.

"plain" is the original Flash-Next IQ3_XXS (`faber`), "steered" the variant with control vector and image input that my agent works with (`liber`).

| File | What |
|---|---|
| `release-0.2.24/` | the release test of the unchanged 0.2.24 package (engine 0.1.72) against the 0.2.23 package (engine 0.1.69, control 0.1.70), plain model: `version-pairs.jsonl` (three alternating load pairs, `t-neu` = 0.2.24, `t-prod` = 0.2.23), `strata-bench.json`, `standard-v1/`, `image-standard-v1/`, `fresh-engines.jsonl`, `needles-*.json` |
| `checks/build-test.json` | `0.2.24-xtx3` against the build in use (`0.2.23-xtx3`), plain and steered, two rounds |
| `checks/notes-comparison.json`, `-summary.json` | in the format of the Strata release notes: `r23` = 0.2.23 package, `r24` = 0.2.24 package, `x24` = `0.2.24-xtx3`, each steered and plain, fresh load each time, four 500-token prose answers and two answers on a document of 3,930 tokens per load, four quiet rounds plus one at full power. Per load also the CPU core and load of every engine thread, card clock and power |
| `checks/slow-loads-32k-xtx.json`, `-summary.json` | the same procedure with a document of 32,687 tokens: `x23` = `0.2.23-xtx3`, `x24` = `0.2.24-xtx3`, steered and plain |
| `checks/task-set-and-250k.json`, `task-set-summary.json` | task set and 250K prompts on `0.2.24-xtx3` |
| `checks/rescue-steered.json`, `checks/soak-90min.txt` | self-rescue and 90 minutes of continuous load, steered |
| `strata-bench-alternating/`, `strata-bench-alternating-max/` | `tools/strata_bench.py --long`, three rounds alternating between the 0.2.24 package and `0.2.24-xtx3`, and one round at full power |
| `strom-*.json`, `kaltstart-*.json`, `kaltstart-faber-repeat.json`, `wartezeit*.json`, `zwei.json`, `memory-*.json`, `needles-*-faber.json`, `needles-*-liber.json`, `bench/`, `../tiefe-20261202-0.2.24.jsonl` | the operating measurements on `0.2.24-xtx3` while it was in use |

## The slow loads

| Engine | loads that write below 90 % of the fastest load of the same run |
|---|---:|
| 0.2.24 package (0.1.72) | 2 of 13 (release test 2 of 3, notes comparison 0 of 10) |
| `0.2.24-xtx3` (0.1.72) | 4 of 26 (build test 0 of 6, notes comparison 1 of 10, 32K run 3 of 10) |
| 0.2.23 package (0.1.69) and `0.2.23-xtx3` (0.1.70) | 0 of 27 |

The slow loads wrote 49.6 to 62 instead of about 64 to 73 tokens/s (load medians); single answers inside a slow load can still run at normal speed. In them MTP acceptance and prompt reading (32K at 3,326 to 3,351 tokens/s) are the same as in fast loads of the same engine; cache size and the engine's start-up lines do not differ. Wherever card power was recorded (all three slow loads of the 32K run, the slow load of the notes comparison), the card drew less while writing: load medians around 176 W against 186 to 199 W. The engine thread that Strata does not pin to a core was on the E-cores 11 to 13 almost every time; in one slow load it was on core 0, and on the low-power cores 14 and 15 only in fast loads at full power. So the CPU's low-power cores do not explain it. Cause unknown.

In the release test the 0.2.24 package also read a prompt of 251,626 tokens in 127 s (`needles-250k.json`: 127.3 s with the answer), in a load right after the two slow ones; the 0.1.69 package needs 102 to 104 s for it. 32K and 128K were faster than on 0.1.69 (15.8 against 18.4 s, 46.2 against 53.5 s). A repeat with a 250K prompt failed because my prompt exceeded the context; it is not in the data.

## Comparison in the format of the release notes

| Median of four quiet rounds, tokens/s | 0.2.23 package | 0.2.24 package | `0.2.24-xtx3` |
|---|---:|---:|---:|
| steered, prose | 64.7 | 66.0 | 69.5 |
| steered, 4K document | 65.1 | 67.4 | 71.7 |
| plain, prose | 69.4 | 70.1 | 71.9 |
| plain, 4K document | 73.1 | 71.3 | 73.9 |
| reading the 4K document, steered / plain | 770 / 829 | 768 / 827 | 1,011 / 1,063 |

## Checks before it went into use

| Check | Result |
|---|---|
| comparison with `0.2.23-xtx3`, two rounds | reading equal (steered 16K / 58K / 128K in round 2: 2,402 / 3,486 / 3,632 against 2,409 / 3,500 / 3,636), all hidden numbers found, image input, tool call and control vector as before, no error lines |
| 32K alternating with `0.2.23-xtx3` | steered 3,318 against 3,304, plain 3,328 against 3,334 tokens/s |
| task set, 102 graded tasks | steered 97, plain 95 (on 0.2.23: 97 and 96) |
| 250K prompt | 70.9 to 71.8 s, the hidden number found every time |
| self-rescue, steered | passed |
| 90 minutes of continuous load, steered | 1,330 requests, 0 errors, 190 of 190 hidden numbers, no non-finite values |
| switch-over (15:08) and back (18:19) | both acceptance tests passed; after going back steered 58K 3,496 and 3,419, 128K 3,579 tokens/s |

## Outliers and repeats

The faber cold start once took 47.5 s; five repeats took 18.6 to 20.8 s (`kaltstart-faber-repeat.json`). The day's power run gave 1.3 instead of 1.5 Wh per 1,000 written tokens. In the notes comparison of the same day the 0.2.23 package, the 0.2.24 package and `0.2.24-xtx3` drew the same while writing (load medians 184 to 197 W), so the lower figure is more likely the day than the version.

In `checks/notes-comparison.json` and `checks/slow-loads-32k-xtx.json` the one-word check after loading (`ok`) fails in every variant, the old builds included: it allows only 20 tokens and the model thinks first. It says nothing about the builds.
