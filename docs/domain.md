# Domain rules

Invariants that constrain the skills in this library. Each entry can be checked, names the scenario that exposed it, and cites the issue that decided it. Vocabulary lives in `GLOSSARY.md`; behaviour belongs in the skill that owns it.

**A behaviour change is never implemented before a failing test demands it.**
_Scenario_: An agent writes the function, then a test that passes against it immediately, and reports the work as test-first.
_Ref_: #49

**A refactor is covered by a passing test before the code moves.**
_Scenario_: Code is moved to make a later change easy. Nothing fails first, so the move's only guarantee is a test that already exists and passes.
_Ref_: #49

**A change no seam can prove first is not implemented.**
_Scenario_: A behaviour has no testable seam, so the work would have to be tested after the fact. The agent stops and reports the missing seam instead of granting itself an exemption.
_Ref_: #49

**A test-less change is named as such.**
_Scenario_: A documentation, config-value, generated-file, or dependency edit has no behaviour to prove. It may proceed untested, and the review packet says so rather than implying test-first.
_Ref_: #49

**A behaviour rule in skill prose has exactly one owning skill; every other skill delegates to it by name.**
_Scenario_: Two skills restate one rule in their own words; they drift, and an agent loading only one never learns the other disagrees. Phase steps and stop conditions stay with the orchestrator, not a delegate.
_Ref_: #51
