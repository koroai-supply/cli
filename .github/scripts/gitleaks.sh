#!/usr/bin/env bash
# 公式CLIを固定版・固定チェックサムで取得する。追加のSecretsやライセンスは不要。
set -euo pipefail

version=8.30.1
checksum=551f6fc83ea457d62a0d98237cbad105af8d557003051f41f3e7ca7b3f2470eb
archive="gitleaks_${version}_linux_x64.tar.gz"
# 上の固定版のlinux_x64 asset。代替経路でも同じSHA-256を必ず検査する。
asset_id=378332058
workdir=$(mktemp -d)
trap 'rm -rf "$workdir"' EXIT

if ! curl --fail --silent --show-error --location --retry 3 --connect-timeout 15 --max-time 120 \
  "https://github.com/gitleaks/gitleaks/releases/download/v${version}/${archive}" \
  --output "$workdir/$archive"; then
  echo '通常の配布URLから取得できないため、公式GitHub APIから同じファイルを取得します。' >&2
  curl --fail --silent --show-error --location --retry 3 --connect-timeout 15 --max-time 120 \
    --header 'Accept: application/octet-stream' \
    "https://api.github.com/repos/gitleaks/gitleaks/releases/assets/${asset_id}" \
    --output "$workdir/$archive"
fi
printf '%s  %s\n' "$checksum" "$workdir/$archive" | sha256sum --check --status
tar -xzf "$workdir/$archive" -C "$workdir" gitleaks

# HEADから到達する全履歴を検査する。秘密値はログへ出さない。
"$workdir/gitleaks" git --redact=100 --no-banner --log-opts=HEAD .
