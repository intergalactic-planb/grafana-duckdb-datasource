#!/usr/bin/env bash
# Puts the DuckDB extensions quack and httpfs for linux_amd64 and linux_arm64
# into <dist>/duckdb_extensions, in the layout of a DuckDB extension directory.
# Then Init SQL can load them without network access and for each platform:
#
#   SET extension_directory='<plugin dir>/duckdb_extensions'; LOAD quack; LOAD httpfs;
#
# The version comes from duckdb-go in go.mod, so it is always the DuckDB of the plugin.
set -euo pipefail

dist=${1:-dist}
# duckdb-go v2.MMmmpp.x is DuckDB vM.m.p: v2.20001.0 is v2.0.1.
n=$(awk '$1 == "github.com/duckdb/duckdb-go/v2" { split($2, v, "."); print v[2] }' go.mod)
version="v$((n / 10000)).$((n / 100 % 100)).$((n % 100))"

for platform in linux_amd64 linux_arm64; do
  dir="$dist/duckdb_extensions/$version/$platform"
  mkdir -p "$dir"
  for extension in quack httpfs; do
    curl -fsSL "https://extensions.duckdb.org/$version/$platform/$extension.duckdb_extension.gz" \
      | gunzip > "$dir/$extension.duckdb_extension"
    echo "ok    $dir/$extension.duckdb_extension"
  done
done
