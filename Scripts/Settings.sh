#!/bin/bash

#添加编译日期标识
sed -i "s/(\(luciversion || ''\))/(\1) + (' \/ $WRT_CONFIG-$WRT_DATE')/g" $(find ./feeds/luci/modules/luci-mod-status/ -type f -name "10_system.js")

#修改默认主机名
CFG_FILE="./package/base-files/files/bin/config_generate"
sed -i "s/hostname='.*'/hostname='${WRT_CONFIG##*-}'/g" $CFG_FILE

#高通平台调整
DTS_PATH="./target/linux/qualcommax/files/arch/arm64/boot/dts/qcom/"
if [[ "${WRT_CONFIG##*-}" == "JDC1800" ]]; then
    #无WIFI配置调整Q6大小
    find $DTS_PATH -type f ! -iname '*nowifi*' -exec sed -i 's/ipq\(6018\|8074\).dtsi/ipq\1-nowifi.dtsi/g' {} +
    echo "qualcommax set up nowifi successfully!"
fi

# 修 feeds/packages/lang/rust 的 LLVM 下载
# immortalwrt 的 feeds 在 master / openwrt-25.12 上写的是
#   --set=llvm.download-ci-llvm=true
# 这会让 rustc bootstrap 去 ci-artifacts.rust-lang.org 拉按 commit 钉死的
# 预编译 LLVM：
#   https://ci-artifacts.rust-lang.org/rustc-builds/<commit>/rust-dev-1.96.0-*.tar.xz
# 而这类 CI 产物会被定期清理，1.96.0 的那份早已 404，于是 host-compile 在
# 一两分钟内就失败，控制台只剩一行 "package/feeds/packages/rust [host]
# failed to build."。openwrt 官方 feeds 三个分支都已改成 false，immortalwrt
# 只是没同步这个修复。
# 改成 false 后 rustc 自己编译 LLVM，不再依赖已失效的产物。
RUST_MAKEFILE="./feeds/packages/lang/rust/Makefile"
if [ -f "$RUST_MAKEFILE" ]; then
    if grep -q -- "--set=llvm.download-ci-llvm=true" "$RUST_MAKEFILE"; then
        sed -i 's/--set=llvm\.download-ci-llvm=true/--set=llvm.download-ci-llvm=false/' "$RUST_MAKEFILE"
        echo "rust: patched llvm.download-ci-llvm=true -> false (avoid dead ci-artifacts)"
    else
        echo "rust: llvm.download-ci-llvm already ok, skip patch"
    fi
    grep -n "download-ci-llvm" "$RUST_MAKEFILE" || true
else
    echo "rust: $RUST_MAKEFILE not found, skip patch"
fi
