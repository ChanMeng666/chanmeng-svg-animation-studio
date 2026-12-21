# CLAUDE.md

A composable SVG animation studio: a request becomes a preset in `lib/presets/`,
built from the primitives in `lib/primitives/`, rendered to `output/` and checked by
eye. The code is the map; this file holds only what the code does not tell you.
`/chanmeng-svg-animate` carries the workflow.

## Rules, and why

- **Assemble every `<svg>` document with `composeSVG` from `lib/composer.js`.** A
  hand-written `<svg>` string escapes the snapshot tests and the reduced-motion
  fallback that `composeSVG` appends.
- **Grow `lib/primitives/*.js` only through `/chanmeng-svg-add-primitive`.** That path
  keeps each primitive's conventions, a consuming preset, snapshot coverage and its
  `docs/lib-api.md` entry in step. The other `lib/` modules (`palettes`, `scene`,
  `easing`, `composer`, `text`, `timeline`, `media`) are not primitives: edit them
  directly.
- **A new preset reuses at least one existing primitive;** if none fits, add the
  primitive first. Reuse is what makes the library compound.
- **Run `npm test` after any `lib/` change.** The snapshots are the only regression
  guard. Run `npm run snapshot:update` only for a change you meant, and look at the
  affected presets again afterwards.
- **A new or changed public function goes into `docs/lib-api.md`, not into this
  file.** `docs/lib-api.md` is the API reference; listing names here only went stale.
- **No comments in `lib/` code unless the reason is not obvious** (a hidden
  invariant, a workaround, a performance trick). The names already say what it does.

## Facts the code does not show

- Most pieces end up in a GitHub README as `<img>`, which runs no script and loads no
  external font. A preview that only works inline gives a false pass:
  `docs/embedding-animated-svg.md`.
- `chanmeng-svg-product-card` (under `skills/`) is the one skill that installs on its
  own; the `.claude/skills/` ones serve this studio only. The plugin root is `skills/`,
  so the studio's `package.json` is not read as plugin dependencies. Keep the
  `version` in `.claude-plugin/marketplace.json` and `skills/.claude-plugin/plugin.json`
  equal to `package.json`.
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
