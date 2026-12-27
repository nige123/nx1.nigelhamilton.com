#!/usr/bin/env bash
# Copyright Nige Ltd. Author: Nigel Hamilton.
# Build a standalone nx1 with Raku++ (rakupp): one native file that needs
# neither Rakudo nor zef. nx1 has no dependencies, so there is nothing to
# install first.
#
# Usage: rakupp/build.sh [output]      (default: build/nx1)
#
# Raku++ does not cross-compile: build on each operating system you ship for.
set -euo pipefail

repo_root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
out="${1:-$repo_root/build/nx1}"

command -v rakupp >/dev/null || { echo "rakupp not found on PATH: https://github.com/ash/rakupp" >&2; exit 1; }
echo "using $(rakupp --version | head -1)"

# Link the C++ runtime in, so the file needs only what every system has:
# libc and libm on Linux; one file for both kinds of Mac, back to macOS 11.
case "$(uname -s)" in
    Linux)  export CXX="${CXX:-c++ -static-libstdc++ -static-libgcc}" ;;
    Darwin) export CXX="${CXX:-c++ -arch arm64 -arch x86_64 -mmacosx-version-min=11.0}" ;;
esac

# --aot parses nx1 and its modules now and embeds them; --standalone leaves
# nothing to find on disk when it runs.
mkdir -p "$(dirname "$out")"
rakupp -I "$repo_root/lib" --aot --standalone "$repo_root/bin/nx1" -o "$out"
"$out" version
