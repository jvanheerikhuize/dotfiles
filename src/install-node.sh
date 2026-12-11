#!/usr/bin/env bash
# Install the official Node.js build of a major line into ~/.local/opt and link it into ~/.local/bin.
# Ubuntu's nodejs package is built without TypeScript type stripping, which `node --test *.test.ts`
# needs (lumen); the official build has it. ~/.local/bin comes first on PATH (.bashrc), so the apt
# package stays as a fallback for system services.
#
#   install-node.sh [major]   # default 22; reinstalls only when a newer release of that line exists
set -euo pipefail

major="${1:-22}"
case "$(uname -m)" in
  x86_64) arch=x64 ;;
  aarch64) arch=arm64 ;;
  *) echo "install-node: unsupported architecture $(uname -m)" >&2; exit 1 ;;
esac
base="https://nodejs.org/dist/latest-v${major}.x"
opt="$HOME/.local/opt"; bin="$HOME/.local/bin"
mkdir -p "$opt" "$bin"
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT

curl -fsSL "$base/SHASUMS256.txt" -o "$tmp/SHASUMS256.txt"
line=$(grep -E " node-v[0-9.]+-linux-${arch}\.tar\.xz$" "$tmp/SHASUMS256.txt")
file=${line##* }; dir=${file%.tar.xz}
if [ ! -x "$opt/$dir/bin/node" ]; then
  curl -fsSL "$base/$file" -o "$tmp/$file"
  (cd "$tmp" && printf '%s\n' "$line" | sha256sum -c --quiet -)
  tar -xJf "$tmp/$file" -C "$opt"
fi
ln -sfn "$opt/$dir" "$opt/node"
for b in node npm npx corepack; do ln -sfn "$opt/node/bin/$b" "$bin/$b"; done
# Retire legacy `n` binaries and re-point corepack shims (pnpm, yarn) into ~/.local/opt/node
rm -f "$bin/node.v20" "$bin/n"
"$bin/corepack" enable --install-directory "$bin" pnpm yarn
"$bin/node" -e 'if (!process.features.typescript) process.exit(1)'
echo "install-node: $("$bin/node" --version) with TypeScript support in $opt/$dir"
