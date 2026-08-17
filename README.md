# FinancialAdvisor Filter

A personal build of [NeverSink's PoE2 filter](https://github.com/NeverSinkDev/NeverSink-Filter-for-PoE2),
tuned to cut floor clutter hard while never hiding anything worth currency — plus a nightly script
that re-tiers uniques against live market prices.

Built for patch **0.5 (Runes of Aldur)**.

---

## Quick start (just want the filter)

1. Download this repo (green **Code** button → **Download ZIP**, or `git clone`).
2. Copy these four files into `Documents\My Games\Path of Exile 2\`:
   - `FinancialAdvisor Filter.filter`
   - `hibdivine.mp3`
   - `HibOmenLight.mp3`
   - `Echoes.mp3`
3. In game: **Options → Game → Item Filter**, pick **FinancialAdvisor Filter**.

That's it. The mp3s must sit in the same folder as the `.filter` file or the custom sounds won't
play — the filter still loads fine without them, it just falls back to the default alert.

Also turn on **Options → Game → Hide All Filtered Ground Items** so hidden drops disappear
entirely instead of rendering tiny labels.

---

## What's different from stock 6-UBER-PLUS-STRICT

14 changes, all marked `[CUSTOM]` in the filter file — search for that tag to find each one.

**Less noise**

| | |
|---|---|
| Exalted Orbs | only in stacks of 2+ |
| Splinters (Breach / Petition / Runic / Simulacrum) | only in stacks of 2+ |
| Ground gear | `UnidentifiedItemTier` 5 only. All tier 2/3 rules off, tier 4 raised to 5. Levelling zones untouched. |
| Belts | magic/rare only at tier 5. White belts stay stock (Heavy + Utility via the chancing rule). |
| Endgame rare jewellery | section disabled entirely — this is what buries you in Ruby Rings |
| Greater orbs | Exalted and up only. Greater Jeweller's / Augmentation / Transmutation / Regal hidden. |
| Uncut Support Gems | hidden in maps |
| Crafting bases | ilvl 82 group only (the ilvl 79 and 81 groups are off) |

**More uniques** — ported from the 9L OmegaStrict filter, which is more economy-minded about uniques
than NeverSink's own strictness ladder:

- T3 and T3-boss uniques are **shown** (stock hides all 126 of them)
- The five optional unique rules stock ships disabled are **enabled**: over-quality, over-socket
  (×2), Loreweaver rings, and Vaal-type uniques
- `multispecial` / `multispecialhigh` untouched, so Headhunter (Heavy Belt), Mageblood (Utility
  Belt) and Astramentis (Stellar Amulet) always show
- Only the `hideable` tier stays hidden — verified against live prices, the most valuable base in
  it tops out around 4 exalted

**Custom sounds** on Divine Orb, Omen of Light, and Omen of Abyssal Echoes.

---

## Optional: the nightly economy updater

The `.filter` file is a frozen snapshot. NeverSink re-mines the economy roughly monthly, and
FilterBlade regenerates the online filter far more often than the GitHub release — but a local
file never refreshes on its own. `_filter-economy-update.ps1` closes that gap.

Every run it:

1. Finds the freshest FilterBlade-generated base the game has cached in `OnlineFilters\`
2. Runs `_filter-build-script.awk` over it, reapplying all 14 customisations
3. Pulls live unique prices from [poe2scout](https://poe2scout.com) and splices an `[ECONOMY]`
   block above the unique tierlist, promoting any base the market now values above its tier
4. Structurally validates the result before writing, keeping the previous file as `.bak`

It only ever **promotes**. Nothing is hidden by the script.

### Setup

**Requirements:** [Git for Windows](https://git-scm.com/download/win) (the script needs its `awk`;
it auto-detects the usual install paths) and Windows PowerShell 5.1, which ships with Windows.

**Step 1 — seed the base filter.** The script builds on the FilterBlade-generated copy the game
caches, not on the file in this repo. In game, go to **Options → Game → Item Filter**, switch to
the **online** filter list, and select **NeverSink 6-UBER-PLUS-STRICT** once. That downloads a
fresh economy-tiered copy into `Documents\My Games\Path of Exile 2\OnlineFilters\`. Then switch
back to the custom filter.

Skip this and the script exits with `No cached 6-UBER-PLUS filter found`.

**Step 2 — copy the scripts** into `Documents\My Games\Path of Exile 2\`:

- `_filter-build-script.awk`
- `_filter-economy-update.ps1`

**Step 3 — dry run** to see what it would do without touching anything:

```powershell
& "$env:USERPROFILE\Documents\My Games\Path of Exile 2\_filter-economy-update.ps1" -DryRun
```

Expected output looks like:

```
base filter : 4pQrzmUJ  (VERSION 0.10.3.2026.225.13)
aspects     : 456 uniques mapped, 62 flagged as non-world-drop
league      : Runes of Aldur   1 divine = 307 ex
promotions  : S=1  A=0  B=0   quieted apex bases: 0
   +S  Diamond      32.74 div  (The Adorned, n=1375, was rank 2)
structure   : OK  (5318 lines)
```

Drop `-DryRun` to actually install.

**Step 4 — schedule it** (optional), daily at 06:00:

```powershell
$s = "$env:USERPROFILE\Documents\My Games\Path of Exile 2\_filter-economy-update.ps1"
$a = New-ScheduledTaskAction -Execute 'powershell.exe' -Argument ('-NoProfile -ExecutionPolicy Bypass -File "{0}"' -f $s)
$t = New-ScheduledTaskTrigger -Daily -At 06:00
$g = New-ScheduledTaskSettingsSet -StartWhenAvailable -AllowStartIfOnBatteries -DontStopIfGoingOnBatteries
Register-ScheduledTask -TaskName 'PoE2 filter economy update' -Action $a -Trigger $t -Settings $g -Force
```

Remove it later with `schtasks /Delete /TN "PoE2 filter economy update" /F`.

### Options

| Flag | Default | What it does |
|---|---|---|
| `-DryRun` | off | report only, write nothing |
| `-League` | auto | auto-detects the current softcore league |
| `-MinListings` | 20 | ignore uniques with fewer live listings — kills troll prices |
| `-DivS` / `-DivA` / `-DivB` | 10 / 2 / 0.5 | promotion thresholds in divine |
| `-QuietFloor` | 0.25 | apex bases below this lose the siren (still shown) |
| `-NoQuiet` | off | disable that behaviour |

### Reading the log

Appends to `_filter-economy-update.log`. The lines worth checking are `??` — valuable bases the
filter doesn't track. Most are poe2scout placeholder entries (`INCOMPLETE` on `Slender Flail`),
but a genuinely new base would surface the same way.

### Two data quirks it handles

- **Non-droppable uniques are excluded.** Temporalis is worth thousands of divine but cannot drop
  from monsters, so its base means nothing. NeverSink publishes this as aspect data; the script
  downloads and applies it.
- **poe2scout's base names are trade-site names.** It files The Grand Project under
  `Precursor Tablet` where the game and the filter say `Irradiated Tablet`. NeverSink's aspect
  data is treated as authoritative for `name → base`, and any base the filter doesn't recognise is
  skipped rather than guessed at.

---

## Optional: apply the filter inside Ritual windows

PoE2 has a hidden setting (no in-game menu for it) that makes your loot filter apply to the
Ritual **Favours window**: rewards get the filter's styling, and anything the filter hides
disappears from the list — a big declutter when a ritual offers 60 items.

Toggle it with the included script (run with the game **closed**):

```powershell
.\_toggle-ritual-filter.ps1          # flip on/off
.\_toggle-ritual-filter.ps1 -Status  # check current state
```

It finds `poe2_production_Config.ini` automatically, backs it up first, and flips
`apply_item_filter_to_ritual`. Takes effect on next game launch.

**Trade-off to know about:** the window is no longer a complete listing. With this filter's
strictness that means cheap (`hideable`-tier) uniques, single Exalted Orbs, single splinters,
sub-Exalted greater orbs, uncut support gems and rare gear below mod-tier 5 won't appear as
ritual offers. Omens, lineage gems, Divines and everything valuable show normally. If you'd
rather see every ritual offer, leave it off — it's off by default.

---

## Keeping your filter up to date

Three things go stale on different clocks. Once the scheduled task is running, only one of them
needs anything from you.

| What ages | How it refreshes | How often |
|---|---|---|
| Unique prices | automatic — the nightly task pulls poe2scout | daily |
| NeverSink's tiering, new bases, new rules | you re-select the online filter in game | ~monthly |
| The build script in this repo | `git pull` | rarely |

**Daily — automatic.** The scheduled task rebuilds your `.filter` every morning: fresh prices,
all customisations reapplied, previous version kept as `.bak`. Reload the filter in game (or just
restart the client) to pick it up. Nothing to do.

**Monthly — about ten seconds.** The updater builds on the FilterBlade-generated copy the game
caches in `OnlineFilters\`, and that copy only refreshes when the client downloads it. So once a
month, or whenever a new patch lands: **Options → Game → Item Filter**, switch to the **online**
list, select **NeverSink 6-UBER-PLUS-STRICT**, then switch back to your custom one. That pulls a
freshly generated base with NeverSink's latest economy tiering, and the next nightly run picks it
up automatically.

The script tells you when this is overdue:

```
base filter : 4pQrzmUJ  (VERSION 0.10.3)
  WARNING: no economy datestamp on that version - this looks like the GitHub release, which lags.
```

A healthy base looks like `VERSION 0.10.3.2026.225.13` — the `.YYYY.DDD.N` suffix is the
generation date. NeverSink's GitHub release carries a bare version number and can trail the
FilterBlade build by weeks, which is why the cached copy is preferred.

**Rarely — `git pull`.** You do **not** need to re-download the `.filter` from this repo. After
setup your filter is regenerated locally from your own cached base plus live prices, so the copy
here is only a starting point. Pull only if the build script itself changes:

```bash
git pull
```

then re-copy `_filter-build-script.awk` into `Documents\My Games\Path of Exile 2\`.

**Not using the updater?** Then the `.filter` in this repo is a fixed snapshot and none of the
above applies — re-download it here whenever you want newer economy data.

---

## Rebuilding from scratch

```bash
awk -f _filter-build-script.awk "path/to/stock-6-uber-plus-strict.filter" > "FinancialAdvisor Filter.filter"
```

The script keys off NeverSink's stable `$type->` / `$tier->` rule tags rather than line numbers,
so it survives new filter releases. Each change is documented in the generated file's header.

---

## Credits

- **Filter** — [NeverSink](https://github.com/NeverSinkDev/NeverSink-Filter-for-PoE2), MIT licensed.
  Customise your own at [FilterBlade.xyz](https://www.filterblade.xyz/?game=Poe2).
- **Unique tiering approach** — borrowed from the 9L OmegaStrict filter.
- **Price data** — [poe2scout](https://github.com/poe2scout/poe2scout), MIT licensed, public API.
- **Sound files** (`hibdivine.mp3`, `HibOmenLight.mp3`, `Echoes.mp3`) — these are **not mine**.
  They ship with the community "Abyssal Dragon Filter" pack and are redistributed here only for
  convenience. No license was stated with them. If you are the author and would like them removed,
  open an issue and I'll take them down.

The `.awk` and `.ps1` scripts in this repo are MIT licensed — see [LICENSE](LICENSE).
