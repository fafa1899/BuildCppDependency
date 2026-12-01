#!/bin/bash

# 使用仓库内的源码构建 SQLite。
InstallDir=""
common_args=()

while [[ $# -gt 0 ]]; do
    case "$1" in
        -installdir)
            if [[ -z "${2:-}" ]]; then
                echo "错误: -installdir 缺少参数" >&2
                exit 1
            fi
            InstallDir="$2"
            shift 2
            ;;
        -force|-noclean)
            common_args+=("$1")
            shift
            ;;
        *)
            echo "未知参数: $1" >&2
            exit 1
            ;;
    esac
done

if [[ -z "$InstallDir" ]]; then
    echo "错误: 必须指定 -installdir 参数" >&2
    exit 1
fi

Name="sqlite-3.4.6.1"

# 旧版本的安装标记可能存在，但没有安装 pkg-config 文件。
if [[ -f "${InstallDir%/}/installed/${Name}.installed" &&
      ! -f "${InstallDir%/}/lib/pkgconfig/sqlite3.pc" ]]; then
    common_args+=(-force)
fi

exec ./build-common.sh -installdir "$InstallDir" "${common_args[@]}" \
    -cmake-adapter ./cmake/SQLiteLibrary/CMakeLists.txt -- \
    "$Name" "${Name}.zip" "../Source" "./${Name}" ""
