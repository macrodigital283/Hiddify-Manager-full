source ../common/utils.sh
activate_python_venv
install_package wireguard libev-dev libevdev2 default-libmysqlclient-dev build-essential pkg-config ssh

useradd -m hiddify-panel -s /bin/bash >/dev/null 2>&1
usermod -aG hiddify-common hiddify-panel

echo -n "" >> ../log/system/panel.log
chown hiddify-panel ../log/system/panel.log
chsh hiddify-panel -s /bin/bash

chown -R hiddify-panel:hiddify-panel /home/hiddify-panel/ >/dev/null 2>&1
localectl set-locale LANG=C.UTF-8 >/dev/null 2>&1
su hiddify-panel -c update-locale LANG=C.UTF-8 >/dev/null 2>&1
chown -R hiddify-panel:hiddify-panel . >/dev/null 2>&1
# activate venv for hiddify-panel user
if ! grep -Fxq "source /opt/hiddify-manager/.venv313/bin/activate" "/home/hiddify-panel/.bashrc" && ! grep -Fxq "export PATH=/opt/hiddify-manager/.venv313/bin:\$PATH" "/home/hiddify-panel/.bashrc"; then
    echo "source /opt/hiddify-manager/.venv313/bin/activate" >> "/home/hiddify-panel/.bashrc"
    echo "export PATH=/opt/hiddify-manager/.venv313/bin:\$PATH" >> "/home/hiddify-panel/.bashrc"
fi


ln -sf $(pwd)/hiddify-panel.service /etc/systemd/system/hiddify-panel.service
systemctl enable hiddify-panel.service

ln -sf $(pwd)/hiddify-panel-background-tasks.service /etc/systemd/system/hiddify-panel-background-tasks.service
systemctl enable hiddify-panel-background-tasks.service

if [ -n "$HIDDIFY_PANLE_SOURCE_DIR" ]; then
    echo "NOTICE: building hiddifypanel package from source..."
    echo "NOTICE: the source dir $HIDDIFY_PANLE_SOURCE_DIR"
    uv pip install -e "$HIDDIFY_PANLE_SOURCE_DIR"
fi

# STANDALONE FIX (1/2): install the bundled HiddifyPanel submodule (./src, pinned
# v12.3.3) so a plain `bash install.sh` is self-contained -- no PyPI/upstream fetch
# and no separate hiddify_installer.sh run needed. Runs before run.sh and
# set_config_from_hpanel, both of which need the hiddifypanel module + CLI.
# Idempotent: only installs when the module isn't already importable.
if [ -d "./src" ] && ! /opt/hiddify-manager/.venv313/bin/python3 -c "import hiddifypanel" 2>/dev/null; then
    echo "NOTICE: installing hiddifypanel from bundled submodule ./src ..."
    uv pip install -U wheel
    uv pip install "$(pwd)/src"
fi

# STANDALONE FIX (2/2): the pinned v12.3.3 HiddifyPanel, installed from source,
# ships ONLY the `hiddifypanel` console-script (a Flask/click group). But
# Hiddify-Manager invokes `hiddify-panel-cli` and `hiddify-http-api`
# (reload_all_configs, init-db, import-config, set-setting). Upstream PyPI wheels
# provide these; a source/submodule install does NOT -> config generation writes
# an empty current.json and every proxy service restart-loops. Create thin
# wrappers. NOTE: hiddifypanel loads app.cfg relative to CWD (HIDDIFY_CFG_PATH
# default), so the wrapper must cd into the panel dir before exec.
VENV_BIN=/opt/hiddify-manager/.venv313/bin
if [ -x "$VENV_BIN/hiddifypanel" ]; then
    for _hcmd in hiddify-panel-cli hiddify-http-api; do
        cat > "$VENV_BIN/$_hcmd" <<'WRAP'
#!/bin/bash
# Manager-level wrapper around the hiddifypanel FlaskGroup CLI (pinned v12.3.3
# ships only `hiddifypanel`). app.cfg is read relative to CWD, so cd first.
cd /opt/hiddify-manager/hiddify-panel || exit 1
exec /opt/hiddify-manager/.venv313/bin/hiddifypanel "$@"
WRAP
        chmod +x "$VENV_BIN/$_hcmd"
    done
    echo "NOTICE: created hiddify-panel-cli / hiddify-http-api wrappers"
fi

rm -rf /etc/cron.d/{hiddify_usage_update,hiddify_auto_backup}
# echo "*/1 * * * * root $(pwd)/update_usage.sh" >/etc/cron.d/hiddify_usage_update
# echo "0 */6 * * * hiddify-panel $(pwd)/backup.sh" >/etc/cron.d/hiddify_auto_backup
service cron reload >/dev/null 2>&1


##### download videos

if [[ ! -e "GeoLite2-ASN.mmdb" || $(find "GeoLite2-ASN.mmdb" -mtime +1) ]]; then
    curl --connect-timeout 10 -sL -o GeoLite2-ASN.mmdb1 https://github.com/P3TERX/GeoLite.mmdb/raw/download/GeoLite2-ASN.mmdb && mv GeoLite2-ASN.mmdb1 GeoLite2-ASN.mmdb
fi
if [[ ! -e "GeoLite2-Country.mmdb" || $(find "GeoLite2-Country.mmdb" -mtime +1) ]]; then
    curl --connect-timeout 10 -sL -o GeoLite2-Country.mmdb1 https://github.com/P3TERX/GeoLite.mmdb/raw/download/GeoLite2-Country.mmdb && mv GeoLite2-Country.mmdb1 GeoLite2-Country.mmdb
fi

# bash download_yt.sh &
