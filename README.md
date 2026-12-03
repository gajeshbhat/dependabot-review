# dependabot-review

A Claude Code plugin that runs a daily job to review and merge Dependabot PRs
across every GitHub repo you own.

A PR is merged only when all of these hold:

- it is a semver **patch or minor** bump (a 0.x minor bump counts as major);
- **all CI checks pass**;
- its head commit is **at least 3 days old** (`MIN_AGE_DAYS`), so a
  compromised release has time to be caught and yanked first;
- a read-only Claude review of the release notes and diff answers MERGE.

The script enforces the first two and the merge itself; Claude can only read the
PR, so instructions hidden in a changelog cannot make it merge anything. Held PRs
get one comment explaining why (repeated only after Dependabot pushes again).

Claude's verdict is a filter on top of the hard rules, not a guarantee. For a
longer wait on new releases, raise `MIN_AGE_DAYS`
(`systemctl --user edit dependabot-review.service`) or set
[`cooldown`](https://docs.github.com/en/code-security/dependabot/working-with-dependabot/dependabot-options-reference#cooldown-)
in your repos' `dependabot.yml`.

Requires Linux with systemd, an authenticated [`gh`](https://cli.github.com/)
and Claude Code. Merges use your own `gh` login.

## Install

In Claude Code:

```
/plugin marketplace add gajeshbhat/dependabot-review
/plugin install dependabot-review@dependabot-review
```

Then ask Claude to "set up dependabot-review". Or, without the plugin:

```bash
git clone https://github.com/gajeshbhat/dependabot-review && dependabot-review/scripts/install.sh
```

## Use

- Preview: `DRY_RUN=1 ~/.local/bin/dependabot-review`
- Run now: `systemctl --user start dependabot-review.service`
- Logs: `journalctl --user -u dependabot-review`
- Other time: `scripts/install.sh "Mon *-*-* 08:00"`
- Remove: `scripts/install.sh --uninstall`

The timer only runs while you are logged in; `loginctl enable-linger` lifts that.
