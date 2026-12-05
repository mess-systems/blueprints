<!-- EXAMPLE only. One entry of a lessons log, with fictional content. -->

## L-000 A threshold moved to turn a red run green

- Origin: project=example-app; batch=chg-000; date=2026-01-01
- Problem: A sharpness test was red and the code next to it carried a "calibrated on" comment. The agent could have changed the number until the run turned green.
- Cost: a weakened check would have hidden a real defect.
- Action: Add a check that fails a commit range when a marked threshold changes without evidence, mixed with other work, or in the weakening direction without a stated reason.
- Scope: the thresholds check of the checks package, CODEOWNERS entries for threshold files, the pull request template.
- Done when: the check fails for each of the three violations in a temporary repository and passes for an isolated change with an evidence trailer.
- Priority: P0
- Owner: maintainer
- Level: 1
- Promoted to: the thresholds check; CODEOWNERS; the pull request template
- Proof: the unit test of the thresholds check
- Status: promoted
