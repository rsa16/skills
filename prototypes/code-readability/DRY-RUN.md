# Dry run: code-readability prototype on a real draft-heavy file

Throwaway prototype for map #53, ticket #59. This whole branch is disposable; nothing here is production.

## Draft skill prompt

- [SKILL.draft.md](SKILL.draft.md): rough skill prompt from the settled shape (#55), rubric (#56), and workflow (#57). Working name `code-readability`; naming, description, and placement are still open in #60.
- [RUBRIC.draft.md](RUBRIC.draft.md): the 23-entry rubric reference that the draft skill points to.
- [target/home.js](target/home.js): snapshot of the dry-run target with the Firebase config values redacted. Source: `C:\Users\rehanA\projects\se2627\unit-3-databases\3-2-firebase\js\home.js` (public class repo `HTHS-SE/se2627`, working tree had uncommitted draft edits on 2026-12-23).

## Dry-run setup

- **Mode**: file or area. User named one file with draft residue.
- **Target**: `unit-3-databases/3-2-firebase/js/home.js`, 173 lines, loaded as `type="module"` with `defer` from `home.html`.
- **Context read**: `home.html` (element ids used by the script), `js/register.js`, `js/signIn.js` (sibling conventions), repo root (`README.md` only, no `package.json`).
- **Repo tooling found**: none. No formatter, linter, test runner, or documented coding standard. `README.md` is one line.
- **Baseline state**: target file modified in the working tree (`git diff` shows 123 insertions, 12 deletions against the committed skeleton). The file itself is a work-in-progress class exercise, not a finished feature.

## Findings report (what the draft skill produced before any edit)

Ordered by reading impact.

### F1. Click handlers look scoped inside `window.onload` but are top-level

- **Location**: `home.js:131-172` (closing brace of `window.onload` is at line 130)
- **Rubric entry**: Ordering and grouping by cohesion (#11), stretched; see friction 2
- **Reading obstacle**: lines 134-172 are indented two spaces as if inside `window.onload`, but they are at module top level. A reader assumes the handlers are wired during load; they are wired at module evaluation, and the indentation hides where the `onload` function actually ends.
- **Clearer alternative**: either move the handler registrations inside the `window.onload` callback (or a named `init()`), or unindent them to top level so the scope is honest.
- **Proposed step**: group handler wiring into a named function or move it into the load callback.
- **Risk**: moving attachment from module evaluation to the load event can change timing; modules with `defer` run after parsing and before the load event. Marked uncertain; needs a manual browser check.

### F2. Dead `getData` stub and unused imports

- **Location**: `home.js:81-86`, `home.js:6`
- **Rubric entry**: Unused surface (#1) / Draft debris (#23)
- **Reading obstacle**: `getData(userID, year, month, day)` only assigns four DOM elements to unused locals and returns undefined. It suggests a single-datum read exists, but the `get` handler at line 158 never calls it and only resets dropdowns.
- **Clearer alternative**: delete `getData` and the unused `get, child, remove` imports; track the unfinished read feature outside the source file.
- **Proposed step**: verify references by search, then delete the function and the unused imports.

### F3. Placeholder comment blocks for unimplemented features

- **Location**: `home.js:89-99`, `home.js:168-172`
- **Rubric entry**: Draft debris (#23)
- **Reading obstacle**: empty banners ("Get a month's data set", "Add a item to the table of data", "Delete a day's data from FRD", "Get a data set function call", "Delete a single day's data function call") promise features that are absent, and make the file read as broken rather than unfinished.
- **Clearer alternative**: delete placeholders from the source; keep unfinished-feature notes in an issue or task list.
- **Proposed step**: delete empty placeholder section comments.
- **Risk**: the file is an in-progress class exercise, so the author may want these as a checklist. Confirm intent at the approval gate.

### F4. Restating comments, decorative dividers, and misleading banners

- **Location**: `home.js:1-2`, `23`, `30`, `53`, `67`, `80`, `89-100`, `108`, `117`, `132-133`, `145`, `157`
- **Rubric entry**: Comments explain why, not what (#21) and Stale or unverified comments (#22)
- **Reading obstacle**: decorative divider banners restate what the next line already says ("Initialize Firebase and Firebase Auth", "Update data in database"), the line 30 banner has a typo ("Name'Name"), and the line 80 banner promises "Get a datum" above a no-op function. The noise hides the two useful why-comments (`Sign-out function...` at 37-38, `Must be an async function...` at 90-91, which explains a real constraint).
- **Clearer alternative**: delete the decorative dividers and restating banners; keep the two why-comments and the sign-out explanation.
- **Proposed step**: delete restating comments and decorative dividers.
- **Risk**: `register.js` and `signIn.js` use the same divider template, so this may be the course's surrounding style. See friction 3.

### F5. `setData` and `updateData` duplicate the same body

- **Location**: `home.js:54-78`
- **Rubric entry**: Duplication (#13)
- **Reading obstacle**: the two functions are identical except for the Firebase call (`set` vs `update`) and both alert the same success message. A reader must diff them to find the one meaningful difference.
- **Clearer alternative**: one shared write helper that takes the operation, with `setData` and `updateData` kept as thin named entry points if their names carry meaning, or callers pass the operation directly.
- **Proposed step**: extract shared success and error handling into one helper, leaving the `set` and `update` call sites explicit.
- **Risk**: thin wrappers named after distinct operations (`set` overwrites, `update` patches) may be clearer left separate; borderline finding.

## Dropped observations (noise control)

These candidates were cut from the findings list by the contract or by the rubric:

- `let` instead of `const` for DOM references (`home.js:24-27`): tooling (lint rule) territory, no linter configured. Tooling gap, not a finding.
- Missing semicolons and inconsistent spacing (`home.js:5,6,34,46,48,63,77`): formatter territory, no formatter configured. Tooling gap, not a finding.
- `configureLink(link, text, href, linkClass, colorClass)` five positional args (`home.js:109-114`): a data-clump candidate, but `link` plus two class strings are always paired and only two call shapes exist; replacing it with an options object would add indirection. Observation only, dropped.
- Hardcoded Firebase client config (`home.js:8-16`): not readability, belongs to configuration and security review; also public web client config. Not counted.
- `currentUser.uid` in the set and update handlers without a null guard (`home.js:139`, `151`): a real bug when logged out, but it changes behavior, so it goes to "not fixed here", not the editable list.
- `JSON.parse(storage.getItem("user"))` can throw if the key is absent (`home.js:34`): behavior bug, not fixed here.
- The success alert says "Data stored successfully!" for update too (`home.js:74`): wording bug, behavior change, not fixed here.
- `let dayVal` etc. unused inside `getData` (`home.js:82-85`): subsumed by F2.

## Tooling gaps / convention conflicts

- No `package.json`, formatter, linter, or tests in the target repo. `README.md` is one line. Mechanical cleanup nits are skipped and reported here rather than hand-fixed.
- Sibling files (`register.js`, `signIn.js`) use the same decorative divider comments as `home.js`; no documented standard confirms them. Not suppressed, but flagged on F4.

## Not fixed here

- `currentUser.uid` dereferenced without a null check in set and update handlers (`home.js:139`, `151`).
- `JSON.parse(storage.getItem("user"))` without a guard (`home.js:34`).
- Wrong success text on update (`home.js:74`).
- `get` handler reads year, month, day and throws them away, only resetting the wrong dropdowns (`home.js:158-166`).

## Workflow friction observed

1. **No checks or tests means the apply loop cannot run green-to-green.** Step 5 assumes a baseline, relevant tests, and a final suite. This repo has none. The only verifiable steps here are a syntax check (`node --check`) and manual browser clicks. Comment-only and dead-code deletions are safe; F1 (moving handler wiring) is not verifiable without a manual browser check.
2. **Rubric gap: misleading block placement.** F1 is genuinely a readability problem, but none of the 23 entries cleanly owns "statements indented under a closed block, or top-level side effects disguised as init". Mapping it to #11 (ordering and grouping) is a stretch; mapping it to #23 (draft debris) would over-claim. Since the contract requires a named rubric entry, the agent must either stretch an entry or drop a real finding.
3. **Repo-convention override is ambiguous for undocumented sibling style.** The rubric says a documented repo standard wins and to match surrounding conventions. Here there is no documented standard, but every file in the lesson uses decorative dividers. The agent had to guess whether to suppress F4.
4. **Dirty working tree is itself the draft.** The target file is modified and uncommitted, and the user pointed at the whole file, not the diff. File mode was right, but the report should state the baseline and flag draft-residue findings as "confirm intent", because deleting in-progress placeholders is exactly what the gate must check.
5. **The `not fixed here` list earned its place.** Four real bugs surfaced during scanning and stayed out of the editable list cleanly. The boundary held without softening the rubric.
6. **Rubric reference load is acceptable but not small.** `RUBRIC.draft.md` is roughly 1,500 words. Only 6 of 23 entries fired (1, 11, 13, 21, 22, 23). One read was enough to run the pass; no navigation friction.
7. **Duplication finding on thin API wrappers is borderline.** F5 may be rejected at the gate; two named one-call wrappers around distinct operations (`set` vs `update`) are often clearer than a shared helper. The rubric could say so explicitly.
8. **Approval gate was not exercised with a human.** This dry run stopped at the findings report; the human reaction is the point of the prototype. The gate itself worked as a shape (no edits made).

## Suggested adjustments

- A1 (workflow, #57): add a no-tooling fallback. When the repo has no checks or tests, say so in the report, run whatever syntax check exists, prefer findings whose behavior risk is none, and list manual verification steps for everything else instead of claiming a green loop.
- A2 (rubric, #56): give misleading block placement or scope an explicit owner, either broaden #11 to cover "block placement and scope honesty" or add a short entry under local structure. Also consider draft debris covering "indented as if scoped inside the wrong block" so the contract has a named entry for F1.
- A3 (rubric, #56): sharpen the convention rule: documented standard (AGENTS.md, README, config) overrides and suppresses; consistent undocumented sibling style is soft evidence, reported on the finding, and the human settles it at the gate.
- A4 (workflow, #57): on a dirty target, record the uncommitted baseline in the report and tag draft-residue findings with a confirm-intent risk so the approval gate asks whether the placeholder is in progress.
- A5 (rubric, #56): add one line to #13 saying named thin wrappers over distinct primitive operations (for example overwrite vs patch) are not duplication when collapsing them hides which operation runs.
- A6 (shape/placement, #60): the two-file layout (short `SKILL.md` plus rubric reference) worked; keep it. The rubric's entry names were enough for the report; no inline index needed.
- A7 (human reaction, #60 and #56): name maintainability explicitly. The first draft claimed only "readability" even though the map destination says "readability and maintainability" and the rubric already carries code-level maintainability entries (unused surface, speculative generality, duplication, change coupling, draft debris, one job per function, accreted simplification). The revised draft description and opening name both, and draw the boundary: code-level maintainability is in scope through the readability lens; module and architecture-level maintainability stays with `codebase-design` and `/improve-codebase-architecture`. The revised draft does not claim the skill produces architecture-level maintainability.

## Human reaction (HITL)

Accepted with one change: the prototype leaned entirely on readability and never named maintainability, even though the map destination covers "human readability and maintainability". The draft skill, rubric scope rule, and this report were revised for A7 before publishing the verdict.

## Verdict

The draft skill produced 5 contract-shaped findings from a 173-line draft file, with 2 clear real catches (F2 dead stub and unused imports, F3 placeholder sections), 2 solid catches with a convention or intent caveat (F4 comments, F5 duplication), and 1 real catch with a rubric-ownership gap (F1). Noise was controllable through the observation rule and tooling skip. The largest gap is applying changes in a repo with no checks or tests, followed by the rubric gap for misleading block placement.
