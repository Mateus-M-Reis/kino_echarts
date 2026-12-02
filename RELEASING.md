# Releasing KinoECharts

This document describes how to publish `kino_echarts` to Hex. Releases are
published by `.github/workflows/release.yml` when a `v*` tag is pushed, or
manually by a package owner as a fallback.

Publishing is irreversible in practice: a version cannot be deleted or
overwritten after Hex's short correction window. Read the
[rollback and retirement policy](#rollback-and-retirement-policy) before
publishing.

## Publish order

`kino_echarts` depends on the published `echarts` package (`~> 0.1`).
Publish `echarts` first — see `../echarts/RELEASING.md` — and only then run
this release. If `mix deps.get` cannot resolve `~> 0.1`, the core package is
not on Hex yet.

For local development, point Mix at the sibling checkout instead:

```bash
ECHARTS_PATH=../echarts mix test
```

Never set `ECHARTS_PATH` while validating a release: the package must resolve
the core dependency from Hex.

## Prerequisites

- A Hex account that owns (or will own) the `kino_echarts` package.
- Push access to `Mateus-M-Reis/kino_echarts` and permission to create
  repository secrets.
- The repository secret `HEX_API_KEY`, containing a Hex API key that can
  publish the package. No Hex credentials belong in the repository.

### Generate the Hex API key

1. Sign in to <https://hex.pm> and open <https://hex.pm/dashboard/keys>.
2. Select **Generate New Key**.
3. Pick a descriptive name such as `kino_echarts-release` and a short
   expiration (90 days to 1 year is reasonable).
4. Under **Key permissions**, check **Read** under API and **Publish** under
   write permissions. To limit the key to this package, use
   `publish:kino_echarts`; this is the preferred scope once the package exists.
5. Generate the key and copy it immediately. Hex shows it only once.

For the very first publish the package does not exist yet, so a
package-scoped `publish:kino_echarts` key cannot be created. Use a key with
the broad **Publish** permission from an account that will own the package,
then rotate to a package-scoped key after the first release.

### Store the key as a GitHub secret

Using the GitHub CLI:

```bash
gh secret set HEX_API_KEY --repo Mateus-M-Reis/kino_echarts
```

Paste the key when prompted. Alternatively use **Settings > Secrets and
variables > Actions > New repository secret** and name it `HEX_API_KEY`.

Verify only that the secret exists; never print its value:

```bash
gh secret list --repo Mateus-M-Reis/kino_echarts | grep '^HEX_API_KEY'
```

If the secret is missing or empty, the release workflow fails at the
`Require HEX_API_KEY` step with an explicit error. Store the key in a password
manager as well: it cannot be read back from GitHub, and it must be rotated
before it expires.

## Workload identity (recommended after the first release)

The first release needs a normal Hex key because Hex workload identities can
only publish packages that already exist. After that, prefer OIDC:

1. Enable two-factor authentication on your Hex account.
2. Open the package page, **Workload identities** tab, and add an identity:
   - **Repository owner:** `Mateus-M-Reis`
   - **Repository:** `kino_echarts`
   - **Workflow:** `release.yml`
   - **Environment:** `hex-publish`
3. The release workflow already requests `id-token: write` and runs in the
   `hex-publish` environment. When the `HEX_API_KEY` secret is absent,
   `mix hex.publish` exchanges the GitHub OIDC token for a short-lived,
   package-scoped token.

The environment is required because the repository is public. Add protection
rules to `hex-publish` (required reviewers or a wait timer) if you want a
manual gate before publishing. If the environment name in Hex differs, update
`environment:` in `.github/workflows/release.yml` to match.

Keep `HEX_API_KEY` as a fallback for the first release or when OIDC is
unavailable. The workflow uses the key when the secret exists.

## Release checklist

### 1. Prepare the release commit

Start from an up-to-date `main` with a green CI run:

```bash
git switch main
git pull --ff-only
git switch -c release/vX.Y.Z
```

Bump `@version` in `mix.exs` and add a matching entry at the top of
`CHANGELOG.md`:

```markdown
## X.Y.Z - YYYY-MM-DD

- Describe the user-visible change.
```

Use semantic versioning. While the package is pre-1.0, breaking changes bump
the minor version and fixes bump the patch version. Update any version pins in
the README or examples that should point at the new tag.

### 2. Validate locally

Run the same checks as CI, then build the package:

```bash
mix deps.get   # must resolve echarts from Hex, not from ../echarts
mix format --check-formatted
mix compile --warnings-as-errors
mix test
mix hex.build
```

`mix hex.build` must report `Building kino_echarts X.Y.Z` and exit
successfully. The generated `kino_echarts-X.Y.Z.tar` is ignored by Git; do not
commit it, and remove it when finished:

```bash
rm -f kino_echarts-*.tar kino_echarts-*.tar.sha256
```

Optionally inspect the package contents before publishing:

```bash
mix hex.build --unpack
```

### 3. Merge the release commit

Open a pull request, let CI pass, and merge it to `main`. Do not tag a commit
that is not on `main`.

### 4. Tag the merged commit and push the tag

```bash
git switch main
git pull --ff-only
git tag -a vX.Y.Z -m "vX.Y.Z"
git push origin vX.Y.Z
```

Before tagging, confirm the tag does not already exist:

```bash
git tag -l "vX.Y.Z"
```

The pushed tag starts the **Release** workflow. The package version in
`mix.exs` must equal the tag without the leading `v`; the workflow checks this
and stops before publishing on a mismatch.

Never move, delete, or reuse a tag after a release. Versions on Hex are
immutable, and a re-pushed tag would fail when Hex rejects the duplicate
version.

### 5. Watch the workflow

If the version is already published on Hex, the workflow skips the
upload and only creates the GitHub release. This makes tags for
already-published versions safe and lets `workflow_dispatch` be used
for a docs-only or release-page-only run.

The workflow performs, in order:

1. a fail-fast check for `HEX_API_KEY`;
2. dependency installation, formatting, compilation with warnings as errors,
   and tests;
3. a tag/package-version match check;
4. `mix hex.build` plus a SHA-256 checksum;
5. `mix hex.publish --yes`, which publishes the package and its docs;
6. publication of the Hex URLs to the workflow summary;
7. creation of a GitHub release for the tag with the `.tar` and `.sha256`
   files attached.

If Hex has **staged publishing** enabled for the package, `--yes` only skips
the local confirmation prompt. A maintainer must still approve the staged
release in the Hex dashboard before the version becomes public. `mix
hex.publish --yes` does not wait for that approval.

### 6. Verify the release

```bash
mix hex.info kino_echarts
mix hex.info kino_echarts X.Y.Z
```

Check that:

- Hex lists version `X.Y.Z` and the expected dependencies;
- <https://hex.pm/packages/kino_echarts/X.Y.Z> loads;
- <https://hexdocs.pm/kino_echarts/X.Y.Z/> loads;
- the GitHub release contains `kino_echarts-X.Y.Z.tar` and
  `kino_echarts-X.Y.Z.tar.sha256`;
- the checksum matches:

```bash
sha256sum -c kino_echarts-X.Y.Z.tar.sha256
```

Finally, smoke-test installation outside the repository:

```bash
cd "$(mktemp -d)"
elixir -e 'Mix.install([{:kino_echarts, "X.Y.Z"}]); IO.puts("kino_echarts installed")'
```

## Manual fallback

Use this only when GitHub Actions is unavailable. Authenticate as a package
owner first (`mix hex.user auth`) or load `HEX_API_KEY` from your password
manager without putting it in shell history:

```bash
read -r -s -p "HEX_API_KEY: " HEX_API_KEY
export HEX_API_KEY
```

Then run the release from the tagged commit:

```bash
git switch main
git pull --ff-only
git describe --tags --exact-match   # must print vX.Y.Z

mix deps.get
mix format --check-formatted
mix compile --warnings-as-errors
mix test

version="$(mix run --no-start --no-compile -e 'IO.puts(Mix.Project.config()[:version])')"
test "v${version}" = "$(git describe --tags --exact-match)"

mix hex.build
sha256sum "kino_echarts-${version}.tar" > "kino_echarts-${version}.tar.sha256"
mix hex.publish

gh release create "v${version}" \
  "kino_echarts-${version}.tar" \
  "kino_echarts-${version}.tar.sha256" \
  --title "kino_echarts ${version}" \
  --generate-notes \
  --verify-tag
```

`mix hex.publish` prompts before uploading and publishes docs as well. Use
`mix hex.publish package` or `mix hex.publish docs` if only one artifact needs
to be published.

## Rollback and retirement policy

Hex versions are immutable. The correct response depends on how long ago the
release was published and whether users may already depend on it.

### Correct a release within the Hex window

Hex permits updating or reverting a brand-new package within **24 hours** of
its first publish, and a new version of an existing package within **one
hour** of publication. Documentation can be republished at any time.

Republish a corrected package with the same version while the window is open:

```bash
mix hex.publish --replace
mix hex.publish docs
```

Revert a version or its documentation:

```bash
mix hex.publish --revert X.Y.Z
mix hex.publish docs --revert X.Y.Z
```

If the last remaining version is reverted, Hex removes the package entirely.
Only do that during the first-release window and only before it has meaningful
usage.

### After the correction window

Do not try to delete or overwrite the version. Publish a new patch release
with the fix, then retire the bad version so Hex flags it to users:

```bash
mix hex.retire kino_echarts X.Y.Z invalid \
  --message "Broken release; use X.Y.Z+1 instead"
```

Choose the reason that applies: `invalid`, `security`, `deprecated`,
`renamed`, or `other`. The message is required and should point users at the
fixed version. Retired versions remain resolvable but are marked as retired.

If a retirement was a mistake and the version is recommended again, undo it:

```bash
mix hex.retire kino_echarts X.Y.Z --unretire
```

### Policy

- **Never reuse a version or move a tag.** Always ship a new version.
- **Prefer a patch plus retirement over deletion.** Reverting is reserved for
  releases still inside Hex's correction window and for the first publish.
- **Security issues:** retire the affected versions with reason `security`,
  publish a patched version as soon as possible, rotate any exposed
  credentials, and follow the project's disclosure process. Do not rely on
  retirement to hide a vulnerability.
- **Docs-only fixes:** republish documentation for the existing version with
  `mix hex.publish docs`; no new package version is needed.
- **Git history:** keep the tag and GitHub release for auditability. If a
  release is reverted or retired, edit the GitHub release notes to say so
  rather than deleting the tag. Mark a broken GitHub release as a pre-release
  or add a warning at the top of its notes.
- **Full removal:** after the correction window, only Hex support can remove
  a package. Contact support through <https://hex.pm> if removal is genuinely
  required; otherwise retire and document.

## Troubleshooting

**`Missing HEX_API_KEY`** — add or update the repository secret, then re-run
the workflow only if nothing was published. If the package was already
published, create the GitHub release manually with the command from the
manual fallback section.

**`Tag/version mismatch`** — the tag and `mix.exs` disagree. If nothing was
published, delete the tag, bump the version, and tag again:

```bash
git tag -d vX.Y.Z
git push origin :refs/tags/vX.Y.Z
```

**`Version already published`** — Hex rejected a duplicate. Do not force it.
Bump the version and publish a new release.

**GitHub release failed after Hex publish** — the package is already public.
Create only the GitHub release, using the built tarball and checksum:

```bash
gh release create vX.Y.Z \
  kino_echarts-X.Y.Z.tar \
  kino_echarts-X.Y.Z.tar.sha256 \
  --title "kino_echarts X.Y.Z" \
  --generate-notes \
  --verify-tag
```

**Hex authentication or expired key** — generate a new key at
<https://hex.pm/dashboard/keys>, update the `HEX_API_KEY` secret, and revoke
the old key.
