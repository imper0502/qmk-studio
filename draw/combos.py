"""Add the two-key combos of users/imper0502/features/combo/combos.h to a parsed keymap YAML.

    python3 draw/combos.py <keymap.json> <keymap.yaml>

combos.h names its keys with keycodes (KC_D, TD(SHIFT_DANCE), ...); the keymap JSON names them as the
keymap does (KC_D, TD_SFT, ...). The aliases of users/imper0502/keymap.h link the two, and the position
of a combo is where its keys sit on the Base layer. Only two-key combos are drawn, on the Base layer.
"""

import json
import re
import sys

import yaml

# Short legends (at most 4 characters) and colours of the combo outputs.
LEGENDS = {
    "KC_ENT": ("Ent", "sys"),
    "KC_BSPC": ("Bksp", "sys"),
    "KC_DEL": ("Del", "sys"),
    "KC_INS": ("Ins", "sys"),
    "KC_LCBR": ("{", "sym"),
    "KC_RCBR": ("}", "sym"),
    "KC_LBRC": ("[", "sym"),
    "KC_RBRC": ("]", "sym"),
    "KC_LPRN": ("(", "sym"),
    "KC_RPRN": (")", "sym"),
    "KC_BSLS": ("\\", "sym"),
    "KC_SLSH": ("/", "sym"),
    "MO(_NP)": ("NP", "layer"),
    "MO(_MK)": ("MK", "layer"),
}


def norm(s):
    return re.sub(r"\s+", " ", s.strip())


def aliases():
    """keymap.h: NAME -> what it stands for, e.g. TD_SFT -> TD(SHIFT_DANCE)."""
    out = {}
    for line in open("users/imper0502/keymap.h"):
        m = re.match(r"\s*#define\s+(\w+)\s+(.+?)\s*(/\*.*)?$", line)
        if m:
            out[m.group(1)] = norm(m.group(2))
    return out


def combos():
    """combos.h: the keys and the output of every registered combo."""
    text = open("users/imper0502/features/combo/combos.h").read()
    keys = {
        name: [norm(k) for k in re.split(r",(?![^()]*\))", body) if norm(k) != "COMBO_END"]
        for name, body in re.findall(r"const uint16_t PROGMEM (\w+)\[\]\s*=\s*\{(.*?)\};", text)
    }
    return [(keys[name], norm(out)) for name, out in re.findall(r"COMBO\((\w+),\s*((?:[^()]|\([^()]*\))+)\)", text)]


def main(json_path, yaml_path):
    base = json.load(open(json_path))["layers"][0]
    alias = aliases()
    position = {}
    for i, code in enumerate(base):
        for name in (code, alias.get(code)):
            if name:
                position.setdefault(name, i)

    drawn = []
    for keys, out in combos():
        if len(keys) != 2:
            continue
        if not all(k in position for k in keys):
            sys.exit(f"combo {keys} -> {out}: a key is not on the Base layer")
        if out not in LEGENDS:
            sys.exit(f"combo {keys} -> {out}: add a legend for {out} to LEGENDS in draw/combos.py")
        legend, kind = LEGENDS[out]
        drawn.append({"p": [position[k] for k in keys], "k": {"t": legend, "type": kind}, "l": ["Base"]})

    keymap = yaml.safe_load(open(yaml_path))
    keymap["combos"] = drawn
    yaml.safe_dump(keymap, open(yaml_path, "w"), allow_unicode=True, sort_keys=False, width=200)


if __name__ == "__main__":
    main(*sys.argv[1:])
