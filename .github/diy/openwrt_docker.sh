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

### 通用插件 ###
git clone --depth 1 -b openwrt-25.12 https://github.com/sbwml/luci-app-dockerman
git clone --depth 1 https://github.com/sbwml/packages_utils_docker
git clone --depth 1 https://github.com/sbwml/packages_utils_dockerd
git clone --depth 1 https://github.com/sbwml/packages_utils_containerd
git clone --depth 1 https://github.com/sbwml/packages_utils_runc

# 相关设置
# 上游 Makefile 按 packages/luci feed 布局写相对路径，本仓为扁平目录，同步时修正
sed -i 's|include ../../luci.mk|include $(TOPDIR)/feeds/luci/luci.mk|' luci-app-dockerman/Makefile
sed -i 's|include ../../lang/golang/golang-package.mk|include $(TOPDIR)/feeds/packages/lang/golang/golang-package.mk|' packages_utils_runc/Makefile
sed -i 's|../dockerd/git-short-commit.sh|../packages_utils_dockerd/git-short-commit.sh|' packages_utils_docker/Makefile
sed -i 's|../containerd/Makefile|../packages_utils_containerd/Makefile|' packages_utils_dockerd/Makefile
sed -i 's|../runc/Makefile|../packages_utils_runc/Makefile|' packages_utils_dockerd/Makefile
sed -i 's|../tini/Makefile|$(TOPDIR)/feeds/packages/utils/tini/Makefile|' packages_utils_dockerd/Makefile
sed -i 's|"../docker/Makefile"|"../packages_utils_docker/Makefile"|' packages_utils_dockerd/Makefile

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
