#!/usr/bin/env bash
# 校验未签名 IPA 的 bundle 元数据，避免再次发布「自签时装不上」的包。
#
# 背景：ios-v2.0.0 的 Info.plist 漏了 CFBundleExecutable，zsign 类签名器报
# "Can't Get BundleID, BundleVersion, or BundleExecute in Info.plist!"，
# 即使签名器勉强继续，iOS 安装时也会报 MissingBundleExecutable。
#
# 用法：scripts/validate-ipa.sh path/to/app.ipa

set -euo pipefail

IPA="${1:-}"
if [ -z "$IPA" ] || [ ! -f "$IPA" ]; then
    echo "用法: $0 <xxx.ipa>" >&2
    exit 2
fi

tmp="$(mktemp -d)"
trap 'rm -rf "$tmp"' EXIT
unzip -q "$IPA" -d "$tmp"

app="$(find "$tmp/Payload" -maxdepth 1 -type d -name '*.app' | head -1)"
if [ -z "$app" ]; then
    echo "::error::IPA 里没有 Payload/*.app，不是有效 iOS 包"
    exit 1
fi

failed=0
check_bundle() {
    local bundle="$1"
    local plist="$bundle/Info.plist"
    local key value exe

    if [ ! -f "$plist" ]; then
        echo "::error::缺少 Info.plist: $bundle"
        failed=1
        return
    fi

    for key in CFBundleIdentifier CFBundleExecutable CFBundleVersion; do
        value="$(plutil -extract "$key" raw -o - "$plist" 2>/dev/null)" || value=""
        if [ -z "$value" ] || [[ "$value" == '$('* ]]; then
            echo "::error::$(basename "$bundle") 的 Info.plist 缺少或未展开 $key"
            failed=1
        fi
    done

    exe="$(plutil -extract CFBundleExecutable raw -o - "$plist" 2>/dev/null)" || exe=""
    if [ -n "$exe" ] && [ ! -f "$bundle/$exe" ]; then
        echo "::error::$(basename "$bundle") 里找不到可执行文件 $exe"
        failed=1
    fi
}

check_bundle "$app"
while IFS= read -r -d '' bundle; do
    check_bundle "$bundle"
done < <(find "$app" -type d \( -name '*.appex' -o -name '*.framework' \) -print0)

if [ "$failed" -ne 0 ]; then
    echo "IPA 元数据校验失败：$(basename "$IPA")"
    exit 1
fi

echo "IPA 元数据校验通过：$(basename "$IPA")"
