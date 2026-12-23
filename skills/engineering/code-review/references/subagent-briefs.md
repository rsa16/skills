# Sub-agent briefs

Use these in step 6. Give each axis its own call, and do not hand a sub-agent the other axis's material.

## Shared preamble

Both prompts carry:

- The mode, the diff command (or working-tree diff commands), and the commit list.
- The evidence rules from step 2: inspect the diff, callers, and tests; do not trust the implementer's summary.
- The finding contract from step 5 verbatim: the six fields, the severity definitions, the actionable-only rule, the no-invention rule, and the generated-tests rule.

## Standards sub-agent prompt

Additional material: the list of standards-source files found in step 4.

Brief: "Report, per finding, every place the diff violates a documented standard: cite the standard (file + the rule). Documented-standard breaches can be hard; judgement calls stay labelled as possibilities, and a documented repo standard always overrides. Skip anything tooling enforces. Code-level readability and draft-residue findings are out of scope here: they belong to the `code-readability` skill as a separate pass. Give severity, file and line or a narrow range, the defect, a concrete failure scenario, why existing tests miss it, and a focused correction. Report only actionable findings; if there are none, say so. Do not invent findings. Order findings by severity."

## Spec sub-agent prompt

Additional material: the path or fetched contents of the spec, or the ticket acceptance criteria when no spec exists.

Brief: "Report: (a) requirements the spec or acceptance criteria asked for that are missing or partial; (b) behaviour in the diff that wasn't asked for (scope creep); (c) requirements that look implemented but where the implementation looks wrong. Quote the spec or ticket line for each finding. Give severity, file and line or a narrow range, the defect, a concrete failure scenario, why existing tests miss it, and a focused correction. Report only actionable findings; if there are none, say so. Do not invent findings. Order findings by severity. If no spec or acceptance criteria exist, state that conformance cannot be judged and name what is missing; do not omit the axis."

If no spec and no acceptance criteria exist, the Spec sub-agent still runs and returns the explicit "cannot be judged" verdict.
