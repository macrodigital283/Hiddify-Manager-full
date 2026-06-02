# Hiddify-Manager — Full standalone fork (pinned v12.3.3)

This is the COMPLETE, un-trimmed Hiddify-Manager pinned to upstream **v12.3.3**,
set up to install + run standalone from your own GitHub (no dependency on
upstream at clone or install time). Intended as a clean baseline you modify later.

## What differs from upstream v12.3.3
Exactly ONE change — the minimal fix needed to install standalone:
- `common/hiddify_installer.sh` (`release)` case): installs HiddifyPanel from the
  bundled submodule `hiddify-panel/src` (pinned) instead of fetching the latest
  release from upstream PyPI/GitHub. Upstream gated that on a network version
  check that returns empty on a raw clone, silently skipping the panel install.

Everything else is byte-identical to upstream v12.3.3. **No feature trims** —
sing-box, all transports, all protocols, telegram, warp, etc. are all present.
(If you want the trimmed/lightweight build, that's the separate
`Hiddify-Manager-trim` repo.)

## Self-owned submodule
`hiddify-panel/src` points at **your** fork `macrodigital283/HiddifyPanel-full`
(also pinned v12.3.3), so you can modify the Python panel too. Nothing pulls
from `hiddify/*` at clone/install time.

## Install
```bash
git clone https://github.com/macrodigital283/Hiddify-Manager-full.git /opt/hiddify-manager
cd /opt/hiddify-manager
git submodule update --init --recursive
bash install.sh --no-gui --no-log     # run from console / tmux / systemd-run
```
The install's network-config step briefly blips SSH — that's normal Hiddify
behavior; run detached so it completes regardless.

## Modifying later
- Installer / configs / templates → edit here, commit, push.
- Python panel → edit in `HiddifyPanel-full`, push, then bump this repo's
  submodule pointer (`git -C hiddify-panel/src pull && git add hiddify-panel/src`).
