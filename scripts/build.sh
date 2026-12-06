#!/bin/bash
# 将 AppleScript 源码编译为可双击的 macOS 启动器，并生成下载压缩包及 SHA-256 校验文件。
set -euo pipefail

# 所有构建路径都以仓库根目录为起点，便于从任意工作目录执行脚本。
project_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
release_version="1.0.0"
release_dir="$project_dir/dist"
app_path="$release_dir/反重力代理启动器.app"
archive_name="Antigravity-Proxy-Launcher-macOS-v${release_version}.zip"

if [ "$(uname -s)" != "Darwin" ]; then
    printf '%s\n' '此构建脚本需要 macOS 自带的 AppleScript 编译和应用签名工具。' >&2
    exit 1
fi

mkdir -p "$release_dir"
/usr/bin/osacompile -o "$app_path" "$project_dir/src/antigravity-proxy-launcher.applescript"

# 发布版本和应用标识写入应用包元信息，供 Finder 和系统识别该启动器。
info_path="$app_path/Contents/Info.plist"
/usr/bin/plutil -replace CFBundleIdentifier -string io.github.1stcoderXiaoLin.antigravity-proxy-launcher "$info_path"
/usr/bin/plutil -replace CFBundleShortVersionString -string "$release_version" "$info_path"
/usr/bin/plutil -replace CFBundleVersion -string "$release_version" "$info_path"
/usr/bin/plutil -lint "$info_path"

# 临时签名用于核对应用包内容的完整性，不代表 Apple Developer ID 签名或公证。
/usr/bin/codesign --force --sign - "$app_path"
/usr/bin/codesign --verify --strict --verbose=2 "$app_path"

# 压缩包保留整个 .app 目录和 macOS 文件信息；校验清单只包含压缩包本身。
/usr/bin/ditto -c -k --sequesterRsrc --keepParent "$app_path" "$release_dir/$archive_name"
(
    cd "$release_dir"
    /usr/bin/shasum -a 256 "$archive_name" > SHA256SUMS.txt
)
printf '构建完成：%s\n' "$release_dir/$archive_name"
