# The dock disturbances and their two weekly clocks

**English** · [Deutsch](dock.de.md) · [← README](../README.md)

What you need to know about the dock is in the [README](../README.md#dock-and-link-what-you-need-to-know). This page is the investigation behind the dropout bullet there.

## Follow-up 29 Nov 2026: after the move, errors on touch

At the end of November the NAS moved from the server room to my study (reboot at the new place on 28 Nov, 22:29:49). The sysfs counters count from boot. Since then only the root port to the dock (`0000:00:06.0`, 16 GT/s x4) has reported corrected errors; the card itself and all other ports stayed at zero, fatal and non-fatal at zero everywhere, no dropout:

| Time | Counter | Errors | What was happening |
|---|---|---|---|
| 28 Nov, 22:39:50 | 0 → 1 | RxErr | I was re-plugging the NAS's network cable |
| 29 Nov, 00:56:05 | 1 → 2 | RxErr | I may have touched the cable between NAS and dock |
| 29 Nov, 01:06:29 | 2 → 5 | three, reported together | I was at the cabinet |
| 29 Nov, 01:21:28 | 5 → 7 | two | I was placing a temperature sensor in the cabinet below the NAS |
| 29 Nov, 13:38:58 | 7 → 8 | RxErr | I touched the NAS by chance and felt a discharge |

In total RxErr 8, three of them with BadTLP (in bursts 3 and 4). Between 01:21 and 13:38, a good twelve hours with several measurement series on the card, no error was added. Room air was at 33 to 36 % relative humidity, 20 % in the cabinet.

**What is shown and what is not:** the attribution is by time. The fifth time I touched the NAS by chance, felt a discharge, and the error message came in the same moment; for the others it is only shown that I was at the device, the cable or the cabinet at that moment. Movement at the plugs of the dock cable or a path via the power side are not ruled out. A deliberate touch test is still to do. Times 1 to 4 come from readings during the night, because the kernel journal no longer reaches back that far; data: [`messen/daten/2026-11-29-dock-aer/`](../messen/daten/2026-11-29-dock-aer/).

## Follow-up 21 Oct 2026: the disturbances follow two weekly clocks

Logged with second resolution since 15 Oct (`messen/dock-mitschnitt.sh`, read-only: kernel messages, link changes, AER counters of the dock port, the NVMe port and the 10 GbE port, link state and power of the card). Going back through the kernel log, the events fall into two series:

| series | events | step per week | reading |
|---|---|---|---|
| Sunday | 13 Sep 17:14:33 · 20 Sep :36 · 27 Sep :39 · 4 Oct :43 · 18 Oct :49.8 | +3.3 s (about 5.5 ppm) | a free-running clock, like a quartz without time sync |
| Wednesday | 23 Sep 17:40:00 · 30 Sep 18:01:10 · 7 Oct 18:22:22 · 14 Oct 18:43:32 · **21 Oct 19:04:41** | +21 min 9-12 s | a fixed interval of 7 days 21 min 10 s: **the UPS's weekly battery self-test** (see below) |

**The Wednesday prediction hit within 2 s.** Predicted 19:04:43, measured: the 10 GbE NIC lost its link at 19:04:41.3 for 5.1 s, and 1.5 s later the dock port logged a corrected receiver error (`RxErr`). The OCuLink link stayed at 16 GT/s x4, no model was loaded, the card idled at 17 W. On 14 Oct the 10 GbE link dropped on schedule while the card was not even on the bus, so the source sits outside the NAS. Both the copper network cable and the OCuLink cable pick it up; the dock is one victim, not the cause. The router's event log shows nothing at these times. Excerpt: `messen/daten/dock-2026-10-21/`.

**Update, same night: the Wednesday series is the UPS testing its battery.** The NAS and the dock are the only loads on an Eaton Ellipse PRO 1200, read via NUT once a minute. In six weeks its battery charge left 100 % exactly six times, each time in the minute right after a Wednesday event (16 Sep 17:18:58, 23 Sep 17:40:12, 30 Sep 18:01:49, 7 Oct 18:22:49, 14 Oct 18:44:14, 21 Oct 19:05:29): 100 → 99 %, runtime 3,814 → 3,775 s, back to 100 % about 20 minutes later. Three of these samples even caught the runtime estimate on battery (1,037 s and 2,812 s instead of 3,814 s). The datasheet lists an automatic battery test once a week; the extra 21 minutes per week are the UPS's own timer. So the NAS is not disturbed from outside on Wednesdays, its own UPS switches it to battery for a few seconds, and that switch is what the copper network link and the OCuLink link pick up (5 of 6 tests; on 16 Sep nothing was logged). The status read once a minute stays `OL`, which is why this was missed at first. NUT on this model offers no command to start or schedule the test. The Sunday series shows no such trace and remains open.

Next: on 25 Oct (end of daylight saving time) the Sunday series tells whether its device switches to winter time (17:14:53) or not (16:14:53); on 28 Oct the Wednesday series is due at 18:25:51 CET if it really is a fixed interval. If you see repeated `RxErr` on an OCuLink port, log with second resolution and look for a weekly pattern before you replace cables or the dock.

## How often it really happens (9 Sep to 15 Nov 2026)

From the kernel messages of the dock port over 67 days, counting events more than ten minutes apart as separate:

| Cause | Disturbances | Card dropped off the bus |
|---|---:|---:|
| Sunday series, same time every week, cause open | 7 | 0 |
| Wednesday series, the UPS's weekly battery test | 5 | 0 |
| caused by me: UPS plug pulled, devices plugged in or switched on the same UPS | 7 | 1 |
| no known cause | 4 | 3 |
| **total** | **23** | **4, on 3 days** |

Most disturbances are one corrected receiver error and nothing else. The card dropped off the bus on three days: twice it was back electrically after about 20 s, on 8 Oct it stayed unusable until the next reboot. **In these ten weeks no dropout rebooted the NAS**; every recorded kernel crash came from my own tests, in which I removed the card in software with a model loaded. What I take from it: nothing that switches belongs on the UPS that feeds the NAS and the dock. The attribution "caused by me" comes from my notes of those days, not from the log. Data: `messen/daten/dock-2026-11-15/vorfaelle.json`.
