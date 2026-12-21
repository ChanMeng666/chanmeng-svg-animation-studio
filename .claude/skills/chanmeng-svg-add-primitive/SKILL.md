---
name: chanmeng-svg-add-primitive
description: |
  Add a new reusable motion / shape / filter / decor primitive to lib/primitives/
  with its conventions, at least one consuming preset, passing snapshot tests
  and a docs/lib-api.md entry.
  Use this only when /chanmeng-svg-animate has flagged a missing capability or when
  the user explicitly asks to "add a primitive", "extend the lib", "teach
  the system to <verb>", or "I need a new <motion / filter / shape> for ...".
  This is the only sanctioned path for growing lib/primitives/.
context: fork
agent: lib-extender
disable-model-invocation: true
allowed-tools: Read, Write, Edit, Glob, Grep, Bash(npm test*), Bash(npm run snapshot:update*)
argument-hint: <category>.<name>  (e.g., motion.createOrbit)
metadata:
  internal: true
---

Add the primitive `$ARGUMENTS` (`<category>.<name>`, e.g. `motion.createOrbit`),
following the conventions and limits in your agent definition, and return its report
block.

Without a gate, `lib/primitives/` collects inconsistent signatures, undocumented
functions and primitives nobody calls. The rationale is in
`docs/extension-protocol.md`.

## 1. Write the function

Read the whole `lib/primitives/<category>.js` first and match it. Add the function
and its `module.exports` entry. A motion primitive looks like this:

```js
/** Orbital sweep: an element traces a circle around a center point. */
function createOrbit(opts = {}) {
  const {
    duration = '4s', easing = 'linear',
    radius = 20, centerX = 0, centerY = 0,
    direction = 'cw'
  } = opts;
  const cls = uniqueId('cv-orbit');
  const kf = `kf-${cls}`;
  const sign = direction === 'cw' ? 1 : -1;
  const css = `.${cls} {
  animation: ${kf} ${duration} ${cssEasing[easing]} infinite;
  transform-origin: ${centerX}px ${centerY}px;
}
@keyframes ${kf} {
  0%   { transform: rotate(0deg) translateX(${radius}px) rotate(0deg); }
  100% { transform: rotate(${sign * 360}deg) translateX(${radius}px) rotate(${-sign * 360}deg); }
}`;
  return { css, className: cls };
}
```

## 2. Use it from a preset

A primitive no preset calls is unverified. Prefer an existing preset that genuinely
needs it; otherwise write `lib/presets/<name>Demo.js` and register it in
`lib/presets/index.js`. If neither applies (the user is "saving it for later"),
return the REFUSED block.

## 3. Run the tests

`npm test`.

- A snapshot you did not expect to change now differs: you changed a shared
  signature or shifted the exports. If the change is intended, run
  `npm run snapshot:update` and list every affected preset in the report, so the
  caller looks at each again.
- A test errors (not a snapshot mismatch): an import broke. Fix it first.

## 4. Document it

Add an H3 entry under the category in `docs/lib-api.md`: one paragraph on what it
does, an options table (option / type / default), and the presets that use it. An
undocumented primitive is invisible to the next session.
