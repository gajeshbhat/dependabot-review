#!/usr/bin/env bash
# Install dependabot-review as a daily systemd user timer.
# Usage: scripts/install.sh [OnCalendar]   (default "*-*-* 09:00")
#        scripts/install.sh --uninstall
set -euo pipefail

bin=$HOME/.local/bin/dependabot-review
units=${XDG_CONFIG_HOME:-$HOME/.config}/systemd/user

if [[ ${1:-} == --uninstall ]]; then
	systemctl --user disable --now dependabot-review.timer 2>/dev/null || true
	rm -f "$bin" "$units"/dependabot-review.{service,timer}
	systemctl --user daemon-reload
	echo "Uninstalled."
	exit 0
fi

for cmd in gh claude systemctl; do
	command -v "$cmd" >/dev/null || { echo "Missing required command: $cmd" >&2; exit 1; }
done
gh auth status >/dev/null || { echo "Run 'gh auth login' first." >&2; exit 1; }

install -Dm755 "$(dirname "$0")/dependabot-review" "$bin"
mkdir -p "$units"
cat >"$units/dependabot-review.service" <<EOF
[Unit]
Description=Review and merge Dependabot PRs

[Service]
Type=oneshot
Environment=PATH=$(dirname "$(command -v claude)"):$(dirname "$(command -v gh)"):/usr/local/bin:/usr/bin:/bin
WorkingDirectory=%h
ExecStart=%h/.local/bin/dependabot-review
EOF
cat >"$units/dependabot-review.timer" <<EOF
[Unit]
Description=Daily Dependabot review

[Timer]
OnCalendar=${1:-*-*-* 09:00}
Persistent=true
RandomizedDelaySec=10m

[Install]
WantedBy=timers.target
EOF
systemctl --user daemon-reload
systemctl --user enable --now dependabot-review.timer
systemctl --user list-timers dependabot-review.timer --no-pager
echo "Preview without acting: DRY_RUN=1 $bin"
echo "Logs: journalctl --user -u dependabot-review"
