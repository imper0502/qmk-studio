#!/bin/sh
# Turn a keymap that uses the users/imper0502/layout_4x6.h blocks into QMK keymap JSON.
#   draw/keymap2json.sh <layout> <keyboard> <out.json>      e.g. split_4x6_3 temperance build/k.json
# qmk c2json cannot follow our includes, so the blocks are expanded with cpp first. LAYOUT_<layout>
# is defined as itself so that it stays a call, and keymap.h is left out so that names such as
# TD_SFT or _______ stay names instead of becoming numbers.
set -e
layout=$1 keyboard=$2 out=$3
tmp=$(mktemp -d)
{
    echo '#include "layout_4x6.h"'
    sed -n '/const uint16_t PROGMEM keymaps/,$p' "layouts/$layout/imper0502/keymap.c"
} > "$tmp/keymap.c"
cpp -P -I users/imper0502 "-DLAYOUT_$layout(...)=LAYOUT_$layout(__VA_ARGS__)" "$tmp/keymap.c" > "$tmp/expanded.c"
qmk c2json --no-cpp -q -kb "$keyboard" -km imper0502 "$tmp/expanded.c" -o "$out"
rm -rf "$tmp"
