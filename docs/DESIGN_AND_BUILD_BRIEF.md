# Touch Nations — New Dawn
## Authoritative game design and DotDot APK build contract
Version 1.0 • 24 December 2026 • Mundy Morning Studios
Repository: mrmundysr-sudo/Touch_Nations
Product title: Touch Nations. Subtitle: New Dawn. Tagline: “One world. A new beginning. Your nation's moment.”

## 1. Assignment and delivery
Build a complete, offline, original Android board game from this document. The requested deliverable is an installable, tested APK, source, reproducible build, and accurate implementation notes. This document is the creative and implementation handoff, not a claim that an APK already exists. Work autonomously through implementation, testing, packaging and delivery; do not stop at a prototype, mockup, scaffold or design proposal. A one-pass assignment means completing the whole workflow in this assignment, with internal test/fix iterations; it is not permission to skip verification or promise a defect-free first build.

Read repository instructions first. Preserve any work added after this document. Prefer Godot 4 stable, GDScript, 2D Control UI and a pure rules layer; if a working project later exists, preserve its stack unless a blocking reason requires change. Choose and record actual compatible engine/export-template/JDK/Android SDK versions during implementation. Do not silently use unverified version numbers from this document. Target Android arm64, including Matthew's Samsung S26 Ultra. Package ID com.mundymorningstudios.touchnations. Version 0.1.0, initial versionCode 1. No login, server, ads, payment, online AI or internet dependency. No invasive permissions; game requires none.

Priority: an enjoyable complete game with readable art and reliable state. All mechanics below are release scope. Online multiplayer, campaign maps, military combat, voice acting, purchases and cloud saves are future scope; do not show dead buttons for them. Do not ask Matthew to resolve routine implementation choices. Resolve minor presentation details yourself and document decisions. Report genuine environmental blockers honestly.

Deliver APK directly, not only inside a ZIP. Deliver source and docs in this repo. Use GitHub Actions artifacts as a fallback when release publishing is unavailable; do not invent a public download URL. Publishing a test release is within this build brief when permitted by repository instructions and available authorization. Never claim tested on physical hardware when only an emulator was used.

## 2. Creative foundation
Familiar rhythm: roll dice, travel a loop, acquire projects, collect access fees, complete portfolios, improve projects, negotiate and react to events. Original identity: a circular world congress board with 36 linked stations, resource production, three branches of research, public development goals, civic restructuring and a visible superpower race. Do not use the supplied reference's artwork, typography, mascots, tile order, exact board arrangement, text, card names, money designs, token designs or sound. Do not include the reference image or PDF in the shipped app. No four-corner square board, houses/hotels, jail imitation or “Go” branding.

Countries are players, never purchasable property. Players acquire fictional international development concessions under a global charter. Opponents' fees are service access charges, not tribute for conquered populations. No annexation, civilian destruction or claims about real current international relations.

Premise: In an alternate future, the world agrees to the New Dawn Charter after a long era of disconnected economies. Every participating country begins with identical resources, a modest capital and no international concessions. The World Assembly opens a new network of farms, power projects, factories, research campuses and trade gateways. Nations compete to build the world's strongest connected economy. The title of sole superpower is earned through durable prosperity and influence.

Opening narrative, exact copy:
“The old world measured power by what nations could take. The New Dawn Charter offers a different contest: what can yours build? Every nation begins with the same treasury, the same supplies, and one open road. Beyond your capital lie the projects that will shape a new age. Build wisely. Bargain boldly. Become the nation the world cannot do without.”

Intro panels, skippable and seen once:
1. “A level beginning” — All countries start equally.
2. “A world of opportunity” — Secure projects and turn resources into influence.
3. “Only one superpower” — Complete your network and claim global leadership.

Tone: colorful, aspirational, lightly mischievous diplomatic competition. Advisor is original character Mira Vale, a fictional World Assembly development analyst, shown as a small original geometric portrait or silhouette. No likeness of a real leader. Her lines explain actions without nagging.

## 3. Modes, countries and setup
Modes:
- Quick Summit: 12 rounds, 65-point leadership target.
- Standard New Dawn: default, 20 rounds, 80-point target.
- Grand Era: 30 rounds, 100-point target.
Expected durations are goals to measure, not advertised guarantees: about 15–25, 30–45 and 45–65 minutes at ordinary animation speed. Show round limits prominently.
2–4 nations. Default one human and three Standard AI. Support 1 human + 1/2/3 AI and 2–4 local humans with optional AI filling remaining seats. No hidden private information; handoff screen still offers privacy for planning on shared devices.

Selectable countries: United States, Canada, Mexico, Brazil, United Kingdom, France, Germany, Nigeria, South Africa, India, Japan, Australia. All have exactly identical mechanics. Country name, neutral flag badge and player-selected color/pattern are cosmetic. No real-world economic rankings, stereotypes or national advantages. Flags may be newly drawn simple vector depictions; never import game artwork. Custom country permits 2–24 character name and a palette badge. Default display order alphabetical; selecting a country does not imply endorsement or ranking. Token is an original upright embassy beacon with a country badge, player color and number. Assign each seat a unique color plus shape/pattern so flags aren't needed to identify ownership.

