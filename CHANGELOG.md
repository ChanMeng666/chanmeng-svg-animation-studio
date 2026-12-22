# Changelog

Format: [Keep a Changelog](https://keepachangelog.com/en/1.1.0/).
Versioning: [SemVer](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Added
- `scripts/cloud-setup.sh` prepares a cloud session (Ubuntu): `npm ci`, Playwright's Chromium,
  ffmpeg, then the doctor. AGENTS.md gains a "Cloud sessions" section.

### Changed
- Docs and preset comments no longer point at files on the author's machine (local plan files,
  the seed SVG folder); those were never in the repo.

## [0.3.1] - 2026-12-22

### Theme: any agent can work here, and "not verified" is never a pass

### Added
- `AGENTS.md` is the instruction file, for any coding agent; `CLAUDE.md` only imports
  it (`@AGENTS.md`). It says which parts are Claude Code mechanisms (skills under
  `.claude/skills/`, subagents under `.claude/agents/` with their `model:` and
  `tools:`, MCP browser tools, plugin manifests) and what an agent without them does:
  read the `SKILL.md` or agent file and follow it, capture frames with Playwright.
- `scripts/history.mjs add --verifier=pass|tweak|fail|skipped` keeps the
  svg-verifier's verdict beside the piece; `skipped` prints as "not verified".

### Changed
- `VERDICT: skipped` is part of the verifier's output contract in the agent, the
  verify skill, the animate skill, `docs/sprint-3-subagents.md` and the Agent SDK
  template's `Verdict` type. Every consumer reports it as "not verified" and never
  records it as a pass, and an agent with no browser or shell tools returns
  `skipped` instead of grading from the code.
- `CLAUDE.md` holds only rules with their reasons and the facts the code does not
  show (13.1 KB → 3.4 KB). The directory map and the lib API index are gone: the
  source files are the map, and `docs/lib-api.md` is the API reference. A new
  primitive now updates `docs/lib-api.md` only, so the file no longer outgrows its
  own 200-line cap with every addition.
- `docs/lib-api.md` gains `composeSVG`'s `reducedMotion` option and the
  `qa-loop`, `doctor`, `history` and `check-card` scripts with the kit's exit codes,
  which only the old CLAUDE.md index listed.
- The verify skill holds the steps and the `svg-verifier` agent holds the rubric,
  the verdict block and the boundaries, so the two no longer disagree. With no
  chrome-devtools MCP the agent now captures frames with Playwright, as the skill
  said, and when nothing could be seen it returns `VERDICT: skipped` instead of an
  ungraded `pass`. The agent runs on `opus`. The 100-word cap and the issue and
  strength limits are gone; the verdict block keeps answers short.
- The add-primitive skill holds the steps and the `lib-extender` agent the
  conventions, the files it may change and its report. Both know the `decor`
  category and its `{ defs, body }` shape, and neither edits CLAUDE.md any more.
- `svg-explorer` names variant files in camelCase, as every preset is. The animate
  skill no longer claims the product-card trigger phrase, and handles `skipped`.

### Fixed
- The product-card skill said SMIL does not run on GitHub. It does: an SVG shown
  through `<img>` (how GitHub serves a README image, via its camo proxy) runs CSS and
  SMIL animation but no script or interaction; an inline `<svg>` in the Markdown is
  stripped. The skill, its field guide and `docs/embedding-animated-svg.md` now say
  so; the kit still animates with CSS only, because reduced motion cannot stop SMIL.
- `smilSplines.easeOutBack` (`0.34 1.56 0.64 1`) is gone: SMIL `keySplines` values
  must lie in `[0,1]`, so an animation using it would have been ignored. The CSS
  `cssEasing.easeOutBack` stays. A test checks every SMIL spline is in range.

## [0.3.0] - 2026-11-27

### Theme: measure the loop, and remember what the user thought

Borrowed from [lemo-wake](https://github.com/lemomo-ai/lemo-wake): a quality bar
written from what was kept and redone, case cards with the hard part of each piece,
a history of verdicts, numeric loop QA with a contact sheet, and an environment doctor.

### Added
- `kit/qa-loop.mjs` (`scripts/qa-loop.mjs`, `npm run verify:loop`): seeks the SVG's
  clock (CSS and SMIL) across one whole loop, after any one-shot entrances, and checks
  the seam (FAIL when the last frame snaps back to the first; a fade such as
  `tl.dip()` passes), a nearly blank first frame, hard cuts and dead stretches (WARN).
  Writes a contact sheet whose last tile is the loop's start, and a JSON report.
- `kit/doctor.mjs` (`scripts/doctor.mjs`, `npm run doctor`): Node, `opentype.js`,
  `playwright-core`, a browser that actually starts, ffmpeg; `--fix` installs what
  the kit uses.
- `scripts/history.mjs` and `docs/history.jsonl`: every piece with its signature move,
  and the user's `keep` / `tweak` / `reject` with the reason.
- The animate skill's `references/taste.md` (the bar, each rule with its source) and
  `references/case-cards.md` (chan-cover, chan-monkey-live, project-card).
- CI: `test.yml` runs `npm test` (snapshots, determinism, the version check), parses
  every `.mjs`, and refuses files over 1 MB.

### Changed
- `chanmeng-svg-animate` asks once with defaults filled in (where it lives, size,
  palette), reads taste, case cards and recent history before planning, states a
  signature move and a swap test, runs `qa-loop`, and records the piece and verdict.
- `chanmeng-svg-verify` and `svg-verifier` run `qa-loop` and read the sheet before
  judging; a snapping seam fails rubric point 2.
- The product-card skill runs `doctor` before the first build and `qa-loop` in Verify;
  the kit's scripts share exit codes (0 ok, 1 failure, 2 usage, 3 environment).

### Fixed
- `capture-frames`: the first seek after load could paint the running animation
  instead of the requested second; a throwaway seek now settles it.
- The animate skill pointed at `references/lib-api.md` and
  `references/animation-principles.md`, which live in `docs/`.
- The cookbook still said a card should end on a frame about the work, which 0.2.0
  reversed.

## [0.2.1] - 2026-11-04

### Changed
- The README and the public page now lead with what the skill is for: animated promo
  cards for a project. The library detail moved to `docs/overview.md`.

### Added
- A plugin icon, `skills/.claude-plugin/icon.png`: the Chan Meng monkey on a Caldera palette
  colour, so plugin catalogs show it instead of a letter.
- CI runs `claude plugin validate --strict` on the plugin and the marketplace.

## [0.2.0] - 2026-10-31

### Theme: the product card becomes a skill anyone can install

The card method lived in a repo-bound guide written before the thirteen real cards
were redrawn, and `git clone` into a skills folder registered nothing. It now ships
as one self-contained skill through a plugin marketplace.

#### Added
- `skills/chanmeng-svg-product-card/`: the workflow, the current field guide, a kit
  API reference, a starter card, and `init-kit.mjs`, which copies the kit into a
  project so its cards rebuild without the skill.
- `.claude-plugin/marketplace.json` and `skills/.claude-plugin/plugin.json`. The plugin root is
  `skills/`, so the studio's Next.js dependencies do not count as the plugin's.
- `kit/check-card.mjs`: a static gate for the `<img>` sandbox, calibrated on thirteen
  real cards.
- `kit/shell.cjs`: the 1300 × 360 frame and an identity panel that refuses a fifth
  item, a long eyebrow or a sub-line that would wrap. `kit/drawing.cjs`: layer
  splitting for compiler output.

#### Changed
- The toolkit moved into the skill's `kit/`. `lib/text.js`, `lib/timeline.js`,
  `lib/media.js`, `scripts/capture-frames.mjs` and `scripts/film-stills.mjs` are shims,
  so every existing path still works.
- `docs/product-cards.md` is a pointer; the guide is the skill's `field-guide.md`,
  rewritten to the rule that a card carries no prose and no closing frame.
- `project-card` no longer ends on a frame about what ships: the stage types, renders
  and runs, and its finished state is the still frame. Snapshot updated.
- `chanmeng-svg-animate` hands product cards to the new skill instead of competing
  with it. `chanmeng-svg-verify` falls back to `capture-frames.mjs` when the
  chrome-devtools MCP is missing, instead of skipping visual verification.

#### Fixed
- `text`: a font with GSUB lookups opentype.js cannot run (Inter is one) crashed the
  build; it is now laid out glyph by glyph.
- `capture-frames`: tries Chrome, Edge, then Playwright's Chromium.

### Theme: product cards — a product at work in one SVG (2026-10-07)

Six animated project cards were built for a GitHub profile with hand-rolled
helpers. This release moves what they needed into the studio, so the next card
is a fork instead of a rewrite, and brings two field guides in with it. Every
change is additive: the existing snapshots are byte-identical.

#### Added — the product-card toolkit (orchestration modules, edited directly)

- `lib/text.js` — `createGlyphSet(fonts)`. Shared-glyph text: each glyph is
  outlined once into `<defs>` and placed with `<use>`, so paragraphs, code and UI
  text survive `<img>` at a few dozen paths per font. `text`, `measure`, `wrap`,
  per-glyph `fallback`, and `outlineTextElements` to rewrite the `<text>` of a
  foreign SVG (a chart, a compiler's drawing). `scripts/outline-text.mjs` stays
  for a single display string.
- `lib/timeline.js` — `createTimeline({ duration })`. Every rule on one loop;
  the finished frame is the base state. `on` / `span` / `until` visibility,
  `shift` (scene-relative keyframes reused through a negative delay), `cover`
  (text that types itself), `sequence`, `keyframes`.
- `lib/media.js` — `dataUri`, `filmStrip` (frames stepped with `steps()`, resting
  on the last), `crossfade` (stills fading over one another).

#### Added — presets

- `project-card` (card) — the reference 1300 × 360 card: identity panel, typed
  code, the character it describes, a closing still. Reuses `createJump`,
  `createShadowScale`, `createPixelCharacter`, `createGroundShadow`,
  `createPanel`, `createAccentSquare`, `composeScene`, palettes.
- `film-strip` (media) — the smallest film strip and cross-fade, with generated
  frames so it stays deterministic.

#### Added — scripts

- `scripts/film-stills.mjs` — stills or a frame strip out of a video (ffmpeg) as
  JPEG data URIs.
- `scripts/capture-frames.mjs` (`npm run verify:frames`) — timed captures through
  `<img>` on a light and a dark canvas, a decode check, and a reduced-motion
  check that loads the SVG as a document, because emulation does not reach
  `<img>`. `playwright-core` is a dev dependency for it.

#### Added — docs

- `docs/product-cards.md` — the field guide: the `<img>` sandbox, drawing in the
  product's own design system, producing the stage from the real thing, the
  techniques, weight, verification, and the mistakes already made.
- `docs/animating-a-mark.md` — the playbook from
  [chan-meng-logo](https://github.com/ChanMeng666/chan-meng-logo): CSS-only
  character animation on a frozen logo, its six failures and its verification
  harness.
- `docs/embedding-animated-svg.md` — what else is confirmed to work on GitHub
  (`<use>`, nested `<svg>`, data-URI images, inline delays, files of 600 KB), when
  to use a glyph set instead of one path per string, and how to test reduced
  motion.
- `/svg-animate` recognises product cards and mark animation and points at the
  two guides; `/svg-verify` gains a timed-capture step; the cookbook gains a
  product-card section.

#### Tests

- `tests/unit/toolkit.test.js` — 17 tests over the three modules. 121 tests pass.

### Theme: make chan-cover-level polish repeatable (2026-06-12)

Borrowed the transferable ideas from three reference projects
(`gradient-svg-generator` → palette library + animated gradients;
`css-tower-defense` → layered material + particle staggers; `tiny-yurts` →
layered `<g>` scene ordering + bouncy easing) and promoted chan-cover's bespoke
recipes into reusable lib capability. Every change is additive — the 7 original
snapshots are byte-identical; `chan-cover` is the frozen reference.

#### Added — theme & composition systems

- `lib/palettes.js` — curated theme system. 8 frozen palettes (`caldera` = the
  exact chan-cover brand tokens, plus `mono`/`midnight`/`sunset`/`nature`/
  `neon`/`pastel`/`ocean`). `getPalette()` / `listPalettes()`. Token shape
  `{ bg, bgAlt, ink, muted, accents[], line, dark }`; presets reference accents
  by index to stay portable. (NOT a primitive — data module, edited directly.)
- `lib/scene.js` — layer/scene composer. `composeScene({ layers, defs, style })`
  + `layer()`. Orders layers back-to-front and AUTO-NESTS a layer's static
  `transform` + animated `className` into two `<g>` levels (solves Gotcha 2
  mechanically). Sits below `composeSVG`. Covered by `tests/unit/scene.test.js`.

#### Added — primitives (via `/svg-add-primitive` / `lib-extender`)

- **motion (+6, now 21):** `createSpin`, `createPulse`, `createRipple`,
  `createOrbit`, `createParallaxDrift`, and `createParticleStagger`
  (seeded-deterministic field of drifts — promotes chan-cover's square array).
- **shapes (+5, now 16):** `createAccentSquare`, `createBadgeShape`,
  `createStar`, `createBurst`, `createPanel`.
- **decor (NEW category, 3):** `createDotGridBackground`, `createGradientWash`
  (optional SMIL `animate`), `createTextGleamClip` (clips to a `<path>` via
  `pathD` OR arbitrary markup via `clipContent`, e.g. a system-font `<text>`).
  These return `{ defs, body }` — the documented exception to "shapes return a
  string" — and pair with `composeScene` layers.
- **easing (+3):** `elastic`, `anticipate`, `bouncyCubic` (CSS-only; overshoot
  control points are invalid for SMIL `keySplines`).

#### Added — preset families (+15, palette-driven, via `composeScene`)

- Covers: **`brand-cover`** (the repeatable chan-cover successor — fork this),
  `gradient-cover`.
- Banners: `hero-strip`, `repo-hero`, `gleam-banner`.
- Logos/badges: `orbit-logo`, `pulse-mono-logo`, `spin-badge`.
- Loaders/backgrounds/characters: `dot-loader`, `ripple-loader`,
  `orbit-spinner`, `star-loader`, `accent-card`, `drift-field`, `bounce-char`.

All 22 presets verified in `<img>` (GitHub) mode via `svg-verifier`; `brand-cover`
graded "polished and ship-ready".

#### Changed

- Playground rebuilt: `/api/presets` now returns metadata `[{name,category,
  width,height,viewBox}]`; new `/api/palettes`; gallery groups by category and
  adds a light/dark preview toggle, a palette switcher, and per-card copy-embed.
- Presets carry an additive `category` field (no snapshot impact).
- Docs: `lib-api.md` (all new primitives + palettes/scene sections, count
  39 primitives), `CLAUDE.md` (index + map + rule 2), `embedding-animated-svg.md`
  (recipes→primitives, + Gotcha 6 SMIL/reduced-motion, Gotcha 7 no `--i`
  stagger), the svg-animate skill + `preset-cookbook.md` (palette + composeScene
  workflow + new-family recipes).

#### Notes

- `--i` CSS-custom-property stagger does NOT transfer to `<img>` mode → baked
  per-class `animation-delay` at build time instead (`createParticleStagger`).
- Animated gradient washes use SMIL (runs in `<img>`) but ignore
  `prefers-reduced-motion` — used only where subtle continuous motion is fine.

### Fixed

- **#1 — `motion.resetIdCounter()` now has an automated guard.** New
  `tests/unit/determinism.test.js` fails when any preset's `compose()` is
  non-deterministic across renders (the real symptom of a forgotten reset),
  plus a source guard that the reset precedes the first primitive. Resolves the
  v0.1.0 "enforced only by convention, no check" known issue.
- **#2 — `svg-verifier` handles chrome-devtools MCP outages gracefully.**
  Pre-flight: MCP unavailable → `VERDICT: pass` + a `Note:` that verification
  was skipped (no longer `fail`s on a missing browser, so the `/svg-animate`
  loop isn't stalled). Mid-task disconnect → grade the frames captured + a
  `Note:` flagging partial coverage; zero frames → skipped `Note:`, never a
  fabricated verdict. Mirrored into the `svg-verify` skill.

---

## [0.1.0] — 2026-06-03

First working release. End-to-end natural-language → animated SVG pipeline.

### Headline

A user types `做一个会跳的紫色机器人` in a Claude Code session inside this
repo. `/svg-animate` auto-triggers, forks a base preset, reuses 6 primitives,
writes `output/purple-robot-jumping.svg`, dispatches `/svg-verify` to score
it visually, iterates once on the verdict, and ships. All without the user
writing a line of SVG. **Validated in field test** — see _Validated_ below.

### Added

#### Layer 1 — `lib/` (deterministic code)

- `lib/composer.js` — `composeSVG()` + `escapeXml()` + `indent()`. Single
  source of truth for SVG assembly.
- `lib/easing.js` — `cssEasing` (9 named curves) + `smilSplines` (5 mappings).
- `lib/primitives/motion.js` — **10 primitives**: `createJump`, `createBob`,
  `createTalk`, `createWaveArm`, `createEarBounce`, `createShadowScale`,
  `createShadowPulse`, `createSoundWaveExpand`, `createFloatingNote`,
  `createVoiceRing`. Each returns `{ css, className }`.
- `lib/primitives/shapes.js` — **11 primitives**: `createGroundShadow`,
  `createPixelCharacter`, `createCodexCharacter`, `createCloudClipPath`,
  `createGradientStops`, `createLinearGradient`, `createRadialGradient`,
  `createMusicalNote`, `createSoundWaveArc`, `createSoundWaveArcRaw`,
  `createCharacterMouth`.
- `lib/primitives/filters.js` — **4 primitives**: `createDropShadow`,
  `createInnerDepth`, `createSoftGlow`, `createNoteGlow`.
- `lib/render-cli.js` — `node lib/render-cli.js <preset> [--out] [--opts]`.
- `lib/presets/{claudeJumping,claudeSpeaking,codexJumping,codexSpeaking}.js`
  — reverse-engineered from the 4 seed SVGs in
  `D:\github_repository\svg-animation\`.

#### Layer 2 — `CLAUDE.md` (always-loaded context)

157 lines. Five fixed sections: entry points, directory map, lib API name
index, workflow flow chart, critical rules.

#### Layer 3 — `.claude/skills/` (4 skills)

- `svg-animate` — main entry (177 lines + `references/preset-cookbook.md`).
- `svg-verify` — visual self-verification via chrome-devtools MCP
  (146 lines). `context: fork`, agent: `svg-verifier`.
- `svg-add-primitive` — gatekept lib extension (163 lines).
  `context: fork`, agent: `lib-extender`, `disable-model-invocation: true`.
- `svg-export` — SVGO + accessibility + ship (106 lines).

#### Layer 4 — `.claude/agents/` (3 subagents)

- `svg-verifier` — specialized chrome-devtools MCP visual grader. Returns
  ≤100-word verdict.
- `lib-extender` — restricted-tool extension of `lib/primitives/`. Refuses
  to add a primitive with no consuming preset.
- `svg-explorer` — parallel N-variant generation along one axis (timing /
  palette / style / energy).

#### Layer 5 — `docs/` (8 permanent reference files)

- `ARCHITECTURE.md` — six-layer onion + tool roles + engineering disciplines.
- `research-findings.md` — analysis of 3 source projects + Claude Code
  capability map (2026-06).
- `animation-principles.md` — 7 Disney principles applied to SVG, with the
  5-point verification rubric.
- `lib-api.md` — full opts tables for all 25 primitives.
- `sprint-2-skills.md` / `sprint-3-subagents.md` / `sprint-4-workflows.md`
  — design contracts for each layer.
- `extension-protocol.md` — 6 non-negotiable rules for safely growing the
  system.

#### Layer 6 — `agent-sdk-wrapper/` (productization scaffolding)

`README.md` + `src/index.ts.template`. Inactive by default. Activate only
when exposing this system as a programmatic API to non-Claude-Code callers
(Web UI, Figma plugin, VS Code extension, CI).

#### Infrastructure

- `package.json` — npm scripts: `dev`, `build`, `render`, `test`,
  `test:snapshot`, `snapshot:update`, `optimize`.
- `vitest.config.js` — node-env snapshot testing.
- `next.config.js` + `playground/` — Next.js preview server on port 3030,
  exposes `/api/svg?preset=<name>` and a grid preview at `/`.
- `tests/snapshot/presets.test.js` — auto-discovers all presets, asserts
  non-empty `<svg>` shell + byte-stable snapshot per preset.
- `.gitignore` — excludes `output/*.svg`, `node_modules/`, `.next/`.

#### Reference assets

- `ref/lottie-import-example.svg` — 2.4 MB Lottie/Bodymovin export sample
  preserved for future Lottie-import work.

### Validated

In a fresh Claude Code session at `D:\github_repository\svg-animation-studio\`:

```
> 做一个会跳的紫色机器人
```

Result observed end-to-end:

1. `/svg-animate` auto-triggered (description match worked).
2. Forked `claudeJumping` preset → wrote `purpleRobotJumping.js` (49 lines).
3. Reused 4 motion + 2 shape primitives + later added 1 filter.
4. Rendered `output/purple-robot-jumping.svg` (2939 → 3219 bytes).
5. `npm run test:snapshot` → 10/10 pass, 1 new snapshot written.
6. `/svg-verify` dispatched as `Agent` (initial flow), returned
   `tweak` verdict with 2 issues + 2 strengths in 1m50s / 45.9k tokens.
7. Iterated once: added `filters.createDropShadow` to address "flat purple"
   feedback.
8. Offered `/svg-export` as next step. ✓

### Decisions

Changes from the original plan worth recording for future archaeologists:

- **`svg-verify` skill: removed `disable-model-invocation: true`**
  Originally specified in `docs/sprint-2-skills.md`. Field test showed
  dmi blocked `/svg-animate → /svg-verify` programmatic dispatch. The
  description is specific enough to prevent inappropriate auto-triggering,
  and `context: fork` still isolates the screenshot context. Patch
  documented at the bottom of `docs/sprint-2-skills.md`.

- **More primitives than planned (25 vs. 15)**
  Sprint 1 originally targeted ~15 primitives. Reverse-engineering the
  4 seed SVGs surfaced legitimate extras: `createShadowPulse` (gentler
  companion to `createShadowScale`), `createLinearGradient` /
  `createRadialGradient` factories, `createSoundWaveArcRaw` (for exact-`d`
  parity). All used by at least one preset.

- **`agent-sdk-wrapper/` ships inactive**
  Sprint 4 originally implied a working SDK wrapper. Decided that wrapping
  unstable skills is premature. Ships as scaffolding with a clear activation
  checklist in its README.

### Known issues

- **Chrome MCP can disconnect mid-session.** Field test hit this during
  the verification re-loop. `svg-verifier` handles it gracefully: returns
  partial verdict + flags the disconnect rather than pretending to score.

- **Snapshot byte-stability depends on `motion.resetIdCounter()`**
  Every preset's `compose()` MUST call this as its first line. Currently
  enforced only by convention; no lint check. Adding one would catch
  drift from new contributors.

- **The Vitest deprecation warning** about CJS Vite Node API is cosmetic;
  no impact on test results.

### Deferred

Explicitly out of scope for this release:

- **Lottie / SMIL import.** Reference sample saved at
  `ref/lottie-import-example.svg`. Candidate toolchains documented in
  `docs/research-findings.md`.
- **Agent SDK wrapper activation.** Scaffolding only; see
  `agent-sdk-wrapper/README.md`.
- **GSAP runtime path.** Sister project if needed; doesn't belong here.
- **Rive integration.** Same reasoning.
- **Vercel / Cloudflare deployment.** Local Next.js dev is sufficient
  for the verification loop.

### Provenance

- Approved plan: `~/.claude/plans/svg-svg-svg-svg-reactive-thompson.md`
- Source projects studied (preserved as-is, NOT modified):
  - `D:\github_repository\svg-animation\` — 5 seed SVG files
  - `D:\github_repository\css-tower-defense\` — keyframe vocabulary pattern
  - `D:\github_repository\gradient-svg-generator\` — SVG composer pattern

### Stats

- **5 presets** (4 seeds + 1 field-test-grown)
- **25 primitives** (10 motion + 11 shapes + 4 filters)
- **4 skills**, **3 subagents**, **8 doc files**
- **10/10 snapshot tests pass**
- **30 plan tasks** completed
