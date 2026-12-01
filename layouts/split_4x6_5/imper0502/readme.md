# imper0502's 58-key keymap

## Keymap

```
LAYOUT_split_4x6_5
┌───┬───┬───┬───┬───┬───┐             ┌───┬───┬───┬───┬───┬───┐
│ ` │ ! │ @ │ # │ ( │ ) │             │ ^ │ & │ * │ $ │ins│del│
├───┼───┼───┼───┼───┼───┤             ├───┼───┼───┼───┼───┼───┤
│tab│ q │ w │ f │ p │ b │             │ j │ l │ u │ y │- _│= +│
├───┼───┼───┼───┼───┼───┤             ├───┼───┼───┼───┼───┼───┤
│esc│ a │ r │ s │ t │ g │             │ m │ n │ e │ i │ o │' "│
├───┼───┼───┼───┼───┼───┤             ├───┼───┼───┼───┼───┼───┤
│c+a│ z │ x │ c │ d │ v │             │ k │ h │, <│. >│/ ?│caf│
└───┴───┴───┴───┴───┴───┘             └───┴───┴───┴───┴───┴───┘
            ┌───┬───┬───┬───┐     ┌───┬───┬───┬───┐
            │prt│alt│sft│bs │     │ent│spc│\ |│   │
            └───┴───┴───┴───┘     └───┴───┴───┴───┘
                          ┌───┐ ┌───┐
                          │   │ │   │
                          └───┘ └───┘
```

The inner thumb keys are Alt, Shift, Bksp/Ctrl, Enter, Space and `\`; the outer left thumb key (`prt`) is Print Screen, the other outer and the lower thumb keys are unassigned. The Alt+Tab keys (`TD_ASTB`, `TD_ATAB`) are on the `_FN` layer only.

`esc` is a mod-tap (gui), `'` taps a quote and holds Win with the `_FN` layer, `\` taps a backslash and holds Alt with the `_FN` layer (one tap then hold is Shift+Ctrl with the `_FN` layer), the two keys at the top left are `` ` `` and `!`, `bs` on the thumb taps Backspace and holds Ctrl (a mod-tap: tap then hold repeats Backspace), `alt` on the thumb is the Alt tap dance (hold is Alt, one tap then hold is Ctrl+Shift), `c+a` at the bottom left holds Ctrl+Alt (`LCA_MOD`) and `caf` at the bottom right holds Ctrl+Alt with the `_FN` layer (`LM_CAFN`). `TD_ASTB` and `TD_ATAB` are the two left keys of the bottom row of the `_FN` layer (`IMPER0502_TD_ALT_TABLE` and `IMPER0502_TD_ALT_SFT_TABLE` are 1). Shared code and the feature switches live in `users/imper0502`, see its readme.

`temperance` lists `split_4x6_5` first among its community layouts, so `-km imper0502` builds this keymap there.

## Compile

```sh
qmk compile -kb temperance -km imper0502
```

編譯後的 hex 位於 `/qmk_firmware`。