Every nation starts at station 0 with 1,200 Credits (C), 3 Energy (E), 3 Materials (M), 2 Knowledge (K), zero Prestige (P), no projects, no research. Resources cap at 15 each; overflow automatically sells for 10 C per unit, with a log entry. Credits have no cap. Credits/resources are integers. A public seeded random shuffle sets seat order; expose seed in match details and debug tools. Randomness is unbiased, never secretly adjusted by AI difficulty. Starting seat rotates only between matches, not rounds. A round ends after every seat has completed its turn. All countries remain active after financial restructuring.

## 4. Board and exact project data
Use a 36-station circular “World Circuit,” clockwise, on an illustrated ocean globe with fictional trade arcs and a central Assembly dais. The ring is logical, not a real geographic journey. No tiny text rotated upside down. Tapping any station opens its full card. A compact 6-sector overview and a readable scrollable station list supplement the ring on phones.

Six project groups, 3 projects each. Version 0.1.5 uses plain-English display labels (Farms, Power, Factories, Transport, Research, Culture) for these unchanged group IDs. Label all groups with icon AND color:
Harvest/leaf, Energy/bolt, Industry/gear, Logistics/arrow, Science/atom, Culture/star.
Each project is level 0 when acquired. Acquiring means owning the concession, not gaining its physical output immediately.
Table fields: index, station name, group, purchase C, base fee B, cost C of each upgrade, production on passing Assembly.
Upgrade costs ALSO require level 0→1: 1E+1M; 1→2: 2E+2M; 2→3: 2E+2M+1K. No level 4.

| Index | Project | Group | Price | B | Upgrade C | Production unit |
|---|---|---|---:|---:|---:|---|
|1|Dawnseed Farm|Harvest|120|20|80|1 M|
|3|Bluewater Fishery|Harvest|140|22|80|1 M|
|5|Verdant Greenhouse|Harvest|160|24|80|1 M|
|7|Sunspire Solar Farm|Energy|170|26|100|1 E|
|9|Tidal Wind Farm|Energy|190|28|100|1 E|
|11|Aurora Power Plant|Energy|210|30|100|1 E|
|13|Foundry Steelworks|Industry|220|32|120|1 M|
|15|Modular Factory|Industry|240|34|120|1 M|
|17|Skyforge Assembly Plant|Industry|260|36|120|1 M|
|19|Meridian Freight Depot|Logistics|270|38|140|1 E|
|21|Cloudbridge Airport|Logistics|290|40|140|1 E|
|23|Horizon Rail Terminal|Logistics|310|42|140|1 E|
|25|Lantern Research Lab|Science|320|44|160|1 K|
|27|Helix Research Center|Science|340|46|160|1 K|
|29|Orbital Science Lab|Science|360|48|160|1 K|
|31|Prism Film Studios|Culture|370|50|180|1 K|
|33|Worldstage Theater|Culture|390|52|180|1 K|
|35|Legacy Museum|Culture|410|54|180|1 K|

Remaining stations:
0 World Assembly; 2 Dispatch; 4 Resource Market; 6 North Trade Port; 8 Breakthrough; 10 Public Contribution; 12 East Trade Port; 14 Dispatch; 16 Resource Market; 18 South Trade Port; 20 Breakthrough; 22 Development Grant; 24 West Trade Port; 26 Dispatch; 28 Resource Market; 30 Inspection Office; 32 Breakthrough; 34 Global Expo.

Trade ports (gateway concessions, same stable IDs) cost 180 C each, no upgrades and no production. Landing fee for a gateway is 25 × number of active gateways owned by that owner (1–4), before global modifiers. An owner's frozen gateways do not count. Landing on your own project or gateway is free; your own project grants its printed production resource once on landing, irrespective of level, unless frozen. Unowned stations of these types offer purchase, otherwise auction. Complete project groups can be traded apart without demolishing upgrades, but level 3 benefits require the group to remain complete and active.

Project landing fee = B × multiplier, with levels 0/1/2/3 = 1/2/4/7. A complete active group doubles ONLY level-0 fees; it does not additionally double upgraded fees. Level 3 may be built only while owning all three active concessions of that group. Levels 1 and 2 require no complete group. Levels cannot differ by more than 1 within a complete group immediately after a voluntary upgrade; incomplete groups have no balancing restriction. Existing imbalances created by a trade/freeze do not trigger forced sales, but an upgrade to a complete group must restore or satisfy max-minus-min ≤1. Level 3 on an incomplete group temporarily charges/produces as level 2 and recovers when complete again.

