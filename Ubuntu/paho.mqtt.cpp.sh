#!/bin/bash

# 使用仓库内的源码构建 paho.mqtt.cpp。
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

Name="paho.mqtt.cpp"
CMakeArgs="-DPAHO_WITH_MQTT_C=TRUE -DPAHO_WITH_SSL=ON -DOPENSSL_ROOT_DIR=$(printf '%q' "$(realpath -m -- "$InstallDir")") -DCMAKE_INSTALL_RPATH=$(printf '%q' '$ORIGIN/../lib;$ORIGIN/../lib64')"

exec ./build-common.sh -installdir "$InstallDir" "${common_args[@]}" -requiredlibs "openssl" -- \
    "$Name" "${Name}.zip" "../Source" "./$Name" "$CMakeArgs"
