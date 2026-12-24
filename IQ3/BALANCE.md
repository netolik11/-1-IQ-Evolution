> Manual study simulation updated for IQ levels. Automatic study, travel and retries need live measurement.

# First-session economy

The simulation ran 1,000 sessions per player type using the same multipliers, prices, HP and Win tables as the game. Times are medians from the start of the tutorial, excluding the skippable intro. These are estimates.

| Player | Clicks/s | Seconds per answer | Correct | Navigation and decisions per approach | First board | First skin | First egg | First Rebirth |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Casual | 1.3 | 2.65 | 85% | 20s | 47s | 3m 34s | 6m 31s | 9m 59s |
| Average | 2.5 | 2.00 | 92% | 16s | 32s | 1m 55s | 3m 56s | 5m 50s |
| Active | 5 | 1.35 | 97% | 10s | 19s | 1m 13s | 2m 12s | 3m 13s |

Players study to 5 IQ, then add 10 IQ per subsequent trip. They attempt another board when expected solution time fits 13 seconds. Each run ends at timeout, a planned purchase or an expected difficulty wall. The model adds time for decisions and banking, varies each answer time by ±20%, applies 0.86s for mistakes, buys School Nerd then one random School pet, equips both and studies until Rebirth. Daily rewards, quests and extra shopping are excluded. Timing of the very first click requires observation in Studio.

The first rebirth requires level 5, reached at 180 IQ. The five steps cost 5, 25, 25, 50 and 75 IQ each. Levels 6–10 add 25 IQ per step. From level 11, each base cost is 200 × 1.1^(level − 10), rounded to the nearest integer. Multiply that base cost by the rebirth income multiplier plus 0.5 after the first rebirth. Pets, zones and outfits affect income only.

The best outfit, three top pets, both pass pets, 15 rebirths and the Computer yield 4,761,600 IQ per click. Normal Board 15 has 40,000 HP. The normal road remains available for fast runs. After graduation, Honors locks an HP factor of max(2, floor(peak IQ / 10,000)) at selection and pays up to ×8 Wins. It resets at collection or Rebirth. This gives roughly four hits at peak IQ on the final exam when peak is high. The first boards will still go quickly.

Additional defaults include a shared 240-pet inventory, three equipped slots, a 15-Rebirth ceiling, and 80 billion IQ cap. Rebirths reset IQ and level. Targets advance by 10 levels each time. The second requires level 15 (5,682.5 IQ) and the last requires level 145 (13,205,846,054 IQ). Correct damage always equals current IQ. Daily login progress cycles without a missed-day reset.
