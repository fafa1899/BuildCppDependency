#!/bin/bash

# 在同一目录生成临时文件，安装标记通过原子重命名发布。
write_install_marker() (
    set -e
    local marker="$1" package="$2" method="$3" temporary
    mkdir -p -- "${marker%/*}"
    temporary=$(mktemp "$marker.XXXXXX")
    trap 'rm -f -- "$temporary"' EXIT
    printf 'Installed on %s\nPackage=%s\nGenerator=%s\n' \
        "$(date '+%Y-%m-%d %H:%M:%S')" "$package" "$method" > "$temporary"
    mv -fT -- "$temporary" "$marker"
    echo "✅ 已生成安装标记: $marker"
)
