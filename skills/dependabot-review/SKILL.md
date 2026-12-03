---
name: dependabot-review
description: >
  Schedule a daily job that reviews and merges Dependabot PRs across every
  GitHub repo the user owns: patch/minor bumps with green CI that Claude
  approves get merged, everything else gets one explanatory comment. Use when
  the user wants to automate Dependabot PRs, set up, preview, run, change the
  time of, or remove the dependabot-review timer. Linux (systemd) only.
---

# dependabot-review

The plugin root is two directories above this skill's base directory. It holds
`scripts/install.sh` and `scripts/dependabot-review`.

## Set up

1. Explain what it does before installing: daily, it finds open Dependabot PRs in
   repos the user owns (`gh search prs --owner @me`). It merges a PR only if it is
   a semver patch or minor bump (0.x minor counts as major), all CI checks pass,
   and a read-only Claude review answers MERGE. It comments once on held PRs.
   Merging uses the user's own `gh` login.
2. Run a preview and show the user its output:
   `DRY_RUN=1 <plugin-root>/scripts/dependabot-review`
3. With the user's go-ahead, run `<plugin-root>/scripts/install.sh`, passing a
   systemd `OnCalendar` value if the user wants a time other than 09:00 daily.
4. If `loginctl show-user "$USER" -p Linger` says `Linger=no`, tell the user the
   timer only runs while they are logged in, and that `loginctl enable-linger`
   changes that.

## Other requests

- Run now: `systemctl --user start dependabot-review.service`, then show
  `journalctl --user -u dependabot-review -n 50 --no-pager`.
- Change the time: re-run `install.sh` with the new `OnCalendar` value.
- Remove: `<plugin-root>/scripts/install.sh --uninstall`.
