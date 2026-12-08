#!/bin/bash

# 清理插件
rm -rf feeds/packages/net/onionshare-cli
# rm -rf feeds/luci/applications/luci-app-passwall
rm -rf feeds/luci/applications/luci-app-adguardhome
rm -rf feeds/packages/net/adguardhome

# Git稀疏克隆，只克隆指定目录到本地
function git_sparse_clone() {
  branch="$1" repourl="$2" && shift 2
  git clone --depth=1 -b $branch --single-branch --filter=blob:none --sparse $repourl
  repodir=$(echo $repourl | awk -F '/' '{print $(NF)}')
  cd $repodir && git sparse-checkout set $@
  mv -f $@ ../package
  cd .. && rm -rf $repodir
}

# 添加额外插件
git clone --depth=1 https://github.com/badcrazy/luci-app-adguardhome package/luci-app-adguardhome
git clone --depth=1 https://github.com/EasyTier/luci-app-easytier package/luci-app-easytier
# 添加 helloworld feed
# git clone --depth=1 https://github.com/fw876/helloworld package/helloworld
# 移除 OpenWrt Feeds 自带的核心库
# rm -rf feeds/packages/net/{xray-core,v2ray-geodata,sing-box,chinadns-ng,dns2socks,hysteria,ipt2socks,microsocks,naiveproxy,shadowsocks-libev,shadowsocks-rust,shadowsocksr-libev,simple-obfs,tcping,trojan-plus,tuic-client,v2ray-plugin,xray-plugin,geoview,shadow-tls}
#git clone --depth=1 https://github.com/Openwrt-Passwall/openwrt-passwall-packages package/passwall-packages

# 移除 OpenWrt Feeds 过时的LuCI版本
# rm -rf feeds/luci/applications/luci-app-passwall
# rm -rf feeds/luci/applications/luci-app-openclash
# git clone --depth=1 https://github.com/Openwrt-Passwall/openwrt-passwall package/luci-app-passwall
# git clone --depth=1 https://github.com/Openwrt-Passwall/openwrt-passwall2 package/luci-app-passwall2
# git clone --depth=1 https://github.com/vernesong/OpenClash package/luci-app-openclash

# 清理 PassWall 的 chnlist 规则文件
# echo "baidu.com"  > package/luci-app-passwall/luci-app-passwall/root/usr/share/passwall/rules/chnlist

./scripts/feeds update -a
./scripts/feeds install -a

# ===== Argon 3.x 主题 =====
# 1) 这里必须排在 feeds install -a 之后，且要先干掉 feeds 自带的旧版主题：
#    LiBwrt 的 luci feed 里已经有 luci-theme-argon 2.4.3，buildroot 扫描时会同时看到
#    feeds/luci/themes/luci-theme-argon 和 package/luci-theme-argon，同名的前者会静默
#    胜出（日志里表现为 make -C feeds/luci/themes/luci-theme-argon compile），
#    结果编进固件的是旧版、我们的 3.x 白克隆。
# 2) v3 已把主题与设置页合并为单个包，feeds 里的旧 luci-app-argon-config 也一并清掉。
rm -rf package/feeds/luci/luci-theme-argon
rm -rf feeds/luci/themes/luci-theme-argon
rm -rf package/feeds/luci/luci-app-argon-config
rm -rf feeds/luci/applications/luci-app-argon-config
git clone --depth=1 https://github.com/jerrykuku/luci-theme-argon package/luci-theme-argon
# 去掉 .git，避免 buildroot 扫描时把它当源码树（也省 ~1MB）
rm -rf package/luci-theme-argon/.git
