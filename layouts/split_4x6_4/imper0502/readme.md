# imper0502's 56-key keymap

## Keymap

```
LAYOUT_split_4x6_4
┌───┬───┬───┬───┬───┬───┐             ┌───┬───┬───┬───┬───┬───┐
│ ` │ ! │ @ │ # │ ( │ ) │             │ ^ │ & │ * │ $ │ins│del│
├───┼───┼───┼───┼───┼───┤             ├───┼───┼───┼───┼───┼───┤
│tab│ q │ w │ f │ p │ b │             │ j │ l │ u │ y │- _│= +│
├───┼───┼───┼───┼───┼───┤             ├───┼───┼───┼───┼───┼───┤
│esc│ a │ r │ s │ t │ g │             │ m │ n │ e │ i │ o │' "│
├───┼───┼───┼───┼───┼───┤             ├───┼───┼───┼───┼───┼───┤
│c+a│ z │ x │ c │ d │ v │             │ k │ h │, <│. >│/ ?│caf│
└───┴───┴───┴───┴───┴───┘             └───┴───┴───┴───┴───┴───┘
                ┌───┬───┬───┐     ┌───┬───┬───┐
            ┌───┤alt│sft│bs │     │ent│spc│\ |├───┐
            │prt├───┴───┴───┘     └───┴───┴───┤   │
            └───┘                             └───┘
```

`esc` is a mod-tap (gui), `'` taps a quote and holds Win with the `_FN` layer, the two keys at the top left are `` ` `` and `!`, `bs` on the thumb taps Backspace and holds Ctrl (a mod-tap: tap then hold repeats Backspace), `alt` on the thumb is the Alt tap dance (hold is Alt, one tap then hold is Ctrl+Shift), `c+a` at the bottom left holds Ctrl+Alt (`LCA_MOD`) and `caf` at the bottom right holds Ctrl+Alt with the `_FN` layer (`LM_CAFN`), `\` on the thumb taps a backslash and holds Alt with the `_FN` layer (one tap then hold is Shift+Ctrl with the `_FN` layer); `prt` on the outer left thumb is Print Screen and the outer right thumb key is unassigned. `TD_ASTB` and `TD_ATAB` are also the two left keys of the bottom row of the `_FN` layer. Shared code and the feature switches live in `users/imper0502`, see its readme.

## Compile

```sh
qmk compile -kb pragmatic -km imper0502
qmk compile -kb temperance -km imper0502
```

編譯後的 hex 位於 `/qmk_firmware`。