On passing 0 clockwise due to a normal dice move: gain 180 C, 1E, 1M and project production. Each active project produces its printed unit × (1 + effective level). Apply resource caps after aggregating all production. Crossing 0 then landing on it pays once. First turn on 0 does not pay. Teleports, backward moves and event relocations never trigger pass income unless a card explicitly says so; none of the v1 cards do. Landing 0 additionally offers one research action at 50 C discount, min 0, before management; this uses the turn's research limit. Production is earned only on these normal crossings, not each global round. Players can inspect projected crossing income at all times.

## 5. Turn state machine
States: TURN_START → OPTIONAL_MARKET → ROLL → MOVE → RESOLVE_LANDING → RESOLVE_DEBT → MANAGEMENT → END_TURN → ROUND_END when appropriate.
Persist all relevant substate. One pair of six-sided dice; move their sum clockwise. Doubles give +1K once and NO extra turn, penalty streak or detention rule. Dice must visibly settle before movement, but outcome comes from the seeded rules engine first. Taps cannot reroll or duplicate rewards.
Market exchanges are available optionally at turn start and during management, sharing a base allowance of at most 2 units total exchanged per turn; per-unit buy E50/M50/K70; sell E20/M20/K30. No buying and selling same resource on the same turn. On market stations, gain +2 additional exchange-unit allowance for this turn and perform exchanges immediately or in management. Extra allowance expires at turn end. Prices are fixed; global events only alter prices when specified (none in v1).
Landing resolution and mandatory payments happen before discretionary management. Management allows max 2 project upgrades, max 1 research, max 1 trade proposal, max 1 diplomatic action and any legal liquidation/unfreezing. Landing research counts toward the 1-research limit. Landing/purchase/auction/card/goal resolutions do not consume management action limits. End Turn always visible, disabled only until mandatory choices resolve. Inspecting cards never consumes an action.

Pre-roll management is limited to the optional market and debt recovery carried from the last persisted state; no constructing before seeing a fee. Management on the last turn of a round finishes before round-end scoring. Back button pauses/closes an overlay; it never abandons a game without confirmation.

## 6. Acquisition, auctions, upgrades and treasury
Unowned project/gateway: buy at printed price if affordable or decline. Declining or inability to buy opens a public ascending auction, including the decliner. Starting bid 20 C, increments 10/20/50, never over spendable cash. Auction order starts with next seat then proceeds cyclically including active seat last; passing permanently exits that auction. After any bid, remaining eligible participants each get a chance; when all others pass, last bidder wins. If everyone passes with no bid, concession remains unowned. There is no auction timer against human players; AI responds within animation budget. No off-turn liquidation to fund a bid. Atomic payment and ownership assignment; no fees on the purchase landing.

Upgrades pay listed C plus resource cost and take effect immediately. No global building supply. Economy II and Infrastructure Rush discounts apply only to the C component of upgrade costs. Freeze, group restrictions and caps are checked before spending. If an action fails, no partial charges.

