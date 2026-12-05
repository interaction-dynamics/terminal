# Skip the production migration when no database is configured

## Context and Problem Statement

ADR 0040 made `Migrate Production Database` fail until the `DATABASE_URL` secret is added to the production environment (`production-database` since ADR 0049).
The Zeph website has no production database yet: the Vercel project has no `DATABASE_URL`, and the website does not need one to serve its pages.
The first push to `master` that touched the migrations (#3) therefore failed, and GitHub shows the `production-database` environment as a failed deployment.
Every later push that touches the migrations would fail the same way, for a database that does not exist.
How should the workflow behave in a project that has no production database?

## Considered Options

- Skip the migration with a warning when `DATABASE_URL` is not set
- Keep failing until the secret is set (ADR 0040)
- Delete the workflow until the website needs a database
- Create a production Neon database now and set the secret

## Decision Outcome

Chosen option: "Skip the migration with a warning when `DATABASE_URL` is not set", because a project without a database is a valid state, not an error, and the workflow should start migrating on its own the day the secret is added.

- The first step reads the secret and, when it is empty, writes a `No production database` warning annotation with the command to set it, and the remaining steps are skipped.
- When the secret is set, the workflow behaves as ADR 0040 and ADR 0049 describe.
- This amends the "until it is, the workflow fails" consequence of ADR 0040; the rest of ADR 0040 and ADR 0049 still applies.

Keeping the failure was rejected because a red run on every migration change trains people to ignore the check.
Deleting the workflow was rejected because adding a database later would mean remembering to restore it.
Creating a database now was rejected because nothing on the website uses it yet.

### Consequences

- Good, because `master` stays green while the website has no database, and the warning still says why nothing was migrated.
- Good, because setting the secret is the only step needed to turn migrations on.
- Bad, because a secret deleted by mistake skips migrations with a warning instead of failing; check the run's annotations after a schema change.
