> Historical baseline from the first build. The new road uses physical collection and adaptive questions. Travel times and retry rates need new measurements.

# First-session economy

The simulation ran 1,000 sessions per player type using the same multipliers, prices, HP and Win tables as the game. Times are medians from the start of the tutorial, excluding the skippable intro. These are estimates.

| Player | Clicks/s | Seconds per answer | Correct | Navigation and decisions per approach | First board | First skin | First egg | First Rebirth |
|---|---:|---:|---:|---:|---:|---:|---:|---:|
| Casual | 1.3 | 2.65 | 85% | 20s | 47s | 3m 34s | 6m 31s | 29m 59s |
| Average | 2.5 | 2.00 | 92% | 16s | 32s | 1m 55s | 3m 56s | 16m 13s |
| Active | 5 | 1.35 | 97% | 10s | 19s | 1m 13s | 2m 12s | 8m 25s |

Players study to 5 IQ, then add 10 IQ per subsequent trip. They attempt another board when expected solution time fits 13 seconds. Each run ends at timeout, a planned purchase or an expected difficulty wall. The model adds time for decisions and banking, varies each answer time by ±20%, applies 0.86s for mistakes, buys School Nerd then one random School pet, equips both and studies until Rebirth. Daily rewards, quests and extra shopping are excluded. Timing of the very first click requires observation in Studio.

The 10-Win School Egg gave an average-player median of 188 seconds. At 16 Wins the median rose to 236 seconds. The average skin and egg each land a few seconds early. Active players advance faster throughout. Casual players face a long study stretch before Rebirth. Check whether they buy additional upgrades in playtests before changing the 1,000 IQ requirement. A typical 40% pet with School Nerd gives 0.525 IQ per click. The study-only route from zero then takes 1,905 clicks.

Three top pets give ×76. With the best uniform, 15 Rebirths and Cosmic Knowledge the total is 1,459,200 IQ per click. Normal Board 15 has 40,000 HP. The normal road remains available for fast runs. After graduation, Honors locks an HP factor of max(2, floor(peak IQ / 10,000)) at selection and pays up to ×8 Wins. It resets at collection or Rebirth. This gives roughly four hits at peak IQ on the final exam when peak is high. The first boards will still go quickly.

Additional defaults include a 120-pet inventory, three equipped slots, a 15-Rebirth ceiling, and 80 billion IQ cap. Rebirths 11–15 double the previous threshold through 32 billion. Late progression needs playtesting, particularly the gap between Supercomputer and Quantum Brain. Correct damage always equals current IQ. Daily login progress cycles without a missed-day reset.
