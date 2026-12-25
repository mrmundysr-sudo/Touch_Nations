# Touch Nations development wiki
- [Authoritative brief and scope](DESIGN_AND_BUILD_BRIEF.md)
- [Player rules](GAME_RULES.md)
- [Implementation status and known limitations](IMPLEMENTATION_STATUS.md)
- [Build instructions](BUILD_ANDROID.md)
- [Playtest report](PLAYTEST_REPORT.md)
- [Art and dependency provenance](ASSET_LICENSES.md)
- Architecture: data JSON board/cards/goals/headlines/countries, scripts/core/game.gd deterministic dispatcher and simulation; store.gd versioned persistence; scripts/ui/main.gd UI; circuit.gd original vector art; tests/ deterministic model/AI/GUI checks.
- Decision: independent original fictional development circuit; no copied reference artwork, no online dependency, no real-country advantage.
- Bug fixed: JSON floats on reload caused integer auction participant erase to fail. All persisted game numbers normalized to integers on restoration; seed and RNG state remain decimal strings for exactness.
- Future: test on S26 Ultra, polish motion and flag art further after real-device feedback. Multiplayer, payments, military combat and cloud saves intentionally out of scope.

- 0.1.1 polish: enlarged ring, recognizable flag pawns, station inspector, separate Market panel, pinned personal resource tray, animated dice and progressive pawn movement. See [screenshots](screenshots/polish-board.png) and [polish tests](../tests/polish.gd).

- 0.1.2 illustrated tabletop: full radial deed cards, original SVG project art, owner rims, brass upgrade markers, freeze lock, nonoverlapping country pawns and explicit bid affordability. [Board preview](screenshots/tabletop-owned-wide.png), [auction accessibility](screenshots/tabletop-auction130-wide.png), [test](../tests/tabletop.gd).

- Illustrated deed preview (not an APK release): 36 rectangular tiles in a folded, numbered World Circuit; 18 original full-width landscape scenes replace the tiny project icons. Small globe in the center divider, sector headers, owner-colored rims, three upgrade markers, frozen indicator, flag pawns, entire tile tap targets. Movement follows the same numbered path and the rules/state are untouched. [Live round 6](screenshots/plates-live-wide.png) and [tap Foundry Reach](screenshots/plates-live-details-wide.png) are actual Godot captures from a match advanced by 161 legal actions, not mockups. Verified all 36 hit targets, affordability, personal resources and flag stacking at 1280x720 and 1600x720 (38 checks); 20 prior polish checks, 117 rules checks and full UI-dispatched match (13 checks, 338 actions) pass. Physical Samsung testing remains; APK export held until visual review.

- 0.1.3 route clarity: each of 36 deeds has a directed brass link, including separate west return and center-turn lanes. Once the dice settle, the matching connectors brighten, HERE follows the actual moving player, FROM marks the origin and LAND identifies the destination; after arrival only HERE remains. Flag pawns trace the same links, including wraparound and backward events. No game rules changed. [Actual roll 34→04](screenshots/route-moving-wide.png) and [resting board](screenshots/route-ready.png). 28 route checks across 1280×720 and 1600×720, 38 tabletop checks, 20 polish checks, 13 UI checks (338 legal actions), and 117 rule checks passed. Physical Samsung playtest pending. Test APK signed with existing key and app ID; all 18 illustrated plates packaged.

- 0.1.4 ownership flag correction: prior project tiles rendered only owner-colored rims; gateways already displayed flags. Now every owned project and gateway shows its owner's distinct permanent country flag in the header or upper artwork corner on narrower layouts. Flags are independent of the moving pawn, auction leader, upgrades and frozen state. A real USA auction win at 20C, departure, save/reload, direct purchase and accepted trade passed 30 ownership UI checks (both landscape layouts, including 130% text). All 216 prior route, tabletop, polish, complete UI-match and rule checks passed. No rule or save format changes. [Auction win](screenshots/owner-auction-win-wide.png), [Multiple country flags](screenshots/owner-all-countries.png).
