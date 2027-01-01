# Security policy

## What this repository is

This repository is a book. It holds Markdown chapters in two editions, Nim sample files, a POSIX shell build
script, and one GitHub Actions workflow. It has no service, no API, no database, no user data, and no
credential of any kind. That shape decides what counts as a security report here.

## Supported versions

Only `main` is maintained. The book is pinned to tag `v6.0.0`, commit `a02d1c5c4f8c112b0e773eeb8a0ff89e59a216ff` (`nimony 6.0.0`).
The earlier edition, pinned to `nimony 0.6.3`, stays at tag `v0.1.29`. Its issues are not patched.
Issues in older commits are not patched. They are recorded in [`ERRATA.md`](ERRATA.md) and fixed forward.

## What to report here, privately

- A secret, token or private path committed by mistake.
- A sample, script or workflow step that does something other than what it says. This includes anything that
  fetches and executes code beyond the pinned toolchain and the actions named in `.github/workflows/`.
- A build script or `tools/` change with write access outside the repository. Also a render that can publish
  something unintended.
- A link in the manuscript that resolves to malware, phishing, or a look-alike of a project site.

Use GitHub's **Report a vulnerability** (Security tab → Advisories) so that the report stays private. Do not
open a public issue first. Include the commit, the file, what you ran, and what happened.

## What belongs somewhere else

| Report | Where |
| --- | --- |
| A compiler or language bug at the pin | [nim-lang/nimony](https://github.com/nim-lang/nimony), at tag `v6.0.0` (commit `a02d1c5`). The compiler is not ours to patch. |
| A vulnerability in Nimony, in Nim, or in Quarto | that project's own security process |
| A statement in the book that is wrong at the pin, a broken example, a typo | an ordinary issue, see [`CONTRIBUTING.md`](CONTRIBUTING.md) |
| A vulnerability in GitHub Actions or a third-party action we use | GitHub Security Lab, and tell us as well |

The book does not vendor, bundle or redistribute the compiler. A Nimony advisory therefore has no version of
ours to fix. It can need an errata row in a chapter, and we will add one.

## How the repository is set up against that

- Workflows are read-only by default (`permissions: contents: read`). No workflow holds a write permission or
  a token it does not need.
- Every action is pinned by commit SHA, and Dependabot proposes the bumps. A moved `@v4` tag can then not
  change what runs here.
- The gate downloads the pinned official archive of `nimony 6.0.0` from the `nim-lang/nimony-website` release
  named in the workflow. It checks the archive against `tools/nimony-6.0.0.sha256` before it unpacks anything,
  and then runs `nimony c` and `nimony n` inside the repository. The release publishes no checksums of its own,
  so the checksums in that file are ours. A change to the archive name or the checksum is a change to review.
- The site publishes from `main` only, and not through Actions. A webhook on push to `main` calls
  `ops/scripts/deploy-static.sh` on the VPS, and that script checks the ref before it does anything. A pull
  request cannot reach that script, and the script writes to the server, never back to the repository.
- No secret is stored in the repository, and the site needs none. A report that a real credential appeared in
  a file or a sample is the highest-priority kind of report here.

## What we do

1. Confirm the report against the named commit, in private.
2. If a secret was committed: rotate it first, then remove it from history. Deleting the file is not enough.
3. If the fix changes what a frozen chapter teaches, the chapter text stays as it is and the correction goes
   to [`ERRATA.md`](ERRATA.md). Only a broken sample is patched in place.
4. Say what happened and what changed, once the fix is in `main`.

There is no bounty program. There is also no response-time guarantee beyond "as fast as one maintainer can".
