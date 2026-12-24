#!/bin/bash

# 使用仓库内的源码构建 AWS SDK for C++ 1.11.956。
InstallDir=""
common_args=()

while [[ $# -gt 0 ]]; do
    case "$1" in
        -installdir)
            [[ -n "${2:-}" ]] || { echo "错误: -installdir 缺少参数" >&2; exit 1; }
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

[[ -n "$InstallDir" ]] || { echo "错误: 必须指定 -installdir 参数" >&2; exit 1; }

Name="aws-sdk-cpp-1.11.956"
InstallDir=$(realpath -m -- "$InstallDir") || exit $?
Marker="$InstallDir/installed/$Name.installed"
Force=false
NoClean=false
for arg in "${common_args[@]}"; do
    case "$arg" in
        -force) Force=true ;;
        -noclean) NoClean=true ;;
    esac
done

if [[ "$Force" == false && -f "$Marker" ]]; then
    echo "✅ 库已存在: $Marker，跳过构建 (使用 -force 可强制重建)"
    exit 0
fi
rm -f -- "$Marker"

PartsManifest="../Source/$Name.zip.parts.json"
[[ -f "$PartsManifest" ]] || { echo "错误: 找不到 AWS SDK 分卷清单: $PartsManifest" >&2; exit 1; }

WorkDir=$(mktemp -d "./build-$Name.XXXXXX")
SourcePath="$WorkDir/source"
Archive="$WorkDir/$Name.zip"
mkdir -p -- "$SourcePath"
if [[ "$NoClean" == false ]]; then
    trap 'rm -rf -- "$WorkDir"' EXIT
else
    echo "已保留构建目录: $WorkDir"
fi

mapfile -t Parts < <(python3 - "$PartsManifest" <<'PY'
import json
import sys
manifest = json.load(open(sys.argv[1], encoding="utf-8"))
for part in manifest["Parts"]:
    print(part["Name"])
PY
)
[[ "${#Parts[@]}" -gt 0 ]] || { echo "错误: AWS SDK 分卷清单为空" >&2; exit 1; }
for part in "${Parts[@]}"; do
    [[ -f "../Source/$part" ]] || { echo "错误: 缺少分卷: ../Source/$part" >&2; exit 1; }
    cat -- "../Source/$part" >> "$Archive"
done

unzip -q "$Archive" -d "$SourcePath"
[[ -f "$SourcePath/CMakeLists.txt" ]] || { echo "错误: AWS SDK 压缩包未在根目录找到 CMakeLists.txt" >&2; exit 1; }

CMakeArgs="-DBUILD_ONLY=s3 -DUSE_CRT_HTTP_CLIENT=ON -DUSE_CRT_HTTP_CLIENT_ASYNC_IO=OFF"
CMakeArgs+=" -DBUILD_DEPS=ON -DBUILD_SHARED_LIBS=ON -DENABLE_TESTING=OFF -DAUTORUN_UNIT_TESTS=OFF"
CMakeArgs+=" -DBUILD_TESTING=OFF -DAWS_SDK_WARNINGS_ARE_ERRORS=OFF -DCPP_STANDARD=17"
CMakeArgs+=" -DENABLE_ZLIB_REQUEST_COMPRESSION=OFF -DFORCE_CURL=OFF -DENFORCE_SUBMODULE_VERSIONS=OFF"
CMakeArgs+=" -DCMAKE_DISABLE_FIND_PACKAGE_Git=ON -DCMAKE_POLICY_VERSION_MINIMUM=3.5"
CMakeArgs+=" -DCMAKE_INSTALL_RPATH=$(printf '%q' '$ORIGIN/../lib;$ORIGIN/../lib64')"

exec ./build-common.sh -installdir "$InstallDir" "${common_args[@]}" \
    -source-tree "$SourcePath" -- "$Name" "" "" "$WorkDir/build" "$CMakeArgs"
