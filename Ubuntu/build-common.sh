#!/bin/bash

# build-common.sh - 通用构建脚本
# 默认参数顺序：Name ZipFileName SourceDir BuildDir CMakeArgs [ParallelArg]
# 安装状态由 installed/<Name>.installed 记录。
# 可选参数：
#   -force         强制重新构建，即使已安装
#   -installdir    <path> 指定安装目录
#   -noclean       构建完成后不清理源码和构建目录
#   -source-tree   <path> 使用并保留现有 CMake 源码目录
#   -requiredlibs  <lib1 lib2 ...> 指定需要提前安装的依赖库（可选）
#
# 用法示例：
#   ./build-common.sh -installdir /opt/3rdparty -force -requiredlibs "zlib openssl" -- \
#       myproject-1.0 myproject.zip ../Source ./build-myproject \
#       "-DCMAKE_POSITION_INDEPENDENT_CODE=ON"

set -euo pipefail  # 严格模式：任何错误都将终止脚本

# 加载系统环境变量
source /etc/environment || true

# 默认值
Generator="Unix Makefiles"
InstallDir=""
FORCE=false
NOClean=false
SourceSubDir=""
SourceTree=""
CMakeAdapter=""
REQUIRED_LIBS=""  # 支持通过 -requiredlibs 传入依赖库列表，允许为空

# 解析可选参数
while [[ $# -gt 0 ]]; do
  case $1 in
    -force)
      FORCE=true
      shift
      ;;
    -noclean)
      NOClean=true
      shift
      ;;
    -installdir)
      if [[ -n "${2:-}" ]]; then
        InstallDir="$2"
        shift 2
      else
        echo "错误: -installdir 缺少参数" >&2
        exit 1
      fi
      ;;
    -cmake-adapter)
      if [[ -z "${2:-}" || ! -f "$2" ]]; then
        echo "错误: -cmake-adapter 需要指定存在的 CMakeLists.txt 文件" >&2
        exit 1
      fi
      CMakeAdapter="$2"
      shift 2
      ;;
    -source-subdir)
      if [[ -z "${2:-}" ]]; then
        echo "错误: -source-subdir 缺少参数" >&2
        exit 1
      fi
      SourceSubDir="$2"
      shift 2
      ;;
    -source-tree)
      if [[ -z "${2:-}" || ! -f "$2/CMakeLists.txt" ]]; then
        echo "错误: -source-tree 需要包含 CMakeLists.txt 的目录" >&2
        exit 1
      fi
      SourceTree="$2"
      shift 2
      ;;
    -requiredlibs)
      if [[ -n "${2:-}" ]]; then
        REQUIRED_LIBS="$2"
        shift 2
      else
        echo "错误: -requiredlibs 缺少参数" >&2
        exit 1
      fi
      ;;
    --) # 分隔符，后面是项目参数
      shift
      break
      ;;
    -*)
      echo "未知参数: $1" >&2
      echo "用法: $0 [-force] [-noclean] -installdir <dir> [-source-tree <dir> | -source-subdir <dir> [-cmake-adapter <file>]] [-requiredlibs \"lib1 lib2...\"] -- <Name> <ZipFileName> <SourceDir> <BuildDir> <CMakeArgs> [ParallelArg]" >&2
      exit 1
      ;;
    *)
      break  # 非选项参数开始
      ;;
  esac
done

# 检查必需的项目参数个数
if [[ $# -lt 5 || $# -gt 6 ]]; then
  echo "用法: $0 [-force] [-noclean] -installdir <dir> [-source-tree <dir> | -source-subdir <dir> [-cmake-adapter <file>]] [-requiredlibs \"lib1 lib2...\"] -- <Name> <ZipFileName> <SourceDir> <BuildDir> <CMakeArgs> [ParallelArg]" >&2
  exit 1
fi

if [[ -n "$SourceTree" && ( -n "$CMakeAdapter" || -n "$SourceSubDir" ) ]]; then
    echo "错误: -source-tree 不能与 -cmake-adapter 或 -source-subdir 同时使用" >&2
    exit 1
fi

# 读取项目参数
Name="$1"
ZipFileName="$2"
SourceDir="$3"
BuildDir="$4"
CMakeArgs="$5"
if [[ -z "$InstallDir" ]]; then
    echo "错误: 必须指定 -installdir 参数" >&2
    exit 1
fi
InstallMarker="${InstallDir%/}/installed/${Name}.installed"
ParallelArg="${6:-true}"

# 校验并行构建参数
case "$ParallelArg" in
    true|false)
        ;;
    *)
        echo "错误：并行构建参数非法（只允许空、true 或 false）: '$ParallelArg'" >&2
        exit 1
        ;;
