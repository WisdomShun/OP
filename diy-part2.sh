#!/bin/bash
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part2.sh
# Description: OpenWrt DIY script part 2 (After Update feeds)
#
# Copyright (c) 2019-2024 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#

# Modify default IP (match current router LAN address)
sed -i 's/192.168.1.1/192.168.100.100/g' package/base-files/files/bin/config_generate

# Modify default theme
#sed -i 's/luci-theme-bootstrap/luci-theme-argon/g' feeds/luci/collections/luci/Makefile

# Modify hostname
sed -i 's/LEDE/OpenWrt/g' package/base-files/files/bin/config_generate

# Fix smpackage luci-app-subconverter install path (expects package dir under TOPDIR)
if [ -f feeds/smpackage/luci-app-subconverter/Makefile ]; then
	sed -i 's|\$(TOPDIR)/package/\$(PKG_NAME)/\*|\$(CURDIR)/*|' feeds/smpackage/luci-app-subconverter/Makefile
fi
