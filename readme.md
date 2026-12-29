# qmk-studio

這個 repo 是 [QMK External Userspace](https://docs.qmk.fm/newbs_external_userspace)，qmk_firmware 本體放在 Docker named volume `qmk_firmware_dir`，透過環境變數 `QMK_USERSPACE`（image 預設為 `/qmk_userspace`）疊加本 repo 的內容。

```
qmk.json                         # build targets
keyboards/<keyboard>/            # 自訂鍵盤，各為獨立 repo 的 submodule（用符號連結放進 qmk_firmware/keyboards）
layouts/<layout>/<keymap>/       # 依 layout 共用的 keymap（layout 用符號連結放進 qmk_firmware/layouts/default/<layout>）
users/<keymap>/                  # 同名 keymap 自動引入的 userspace
tests/<keymap>/                  # QMK 單元測試
draw/                            # 由 keymap 產生的圖（make draw）
```

## Keymaps

| layout | keymap | 說明 |
|---|---|---|
| `split_4x6_5` | `default`、`via`、`imper0502` | 58 鍵,temperance 使用:QWERTY、VIA 與 imper0502 keymap |
| `split_4x6_4` | `default`、`imper0502` | 56 鍵,pragmatic 使用 |
| `split_4x6_3` | `imper0502` | 54 鍵 |
| `split_4x6_2x3` | `imper0502` | 60 鍵,目前沒有鍵盤使用 |
| `split_6x6` | `default`、`imper0502`、`transposed`、`handdown`、`numpad` | pragmatic_classical 的 keymap |

`imper0502` keymap 共用 `users/imper0502`,功能開關的說明見 [users/imper0502/readme.md](users/imper0502/readme.md)。`split_4x6_3`、`_4`、`_5` 的鍵位只寫在 `users/imper0502/layout_4x6.h` 一處,三個 `keymap.c` 只補各自多出的拇指鍵。

鍵盤的實際形狀(座標、旋轉、鍵的大小)只寫在 `keyboards/<keyboard>/keyboard.json`,`layouts/` 底下沒有 `info.json`。

## Clone
鍵盤是 git submodule：

```sh
git clone --recurse-submodules https://github.com/imper0502/qmk-studio.git
# 已 clone 的話
git submodule update --init
```

| submodule | repo |
|---|---|
| `keyboards/pragmatic` | [qmk-kb-pragmatic](https://github.com/imper0502/qmk-kb-pragmatic) |
| `keyboards/pragmatic_classical` | [qmk-kb-pragmatic-classical](https://github.com/imper0502/qmk-kb-pragmatic-classical) |
| `keyboards/temperance` | [qmk-kb-temperance](https://github.com/imper0502/qmk-kb-temperance) |

## Dev Container (VS Code)
需要 Docker 與 VS Code 的 Dev Containers 擴充套件。

1. 用 VS Code 開啟此資料夾，執行 `Dev Containers: Reopen in Container`。
2. 第一次會自動把 qmk_firmware clone 到 named volume `qmk_firmware_dir`，並初始化鍵盤 submodule。repo 掛在這個 image 預設的 `/qmk_userspace`，所以不用設定 `user.overlay_dir`；每次啟動時 `make link` 會把 `keyboards/*`、`layouts/*` 與 `users/imper0502` 用符號連結放進 qmk_firmware。
3. 在容器內的 terminal 編譯與測試：

```sh
make temperance:imper0502      # 或 make pragmatic:imper0502；hex 會輸出到 repo 根目錄
make test                      # 只跑 tests/imper0502 的 QMK 單元測試
qmk userspace-compile          # 編譯 qmk.json 內所有 build targets
make draw                      # 由 keymap 重新產生 draw/ 的圖
```

注意：需用本機資料夾開啟（不支援 "Clone Repository in Container Volume"）。

`Makefile` 是 QMK userspace 範本那份（把所有目標轉給 qmk_firmware 的 make），加上 `make link`；`make test` 只跑自己的測試，不是 QMK 全部的測試。

## Drawings
`make draw` 由 keymap 產生 temperance 3、4、5 拇指版的圖(`draw/temperance_split_4x6_<n>_imper0502.svg`,Base 與 Fn 層):

1. `draw/keymap2json.sh` 用 `cpp` 展開 `layout_4x6.h`,再用 `qmk c2json` 轉成 QMK keymap JSON。
2. keymap-drawer 依 `draw/config.yaml` 的 `qmk_keycode_map` 把鍵碼換成標籤與顏色。新增或換掉鍵碼時,要在這裡補上它的標籤。
3. `draw/combos.py` 從 `users/imper0502/features/combo/combos.h` 加入兩鍵的 combo。
4. 依 `keyboards/temperance/keyboard.json` 的座標畫出 SVG。

改了 keymap 就執行 `make draw` 並一起 commit 圖;CI 會檢查圖是否和 keymap 一致。

## CI
`.github/workflows/ci.yml` 在同一個 `qmkfm/qmk_cli` image 裡 clone qmk_firmware,然後依序執行 `make link`、`make test`、`qmk userspace-compile` 與 `make draw`(圖有差異就失敗),最後把 hex 存成 artifact。

## Tests
`tests/imper0502/` 是 [QMK 單元測試](https://docs.qmk.fm/unit_testing)(googletest),測 tap dance、逃脫機制與 retro tapping 的核心邏輯,不測鍵位:

- `current_dance()` 依 tap 次數、按住與被打斷回傳的狀態。
- 每個 tap dance 狀態機(Control、Alt、Backspace、Layer dance、Insert plus、Alt+Tab、Alt+Shift+Tab)在每種 tap 次數、點按或按住之後,都不會留下卡住的按鍵或修飾鍵。
- 左 Alt 鍵:按住是 Alt,點一下再按住是 Shift+Ctrl。
- 左 Control 鍵每種手勢送出什麼:點一、二、三下各送一、二、三次 Ctrl;按住維持 Ctrl;點一下再按住送 Alt+Shift;點兩下再按住維持 Ctrl。
- Layer dance(`layer_dance.c`,供空白鍵、Enter、Print Screen、Grave、引號與反斜線鍵共用)每種手勢:點 n 下送 n 個;按住開 `_FN` 層(並依該鍵設定按住修飾鍵,無設定則只開層);點一下再按住改送第二組修飾鍵加 `_FN` 層;點兩下以上再按住會重複送出;單擊被其他鍵打斷時,停頓後是層、打字中是該鍵本身。
- Idle 偵測(`idle_timer.c`):只有放開打字鍵(含單擊標點 mod-tap)會重置 `is_idle_timeout`,方向鍵、編輯鍵、按住 mod-tap 與熱鍵(如 `Ctrl+C`)不阻擋開 `_FN` 層,且停頓超過 `IMPER0502_IDLE_TIMEOUT`(`0.75 * TAPPING_TERM`)即恢復可開層。
- Shift 鍵(取代 `OSM`,沒有鎖定):點一下只讓下一個鍵加 Shift;點兩下以上開啟 Caps Word,Caps Word 開著時點任何下數都是關閉它;按住是 Shift,按住時按其他鍵,那個鍵也有 Shift;點一下以上再按住是 Ctrl+Alt。
- `MT_ESC` 逃脫機制:單擊時清除殘留修飾鍵,按住當 Win 鍵使用時不清除其他按住中的修飾鍵。
- `MT_BSPC`、`MT_BSLS`、`MT_QUOT` 與 `MT_PSCR` 關閉 retro tapping:按住維持對應修飾鍵,超過 tapping term 放開不送出單擊鍵碼;`MT_ESC` 保留 retro tapping。

QMK 只在 `qmk_firmware/tests/` 底下找測試,所以 devcontainer 會把 `tests/imper0502` 掛進去(要真實資料夾,符號連結找不到),`users/imper0502` 則由 `make link` 連進去,在容器內執行 `make test:imper0502`。

## License
本專案以 GPL-2.0-or-later 授權(全文見 `LICENSE`),各原始碼檔案以檔頭標示為準。`keyboards/pragmatic*` 衍生自 James Sa 的 [Pragmatic](https://github.com/jamessa/Pragmatic) 作品。
