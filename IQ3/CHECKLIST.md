# Development and release checklist

**Phase 7 is open.** This is a candidate for Studio playtesting. The Linux build environment had no Roblox Studio or live Roblox server. Engine behavior, device UX, visual polish and production persistence remain unverified.

## Implemented

- [x] Foundation and first lap with a school campus, spawn, contextual HUD, server training, independent board sessions, deadline, retry, continue, collection and return.
- [x] Fifteen normal boards, optional Honors runs, ten skins, three eggs, fifteen pets, favorite locks, deletion confirmation, additive pet bonuses, fifteen Rebirths and eight targets.
- [x] Procedural campus and local intro, avatar clone, skip and replay, tutorial, studying, board impacts, pet and Rebirth effects, adjustable sound and display settings.
- [x] Daily calendar, five daily quests, achievements, automatic titles, current-server leaderboards and a small mixed-subject numeric question bank alongside math.
- [x] Rojo build, Luau compilation, Lune binary reload, spawn coordinate and board checks, exact embedded script comparisons, gameplay tests and balance simulations.

## Acceptance evidence

| Tests | Executed here | Required in Studio |
|---|---|---|
| 1–3 | Defaults, 20 plaza clicks or 10 beginner mat clicks, exactly 5 IQ and four correct hits | Play first lap with keyboard, mouse and touch |
| 4–5 | Wrong answer gives zero damage, no timer restart, timeout at deadline | Check visible answer reveal and countdown with simulated lag |
| 6–7, 16 | First three awards sum to 6, repeated collection and final-board settlement tested | Step on the pad and rejoin after settlement |
| 8–11 | Skin, pet toggle, deletion lock, Rebirth, pending settlement and zone restrictions | Check preview fit, follower positions, hatching odds UI and every unlock |
| 12 | Ten isolated engine states with three pets each completed all boards | Start Server with ten clients, play the same board independently and watch frame times |
| 13 | Mock UpdateAsync with JSON reload, concurrent lease denial, expiry, stale writer, outage and schema checks | Use sandbox store, leave with pending Wins, rejoin, confirm settings, gear, badges, tutorial and balance |
| 14 | Source review only | Skip during each shot, die mid-scene, replay and verify camera, avatar, input and other clients |
| 15 | Solo rules through first Win and return to study | Complete solo loop in Studio and a private published server |
| 17 | 25,000 uniqueness and history checks plus 35,000 independently solved prompts and 4,200 mixed draws | Check legibility, localization and practical answer time |
| 18 | Responsive sizing implemented | Test small phones, tablets, portrait, landscape and console navigation |

## Release gates and remaining work

- [ ] Inspect Output on a clean Play session. Verify built-in audio availability, camera framing, exam paper orientation, motor poses, attachment cleanup, UI focus and intro skip with R6, R15 and scaled avatars.
- [ ] Test all storefront pages, favorites, full inventory, successful and restricted policy responses, quest rollover at UTC midnight, seven reward days, title changes and all five server scoreboards.
- [ ] Check simultaneous final answers and timeout boundaries under latency. Confirm another player's board, tutorial and camera remain unchanged. Check reconnect after a server crash and save budget exhaustion in a private test universe.
- [ ] Use MicroProfiler and Device Emulator with 30 visible companions. Check gamepad navigation, tap target sizes, mobile movement controls and readable board signs. Tune to measured frame times. No FPS claim is made.
- [ ] Review onboarding with real players. Add content if the school subjects beyond arithmetic need full curricula. There are eight additional subject pools with text options. Exhausted pools fall back to math. Scoreboards rank active players in this server. There is no global ranking service.
- [ ] Configure maximum player count, audience, devices and content disclosures. Review current regional random-item policies. Publish only after a private playtest.

Known limitations include possible clipping on custom avatars, unmeasured mobile and controller behavior, crash rollback between saves, and simplified procedural audio and animation. There are no known failing automated checks. The original brief's full production acceptance remains open.
