# imper0502 userspace

共用程式碼,會被名稱為 `imper0502` 的 keymap 自動引入(見 `layouts/*/imper0502`)。

## Layout of this folder

| 路徑 | 內容 |
|---|---|
| `config.h` | 所有 `imper0502` keymap 共用的設定:`TAPPING_TERM`(256)、`IMPER0502_THUMB_TAPPING_TERM`(192)與 `TAPPING_TERM_PER_KEY`、retro tapping 與 neutralizer、one-shot 逾時、滑鼠鍵、LED。各 layout 的 `config.h` 只放功能開關與該 layout 自己的設定 |
| `imper0502.h` / `imper0502.c` | 層名稱、共用巨集(`MT_ESC`、`MT_BSPC`、`MT_BSLS`、`MT_QUOT`、`MT_PSCR`、`LT_BTN3`),以及 `get_retro_tapping`(對 `MT_BSPC`、`MT_BSLS`、`MT_QUOT` 與 `MT_PSCR` 關閉 retro tapping)、`matrix_scan_user`、`keyboard_post_init_user`、`process_record_user` |
| `layout_4x6.h` | split_4x6_3/4/5 共用的鍵位:每層的 4x6 主區(`<層>_4x6`)與內側六個拇指鍵(`<層>_THUMBS`),以及展開它們的 `LAYOUT_split_4x6_<n>_w`。三個 `keymap.c` 只補自己多出的外側與下排拇指鍵,改鍵位只要改這個檔 |
| `keymap.h` | 只給 `keymap.c` 引用:QMK 直接從 keymap 讀取的表(tap dance、key override、combo)與 keymap 用的巨集 |
| `features/<feature>/` | 一個資料夾對應一組有關聯的開關,內含程式碼與該組的 `switches.h`(預設值與相依檢查) |
| `features/switches.h` | 引入各資料夾的 `switches.h` |
| `features/tap_dance/` | tap dance 的共用部分:`tap_dance.h/.c`(狀態與 `current_dance()`)、`layer_dance.c`(空白鍵、Enter、Print Screen、Grave、引號與反斜線鍵共用的邏輯)、`tap_dance_actions.h`(QMK 讀取的 action 表)、`idle_timer.c`、`tapping_term.c` |
| `features/tap_dance/keys/` | 一個鍵一個檔,放該鍵的 finished/reset 實作:`control.c`、`alt.c`、`enter.c`、`space.c`、`shift.c`、`backspace.c`(六者共用 `IMPER0502_TD_THUMB`)、`print_screen.c`、`grave.c`、`quote.c`、`backslash.c`、`insert_plus.c`、`alt_table.c`、`alt_sft_table.c`。每個檔案由對應的 `IMPER0502_TD_*` 開關控制。其中 `enter.c`、`space.c`、`print_screen.c`、`grave.c`、`quote.c`、`backslash.c` 只定義各自的鍵碼與修飾鍵,邏輯共用 `layer_dance.c` |

## Feature switches

開關一律是 `1`(開)或 `0`(關)。預設值在各資料夾的 `switches.h`,要改就在 layout 的 `config.h` 用 `#define` 覆寫。程式裡一律用 `#if` 判斷,不要用 `#ifdef`,因為定義成 `0` 的開關仍然算「有定義」。

| 資料夾 | 開關 | 預設 | 控制 |
|---|---|---|---|
| `tap_dance/` | `IMPER0502_TD_THUMB` | 1 | `TD_CTL`、`TD_ALT`、`TD_ENT`、`TD_SPC`、`TD_SFT`、`TD_BSPC` |
| | `IMPER0502_TD_PRINT_SCREEN` | 1 | `TD_PSCR` |
| | `IMPER0502_TD_GRAVE` | 0 | `TD_GRV` |
| | `IMPER0502_TD_EDGE` | 0 | `TD_QUOT`、`TD_BSLS` |
| | `IMPER0502_TD_INSERT_PLUS` | 0 | `TD_INSP` |
| | `IMPER0502_TD_ALT_TABLE` | 0 | `TD_ATAB`（Alt+Tab,按住 Alt 連續切換視窗） |
| | `IMPER0502_TD_ALT_SFT_TABLE` | 0 | `TD_ASTB`（Alt+Shift+Tab,反向切換） |

下列 feature 沒有自訂開關,條件已經由 QMK 的旗標或硬體決定:

| 資料夾 | 條件 |
|---|---|
| `encoder/` | 鍵盤設定 `ENCODER_ENABLE`(`keyboard.json` 的 `encoder`) |
| `key_override/` | `KEY_OVERRIDE_ENABLE = yes` |
| `combo/` | `COMBO_ENABLE = yes`;`config.h` 定義 `COMBO_ONLY_FROM_LAYER 0`(`_BS`),combo 永遠用 Base 層的鍵碼比對,所以在每一層的同樣實體位置都會觸發;左邊 V/D 加左拇指 Shift(`TD_SFT`)、或右邊 K/H 加右拇指 Space(`TD_SPC`)按住會開 NumPad 或 Mouse 層(`MO()`),放開就關 |
| `led/` | 鍵盤定義了 `LED_PIN_ON_STATE`、`TXLED`、`RXLED` 才會編進去 |
| `tap_dance/idle_timer.c` | 跟著 `IMPER0502_TD_THUMB`、`IMPER0502_TD_PRINT_SCREEN`、`IMPER0502_TD_GRAVE` 或 `IMPER0502_TD_EDGE`:只有放開打字鍵(字母與標點,不含熱鍵、修飾鍵、方向鍵與編輯鍵)時才會重置 `is_idle_timeout`,停頓超過 `IMPER0502_IDLE_TIMEOUT`(預設 `TAPPING_TERM * 3 / 4`,即 192 ms)恢復為 true,供按住開 `_FN` 層的 tap dance 判斷;同時 `KC_ESC` 與單擊 `MT_ESC` 會清除修飾鍵 |

`tap_dance/` 的開關需要 `TAP_DANCE_ENABLE = yes`,`IMPER0502_TD_THUMB` 另外需要 `CAPS_WORD_ENABLE = yes`(`TD_SFT` 用 Caps Word),不符合時編譯會出現 `#error`。keymap 用到的 `TD_*` 所對應的開關必須是 1,否則會出現 `undeclared` 錯誤。

## Tapping term

`config.h` 先 `#undef` 鍵盤 `keyboard.json` 的預設值,統一將所有 `imper0502` keymap 的 `TAPPING_TERM` 設為 256 ms、`IMPER0502_THUMB_TAPPING_TERM` 設為 192 ms,並開啟 `TAPPING_TERM_PER_KEY`。`features/tap_dance/tapping_term.c` 依鍵分三組:拇指區 tap dance(`TD_CTL`、`TD_ALT`、`TD_ENT`、`TD_SPC`、`TD_SFT`、`TD_BSPC`、`TD_PSCR`、`TD_GRV`、`TD_QUOT`、`TD_BSLS`、`TD_INSP`)、`MT_BSPC` 與 `LT_BTN3` 用 `IMPER0502_THUMB_TAPPING_TERM`(192 ms),`TD_ATAB`、`TD_ASTB` 用 `TAPPING_TERM * 4`(1024 ms),其餘用 `TAPPING_TERM`(256 ms)。

## License

Copyright 2024 Joey Wu yoj845@gmail.com @imper0502

This program is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 2 of the License, or
(at your option) any later version.

This program is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with this program.  If not, see <http://www.gnu.org/licenses/>.
