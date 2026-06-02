# Hiddify-Manager — Full standalone fork (pinned v12.3.3)

This is the COMPLETE, un-trimmed Hiddify-Manager pinned to upstream **v12.3.3**,
set up to install + run standalone from your own GitHub (no dependency on
upstream at clone or install time). Intended as a clean baseline you modify later.

## What differs from upstream v12.3.3
Three small changes — the minimal set needed to install standalone from source.
All are about *installation plumbing*; **no features are trimmed or altered**.

1. `common/hiddify_installer.sh` (`release)` case): installs HiddifyPanel from the
   bundled submodule `hiddify-panel/src` (pinned) instead of fetching the latest
   release from upstream PyPI/GitHub. Upstream gated that on a network version
   check that returns empty on a raw clone, silently skipping the panel install.

2. `hiddify-panel/install.sh` — install the panel from `./src` so a plain
   `bash install.sh` is self-contained. Upstream's `install.sh` only installs the
   panel package when `HIDDIFY_PANLE_SOURCE_DIR` is set (it never is on a clone),
   and the canonical `release` install pulls the panel wheel from PyPI. A source
   build needs this explicit step or `set_config_from_hpanel` has no panel module.

3. `hiddify-panel/install.sh` — create `hiddify-panel-cli` / `hiddify-http-api`
   wrapper commands. The pinned HiddifyPanel `pyproject.toml` declares only the
   `hiddifypanel` console-script (a Flask/click group); the upstream **PyPI wheel**
   ships the other two, but a **source/submodule** install does not. Hiddify-Manager
   calls `hiddify-panel-cli` (reload_all_configs, init-db, import-config,
   set-setting) and `hiddify-http-api`, so without these wrappers config generation
   produces an empty `current.json` and nginx/haproxy/xray/sing-box restart-loop.
   The wrappers `cd` into the panel dir (hiddifypanel reads `app.cfg` relative to
   CWD) and exec `hiddifypanel`.

Everything else is byte-identical to upstream v12.3.3. **No feature trims** —
sing-box, all transports, all protocols, telegram, warp, etc. are all present.
(If you want the trimmed/lightweight build, that's the separate
`Hiddify-Manager-trim` repo.)

> Note: the separate `Hiddify-Manager-trim` repo carries the *same* panel-source +
> wrapper plumbing fixes (its panel is identical upstream v12.3.3), so both forks
> install cleanly from a bare clone.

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
