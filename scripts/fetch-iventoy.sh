#!/bin/bash
set -euo pipefail

# 下载 iVentoy 1.0.52 Linux x86_64 免费版（不随仓库分发，遵循其 EULA：仅限非商业个人使用）
VERSION="1.0.52"
URL="https://github.com/ventoy/PXE/releases/download/v${VERSION}/iventoy-${VERSION}-linux-x86_64-free.tar.gz"
SHA256="871c32c51c7bd885cd43b73f3649a878d143d93766f5e7debb2f237c3609c03b"

ROOT="$(cd "$(dirname "$0")/.." && pwd)"
DEST="${ROOT}/app/iventoy"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT

echo "Downloading iVentoy ${VERSION}..."
curl -fL "$URL" -o "$TMP/iventoy.tar.gz"

echo "Verifying sha256..."
if command -v sha256sum >/dev/null 2>&1; then
  echo "${SHA256}  ${TMP}/iventoy.tar.gz" | sha256sum -c -
elif command -v shasum >/dev/null 2>&1; then
  echo "${SHA256}  ${TMP}/iventoy.tar.gz" | shasum -a 256 -c -
fi

tar -xzf "$TMP/iventoy.tar.gz" -C "$TMP"
rm -rf "$DEST"
mkdir -p "$DEST"
cp -a "$TMP/iventoy/." "$DEST/"
rm -rf "$DEST/iso" "$DEST/log" "$DEST/repo"
find "$DEST" -name '.DS_Store' -delete

echo "iVentoy ${VERSION} is ready at ${DEST}"
