# Workflows

ci.yml validates import, tests and smoke for PRs to develop/main and push main. No feature push CI, public APK or publication. Use supported pinned actions and least privilege.

M2-03 renderer regression runs on relevant product changes in opened/synchronized/reopened/ready PRs to develop, main or the current stacked migration base. No standalone feature-push trigger. Explicit dispatch retained. PR validation checks exact head revision with read-only permissions. Changes limited to documentation do not add an independent push run; GitHub PR path evaluation is against the base diff, so a documentation commit in an already relevant PR may still run. Avoid redundant commits where possible. This is a targeted gate, not a change to central GitFlow.

For the current stacked PR base feature/classic-prototype-migration, the M2 regression workflow invokes the same synthetic search/transport contracts as a reusable job, instead of triggering a second independent workflow run. Other develop/main PR and main push triggers remain unchanged. No test or artifact gate removed.