esac

# 没有 -force 且安装标记存在时跳过构建。
if [[ "$FORCE" == false && -f "$InstallMarker" ]]; then
    echo "✅ 库已存在: $InstallMarker，跳过构建 (使用 -force 可强制重建)"
    exit 0
fi

rm -f -- "$InstallMarker"

if [[ "$FORCE" == true ]]; then
    echo "⚠️  启用 -force 模式，将重新构建项目 $Name"
fi

# === 调用 build-required.sh 安装依赖库 ===
if [[ -n "${REQUIRED_LIBS}" ]]; then
    echo "������ 正在安装依赖库: $REQUIRED_LIBS"
    
    # 将字符串转为数组
    read -ra LIB_ARRAY <<< "$REQUIRED_LIBS"
    
    # 调用依赖安装脚本
    chmod +x ./build-required.sh
    if ./build-required.sh -installdir "$InstallDir" "${LIB_ARRAY[@]}"; then
        echo "✅ 所有依赖库安装完成"
    else
        echo "❌ 依赖库安装失败"
        exit 1
    fi
else
    echo "⏭️ 未指定 -requiredlibs，跳过依赖库安装"
fi

# === 开始主项目构建 ===
ZipFilePath="${SourceDir}/${ZipFileName}"

echo "������ 开始构建项目: $Name"
echo "������ 压缩包路径: $ZipFilePath"
echo "������ 源码目录: $SourceDir"
echo "⚙️  构建目录: $BuildDir"

# === 解压源码 ===
if [[ -n "$SourceTree" ]]; then
    SourcePath="$SourceTree"
    echo "使用现有源码目录: $SourcePath"
else
    chmod +x ./extract-source.sh
    source_result=$(./extract-source.sh "$ZipFilePath" "$SourceDir" "$Name")
    SourcePath=$(echo "$source_result" | grep "^SOURCE_PATH=" | cut -d= -f2-)

    if [[ -z "$SourcePath" ]]; then
        echo "❌ 解压失败，无法获取 SOURCE_PATH" >&2
        exit 1
    fi
    echo "✅ 源码解压至: $SourcePath"
fi


# === 执行 CMake 构建 ===
if [[ -n "$CMakeAdapter" ]]; then
    SourceSubDir=".cmake-adapter"
    mkdir -p -- "$SourcePath/$SourceSubDir"
    cp -- "$CMakeAdapter" "$SourcePath/$SourceSubDir/CMakeLists.txt"
    for template in "${CMakeAdapter%/*}"/*.cmake.in; do
        if [[ -f "$template" ]]; then
            cp -- "$template" "$SourcePath/$SourceSubDir/"
        fi
    done
fi
chmod +x ./cmake-build.sh
./cmake-build.sh "$SourcePath${SourceSubDir:+/$SourceSubDir}" "$BuildDir" "$Generator" "$InstallDir" "$CMakeArgs" "$ParallelArg"

source ./install-marker.sh
write_install_marker "$InstallMarker" "$Name" "$Generator"

# === 清理临时文件 ===
if [[ "$NOClean" == false ]]; then
    echo "������ 正在清理临时目录..."
    if [[ -z "$SourceTree" ]]; then
        rm -rf "$SourcePath" && echo "������️ 已删除源码目录: $SourcePath"
    fi
    rm -rf "$BuildDir" && echo "������️ 已删除构建目录: $BuildDir"
else
    echo "������ 已启用 -noclean，保留源码和构建目录"
fi

echo "������ 项目 $Name 构建完成"