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
git clone --depth 1 -b main https://github.com/MinimaxFlora/3proxy
git clone --depth 1 -b main https://github.com/Openwrt-Passwall/openwrt-passwall && mv -n openwrt-passwall/luci-app-passwall ./ && rm -rf openwrt-passwall
git clone --depth 1 -b main https://github.com/Openwrt-Passwall/openwrt-passwall2 && mv -n openwrt-passwall2/luci-app-passwall2 ./ && rm -rf openwrt-passwall2
git clone --depth 1 -b main https://github.com/Openwrt-Passwall/openwrt-passwall-packages && mv -n openwrt-passwall-packages/{chinadns-ng,dns2socks,geoview,hysteria,ipt2socks,microsocks,naiveproxy,shadow-tls,shadowsocks-rust,shadowsocksr-libev,simple-obfs,tcping,v2ray-geodata,v2ray-plugin,xray-core,xray-plugin} ./ && rm -rf openwrt-passwall-packages
git clone --depth 1 -b main https://github.com/nikkinikki-org/OpenWrt-nikki && mv -n OpenWrt-nikki/{nikki,luci-app-nikki} ./ && rm -rf OpenWrt-nikki
git clone --depth 1 -b main https://github.com/nikkinikki-org/OpenWrt-momo && mv -n OpenWrt-momo/{momo,luci-app-momo} ./ && rm -rf OpenWrt-momo
git clone --depth 1 -b master https://github.com/immortalwrt/homeproxy luci-app-homeproxy
git clone --depth 1 -b master https://github.com/QiuSimons/vmlinux-btf
git clone --depth 1 -b master https://github.com/immortalwrt/packages imm_packages && mv -n imm_packages/net/sing-box ./ && rm -rf imm_packages
git clone --depth 1 -b master https://github.com/QiuSimons/luci-app-daeuniverse openwrt_daeuniverse && mv -n openwrt_daeuniverse/{dae,honk,luci-app-daeuniverse} ./ && rm -rf openwrt_daeuniverse
git clone --depth 1 -b master https://github.com/vernesong/openclash && mv -n openclash/luci-app-openclash ./ && rm -rf openclash
git clone --depth 1 -b master https://github.com/fcshark-org/openwrt-fchomo && mv -n openwrt-fchomo/{luci-app-fchomo,mihomo} ./ && rm -rf openwrt-fchomo
git clone --depth 1 -b dev https://github.com/fw876/helloworld && mv -n helloworld/{dns2socks-rust,dns2tcp,gn,lua-neturl,redsocks2,shadowsocks-libev,tuic-client,luci-app-ssr-plus} ./ && rm -rf helloworld

# 通用设置
sed -i 's|include ../../lang/golang/golang-package.mk|include $(TOPDIR)/feeds/packages/lang/golang/golang-package.mk|g' sing-box/Makefile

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
