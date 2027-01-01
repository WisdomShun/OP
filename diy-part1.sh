#!/bin/bash
#
# https://github.com/P3TERX/Actions-OpenWrt
# File name: diy-part1.sh
# Description: OpenWrt DIY script part 1 (Before Update feeds)
#
# Copyright (c) 2019-2024 P3TERX <https://p3terx.com>
#
# This is free software, licensed under the MIT License.
# See /LICENSE for more information.
#

# Add smpackage feed for plugins not shipped in LEDE official feeds.
# Only selected smpackage packages are installed in the workflow so that
# smpackage does not shadow official LEDE packages with the same name.
echo 'src-git smpackage https://github.com/kenzok8/small-package' >> feeds.conf.default
