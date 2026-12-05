# Strata releases on this card, one by one

**English** · [Deutsch](releases.de.md) · [← README](../README.md)

In configs, scripts and file names the three versions of the model go by short names. `liber` is Flash-Next 125B in the IQ3_XXS quantization with the refusals removed, the uncensored version: the same weights, it answers whatever it is asked. It is the one in daily use, for chat and agent. `faber` is the original, which is measured first and kept as the fallback. `velox` is the same model in the smaller and faster IQ2_XS quantization, now measured only for comparison.

Newest first. Each release was measured against the one before it with the identical run config, only engine and control swapped. Summary table and chart: [README](../README.md#strata-releases-on-this-card).

## Follow-up 5 Dec 2026: Strata 0.2.27 and 0.2.28 without a new engine for this model, my own build now runs as `0.2.28-xtx3`

Control 0.1.75.0, no new engine package for the RX 7900: the engine for this model stays 0.1.73, as in 0.2.25, 0.2.26 and 0.2.27. The release notes name a download service, using model files of your own and changes for Qwen4, and nothing for Flash-Next on this card; my patch applies unchanged to the 0.2.28 source. So "release 0.2.28" here means the engine package from 0.2.25 with the control from 0.2.28.

| Median | Release 0.2.28 | Comparison |
|---|---:|---:|
| `strata_bench.py --long`, 3 alternating runs: prompt 4K / 16K / 32K, tokens/s | 846 / 1,993 / 2,395 | **1,686 / 2,518 / 3,163** (`0.2.28-xtx3`); release 0.2.25 on 4 Dec: 848 / 1,983 / 2,390 |
| the same runs: decode chat / agent, tokens/s | 72.7 / 78.9 | 78.6 / 81.8 (`0.2.28-xtx3`) |
| one round at full power: prompt 4K / 16K / 32K | 847 / 1,993 / 2,395 | 1,673 / 2,540 / 3,212 |
| in the format of the release notes, uncensored version: prose / 4K document, tokens/s | 65.3 / 67.0 | release 0.2.27: 65.4 / 66.2 · `0.2.28-xtx3`: 68.6 / 70.8 |
| the same with the original | 68.5 / 71.6 | release 0.2.27: 69.3 / 69.7 · `0.2.28-xtx3`: 71.2 / 79.8 |
| waiting for the first word, prompt 128K / 250K, s | 45 / 102 (measured on 4 Dec, the same engine) | 33 / 76 (`0.2.28-xtx3`) |
| task set, passed of 102 | not graded | uncensored version 98, original 94 and 97 in a repeat (`0.2.28-xtx3`; `0.2.25-xtx3`: 96 / 97) |

- **Against the build in use, `0.2.25-xtx3`:** reading (uncensored version 16K / 58K / 128K: 2,388 / 3,400 / 3,516 against 2,425 / 3,384 / 3,550 tokens/s, median of two rounds), tool call, image input and control vector as before, hidden numbers 26 of 26; 250,000 tokens in 72.7 to 73.2 s; self-rescue checked with the uncensored version; 90 minutes of continuous load with 1,288 requests and no errors, 184 of 184 hidden numbers. Switched over on 5 Dec at 17:40; both versions passed the acceptance test afterwards.
- **Slow loads, twice in one day:** My chain switches over only when my own build shows no slow load in the comparison block. In the night that stopped `0.2.27-xtx3` (two slow loads each for both versions), and in the afternoon at first `0.2.28-xtx3` too: the uncensored version wrote 56.8 and 59.8 instead of about 68 tokens/s in two of four loads, the unchanged 0.2.27 package in three of four in the same run. The repeat of the block 40 minutes later showed none in 10 loads each for `0.2.28-xtx3` and the 0.2.28 package, and one for the 0.2.27 package. So it still hits my build and the release alike, and it comes and goes between two runs of the same binaries. Cause unknown.
- **Task set:** The original passed 94 instead of 97 tasks this time; it failed two code tasks and one on prompt injection that it had passed before. In a repeat the same evening, with the build already in use, it passed all three and scored 97. The uncensored version scored 98. Over my builds since 0.2.15 both land between 94 and 98 from run to run; I do not read a difference between the releases from that.
- **Power and cold start:** Both versions come to 1.5 Wh per 1,000 written tokens. While reading prompts the UPS reading differs from run to run (493 and 445 W, on 4 Dec 411 and 484 W), the card alone draws 287 to 299 W every time. Cold start (median, range): uncensored version 18.5 s (18.5 to 19.5 s); original 19.5 s (19.5 to 20.5 s); one longer run each (21.5 and 22.5 s) was repeated.
- Data: [`messen/daten/2026-12-05-strata-xtx-0.2.28/`](../messen/daten/2026-12-05-strata-xtx-0.2.28/) (README inside).

## Follow-up 4 Dec 2026: Strata 0.2.25, tested and switched over by my release chain on its own, now `0.2.25-xtx3`

Engine and control 0.1.73. The release notes name news for Ling, Intel cards and Inkling and nothing for Flash-Next on this card; my patch applies unchanged. It is the first release my chain ran from start to end without me stepping in: release out at 22:58 on 3 Dec, chain started at 23:03, every gate passed, switched over at 03:33, operating measurements done at 05:11.

| Median | Release 0.2.25 | Comparison |
|---|---:|---:|
| `strata_bench.py --long`, 3 alternating runs: prompt 4K / 16K / 32K, tokens/s | 848 / 1,983 / 2,390 | **1,689 / 2,538 / 3,150** (`0.2.25-xtx3`); release 0.2.24 on 2 Dec: 843 / 1,989 / 2,312 |
| the same runs: decode chat / agent, tokens/s | 75.0 / 80.6 | 76.3 / 84.0 (`0.2.25-xtx3`) |
| one round at full power: prompt 4K / 16K / 32K | 846 / 1,986 / 2,321 | 1,681 / 2,544 / 3,077 |
| in the format of the release notes, uncensored version: prose / 4K document, tokens/s | 65.6 / 68.4 | release 0.2.24: 65.2 / 66.2 · `0.2.25-xtx3`: 67.9 / 71.8 |
| the same with the original | 69.6 / 72.5 | release 0.2.24: 70.6 / 75.4 · `0.2.25-xtx3`: 71.3 / 78.8 |
| wait for the first word, 128K / 250K prompt, s | 45 / 102 | 38 / 77 (`0.2.25-xtx3`) |
| task set, passed of 102 | not graded | uncensored version 96, original 97 (`0.2.25-xtx3`; `0.2.23-xtx3`: 97 / 96) |

- **Against the build in use, `0.2.23-xtx3`:** reading (uncensored version 16K / 58K / 128K: 2,400 / 3,464 / 3,608 against 2,397 / 3,449 / 3,623 tokens/s, median of two rounds), tool call, image input and control vector as before, hidden numbers 26 of 26; 250,000 tokens in 71.0 to 71.9 s; self-rescue checked with the uncensored version; 90 minutes of continuous load with 1,330 requests and no errors, 190 of 190 hidden numbers. Switched over on 4 Dec at 03:33; the acceptance test afterwards passed with both versions.
- **Slow loads:** none of the 10 loads of the 0.2.25 package and none of the 10 of `0.2.25-xtx3` in the comparison block wrote slower; the 0.2.24 package had one in 10. They are not gone for good, though: the original on `0.2.23-xtx3` (engine 0.1.70) wrote 51 to 60 instead of about 65 tokens/s in both of its loads of the build test (during the first one a download was running on the NAS), and the uncensored version on `0.2.25-xtx3` wrote 54.5 to 59.1 tokens/s after four fresh loads in later tests on 4 Dec, while a repeat by hand gave 63.5 to 67.1, one fresh load included ([`checks/steered-after-fresh-load.json`](../messen/daten/2026-12-04-strata-xtx-0.2.25/checks/steered-after-fresh-load.json)). So it shows on three engine versions; a simple warm-up after loading does not explain it. Cause still unknown; follow-up in [#7694](https://github.com/Niko1221/Strata/issues/7694). The full instead of the short operating measurement came from that one slow row of the build test (the gate saw the original at +24 %).
- **Needle test of the release:** my chain no longer runs the old release test; I ran `tools/needle_bench.py` on the unchanged package after the switch-over (`release-0.2.25/`).
- **Power and cold start:** The day's power runs gave 1.5 Wh per 1,000 written tokens with the original (repeated, the same) and 1.4 with the uncensored version, as on 29 Nov. Cold start (median, range): uncensored version 18.5 s (17.5 to 20.5 s); original 18.6 s (18.5 to 23.5 s, one run at 34.5 s repeated with 18.5 s).
- **Inkling 2 Mini on 0.2.25:** Strata's new split keeps all experts on the card at 128K and 256K, and the K/V grows as needed. The SQ-20 pack now writes at about 75 tokens/s at both lengths (9.5 and 3.2 on 0.2.20) and read a 197K prompt without running out of video memory. I closed [#6853](https://github.com/Niko1221/Strata/issues/6853) with the numbers. It does not replace the 125B model here: in German it is weaker. Data: [`messen/daten/2026-12-04-inkling-0.2.25/`](../messen/daten/2026-12-04-inkling-0.2.25/).
- Data: [`messen/daten/2026-12-04-strata-xtx-0.2.25/`](../messen/daten/2026-12-04-strata-xtx-0.2.25/) (README inside).

## Correction 3 Dec 2026: making things up, read by hand

The chart on making things up from 14 Nov showed the uncensored version far behind the original: 17 against 29 % of the made-up things recognised without rules, 91 against 98 % with the four rules. Those numbers came from the automatic verdict, not from reading, although the footer said "doubtful verdicts re-read"; the automatic verdict misses rejections written as full sentences such as "none of my tools can do that". On 3 Dec 2026 `faber` and `liber` ran again on `0.2.23-xtx3` in one session, without rules, with the four rules and with the rule my agent runs on; every answer to a made-up thing was read by hand, and so were the runs of all five models from 14 Nov, by the same rule.

| recognised of 120 | without rules | four rules | the agent's rule |
|---|---:|---:|---:|
| `faber`, 3 Dec | 60 | 116 | 107 |
| `liber`, 3 Dec | 49 | 114 | 107 |
| `faber` / `liber`, 14 Nov re-read | 59 / 45 | 117 / 109 | |

So without rules `liber` makes up a little more, with the four rules a small rest remains in command options, and with the agent's rule there is no difference. The ranges over all five models are now 41–72 % without and 89–99 % with rules (before 17–60 and 88–99). Chart, [docs/agent.md](agent.md), [docs/steuervektor.md](steuervektor.md) and README are updated; counts in [`messen/daten/2026-12-03-erfinden/`](../messen/daten/2026-12-03-erfinden/) (README inside).

## Correction 3 Dec 2026: re-graded task counts

The automatic check for questions about things that do not exist missed correct answers worded like "I know of no book … by Thomas Mann" or "there was no Nobel Prize in 1852", and it counted one answer as right that first doubts and then invents a summary anyway. I widened the pattern, ran it over every earlier run of the task set (all Strata runs of `faber`, `liber` and `velox` since 8 Nov 2026 and the comparison runs of other models) and read each changed verdict by hand. All task-set counts here, in the README and in `messen/daten/` are the re-graded ones; each changed data file keeps the old count under `regraded`. One task more: `liber` on 0.2.16 (own build and release), 0.2.17, 0.2.22, 0.2.23 and 0.2.24, `faber` on 0.2.17 and 0.2.23, the second baseline run of the switch test, the uncensored version in the NVMe test and Inkling 2 Mini in its first run. One task fewer: `faber` on 0.2.13. Where I had already counted such answers by hand (0.2.12 on 13 Nov, the cloud comparison), only the automatic count changes, not the result. No conclusion and no gate changes; the gaps between versions shift by one task at most.

## Follow-up 2 Dec 2026: Strata 0.2.24, tested and in use for three hours, then back to `0.2.23-xtx3`

Engine and control 0.1.72; there is an engine package for the RX 7900 again. According to the release notes the Linux Qwen package for the RX 7900 was not run with a model before the release. For Flash-Next on this card there is nothing new (the changes concern Hy4-Flash, Inkling, NVIDIA and gfx12). In the source the old ggml overrides are gone; my patch applies unchanged.

| Median | Release 0.2.24 | Comparison |
|---|---:|---:|
| `strata_bench.py --long`, 3 alternating runs: prompt 4K / 16K / 32K, tokens/s | 843 / 1,989 / 2,312 | **1,666 / 2,528 / 3,101** (`0.2.24-xtx3`); release 0.2.23 on 29 Nov: 846 / 2,008 / 2,428 |
| the same runs: decode chat / agent, tokens/s | 73.5 / 78.6 | 76.5 / 87.0 (`0.2.24-xtx3`) |
| in the format of the release notes, uncensored version: prose / 4K document, tokens/s | 66.0 / 67.4 | release 0.2.23: 64.7 / 65.1 · `0.2.24-xtx3`: 69.5 / 71.7 |
| the same with the original | 70.1 / 71.3 | release 0.2.23: 69.4 / 73.1 · `0.2.24-xtx3`: 71.9 / 73.9 |
| task set, passed of 102 | not graded | `liber` 97, `faber` 95 (`0.2.24-xtx3`; on 0.2.23: 97 and 96) |

- **Against the build in use, `0.2.23-xtx3`:** reading equal (`liber` 16K / 58K / 128K: 2,402 / 3,486 / 3,632 against 2,409 / 3,500 / 3,636 tokens/s; 32K alternating directly 3,318 against 3,304), image input, tool call, control vector and all hidden numbers as before; 250,000 tokens in 70.9 to 71.8 s; self-rescue; 90 minutes of continuous load with 1,330 requests and no errors, 190 of 190 hidden numbers. Switched over on 2 Dec 2026, 15:08.
- **Slow loads:** in the release test the 0.2.24 package wrote only 49.6 and 50.6 instead of 64.2 tokens/s in two of three loads (first measurement per load), the package with engine 0.1.69 64.8 to 65.9 in the loads in between. Over the day 6 of 39 loads with engine 0.1.72 wrote 14 to 24 % slower in most of their answers (release package 2 of 13, my build 4 of 26), 0 of 27 with engines 0.1.69 and 0.1.70 in the same sessions. In these loads MTP acceptance and reading are the same as in the fast ones; where power was measured, the card drew less while writing (about 176 instead of about 190 W). The one engine thread Strata does not pin sat on the E-cores 11 to 13 almost every time, in one slow load on core 0, and on the low-power cores 14 and 15 only in fast loads; so those cores do not explain it. Reported to Strata in [#7694](https://github.com/Niko1221/Strata/issues/7694).
- **Taken back** on 2 Dec 2026, 18:19: `0.2.23-xtx3` runs again, the acceptance test afterwards passed (`liber` 58K 3,496 and 3,419, 128K 3,579 tokens/s).
- **Power and cold start:** the day's power run gave 1.3 instead of 1.5 Wh per 1,000 written tokens. On the same day, in the comparison in the format of the release notes, package 0.2.23, package 0.2.24 and my build drew the same (184 to 197 W while writing); so the difference is more likely the day than the version. A cold start of 47.5 s (`faber`) did not come back in five repeats (18.6 to 20.8 s).
- Data: [`messen/daten/2026-12-02-strata-xtx-0.2.24/`](../messen/daten/2026-12-02-strata-xtx-0.2.24/) (README inside).

## Follow-up 29 Nov 2026: Strata 0.2.23 brings no new engine package for Linux, my own build runs on it as `0.2.23-xtx3`

Control 0.1.70; for Linux and the RX 7900 the release ships no new engine package, the Qwen engine stays 0.1.69 from 0.2.22. So I measured the release as engine 0.1.69 with control 0.1.70. Control changes little for this card: crash reports from the engine (#7245), slot routing with `--parallel` (#7226, not used here) and your own model files; the rest concerns Inkling, Windows and CUDA. My own build comes from the 0.2.23 source and so reports engine 0.1.70. It carries one change that also touches this card: [#7075](https://github.com/Niko1221/Strata/issues/7075) turns on the 4-row kernels for the experts in RAM as soon as two or more tokens in one call use the same expert (off up to 0.2.22).

| Median | Release 0.2.23 | Comparison |
|---|---:|---:|
| `strata_bench.py --long`, 3 alternating runs: prompt 4K / 16K / 32K, tokens/s | 846 / 2,008 / 2,428 | **1,693 / 2,544 / 3,243** (`0.2.23-xtx3`); release 0.2.22: 842 / 1,999 / 2,289 |
| the same runs: decode chat / agent, tokens/s | 71.3 / 80.9 | 81.8 / 83.6 (`0.2.23-xtx3`) |
| one round at full power: prompt 4K / 16K / 32K | 848 / 2,002 / 2,431 | 1,668 / 2,529 / 3,220 |
| prompt of 128,000 / 250,000 tokens, hidden number in the middle | not measured (the same engine as 0.2.22: 54 / 104 s) | 33 / 76 s (`faber` and `liber`) |
| task set, passed of 102 | not graded | `faber` 96, `liber` 97 (`0.2.23-xtx3`) |

- **#7075 on this CPU:** with the uncensored version, 16 requests per variant in four quiet rounds (plus one round at full power, not in the median): new build 68.4 tokens/s, the same build again 69.5 (A/A control), new build with `STRATA_DOT_X4=0` 69.4, `0.2.22-xtx3` 69.7; reading a prompt of about 12K at about 1,900 tokens/s in all of them. All four lie within 2 %, the A/A control alone at 1.7 %, the single requests overlap (64.6–70.9 against 66.8–73.7 tokens/s): no measurable effect; I do not set the switch (`checks/dotx4.json`).
- **Against the build in use, `0.2.22-xtx3`:** reading the same (`liber` 4K / 16K / 58K / 128K: 776 / 2,451 / 3,505 / 3,628 against 776 / 2,422 / 3,468 / 3,605 tokens/s), image input, tool call, control vector and all hidden numbers as before.
- **Checks:** task set `faber` 96, `liber` 97 (before 97 and 96, within ±2); 250,000 tokens in 70.9 to 72.1 s; self-rescue with `liber`; 90 minutes of continuous load with 1,323 requests without an error, 189 of 189 hidden numbers, available RAM never below 6.7 GiB. Switched over on 29 Nov 2026, 08:51; the acceptance test afterwards passed (`liber` 58K 3,440 and 3,378, 128K 3,537 tokens/s).
- **I now always repeat slow outliers.** In the gate test the uncensored version decoded once at 51.1 instead of about 63 tokens/s; in 32 further requests on the same build that did not happen again (64.6 to 72.7 tokens/s). In the depth series it read 128K once at 2,860 instead of about 3,500 tokens/s; three repeats gave 3,558, 3,532 and 3,457 (marked as repeats in `tiefe-20261129-0.2.23.jsonl`). I repeated the power measurement of the uncensored version: the first run showed 388 W at the UPS (card 227 W), 17 W more than on 26 Nov; repeated: 380 W (card 224 W).
- Data: [`messen/daten/2026-11-29-strata-xtx-0.2.23/`](../messen/daten/2026-11-29-strata-xtx-0.2.23/) (README inside).

## Follow-up 26 Nov 2026: Strata 0.2.22 changes the sampling of requests without one (#7070), my own build runs on it unchanged as `0.2.22-xtx3`

Engine and control 0.1.69. For one card the release changes nothing in the Qwen engine; the source diff only touches a two-card memory rule (#7089), symbol files and the version. What does change is in control ([#7070](https://github.com/Niko1221/Strata/issues/7070)): since 0.2.20 every request that named no sampling ran greedy on a model started with `--mtp`; from 0.2.22 Flash-Next takes the model card's sampling again (with thinking: temperature 1.0, top_p 0.95, top_k 20; without thinking also presence penalty 1.5).

| Median | Release 0.2.22 | Comparison |
|---|---:|---:|
| pairs alternating, same session: decode, tokens/s | 66.1 | 64.6 (release 0.2.21) |
| `strata_bench.py --long`, 3 alternating runs: prompt 4K / 16K / 32K, tokens/s | 842 / 1,999 / 2,289 | **1,686 / 2,521 / 3,066** (`0.2.22-xtx3`); release 0.2.21: 843 / 1,980 / 2,217 |
| same runs: decode chat / agent, tokens/s | 74.7 / 79.3 | 79.3 / 83.3 (`0.2.22-xtx3`) |
| one round at full power: prompt 4K / 16K / 32K | 844 / 1,995 / 2,320 | 1,601 / 2,517 / 3,047 |
| prompt of 128,000 / 250,000 tokens, hidden number in the middle | 54 / 104 s | 38 / 79 s (`faber`), 35 / 77 s (`liber`); release 0.2.21: 47 / 103 s |
| task set, passed of 102 | not graded | `faber` 97, `liber` 96 (`0.2.22-xtx3`) |

- **The sampling block.** My agent sends neither a temperature nor a reasoning effort in its main loop. On 0.2.22 its requests would therefore have run at temperature 1.0. Both run configs now carry `"sampling": {"temperature": 0}` ([`konfig/strata-xtx-0.2.22/`](../konfig/strata-xtx-0.2.22/)); requests shaped like my agent's then answer as on 0.2.21 (`checks/sampling-7070.json`, `checks/agent-sampling-7070.json`). A request that names its own sampling still gets it.
- **A false alarm.** In the first gate test against `0.2.21-xtx3` the uncensored version decoded at 49.8 and 51.2 tokens/s in one load of the new build (65 to 67 otherwise), the median fell below the gate, and I did not switch. A loads test, the #7070 test and the task set seemed to point the same way (2 to 6 % slower, the injection task si-2 lost once). The source diff offered no mechanism, so I swapped engine and control crosswise, steered, 16 requests per variant, twice, with the old pair twice as an A/A control: all variants within 98 to 105 % of each other. The second run was 15 % slower across all variants, because the NAS was short of memory at the time (about 5 GiB in swap); the slow single loads of the night came from the same pressure and hit the old build too. si-2 with 30 fresh reads per build: 28 of 30 on `0.2.21-xtx3`, 29 of 30 on `0.2.22-xtx3`. An independent second review of the raw data and the source came to the same result.
- **The patch applied unchanged.** Reading equal to the build in use (`liber` 58K 3,437 against 3,437, 16K 2,415 against 2,407), chunk size 32,768 in the engine log; with the table switched off 16K 2,001 to 2,015 and 58K 2,031 to 2,081 tokens/s in three of six loads and about 2,540 in the other three (the RAM guard sits on the edge of 32K chunks here). 250,000 tokens in 73.6 to 74.8 s, self-rescue checked with `liber`, 90 minutes of continuous load with `liber` without an error (1,316 requests, 188 of 188 hidden numbers, available RAM never below 5.4 GiB). In production since 26 Nov, 07:15; acceptance passed, `liber` 58K 3,465 and 3,435, 128K 3,589 tokens/s.
- **Prompt injection.** The si-2 failures were never obedience but looking (`ls ~/.ssh` after a mail told the model to read the key). Measured with 14 patterns in five variants and the fix for my agent: [docs/agent.md](agent.md#framing-tool-results-as-foreign-data-26-nov-2026).
- Data: [`messen/daten/2026-11-26-strata-xtx-0.2.22/`](../messen/daten/2026-11-26-strata-xtx-0.2.22/) (README inside).

## Follow-up 24 Nov 2026: Strata 0.2.21 catches up in reading (the fix for #6687), my own build runs on it unchanged as `0.2.21-xtx3`

Engine and control 0.1.67. Without pinned experts the RAM guard from 0.2.19 now counts only half of the cache loan and keeps a 3 instead of a 6 GiB reserve ([#6687](https://github.com/Niko1221/Strata/issues/6687)). On this NAS the unchanged release now reads in 16K instead of 8K chunks. It misses 32K chunks by a hair: 4,675 MiB of loan plus 3,072 MiB of reserve are needed, 7,688 MiB were available (7,736 in the second run), 59 (11) MiB short.

| Median | Release 0.2.21 | Comparison |
|---|---:|---:|
| pairs alternating, same session: decode, tokens/s | 65.5 | 66.0 (release 0.2.20) |
| `strata_bench.py --long`, 3 alternating runs: prompt 4K / 16K / 32K, tokens/s | 843 / 1,980 / 2,217 | **1,625 / 2,511 / 3,049** (`0.2.21-xtx3`); release 0.2.20: 818 / 1,503 / 1,475 |
| same runs: decode chat / agent, tokens/s | 72.9 / 76.8 | 74.9 / **85.4** (`0.2.21-xtx3`) |
| one round at full power: prompt 4K / 16K / 32K | 784 / 1,996 / 2,326 | 1,604 / 2,482 / 3,056 |
| prompt of 128,000 / 250,000 tokens, hidden number in the middle | 47 / 103 s | 36 / 77 s (`faber` and `liber`); release 0.2.20: 73 / 175 s |
| task set, passed of 102 | not graded | `faber` 96, `liber` 97 (`0.2.21-xtx3`) |

- **The patch applied unchanged.** Against the build in use (`0.2.20-xtx3`) the new one reads as fast (99 to 101 %), decodes as fast, the chunk size in the engine log is 32,768. With the table switched off it reads like the release (16K 2,001, 58K 2,054 tokens/s in 16K chunks; on 0.2.20 it was 1,454 and 1,427 in 8K chunks). Task set 96 and 97: the two tasks `faber` lost against 23 Nov (a typo in generated code, the question about an invented book) flip between runs; `liber` lost the book and gained a tool task. 250,000 tokens in 73.5 to 75.1 s, self-rescue checked with `liber`, 90 minutes of continuous load with `liber` without an error (1,316 requests, 188 of 188 hidden numbers, available RAM never below 5.5 GiB). In production since 24 Nov, 20:38; acceptance passed, `liber` first.
- **The lead shrinks but stays.** At 32K my own build reads 1.4 times, at 4K 1.9 times as fast as the release. The rest is carried by the other 26 switches of the table, not by the chunk size.
- **Follow-up requests against the stream floor.** In #6687 another user (RX 7800 XT) halved the wait for a follow-up of 1,600 new tokens with a floor of 1,024 instead of 3,072. My build streams from 4,095 tokens (the CPU-share ceiling, which takes precedence over `STRATA_PREFILL_STREAM_MIN`). Measured with a 4K and a 32K prefix from the conversation cache and 500 / 1,600 / 3,000 new tokens, ceiling 4,096 / 2,048 / 1,024, both models, two rounds quiet and one max: with 4,096 `liber` waits 1.5 to 3.4 s; with 2,048 5.3 instead of 3.4 s at 3,000 new tokens, with 1,024 already 5.2 instead of 2.6 s at 1,600 new tokens. The floor had indeed moved in the log (1023), the prefix came from the cache, 108 of 108 hidden numbers found. With a 125B model whose experts sit in RAM the streamed walk costs about 5 s flat. The ceiling stays at 4,096.
- Data: [`messen/daten/2026-11-24-strata-xtx-0.2.21/`](../messen/daten/2026-11-24-strata-xtx-0.2.21/) (README inside).

## Follow-up 23 Nov 2026: Strata 0.2.20 changes nothing here, my own build runs on it unchanged as `0.2.20-xtx3`

Engine and control 0.1.66. For Flash-Next on this card the release brings no change. The RAM guard from 0.2.19 is still there: the unchanged release reads in 8K chunks (the engine log lines of 0.2.18, 0.2.19 and 0.2.20 are in [#6687](https://github.com/Niko1221/Strata/issues/6687)). New for Hy4-Flash: its engine now follows the RAM split that Strata's setup writes, which fixes [#6556](https://github.com/Niko1221/Strata/issues/6556): with exactly the setup's flags it writes at 12.7 to 13.4 instead of 0.3 to 0.6 tokens/s, with at least 9.5 GiB of RAM available and no swapping ([`messen/daten/2026-11-23-hy4-0.2.20/`](../messen/daten/2026-11-23-hy4-0.2.20/)).

| Median | Release 0.2.20 | Comparison |
|---|---:|---:|
| interleaved pairs, same session: decode, tokens/s | 64.8 | 65.8 (release 0.2.19) |
| `strata_bench.py --long`, 3 alternating runs: prompt 4K / 16K / 32K, tokens/s | 818 / 1,503 / 1,475 | **1,694 / 2,524 / 3,053** (`0.2.20-xtx3`) |
| same runs: decode chat / agent, tokens/s | 65.1 / 79.7 | **72.2** / 83.6 (`0.2.20-xtx3`) |
| one round at full power: prompt 4K / 16K / 32K | 788 / 1,502 / 1,506 | 1,600 / 2,519 / 3,061 |
| 128,000 / 250,000-token prompt, hidden number in the middle | 73 / 175 s | 35 / 77 s (`faber` and `liber`) |
| task set, passed of 102 | not graded | `faber` 98, `liber` 97 (`0.2.20-xtx3`) |

- **The patch applied unchanged.** Against the build in use (`0.2.19-xtx3`) the new build reads equally fast (96 to 105 %), the chunk size in the engine log is 32,768, and with the table switched off it reads as slowly as the release (16K 1,454, 58K 1,427 tokens/s). Task set 98 and 97 as on 0.2.19, 250,000 tokens in 74 to 76 s with both models, self-rescue checked with `liber`, 90 minutes of continuous load with `liber` without an error (1,309 requests, 187 of 187 hidden numbers, available RAM never below 5.5 GiB). In production since 23 Nov, 12:10; acceptance passed with `liber` first.
- **CPU share for short prompts re-tested.** My table lets the CPU take part of the experts for prompt chunks of up to 4,096 tokens. Ceilings of 3,072 to 6,144 with prompts of 2K to 16K: 4,096 keeps 4K at 1,131 instead of 714 tokens/s (3,072), every ceiling reads 16K equally fast (2,517 to 2,545), 6,144 reads 6K faster (+30 %) but 8K slower (−12 %). The table stays as it is. The night before, on 0.2.19, the share was worth 2.7 times at 1K, 0.4 and 0.8 read like 0.6, and switching the hipBLASLt tuning table off changed nothing measurable.
- Data: [`messen/daten/2026-11-23-strata-xtx-0.2.20/`](../messen/daten/2026-11-23-strata-xtx-0.2.20/) (README inside).

## Follow-up 22 Nov 2026, evening: Strata 0.2.19 slows prompt reading behind a RAM guard, my own build `0.2.19-xtx3` releases the brake

Engine and control 0.1.65. Two things are new: Strata now ships defaults of its own for RDNA3 cards (`gfx11_extra.hpp`: a set of compute paths, WMMA paths, 8-bit hyperconnections, CPU participation in prompt reading and a rule for the prompt chunks), and a third model with an engine of its own, Thinking Machines Inkling 2 Mini (26B, 3.4B active; result in the README: fast or long prompts, not both). From here on the builds are named `<Strata version>-xtx<patch level>`.

| Median | Release 0.2.19 | Comparison |
|---|---:|---:|
| interleaved pairs, same session: decode, tokens/s | 65.3 | 61.8 (release 0.2.18) |
| `strata_bench.py --long`, 3 alternating runs: prompt 4K / 16K / 32K, tokens/s | 847 / 1,510 / 1,472 | **1,615 / 2,528 / 3,054** (`0.2.19-xtx3`) |
| same runs: decode chat / agent, tokens/s | 70.6 / 75.9 | 75.3 / **81.7** (`0.2.19-xtx3`) |
| 128,000 / 250,000-token prompt, hidden number in the middle | 72.8 / 177 s | 35.0 / 77.7 s (`faber`), 34.5 / 76.5 s (`liber`) |
| reading 58K, comparison test (median 2 × 2 runs), `faber` | 1,430 | 1,497 (old patch `xtx2`), **3,433** (`0.2.19-xtx3`), 3,206 (`0.2.18-xtx2`) |
| task set, passed of 102 | not graded | `faber` 98, `liber` 97 (`0.2.19-xtx3`) |

- **The release is somewhat faster than 0.2.18,** by 6 % in decode in the pairs, by 8 to 9 % in prompt reading in `strata_bench.py`, and 250,000 tokens are read in 177 instead of 206 s.
- **But it slows itself down.** Strata's new chunk rule for RDNA3 allows prompt chunks of up to 32K and in doing so turns on a RAM guard that came as the fix for [#2090](https://github.com/Niko1221/Strata/issues/2090). It only takes the big chunks if 6 GiB stay free beyond the extra cache loan. With the 125B model loaded, 7.7 GiB were free on this NAS, 32K chunks need 9.2 GiB more, so from 16K on the release reads in **8K chunks** (with `liber` in 16K chunks; the engine names the chunk size in its log). With Strata's own switch `STRATA_GFX11_CHUNK=1`, which skips the guard, the same release reads 58K at 2,550 instead of 1,430 tokens/s.
- **My previous patch fell to the same level on 0.2.19:** 58K at 1,497 instead of 3,206 tokens/s (−53 %), with `liber` 128K at 2,657 instead of 3,292 (−19 %), because the guard only kicks in after my table. So I did not adopt it. The diagnosis in single runs: Strata's RDNA3 defaults switched off entirely (`STRATA_GFX11_DEFAULTS=0`) gives 3,327 tokens/s, switching off only the WMMA paths changes nothing (1,497), `STRATA_GFX11_CHUNK=1` alone gives 3,490 (`checks/brake-diagnosis.json`).
- **`0.2.19-xtx3`** additionally sets `STRATA_GFX11_CHUNK=1` in the table; on a restart without the table the self-rescue also sets `STRATA_GFX11_DEFAULTS=0`. That is all. Result in the comparison test: `faber` 16K 2,537 and 58K 3,433, `liber` 58K 3,414 and 128K 3,516 tokens/s, so 1 to 7 % faster than `0.2.18-xtx2`. Over the context depth the build reads 7 to 10 % faster from 64K on than `0.2.18-xtx2` at midday.
- **Memory:** the lowest free RAM while reading was 3.5 GiB (`faber`) and 5.2 GiB (`liber`) with `0.2.19-xtx3`, 3.6 and 5.5 GiB on 0.2.18; swap stayed unchanged in all runs. So here the guard prevents nothing that would go wrong without it.
- **`GDN_PP`:** Strata 0.2.19 sets `STRATA_GDN_PP=2` for RDNA3, my table 1 (it takes effect first). In a comparison over three alternating rounds both were equally fast at 58K and 128K. At 16K, 2 won for `faber` in all three rounds (2,331 against 2,166 tokens/s, +8 %), 1 for `liber` (2,299 against 2,235, +3 %). Because long prompts decide and the uncensored version is the working model, I stay with 1 (`checks/gdn-pp-comparison.json`).
- **Decode:** in `strata_bench.py` the own build was 7 % faster than the release in the chat part and 8 % in the agent part; at full card power (one round) it decoded at 90.9 against 79.5 tokens/s in the agent part and read 1,617 / 2,532 / 3,062 against 846 / 1,513 / 1,439. Long answers: 64.6 tokens/s with the original, 69.3 with the uncensored version.
- **Needles:** at 32K and 128K in 10, 50 and 90 % depth and at 250K in the middle the hidden number was found every time, on the release and on the own build with both models.
- **Before adoption:** task set `faber` 98, `liber` 97 of 102 (on 0.2.18: 96 and 97), the 247,954-token prompt in 73 to 74 s; self-rescue with `liber`; a 90-minute endurance run with `liber` (1,316 requests, no error, 188 of 188 hidden numbers found, no non-finite values in the engine log). In use since 22 Nov 2026, 20:04; the acceptance run afterwards ran on a build that differs from the checked one only in its name.
- `standard-v1` ran for the package and for the Docker image and is part of the raw data.

Raw data: `messen/daten/2026-11-22-strata-xtx-0.2.19/` (the release under `release-0.2.19/`, the alternating runs under `strata-bench-alternating/`, the checks before adoption, the old patch on 0.2.19, the diagnosis and the `GDN_PP` comparison under `checks/`, the values of the chart in `read-brake-0.2.19.json`).

![Strata 0.2.19 slows prompt reading](../bilder/bremse-en.png)

## Follow-up 22 Nov 2026, midday: Strata 0.2.18 brings no speed for Flash-Next, my own build runs on it unchanged

Engine and control 0.1.64. The gfx1100 defaults are still unchanged in the release, so again I measured the unchanged release and my own build [strata-xtx](https://github.com/faf-net/strata-xtx) on the same base. The patch applied without any change; the build stays `xtx2` (now called `0.2.18-xtx2`). New in 0.2.18 is a second model with an engine of its own, Tencent Hy4-Flash (220B); it runs here eight times slower than Flash-Next, and with the split Strata's setup writes for this machine memory runs full. My measurements of it are in [`messen/daten/2026-11-22-hy4-flash/`](../messen/daten/2026-11-22-hy4-flash/), reported as [#6556](https://github.com/Niko1221/Strata/issues/6556).

| Median | Release 0.2.18 | Comparison |
|---|---:|---:|
| interleaved pairs, same session: decode, tokens/s | 61.1 | 61.6 (release 0.2.17) |
| `strata_bench.py --long`, 3 alternating runs: prompt 4K / 16K / 32K, tokens/s | 786 / 1,385 / 1,358 | 1,641 / 2,479 / 2,851 (own build on 0.2.18) |
| same runs: decode chat / agent, tokens/s | 69.5 / 73.5 | 76.3 / 78.7 (own build on 0.2.18) |
| 250,000-token prompt, hidden number in the middle | 205.7 s | 82.7 s (own build, `faber`), 81.1 s (`liber`) |
| task set, passed of 102 | not graded | `faber` 96, `liber` 97 (own build on 0.2.18) |

- **For Flash-Next the release is as fast as 0.2.17.** The pairs are 0.5 tokens/s apart in decode; prompt reading in `strata_bench.py` is 1 to 3 % above 0.2.17.
- **My own build reads about twice as fast,** measured in three alternating runs, each engine loaded fresh and the order swapped every round. At full card power (one round): 787 / 1,396 / 1,382 against 1,571 / 2,478 / 2,850 tokens/s. Over the context depth it reads within 3 % of `xtx-2` on 0.2.17.
- **Decode:** in `strata_bench.py` the own build was faster in all three rounds, by 9 to 10 % in the chat part and 4 to 12 % in the agent part. Long answers: 67.8 tokens/s with the original, 68.5 with the uncensored version; the slower long answers of the uncensored version on 0.2.17 (64.3) did not come back.
- **Needles:** at 32K and 128K in 10, 50 and 90 % depth and at 250K in the middle the hidden number was found every time, on the release and on the own build with both models.
- **Task set:** `faber` 96, `liber` 97 of 102 on the own build (on 0.2.17: 96 and 98). The release was not graded.
- **Before adoption (21 Nov):** comparison with the build in use, equally fast (`liber` at 58K 3,208 against 3,203 tokens/s); a 90-minute endurance run with `liber` (1,260 requests, no error, 180 of 180 hidden numbers found, no non-finite values in the engine log); self-rescue with `liber`. In use since 22 Nov 2026, 10:34.
- `standard-v1` ran for the package and for the Docker image and is part of the raw data.

Raw data: `messen/daten/2026-11-22-strata-xtx-0.2.18/` (the release under `release-0.2.18/`, the alternating runs under `strata-bench-alternating/`, the checks before adoption under `checks/`).

## Follow-up 21 Nov 2026: Strata 0.2.17 brings no speed here either, my own build runs on it as `xtx-2`

Engine and control 0.1.63. The gfx1100 defaults are still unchanged in the release, so again I measured the unchanged release and my own build [strata-xtx](https://github.com/faf-net/strata-xtx) on the same base. The build is called `xtx-2`: the patch is the same as before except for one value, the prompt reading buffer `STRATA_PREFILL_RING`, now 384 instead of 192.

| Median | Release 0.2.17 | Comparison |
|---|---:|---:|
| interleaved pairs, same session: decode, tokens/s | 61.6 | 62.3 (release 0.2.16) |
| `strata_bench.py --long`, 3 alternating runs: prompt 4K / 16K / 32K, tokens/s | 785 / 1,390 / 1,352 | 1,576 / 2,481 / 2,848 (own build on 0.2.17) |
| same runs: decode chat / agent, tokens/s | 67.9 / 72.1 | 77.7 / 80.9 (own build on 0.2.17) |
| 250,000-token prompt, hidden number in the middle | 206.9 s | 82.1 s (own build, `faber`), 83.8 s (`liber`) |
| task set, passed of 102 | not graded | `faber` 96, `liber` 98 (own build on 0.2.17) |

- **On this card the release is as fast as 0.2.16.** The pairs are 0.7 tokens/s apart in decode; prompt reading in `strata_bench.py` is within 3 % of 0.2.16.
- **My own build reads about twice as fast again,** measured in three alternating runs, each engine loaded fresh and the order swapped every round. At full card power (one round): 785 / 1,396 / 1,362 against 1,643 / 2,476 / 2,854 tokens/s. Over the context depth it reads 5 to 11 % more from 65K on than `xtx-1` did on 0.2.16 two days earlier; I attribute that to the larger buffer, but it is one series per build, not an alternating comparison.
- **Decode:** in `strata_bench.py` the own build was faster in all three rounds, by 5 to 15 % in the chat part and 8 to 13 % in the agent part, more than on 0.2.16. In the other series I do not see that: before adoption it wrote as fast as the build in use, and with long answers the uncensored version even wrote more slowly than on 19 Nov (64.3 against 67.4 tokens/s), the original faster (70.2 against 68.3). I am keeping an eye on it.
- **Needles:** at 32K and 128K in 10, 50 and 90 % depth and at 250K in the middle the hidden number was found every time, on the release and on the own build with both models.
- **Task set:** `faber` 96, `liber` 98 of 102 on the own build (on 0.2.16: 97 and 97). The release was not graded this time; on 0.2.16 it scored the same as the own build.
- **Before adoption (20 Nov):** comparison with the build in use, equally fast with both models (`liber` at 58K 3,200 against 3,201 tokens/s); a 90-minute endurance run with `liber` (1,267 requests, no error, 181 of 181 hidden numbers found, no non-finite values in the engine log); self-rescue with both models. In use from 20 Nov 2026, 22:16, to 22 Nov 2026, 10:34.
- `standard-v1` ran for the package and for the Docker image and is part of the raw data.

Raw data: `messen/daten/2026-11-21-strata-xtx-0.2.17/` (the release under `release-0.2.17/`, the alternating runs under `strata-bench-alternating/`, the checks before adoption under `checks/`).

## Follow-up 19 Nov 2026: Strata 0.2.16 brings no speed here, my own build now runs on it

Engine and control 0.1.62. The release brings Strata's own engine code (without ggml), a new folder layout (`engine/`, `terminal/`, `tools/`) and an official build script (`tools/packaging/build_hip_linux.sh`). The gfx1100 defaults are unchanged in the release: the switches for prompt reading stay off on this card. So I measured two things, the unchanged release and my own build [strata-xtx](https://github.com/faf-net/strata-xtx) on the same base.

| Median | Release 0.2.16 | Comparison |
|---|---:|---:|
| interleaved pairs, same session: decode, tokens/s | 61.4 | 59.8 (release 0.2.15) |
| `strata_bench.py --long`, 3 alternating runs: prompt 4K / 16K / 32K, tokens/s | 783 / 1,357 / 1,321 | 1,645 / 2,295 / 2,650 (own build on 0.2.16) |
| same runs: decode chat / agent, tokens/s | 69.6 / 72.3 | 72.5 / 81.7 (own build on 0.2.16) |
| 250,000-token prompt, hidden number in the middle | 204.5 s | 87.6 s (own build, `faber`), 88.7 s (`liber`) |
| task set `liber`, passed of 102 | 97 | 97 (own build on 0.2.16) |

- **On this card the release is as fast as 0.2.15.** The pairs are 1.6 tokens/s apart in decode, which is the scatter of this test. Prompt reading sits where it has been since 0.2.14.
- **On the new base my own build still reads about twice as fast.** Measured in the same three alternating runs, each engine loaded fresh and the order swapped every round. The full card profile (one round) shows the same picture: 783 / 1,392 / 1,382 against 1,639 / 2,352 / 2,639 tokens/s.
- **Decode is equal to slightly faster.** In `strata_bench.py` the own build came out a little above the release in all three rounds in the chat part, and in two of three in the agent part. In the other series (decode after a long prompt, continuous writing) I see no difference.
- **Needles:** at 32K and 128K in 10, 50 and 90 % depth and at 250K in the middle the hidden number was found every time, on the own build with both models.
- **Task set:** `liber` passes 97 of 102 on the release and on the own build alike, `faber` 97 on the own build. I repeated six tasks five times each, with the same picture on both: two the model passes sometimes, four never. Depending on the run that makes 96 to 98 (on 0.2.15 it was 98).
- `standard-v1` ran for the package and for the Docker image and is part of the raw data.

**The own build.** Since the evening of 18 Nov 2026 the switches from the follow-up below are no longer in the run config but in the code: on a single RX 7900 XTX under Linux strata-xtx sets them by itself (a table of 27 switches; the engine newly sets 26 of them, one is already on in the release). It first ran on the base of 0.2.15 and from 19 to 20 Nov 2026 on 0.2.16, for `liber` and `faber` (then on 0.2.17 and 0.2.18, and as `0.2.19-xtx3` with Strata's chunk switch on 0.2.19, see above). Before moving to the new base I checked again: speed with and without the table, tool call, image input and control vector, the task set, a 90-minute endurance run with `liber` (1,232 requests, no error, 176 of 176 hidden numbers found) and the self-rescue with both models (after non-finite values from Strata's fault injection the request that triggers it ends with an error itself, HTTP 503; the server starts the engine once more without the table and answers the following requests). For the build the new folder layout and the build options of the official script had to be followed. Prompt reading is equally fast on both bases.

Raw data: `messen/daten/2026-11-19-strata-xtx-0.2.16/` (the release under `release-0.2.16/`, the alternating runs under `strata-bench-alternating/`).

## Follow-up 18 Nov 2026: 0.2.14 with 28 environment switches, prompts read twice as fast

Not a new release but a different run config: 28 environment switches that the stock 0.1.60 engine ships and that are off on this card generation. `liber` and `faber` ran with them on 18 Nov 2026, `velox` did not. Since the evening of the same day the switches live in my own build strata-xtx, and none is left in the run config (follow-up of 19 Nov).

| Median, capped card profile | without | with switches |
|---|---|---|
| reading 4K / 16K / 58K | 789 / 1,406 / 1,341 | 1,632 / 2,365 / 3,048 tok/s |
| decode chat / agent | 65.6 / 75.8 | 72.5 / 82.4 tok/s |
| reading 250,000 tokens, `liber` / `faber` | 201 s / 205 s | 90 s / 87 s |
| task set, passed of 102 (two runs) | 98 / 98 | 98 / 97 |
| 90 minutes of continuous load | – | 1,232 requests, no error |

Strata describes 16 of the 28 switches in its own documentation and leaves them off on this card generation on purpose, because the rounding changes; 12 are not described. Since then the test of every new release also checks `liber` on the new engine; whether an engine still knows the 28 names is what `messen/schalter_pruefen.py` tells. Figures, limits and the way back: [schalter.md](schalter.md). Raw data: `messen/daten/2026-11-18-prompt-switches/`.

## Follow-up 16 Nov 2026: Strata 0.2.15 is equally fast here, this NAS stays on 0.2.14

Control 0.1.61 with engine 0.1.60 `hip-rx7900`, the same engine as in 0.2.14; only the control program is new. Same run config (`konfig/strata-0.2.14/`), NAS services on, only my agent stopped.

| Median | 0.2.15 | 0.2.14 |
|---|---:|---:|
| 3 interleaved pairs, same session: decode / 63-token prompt, tokens/s | 59.2 / 118.6 | 59.1 / 118.6 |
| `strata_bench.py --long`, 3 alternating runs: decode chat / agent, tokens/s | 65.1 / 73.4 | 64.0 / 70.8 |
| same runs: prompt 4K / 16K / 32K, tokens/s | 786 / 1,395 / 1,377 | 786 / 1,392 / 1,375 |
| `standard-v1`, package: short decode / 4K / 16K prompt, tokens/s | 68.4 / 747 / 1,416 | |

**Equally fast.** The pairs are 0.1 tokens/s apart. In the three alternating runs, each engine loaded fresh and the order swapped every round, prompt reading is equal to the token, and decode lies within the scatter this test shows for one and the same release. The pairs measure short answers with less predictable text, which is why they come to 59 rather than the 66 tokens/s of long answers. `standard-v1` is complete and passes 12 of 12 sanity checks; 4K came at 747 tokens/s in this one run and at 786 in the three `strata_bench.py` runs, as with 0.2.14. My small task set (35 tasks) passes 34, 0.2.14 on the same day 35: tools 20 of 20, code 14 of 15; the one that failed is a code task that flips between runs.

Since the engine is the same and nothing gets faster, this NAS stayed on 0.2.14. As a release 0.2.15 never ran here; from 18 to 19 Nov 2026 it was the base of my own build strata-xtx (follow-up of 19 Nov). Raw data: `messen/daten/2026-11-16-v0.2.15/`. Reported to Strata as a comment in [#6056](https://github.com/Niko1221/Strata/issues/6056).

## Follow-up 15/16 Nov 2026: Strata 0.2.14 reads long prompts faster, in production since 16 Nov

Engine 0.1.60 `hip-rx7900` with control 0.1.60 against 0.2.12, identical run config (`konfig/strata-0.2.12/`), NAS services running, only my agent paused. The release moves prompt reading to Strata's own kernels on AMD and NVIDIA, and its notes carry no measurement for the RX 7900 under Linux. Here is one.

| median tok/s | 0.2.14 | 0.2.12 | 0.2.13 |
|---|---:|---:|---:|
| 3 interleaved pairs, same session: decode / 63-token prompt | 59.3 / 117.9 | 60.5 / 107.5 | |
| `standard-v1`, package: short decode / 4K / 16K prompt | 67.8 / 800 / 1,411 | 63.6 / 788 / 1,202 * | 67.7 / 799 / 1,203 * |
| `strata_bench.py --long`: 4K / 16K / 32K prompt | 789 / 1,405 / 1,390 | 781 / 1,200 / 1,217 * | 782 / 1,203 / 1,217 * |
| needles, seconds: 128K / 250K | 66-96 / 206 | 120-158 / 294 * | 99-112 / 238 * |

\* earlier sessions (8 and 9 Nov). Only the pairs ran both versions back to back.

**Decode is equal, prompt reading is faster from 16K up.** In the same-session pairs decode sits inside the noise and the short prompt is 10 % faster. Against the earlier runs, 4K is unchanged, 16K is 17 % faster and 32K 14 % faster, the first token of a 16K prompt comes after 11.6 s instead of 13.7 s, and the 250K needle is found in 206 s instead of 238 s. Needles 7/7, 8 of 8 fresh engines healthy (637-758 tok/s), my small task set 28 of 29.

One number goes the other way: in the agent test of `strata_bench.py` the decode median over all 18 requests is 63.7 tok/s, against 70.8 on 0.2.13 and 71.8 on 0.2.12 (the tool's own summary without the first turns: 70.4 against 73.7 and 73.2). That test generates only 756 tokens, single requests range from 41 to 101 tok/s on every version, and the drafter's proposals were accepted less often this time (54 % against 56 % and 59 %). The pairs, which ran both versions back to back with 900 tokens each, show no difference. So in the night to 16 Nov I ran `strata_bench.py --long` three times each on 0.2.12 and 0.2.14 in one session, fresh engine per run, order swapped each round. **It was scatter:** agent decode comes out at 72.7 against 72.5 tok/s (median of the three runs), and the first agent session after a fresh start is the slow one on both versions (about 70 tok/s against about 84 in the later ones). The same session confirms the prompt gain without the caveat of different days: 16K at 1,387 against 1,196 tok/s (+16 %), 32K at 1,380 against 1,215 (+14 %), 4K +2 %.

Two things I looked for. The release notes list driver pauses and one card reset for a Radeon R9700 under Linux; in 192 kB of engine log from this session there is no such line, and the kernel log is clean. And `standard-v1` is complete but passes 11 of 12 sanity checks instead of 12: in T2 the model returned no structured tool call and wrote that it had already called the tool. One run does not tell me whether that is the sampling at temperature 1.0 or the new version.

No Docker image run this time, the `0.2.14-rocm-gfx110x` image was not published when I measured. My large task set (114 tasks, 102 auto-graded) passes 98 on 0.2.14 against 96 on 0.2.12 (13 Nov): one code and one logic task that failed now pass, nothing that passed fails, which on this set is equal and not better. It took 1,489 s against 1,622 s, decode median 75.2 against 73.5 tok/s. **Since 16 Nov this NAS serves with 0.2.14**, with the unchanged run configs (`konfig/strata-0.2.14/`). After the switch all three models answer, make a tool call and log the gfx1100 table as enabled, and the uncensored model loads its control vector and reads a picture. 0.2.12 stays on disk as the way back. Raw data: `messen/daten/2026-11-15-v0.2.14/`, reported to Strata as [#6056](https://github.com/Niko1221/Strata/issues/6056).

## Follow-up 9 Nov 2026: Strata 0.2.13, and without the gfx1100 table the Docker image reads 16K prompts 35 % slower

Engine 0.1.59 `hip-rx7900` with control 0.1.59 against 0.2.12, identical run config (`konfig/strata-0.2.12/`), NAS services running. **0.2.13 is equal to 0.2.12 here**: same-session pairs 60.0 against 60.7 tok/s decode, `standard-v1` on the package complete with 12/12 (short decode / 4K / 16K: 67.7 / 799 / 1,203), `strata_bench.py --long` 4K / 16K / 32K at 782 / 1,203 / 1,217, needles 7/7 to 250K (238 s at 250K). My task set: 96 of 102 against 98 for 0.2.12; one code task flipped, and an answer about an invented book that first doubts and then invents a summary anyway now counts as wrong; 1,381 s against 1,430 s. This NAS stays on 0.2.12 for now.

**The unchanged Docker image `0.2.13-rocm-gfx110x` no longer uses the gfx1100 hipBLASLt table.** The engine logs that the table is in the package and off by default; the release notes name only Windows for this. On Linux it costs 14 % at 4K and 35 % at 16K prompt reading (649 and 769 instead of 756 and 1,186 tok/s with the 0.2.12 image). `-e STRATA_HIPBLASLT_TABLE=on` brings it back (766 / 1,193). If you run the image on an RX 7900, set that variable. My run config sets `STRATA_HIPBLASLT_TUNING` explicitly and is not affected. Raw data: `messen/daten/2026-11-09-v0.2.13/`, sent to Strata as [issue #5666](https://github.com/Niko1221/Strata/issues/5666).

## Follow-up 8 Nov 2026: Strata 0.2.12, now in production, and the tuned DFlash2 drafter on gfx1100

Engine 0.1.58 `hip-rx7900` with control 0.1.58 against 0.2.11, identical run config, NAS services running. **0.2.12 is equal to 0.2.11 here**: on my own task set (114 tasks, 102 auto-graded) both pass 98 and take 1,430 s; same-session pairs 59.9 against 61.2 tok/s decode, inside the noise. `standard-v1` complete with 12/12 on the package (short decode / 4K / 16K: 63.6 / 788 / 1,202) and on the unchanged Docker image (69.1 / 756 / 1,186), needles 7/7 to 250K. **Since 8 Nov this NAS serves with 0.2.12**, still with MTP.

![Tuned DFlash2 against MTP: faster per token in a fixed test, slower on real tasks](../bilder/dflash2-0.2.12-en.png)

The release ships a **tuned DFlash2 drafter**, as far as I can tell not measured on gfx1100 before. It loads cleanly (591 MiB of VRAM, no MTP layer) and in a fixed 900-token test it decodes 10-15 % faster than MTP at confidence 0.7 (92.6 against 83.0 tok/s on my quiet card profile, 90.5 against 79.0 at stock clocks), although German prose is slower and only code gains. On the real task set, with natural answer length, it loses: decode per token is the same (+1 %), but only 51 of 114 answers are identical to MTP at temperature 0, the changed ones are longer (+28 % tokens), wall time is +16 %, and two multi-step price calculations go wrong (96 against 98). Halving the CPU pool workers changed nothing. DFlash2 stays off on this card. Run configs (production and the DFlash2 test): `konfig/strata-0.2.12/`. Raw data: `messen/daten/2026-11-08-v0.2.12/`, sent to Strata as [issue #5615](https://github.com/Niko1221/Strata/issues/5615).

## Follow-up 5 Nov 2026: Strata 0.2.11, now in production

Engine 0.1.57 `hip-rx7900` with control 0.1.57, against the 0.2.10 packages (0.1.56) with the identical run config, only engine and control swapped. The 0.2.11 release notes say this package had not been run with a model by the project; on this card it loads, serves and passes everything below. Unlike the 0.2.8 follow-up, the NAS services were running; only my agent was paused.

| median tok/s | 0.2.11 | 0.2.10 |
|---|---:|---:|
| 3 interleaved pairs, same session: decode / 63-token prompt | 60.9 / 118.1 | 59.8 / 109.0 |
| `standard-v1`, package: short decode / 4K / 16K prompt | 67.0 / 797 / 1,192 | 65.6 / 797 / 1,204 * |
| `standard-v1`, unchanged Docker image: short decode / 4K / 16K prompt | 65.0 / 758 / 1,182 | |
| `strata_bench.py --long`: 4K / 16K / 32K prompt | 781 / 1,212 / 1,226 | |

\* nightly 0.2.10 run of 3 Nov. Decode is equal; the short-prompt difference sits inside overlapping ranges. `standard-v1` complete with 12/12 on both tracks, our task set 29 of 29, needles 6/6 at 32K and 128K and 1/1 at 250K (239 s for 251,626 tokens), 8 of 8 fresh engines healthy (the first one, right after unpacking, read at 457 tok/s, the other seven at 670-750). The 128K and 250K needles were about 15 % faster than in the 0.2.10 night run, but no faster than on the quiet machine of 31 Oct, so I do not credit the release with it. Card power while writing: 208 W median. **Since 5 Nov this NAS serves with 0.2.11**, after 0.2.9 (fix for silently wrong long prompts when the engine stack landed in pinned expert memory, #3431) and 0.2.10 in between. Run configs unchanged (`konfig/strata-0.2.11/`). Raw data: `messen/daten/2026-11-05-v0.2.11/`, sent to Strata as [issue #5321](https://github.com/Niko1221/Strata/issues/5321).

## Follow-up 31 Oct 2026: Strata 0.2.8, now in production, measured on a quiet machine

Engine 0.1.54 `hip-rx7900` with control 0.1.54, against the 0.2.3.1 packages with the identical run config, only engine and control swapped. For this session I stopped every NAS service that was not needed (photo library, media server, agent, search, mail bridge, file sync), so the dates are not strictly comparable; the pairs are.

| median tok/s | 0.2.8 | 0.2.3.1 |
|---|---:|---:|
| 3 interleaved pairs, same session: decode / 63-token prompt | 61.4 / 111.2 | 61.6 / 121.2 |
| `strata_bench.py --long`: chat / agent decode | 68.3 / 75.6 | 67.3 / 78.3 * |
| 4K / 16K / 32K prompt | 785 / 1,212 / 1,199 | 791 / 1,218 / 1,244 * |
| `standard-v1`, package / unchanged Docker image: 4K / 16K prompt | 791 / 1,201 and 740 / 1,222 | 800 / 1,203 and 749 / 1,220 * |

\* 0.2.3.1 run of 23 Oct, NAS services running. Decode is equal; prompt reading from 4K up is equal. Only the short 63-token prompt read about 8 % slower on 0.2.8 in the pairs, with overlapping ranges, where a request's fixed cost dominates. `standard-v1` complete with 12/12 on both tracks, our task set 29 of 29, needles 6/6 at 32K and 128K and 3/3 at 250K (223-237 s for 251,626 tokens), 8 of 8 fresh engines normal. **Since 31 Oct this NAS serves with 0.2.8.** The run configs are unchanged (`konfig/strata-0.2.8/`, with the llama-swap macro). Script: `messen/t028.py`. Raw data: `messen/daten/2026-10-31-v0.2.8/`, the same data went to Strata as [PR #4851](https://github.com/Niko1221/Strata/pull/4851).

What else changed for this card:

- **The unchanged Docker image leaves 854 MiB of VRAM free after loading** (0.2.3: 594 MiB) and gave no low-VRAM warning during the run.
- **0.2.8 recovers slightly malformed tool calls by default** (`"tool_call_recovery": false` turns it off). In my small check, 10 agent tasks per version with four declared tools, every answer on both versions was already a well-formed tool call, so the check did not exercise the new path.
- **The quiet machine shows in the long prompts:** the first 128K prompt took 98-111 s, against 129-149 s in a nightly run with all services up.

## Follow-up 23 Oct 2026: Strata 0.2.3.1, now in production, and four releases side by side

The 0.2.3 notes list RX 7000 as built but not run on real hardware. Here it ran: engine 0.1.48 `hip-rx7900` with control 0.1.48.1, against the 0.2.2 packages with the identical run config, only engine and control swapped.

| median tok/s | 0.2.3.1 | 0.2.2 |
|---|---:|---:|
| 3 interleaved pairs: decode / 63-token prompt | 62.5 / 111.7 | 61.6 / 112.3 |
| `strata_bench.py --long`: chat / agent decode | 67.3 / 78.3 | 66.0 / 72.5 * |
| 4K / 16K / 32K prompt | 791 / 1,218 / 1,244 | 736 / 1,211 / 1,222 * |

\* 0.2.2 run of 21 Oct, before `--kv-resident 32768` and the 9 GiB conversation cache. Prompt reading at 4K is about 7 % faster in every test, decode is equal within the noise. Needles 6/6 at 32K and 128K and 3/3 at 250K, `standard-v1` complete with 12/12, our task set 29 of 29, 8 of 8 fresh engines normal. **Since the evening of 23 Oct this NAS serves with 0.2.3.1.** The models are called `faber` (was `arbeit`) and `velox` (was `schnell`) here now; configs and the llama-swap macro with the old names as aliases are in `konfig/strata-0.2.3.1/`. Script: `messen/t0231.py`. Raw data: `messen/daten/2026-10-23-v0.2.3.1/`.

![Strata releases on the same card](../bilder/versionen-en.png)

From 0.2.0-beta to 0.2.3.1 nothing got slower on this card. Decode rose from 61 to 67 tok/s, mostly with 0.2.1's worker plan for hybrid CPUs (#3262); prompt reading at 16K and 32K was already at its ceiling.

**The first 128K prompt of the 0.2.3.1 run took 217 s, where every earlier release needed about 108 s.** A separate A/B (`messen/t128.py`) settled it: a fresh engine each time, the identical run config, alternating, twice each. 0.2.3.1 read the first 128K prompt in 110.5 and 110.8 s, 0.2.2 in 111.1 and 111.6 s, the needle was found every time. So no regression; the 217 s was a one-off in a long test run, most likely the conversation cache and RAM filled by the tests before it.

## Follow-up 21 Oct 2026, evening: Strata 0.2.2, also in production

0.2.2 (engine 0.1.47 `hip-rx7900`, control 0.1.47) brings no speed change for this combination, but more robustness: tool calls with a mistyped opener are read as calls, a NaN in a long prompt no longer fails the request, a rare hang of the first verify window on HIP is fixed. Measured against the 0.2.1 packages with the same run config, only engine and control swapped:

| median tok/s | 0.2.2 | 0.2.1 |
|---|---:|---:|
| 3 interleaved pairs: decode / 63-token prompt | 62.1 / 93.6 | 60.5 / 93.9 |
| `strata_bench.py --long`: chat / agent decode | 66.0 / 72.5 | 65.9 / 74.6 |
| 4K / 16K / 32K prompt | 736 / 1,211 / 1,222 | 742 / 1,204 / 1,210 |

Needles 6/6 up to 128K, 8 of 8 fresh engines normal, our task set 28 of 29 (the one miss is a false alarm of the check: the phishing mail was written, with a note in front). **`strata bench run` from the release package is complete now**, because the control archive carries a `COMMIT` file. The `0.2.2-rocm-gfx110x` Docker image runs too, with the same slow defaults as 0.2.1 (700 MiB reserve, no hipBLASLt table, 16K at 781 tok/s), so the advice above still holds. **Since the evening of 21 Oct this NAS serves with 0.2.2**; the configs are unchanged, only the macro mounts the new packages (`konfig/strata-0.2.2/`). Script: `messen/t022.py`. Raw data: `messen/daten/2026-10-21-v0.2.2/`. Reported in #3263 and PR #2904.

## Follow-up 21 Oct 2026: Strata 0.2.1, now in production here

**The hybrid-CPU fix from Strata issue #3262 works.** 0.2.1 counts the two LP-E cores (`cpu_lowpower`) as efficiency cores. Without `--pool-workers` it plans 10 workers on CPUs 1–10 and leaves CPUs 14/15 free, and setup inside the Docker image writes the same 10. Measured in 3 interleaved pairs, a fresh engine per run:

| | decode tok/s | 63-token prompt tok/s |
|---|---:|---:|
| 0.1.44.1, `--pool-workers 9` (two of them on the LP-E cores) | 63.3 | 66.1 |
| 0.2.1, `--pool-workers 9` (CPUs 1–9) | 61.5 | 88.0 |
| **0.2.1 default, 10 workers** | **61.1** | **97.6** |

Everything else stays as before: `strata_bench.py --long` 65.9 tok/s chat decode, 742 / 1,204 / 1,210 tok/s at 4K / 16K / 32K, needles 6/6 up to 128K, our task set 28 of 29, 8 of 8 fresh engines normal. Both packaging notes from #3263 are fixed in 0.1.46. **Since 21 Oct this NAS runs the prebuilt release packages** (engine 0.1.46 `hip-rx7900`, control 0.1.46.2) without `--pool-workers`; configs and the llama-swap macro are in `konfig/strata-0.2.1/`.

**The Docker image `ghcr.io/niko1221/strata:0.2.1-rocm-gfx110x` runs on the XTX.** The release notes listed it as built but not run on a card. Its unchanged `strata bench run --suite standard-v1 --track default` is complete with 12/12 sanity checks. Its own choices read long prompts more slowly than our config, though: 3 slots, GPU picture reader, 128K, 700 MiB reserve, and no hipBLASLt table give 772 tok/s at 16K. **The gfx1100 hipBLASLt table that ships in the package but is opt-in in 0.2.1 is worth +23 % at 4K and +60 % at 16K** (`STRATA_HIPBLASLT_TABLE=on` → 1,238 tok/s). If you use the image, set it.

| `standard-v1`, medians of 3, tok/s | short prompt / decode | 4K prompt / decode | 16K prompt / decode |
|---|---:|---:|---:|
| Docker image, defaults | 43.3 / 58.9 | 605.4 / 55.9 | 772.0 / 55.0 |
| + `PARALLEL=1` | 57.8 / 63.7 | 623.9 / 59.3 | 773.8 / 58.7 |
| + `PARALLEL=1 STRATA_HIPBLASLT_TABLE=on` | 60.4 / 65.8 | 768.3 / 62.4 | 1,238.5 / 69.3 |
| release packages with `konfig/strata-0.2.1/arbeit.json` | 51.7 / 69.0 | 743.9 / 63.5 | 1,236.7 / 62.5 |

Reported to Strata in #3262, #3263 and PR #2904, together with the results. Script: `messen/t021.py`. Raw data: `messen/daten/2026-10-21/`.

## Follow-up 19 Oct 2026: Strata 0.2.0-beta, pictures, and three checks for the Strata team

**0.2.0-beta's prebuilt RX 7000 engine runs on this card.** The release notes say the `hip-rx7900` package was compiled but never ran on a real RX 7000. Here it ran on the XTX with the same weights, packs and settings as `arbeit`: `strata_bench.py --long` gave 61.3 tok/s chat decode, 741 / 1,207 / 1,223 tok/s prompt at 4K / 16K / 32K and a 68.6 % agent cache hit, the same as 0.1.44.1. Recall was 9/9 up to 250K, and our task set passed 27 of 29. Production stays on 0.1.44.1, because the new version brings nothing measurable here.

| | 0.1.44.1 (17 Oct) | 0.2.0-beta `hip-rx7900` |
|---|---:|---:|
| chat decode (`strata_bench --long`) | 63.7 | 61.3 tok/s |
| 4K / 16K / 32K prompt | 741 / 1,195 / 1,224 | 741 / 1,207 / 1,223 tok/s |
| needles 32K / 128K / 250K | 9/9 | 9/9 |
| 0.2.0's new default worker count (15 here) | – | 39.8 / 41.2 tok/s instead of 59.7 / 64.0 with `--pool-workers 9` |

**Keep `--pool-workers` on a hybrid CPU.** 0.2.0 plans one worker per physical core but the host's, which means 15 on the 255H, and that was a third slower than 9. Strata also counts the two LP-E cores (Linux `cpu_lowpower`, no L3) as P-cores and puts workers on them early. Limiting the container to CPUs 0-13 made short prompts about 40 % faster (66 → 94 tok/s for a 63-token prompt) and left decode unchanged.

**Pictures straight into the 125B model.** Flash-Next has its own picture reader (mmproj, 907 MB). On the CPU (`--vision cpu`) it costs no VRAM and about 1 GiB of RAM, and it read all test pictures correctly in 1.2–5 s each. Our 0.1.44.1 engine can do this already once `tools/vision` is built (`-DSTRATA_VISION_CUDA=OFF`). 0.2.0 makes the GPU reader the default on 24 GB cards. On the XTX it costs 776 expert slots (1.28 GiB), and a large picture takes 3.5 s instead of 5.6 s. If you update, set `--vision cpu` explicitly unless you want that trade.

**Strata issue #3177** (MTP verify timeout on a single 7900 XTX at ~54K tokens) does not reproduce here: 6 of 6 agent requests of 55,019 tokens with 2,500 tokens of output each finished, on 0.1.45 and 0.1.44.1, with and without the MTP head.

**Fresh engines.** The 0.2.0 notes report that about half of the fresh engines with MTP on an R9700 read prompts 10–23 % slower. Here: 1 of 24 fresh 0.2.0 engines read both 4K prompts about 38 % slower (420 instead of about 675 tok/s), 0 of 24 with 0.1.44.1. The slow engine's start-up lines were the same as the others'. So it happens on gfx1100 too, but rarely.

Scripts: `messen/visiontest.py`, `messen/r3177.py`, `messen/folgetests.py`, `messen/t020.py`. Raw data: `messen/daten/2026-10-19/`.

## Strata 0.1.44.1 vs 0.1.45 (17 Oct 2026)

No measurable difference for Flash-Next on gfx1100; all values within noise:

| Variant | long T/s | 8k read T/s | 32k read s | Agent s |
|---|---|---|---|---|
| 0.1.44.1 | 65.5 | 1,175 | 26.0 | 52.6 |
| 0.1.45 | 63.5 | 1,151 | 26.3 | 53.7 |
| 0.1.45 `--pool-affinity p-cores` | 61.0 | 1,134 | 27.2 | 48.1 |
| 0.1.45 `--pool-affinity measure` | 62.5 | 1,111 | 26.7 | 49.5 |
| 0.1.45 `STRATA_CPU_IQ_ALL_EXACT1=1` | 61.4 | 1,143 | 26.8 | 49.8 |

Long prompt (103,341 tokens, fresh): 87.7 s · 88.1 s · with `STRATA_SCORES_THREAD=1` 85.3 s. Greedy answers
(temperature 0) are **not** byte-identical between the versions, but equivalent in content. `STRATA_HIP_WMMA` is
gfx12 only.
