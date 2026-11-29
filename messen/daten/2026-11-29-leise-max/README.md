# Quiet against max on the RX 7900 XTX (29 Nov 2026)

The card normally runs with its core clock capped at 2,800 MHz and the voltage lowered by 100 mV ("quiet"). "max" is the driver default, about 3,050 MHz. Strata 0.2.23 (`0.2.23-xtx3`), model with control vector, NAS otherwise idle.

- `reading-quiet-vs-max.jsonl`: fresh prompts of about 32K and 128K tokens, then 256 new tokens, three rounds alternating quiet and max, plus one warm-up (`warm_up`, not counted). Times from the engine's `timings`, card power from sysfs averaged over the request. One slow quiet run at 32K (2,825 tokens/s, below 90 % of the median of the others) was repeated (`repeat: true`); both values are kept.
- `listening-test.json`: the model writing continuously, one minute per mode: card power (mean after the first 10 s), fan speed, most frequent core clock, junction temperature. The first run alternated quiet and max; it was stopped after one minute each, then max ran alone. No wall power in this test. The reported clock can sit slightly above the cap (2,852 MHz in quiet mode); I have not examined why.

| Median | quiet | max |
|---|---:|---:|
| reading 32K, tokens/s | 3,102 (n=4) | 3,054 (n=3) |
| reading 128K, tokens/s | 3,598 | 3,586 |
| decode after 32K, tokens/s | 61.5 | 62.4 |
| decode after 128K, tokens/s | 65.7 | 65.5 |
| card while reading 128K | 299 W | 303 W |
| card while writing (listening test) | 215 W | 254 to 259 W |
| fan while writing | 753 rpm | 715 to 954 rpm |
| junction while writing | 71 °C | 76 to 78 °C |

The single 32K runs scatter by more than 5 % in both modes, so neither difference is measurable. Heard from a normal distance, the card is barely audible in both settings. It stays on quiet.
