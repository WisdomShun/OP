# OPBuilder 配置快照（ImmortalWrt 24.10）

此目录与 PVE 上 OPBuilder（CT101）实际使用的编译配置保持一致，用于后续接入 GitHub Actions。
仓库根目录现有的 LEDE 流水线和 `.config` 暂时保持不动。

## 内容

| 路径 | 说明 |
|---|---|
| `.config` | OPBuilder 的完整配置（x86/64 generic、SquashFS、combined-efi qcow2、512 MiB rootfs、诊断包、OpenClash/Subconverter/daed 等） |
| `feeds.conf` | 7 个 feed：packages/luci/routing/telephony（ImmortalWrt 24.10）+ small/kenzo/smpackage |
| `files/` | 根文件系统 overlay：`99-default-lan-ip` 将 LAN 默认地址设为 `192.168.100.100` |
| `patches/` | 对 feed 的本地补丁（见下） |
| `scripts/prepare-feeds.sh` | 复现 feed 定制：Go 1.27、删冲突包、打补丁、清理 daed 链接 |
| `scripts/setup-llvm-bpf.sh` | 用宿主 clang 14 注册 `llvm-bpf` 预编译工具链（bpf-headers/daed eBPF 需要） |

## 补丁与定制

- `patches/packages-rust.patch`：`lang/rust` 的 `x.py` 增加 `--jobs 1`（3 GB 内存的 OPBuilder 防 OOM；内存更大的 runner 可放宽）
- `patches/kenzo-adguardhome.patch`：AdGuardHome 默认上游 DNS 改为 `127.0.0.1:7874`（OpenClash DNS）
- `patches/small-openclash.patch`：OpenClash 安装时对静态资源 `chmod a+rX`，避免 uhttpd 403
- `patches/smpackage-subconverter.patch`：`luci-app-subconverter` 复制本包用 `$(CURDIR)` 而非 `$(TOPDIR)`
- `prepare-feeds.sh` 另外会：用 `kenzok8/golang` 1.27 替换 `feeds/packages/lang/golang`；删除 packages feed 中与其它 feed 冲突的 `mosdns/sing-box/v2ray*/xray*` 及 `v2ray-geodata/update.sh`；删除 smpackage `luci-app-tailscale` 的两个文件；移除 `package/feeds/packages/daed` 链接

## 使用方式（手动/未来 workflow）

```bash
OP=/path/to/OP/immortalwrt
git clone https://github.com/immortalwrt/immortalwrt -b openwrt-24.10 openwrt
cd openwrt
cp "$OP/feeds.conf" feeds.conf
cp "$OP/.config" .config
cp -a "$OP/files/." files/
./scripts/feeds update -a
"$OP/scripts/prepare-feeds.sh" "$PWD"
./scripts/feeds install -a
"$OP/scripts/prepare-feeds.sh" --post-install "$PWD"
"$OP/scripts/setup-llvm-bpf.sh" "$PWD"
make defconfig
make -j$(nproc)
```

环境前提：Ubuntu 22.04、`clang`/`llvm` 14（`sudo apt-get install -y clang llvm`）、
Debian/OpenWrt 常规编译依赖；以 root 运行时需 `export FORCE_UNSAFE_CONFIGURE=1`
（GNU tar configure 的 root 检查）。

注意：不要把 OPBuilder 的 `manager.sh` 同步到仓库（内含 PVE 明文密码），也不要在 Actions 中自动推送 PVE 磁盘；
构建产物走 GitHub Release/Artifact，导入 PVE 另行进行。
