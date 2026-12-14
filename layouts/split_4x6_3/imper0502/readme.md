# imper0502's 54-key keymap

## Keymap

```
LAYOUT_split_4x6_3
┌───┬───┬───┬───┬───┬───┐             ┌───┬───┬───┬───┬───┬───┐
│s-t│ ! │ @ │ # │ ( │ ) │             │ ^ │ & │ * │ $ │ins│del│
├───┼───┼───┼───┼───┼───┤             ├───┼───┼───┼───┼───┼───┤
│tab│ q │ w │ f │ p │ b │             │ j │ l │ u │ y │- _│= +│
├───┼───┼───┼───┼───┼───┤             ├───┼───┼───┼───┼───┼───┤
│esc│ a │ r │ s │ t │ g │             │ m │ n │ e │ i │ o │' "│
├───┼───┼───┼───┼───┼───┤             ├───┼───┼───┼───┼───┼───┤
│` ~│ z │ x │ c │ d │ v │             │ k │ h │, <│. >│/ ?│\ |│
└───┴───┴───┴───┴───┴───┘             └───┴───┴───┴───┴───┴───┘
                ┌───┬───┬───┐     ┌───┬───┬───┐
                │alt│sft│bs │     │ent│spc│` ~│
                └───┴───┴───┘     └───┴───┴───┘
```

`esc` is a mod-tap (gui), `'` taps a quote and holds Win (`MT_QUOT`), the two keys at the top left are Shift+Tab (`SFT_TAB`) and `!`, `bs` on the thumb taps Backspace and holds Ctrl (a mod-tap: tap then hold repeats Backspace), `alt` on the thumb is the Alt tap dance (hold is Alt, one tap then hold is Ctrl+Shift), `` ` ~ `` at the bottom left taps a backtick and holds Ctrl+Alt (`MT_GRV`) and `\` at the bottom right taps a backslash and holds Ctrl+Alt (`MT_BSLS`), `` ` ~ `` on the thumb taps a backtick and holds Alt with the `_FN` layer (one tap then hold is Shift+Ctrl with the `_FN` layer). `TD_ASTB` (Alt+Shift+Tab) and `TD_ATAB` (Alt+Tab) are the two left keys of the bottom row of the `_FN` layer (`IMPER0502_TD_ALT_TABLE` and `IMPER0502_TD_ALT_SFT_TABLE` are 1). Shared code and the feature switches live in `users/imper0502`, see its readme.

## Compile

`pragmatic` and `temperance` list `split_4x6_4` before `split_4x6_3` in `community_layouts`, so they build the 56-key keymap. To build this one, put `split_4x6_3` first in a keyboard's `community_layouts`.

```sh
qmk compile -kb pragmatic -km imper0502
```

編譯後的 hex 位於 `/qmk_firmware`。
