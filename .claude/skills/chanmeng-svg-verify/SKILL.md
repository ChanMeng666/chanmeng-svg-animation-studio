---
name: chanmeng-svg-verify
description: |
  Visually verify a rendered SVG animation by opening it in chrome-devtools
  MCP (or capturing frames with Playwright when MCP is missing), and scoring it
  against the 5-point quality rubric.
  Invoke this immediately after `/chanmeng-svg-animate` writes an output, or whenever
  the user asks "is this animation good?", "how does it look?", "verify the
  motion", or "check the SVG visually". Run before declaring an animation
  complete. Returns a short verdict block and keeps screenshots out of the
  calling thread.
context: fork
agent: svg-verifier
allowed-tools: Read, Bash(npm run dev*), Bash(npm run render*), Bash(curl*), Bash(node scripts/*), mcp__chrome-devtools__*
argument-hint: <preset-slug>
metadata:
  internal: true
---

Verify the preset `$ARGUMENTS` and return the verdict block, scored with the rubric
your agent definition gives (`.claude/agents/svg-verifier.md`). The calling thread
sees only that block. In Claude Code this runs as the `svg-verifier` subagent; any
other agent reads that file and this one and follows them in its own context.
`$ARGUMENTS` is the preset slug.

The verdict is one of `pass`, `tweak`, `fail` or `skipped`. `skipped` means nothing
was seen, so the piece is **not verified**; it is never a pass.

If `$ARGUMENTS` is empty, return `VERDICT: fail` with
`Usage: /chanmeng-svg-verify <preset-slug>`.

## 1. Get frames

**With chrome-devtools MCP** (probe with `mcp__chrome-devtools__list_pages`):

- Make sure the preview server answers:
  `curl -s -o /dev/null -w '%{http_code}' http://localhost:3030/api/presets`.
  If not 200, start `npm run dev` in the background and wait up to 30 s for "Ready".
  If it never comes up, that is a `fail`.
- Open `http://localhost:3030/api/svg?preset=$ARGUMENTS` with
  `mcp__chrome-devtools__new_page`. A non-2xx status or an error on the page is a
  `fail` with the one-line cause.
- Take five screenshots spread across the longest animation duration in the inline
  `<style>` (about 0.1 s apart for a 0.5 s loop), without `filePath`.

**Without MCP** (tools absent, or the probe errors): render with
`npm run render $ARGUMENTS` if `output/$ARGUMENTS.svg` is missing, then capture with
Playwright and grade the PNGs as usual:

```bash
node scripts/capture-frames.mjs output/$ARGUMENTS.svg --at=0.4,1.2,2,3,4 --out=output/frames
```

If that cannot start a browser either (exit 3), or you cannot run a shell or a
browser at all, the verdict is `skipped`. Do not grade from the source instead.

## 2. Measure the whole loop

```bash
node scripts/qa-loop.mjs output/$ARGUMENTS.svg
```

Five frames cannot see a loop's seam or rhythm; this seeks the SVG's own clock
across one loop. `FAIL loop seam` (the last frame snaps back to the first) fails
rubric point 2. `WARN` lines (nearly blank first frame, hard cut, dead stretch) are
often on purpose: raise one only if the frames show it hurts. Read
`output/frames/$ARGUMENTS-sheet.png`, the loop in tiles whose last tile is the start
again. Exit 3 means no browser: go on with the MCP frames and say nothing about the
seam.

## 3. If it will be embedded (README, GitHub, any `<img>`)

The `/api/svg` page renders the SVG inline, where external fonts load, scripts run
and every CSS feature works. Inside `<img>` none of that holds, so an inline-only
check gives false passes. Also check it as an image:

- Open a small same-origin host page next to the SVG:
  `<body><img src="<slug>.svg" width="..."></body>` as a `file://` HTML file. A
  `setContent` page with a `file://` src is blocked cross-origin and shows a broken
  image that is a test artifact, not a failure.
- Confirm `img.naturalWidth > 0`.
- Look for the `<img>`-only failures: text in the wrong font (external fonts do not
  load; outline text at build time, `docs/embedding-animated-svg.md`), and nothing
  moving (the motion depends on script; CSS `@keyframes` and SMIL both run in `<img>`).
- For a one-shot reveal, reload before each timed screenshot so it restarts at t=0.

Report any inline-versus-`<img>` difference: it is the most common reason a verified
animation looks broken once embedded.

## 4. If it runs on a timeline (a product card, a multi-scene piece)

Frames a tenth of a second apart cannot judge a 40-second piece. Capture one time
inside each scene and the last second:

```bash
node scripts/capture-frames.mjs output/$ARGUMENTS.svg --at=<times>
```

It writes one PNG per time on a light and a dark canvas, confirms the image decoded,
and exits non-zero if the reduced-motion picture still moves. Per scene, check: is
the caption readable, is anything clipped or overlapping, does a cover or pan run
past its container, is the reduced-motion still a complete picture someone would
choose. Score against `skills/chanmeng-svg-product-card/references/field-guide.md`
§ 7 as well as the rubric.
