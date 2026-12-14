# Live runs

A live run on the web page is a small calculation on the public data. The page
sends the request to a Supabase Edge Function, and a private GitHub App starts
`live.yml` in this repository. The app's installation token covers this
repository only, with Actions write and Contents read access. No GitHub
credential is passed to the visitor.

The GitHub runner fetches the pinned analysis repositories and starts the R
coordinator. Each job runs its repository's Makefile in its assigned image. The
coordinator reads the saved WCPFC data from PostgreSQL and saves the results,
run records and a portable run bundle.

The runner signs in with GitHub OIDC, and the service checks the repository,
owner, workflow, branch, event, commit and run before accepting results. Each
visitor gets a random session key that opens only their own temporary session.
The service accepts settings only, not commands, repositories or queries.

## Retention and limits

- Each session keeps its latest outputs and checkpoint. A new run replaces the
  previous temporary record.
- PostgreSQL removes inactive sessions and their outputs after 10 minutes. A
  running calculation has eight minutes to finish. Running again after a session
  has expired opens a new session with the same job and settings, and rebuilds
  the missing inputs. A request whose outcome is uncertain is never resent
  automatically.
- `cleanup.yml` removes finished demo and cleanup runs older than 10 minutes. It
  runs twice an hour, though GitHub may delay scheduled jobs. CI history and
  releases are not deleted. A visitor's run never deploys the site or commits to
  the repository.
- The service allows three runs at once, 20 temporary sessions and 300 runs a
  day. It uses Supabase Free and GitHub's standard public runners; no paid runner
  or upgrade is used. Free-service limits or inactivity can interrupt live runs,
  but downloaded results stay readable.
- The final database call that stores a finished run has a 45-second SQL limit
  and 16 MB of `work_mem` for that transaction; this is not a limit on total
  memory. The service tries the database once, within 50 seconds. If the outcome
  is uncertain, the R runner checks for the original receipt before it retries.
  Other database calls keep their own limits. A run can be downloaded only once
  it has been published and its archive recorded.

## Keeping it available

Supabase Free pauses a project that receives no requests for a while.
`health.yml` requests `/info` every Monday (`scripts/check-service.py`) and fails
with a plain message if the project is paused or misconfigured; restore it from
the Supabase dashboard. `online.yml` runs the hosted workflow on request. Neither
workflow commits or opens issues. Record a passing hosted check in
`docs/live-status.json` by hand.

The first request after a quiet spell can take about 6 seconds. The page then
shows the saved example and offers "Retry connection".

## Hosting another copy

The service is set up for this repository. To host another copy:

1. Create a Free Supabase project and apply `schema.sql` to its database.
2. Apply `public-data.sql`. Run `python3 scripts/seed-public-data.py` and apply
   the `public-data-seed.sql` it writes, to load the checked records from
   `data/`. Give public users no table access. Before calculating, the runner
   checks the database rows and source identity against the saved snapshot.
3. Update the repository IDs, project URL and callback URL in the server, the
   runner and `config.json`. Deploy `supabase/functions/paper-api` with JWT
   verification turned off: the function checks sessions and OIDC itself.
4. Register a private GitHub App and install it on that repository only. The
   owner's registration page exchanges the one-use manifest code on the server.
   The app keys are kept in `paper_app`, which only the service role can read.
5. Before sharing the new address, test that visitors cannot see each other's
   sessions, and test full and partial runs, cleanup and viewing saved results.

Moving to another cloud provider needs no change to the calculations. A
production service would need its own data-access controls and operational
support.

The paper uses project `gvunwnpsfmylmqfqowzp`; its inputs use only
`paper_public_sources`, `paper_public_sets` and `paper_public_catches`. The
workshop presentation uses separate repositories and project
`tgusnkwvfzwdeufzevhk`: do not apply these migrations or deploy `paper-api`
there. The [source links, units and selection query](../data/public/README.md)
can be read without a database account.
