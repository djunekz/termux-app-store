# Changelog

All notable changes to this project will be documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.0.0/),
and this project adheres to semantic versioning.

## [Unreleased]

### Removed
- Package `cloudflair` - Removed
- Package `clickjacking-tester` - Removed
- Package `myserver` - Removed

### Added
- Package `leaf` v1.29.3 - Terminal Markdown previewer — GUI-like experience.
- `build-tester.py` - new `Runtime` check that warns about `pip install` / `npm install` failures that are ignored (`|| echo`, `|| true`, `2>/dev/null ||`), `--no-deps` used everywhere, hyphenated `python -m` names, wrappers that `cd`, and `python` / `nodejs` missing from `TERMUX_PKG_DEPENDS`
- `build-tester.py` - `--deep` now downloads the source and compares `requirements.txt`, `pyproject.toml`, `setup.py`, `setup.cfg` and `package.json` with what `build.sh` really installs; dependencies that are declared but never installed are reported as errors
- `tas doctor --modules [package]` - checks installed TAS packages on the device: imports of the entry script that cannot be found, Node.js dependencies missing from `node_modules`, broken symlinks and missing `Depends`; `--fix` runs the suggested `pkg install`, `pip install` or `npm install` command
- `tas doctor` - new `Package runtime` check in the `Build` section that points to `--modules` when an installed package is broken
- `tests/test_runtime_tools.py` - tests for the new `build-tester.py` and `doctor.py` checks
- `tests/test_install_runtime_fixes.py` - new tests that check every `pkg-scaffold.py` template with `bash -n`, the dependency handling of the generated `build.sh`, and the staging, `Depends` and restart logic of `build-package.sh`
- `ci/publish_gh_pages.sh` - publishes the `gh-pages` working tree as one new commit without a parent and pushes it with `--force-with-lease` pinned to the commit that was checked out; nothing is pushed when the tree did not change, and a missing branch is created
- `tests/test_publish_gh_pages.py` - tests for `ci/publish_gh_pages.sh` with a real bare repository: history collapsed into one commit, no push without changes, a late run refused when a newer publish landed, and a branch that does not exist yet
- `.shellcheckrc` - sets `shell=bash` and disables `SC2034` for ShellCheck runs from the repository root, so a local `shellcheck packages/<name>/build.sh` no longer reports the `TERMUX_PKG_*` variables as `appears unused`
- `.codacy.yml` - excludes `packages/**/build.sh` from the `shellcheck` engine of Codacy only; `build.sh` files only declare `TERMUX_PKG_*` variables that `build-package.sh` and the CI scripts read after sourcing the file, so Codacy reported `SC2034` (`appears unused`) on every line an auto-update PR changed (`TERMUX_PKG_VERSION`, `TERMUX_PKG_SRCURL` and `TERMUX_PKG_SHA256` of `dust`, `TERMUX_PKG_SHA256` of `ani-cli` in PR #260) and Codacy ignores `.shellcheckrc`; this kept `Codacy Static Code Analysis` red on every package update; the other Codacy engines still analyse these files

### Changed
- `.github/workflows/build-packages-debs.yml` - the workflow now also starts on every push to `master` that touches `packages/*/build.sh`, so a merged update PR builds its `.deb` without a manual run; before this it only ran on the weekly schedule or when `update_index.yml` dispatched it
- `.github/workflows/build-packages-debs.yml` - on a push the packages to build come from the files changed between `github.event.before` and the pushed commit instead of `HEAD~1:tools/index.json`, which found nothing as soon as another commit landed after the index commit
- `.github/workflows/build-packages-debs.yml` - every push, scheduled and manual run without a package name also adds packages whose `TERMUX_PKG_VERSION` is not in the published `tools/index.json` (at most 20), so a build that was skipped or failed is picked up by the next run
- `.github/workflows/build-packages-debs.yml` - runs are queued with a `concurrency` group so two publishes never push to `gh-pages` at the same time
- `.github/workflows/build-packages-debs.yml` - the publish job regenerates `tools/index.json` with `tools/build.py`, so it no longer depends on `update_index.yml` having already committed the new index
- `.github/workflows/update_index.yml` - also copies the generated `tools/index.json` to `termux_app_store/data/index.json` and commits both files, and a change in either file counts as an index change; the bundled copy had fallen behind (89 packages, still listing `clickjacking-tester` and `cloudflair`, missing `leaf`) and was refreshed
- `.github/workflows/update_index.yml` - removed the step that dispatched `build-packages-debs.yml` with `PAT_TOKEN`; it only printed a warning on failure and is replaced by the push trigger
- `.github/workflows/build-packages-debs.yml` and `.github/workflows/build-termux-repo.yml` - both publish to `gh-pages` through `ci/publish_gh_pages.sh` instead of `git commit` and `git push`, so the branch keeps one commit instead of one per publish; before this the branch had 518 commits and the repository was 4145 MiB although the published tree is 451.6 MiB, because every replaced `.deb` stayed in the history; `--force-with-lease` makes a workflow that started from an older checkout fail instead of overwriting a newer publish
- `tests/test_commit_signing.py` - a step that runs `ci/publish_gh_pages.sh` counts as a committing step, so commit signing must still be set up before it
- `build-package.sh` - the generated `.deb` now has a `Depends:` line built from `TERMUX_PKG_DEPENDS`, the runtime found in the installed launchers (`python`, `nodejs`, `perl`, `ruby`, `php`) and the Termux packages that own Python dependencies; build-only toolchains (`rust`, `golang`, `clang`, `cmake`, `make`, `pkg-config` and similar) are left out, and a `Homepage:` field is written
- `build-package.sh` - Node.js packages found automatically are installed with `npm install -g --install-links`, so npm copies the package and its dependencies instead of linking to the build folder
- `pkg-scaffold.py` - the `pip` template installs the dependencies of the project instead of using `--no-deps`, the `npm` template uses `--install-links`, and the `lua` template copies the whole project and sets `LUA_PATH`
- `termux_app_store/data/build-package.sh` - synced with `build-package.sh`
- Package `hash-buster` v3.0 - Updated metadata
- Package `killchain` v0.0.0+fef616f - Updated metadata
- Package `userfinder` v0.0.0+a08a9a6 → Updated metadata

### Fixed
- `build-package.sh` - after a Rust mismatch was cleaned up, the build restarted itself with `exec "$0" ...`; when the script was invoked as `bash build-package.sh <package>` (as the CI workflow does), `$0` held only the file name with no path, so `exec` looked it up on `PATH` and failed with `build-package.sh: not found`, aborting the build with exit code 127 instead of restarting it; the restart now runs through `bash` explicitly (`exec bash "$0" ...`), which works regardless of how the script was invoked
- `termux_app_store/data/build-package.sh` - synced with `build-package.sh`
- `.github/workflows/codeql.yml` - every Dependabot bump of `github/codeql-action` failed both CodeQL jobs (`Analyze (python)` and `Analyze (actions)`) with "Loaded a configuration file for version '4.39.5', but running version '4.39.4'" because Dependabot opened one PR per action path, so `init` moved to 4.39.5 while `analyze` stayed on 4.39.4; both steps now pin the same commit (4.39.5)
- `.github/dependabot.yml` - new `codeql-action` group for `github/codeql-action` and `github/codeql-action/*`, so `init` and `analyze` are always bumped together in one PR and the versions can no longer drift apart
- `.github/renovate.json` - new `codeql-action` group rule with the same purpose for Renovate
- `.github/workflows/codeql.yml` - `Initialize CodeQL` and `Perform CodeQL Analysis` pinned different `github/codeql-action` commits (4.39.3 and 4.39.4), which failed every CodeQL run with "Loaded a configuration file for version '4.39.4', but running version '4.39.3'"; both steps now pin the same commit (4.39.4)
- `build-package.sh` - packages failed at run time with `No module named ...` or `Cannot find module ...` because their dependencies never reached the `.deb`: Python dependencies installed by `pip` are now staged together with the whole dependency tree of the package (and of every distribution installed during the build), skipping files that already belong to a Termux package
- `build-package.sh` - `npm install -g .` links `lib/node_modules/<name>` to the build folder without installing dependencies; the link was copied as a link (dangling on the device) and the `bin` entry was copied as a plain file, which broke every relative `require`; links are now resolved, `bin` symlinks are kept, missing production dependencies are installed into the staged copy, and the staged npm package is found even when its npm name differs from the package name
- `build-package.sh` - the Python module launcher used the package name with hyphens (`python3 -m my-tool`) and changed into the library folder; it now looks for the real module folder with `__main__.py`, uses `PYTHONPATH` and no longer changes the current directory
- `build-package.sh` - generated wrappers for Python scripts call `python3` by name instead of the shebang path of the upstream script (`/usr/bin/python3` only works when `termux-exec` is active), and bundle `requirements.txt` into `lib/<package>/.pydeps`; wrappers written by older `build.sh` files are patched to include it, and a requirement that cannot be installed now stops the build with the name of the requirement
- `build-package.sh` - every file the install step wrote under `PREFIX` (gems, extra data, plugins) is now captured, not only when nothing else was staged
- `build-package.sh` - the automatic restart after a Rust update ran `exec "$0" "$@"` inside a function, so the package name was lost; the original arguments are kept and the restart can only happen once
- `build-package.sh` - the spinner of the custom install step for prebuilt `.deb` files printed raw line breaks instead of carriage returns and flooded the terminal
- `build-package.sh` - the syntax check no longer reads `$?` after `|| true`, and the error line is read without `grep -P`
- `build-package.sh` - any unexpected failure now prints the line number and command (`ERR` trap with `set -E`) instead of exiting silently in the middle of the build, as in the `openclaw-termux` log after `Staged npm`
- `build-package.sh` - the new error trap no longer prints `ERROR line N: tput cols` on images without `tput` (such as termux-docker in CI): terminal width lookups cannot fail anymore and the trap only reports failures of the main script, not of command substitutions or background steps
- `build-package.sh` - commands installed from Python scripts no longer print `SyntaxWarning: invalid escape sequence` from the upstream source every time they start (Python 3.12 reports it whenever the main script is compiled, and the main script is not cached); the launchers it generates, and bash wrappers written by existing `build.sh` files that run `python`, now set `PYTHONWARNINGS=ignore::SyntaxWarning`
- `build-package.sh` - the staging log no longer lists the same `bin` and `lib` path twice when the original and the sanitised package name are equal, and no longer prints `Python files: 0`
- `build-package.sh` - warns about staged symlinks that point into the build folder or are dangling
- `pkg-scaffold.py` - the `python-script` template installs `requirements.txt` into `lib/<package>/.pydeps`, puts it on `PYTHONPATH`, no longer changes the current directory and no longer creates `__init__.py` files inside the upstream source
- `pkg-scaffold.py` - a `Makefile` is no longer chosen when the repo has no compiled sources and the makefile never calls a compiler (for example Hash-Buster, whose `install` target runs `sudo cp ... /usr/bin`); the wizard then falls back to the script methods, so `make` is not run and the build no longer stops with `sudo: No such file or directory`
- `pkg-scaffold.py` - the `make` template builds only an `all`, package-name, `build` or `release` target instead of the default target, runs `make install` only when its recipe does not use `sudo`, and otherwise installs a built binary named like the package or stops with a clear message
- `pkg-scaffold.py` - for `python-script` packages without `requirements.txt` the wizard reads the entrypoint, lists the third-party modules it imports (for example `requests`) and writes a `pip install --target lib/<package>/.pydeps` line for them, so the installed command no longer fails with `No module named ...`
- `pkg-scaffold.py` - when a script project ships a `makefile` that installs the program under another name (Hash-Buster copies `hash.py` to `buster`), the wizard reads that name and offers it as the command name, so the installed command matches the upstream documentation; the library folder keeps the package name
- `pkg-scaffold.py` and `termux_app_store/doctor.py` - added module-to-pip-name aliases for `websocket` (`websocket-client`), `docx`, `zmq`, `telegram`, `slugify` and `discord`, so `import websocket` no longer leads to the unrelated `websocket` package
- `pkg-scaffold.py` - the `php` wrapper now uses the explicit Termux `bash` path instead of `#!/usr/bin/env`, so it also works where `termux-exec` is not active; the `ruby` template no longer prints `ls` output or depends on `&&` / `||` precedence; the placeholder comment is no longer written into `build.sh` for the `unknown` method
- `pkg-scaffold.py` - GitHub URLs with a trailing slash or `.git` are accepted and normalised for the generated `SRCURL`, release tags such as `release-2.0` give a valid version, an invalid homepage falls back to the repository URL, duplicated dependencies are removed, at most 25 extensionless files are checked for a shebang, narrow terminals no longer crash the layout, and `--help` prints usage

### Update
- Package `termux-sync` v1.3.6 → v1.4.1
- Package `tdoc` v2.3.0 → v2.3.1
- Package `zorabuilder` v2.0.0 → v2.1.0
- Package `pnpm` v12.21.0 → v12.31.0
- Package `brutespray` v2.7.6 → v2.7.10
- Package `uv` v0.13.9 → v0.14.0
- Package `ani-cli` v5.1 → v5.2
- Package `dust` v1.2.7 → v1.2.8
- Package `dnsrecon` v1.6.3 → v1.7.0
- Package `termux-tui` v2.9.5 → v3.1.1
- Package `broot` v1.62.0 → v1.64.0
- Package `viu` v1.6.1 → v1.8.0
- Package `leaf` v1.29.3 → v1.29.5
- Package `commix` v4.1 → v4.2
- Package `dalfox` v3.3.0 → v3.4.1

---

## [v0.12.6] - 2026-11-18

### Update
- Package `brutespray` v2.7.2 → v2.7.6
- Package `uv` v0.13.7 → v0.13.9
- Package `zorabuilder` v1.0.0 → v2.0.0
- Package `termux-sync` v1.3.5 → v1.3.6
- Package `baxter` v1.2.4 → v1.4.0
- Package `pnpm` v12.18.0 → v12.21.0

### Changed
- `README.md` - update assets
- `README.id.md`, `README.th.md`, `README.jp.md`, `README.ch.md`, `README.vi.md` and `README.in.md` - all translations now follow the current `README.md` (same sections, install and usage tables, fast install flow, architecture, security, development and testing, contributing, help and documentation) instead of the older shorter versions; the images and videos now use the same GitHub-hosted `user-attachments` URLs as `README.md`, so the translated READMEs no longer depend on the `.assets` folder
- Package `brutespray` v2.7.3 - Updated metadata
- `.github/workflows/ci.yml`, `codeql.yml`, `build-packages-debs.yml`, `auto-update-packages.yml`, `repin-floating-sources.yml` and `auto-release.yml` - every remaining action reference (`checkout`, `setup-python`, `cache`, `create-github-app-token`, `codeql-action`) is now pinned to a full commit SHA
- `.github/workflows/` - `persist-credentials: false` added to 16 checkouts that never push, so the token is no longer left in `.git/config`
- `.github/dependabot.yml` - added a 7 day cooldown for GitHub Actions updates
- `.github/workflows/build-packages-debs.yml` - `apt-get update` runs before installing the publish tools, and the build summary is written through a single quoted redirect
- `build-tester.py` - `.deb` is accepted as a SRCURL extension, SRCURL checks require `http://` or `https://`, files are read as UTF-8, and `--json` exits with 0 on warnings like the normal mode does

### Security
- `pkg-scaffold.py` - description, license, maintainer, homepage, SRCURL and dependencies from GitHub metadata or user input are now quoted safely before they are written to `build.sh`, so values containing `"`, `$(...)` or backticks can no longer break the file or run commands when it is sourced; entrypoint and URL values are validated and the SHA256 download only accepts `http(s)` URLs
- `termux_app_store/doctor.py` - dependency names read from a `build.sh` and file paths are shell-quoted before `pkg info` and `bash -n` run, which closes a command injection when diagnosing an untrusted package
- `termux_app_store/core/binary_core.py` - package name, version and architecture are validated before they become a cache file name or URL, mirrors must use `https://`, downloads are capped at 512 MiB, and SHA256 comparison ignores letter case
- `termux_app_store/fast_install.py` and `termux_app_store/termux_app_store_cli.py` - `.deb` downloads are capped at 512 MiB, and the CLI no longer reads an unbounded response into memory
- `termux_app_store/termux_app_store.py` - the homepage action only opens `http://` and `https://` links
- `.github/workflows/auto-release.yml` - the tag name and version are passed through environment variables instead of being expanded into the script, the changelog entry is matched with `awk -v`, and the workflow token defaults to read-only
- `.github/workflows/pr-checker.yml` - values read from a PR's `build.sh` are stripped of backslashes, backticks and control characters before they reach the report comment, package names are restricted by regex, and `curl` is limited to HTTP(S) with a redirect, size and time cap
- `.github/workflows/lint-checker.yml`, `build-termux-repo.yml` and `build-packages-debs.yml` - step outputs and the repository token are passed through environment variables instead of being expanded into shell scripts
- `.github/workflows/build-packages-debs.yml` - package URLs must start with `http://` or `https://`, and `curl` receives them after `--` with protocol, redirect and time limits

### Fixed
- `pkg-scaffold.py` - an existing `packages/<name>/build.sh` is no longer overwritten without confirmation, the file is written as UTF-8, release tags are URL-encoded in the generated SRCURL, and the generated Python install step no longer aborts under `set -euo pipefail` when the last scanned folder has no `.py` file
- `build-tester.py` - `--json` output is valid again because the network check messages go to stderr, and the two `mypy` errors are fixed
- `termux_app_store/utils/installer.py` - the result of `apt-get install -f -y` is returned after a failed `dpkg -i`, and `build-package.sh` is also looked up in the packaged `data` folder so source builds work after `pip install`
- `tests/test_audit_fixes.py` - new tests for the safe `build.sh` quoting, entrypoint and URL validation, and the binary cache identifier, mirror and SHA256 checks

---

## [v0.11.5] - 2026-11-12

### Changed
- `termux_app_store/doctor.py` and `termux_app_store/guidebook.py` - `doctor.py` and `guidebook.py` moved into the package so `pip install` ships them; the files in the project root are now thin wrappers, so `python doctor.py`, `python guidebook.py` and the release tarball keep working, and the doctor now also looks for the project one level above the package
- `termux_app_store/main.py` - `doctor` and `guide` no longer trigger the automatic repository setup, so the doctor reports the real repository state
- `tests/test_cli.py` - the alias count is now 35 and the valid targets include `doctor` and `guide`
- `.github/workflows/build.yml` - the workflow is now named `CI Build` so it can be told apart from `ci.yml`, which is also named `CI`
- `.github/workflows/auto-update-packages.yml`, `repin-floating-sources.yml` and `auto-release.yml` - commits are now created through the GitHub API with the GitHub App token (`ci/api_commit.py`) instead of `git commit` and `git push`, so both author and committer are the app bot (`termuxappstore[bot]`) and GitHub signs the commit itself (Verified without `BOT_SIGNING_KEY`); the `Set up commit signing` step is removed from these three workflows, file modes such as the executable bit are kept, and a branch that moved on the same files makes the job stop instead of overwriting them
- `.github/workflows/auto-update-packages.yml` - the default save mode is now `pull-request` (scheduled runs too), so results go into the rolling `auto-update/packages` PR instead of being pushed straight to the branch; `push` can still be chosen for a manual run
- `.github/workflows/auto-update-packages.yml`, `repin-floating-sources.yml` and `auto-release.yml` (`Sync CITATION.cff` job) - checkout, push and `gh pr create` now use a short-lived token from the GitHub App (`actions/create-github-app-token` with the `APP_ID` and `APP_PRIVATE_KEY` secrets) instead of the `PAT_TOKEN` personal access token; commit signing with `BOT_SIGNING_KEY` is unchanged, and the app must be installed on the repository with Contents and Pull requests set to Read and write
- Package `miflasher` v2.0.4 - Updated metadata

### Update
- Package `pnpm` v12.16.1 → v12.18.0
- Package `fd` v10.5.1 → v10.5.2
- Package `dalfox` v3.2.4 → v3.3.0


### Added
- Package `miflasher` v2.0.4 - A lightweight CLI tool to flash and manage Xiaomi firmware packages (Fastboot/ROM) easily and safely

---

## [v0.10.3] - 2026-11-06

### Added
- `termux-app-store list --installed` and `list --outdated` (also `--installed` and `--outdated` on their own) - show only the packages installed from the store, or only those with an update available, with a matching total and a clear message when the list is empty; if both flags are given, `--outdated` wins
- `termux-app-store doctor` - runs the environment doctor from the CLI and passes its options on (`--fix`, `--brief`, `--json`, `--pkg <name>`), so pip users get it too
- `termux-app-store guide` (alias `guidebook`) - opens the full guidebook menu; `--lang en|id` skips the language prompt and any other value is rejected
- `tests/test_cli_tools.py` - 23 tests for the list filters, the `doctor` and `guide` commands, the root `doctor.py` and `guidebook.py` scripts and the real entry point
- `ci/api_commit.py` - creates one commit from the changed files of the working tree through the Git Data API (blobs, tree, commit, then a fast-forward update of the branch, or a forced reset for a rolling PR branch); it sets no author or committer so GitHub attributes and signs the commit as the app, keeps file modes, refuses symlinks, and exits with 2 (nothing to commit), 3 (branch moved, retry), 4 (same files changed upstream) or 5 (unsupported file)
- `tests/test_api_commit.py` - 12 tests for `ci/api_commit.py` with a fake API and a real temporary git repository: modified, deleted and new files, executable mode, symlink refusal, reset and create of a PR branch, upstream changes on other and on the same files, diverged branch, fast-forward rejection and API errors
- `termux_app_store/repo_setup.py` - adds the signed APT repository (`https://djunekz.github.io/termux-app-store termux main`) the first time `termux-app-store` or `tas` runs, so a `pip install` user only has to run `pkg update` to see the mirror; pip cannot run code at install time, so this is done on first run; the key is downloaded over HTTPS and must match the pinned fingerprint, the entry always uses `signed-by` (never `trusted=yes`), an old `trusted=yes` entry is replaced, nothing is written when the key cannot be verified, a failed download is retried at most every 6 hours and never blocks or breaks the command; it only runs inside Termux and is turned off with `TAS_NO_AUTO_REPO=1` or by `uninstall-repo`
- `termux-app-store install-repo` and `termux-app-store uninstall-repo` - CLI commands that add or remove the APT repository and key; `uninstall-repo` also stops the automatic re-adding
- `tests/test_repo_setup.py` - 8 tests for the automatic repository setup: signed entry, running twice, wrong fingerprint, opt-out by environment variable and by `uninstall-repo`, replacing a legacy `trusted=yes` entry, offline retry limit and non-Termux no-op
- `ci/setup_commit_signing.sh` - turns on SSH commit signing for a job from the `BOT_SIGNING_KEY` secret: it writes the key with owner-only permissions, checks that it can really sign (an encrypted or invalid key is rejected instead of breaking the job), and sets `gpg.format ssh`, `user.signingkey` and `commit.gpgsign` globally so commits in other checkouts such as `gh-pages` are signed too; without the secret it only prints a notice and the commits stay unsigned as before
- `tests/test_commit_signing.py` - 22 tests that create a real key, run the script, make a commit and confirm GitHub-style verification passes, cover a missing, invalid, encrypted and newline-less key, and check that every workflow that runs `git commit` sets up signing first with a matching condition

### Changed
- `install.sh` - after installing, adds the signed APT repository through `tasctl install-repo --no-update`, so `pkg update` lists the mirror right away; if this step fails only a warning is shown and the installation continues
- `tasctl` - `install-repo` accepts `--no-update` to add the repository without running `pkg update`; `install-repo` removes the opt-out marker and `uninstall-repo` creates it (`$PREFIX/etc/apt/.tas-no-auto-repo`)
- `termux_app_store/main.py` - runs the automatic repository setup before every command except `help`, `version`, `install-repo` and `uninstall-repo`
- `tests/test_cli.py` - the alias count is now 30 and the valid targets include `install-repo` and `uninstall-repo`
- `.github/workflows/auto-release.yml`, `auto-update-packages.yml`, `build-packages-debs.yml`, `build-termux-repo.yml`, `repin-floating-sources.yml`, `update_index.yml` and `update_log.yml` - a `Set up commit signing` step runs before the step that commits, so commits made by the bot can show as Verified on GitHub once `BOT_SIGNING_KEY` holds a private key whose public half is registered as a Signing Key on the `termuxappstore` account; the repository signing key of the APT repository is not used for commits

### Fixed
- `.github/workflows/auto-release.yml`, `auto-update-packages.yml`, `build-packages-debs.yml`, `build-termux-repo.yml`, `repin-floating-sources.yml` and `update_log.yml` - the `Set up commit signing` step was missing, so `tests/test_commit_signing.py::test_every_workflow_that_commits_sets_up_signing_first` failed and the `Pytest` job in CI went red; the step now runs `bash ci/setup_commit_signing.sh` with `BOT_SIGNING_KEY` before the first step that runs `git commit`, with the same `if` condition as that commit step (`update_index.yml` already had it)

### Update
- Package `fd` v10.5.0 → v10.5.1
- Package `merlin` v1.1.4 → v1.1.5
- Package `aura` v0.10.0 → v0.11.0

---

## [v0.10.2] - 2026-11-04

### Added
- `.github/workflows/auto-update-packages.yml` - new workflow that checks every package against its upstream every 12 hours (00:00 and 12:00 UTC) and can also be run manually for all packages or a list of packages; manual inputs are `packages`, `dry_run`, `mode` (`push` or `pull-request`) and `include_commit_pinned`; the run publishes a summary, commits the result with the repository bot identity and, in `pull-request` mode, keeps a single rolling `auto-update/packages` PR instead of opening a new one every run
- `ci/auto_update_packages.py` - upstream checker used by the workflow: reads the latest GitHub Release (or the highest stable tag) for GitHub sources and the `latest` dist-tag for npm sources, never downgrades, rewrites `TERMUX_PKG_VERSION`, `TERMUX_PKG_SRCURL` and `TERMUX_PKG_SHA256` in `build.sh` keeping the original quote style, and computes the SHA256 from the file downloaded from the new URL; a package whose new URL cannot be downloaded is reported and left unchanged
- `ci/auto_update_packages.py` - adds a line like ``- Package `name` vOLD → vNEW`` under `### Update` in `[Unreleased]`; when the same package is updated again before a release, its line keeps the first OLD version and gets the latest NEW version
- `ci/auto_update_packages.py` - packages that use a GitLab source, a floating branch tarball or the shared `djunekz/archive` repository are skipped, a package can opt out with `TERMUX_PKG_AUTO_UPDATE=false` in `build.sh`, and packages pinned to a commit (`0.0.0+<sha7>`) are only followed with `--include-commit-pinned`
- `ACCESSIBILITY.md` - new accessibility statement for the CLI (`tas`) and the TUI: supported environments, what works today (every TUI action also available as a CLI command, keyboard shortcuts, light text on a dark background), known limitations (not tested with screen readers, single fixed dark theme, `NO_COLOR` not supported, `Ctrl+I` may behave like `Tab` in some terminals, few shortcuts) and how to report an accessibility barrier through issues, discussions or private email
- Package `unmineable` v0.1.0 - Mining multiple coins cryptocurrency with simple setup and pool unmineable
- `.github/workflows/ci.yml` - new workflow that runs on every push and pull request to `master`: `ruff check`, `ruff format --check`, `mypy` and the `pytest` suite through `make test`
- `Makefile` - documented developer commands: `install`, `test`, `lint`, `format`, `typecheck`, `check` (lint, type check and tests together) and `clean`
- `uv.lock` - dependency lockfile for reproducible installs (`uv sync --extra dev`)
- `.gitignore` - ignores Python caches, build output, virtual environments, `.env`, coverage reports and editor files
- `.env.example` - template listing the supported environment variables (`TERMUX_APP_STORE_HOME`, `TERMUX_APP_STORE_GITHUB_REPO`, `TERMUX_APP_STORE_INDEX_BRANCH`, `TERMUX_APP_STORE_INDEX_URL`, `TERMUX_APP_STORE_MODE`, `TERMUX_APP_STORE_BUILD_SH_SHA256`, `TERMUX_APP_STORE_ALLOW_UNVERIFIED_BUILD_SH`, `TERMUX_APP_STORE_ALLOW_UNVERIFIED_RECIPE`, `XDG_CACHE_HOME`, `PREFIX`)
- `README.md` - new "Development and Testing" section with the test, lint, type check and combined commands
- `requirements-dev.txt` and `[dependency-groups]` in `pyproject.toml` - development dependencies (pytest, pytest-cov, ruff, mypy) declared for pip and uv
- `.github/workflows/build-packages-debs.yml` - new `quality` job that runs ruff, mypy and pytest
- `pyproject.toml` - `[tool.pytest.ini_options]` (`testpaths`, `addopts`) so the pytest configuration lives in the build config
- `ruff.toml` - Ruff lint and format configuration, moved out of `pyproject.toml`
- `.python-version`, `Dockerfile`, `.dockerignore` and `tox.ini` - pinned Python runtime, container build and tox environments (`py312`, `lint`, `type`)
- `CONTRIBUTING.md` - new "Setup", "Code Style" and "Testing" sections, and the quality gates list now mentions Ruff, mypy and pytest
- `termux_app_store/termux_app_store.py` - the main button of the package detail panel now follows the package status: `Install` when the package is not installed, `Update` when a newer version exists and `Open` when the installed version is current; the button also changes colour (blue, yellow, green) and `Ctrl+I` triggers the same action
- `termux_app_store/termux_app_store.py` - `Open` runs the installed tool from the TUI: the commands of the package are read with `dpkg -L` from `$PREFIX/bin` (the command named like the package comes first), a dialog (`RunScreen`) lets you choose the command when there are several and type optional arguments, the TUI is suspended while the command runs and comes back after Enter with the exit code shown in the status bar; a package without a command (for example a library) shows a message instead
- `termux_app_store/termux_app_store.py` - the detail panel now shows `License` and `Size`; `Size` comes from `download_size` in the index and, because every entry in `index.json` is still `Unknown`, falls back to the real size of the `.deb` read from the mirror with a HEAD request in the background (shown as `checking...` until it arrives)
- `termux_app_store/fast_install.py` - `get_remote_deb_size()` reads the `.deb` size from the mirrors and caches it in `~/.cache/termux-app-store/sizes.json`; `estimate_install_seconds()` predicts the installation time from the file size and the speed learned from earlier installs, stored in `speed.json`
- `termux_app_store/store_common.py` - shared helpers `format_size()`, `RateTracker` (speed measured over a sliding 4 second window and smoothed) and `SpeedStats` (small JSON file that remembers the download and install speed between runs, written atomically)
- `tests/test_eta_and_sizes.py` and `tests/test_tui_actions.py` - 36 new tests: size formatting, speed tracking and its persistence, the simulated download and `dpkg` ETA, the remote size lookup, and the TUI button labels, the license and size lines, the `Open` dialog, running a command with arguments and finding the executables of a package; the suite now has 413 tests
- `README.md`, `README.id.md`, `README.th.md`, `README.jp.md`, `README.ch.md` and `README.vi.md` - new centred badge block with 42 badges in six rows: workflows (CI, CLI, CodeQL, Lint, .deb build, index, publish), releases (PyPI version and downloads, Python versions, GitHub release and downloads), quality (Codecov, RepoGrade, Ruff, mypy, pytest, security policy), project (package count read live from `tools/index.json`, platform, architectures, Textual, TUI and CLI, SHA256 verified, no root), community (license, stars, forks, watchers, contributors, issues, pull requests) and activity (last commit, commit activity, languages, code and repository size, code of conduct)
- `termux_app_store/termux_app_store.py` - update banner under the title bar: when installed packages have a newer version it shows how many and the first names (`1 update available: ani-cli`) with an `Upgrade all` button (queues every outdated package once); it disappears when everything is current and refreshes after every install, update and removal
- `termux_app_store/termux_app_store.py` - `Cancel` button (also `Ctrl+X`) while a package is installing: a download stops at the next chunk and its partial file is removed, a build from source is stopped together with all the processes it started, queued installs are dropped, and `dpkg` is never interrupted once it has started; a cancelled install does not fall back to building from source
- `termux_app_store/termux_app_store.py` - activity history (`F4` or the command palette): installs, updates, removals and launches with the time, the result (done, failed or cancelled) and how long they took, kept in `~/.cache/termux-app-store/history.json` (last 300 entries); the detail panel also shows a `Last` line such as `installed 2h ago`
- `termux_app_store/termux_app_store.py` - `Report an issue` (`F5` or the command palette) opens the existing bug report form in the browser already filled with the package and version, the app, Python, Textual, Termux and Android versions, the architecture and the last log lines (the log of the last failed install is used when the screen log is empty); the text is trimmed to stay within the length GitHub accepts and you can review it before sending
- `termux_app_store/termux_app_store.py` - completion notifications through Termux:API for installs and removals that took 8 seconds or more (title, result and a short vibration), switched on and off with `Toggle notifications` in the command palette; nothing happens when `termux-notification` is not installed
- `termux_app_store/termux_app_store.py` - `Shortcut` button in the `Open` dialog creates a Termux:Widget script in `~/.shortcuts` that runs the chosen command with the typed arguments and waits for Enter before closing the window; a file of the same name that was not created by the store is never overwritten
- `termux_app_store/store_common.py` - `ActivityLog`, `Settings`, `format_ago()`, `InstallCancelled`, `terminate_process_tree()` and `watch_cancel()`, plus `write_json_atomic()` and `read_json()` shared with `SpeedStats`
- `tests/test_tui_actions.py` and `tests/test_cancel_and_state.py` - 62 more tests for the banner, cancelling, history, issue links, notifications and shortcuts, and for stopping downloads and builds; the suite now has 475 tests
- `guidebook.py` - the "About" timeline has a v0.10.2 line and the "Using termux-app-store" topic lists the new TUI keys (`Ctrl+X`, `F4`, `F5`, `Ctrl+P`) and a new "TUI -- Buttons and Features" section (Install / Update / Open, Open, Shortcut, update banner, Cancel, history, report an issue, notifications); the troubleshooting topic has entries for `HTTP 429 Too Many Requests` and for an install that is stuck or too slow, and "Getting Help" mentions `F5`; all in English and Indonesian
- `README.md` and `README.id.md` - a table of the TUI buttons and keys under "TUI" (the other translations of the README do not have it yet)
- `FAQ.md` - new answers for running a tool after installing it, reporting a bug from the TUI, where the TUI keeps its history and settings, and notifications when an install finishes
- `PRIVACY.md` - the history, settings and size and speed caches are listed as local data, and a new section explains that `Report an issue` only opens a pre-filled page in the browser and sends nothing by itself

### Changed
- `build-package.sh` - dependency installation now retries up to 5 times with an increasing, randomised back-off and refreshes the apt index between attempts (`Acquire::Retries=5`); this covers the HTTP 429 "Too Many Requests" answers and the transient "Hashes of expected file" mismatches returned by the Termux mirror when many jobs hit it at once
- `.github/workflows/build-packages-debs.yml` - `build-deb` now runs at most 12 matrix jobs at the same time (`max-parallel: 12`) instead of all ~88 at once, so the Termux mirror is no longer rate-limited by one workflow run
- `.github/workflows/build-packages-debs.yml` - `pkg update` and the dependency pre-install inside termux-docker retry 5 times with back-off, and `pkg update` errors are no longer hidden
- `termux_app_store/data/build-package.sh` - packaged copy refreshed so it stays identical to the root `build-package.sh`
- `tests/test_fast_install_security.py` - the dependency-block test now covers the new behaviour: success, a transient failure that succeeds on retry, a missing dependency that stops the build with `FATAL`, and `pkg` failing while every dependency is already installed; the harness stubs `sleep` and `dpkg`, so the tests run instantly and never touch the real apt state
- `guidebook.py` - the "About" timeline now continues from v0.2.6 up to v0.9.1 (v0.3.0, v0.4.0, v0.4.5, v0.8.5 and v0.9.1) in both languages; the Indonesian timeline was also missing v0.2.6 and now matches the English one
- `guidebook.py` - "How to Install" has a new "Option 3 -- Signed apt repository" (`./tasctl install-repo`, then `pkg update`), and "How to Uninstall" shows how to remove the repository with `./tasctl uninstall-repo`; both are written in English and Indonesian
- `guidebook.py` - the "Using tasctl" command list now includes `install-repo` and `uninstall-repo`, matching `tasctl help`
- `guidebook.py` - the header comment lines are removed from the source; the script has no `#` comments apart from the shebang
- `pyproject.toml` - new `[tool.mypy]` and `[tool.coverage.run]` configuration; `ruff` and `mypy` added to the `dev` extra
- Python sources and tests - import order fixed, unused f-string prefixes removed and the code formatted with `ruff format` (31 files); behaviour is unchanged and all 352 tests pass
- `INSTALL.md` - "Running from Source" now installs the dev extra, runs `make test` and points to `.env.example` and `uv.lock`
- Package `unmineable` v0.1.5 - Updated metadata
- `termux_app_store/fast_install.py` - the download ETA is now computed from the speed measured while downloading (sliding window, smoothed) instead of a fixed 200 KB/s guess, starts from the speed of the last download and adds the estimated installation time; it is refreshed every 0.5 seconds
- `termux_app_store/fast_install.py` - `install_deb()` accepts an optional `eta_fn`, reports an estimate instead of a fixed 500 KB/s guess, moves the progress from 85 to 98 percent while `dpkg` runs instead of jumping, and learns the real installation speed for the next run
- `termux_app_store/termux_app_store.py` - the progress bar label is now `ETA mm:ss`; when no explicit estimate is given (for example a build from source) the ETA is derived from how fast the percentage has been moving, and it is only shown once the rate is meaningful
- `termux_app_store/termux_app_store.py` - after an install or uninstall the list keeps the selected package and the log stays visible, instead of jumping back to the first package and clearing the log
- `termux_app_store/termux_app_store.py` - package data now keeps `license`, `download_size` and `homepage` from the index, and the local `build.sh` loader reads `TERMUX_PKG_LICENSE`
- `tools/index.json` and `termux_app_store/data/index.json` - regenerated with `tools/build.py` so `depends` and `recipe_sha256` match the corrected recipes; the packaged copy also catches up for `broot`, `dust`, `pmcli` and `termux-sync`
- `build-tester.py` and `tools/termux-build-init.sh` - no longer list or add `python-setuptools` as a Termux package (`python-wheel` is installed with pip)
- `termux_app_store/fast_install.py` - `fast_install()`, `download_deb()`, `install_deb()` and `_fallback_build_from_source()` accept an optional `cancel` event; the build script now runs in its own session when a cancel event is given so it can be stopped as a whole
- `termux_app_store/termux_app_store.py` - the status of every package is read with one `dpkg-query` call in the background instead of one call per package, which keeps the update banner fast on a phone
- `termux_app_store/termux_app_store.py` - `Open` dialog returns the chosen action together with the command, and `run_external()` takes the package name so launches are recorded in the history
- `termux_app_store/__init__.py`, `pyproject.toml`, `uv.lock` and `CITATION.cff` - the version is raised from 0.9.1 to 0.10.2 and `date-released` in `CITATION.cff` is 2026-11-04, matching this heading
- `INSTALL.md`, `FAQ.md`, `TROUBLESHOOTING.md` and `SUPPORT.md` - now state that they apply to v0.10.2 and later
- `TROUBLESHOOTING.md` and `ACCESSIBILITY.md` - the list of TUI keyboard shortcuts now includes `Ctrl+X`, `F4` and `F5`, and `Ctrl+I` is described as install, update or open
- `FAQ.md` - the answer about an install that seems to freeze explains the `Cancel` button and that `dpkg` is never interrupted
- `ARCHITECTURE.md` - the UI layer, the application core and the concurrency model describe the update banner, the history, the open dialog and the shared cancel event
- `ci/update_citation.py` - the examples in its help text use v0.10.2 and v0.10.3

### Fixed
- `build-package.sh` - a failed `pkg install` of `TERMUX_PKG_DEPENDS` was only a warning, so the build carried on without the toolchain and died later with `cargo: command not found`, `go: command not found` or `npm: command not found`; the build now stops with a `FATAL` message naming the missing dependencies once all retries are used (workflow run #136: `aichat` v0.30.0, `brutespray` v2.7.2 and `pnpm` v12.14.0)
- `.github/workflows/build-packages-debs.yml` - a dependency that still could not be installed after the retries was only a warning (`could not install dependency`); the job now exits with status 1 right there
- `packages/dalfox` - `dalfox` v3.2.4 is a Rust project (`Cargo.toml`, no Go sources), but the recipe still built it as a Go program and failed with `malformed import path "*.go": invalid char '*'`; it now depends on `rust` and installs with `cargo install --locked --path . --root "$TERMUX_PREFIX"` (workflow run #136)
- `packages/pnpm` - `termux_step_make_install()` now creates `$TERMUX_PREFIX/lib/node_modules` before copying, so it no longer fails with `cp: cannot create directory '.../lib/node_modules/pnpm': No such file or directory` when the directory does not exist yet
- `packages/*` - 29 recipes declared `python-setuptools` in `TERMUX_PKG_DEPENDS`, a package that does not exist in the Termux repository, so `pkg install` failed 5 times and the job ended with `could not install dependency: python-setuptools`; the dependency is removed from `auxscan`, `clickjacking-tester`, `cloudflair`, `cmseek`, `cmsmap`, `commix`, `crowbar`, `cupp`, `djangohunter`, `dnsrecon`, `elpscrk`, `eternal-scanner`, `goblinwordgenerator`, `holehe`, `hunner`, `instareporter`, `ipgeolocation`, `killchain`, `lazymux`, `myserver`, `orchat`, `parsero`, `photon`, `ssrfmap`, `sublist3r`, `termux-sync`, `termux-tui`, `xeuledoc` and `xsstrike`; `setuptools` is still installed with pip by each recipe
- `packages/lazymux`, `packages/tui-info`, `packages/tui-notes` and `packages/zorabuilder` - other dependency names that do not exist in Termux: `python-core` is removed, `gcc` is replaced by `clang` and `binutils-is-llvm` by `binutils`
- `packages/sublist3r` - the pip line contained `argparse;python_version`, where the `;` ran `python_version` as a separate shell command; it now installs `argparse`, `dnspython` and `requests`
- `.github/workflows/build-packages-debs.yml` - `unmineable` v0.1.5 failed to install `cmake` because the Termux mirror picked inside termux-docker (`mirror.textcord.xyz`) answered HTTP 429 and apt reported the repository as not signed; the job now writes `sources.list` with an official mirror and moves to the next one (`packages-cf.termux.dev`, `packages.termux.dev`, `grimler.se`) on every retry, clearing the apt lists each time
- `termux_app_store/termux_app_store.py` - `Open homepage` used a `url` field that never existed in the index and always fell back to a GitHub search; it now opens the `homepage` of the package
- `termux_app_store/termux_app_store.py` - the package list was rebuilt before the old entries were removed, so the selected row could point at the wrong package after the list changed, and `Show installed packages` left a search text behind that emptied the list on the next refresh; the list is now refreshed in a worker that waits for the old entries to go, and rapid typing in the search box cancels the previous refresh

### Update
- Package `termux-sync` v1.2.8 → v1.3.5
- Package `uv` v0.13.4 → v0.13.6
- Package `infoooze` v1.1.9 → v1.2.2
- Package `pnpm` v12.14.0 → v12.16.1
- Package `unmineable` v0.1.0 → v0.1.5
- Package `pmcli` v0.1.0 → v0.2.5
- Package `broot` v1.61.0 → v1.62.0
- Package `dust` v1.2.6 → v1.2.7

### Removed
- Package `dumpzilla` - Removed

---

## [v0.9.1] - 2026-10-21

### Added
- `ci/sign_release.sh` - shared signing script used by both `build-termux-repo.yml` and `build-packages-debs.yml`; it refuses to sign with any key other than the pinned fingerprint, signs `Release` into `InRelease` and `Release.gpg`, publishes the public key and verifies both signatures with `gpgv` before the push
- `SECURITY.md` - new "APT Repository Signing Key" section with the key ID and fingerprint, so the fingerprint can be checked through a channel independent of the download host
- `ci/gen_index.py` - the `index.html` generator for the GitHub Pages repository, moved out of the base64 blob that was embedded in `build-termux-repo.yml` so it can be read, reviewed and diffed
- `.github/workflows/build-termux-repo.yml` - new signing step that runs `ci/sign_release.sh`: `dists/termux/Release` is signed into `InRelease` and `Release.gpg` with the key from the `GPG_PRIVATE_KEY` secret (`GPG_PASSPHRASE` optional), and the public key is published as `termux-app-store.gpg` (binary, for apt `signed-by`) and `termux-app-store.asc` (armored)
- `install-repo.py`, `tasctl`, `doctor.py` - mandatory key pinning: the signing key fingerprint `D39134A177717A5BEBEEAE7105D70CDBB6D80295` is built in, and a downloaded key is rejected unless the file holds exactly one primary key with that fingerprint, with only public-key, user-id, subkey and signature packets; the check is pure Python (no `gpg` required) and `TAS_KEY_FPR` can override the pin for key-rotation tests

### Security
- `install-repo.py`, `doctor.py`, `tasctl` - the installed signing key is now stored with mode 0600 instead of 0644 (CodeQL `py/overly-permissive-file`, alert #237); Termux runs `apt` as the same user that owns the file, so no other account needs read access
- `install-repo.py`, `tasctl`, `doctor.py`, `ci/gen_index.py` - the apt repository entry no longer uses `deb [trusted=yes]`, which turned off signature verification for the whole repository; the entry is now `deb [signed-by=$PREFIX/etc/apt/keyrings/termux-app-store.gpg] https://djunekz.github.io/termux-app-store termux main`
- `install-repo.py`, `tasctl`, `doctor.py` - the signing key is downloaded over HTTPS, size-limited, checked to be a binary OpenPGP public key and written atomically with mode 0644; if the key cannot be downloaded or validated the repository is not added and nothing falls back to `trusted=yes`
- `install-repo.py`, `tasctl`, `doctor.py` - an existing `tas.list` with the old `trusted=yes` entry is detected and migrated to `signed-by`; `doctor.py` reports it as a warning and `--fix` migrates it
- `.github/workflows/build-termux-repo.yml` - the workflow fails when `GPG_PRIVATE_KEY` is not set instead of publishing an unsigned repository; the private key lives in a temporary `GNUPGHOME` that is removed on exit and the passphrase is read from a mode 0600 file, not the command line

### Changed
- `termux_app_store/__init__.py` - `run_tui()` and `run_cli()` are now thin wrappers that import their modules on first call, so `import termux_app_store` no longer loads the TUI and CLI modules (and therefore `textual`) up front; `from termux_app_store import run_tui, run_cli` keeps working
- `install-repo.py` - `remove_repo()` and the "remove this repository" hint now delete the keyring file together with `tas.list`
- `tasctl` - `uninstall-repo` removes `tas.list` and the keyring file
- `install-repo.py` - when stdin is not a terminal (`curl ... | python`) the prompts use their default answer instead of treating end-of-input as "no", so `pkg update` runs as intended
- `install-repo.py`, `tasctl`, `doctor.py` - `tas.list` now contains only the repository line, without comment lines
- `.github/workflows/build-termux-repo.yml` - runs `ci/gen_index.py` instead of decoding an embedded base64 script; installs `gnupg` and `gpgv`; also triggers when `install-repo.py` or `ci/gen_index.py` change; the redundant `# v7` suffix on the pinned `actions/checkout` lines is removed
- `ci/gen_index.py` - the Repository tab of the generated page shows the one-line signed install command and the two manual steps (key, then `signed-by` entry) and warns against `[trusted=yes]`
- `install-repo.py`, `tasctl`, `doctor.py`, `ci/gen_index.py`, `.github/workflows/build-termux-repo.yml` - hash comments removed from the source

### Fixed
- `termux_app_store/fast_install.py`, `termux_app_store/termux_app_store.py`, `termux_app_store/termux_app_store_cli.py` - removed the module-level cyclic import (CodeQL `py/unsafe-cyclic-import`, alerts #213 to #221 and #239, and `py/cyclic-import`, alert #222); inside the package folder `from termux_app_store import store_common` was resolved to the sibling file `termux_app_store.py` instead of the package, so `fast_install` and `termux_app_store` imported each other; the three files now use `from . import store_common`, and the existing fallbacks for running as a script are unchanged
- `termux_app_store/termux_app_store.py`, `termux_app_store/termux_app_store_cli.py` - the `except Exception: pass` blocks flagged as empty (CodeQL `py/empty-except`, alerts #231 and #232) now return `None` or use `contextlib.suppress(Exception)`; behaviour is the same
- `termux_app_store/termux_app_store.py`, `termux_app_store/termux_app_store_cli.py`, `termux_app_store/fast_install.py` - removed the unused module variables `_PKG_NAME_RE` and `_SHA256_RE` (CodeQL `py/unused-global-variable`, alerts #210 to #212)
- `ci/gen_index.py` - the bare `except:` that also caught `BaseException` now catches only `OSError` and `ValueError`, so Ctrl-C and `SystemExit` are no longer swallowed (alert #236); removed the unused `sys` import (alert #234)
- `doctor.py` - removed the unused `stat` import (alert #238)
- `guidebook.py` - `subprocess` was used by `cls()` but never imported, which raised `NameError` as soon as the screen was cleared; the import is added
- `build-tester.py` - removed four local variables that were assigned but never used
- unused imports removed from `termux_app_store/main.py`, `termux_app_store/termux_app_store.py`, `termux_app_store/termux_app_store_cli.py`, `termux_app_store/core/package.py`, `termux_app_store/core/binary_core.py`, `termux_app_store/utils/installer.py`, `tools/build.py` and the files under `tests/`
- `install-repo.py` - `run_pkg_update()` always returned `True`, even when `pkg update` failed, so the installer could report success after a failed update; it now returns `False` on a non-zero exit code, `main()` shows "Repository added, but pkg update failed" instead of the green success banner, and the script exits with status 1
- `tasctl` - `install-repo` printed "Repository added" even when `pkg update` failed; it now warns and exits with status 1
- `.github/workflows/build-packages-debs.yml` - the package publish job regenerated `Packages` and `Release` but never re-signed them, which would have left `InRelease` and `Release.gpg` stale and broken `apt update` after every package build; it now signs through `ci/sign_release.sh` before pushing
- Open P0 finding: APT authentication - the repository published a `Release` file but no `InRelease` or `Release.gpg`, so clients could only use it with `trusted=yes`; the repository is now signed and clients verify it

---

## [v0.8.5] - 2026-10-20

### Added
- `tests/test_fast_install_security.py` - regression tests for checksum-gated cache and install, recipe and index checksums, the packaged `build-package.sh`, the build workflow (full SHA256, fail-closed steps, pool handling, docker step) and the recipe fixes below
- `termux_app_store/data/build-package.sh` - copy of `build-package.sh` shipped inside the wheel; a test keeps both files identical
- `tools/build.py` - every index entry now carries `recipe_sha256`, the SHA256 of the package's `build.sh`
- `termux_app_store/store_common.py` - one shared module for the logic that used to be copied into the CLI, the TUI and `fast_install.py`: version comparison, package-name validation, app-root resolution and cache, index cache, the mirror list, `build-package.sh` handling and recipe download
- `tests/test_store_common.py`, `tests/_loader.py` - tests for the shared module, plus checks that fail if this logic is copied back into the CLI, the TUI or `fast_install.py`

### Security
- `termux_app_store/fast_install.py` - `get_cached_deb()` no longer returns a cached `.deb` when no SHA256 is available; the cache path now requires a verified checksum like a fresh download
- `termux_app_store/fast_install.py` - when `index.json` has no `sha256_by_arch`, the checksum is fetched from the `.deb.sha256` file on the `gh-pages` branch via GitHub raw, a source separate from the CDN mirrors that serve the `.deb`; without any trusted checksum the binary is refused and the source-build fallback is used
- `termux_app_store/fast_install.py` - index responses are schema-validated before being cached; cache and index files are written atomically; package name, version and architecture are validated before being used in paths and URLs
- `termux_app_store/fast_install.py` - `install_deb()` now retries `dpkg -i` after `apt-get install -f` instead of returning the old failing exit code
- `termux_app_store/fast_install.py`, `termux_app_store/termux_app_store.py`, `termux_app_store/termux_app_store_cli.py` - a downloaded `build-package.sh` is refused unless `TERMUX_APP_STORE_BUILD_SH_SHA256` is set; `TERMUX_APP_STORE_ALLOW_UNVERIFIED_BUILD_SH=1` is the explicit opt-out
- `termux_app_store/termux_app_store_cli.py` - `_direct_deb_install()` refuses a `.deb` without an expected SHA256
- `termux_app_store/core/binary_core.py` - `get_best_binary()` refuses cache and downloads when no SHA256 is given
- `.github/workflows/build-packages-debs.yml` - default permission is `contents: read`; only the publish job has `contents: write`; matrix values moved to `env:` instead of `${{ }}` interpolation in shell; a prebuilt `.deb` checksum mismatch or missing checksum now fails the job instead of printing a warning; publish job writes `gh-pages/tools/index.json` with `sha256_by_arch`
- `ci/run_fix_sha256.py` - the auto-fix PR is no longer squash-merged automatically; a SHA256 mismatch on a tag-pinned source can mean a moved or tampered tag, so the new hash needs human review
- `.github/workflows/lint-checker-report.yml` - PR number and status read from the artifact are validated, the PR is checked against the head SHA of the run that produced the artifact, and outputs use a random delimiter, so a crafted artifact can no longer forge labels or comments
- `.github/workflows/pr-checker.yml` - random output delimiter, `persist-credentials: false` on the untrusted checkout
- `.github/workflows/update_index.yml`, `.github/workflows/update_log.yml`, `.github/workflows/cli-ci.yml` - step values moved to `env:` instead of `${{ }}` in shell, package names validated, `cli-ci.yml` permissions reduced to `contents: read`, `actions/checkout` and `actions/setup-python` pinned to commit SHAs
- `README.jp.md`, `README.th.md`, `README.ch.md`, `README.vi.md`, `README.in.md`, `README.id.md`, `README.md` - offline-first and cloud-free claims replaced and SHA256 described as integrity checking in every language
- `.github/workflows/build-packages-debs.yml` - the prebuilt-.deb checksum is no longer truncated to 16 characters: the full 64-character SHA256 is required and compared exactly (the old prefix comparison is gone)
- `.github/workflows/build-packages-debs.yml` - a recipe change with the same version now triggers a rebuild: the cache key includes the `build.sh` hash and the cache no longer falls back to stale entries through `restore-keys`
- `.github/workflows/build-packages-debs.yml` - build failures are no longer masked: the termux-docker build propagates its exit code, a missing .deb fails the job, `termux_step_make_install` and recipe errors fail the repack, an empty artifact upload is an error, and the publish job marks the run failed if any package build failed while still publishing the packages that succeeded
- `.github/workflows/build-packages-debs.yml` - package name, version and source URL taken from `build.sh` are validated before they are placed into the build matrix
- `.github/workflows/build-packages-debs.yml` - a forced rebuild no longer purges every .deb from the `gh-pages` pool: only the entries of packages that were rebuilt successfully are replaced, so packages whose build failed keep their last published binary
- `.github/workflows/update_index.yml`, `tools/build.py` - change detection compares `recipe_sha256` together with the version; an index without the field does not trigger a mass rebuild
- `termux_app_store/fast_install.py`, `termux_app_store/termux_app_store_cli.py`, `termux_app_store/termux_app_store.py`, `pyproject.toml`, `MANIFEST.in` - `build-package.sh` ships inside the wheel, so the source-build fallback works after `pip install` without downloading or pinning it; a missing recipe is downloaded only if it matches `recipe_sha256` from the index
- `README.md`, `README.id.md` - the mirror diagram now matches the implementation (fastest reachable mirror: Cloudflare CDN, GitHub Pages, jsDelivr; raw GitHub is not a .deb mirror)
- `termux_app_store/store_common.py` - the CLI and the TUI downloaded `packages/<name>/build.sh` without any checksum check; the recipe is now verified against `recipe_sha256` from the index, as `fast_install` already did, and refused when the index has no checksum (`TERMUX_APP_STORE_ALLOW_UNVERIFIED_RECIPE=1` is the explicit opt-out)

### Removed
- Packages `gemail-hack`, `hammer`, `zerodoor`, `ghosttrack` removed from the catalog: their descriptions state credential brute-forcing, DDoS, backdoor generation and location/number tracking with no stated defensive use
- Package `dbd` removed from the catalog (dual-use backdoor-style tool)

### Changed
- `README.md`, `INSTALL.md`, `PRIVACY.md`, `pyproject.toml` - wording aligned with actual behavior: no "offline-first"/"no cloud dependency" claims, SHA256 described as integrity checking rather than publisher authentication, install command unified to `pip install termux-app-store`, network use documented, "Official Developer" replaced with an unambiguous maintainer line
- `termux_app_store/termux_app_store_cli.py`, `termux_app_store/termux_app_store.py`, `termux_app_store/fast_install.py` - the duplicated functions are removed and the three entry points call `store_common`; the CLI shrinks by about 160 lines and the TUI by about 157; the command output and exit codes are unchanged
- `termux_app_store/store_common.py` - the mirror list and the index URLs are defined once; the CLI's own fallback list (which still ranked GitHub Pages first and listed raw GitHub as a .deb mirror) is gone
- `tests/test_cli.py`, `tests/test_version.py` - the tests now run the real functions; they used to test private copies of `_ver_tuple`, `get_status` and `CMD_ALIASES`, and the alias test asserted 15 aliases while the CLI has 28
- Package `dumpzilla` v1.0.0 - Updated metadata

### Fixed
- `doctor.py` - `_sh()` ran every check command with `subprocess.run(cmd, shell=False)` while every caller passed a shell-syntax string (pipes, `2>/dev/null`, `||`); with `shell=False` the whole string was treated as a single executable name, so it always failed silently and returned `("", 1)` — this caused false failures across almost the entire report (`pip` reported "not found", `TAS importable` failed, and `build.sh scan` reported all 93 packages as `syntax` errors even though `bash -n` was never actually able to run). Changed to `shell=True` so these checks now reflect the real environment state
- `doctor.py` - `run_fix()` executed a check's fix (`fix_cmd`/`fix_fn`) but never re-ran the originating check afterward, so `--fix` could report "OK Fix applied" for an item while the summary counts, exit code, and printed status still showed the pre-fix `WARN`/`FAIL`. `run_fix()` now returns whether the fix succeeded, and `main()` re-runs the check function and updates the result whenever a fix was applied
- `pkg-scaffold.py` - the wizard blindly defaulted to "Python script" with an entrypoint guessed as `<name>.py` whenever no build system file (Cargo.toml, package.json, etc.) was found, so repos without that file (e.g. `mining`, which only has `install` and `request`) produced a `build.sh` that always failed to build. It now scans the repo root (extensions and shebangs of extensionless scripts), detects the method from real files, lists the runnable files it found, defaults to "Other / manual" when nothing is recognised, and refuses an entrypoint that does not exist in the repo root unless the user confirms
- `.github/workflows/build-packages-debs.yml` - `github.event.inputs.package`/`.force` were interpolated directly into a `run:` shell block via `${{ }}` (GitHub Actions script-injection pattern, CWE-94); moved to `env:` and referenced as shell variables instead; added a package-name character check before the value is used in `rm -f`
- `.github/workflows/repin-floating-sources.yml` - `github.event.inputs.packages` had the same direct-interpolation issue; moved to `env:`, added a character allowlist check before the value is word-split and passed to `ci/repin_floating_sources.py`
- `.github/workflows/build-packages-debs.yml` - the docker build step lost the package name: termux-docker does not forward `-e` variables into the container, so `build-package.sh` ran with an empty name (`FATAL No package specified`); the name and dependency list are now passed through files in the mounted work directory and the step fails clearly if the name is empty
- `.github/workflows/build-packages-debs.yml` - `HOME` was set to `/root`, which the non-root container user cannot write to, so cargo and Go builds failed with `Permission denied`; `HOME` is now the Termux home with a temporary-directory fallback, and `make`, `clang` and `binutils` are installed before every build
- `.github/workflows/build-packages-debs.yml` - dependencies are installed one by one with three attempts, and a dependency that still fails is reported by name instead of being hidden
- `build-package.sh`, `termux_app_store/data/build-package.sh` - a failed dependency install was reported as "Dependencies installed" and its log was deleted; it now prints a warning with the last lines of the log
- `termux_app_store/fast_install.py`, `pkg-scaffold.py` - CodeQL alerts: the empty `except` blocks around the index cache are replaced by `_load_cached_index()` with specific exceptions, an unused variable and a duplicate `import re` are removed, and the default-branch lookup now catches `ValueError` and `AttributeError`
- `packages/pnpm/build.sh` - declares `nodejs`, without which `npm` and `lib/node_modules` were missing
- `packages/hash-buster/build.sh` - upstream `make install` calls `sudo` and writes to `/usr/local/bin`; the recipe now installs `hash.py` as `$PREFIX/bin/buster` directly, declares `python` and `python-pip` and bundles `requests`
- `packages/termux-fm/build.sh` - the Makefile linked `-lselinux`, which does not exist in Termux; the recipe links `-landroid-selinux` (from `libandroid-selinux`) and installs the binary directly instead of using the upstream setuid `make install`
- `packages/binwalk/build.sh` - declares `pkg-config` and `fontconfig`, needed by the `fontconfig-sys` crate
- `packages/pmcli/build.sh` - sets `OPENSSL_NO_VENDOR=1` and `OPENSSL_DIR` so the Termux OpenSSL is used instead of building a vendored copy that required `perl`
- `termux_app_store/store_common.py` - a cache file with a missing or empty `app_root` was read as the current directory and accepted when that directory happened to be a valid root

### Update
- Package `merlin` v1.1.2 → v1.1.3
- Package `tdoc` v2.2.4 → v2.3.0

---

## [v0.4.5] - 2026-07-30

### Fixed
- `termux_app_store/termux_app_store.py` & `termux_app_store/termux_app_store_cli.py` - `ensure_build_package_sh()` now runs a `bash -n` syntax check and supports optional SHA256 pinning (`TERMUX_APP_STORE_BUILD_SH_SHA256`, same variable used by `fast_install.py`) before saving a `build-package.sh` downloaded automatically from GitHub; refuses to use it if verification fails
- `termux_app_store/termux_app_store.py` & `termux_app_store/termux_app_store_cli.py` - `ensure_package_files()` now runs a `bash -n` syntax check on a per-package `build.sh` before writing it to disk, refusing to save a file that fails to parse as valid bash
- `build-package.sh` - the two heredoc wrappers (`bin/$PACKAGE`) no longer use unquoted `$(basename $BIN_FILE)`; now `$(basename "$BIN_FILE")` so it doesn't break when the main script's filename contains spaces
- `build-package.sh` - added an audit trail (SHA256 of `build.sh` itself) and an explicit warning before `source "$BUILD_SH"` is executed
- `build-package.sh` - the `TERMUX_PKG_SHA256=SKIP` warning is now more prominent so it isn't overlooked
- `termux_app_store/termux_app_store.py` & `termux_app_store/termux_app_store_cli.py` - added package name validation (`is_safe_pkg_name`) before the name is used to build filesystem paths, closing a potential path traversal in `ensure_package_files()`, `cleanup_package_files()`, and `cmd_uninstall()` (e.g. a package name containing `../` could have triggered `shutil.rmtree()` outside the intended directory)
- `termux_app_store/core/binary_core.py` - `download_from_mirror()` now refuses to download a binary without a SHA256; `get_best_binary()` also re-verifies the hash of files already present in the local cache, not just newly downloaded ones
- `termux_app_store/core/validator.py` - an empty `source.sha256` (`""`) is now treated as invalid, previously it passed validation silently
- `termux_app_store/fast_install.py` - `.deb` installation is now refused if `index.json` doesn't provide a SHA256 for the relevant architecture (applies to both cached and newly downloaded files)
- `termux_app_store/fast_install.py` - `_fallback_build_from_source()` now runs `bash -n` (syntax check) and supports optional SHA256 verification (`TERMUX_APP_STORE_BUILD_SH_SHA256`) before executing a `build-package.sh` downloaded automatically from GitHub
- `doctor.py` - paths interpolated into `fix_cmd` (`BIN_TAS`, binary path, output directory) are now quoted with `shlex.quote()` before being run through the shell
- `guidebook.py` - `cls()` no longer uses `shell=True` to run `clear` on Linux/Termux; `shell=True` is only kept for `cls` on Windows

### Update
- Package `tdoc` v2.1.1 → v2.2.0
- Package `merlin` v1.0.0 → v1.1.0
- Package `instareporter` v1.0.0 → v1.0.1
- Package `termux-tui` v2.7.3 → v2.9.5
- Package `termux-sync` v1.1.1 → v1.2.3
- Package `auxscan` v1.0.0 → v0.0.0+4551c2f
- Package `clickjacking-tester` v1.0.0 → v0.0.0+d75d5fc
- Package `cloudflair` v1.0.0 → v0.0.0+13e3d80
- Package `cmsmap` v1.0.0 → v0.0.0+59dd0e2
- Package `cupp` v1.0.0 → v0.0.0+616a7b0
- Package `dbd` v1.0.0 → v1.50
- Package `djangohunter` v1.0.0 → v0.0.0+a5a715e
- Package `dnsmap` v1.0.0 → v0.0.0+d2f89e0
- Package `doona` v1.0.0 → v0.0.0+7a4796c
- Package `elpscrk` v1.0.0 → v0.0.0+53caddb
- Package `fbvid` v1.0.0 → v0.0.0+3786551
- Package `fuckshitup` v1.0.0 → v0.0.0+91e555c
- Package `gemail-hack` v1.0.0 → v0.0.0+34d9ba2
- Package `get` v1.0.0 → v0.0.0+14b0bc3
- Package `ghosttrack` v1.0.0 → v0.0.0+a5cb8ad
- Package `goblinwordgenerator` v1.0.0 → v0.0.0+6afad56
- Package `hammer` v1.0.0 → v0.0.0+e63fbd7
- Package `hash-buster` v1.0.0 → v3.0
- Package `holehe` v1.0.0 → v0.0.0+14da70f
- Package `ht-wps-breaker` v1.0.0 → v0.0.0+e218bdf
- Package `hunner` v1.0.0 → v0.0.0+5e46a45
- Package `ip-tracker` v1.0.0 → v0.0.0+728535e
- Package `killchain` v1.0.0 → v0.0.0+fef616f
- Package `lalin` v1.0.0 → v0.0.0+ab55979
- Package `lazymux` v1.0.0 → v0.0.0+3b4e747
- Package `myserver` v1.0.0 → v1.0
- Package `parsero` v1.0.0 → v0.0.0+e5b585a
- Package `red-hawk` v1.0.0 → v0.0.0+fa54e23
- Package `ssrfmap` v1.0.0 → v0.0.0+69103b2
- Package `termux-ai` v1.0.0 → v0.0.0+7e1b8ff
- Package `termuxalpine` v1.0.0 → v0.0.0+6c5d10c
- Package `the-eye` v1.0.0 → v0.0.0+51cfb45
- Package `userfinder` v1.0.0 → v0.0.0+a08a9a6
- Package `xeuledoc` v1.0.0 → v0.0.0+8a500d1
- Package `zerodoor` v1.0.0 → v0.0.0+e287b64

### Changed
- Package `termstyle` v2.0.0 - Updated metadata
- Package `termuxbackup` v1.0.0 - Updated metadata

### Added
- Package `padrelivio` v1.0.0 - ASCII art of Padre Livio Fanzaga

---

## [v0.4.1] - 2026-05-16

### Fixed
- `termux_app_store.py` — `consume_worker_queue()` was calling `asyncio.to_thread(self.run_build_sync, name)` which bypassed the Binary Cache and Fast Install pipeline entirely, going straight to source build; fixed to `await self.run_install(name)` so the correct install pipeline is used
- `termux_app_store.py` — `run_install()` was full of `call_from_thread()` calls but runs on the main async loop (not a worker thread); Textual raised `RuntimeError: call_from_thread must run in a different thread`; fixed by replacing all `call_from_thread(lambda: setattr(...))` with direct attribute assignment and direct method calls
- `termux_app_store.py` — `fast_install()` inside `run_install()` was previously called synchronously, blocking the event loop; wrapped in `await asyncio.to_thread(...)` so it runs in a worker thread without freezing the UI
- `termux_app_store.py` — `_build_from_source_with_progress()` used keyword-based progress heuristic (`"Installing"` → 60, `"Building"` → 80) but the actual build log order is `Building` before `Installing Files`, causing progress to go **80% → 60%** (backwards); replaced with an ordered stage map so progress only ever moves forward
- `termux_app_store.py` — duplicate install path: `run_install()` had both a `FastInstaller.install()` branch and a `fast_install()` branch; the first branch ran without `progress_fn` or `eta_fn`, causing progress to reset when falling through to the second branch; removed the `FastInstaller` branch and unified to a single `fast_install()` call with all callbacks wired
- `fast_install.py` — `_progress()` inside `fast_install()` had no monotonic guard; `install_deb()` hardcodes progress to 85 then `_fallback_build_from_source()` reset it back to 10, causing visible up-and-down jumps; added `_current_pct` guard so progress can only increase
- `fast_install.py` — fallback to source build called `_progress(10)` unconditionally after download failure, resetting a value that may already be higher; removed the reset

### Added
- `termux_app_store.py` — `SimpleProgressBar` widget: replaces Textual's built-in `ProgressBar` which had a broken ETA timer displaying `00:0` (seconds not zero-padded) on the Textual version shipped with Termux; custom widget renders `━━━── 80% 01:23` with a proper `MM:SS` countdown
- `termux_app_store.py` — `SimpleProgressBar.set_eta(seconds)`: accepts remaining time in seconds, records a start timestamp, and counts down in real time via `get_remaining()`; timer only ticks when ETA is active, no unnecessary refreshes at idle
- `fast_install.py` — `eta_fn` callback parameter added to `fast_install()` and `download_deb()`; during download, ETA is calculated from real measured speed (`remaining_bytes / speed`) plus a fixed install-phase estimate (`file_size / 500 KB/s`); on cache hit, ETA is estimated from cached file size
- `termux_app_store.py` — `_build_from_source_with_progress()`: ETA set to 180 seconds at start of source build as a baseline estimate; progress mapped to 16 ordered build stage keywords (`Downloading`, `Extracting`, `termux_step_make`, `Building .deb`, `Unpacking`, `Setting up`, etc.)

### Changed
- Package `termux-tui` v2.7.0 - Updated metadata
- `termux_app_store.py` — `_fetch_online_worker()`: previously called `refresh_list()` unconditionally after every online fetch, causing the package list to flicker and reset cursor on every TUI open; now compares fetched package names against the current list and skips refresh if nothing changed
- `termux_app_store.py` — `refresh_list()`: added `preserve_selection=True` mode; when called after an online sync, restores the previously highlighted package instead of jumping back to the first item
- `termux_app_store.py` — `SimpleProgressBar` interval: previously refreshed every 1 second unconditionally even when no install was running, contributing to TUI flicker; now only triggers a repaint when ETA is actively counting down

### Update
- Package `termux-tui` v1.0.2 → v2.4.0

---

## [v0.4.0] - 2026-05-12

### Added
- `fast_install.py` — new fast install engine: download pre-built `.deb` directly from mirror pool instead of compiling from source; supports mirror fallback, local `.deb` cache (TTL 7 days), progress callback, and SHA256 verification via `sha256_by_arch`
- `fast_install.py` — `_is_prebuilt_deb()`: detects package type from `SRCURL`; packages with `.deb` SRCURL (e.g. `basic`) are downloaded directly from developer's official release URL with SHA256 verification; source packages download from pool mirror
- `fast_install.py` — `_resolve_srcurl()`: expands `${TERMUX_PKG_VERSION}` variable in SRCURL so download URLs are always resolved correctly
- `tools/mirrors.json` — new mirror registry: defines primary (GitHub Pages), Cloudflare CDN, jsDelivr CDN, and raw GitHub as fallback mirrors; also stores `binary_cache` and `incremental_build` config
- `termux_app_store_cli.py` — `cmd_search <query>` / `find <query>`: search packages by name or description, shows version + install status per result
- `termux_app_store_cli.py` — `fix-install <pkg>` / `--fix-install <pkg>`: force install using `build-package.sh` from source, bypassing fast install and cache
- `termux_app_store_cli.py` — multi-package install: `install` now accepts multiple package names (`tas install tdoc pymaker baxter`), installs sequentially, prints summary
- `termux_app_store_cli.py` — multi-package uninstall: `uninstall` / `remove` now accepts multiple package names, uninstalls sequentially, prints summary
- `termux_app_store.py` — TUI system commands added: `Check mirrors`, `Cache info`, `Clear cache` accessible from Command Palette
- `termux_app_store.py` — `run_build_sync()` replaced with fast install engine: install button now downloads pre-built `.deb` from mirror instead of compiling
- `core/binary_core.py` — `BinaryCache` class: manages local `.deb` cache, downloads from mirrors, verifies SHA256, cleans expired entries; uses only stdlib (no aiohttp)
- `core/mirrors.py` — `MirrorManager` + `Mirror` dataclass: loads mirror list from `tools/mirrors.json`, provides `get_best_mirror()` and `get_enabled_mirrors()`
- `core/package.py` — `Package` dataclass for structured package metadata
- `core/validator.py` — `PackageValidator` + `validate_package()`: validates package metadata completeness
- `core//__init__.py` — new subpackage init exposing `BinaryCache`, `MirrorManager`, `Mirror`, `Package`, `PackageValidator`
- `utils/__init__.py` — new subpackage init exposing `install_from_binary`, `install_from_source`
- `utils/installer.py` — `install_from_binary()` and `install_from_source()` helpers
- `termux_app_store/__init__.py` — fixed to import from `core.binary_core` (was `binary_cache` — module did not exist)
- `build-packages-debs.yml` — new workflow: builds pre-built `.deb` for all packages using **QEMU aarch64 emulation** (`uraimo/run-on-arch-action`), producing native aarch64 binaries that actually run on Android/Termux; publishes to `gh-pages/pool/main/`
- `build-packages-debs.yml` — `Update index.json with .deb SHA256 hashes` step: writes `sha256_by_arch` field per package into `gh-pages/tools/index.json` so `fast_install.py` can verify `.deb` integrity per arch
- `update_index.yml` — new step `Trigger build-packages-debs`: after `index.json` is updated, automatically dispatches `build-packages-debs.yml` via GitHub API for changed packages; prevents `[skip ci]` from blocking the build trigger
- `install.sh` — official source protection now uses `/repos/{owner}/{repo}` endpoint instead of `/releases/latest` (which has no `full_name` field); verification now works correctly
- `install.sh` — `check_existing()` pipe-safe: detects `curl | bash` execution via `[ -t 0 ]`, auto-overwrites existing install instead of hanging on `read`
- `tasctl` — `verify_official_source()` protection added: blocks all commands (`install`, `update`, `doctor`, etc.) if run from a fork or renamed copy; only `help` is exempt
- `termux-build/tools/termux-build-create-index.sh` — per-package `index.json` now outputs `"package"` field (consistent with `fast_install.py`), `srcurl`, `sha256`, and correct `source.url` from `TERMUX_PKG_SRCURL` instead of homepage
- GitHub Issue templates: `package-request.md`, `package-request.yml`, `package-submission.md`, `package-submission.yml`
- `build-packages-debs.yml` — `build-packages-debs.yml` — `cmd_search`, `fix-install`, multi install/uninstall added to `CMD_ALIASES`
- `build-packages-debs.yml` — `Purge old .deb files from pool` step: when `force=true`, removes old `.deb` for specific package or all packages before rebuild
- Package `fuckshitup` v1.0.0 - php-cli vulnerability scanner
- Package `get` v1.0.0 - Simple script to retrieve IP from hostname or vice-versa
- Package `gobuster` v3.8.2 - Directory/File, DNS and VHost busting tool written in Go
- Package `killchain` v1.0.0 - auto-packaged by termux-build-init
- `tas` command — shorthand entry point for `termux-app-store`; `tas` opens TUI, `tas <args>` runs CLI

### Changed
- `termux_app_store_cli.py` — `cmd_install` fully refactored: now **only** uses `fast_install.py`; all fallback to `build-package.sh` removed from install path; if fast install fails, user is directed to `fix-install` instead
- `termux_app_store_cli.py` — `cmd_install_multi` / `cmd_uninstall_multi`: wraps single install/uninstall with sequential loop and summary output
- `termux_app_store_cli.py` — `cmd_help` updated: documents `search`, `fix-install`, multi install/uninstall, `mirrors`, `cache info/clear`
- `termux_app_store_cli.py` — `CMD_ALIASES` updated: `search`/`find`, `fix-install`/`--fix-install`, `remove` (alias for uninstall) added
- `termux_app_store_cli.py` — SHA256 verification now only uses `sha256_by_arch.get(arch)` (`.deb` hash per arch); never falls back to `sha256` field (source tarball hash), preventing false mismatch on every CDN download
- `fast_install.py` — `get_cached_deb()`: SHA256 parameter is now optional; if not provided, only TTL is checked; prevents false cache invalidation when `sha256_by_arch` is absent
- `build-termux-repo.yml` — `Regenerate Packages index` and `Release` steps rewritten in Python (inline `<<'EOF'`); removes bash heredoc `{ echo ... }` that caused YAML parse errors and `unexpected end of file`
- `build-packages-debs.yml` — prebuilt `.deb` packages (SRCURL ends in `.deb`) now download official `.deb` from developer, extract contents, repackage per-arch with correct control file; no longer passed through compile pipeline
- `build-packages-debs.yml` — `TERMUX_PKG_SRCURL` variable expansion now correctly resolves `${TERMUX_PKG_VERSION}` before download; previously URLs contained literal `${TERMUX_PKG_VERSION}` causing 404
- `update_index.yml` — commit message remains `[skip ci]` to prevent infinite loop; build trigger moved to explicit API dispatch instead of push trigger
- `termux-build/termux-build` — removed duplicate `Usage:` block in `*)` case that printed usage twice
- `termux-build/tools/termux-build-create.sh` — fixed typo `build-packages.sh` → `build-package.sh`
- `termux-build/tools/termux-build-init.sh` — `set -uo pipefail` → `set -euo pipefail` so errors in subcommands are caught
- Cloudflare deployment — migrated from Workers (which required `wrangler deploy` and failed with missing config) to **Cloudflare Pages** serving static `gh-pages` branch directly; `index.html` now live at `termux-app-store.pages.dev`

### Fixed
- `install.sh` — `verify_official_release()` used `/releases/latest` endpoint which has no `full_name` field; `grep '"full_name"'` always returned empty → verification always failed with "UNOFFICIAL SOURCE" block even on official repo; fixed by switching to `/repos/{owner}/{repo}` endpoint
- `install.sh` — `check_existing()` hung indefinitely when run via `curl | bash` because `read -r resp` got EOF from pipe stdin; fixed with `[ -t 0 ]` guard and `read -r resp </dev/tty`
- `fast_install.py` — SHA256 mismatch on every download: `sha256` field in `index.json` is the source tarball hash (used by `build-package.sh`), not the `.deb` hash; comparing against it always failed; fixed to only verify when `sha256_by_arch` is present
- `fast_install.py` — `ttyper` installed but `Exec format error`: QEMU-built `.deb` had x86_64 binary repackaged as aarch64 by only changing `Architecture:` field in control file; fixed in workflow — no more repackaging, binary must be native
- `fast_install.py` — `tdoc` installed but command not found: launcher was missing from `.deb` because `termux_step_make_install()` did not create `/usr/bin/tdoc`; fixed in `build-package.sh`
- `fast_install.py` — corrupt `.deb` from HTTP 403 returning HTML left in cache; subsequent runs got cache HIT on corrupt file; fixed by deleting cached file on `dpkg -i` failure
- `core/binary_core.py` — imported `aiohttp` (not available in Termux without extra install) and `utils.logger`/`utils.verifier` (modules that do not exist); replaced with stdlib `urllib.request` and `logging`
- `core/mirrors.py` — imported `utils.logger` (does not exist); replaced with `logging.getLogger(__name__)`; also fixed path `\~` → `~` (backslash caused `Path.expanduser()` to fail)
- `core/validator.py` — imported `utils.logger`; replaced with stdlib `logging`; `logger.success()` replaced with `logger.info()` (not a stdlib method)
- `utils/installer.py` — imported `logger` from relative `.logger` module (does not exist); replaced with stdlib `logging`
- `termux_app_store/__init__.py` — imported `binary_cache` module (does not exist); corrected to `core.binary_core`
- `core/__init__.py` — file did not exist; Python subpackage was not importable
- `utils/__init__.py` — file did not exist; Python subpackage was not importable
- `build-packages-debs.yml` — `Regenerate Packages index` step: bash heredoc `{ echo ... }` caused `unexpected end of file` at line 40 due to YAML/shell conflict; rewritten in Python
- `build-packages-debs.yml` — QEMU container did not create Termux prefix tree (`/data/data/com.termux/files/usr/bin`, `lib`, etc.); `termux_step_make_install()` failed writing to `$TERMUX_PREFIX/bin`; full prefix tree + tool symlinks now created before build
- `build-packages-debs.yml` — permission denied on `*.deb.sha256` files: SHA256 generated inside QEMU container (root), host runner could not write; fixed by generating SHA256 inside QEMU and running `chmod -R 777 output/` before exiting container
- `build-packages-debs.yml` — `TERMUX_PKG_SRCURL` variable not expanded: URLs containing `${TERMUX_PKG_VERSION}` were passed as-is to `curl`, resulting in 404; added bash string replacement to expand variable before download
- `build-packages-debs.yml` — `docker/setup-qemu-action` and `uraimo/run-on-arch-action` pinned to invalid commit hashes; replaced with valid version tags `@v3` and `@v2`
- `packages/crowbar/build.sh` — `termux_step_make_install()` copied all files to `lib/crowbar/` but never created `/usr/bin/crowbar` launcher; added launcher: `exec python3 .../crowbar.py`
- `packages/termux-tui/build.sh` — launcher called `app.py` which does not exist; actual entrypoint is `main.py`; fixed launcher path
- `packages/bower/build.sh` — `npm install` ran after `cp` to dest, so `node_modules` was inside dest (not staged for `.deb`); reordered to run `npm install` in source dir first, then `cp -r source/. dest/` so `node_modules` is included in `.deb`
- `termux-build-create-index.sh` — typo in error message: `'\( pkg_name' \)'` → `'$pkg_name'`
- `termux-build-create-index.sh` — `source.url` used `$homepage` instead of `TERMUX_PKG_SRCURL`; fixed to extract and use correct source URL

### Update
- Package `termstyle` v1.0.0 → v2.0.0
- Package `bashxt` v2.2 → v3.0
- Package `zoracrypter` v1.0.0 - Updated metadata

---


## [v0.3.0] - 2026-05-08 

### Added
- Package `merlin` v1.0.0 - Analyst website vulnerabillity scanner
- Package `bing-ip2hosts` v1.0.5 - bingip2hosts is a Bing.com web scraper that discovers websites by IP address
- Package `brutespray` v2.6.0 - Fast, multi-protocol credential brute-forcer. Parses Nmap, Nessus, and Nexpose output to automatically test default and custom credentials across 30+ protocols.
- Package `commix` v4.1 - Automated All-in-One OS Command Injection Exploitation Tool
- Package `xsstrike` v3.1.6 - Most advanced XSS scanner.
- Package `zerodoor` v1.0.0 - A script written lazily for generating cross-platform  backdoors on the go :) 
- Package `crowbar` v4.2 - Crowbar is brute forcing tool that can be used during penetration tests. It is developed to support protocols that are not currently supported by thc-hydra and other popular brute forcing tools. 
- Package `cupp` v1.0.0 - cupp — auto-packaged by termux-build-init
- Package `djangohunter` v1.0.0 - djangohunter — auto-packaged by termux-build-init
- Package `dnsrecon` v1.6.0 - DNS Enumeration Script
- Package `doona` v1.0.0 - Network based protocol fuzzer
- Package `dumpzilla` v1.0.0 - dumpzilla packaging for Kali Linux
- Package `termux-tui` v1.0.0 - A futuristic Jarvis-style terminal dashboard for Termux
- Package `aichat` v0.30.0 - All-in-one LLM CLI tool featuring Shell Assistant, Chat-REPL, RAG, AI Tools & Agents, with access to OpenAI, Claude, Gemini, Ollama, Groq, and more.
- Package `ttyper` v1.6.0 - Terminal-based typing test.
- Package `dalfox` v2.12.0 - Dalfox is a powerful open-source XSS scanner and utility focused on automation.
- Package `orchat` v1.4.6 - A powerful, feature-rich command-line interface for interacting with AI models through OpenRouter.
- Package `tere` v1.6.0 - Terminal file explorer
- Package `ssrfmap` v1.0.0 - Automatic SSRF fuzzer and exploitation tool
- TUI Command Palette (`Ctrl+P`) — added About and Contact Support menus
- TUI About menu — displays app version (read from `__version__` in `__init__.py`), Textual version, Python version, and original disclaimer
- TUI Contact Support menu — displays GitHub Issues, GitHub Discussions, Email, Official Repository, and disclaimer, with buttons to open browser directly
- TUI keyboard shortcuts: `Ctrl+R` refresh packages, `Ctrl+I` install selected, `Ctrl+Q` quit
- Package `bit` v1.1.2 - Bit is a modern Git CLI
- Package `broot` v1.56.2 - A new way to see and navigate directory trees
- Package `dust` v1.2.4 - A more intuitive version of du in rust
- Package `cloudflair` v1.0.0 - 🔎 Find origin servers of websites behind CloudFlare by using Internet-wide scan data from Censys.
- Package `holehe` v1.0.0 - holehe allows you to check if the mail is used on different sites like twitter, instagram and will retrieve information on sites with the forgotten password function.
- Package `photon` v1.3.0 - Incredibly fast crawler designed for OSINT.
- Package `xeuledoc` v1.0.0 - Fetch information about a public Google document.
- Package `viu` v1.6.1 - Terminal image viewer with native support for iTerm and Kitty
- Package `ytfzf` v2.6.2 - A posix script to find and watch youtube videos from the terminal. (Without API)
- Package `binwalk` v3.1.0 - Firmware Analysis Tool
- Package `dbd` v1.0.0 - Durandals Backdoor
- Package `dnsmap` v1.0.0 - fork of http://code.google.com/p/dnsmap/source/checkout
- Package `elpscrk` v1.0.0 - An Intelligent wordlist generator based on user profiling, permutations, and statistics. (Named after the same tool in Mr.Robot series S01E01)
- Package `eternal-scanner` v2.2 - An internet scanner for exploit CVE-2017-0144 (Eternal Blue) & CVE-2017-0145 (Eternal Romance)
- Package `evilginx2` v3.3.0 - Standalone man-in-the-middle attack framework used for phishing login credentials along with session cookies, allowing for the bypass of 2-factor authentication
- Package `fbvid` v1.0.0 - Facebook Video Downloader (CLI) For Linux Systems Coded in PHP

### Fixed
- `termux-build-init.sh` — `detect_entrypoint()` step 3: regex in `sed` for parsing `AC_INIT(...)` from `configure.ac` was malformed (`\[\?\([^],)]*\)\]`), causing m4 macro internals like `m4_defn([package_name])` to leak into the entrypoint result (e.g. detected as `m4-defn-package` instead of the actual binary name); regex corrected to `\[*\([^]],)]*\)` and an output validation guard added to reject strings containing `m4_`, `defn`, `$`, `(`, `)`, or `@`
- `termux-build-init.sh` — `scan_python_declared_deps()`: lines starting with `-` in `requirements.txt` (e.g. `-i https://pypi.org/simple`, `--index-url`, `-r`, `-f`) were not filtered and leaked into pip dependency list; added `[[ "$line" =~ ^[[:space:]]*- ]] && continue` guard before processing
- `termux-build-init.sh` — `map_python_dep()`: `socketserver` (lowercase, Python 3 stdlib module) was not in the stdlib filter list, causing it to be included as a pip install target; added to stdlib whitelist alongside `SocketServer`
- `termux-build-init.sh` — `make_install_block()` autotools case: no `termux_step_make_install()` was generated in the output `build.sh`, so `build-package.sh` fell back to auto-detect mode which incorrectly picked the `compile` helper file (an automake utility) instead of the actual built binary; a proper `termux_step_make_install()` using `make install PREFIX=` is now always emitted for autotools packages
- `build-package.sh` — `bash -n "$BUILD_SH"` exit code was silently lost: the result was captured into `_SYNTAX_ERR=$(...)` which always sets `$?` to 0, so syntax errors in `build.sh` were never caught; fixed by capturing exit code separately into `_SYNTAX_EXIT=$?`
- `build-package.sh` — `TERMUX_PKG_DEPENDS` was split via `tr` into a plain string `_DEPS_NORMALIZED` then used unquoted in `for` loop and `pkg install`, causing incorrect word splitting when package names contained spaces or special characters; replaced with `mapfile -t _DEPS_ARRAY` and `"${_DEPS_ARRAY[@]}"` throughout
- `build-package.sh` — `local _pd` used inside a `| while read` subshell within `_check_rust_env()`; semantically wrong outside a direct function body; removed `local`, variable now declared plainly as `_pd=$(dirname "$_ct")`
- `build-package.sh` — staging paths were inconsistent: ELF, npm, and auto-detect modes used `$WORK_DIR/pkg/$PREFIX` (double slash since `PREFIX` starts with `/`), while custom install mode used `$WORK_DIR/pkg$PREFIX` (correct); standardized all paths to `$WORK_DIR/pkg$PREFIX` to ensure all staged files land in the same directory tree that `dpkg-deb` packages
- `build-package.sh` — `dpkg-deb --build ... | tee "$DPKG_LOG"` caused `DPKG_EXIT` to always be 0 because the `if` condition evaluated the exit code of `tee` (always succeeds), not `dpkg-deb`; even with `set -o pipefail` active this pattern is unreliable; replaced with direct redirect `> "$DPKG_LOG"` and explicit `DPKG_EXIT=$?` capture
- `build-package.sh` — `termux_step_pre_configure()` defined in `build.sh` (e.g. running `autoreconf -fi` for autotools packages) was never called by `build-package.sh`, causing autotools builds to fail at `./configure` with missing generated files; added an explicit call block before `termux_step_make()` that `cd`s into `$SRC_ROOT` and invokes the function when declared
- `termux-build-init.sh` — all color variables now use `$'\033[...'` syntax so escape sequences are correctly interpreted by `printf` and `echo`; previously colors appeared as raw text like `\033[97m`
- `termux-build-init.sh` — Unicode characters in banner (`·`) and status tags (`✓`, `─`) now render correctly instead of showing as `\u00b7`, `\u2713`, `\u2500`
- `termux-build-init.sh` — output style unified with `build-package.sh`: same colors, same tag format `[✓]` `[INFO]` `[!]` `[FAIL]`, same `— Section —` style, same `─` line separator
- `termux-build-init.sh` — fail message "Cek nama branch atau pastikan repo tidak private" translated to English and reformatted to match tag style
- `build-package.sh` — `_line_heavy()` and `_line_thin()` fixed: replaced `tr ' ' '─'` with `printf '%.0s─' $(seq 1 $w)` to correctly render multi-byte Unicode separator characters
- `termux-build-init.sh` — when `INSTALL_METHOD=unknown`, tool now detects if the repo is a build-scripts/patch collection (contains `scripts/`, `patches/`, or `cmake/` directories with no runnable file in root) and sets `_BUILD_SCRIPTS_ONLY=true`
- `termux-build-init.sh` — when `INSTALL_METHOD=unknown` and repo is build-scripts only, a red warning box is shown: *"This repo is not a standalone tool — packaging will produce a .deb with no usable command"*; prompt defaults to **N** (abort)
- `termux-build-init.sh` — when `INSTALL_METHOD=unknown` but repo is not build-scripts only, a yellow warning box is shown: *"Could not detect build system — edit build.sh manually before test build"*; prompt also defaults to **N**
- `termux-build-init.sh` — test build is automatically skipped when `INSTALL_METHOD=unknown`; user is shown a message to edit `build.sh` first before running `bash build-package.sh <name>`
- `termux-build-init.sh` — `detect_method()` wrong priority: `Makefile` was checked before `pyproject.toml`, causing Python repos that also have a `Makefile` (e.g. `parllama`) to be detected as `make` method and fail with `No makefile found`
- `termux-build-init.sh` — `map_python_dep()` had many incorrect pip package names and stdlib modules slipping through: `yaml` → `PyYAML`, `click_default_group` → `click-default-group`, `xdg_base_dirs` → `xdg-base-dirs`, `dotenv` → `python-dotenv`; `asyncio`, `bisect`, `toml` should be filtered as stdlib
- `termux-build-init.sh` — `pip install .` used `--no-deps` so dependencies declared in `pyproject.toml` were not installed, causing `ModuleNotFoundError` at runtime (e.g. `elia`: `click_default_group` not installed)
- `termux-build-init.sh` — `pip_extra_cmd` installed all dependencies in one batch with `|| true`, so if one package name was wrong the entire batch failed silently
- `build-package.sh` — auto-detect mode: ELF binary check now runs **before** `cp`, preventing `Permission denied` errors when zip contains compiled executables
- `build-package.sh` — auto-detect mode: ELF binaries are now installed directly to `bin/` using `install -m755` instead of `cp -r` of the entire repo
- `build-package.sh` — auto-detect mode: non-ELF files retain `cp -r` to `lib/` with a file-by-file fallback in case any individual file fails to copy
- `build-package.sh` — `termux_step_make()` only ran `cd` to source when `TERMUX_PKG_BUILD_IN_SRC=true`; now always `cd "$SRC_ROOT"` before running make
- `termux_app_store.py` — `Input` search bar was placed outside `#body`, so on maximize only the search bar appeared and the left/right panels were not visible
- `termux_app_store.py` — `on_mount` used `await asyncio.to_thread(self.load_packages, True)` which blocked the initial render, causing the UI to appear blank on startup while waiting for GitHub fetch to complete
- `termux_app_store.py` — `ContactScreen` crashed with `MarkupError` because the `[link=https://...]` tag is not supported by Rich markup; URLs containing `://` were parsed incorrectly
- `termux_app_store_cli.py` — display CLI new interface

### Changed
- `pkg-scaffold.py` — auto-detect build method from repo file tree via GitHub API before Step 4 (checks for `Cargo.toml`, `go.mod`, `package.json`, `pyproject.toml`, `setup.py`, `CMakeLists.txt`, `Makefile`, `Gemfile`, etc.)
- `pkg-scaffold.py` — auto-detected method is pre-selected as default in the build method menu, user just presses Enter to confirm
- `pkg-scaffold.py` — default branch is fetched dynamically from GitHub API (`default_branch` field), so repos using `master`, `main`, or any custom branch are handled correctly; `"main"` is only used as fallback when offline
- `pkg-scaffold.py` — Step 5 (entrypoint) is automatically skipped for methods that don't need it (`cargo`, `go`, `npm`, `cmake`, `make`, `pip`), with a short message explaining the skip
- `pkg-scaffold.py` — warning displayed in Next Steps when `python-script` method is selected, reminding user to verify the entrypoint file exists and suggesting the correct method if build fails
- `build-termux-repo.yml` — nav bar: fixed horizontal overflow on mobile; `nav-inner` now uses `width:100%; box-sizing:border-box; overflow:hidden`
- `build-termux-repo.yml` — nav tabs now use `flex:1; min-width:0; overflow-x:auto` so tabs scroll horizontally instead of clipping the viewport
- `build-termux-repo.yml` — active nav tab now has a blue background highlight with top border radius for visual clarity
- `build-termux-repo.yml` — `.wrap` container now has `overflow-x:hidden` to prevent code blocks and cards from leaking outside the page on mobile
- `build-termux-repo.yml` — `.install-option` cards now have `overflow:hidden; box-sizing:border-box` to stay within screen bounds
- `build-termux-repo.yml` — `.step-body` now uses `min-width:0; overflow:hidden` to prevent flex children from overflowing on the Contribute page
- `build-termux-repo.yml` — Contribute page restructured: Fork & Clone and Create Branch steps moved above Automatic/Manual sections as shared prerequisites
- `build-termux-repo.yml` — Contribute page: "Automatic" and "Manual" section labels no longer use emoji icons
- `build-termux-repo.yml` — Contribute page: `./termux-build template` command no longer requires `<your-tool-name>` argument
- `build-termux-repo.yml` — Contribute page: `git push origin master` corrected to `git push origin <your-branch>`
- `build-termux-repo.yml` — Contribute page: removed `# Fork via GitHub UI, then:` comment from code block
- `build-termux-repo.yml` — Contribute page: `git checkout -b <your-branch>` added as a dedicated step after clone
- `termux_app_store_cli.py` — redesigned CLI output: all messages indented 2 spaces for cleaner alignment
- `termux_app_store_cli.py` — replaced `[*]`, `[✔]`, `[✗]`, `[!]` prefix tags with clean `✔` `✗` `↑` symbols
- `termux_app_store_cli.py` — `cmd_install` and `cmd_uninstall` now display a `─` bordered header section
- `termux_app_store_cli.py` — `cmd_version` redesigned with `━` box border showing installed and latest versions
- `termux_app_store_cli.py` — `cmd_show` redesigned with `━` box border for package details
- `termux_app_store_cli.py` — `cmd_help` restructured into a bordered box with grouped command sections
- `termux_app_store_cli.py` — `cmd_list` footer changed from inline total to a separate line with `─` separator
- `termux_app_store_cli.py` — `cmd_upgrade` list and summary now use bordered sections with `─` separators
- `termux_app_store_cli.py` — all status/progress messages shortened and made consistent across commands
- `tasctl` sync with pypi for update and wrapper
- `termux_app_store_cli.py` sync tasctl and pypi
- Package `termux-tui` v1.0.2 - Updated metadata
- `termux-build-init.sh` — `pip install .` now tries with full deps first, falls back to `--no-build-isolation`, then finally `--no-deps` as last resort
- `termux-build-init.sh` — each pip dependency is now installed individually with a warning per failed package instead of silent batch failure
- `termux-build-init.sh` — `make` block now has a guard: if no `Makefile` is found in the working directory, automatically falls back to pip if `pyproject.toml` exists
- `termux-build-init.sh` — added new mappings in `map_python_dep()`: `xdg_base_dirs`, `click_default_group`, `sqlmodel`, `tiktoken`, `humanize`, `textual`, `cv2`, `PIL`, `sklearn`, `skimage`, `nacl`, `pyzmq`, `attr`, `flask_restful`, and more
- `termux_app_store.py` — `Input` search moved inside `#left` panel so maximize works correctly
- `termux_app_store.py` — CSS fixed: `Screen` gets `layout: vertical`, `#left` and `#right` get proper `height: 1fr`
- `termux_app_store.py` — `on_mount` now renders immediately from local cache, then fetches GitHub index in background via `run_worker` without freezing the UI
- `termux_app_store.py` — Command Palette replaced from Textual default menus (Maximize, Keys, Screenshot, Theme) with: Refresh packages, Install selected, Show installed, Update all, Open homepage, Clear log, About, Contact Support
- `termux_app_store.py` — contact email corrected: `gab288.gab288@gmail.com` → `gab288.gab288@passinbox.com`
- `termux_app_store.py` — `ContactScreen` added Discussions button to open GitHub Discussions directly in browser

### Update
- `termux-build-init.sh` - Update and fixed scan repo, fixed generate build.sh
- Package `cybertuz` v1.0.1 → v1.0.2-1
- Package `tdoc` v1.0.6 → v2.0.0
- Package `termux-sync` v0.1.0 → v1.1.0
- Package `ani-cli` v4.11 → v4.13
- Package `termux-tui` v1.0.0 → v1.0.1
- Package `zora` v1.2.2 → v2.0.0

---

## [v0.2.6] - 2026-04-23
### Added
- New menu `termux-build init` for auto create and build package
- New file termux-build-init.sh in directory tools for auto create and build package
- Package `auxscan` v1.0.0 - Vulnerability Scanner to automate certain tasks, improve
- Package `clickjacking-tester` v1.0.0 - A python script designed to check if the website if vulnerable of clickjacking and create a poc
- Package `cmseek` v1.1.3 - CMS Detection and Exploitation suite - Scan WordPress, Joomla, Drupal and over 180 other CMSs
- Package `cmsmap` v1.0.0 - CMSmap is a python open source CMS scanner that automates the process of detecting security flaws of the most popular CMSs. 
- Package `gemail-hack` v1.0.0 - python script for Hack gmail account brute force
- Package `ghosttrack` v1.0.0 - Useful tool to track location or mobile number
- Package `goblinwordgenerator` v1.0.0 - Python wordlist generator 
- Package `hammer` v1.0.0 - Ddos attack tool for termux
- Package `hash-buster` v1.0.0 - hash-buster — auto-packaged by termux-build-init
- Package `ht-wps-breaker` v1.0.0 - HT-WPS Breaker (High Touch WPS Breaker)
- Package `hunner` v1.0.0 - Hacking framework
- Package `instareporter` v1.0.0 - Instagram Mass Reporting Tool
- Package `ip-tracker` v1.0.0 - Track anyones IP just opening a link!
- Package `ipgeolocation` v2.0.4 - Retrieve IP Geolocation information
- Package `lazymux` v1.0.0 - termux tool installer
- Package `termux-ai` v1.0.0 - Interactive AI tool for Termux with 10+ providers and 50+ image models
- Package `userfinder` v1.0.0 - userfinder — auto-packaged by termux-build-init
- Package `termux-sync` v0.1.0 - OpenSource Backup and restore your entire Termux environment across devices.
- Package `lalin` v1.0.0 - this script automatically install any package for pentest with uptodate tools , and lazy command for run the tools like lazynmap , install another and update to new #actually for lazy people hahaha #and Lalin is remake the lazykali with fixed bugs , added new features and uptodate tools . Its compatible with the latest release of Kali (Rolling)
- Package `myserver` v1.0.0 - myserver — auto-packaged by termux-build-init
- Package `parsero` v1.0.0 - Parsero | Robots.txt audit tool
- Package `red-hawk` v1.0.0 - All in one tool for Information Gathering, Vulnerability Scanning and Crawling. A must have tool for all penetration testers
- Package `sublist3r` v1.1 - Fast subdomains enumeration tool for penetration testers
- Package `termuxalpine` v1.0.0 - Use TermuxAlpine.sh calling to install Alpine Linux in Termux on Android. This setup script will attempt to set Alpine Linux up in your Termux environment.
- Package `the-eye` v1.0.0 - Simple security surveillance script for linux distributions.

### Changed
- Package `bashxt` v2.2 - Updated metadata
- Package `cybertuz` v1.0.1 - Updated metadata
- Package `impulse` v1.0.0 - Updated metadata
- Package `pymaker` v1.0.0 - Updated metadata
- Package `fd` v10.4.2 - Updated metadata
- Package `ani-cli` v4.11 - Updated metadata

### Update
- Update core `termux-app-store` to textual new version 8.2.3
- Update fixed bug CLI - ensure build package, fetch index fallback to index cache, load package from disk, load package, load all packages
- Package `aura` v0.8.2 → v0.10.0
- Package `fd` v10.3.0 → v10.4.2
- Package `ani-cli` v4.10 → v4.11
- Package `uv` v0.10.4 → v0.11.7
- Package `sigit` v2.0-pre → v2.0

---

## [v0.2.4] - 2026-04-07
### Update
- Change log message format in CLI
- Repack and download build-package for installer package
- Fixed bug not found `build-package` before install package
- Fixed bug installer in TUI and CLI
- Fixed fetch bug version
- Auto update core to source with `termux-app-store update`
- Update formating docs
- Update source version to `__init__.py` or `pyproject.toml`
- Update support installer manual (git clone) or auto (pip install)
- Fixed crash launcher and intaller packages

---

## [v0.2.3] - 2026-04-06
### Update
- Update system core `termux-app-store update`
- Support installer with `pip install termux-app-store`
- `main.py` `termux_app_store.py` `termux_app_store_cli.py` resolve app
- Package `tdoc` v1.0.5 → v1.0.6
- Package `basic` v1.0.0 → v1.0.2

### Added
- Package `basic` v1.0.0 - Simulator Terminal learning basic command for beginner
- Package `cybertuz` v1.0.1 - Comprehensive Educational Learning Platform for Termux

### Changed
- Package `basic` v1.2.0 - Updated metadata

### Remove
- All ilegal packages

---

## [v0.1.7] - 2026-03-02
### Added
- Added an `uninstall button` to the text-based user interface (TUI)
- Package `bashxt` v2.2 - basic command, code color, shortcut keyboar, etc information
- Package `aura` v0.8.2 - Adaptive Unified Runtime Assistant
- Package `tx` v1.0.0 - Advance Terminal Editor Ultimate
- Package `aircrack-ng` v1.7 - aircrack-ng for termux package
- Package `ani-cli` v4.10 - A cli tool to browse and play anime
- Package `fd` v10.3.0 - A simple, fast and user-friendly alternative to find
- Package `lux` v0.24.1 - Fast and simple video download library and CLI tool written in Go
- Package `maskphish` v2.0 - URL Making Technology to the world for the very tool for Phishing.
- Package `zx` v8.8.5 - A tool for writing better scripts
- Package `bower` v1.8.12 - A package manager for the web
- Package `infoooze` v1.1.9 - A OSINT tool which helps you to quickly find information effectively.
- Package `pnpm` v10.30.1 - Fast, disk space efficient package manager
- Package `sigit` v2.0-pre - SIGIT - Simple Information Gathering Toolkit
- Package `tuifimanager` v5.2.6 - A terminal-based TUI file manager
- Package `uv` v0.10.4 - An extremely fast Python package and project manager, written in Rust.
- Package `zorabuilder` v1.0.0 - Builder python standalone ELF

### Changed
- Package `impulse` v1.0.0 - Updated metadata
- Package `iptrack` v1.0.0 - Updated metadata
- Package `pymaker` v1.0.0 - Updated metadata
- Package `zora` v1.0.0 - Updated metadata
- Package `zoracrypter` v1.0.0 - Updated metadata
- Package `zoravuln` v1.0.0 - Updated metadata
- Package `ghostrack` v1.0.0 - Updated metadata
- Package `tdoc` v1.0.5 - Updated metadata

### Update
- Package `zora` v1.0.0 → v1.2.0

---

## [v0.1.6] - 2026-02-18
### Added
- index.json for based
- update_index workflows
- package_manager for index
- build for index

### Update
- `termux-app-store` new interface (CLI)
- `termux-app-store` feature index based
- System `update` and `upgrade`
- Installer interface
- Uninstaller interface
- Auto CLI workflows for PR (Pull Request)
- Colors `termux-build`
- Auto install / update / uninstall with `tasctl`

### Fixed
- Fixed build-package for installing package
- Fixed renovate workflows
- Fixed update log workflows
- Fixed PR Checker workflows
- Fixed Lint Cheker workflows

---

## [v0.1.4] - 2026-02-13
### Added
- Package `impulse` v1.0.0
- Package `zoracrypter` v1.0.0
- Package `zora` v1.0.0
- Package `ghostrack` v1.0.0
- Package `iptrack` v1.0.0
- `termux-build create` for easy create packages and build.sh
- `termux-build lint <package>` for check validation
- `termux-build doctor` for check error

### Update
- New interface (TUI and CLI)
  - command:
    - `termux-app-store` (Open interface)
    - `termux-app-store help`
    - `termuc-app-store list`
    - `termux-app-store show <package>`
    - `termux-app-store update`
    - `termux-app-store upgrade` (Upgrade all outdated installed)
    - `termux-app-store upgrade <package>`
    - `termux-app-store version`
  - short command
    - `termux-app-store -h` = help
    - `termux-app-store -v` = version
    - `termux-app-store i or -i <package> = install package
    - `termux-app-store -l or -L` = list package
- Auto CLI workflows for PR (Pull Request)
- Colors `termux-build`
- Auto install / update / uninstall with `tasctl`

### Fixed
- Fixed build-package for installing package
- Fixed error renovate workflows
- Fixed update log workflows
- Fixed PR Checker workflows
- Fixed Lint Checker workflows

---

## [v0.1.2] - 2026-02-10
### Added
- Package `pymaker` v1.0.0
- Package `baxter` v1.2.4
- termux-build for check lint, check-pr, and etc
- Package browser with search and live preview
- tasctl for install, uninstall, update termux-app-store
- Auto-detection of system architecture
- file uninstall.sh
- Portable path resolver (works via symlink, binary, or any directory)
- Self-healing package path detection
- Support architecture aarch64, arm, x86_64, i686
- Progress bar and live build log panel
- Status badges: INSTALLED
- Status information: maintainer

### Fixed
- List panel not updating preview on ENTER
- ProgressBar API misuse causing runtime crash
- Failure when running outside project root directory
- Crash when directory is missing or relocated
- Fast render

### Changed
- Improved package scanning logic
- Safer subprocess handling for build output
- More robust UI refresh behavior during installation

---

## [v0.1.0] - 2026-02-02
### Added
- Package `webshake` v1.0.2
- Package `termstyle` v1.0.0
- Package `tdoc` v1.0.5
- Package `pmcli` v0.1.0
- Package `encrypt` v1.1
- Textual-based TUI application for Termux
- Package browser with search and live preview
- Install / Update workflow using `build-package.sh`
- Auto-detection of system architecture
- Portable path resolver (works via symlink, binary, or any directory)
- Self-healing package path detection
- Inline CSS embedded in Python (no external CSS dependency)
- Progress bar and live build log panel
- Status badges: `NEW`, `INSTALLED`, `UPDATE`

### Fixed
- List panel not updating preview on ENTER
- ProgressBar API misuse causing runtime crash
- Failure when running outside project root directory
- Crash when `packages/` directory is missing or relocated

### Changed
- Improved package scanning logic
- Safer subprocess handling for build output
- More robust UI refresh behavior during installation

### Planned
- Binary distribution via GitHub Releases
- Automatic dependency validation for unsupported Termux packages
- UI badge for `UNSUPPORTED` packages
- Pre-build validation for `build.sh`

---

## [v0.0.1] - 2026-01-xx
### Initial
- Internal prototype
- Local-only execution
