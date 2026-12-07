#!/bin/bash
# SPDX-License-Identifier: MIT
# Copyright (C) 2026 VIKINGYFY

#安装和更新软件包
UPDATE_PACKAGE() {
    local PKG_NAME=$1      # 仅用于临时目录名 .clone-$PKG_NAME
    local PKG_REPO=$2
    local PKG_BRANCH=$3
    local PKG_SPECIAL=$4

    local REPO_NAME=${PKG_REPO#*/}
    local REPO_PATH="./package/$REPO_NAME"
    local CLONE_PATH="./package/.clone-$PKG_NAME"
    local EXTRA_LIST=($5)  # 第5个参数：空格分隔的名称列表，统一负责清理与 pkg 模式提取

    # pkg 模式：从大杂烩仓库中按 EXTRA_LIST 提取，EXTRA_LIST 为空时跳过清理与提取
    # 普通模式：按 EXTRA_LIST 清理 feeds 旧目录，然后整仓移动到 ./package，不做提取
    if [[ "$PKG_SPECIAL" == "pkg" && ${#EXTRA_LIST[@]} -eq 0 ]]; then
        echo "EXTRA_LIST is empty, skip $PKG_REPO"
        return 0
    fi

    echo " "

    # 删除本地可能存在的不同名称的软件包（仅按 EXTRA_LIST 匹配，$1 不参与）
    # 清理采用模糊匹配，可连带删除同名相关的旧组件
    if [ ${#EXTRA_LIST[@]} -eq 0 ]; then
        echo "EXTRA_LIST is empty, skip feeds cleanup"
    else
        for NAME in "${EXTRA_LIST[@]}"; do
            # 查找匹配的目录
            echo "Search directory: $NAME"
            local FOUND_DIRS
            FOUND_DIRS=$(find ./feeds/luci/ ./feeds/packages/ -maxdepth 3 -type d -iname "*$NAME*" 2>/dev/null)

            # 删除找到的目录
            if [ -n "$FOUND_DIRS" ]; then
                while read -r DIR; do
                    rm -rf "$DIR"
                    echo "Delete directory: $DIR"
                done <<< "$FOUND_DIRS"
            else
                echo "Not found directory: $NAME"
            fi
        done
    fi

    # 清理上次中断残留的临时目录，避免 git clone 报 already exists
    rm -rf "$CLONE_PATH"

    # 克隆 GitHub 仓库
    git clone --depth=1 --single-branch --branch "$PKG_BRANCH" "https://github.com/$PKG_REPO.git" "$CLONE_PATH"

    # 处理克隆的仓库
    if [[ "$PKG_SPECIAL" == "pkg" ]]; then
        # 按 EXTRA_LIST 中的每个名称分别提取，命中即复制到 ./package
        # 提取采用精确匹配（避免 luci-app-vantage 顺带匹配 luci-app-vantage-aps 等），
        # 确需批量提取时可显式传通配符，例如 "luci-app-vantage*"
        for NAME in "${EXTRA_LIST[@]}"; do
            local MATCHED
            MATCHED=$(find "$CLONE_PATH" -mindepth 1 -maxdepth 4 -type d -iname "$NAME" -prune -print)

            if [ -z "$MATCHED" ]; then
                echo "Not found in repo: $NAME"
                continue
            fi

            while read -r DIR; do
                local TARGET="./package/$(basename "$DIR")"

                # 目标目录已存在时先删除，避免旧文件残留（cp -rf 只会合并覆盖，不会清理多出来的文件）
                if [ -e "$TARGET" ]; then
                    rm -rf "$TARGET"
                    echo "Remove existing: $TARGET"
                fi

                cp -a "$DIR" ./package/
                echo "Extract directory: $DIR"
            done <<< "$MATCHED"
        done

        rm -rf "$CLONE_PATH"
    else
        rm -rf "$REPO_PATH"
        mv "$CLONE_PATH" "$REPO_PATH"
    fi


}

# 调用示例
# $1 仅用于临时目录名（./package/.clone-$1），不参与清理与提取，$5 才是清理/提取用的名称列表
# UPDATE_PACKAGE "包名" "项目地址" "项目分支" "pkg，可选，pkg 模式下按 $5 从大杂烩中单独提取" "$5 名称列表，空格分隔，可选，用于清理 feeds 旧目录"
# 普通模式（$4 为空）：按 $5 清理 feeds 旧目录后整仓移动到 ./package/<仓库名>，$5 不用于提取
# UPDATE_PACKAGE "open-app-filter" "destan19/OpenAppFilter" "master" "" "luci-app-appfilter oaf" 这样会把原有的open-app-filter，luci-app-appfilter，oaf相关组件删除，不会出现coremark错误。
# pkg 模式（$4 为 pkg）：按 $5 从大杂烩仓库中逐个提取（目录名精确匹配，可用 * 通配），$5 为空则跳过清理与提取
# UPDATE_PACKAGE "vantage" "anothaDev/luci-theme-vantage" "main" "pkg" "luci-app-vantage luci-theme-vantage"
# UPDATE_PACKAGE "viking" "VIKINGYFY/packages" "main" "pkg" "miniupnpd luci-app-upnp"
# UPDATE_PACKAGE "argon" "sbwml/luci-theme-argon" "openwrt-25.12"
# UPDATE_PACKAGE "aurora" "eamonxg/luci-theme-aurora" "master"
# UPDATE_PACKAGE "aurora-config" "eamonxg/luci-app-aurora-config" "master"
# UPDATE_PACKAGE "fluent" "LazuliKao/luci-theme-fluent" "main"
# UPDATE_PACKAGE "footstrap" "VizzleTF/luci-theme-footstrap" "main"
# UPDATE_PACKAGE "kucat" "sirpdboy/luci-theme-kucat" "master"
# UPDATE_PACKAGE "kucat-config" "sirpdboy/luci-app-kucat-config" "master"
# UPDATE_PACKAGE "shadcn" "eamonxg/luci-theme-shadcn" "main"
UPDATE_PACKAGE "vantage" "anothaDev/luci-theme-vantage" "main" "pkg" "luci-app-vantage luci-theme-vantage"

# UPDATE_PACKAGE "momo" "nikkinikki-org/OpenWrt-momo" "main"
# UPDATE_PACKAGE "openclash" "vernesong/OpenClash" "dev" "pkg" "luci-app-openclash"
# UPDATE_PACKAGE "passwall" "Openwrt-Passwall/openwrt-passwall" "main" "pkg" "luci-app-passwall"
# UPDATE_PACKAGE "passwall2" "Openwrt-Passwall/openwrt-passwall2" "main" "pkg" "luci-app-passwall2"
# honk + luci-app-honk + luci-lib-daeuniverse + vmlinux-btf(-builtin) 全部取自
# 上游维护方 daeuniverse/openwrt-packages。整仓克隆：honk 的 Build/Prepare 要求
# 源码位于 honk/src，该目录被上游 .gitignore 排除、由 Settings.sh 另行补齐。
# 注意 honk 只支持 25.12（内核 6.12），且 BTF 依赖用 vmlinux-btf-builtin 满足。
#UPDATE_PACKAGE "daeuniverse" "daeuniverse/openwrt-packages" "main"
UPDATE_PACKAGE "nikki" "nikkinikki-org/OpenWrt-nikki" "main" "" "nikki"

# UPDATE_PACKAGE "diskmanager" "4IceG/luci-app-mini-diskmanager" "main"
# UPDATE_PACKAGE "qmodem" "FUjr/QModem" "main"
# 普通模式示例：$5 只用于清理 feeds 旧目录，整仓内容会被整体移动到 ./package/packages，不会按 $5 提取
#UPDATE_PACKAGE "viking" "VIKINGYFY/packages" "main" "" "axonhub gecoosac miniupnpd sing-box luci-app-homeproxy luci-app-timewol luci-app-upnp luci-app-wolplus luci-app-wolultra"
UPDATE_PACKAGE "easytier" "EasyTier/luci-app-easytier" "main" "" "easytier"
UPDATE_PACKAGE "viking" "VIKINGYFY/packages" "main" "pkg" "miniupnpd luci-app-upnp"

# UPDATE_PACKAGE "diskman" "sbwml/luci-app-diskman" "main"
# UPDATE_PACKAGE "mosdns" "sbwml/luci-app-mosdns" "v5" "" "v2dat"
# UPDATE_PACKAGE "openlist2" "sbwml/luci-app-openlist2" "main"
# UPDATE_PACKAGE "qbittorrent" "sbwml/luci-app-qbittorrent" "master" "" "qt6base qt6tools rblibtorrent"
# UPDATE_PACKAGE "quickfile" "sbwml/luci-app-quickfile" "main"

# UPDATE_PACKAGE "ddns-go" "sirpdboy/luci-app-ddns-go" "main"
# UPDATE_PACKAGE "netspeedtest" "sirpdboy/netspeedtest" "main" "" "homebox ookla-speedtest"
# UPDATE_PACKAGE "netwizard" "sirpdboy/luci-app-netwizard" "main"
# UPDATE_PACKAGE "partexp" "sirpdboy/luci-app-partexp" "main"
# UPDATE_PACKAGE "timecontrol" "sirpdboy/luci-app-timecontrol" "main"

# UPDATE_PACKAGE "natmapt" "muink/openwrt-natmapt" "master"
# UPDATE_PACKAGE "stuntman" "muink/openwrt-stuntman" "master"
# UPDATE_PACKAGE "luci-app-natmapt" "muink/luci-app-natmapt" "master"

# UPDATE_PACKAGE "airpi3000m-fancontrol" "LianXia233/luci-app-airpi3000m-fancontrol" "main"
# UPDATE_PACKAGE "chfs" "LianXia233/luci-app-chfs" "main"
# UPDATE_PACKAGE "fm350" "LianXia233/luci-app-fm350" "main"
# UPDATE_PACKAGE "h5000m-netmode" "LianXia233/luci-app-h5000m-netmode" "main"
# UPDATE_PACKAGE "mt5700" "LianXia233/luci-app-mt5700" "main"
# UPDATE_PACKAGE "mt5700m" "LianXia233/luci-app-mt5700m" "main"
# UPDATE_PACKAGE "netmonitor" "LianXia233/luci-app-netmonitor" "main"
# UPDATE_PACKAGE "qmodem-generic" "LianXia233/luci-app-qmodem-generic" "main"

#更新软件包版本
UPDATE_VERSION() {
    local PKG_NAME=$1
    local PKG_MARK=${2:-false}
    local PKG_FILES=$(find ./package/ ./feeds/packages/ -maxdepth 3 -type f -wholename "*/$PKG_NAME/Makefile")

    if [ -z "$PKG_FILES" ]; then
        echo "$PKG_NAME not found!"
        return
    fi

    echo -e "\n$PKG_NAME version update has started!"

    for PKG_FILE in $PKG_FILES; do
        local PKG_REPO=$(grep -Po "PKG_SOURCE_URL:=https://.*github.com/\K[^/]+/[^/]+(?=.*)" $PKG_FILE)
        local PKG_TAG=$(curl -sL "https://api.github.com/repos/$PKG_REPO/releases" | jq -r "map(select(.prerelease == $PKG_MARK)) | first | .tag_name")

        local OLD_VER=$(grep -Po "PKG_VERSION:=\K.*" "$PKG_FILE")
        local OLD_URL=$(grep -Po "PKG_SOURCE_URL:=\K.*" "$PKG_FILE")
        local OLD_FILE=$(grep -Po "PKG_SOURCE:=\K.*" "$PKG_FILE")
        local OLD_HASH=$(grep -Po "PKG_HASH:=\K.*" "$PKG_FILE")

        local PKG_URL=$([[ "$OLD_URL" == *"releases"* ]] && echo "${OLD_URL%/}/$OLD_FILE" || echo "${OLD_URL%/}")

        local NEW_VER=$(echo $PKG_TAG | sed -E 's/[^0-9]+/\./g; s/^\.|\.$//g')
        local NEW_URL=$(echo $PKG_URL | sed "s/\$(PKG_VERSION)/$NEW_VER/g; s/\$(PKG_NAME)/$PKG_NAME/g")
        local NEW_HASH=$(curl -sL "$NEW_URL" | sha256sum | cut -d ' ' -f 1)

        echo "old version: $OLD_VER $OLD_HASH"
        echo "new version: $NEW_VER $NEW_HASH"

        if [[ "$NEW_VER" =~ ^[0-9].* ]] && dpkg --compare-versions "$OLD_VER" lt "$NEW_VER"; then
            sed -i "s/PKG_VERSION:=.*/PKG_VERSION:=$NEW_VER/g" "$PKG_FILE"
            sed -i "s/PKG_HASH:=.*/PKG_HASH:=$NEW_HASH/g" "$PKG_FILE"
            echo "$PKG_FILE version has been updated!"
        else
            echo "$PKG_FILE version is already the latest!"
        fi
    done
}

#UPDATE_VERSION "软件包名" "测试版，true，可选，默认为否"
#UPDATE_VERSION "sing-box"

#引入私有扩展脚本
# if [ -f "$GITHUB_WORKSPACE/Scripts/PRIVATE.sh" ]; then
#     source "$GITHUB_WORKSPACE/Scripts/PRIVATE.sh"
# fi
