#!/bin/bash
#
# Reproduce the OPBuilder feed customisations on an ImmortalWrt 24.10 tree.
#
# Usage:
#   scripts/prepare-feeds.sh [OPENWRT_DIR]
#
# Run after `./scripts/feeds update -a` (and before `./scripts/feeds install -a`).
# Safe to run again after install: patches are checked before being applied.
#
set -euo pipefail

POST_INSTALL=false
if [ "${1:-}" = "--post-install" ]; then
    POST_INSTALL=true
    shift
fi

SRC="${1:-$PWD}"
SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
PATCH_DIR="${PATCH_DIR:-$SCRIPT_DIR/../patches}"

cd "$SRC"
[ -d feeds ] || { echo "error: $SRC/feeds not found" >&2; exit 1; }

if $POST_INSTALL; then
    rm -rf \
        package/feeds/packages/mosdns \
        package/feeds/packages/sing-box \
        package/feeds/packages/v2ray-core \
        package/feeds/packages/v2ray-geodata \
        package/feeds/packages/v2ray-plugin \
        package/feeds/packages/v2raya \
        package/feeds/packages/xray-core \
        package/feeds/packages/xray-plugin \
        package/feeds/packages/daed
    exit 0
fi

# Go 1.27 toolchain from kenzok8/golang (upstream packages feed ships an older Go).
if [ -d feeds/packages/lang/golang/.git ]; then
    git -C feeds/packages/lang/golang checkout -f 1.27
    git -C feeds/packages/lang/golang pull --ff-only || true
else
    rm -rf feeds/packages/lang/golang
    git clone --depth 1 --branch 1.27 https://github.com/kenzok8/golang feeds/packages/lang/golang
fi

# Drop packages duplicated/conflicting with small/kenzo/smpackage feeds.
rm -rf \
    feeds/packages/net/mosdns \
    feeds/packages/net/sing-box \
    feeds/packages/net/v2ray-core \
    feeds/packages/net/v2ray-plugin \
    feeds/packages/net/v2raya \
    feeds/packages/net/xray-core \
    feeds/packages/net/xray-plugin
rm -f feeds/packages/net/v2ray-geodata/update.sh

apply_patch() {
    local feed="$1" patch="$2"
    if git -C "feeds/$feed" apply --reverse --check "$patch" >/dev/null 2>&1; then
        echo "already applied: $feed $(basename "$patch")"
    else
        git -C "feeds/$feed" apply "$patch"
        echo "applied: $feed $(basename "$patch")"
    fi
}

apply_patch packages "$PATCH_DIR/packages-rust.patch"
apply_patch kenzo "$PATCH_DIR/kenzo-adguardhome.patch"
apply_patch small "$PATCH_DIR/small-openclash.patch"
apply_patch smpackage "$PATCH_DIR/smpackage-subconverter.patch"

# Avoid file conflicts with the core tailscale package.
rm -f \
    feeds/smpackage/luci-app-tailscale/root/etc/config/tailscale \
    feeds/smpackage/luci-app-tailscale/root/etc/init.d/tailscale

# Remove stale package symlinks pointing at the dropped packages (if installed).
if [ -d package/feeds ]; then
    rm -rf \
        package/feeds/packages/mosdns \
        package/feeds/packages/sing-box \
        package/feeds/packages/v2ray-core \
        package/feeds/packages/v2ray-geodata \
        package/feeds/packages/v2ray-plugin \
        package/feeds/packages/v2raya \
        package/feeds/packages/xray-core \
        package/feeds/packages/xray-plugin \
        package/feeds/packages/daed
fi
