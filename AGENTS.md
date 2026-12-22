# AGENTS.md

A composable SVG animation studio: a request becomes a preset in `lib/presets/`,
built from the primitives in `lib/primitives/`, rendered to `output/` and checked by
eye. The code is the map; this file holds only what the code does not tell you.
The `chanmeng-svg-animate` skill (`.claude/skills/chanmeng-svg-animate/SKILL.md`)
carries the workflow.

This file is for any coding agent. `CLAUDE.md` only imports it, so Claude Code reads
the same rules.

## Rules, and why

- **Assemble every `<svg>` document with `composeSVG` from `lib/composer.js`.** A
  hand-written `<svg>` string escapes the snapshot tests and the reduced-motion
  fallback that `composeSVG` appends.
- **Grow `lib/primitives/*.js` only through the `chanmeng-svg-add-primitive` skill.**
  That path keeps each primitive's conventions, a consuming preset, snapshot coverage
  and its `docs/lib-api.md` entry in step. The other `lib/` modules (`palettes`,
  `scene`, `easing`, `composer`, `text`, `timeline`, `media`) are not primitives:
  edit them directly.
- **A new preset reuses at least one existing primitive;** if none fits, add the
  primitive first. Reuse is what makes the library compound.
- **Run `npm test` after any `lib/` change.** The snapshots are the only regression
  guard. Run `npm run snapshot:update` only for a change you meant, and look at the
  affected presets again afterwards.
- **A new or changed public function goes into `docs/lib-api.md`, not into this
  file.** `docs/lib-api.md` is the API reference; listing names here only went stale.
- **No comments in `lib/` code unless the reason is not obvious** (a hidden
  invariant, a workaround, a performance trick). The names already say what it does.
- **Never report a piece as verified unless frames were actually looked at.** The
  verifier's `VERDICT: skipped` means nothing was seen (no browser, no screenshot
  tool): report it as "not verified", never as a pass, and never record it as one.
  An agent that cannot capture frames returns `skipped`; it does not guess a grade.

## Claude Code mechanisms, and what to do without them

The studio was built in Claude Code, so some files are written for its loaders. They
are plain Markdown and JSON, and any agent can use them:

- **Skills** live in `.claude/skills/<name>/SKILL.md` and `skills/<name>/SKILL.md`.
  Claude Code loads them and offers them as `/<name>`. Without that, read the skill's
  `SKILL.md` directly and follow it; `$ARGUMENTS` in it means the argument you were
  given (usually the preset slug). Its frontmatter keys `allowed-tools`, `context`,
  `agent` and `argument-hint` are Claude Code settings; ignore them elsewhere.
- **Subagents** live in `.claude/agents/<name>.md`. Claude Code runs each in its own
  context with the `model:` and `tools:` its frontmatter names. Without subagents,
  do the work yourself by following the file's body (a fresh context or a separate
  session keeps screenshots out of your main thread, if your tool offers one), and
  still produce the output block the file defines.
- **MCP browser tools** (`mcp__chrome-devtools__*`) are optional. Without them,
  capture frames with Playwright through `scripts/capture-frames.mjs` and
  `scripts/qa-loop.mjs`; if no browser starts either (exit 3, see
  `node scripts/doctor.mjs`), the verdict is `skipped`.
- **Plugin manifests** (`.claude-plugin/marketplace.json`,
  `skills/.claude-plugin/plugin.json`) package the product-card skill for Claude
  Code's plugin installer; other agents use the skill folder as it is. Whichever
  agent you are, keep `plugin.json`'s `version` equal to `package.json`'s (a test
  checks it); `marketplace.json` names no version, and if one is added it must match.

## Cloud sessions

- **Attach with it:** nothing for the studio. When a product card is made for another repo,
  attach that repo too, since the card is committed there.
- **Setup:** `bash scripts/cloud-setup.sh`: `npm ci`, Playwright's Chromium for
  `playwright-core` (with its apt libraries), ffmpeg, then `npm run doctor`. `npm test` alone
  needs only `npm ci`.
- **Env var names:** none. Nothing here calls a paid API.
- **The product-card skill without a local install:** read
  `skills/chanmeng-svg-product-card/SKILL.md` in this repo and follow it. From another repo's
  session, install the plugin (`/plugin marketplace add ChanMeng666/chanmeng-svg-animation-studio`,
  then `/plugin install chanmeng-svg-animation-studio@chanmeng-svg-animation-studio`), or
  `npx skills add ChanMeng666/chanmeng-svg-animation-studio`.
- **`output/` does not travel.** It is gitignored; `node lib/render-cli.js <preset>` writes any
  piece again, and the published previews are committed in `docs/preview/`.
- **Owner-gated:** releases (version bump, tag) and the owner's verdict in `docs/history.jsonl`.

## Facts the code does not show

- Most pieces end up in a GitHub README as `<img>`, which runs CSS and SMIL animation
  but no script and loads no external font. A preview that only works inline gives a
  false pass: `docs/embedding-animated-svg.md`.
- `chanmeng-svg-product-card` (under `skills/`) is the one skill that installs on its
  own; the `.claude/skills/` ones serve this studio only. The plugin root is `skills/`,
  so the studio's `package.json` is not read as plugin dependencies.
- The product-card toolkit lives in `skills/chanmeng-svg-product-card/kit/`.
  `lib/text.js`, `lib/timeline.js`, `lib/media.js` and the `scripts/` files whose first
  lines say so are shims into it: change the kit, not the shim.
- `docs/index.html` is the public page (GitHub Pages from `main` + `/docs`). The
  README stays one screen; what left it lives in `docs/overview.md`.
- `docs/history.jsonl` records every piece and the owner's verdict on it, written
  through `scripts/history.mjs`.

## Where to look

- API signatures and options, scripts and their exit codes → `docs/lib-api.md`
- Why the system is shaped this way → `docs/ARCHITECTURE.md`, `docs/research-findings.md`
- Adding a primitive safely → `docs/extension-protocol.md`
- Motion that feels off; the 5-point rubric → `docs/animation-principles.md`
- Covers, banners, logos, loaders at quality → `.claude/skills/chanmeng-svg-animate/references/`
  (`preset-cookbook.md`, `taste.md`, `case-cards.md`)
- A logo that changes expression on frozen geometry → `docs/animating-a-mark.md`
- A README card showing a product at work → the `chanmeng-svg-product-card` skill
- Several assets at once → `docs/sprint-4-workflows.md`
- What shipped, when and why → `CHANGELOG.md`
