#!/usr/bin/env bash
# Adaptation macOS Apple Silicon de infra/install-seaweedfs.sh (même version 4.58)
set -euo pipefail
case "$(uname -s)-$(uname -m)" in
  Darwin-arm64) archive=darwin_arm64.tar.gz; digest=c44964831d3d962f863df74554afa3c9708cf46a71863e834f0cbfd102efb46c ;;
  *) echo "Script prévu pour macOS Apple Silicon ; sous Linux utiliser infra/install-seaweedfs.sh" >&2; exit 1 ;;
esac
mkdir -p .runtime/seaweedfs
cd .runtime/seaweedfs
if [[ ! -f $archive ]]; then
  curl -fSsL "https://github.com/seaweedfs/seaweedfs/releases/download/4.58/$archive" -o "$archive.part"
  mv "$archive.part" "$archive"
fi
printf '%s  %s\n' "$digest" "$archive" | shasum -a 256 -c -
tar -xzf "$archive" weed
./weed version
