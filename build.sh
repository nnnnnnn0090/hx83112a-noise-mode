#!/bin/sh
# module/ の中身を Magisk でインストールできる zip にまとめる。出力: dist/<id>-<version>.zip
set -eu
cd "$(dirname "$0")"
id=$(sed -n 's/^id=//p' module/module.prop)
ver=$(sed -n 's/^version=//p' module/module.prop)
mkdir -p dist
out="dist/$id-$ver.zip"
rm -f "$out"
(cd module && zip -qr -X "../$out" . -x '.*')
echo "$out"
