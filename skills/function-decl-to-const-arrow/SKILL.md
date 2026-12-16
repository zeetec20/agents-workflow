---
name: function-decl-to-const-arrow
description: "Byte-preserving codemod that converts every function declaration in a JS/JSX tree to a const arrow function, plus the biome rule that enforces it and the format/verify loop. Use when a repo (or a lint rule) requires const arrow functions everywhere."
---

# function declaration → const arrow, byte-preserving

## When

A repo convention (or a new lint rule) requires every function/component to be
`const Name = (args) => {}` — no `function` keyword declarations. Also use the
biome section below when you only need the *enforcement* half.

## Why not text replace or ast-grep

- `sed`/regex can't find the matching closing brace of a multi-line body.
- `xd://ast_edit` (ast-grep) **collapses the whole body onto the signature line**
  and loses blank lines/comments between statements — not byte-preserving. It
  also produces overlapping matches when both `function $N` and
  `export function $N` are in the same ops list (`Apply failed: Overlapping
  replacements detected`), so each variant needs its own call anyway.

## Recipe: acorn + range edits

`acorn` and `acorn-jsx` are almost always already in `node_modules` (transitive
dep of vite/eslint/webpack). Do **not** add them to `package.json` — run the
script from the repo root so Node resolves them, and delete the script after.

```js
import { readFileSync, writeFileSync } from "node:fs";
import { Parser } from "acorn";
import jsx from "acorn-jsx";

const JsxParser = Parser.extend(jsx());
// walk the AST generically; collect every FunctionDeclaration (nested ones included)
// for each node:
//   prefixStart = node.start, or parent.start when parent is
//                 ExportDefaultDeclaration / ExportNamedDeclaration
//   edits.push({start: prefixStart, end: node.id.start,
//               text: isDefault ? "const " : isNamedExport ? "export const " : "const "});
//   edits.push({start: node.id.end, end: node.id.end,
//               text: node.async ? " = async " : " = "});   // `async` goes AFTER `=`
//   edits.push({start: node.body.start, end: node.body.start, text: "=> "});
//   edits.push({start: node.body.end - 1, end: node.body.end, text: "};"});
// then append `export default Name;` at EOF for default exports.
```

Rules that matter:

- Touch **only** the prefix (up to the name) and the final `}`. Everything else —
  params, defaults, destructuring, comments, indentation, blank lines — stays
  byte-identical.
- `async` must land after `=` (`const f = async (a) => {}`), not before the name.
  Inserting at `node.id.end` is the easy way to get this wrong:
  `const excelFormatasync (...)`.
- `node.id.start` is the name; `parent.start` is the `export` keyword. Replacing
  `[parent.start, node.id.start)` keeps `export`/`export default` out of the
  leftover.
- **Guard `node.generator`.** A generator (`function* gen() {}`) has no arrow
  equivalent — an arrow body is not a generator body, so the range edit would
  emit `const gen = () => { yield x; }`, which is a `SyntaxError`. Skip the node
  (and report it) rather than converting it. There is no byte-preserving arrow
  form for a generator; if a repo has one, leave it and carve an exception in
  the lint rule.
- **Guard `node.id === null`.** `export default function () {}` is a valid
  anonymous declaration, and `node.id.start` / `node.id.end` throw
  `TypeError: Cannot read properties of null`. Detect it and throw a *named*
  error (`anonymous FunctionDeclaration at line N — needs a name before
  conversion`) instead of producing half-edited output. The same applies to
  `export default async function () {}`.
- `FunctionExpression` (e.g. `memo(function Inner(props) {...})`) is NOT a
  declaration and must be left alone — an arrow there drops the React DevTools
  display name.
- Apply edits sorted **descending by start** so earlier offsets stay valid.
- Skip generated files (`vfs_fonts.js`, `routeTree.gen.js`, anything in the
  linter's `files.includes` ignore list).
- Check for a pre-existing `export default X;` before appending a second one.
- Back up first (`cp -R src /tmp/src-before`) and audit the diff:
  every removed line must match `^\s*(export default |export |)(async )?function NAME`
  (plus bare `}`/`) {`/`} = {}) {` continuations) and every added line must match
  `^\s*(export const |const )NAME = (async )?\(` (plus `};`/`=> {` continuations).
  Anything else means the ranges are wrong.

Both guards are cheap pre-flight greps before you write the script at all:

```bash
grep -rn 'function\*' src            # any hit: those nodes must be skipped
grep -rn '^export default function'  # any hit: those nodes have no id
```

## Enforce it with biome

```json
"linter": {
  "enabled": true,
  "rules": {
    "nursery": {
      "useConsistentFunctionStyle": {
        "level": "error",
        "options": { "style": "expression", "allowArrowFunctions": true }
      }
    }
  }
}
```

Verified on biome **2.5.15**: the rule is in the **`nursery`** group (not `style`)
and the option key is **`style`** (not `functionStyle`). It flags
`function foo() {}` and `export function foo() {}`. It does **not** flag
`export default function`, object/class shorthand methods, generators, or
`memo(function Name(){})` — cover those with a written rule plus
`grep -rn '^export default function' src`.

Confirm the rule is actually live by linting a scratch file that contains
`function foo() { return 1; }` — if it reports nothing, the key/group name is
wrong.

## Verify loop (static, no build/dev server)

1. `biome lint <dir>` — zero diagnostics. Watch for
   `lint/correctness/noInvalidUseBeforeDeclaration`: `function` hoists, `const`
   does not, so a same-scope use above the declaration now breaks. Fix by moving
   that one `const` above its first use, never by reverting to `function`.
2. `grep -rn '^function \|^export function \|^export default function ' <dir>`
   → empty (except the documented `memo(function ...)` exception).
3. `biome format <dir>` (check-only, read-only). The conversion **will** make
   some files format-dirty: signatures that were multi-line as
   `export default function LongName({\n  a,\n  b,\n}) {` now fit on one line as
   `const LongName = ({ a, b }) => {`, and the formatter wants them collapsed.
   Run `biome format --write` on exactly the reported files, then re-check.
4. Module-level TDZ sweep: `grep -rnE '^[A-Za-z_$][A-Za-z0-9_$.]*\(' <dir>` —
   any top-level call to a helper declared later in the same module is a real
   runtime break that lint may miss.

## Adjacent trap: lint does not resolve imports

After any move/rename sweep that rides along with the conversion, `biome lint`
staying clean proves nothing about import paths — it never resolves them. Add a
resolver pass: walk every `.js`/`.jsx`, match **specifier-anchored**
`from "…"` / `import("…")` / `require("…")` (a bare `"\.[^"]*"` regex also
rewrites CSS class strings such as `".leaflet-container"`), and assert each
relative target exists.