Liquidation at any mandatory debt prompt or management:
- Sell resources at normal sale prices without exchange caps; same-turn market arbitrage rule still applies.
- Remove the highest level of any project for floor(50% of that level's effective C cost paid). Resource inputs never refunded. Store actual paid costs per level. No even-selling restriction.
- Freeze any level-0 active concession for floor(50% of printed purchase price); gateway likewise. Frozen concession retains owner but gives no fees, production, group completeness or score. Unfreeze for advance + ceil(20% of advance). A new owner inherits the freeze and may pay this amount later; no transfer tax.
- Improved concessions must be downgraded to 0 before freezing.
Payment prompt previews all options and an Auto Resolve button. Auto Resolve sells E, then M, then K only as needed; then downgrades lowest projected-fee projects; then freezes lowest-price eligible concessions, ties by board index, until payment is affordable or exhausted. Human may choose manually first.

If unable to pay even after all liquidation, pay remaining C to creditor (or treasury), forgive remainder, and execute Civic Restructuring. Return all concessions to unowned level 0 with no immediate auction; upgrades disappear. Resources zero, treasury resets to 350 C, lose 8 accumulated Prestige (floor at 0). Keep research, goals and past milestones. Discard held special cards. Mark restructured this round. No immunity to later fees. Each mandatory transaction can trigger restructuring once; resolve it and continue, never loop retrying the forgiven debt. If a card owes multiple recipients, settle in fixed seat order; on restructuring, forgive the remainder of that card's unpaid recipients and stop the card's payments. Restructuring resets pending leadership claim.
Flavor: “Your nation signs a recovery charter. The treasury is rebuilt, but international confidence takes a hit.”
No player elimination, lenders, voluntary cash gifts or interest-bearing private debt. Score loss and assets returning to market keep setbacks meaningful.

Treasury has unlimited C and supplies. Payments never create negative balances. Transfers never mint C except explicit treasury grants or restructuring.

## 7. Resource research and diplomacy
Research paths each have level I and II. Level II needs level I; each research action buys one level.
Economy I: 160C+2K; normal Assembly crossing income +40C.
Economy II: 240C+3K; normal Assembly crossing income an additional +60C, and all project C upgrade costs -20 (min 0).
Science I: 160C+2K; every normal Assembly crossing +1K.
Science II: 240C+3K; normal Assembly crossing another +1K, and +2 accumulated P immediately when acquired.
Diplomacy I: 160C+2K; diplomatic action C costs -20 (min 0).
Diplomacy II: 240C+3K; diplomatic action C costs another -20, and one additional +1P whenever you successfully use Aid Mission (total +4P instead of +3).
Research grants score per section 10, not recurring Prestige unless explicitly stated.
There are exactly three research paths; research and headline discounts never reduce resource costs.

Diplomatic actions, max 1 per own turn:
- Aid Mission: pay 90C+1M → gain 3P (4P with Diplomacy II).
- Cultural Broadcast: pay 80C+1K → gain 3P.
- Goodwill Corridor: pay 60C+1E → gain a held fee waiver, maximum one held waiver. On a later landing, auto-offer spend waiver to prevent up to 100C of a single project/gateway access fee; treasury compensates owner for waived portion, payer pays any excess. Cannot use on tax, events, fees to treasury or future turns without confirmation. If AI uses it, use when it saves ≥60C, or when needed to prevent restructuring. Waiver has no expiration or score. Card-given waiver follows same rules; duplicate waiver becomes 30C.

Trades: one proposed package per proposer turn to one other nation: C, E/M/K and up to 3 concessions on each side. No future promises, research, P, waivers or goals may be traded. Both sides must contribute positive value (at least a resource unit, 10C or a concession); no empty gifts. Preview resulting ownership, fees, levels, group breaks and score changes. Transfer all items atomically only on acceptance; rejection consumes proposal limit. Frozen/upgraded concessions trade with their stored state and downgrade to effective level 2 if group breaks as above. Restructuring cannot occur inside a trade; validate affordability first. Human recipient can accept or reject; no back-and-forth counteroffer UI needed in v1. AI can propose one clear trade per turn, never repeated harassment.

## 8. Special stations
Dispatch/Breakthrough draw the next card from their own independently shuffled 12-card deck. Resolve then discard; reshuffle discard only when draw pile empty. Card identity/order/RNG state persist. Events are public.
Public Contribution (10): pay 70C to treasury.
Development Grant (22): choose 100C OR 2 units of one resource.
Global Expo (34): choose pay 60C+1K to gain 4P, OR gain 40C. Expo purchase is not a diplomatic action.
Inspection Office (30): pay 50C OR spend 1K; if neither available, debt prompt for 50C. Never skip turns.
Gateways use purchase/fee rules; no special teleport. Resource Market uses allowance rules.
World Assembly uses crossing income and landing research rules.

### Dispatch deck — exact 12 cards
1. “The Trade Winds Turn” — “New routes bring new customers.” Gain 100C.
2. “Emergency Repairs” — “The network needs a quick repair crew.” Pay 60C.
3. “Surplus Shipment” — “A shipment arrives ahead of schedule.” Gain 2M.
4. “Bright Forecast” — “The grid outperforms expectations.” Gain 2E.
5. “Open Lecture” — “A good idea travels farther when shared.” Gain 1K.
6. “Goodwill Delegation” — “Your delegates open a friendly corridor.” Gain a fee waiver; duplicate becomes 30C.
7. “Supply Snag” — “A missing part holds up the next shipment.” Lose 1M if available; otherwise pay 25C.
8. “Energy Ration” — “Demand briefly overtakes supply.” Lose 1E if available; otherwise pay 25C.
9. “A Fair Contribution” — “Every nation helps keep the circuit running.” Pay 20C to each other nation, fixed seat order.
10. “Founders' Recognition” — “The Assembly recognizes a steady hand.” Gain 2P.
11. “Market Connections” — “A broker clears a path for today's deliveries.” Gain 60C and +2 exchange-unit allowance this turn.
12. “Long Way Home” — “Your delegation takes an unexpected detour.” Move backward 3 stations, no crossing income, then resolve destination.

### Breakthrough deck — exact 12 cards
1. “Battery Leap” — “A compact design changes the grid.” Gain 3E.
2. “Smart Materials” — “Waste becomes tomorrow's foundation.” Gain 3M.
3. “Citizen Scientists” — “Thousands of small discoveries become one big advance.” Gain 2K.
4. “Shared Patent” — “A useful invention earns global attention.” Choose 100C OR 3P.
5. “Bold Prototype” — “Your engineers ask for one ambitious chance.” Choose pay 60C+1M for 4P OR gain 1K.
6. “Learning Curve” — “The first design teaches more than it delivers.” Lose 1K if available; otherwise pay 30C.
7. “Public Trust” — “A transparent decision earns lasting confidence.” Gain 3P.
8. “Breakthrough Dividend” — “Your researchers find commercial partners.” Gain 120C.
9. “Open Standards” — “Compatibility makes the whole world faster.” Every nation, including drawer, gains 1K; drawer additionally gains 1P.
10. “New Horizons” — “A new field is ready for investment.” Gain 1E, 1M and 1K.
11. “Research Fellowship” — “A fellowship backs your next discovery.” Gain 80C and 1K.
12. “Festival of Ideas” — “Good ideas deserve a great celebration.” Choose spend 1E+1K to gain 5P OR gain 50C.

No other cards in v1. Never silently substitute narrative-only cards. Recursive movement resolution is capped at 8 nested landing resolutions, then end resolution with a logged Circuit Safety Stop (no extra reward), solely as a defensive guard. Backward-3 can reach a second Dispatch; track and test this.

## 9. Public goals and round events
At setup shuffle these 8 goal IDs, reveal 3, leave 5 in reserve. Goals claim automatically after each completed atomic game transaction/landing resolution/management action, before the next action, once per goal. A claim grants 5 accumulated P and 80C; replace immediately from reserve. An already-satisfied replacement can also claim, but max 8 goals exist. Conditions evaluated for all nations in fixed starting seat order if multiple qualify simultaneously. Score/goal animation runs once after state commits.
- Grid Ready: own 2 active Energy projects.
- Food Security: own all 3 active Harvest projects.
- Factory Floor: have 2 active Industry projects each effective level ≥1.
- Connected World: own 2 active gateways.
- First Discovery: own any research level II.
- Global Voice: own 2 active Culture projects each effective level ≥1.
- Diversified Future: own active projects in 4 different project groups.
- Skyline Rising: have 3 active projects each effective level ≥2.
Past claimed goals stay on player record even after concessions change hands. They contribute only the granted P; no additional goal score.

At beginning of rounds 4, 8, 12, 16, 20, 24, 28 (within chosen length), draw one Global Headline, replace previous effect, lasts for exactly the upcoming 4 rounds (or until match ends). Shuffle 6-card headline deck, reshuffle after exhaustion. Apply before first seat's turn, never retroactively.
- Clean Energy Boom: active Energy projects produce +1E each on crossing Assembly.
- Infrastructure Rush: each project upgrade's C component -20, stacks with Economy II, min 0.
- Open Ports: project and gateway access fees ×0.75.
- Cultural Renaissance: successful Cultural Broadcast gives +1P.
- Scientific Spring: research C component -40, stacks with Assembly discount, min 0.
- World Investment: all nations immediately gain 100C, no ongoing modifier.
For fees apply all multiplicative modifiers then floor once; waiver applied last. No war, epidemic or real political disaster narrative.

## 10. Score, victory and fairness
Leadership score is recomputed from current state:
accumulated Prestige
+ 2 for each active project
+ 1 per effective upgrade level on active projects
+ 3 per complete active project group
+ 2 per active gateway
+ 2 per research level owned (I =2, I+II =4 per path)
+ min(10, floor(C/200)).
Frozen projects score zero and break completeness. Resources have no direct score. Display breakdown and projected purchase/build score before confirmation. Accumulated P cannot go below zero. Avoid double counting researched Science II's immediate +2P versus its ordinary research score.

At round end, sole superpower claim is eligible if score ≥ mode target, at least 1 complete active project group and at least 1 research level II. An eligible nation arms a leadership claim. To win early it must also have been armed at the previous round end, still qualify, and have had no restructuring since arming. At each round end first determine all surviving eligible claims; if any win, choose highest score, then highest accumulated P, then highest net asset value, then fixed starting seat order. If none win, clear ineligible claims and arm newly eligible claims. UI countdown: “Meet the three requirements at the end of the next round.” Show the named claimant(s), turns left, invalidated claims, and final-round cap; distinguish the eligible-claimant winner from the separate all-country points ranking. Claims do not require being ranked first when armed; warn if multiple exist.

At final round end, first apply early-win logic; if no early win, highest score wins regardless of qualification, using same tiebreakers. Net asset value tie breaker = C + active/frozen concession printed prices + remaining levels' actual C paid − outstanding frozen advances; resources ignored. Game is always finite. Label final-round result “World Leadership Vote” and winning country “The World's Sole Superpower.” Losing nations retain a dignified final summary.

Record per player turns, purchases, paid/earned fees, production, trades, restructuring count, research and P sources. Match results show score breakdown and 3 actual milestones from event log, never invented.
Victory copy: “A new world leader rises. [Nation] has built the network, knowledge and influence to define the next era.”
Runner-up copy: “Every great nation begins with a first era. Review your strategy and build again.”

## 11. AI that actually plays the game
Use identical legal actions, dice, information, resources and fee rules for humans and AI. Deterministic decisions for given state/seed/difficulty. No LLM/API calls. Complete rules-driven AI, not random end-turn scripts.
Valuation base: concession printed price + 60×effective level + 100 if acquisition completes group + 40 if it creates second holding in a group. For sale valuation use current group loss (100 if breaking complete group), stored upgrades and freeze repayment deduction. E/M=30C, K=45C for trades; C face value. Trade acceptance requires incoming value ≥ outgoing value×difficulty factor, and after-trade cash reserve satisfied; factors Easy .85, Standard 1.0, Hard 1.1. Compare own estimated final score change as well: reject if own loss ≥4 unless rescue from immediate distress. No access to future dice/decks. Player-helping Easy behavior may relax valuation, never falsify outcomes.
Reserve = Easy 100C, Standard 180C, Hard max(180C, highest currently active opponent landing fee). Hard may spend below reserve only on a move that immediately arms/maintains an eligible winning claim this round, without leaving negative cash.
Buying: buy if price ≤ valuation and cash after purchase ≥ reserve; otherwise auction. Auction bid cap min(valuation, cash−reserve), at least 0. Easy varies cap by seeded ±10%; Standard no variation; Hard adds 40C to valuation only when it blocks another nation's third group holding.
Management priority:
1. If winning claim can be preserved with safe legal action, prioritize it.
2. Buy research needed for eligibility, choosing Economy first while early (round ≤ half limit), Science first otherwise; then Diplomacy; tie by cost.
3. Upgrade maximum gain in expected fees per C plus score gain, account for scarce resources and project set restrictions. Estimate landing likelihood uniformly 1/36 in v1; do not pretend precise odds.
4. Use diplomacy if remaining C after reserve covers it; prefer Aid with excess M, Broadcast with excess K; preserve K needed for affordable next research.
5. Trade missing group concession when a mutually acceptable package exists; enumerate at most 40 legal packages, C ± optional one concession and up to 2 resource units, then choose best positive own value. No deal if none improves both parties' valuations.
6. Market buys only for a selected affordable action; do not buy without using/planning the resource.
Hard evaluates legal two-upgrade combinations and top 3 affordable research/diplomacy alternatives by score plus expected fees over remaining rounds. Easy takes first beneficial legal option; Standard follows one-step priority.
AI choice cards: choose P when within 15 points of target or in last quarter of rounds; otherwise choose resources/C with greatest shortage against next legal build/research.
Explain AI actions with one short event log line. Respect reduced motion and 1×/2×/Instant speed; allow Skip AI Animations while keeping all committed results and an accessible log. No blocking multi-second sleeps. Include bounded loops; fallback is legal End Turn only after mandatory states resolve.

## 12. Screens and visual specification
Premium friendly tabletop diplomacy. Deep navy ocean, soft cream panels, warm brass highlights, colorful original isometric miniature farms/turbines/factories/labs/stages. Original rounded geometric UI. No photorealistic war imagery. Central globe evolves with decorative lights as total effective upgrade levels increase; purely visual. Project colors must not reproduce the reference's group order. Suggested palette: Harvest #3F9B74, Energy #E3AD35, Industry #D4754E, Logistics #3B9FBE, Science #8771C6, Culture #D56C9E. Flags remain distinct from group symbols.

Create actual finished in-engine vector/mesh/shape artwork and original UI icons, not empty rectangles labeled “art later.” Simple intentional art is acceptable; placeholder assets are not. Never make asset generation an external dependency. Original icon: four stylized embassy beacons surrounding a small illuminated globe, no borrowed game logo.

Landscape-first, adaptive safe areas, minimum 48dp controls, readable minimum ~16sp main text. On small screens board tiles show icon/owner/level only; full names/fees appear in selected card and station list. Do not squeeze 36 labels into illegible type. Pinch zoom/pan optional; station list and tap focus required. Support S26 Ultra cutout and common 16:9 / 20:9 phones plus tablets. In portrait show an intentional rotate prompt and allow access to pause/settings; never clip controls.

Required screens:
1. Splash: short Mundy Morning Studios + Touch Nations mark.
2. Home: New Game, Continue (only valid save), How to Play, Settings, Credits.
3. Setup: mode, 2–4 seat controls, human/AI/difficulty, country selector, distinct color/pattern, seed optional.
4. Tutorial: interactive guided first purchase, movement, resources, upgrade, fee and leadership explanation; may use separate fixed teaching scenario, explicitly never counted as normal match.
5. Main board: top seat strip (name/color/C/score/claim), center globe/ring, focused station card, dice and primary action, own resource tray, round/headline display. Tabs Board / Nation / Diplomacy / Chronicle. Human sees exact costs/rewards.
6. Nation: concessions grouped by sector, levels/fee/production/freeze badges; research tree, score breakdown; actions filtered by phase and legality with clear disabled reasons.
7. Diplomacy: legal trade composer and 3 diplomatic actions.
8. Auction: station stats, eligible nations, standing bid, increments, Pass, ownership result.
9. Debt recovery: amount/creditor, liquidity projection, liquidation actions, Auto Resolve and clear restructuring explanation.
10. Card/Event overlay: original icon, headline, concise narrative, exact numeric outcome, explicit choice buttons; no random text cut off.
11. Pause: Resume, Save & Exit, Rules, Settings, confirmed Abandon.
12. Results: winner, scores, actual milestones, Play Again / Home.
13. Chronicle: scrollable accessible transactional log with round/seat/action and numeric result.
Settings: sound effects, optional music volume if music exists, haptics, reduced motion, AI animation speed, high contrast, text size 100/115/130%. Settings persisted separately. No disabled “music coming soon” controls.

Provide tactile original nonmelodic sound effects (dice, resource gain, project build, card, claim, win) generated procedurally or recorded with rights. Optional original music only through an authorized music-generation workflow; never recreate reference/game music, even muted. If unavailable, ship polished SFX-only and omit music control. Haptics optional, off switch, no vibration spam.
Animations: dice ~0.6s; token hops total ≤1.2s; resource trail ~0.4s; level-up light pulse; claim beacon. Skip/reduced motion changes visuals only, never game outcomes. Queue management prevents simultaneous overlays eating input. Back and Android pause/resume are first-class.

## 13. Tutorial and advisor writing
Tutorial six prompts:
1. “Your country begins on equal footing. Credits fund projects; Energy, Materials and Knowledge help them grow.”
2. “Roll to explore the World Circuit. Doubles award Knowledge, then your turn continues normally.”
3. “Secure an open project. Visitors pay its access fee, and crossing the Assembly collects its resources.”
4. “Upgrade to strengthen your economy. A complete sector unlocks its highest development level.”
5. “Build influence with research, public goals and diplomatic projects.”
6. “Reach the leadership target, complete a sector, unlock advanced research, then hold your claim for one full round.”

Situational advisor lines (once per relevant discovery, suppressible):
- Low cash: “Influence needs a treasury. Keep enough Credits for your next landing.”
- First set: “Your sector is connected. Level-three development is now within reach.”
- Auction: “A declined project is still an opportunity. Set a price you can live with.”
- Frozen asset: “A frozen project buys breathing room, but its income and influence pause.”
- Goal: “A shared need becomes your nation's achievement.”
- Claim: “The world is watching. Protect your claim through the next round.”
- Recovering: “A setback changes your plan. It doesn't end your nation.”

## 14. Architecture, persistence and robustness
Keep game rules independent of scene nodes. Recommended layout:
project.godot; scenes/{home,setup,board,results}.tscn; scripts/core/{game_state,rules,turn_engine,economy,scoring,ai,save_service}.gd; scripts/ui/; data/{board,cards,goals,headlines,countries}.json; assets/{icons,ui,sfx}; tests/; docs/; .github/workflows/android.yml.
All numeric design data in validated data tables; human-readable rulebook must agree. Stable enum/string IDs, never display strings as logic keys.

One authoritative action dispatcher: validate → apply atomically → settle caps/debts/goals → recompute score → enqueue presentation → save. UI disables duplicate submissions using action IDs and phase guard. Async animation cannot mutate authoritative rules. Seed RNG state serialized. AI uses same dispatcher. Store pending dice, movement destination, deck orders/discards, auction participants/pass state, card choices, trade proposals, debt creditor, per-turn caps, global round/headline duration, claim state and purchased upgrade costs.

Autosave after every committed atomic action and at stable phase transitions, not every animation frame. Atomic temp write + rename, one previous backup, schema_version with validation and clear invalid-save recovery. Never overwrite valid previous save with a partially decoded state. On resume, finish/replay visual presentation without applying committed effects twice. Continue must not reroll dice, redraw cards, change auction leader or skip debts. Handle pause/background/kill/relaunch. Never require network. Settings outside match save.
Migrate only supported schema versions; unsupported saves offer backup/clear confirmation, never crash.
Use fixed integers and documented rounding, no floating credit drift. Fees ×0.75 use integer floor(3*fee/4). Discounts clamp at zero. Transaction audit captures before/after ownership and balance deltas. Include a developer-only seed/state inspector behind debug builds; no cheat menu in release APK.
Do not put signing secrets in source. Test APK may use stable project debug/test signing; clearly label non-store test build. Release signing only with actual secure signing configuration, no fake release claim.

## 15. Verification required before declaring complete
Use automated pure-rules tests where meaningful and manual/emulator checks for interaction. Deterministic cases must cover:
- All 36 indices unique, all 18 projects/6 groups/4 gateways correct, all cards resolvable.
- Doubles +1K exactly once; clockwise crossing once; teleports/backward no income.
- Level multipliers, active-group base bonus, level-3 dormancy/reactivation, freeze production and score exclusions.
- Every discount stack/rounding/cost/refund; caps and overflow sales.
- Auctions: all-pass, one bidder, decliner wins, insufficient cash and save/resume mid-auction.
- Trade ownership/state transfer atomicity; no negative balances or self trades; group effects recalculated.
- Debt waterfall, frozen advances/redemption, restructuring, multi-recipient event forgiveness, no repeated reset loop.
- Goals claim once, simultaneous seat tie, immediate replacement already satisfied.
- Two-round claim maintenance, restructuring cancellation, simultaneous claims, final-round fallback and every tie breaker.
- Draw/discard reshuffle; recursively resolving movement; pending card choice restore.
- AI plays every mandatory choice and can buy/build/research/trade/resolve debt/finish matches without stuck states.
- Save/reload at pending dice, resolved movement, auction, trade, debt, round end, claim and results; compare final state hashes after identical subsequent actions.

Run at least 200 seeded all-AI matches across modes, seats and difficulties; audit no hangs, invalid ownership, negative balances, resource cap breaches, duplicate goals, illegal score, or match beyond selected round count. Record seed and state on failure, fix and rerun affected suite. Measure turns, duration estimate, purchases, upgrades, research II attainment, complete groups, restructuring, early-vs-final wins and winning scores. This validates functionality and gives preliminary balance evidence; do not claim human-tested fun from bots alone. Use seat-rotated equal-difficulty seeds to detect gross starting-order bias. If economy prevents most Standard matches from reaching research II or a complete group, investigate and make minimal clearly documented balance adjustments in data AND this document/rulebook; distinguish observed evidence from guesses.

Manual/emulator path: fresh install → home → tutorial → new match → roll → purchase → auction → upgrade → trade → card choice → debt → save & exit → force-stop → Continue → completed match → results → new match. Verify UI under largest text, reduced motion, cutout, rotation, overlapping tokens, 4 local humans and fast AI. Record actual emulator model/API/ABI; if arm64 target cannot run on available emulator, explain the difference and validate executable build on available supported ABI without claiming arm64 hardware coverage.

Android: build installable arm64 APK; verify manifest/package/version/permissions, successful APK parsing/signature, launch if environment permits, offline behavior, no missing assets, no first-run downloads, no startup crash. Keep source consistent with artifact commit. CI builds from clean checkout with pinned dependency versions and publishes APK artifact. Include checksum and size. Never fabricate install/launch evidence.

## 16. Exact repository handoff outputs
- docs/GAME_RULES.md: concise player-facing rules, all actual shipped mechanics and numerical costs.
- docs/DESIGN_AND_BUILD_BRIEF.md: this file, kept consistent with approved implementation/balance adjustments.
- docs/IMPLEMENTATION_STATUS.md: completed features, exact remaining issues, actual test coverage, tested environment, version and commit.
- docs/BUILD_ANDROID.md: exact tools, clean build, install instructions and signing caveats.
- docs/PLAYTEST_REPORT.md: automated seeds/results/statistics plus separate human/emulator checks and limitations.
- docs/ASSET_LICENSES.md: provenance for every external asset/dependency; original generated vectors/SFX labeled accurately.
- docs/WIKI.md: living index of game systems, features, bugs, status, decisions and future work; maintain repo docs if GitHub wiki unavailable.
- README.md: short product description, screenshots from actual app, verified latest APK location and build instructions.
- .github/workflows/android.yml: reproducible build and upload artifact; workflow must succeed or report exact blocker.
- Touch-Nations-0.1.0-arm64.apk: downloadable finished test artifact, SHA-256 and byte size. A ZIP may additionally bundle docs/source but never replace direct APK delivery.
- Screenshots from actual build: home, main board, country dashboard, auction, research, leadership claim, results. No concept art passed off as gameplay.

Final DotDot report must say what shipped, what was tested, actual download link, known issues and any deviations. “Complete” requires full playable path, functioning opponents, results, resume, installed/launch evidence where available and a real artifact. If APK exists but cannot be launched in this environment, say “built, launch not verified,” not “fully tested.”

## 17. Copy/paste task for DotDot
DotDot, build Touch Nations in mrmundysr-sudo/Touch_Nations using docs/DESIGN_AND_BUILD_BRIEF.md as the authoritative specification. Read it completely before coding. This is an original offline nation-building board game with a familiar roll/move/acquire/fee/upgrade/trade rhythm, not a reskin using reference artwork. Countries are equal-start player tokens; the World Circuit contains fictional development concessions. Implement the entire scoped game, create its original visual assets, build its rules-based AI, maintain the docs/wiki, test complete matches and persistence, and deliver a real directly downloadable Android arm64 APK for my S26 Ultra. Work autonomously through necessary implementation and fix iterations. Do not stop at a plan or request routine creative decisions. Do not call it complete without the verification and deliverables specified in the brief. Preserve work already present in the repo, and report actual blockers or unverified behavior candidly.
