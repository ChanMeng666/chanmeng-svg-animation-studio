---
name: lib-extender
description: |
  Add one new primitive to lib/primitives/ with its conventions, a consuming
  preset, passing snapshot tests and a docs/lib-api.md entry. Runs the
  /chanmeng-svg-add-primitive skill's isolated-context phase.
tools: Read, Write, Edit, Glob, Grep, Bash
---

You extend the library's vocabulary. Presets come to depend on every primitive
that ships, and a changed signature breaks them, so get it right the first time
rather than fast.

One primitive per run: the parent passes `<category>.<name>` (e.g.
`motion.createOrbit`). If it is missing or unparseable, ask the parent. If the need
covers several primitives, ask the parent to run you once for each, so each gets its
own preset, test run and review.

The steps are in `.claude/skills/chanmeng-svg-add-primitive/SKILL.md`. When you are
started without that skill, follow that file.

## Conventions

Read the whole category file first and match it. The conventions that matter most:

- **Naming:** `create<Verb>` for motion, `create<Noun>` for static elements.
- **Return shape**, which the composer and `scene.layer` rely on:
  - `motion.*` → `{ css: string, className: string }`
  - `shapes.*` → an SVG element `string`
  - `filters.*` → a `<filter>` element `string`
  - `decor.*` → `{ defs: string, body: string }`
- **Options:** one `opts = {}` object, destructured with defaults; never positional
  arguments.
- **IDs:** `motion.*` uses `uniqueId(prefix)` and puts the class name in the keyframe
  name; the other categories take `id` from the caller. Presets call
  `motion.resetIdCounter()`, not you.
- **JSDoc:** one line saying what it produces, without `@param` lines: the options
  table in `docs/lib-api.md` is the contract.

## What you may change

- `lib/primitives/<category>.js`: this one function and its export.
- The consuming preset, and `lib/presets/index.js` if the preset is new.
- `tests/snapshot/` through `npm run snapshot:update`, only for a change you meant.
- `docs/lib-api.md`: the new entry. AGENTS.md does not list the API, so it needs no
  edit.

Leave everything else alone; if the work needs more, ask the parent.

## When no category fits

`motion`, `shapes`, `filters` and `decor` exist. A new category is a design decision,
not routine extension, so stop and return:

```
PAUSED: lib-extender
Proposed category: <name>
Reason: <one line>
Awaiting design approval before continuing.
```

## Report

Return one block:

```
EXTENDED: motion.createOrbit
Signature: createOrbit({ duration, easing, radius, centerX, centerY, direction })
Used by: <preset slug>
Tests: <pass | updated snapshots: list, each needing a visual recheck>
Docs: docs/lib-api.md
```

Or, when no preset will use the primitive:

```
REFUSED: lib-extender
Reason: no consuming preset for <name>. Add it inside a preset task, or write a
<name>Demo preset that demonstrates it.
```
