#!/bin/bash
function git_sparse_clone() {
branch="$1" rurl="$2" localdir="$3" && shift 3
git clone -b $branch --depth 1 --filter=blob:none --sparse $rurl $localdir
cd $localdir
git sparse-checkout init --cone
git sparse-checkout set $@
mv -n $@ ../
cd ..
rm -rf $localdir
}

function mvdir() {
mv -n `find $1/* -maxdepth 0 -type d` ./
rm -rf $1
}

# 科学插件
git clone --depth 1 -b v5 https://github.com/sbwml/openwrt_helloworld && mv -n openwrt_helloworld/{chinadns-ng,dns2socks,dns2socks-rust,dns2tcp,geoview,hysteria,ipt2socks,kcptun,lua-neturl,luci-app-homeproxy,luci-app-openclash,luci-app-passwall,luci-app-passwall2,luci-app-ssr-plus,microsocks,naiveproxy,pdnsd,redsocks2,shadow-tls,shadowsocks-libev,shadowsocks-rust,shadowsocksr-libev,simple-obfs,sing-box,tcping,trojan-plus,trojan,tuic-client,v2ray-core,v2ray-geodata,v2ray-plugin,xray-core,xray-plugin} ./ && rm -rf openwrt_helloworld
git clone --depth 1 -b main https://github.com/nikkinikki-org/OpenWrt-nikki && mv -n OpenWrt-nikki/{mihomo-meta,nikki,luci-app-nikki} ./ && rm -rf OpenWrt-nikki
git clone --depth 1 -b main https://github.com/nikkinikki-org/OpenWrt-momo && mv -n OpenWrt-momo/{momo,luci-app-momo} ./ && rm -rf OpenWrt-momo
git clone --depth 1 -b master https://github.com/QiuSimons/luci-app-daeuniverse && mv -n openwrt_daeuniverse/{dae,honk,luci-app-daeuniverse} ./ && rm -rf openwrt_daeuniverse
curl -L -o ./patch-luci-app-ssr-plus.patch https://raw.githubusercontent.com/sbwml/openwrt_helloworld/refs/heads/v5/patch-luci-app-ssr-plus.patch

# 相关设置
sed -i 's|https://github.com/sbwml/openwrt_helloworld/releases/download/dns2socks|https://github.com/MinimaxFlora/openwrt_helloworld/releases/download/dns2socks|g' dns2socks/Makefile

# ── 提前保存各包的上游最新 commit 信息（在删除 .git 之前）──
echo "保存上游 commit 信息..."
: > /tmp/upstream_commit_msgs.txt
for dir in */; do
    pkg="${dir%/}"
    [ -d "$pkg/.git" ] || continue
    msg=$(git -C "$pkg" log -1 --pretty=format:'%s' 2>/dev/null)
    [ -n "$msg" ] && printf '%s|%s\n' "$pkg" "$msg" >> /tmp/upstream_commit_msgs.txt
done
echo "已保存 $(wc -l < /tmp/upstream_commit_msgs.txt) 个包的 commit 信息"

rm -rf ./*/.git ./*/.gitattributes ./*/.svn ./*/.github ./*/.gitignore
exit 0
