/* Copyright 2021 imper0502
 *
 * This program is free software: you can redistribute it and/or modify
 * it under the terms of the GNU General Public License as published by
 * the Free Software Foundation, either version 2 of the License, or
 * (at your option) any later version.
 *
 * This program is distributed in the hope that it will be useful,
 * but WITHOUT ANY WARRANTY; without even the implied warranty of
 * MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 * GNU General Public License for more details.
 *
 * You should have received a copy of the GNU General Public License
 * along with this program.  If not, see <http://www.gnu.org/licenses/>.
 */
#include QMK_KEYBOARD_H

#include "keymap.h"
#include "layout_4x6.h"

const uint16_t PROGMEM keymaps[][MATRIX_ROWS][MATRIX_COLS] = {
    [_BS] = LAYOUT_split_4x6_5_w(BS_4x6, KC_PSCR, TD_ALT , BS_THUMBS, TD_LBRC, KC_RBRC, XXXXXXX, XXXXXXX),
    [_QW] = LAYOUT_split_4x6_5_w(QW_4x6, _______, _______, QW_THUMBS, _______, _______, XXXXXXX, XXXXXXX),
    [_NP] = LAYOUT_split_4x6_5_w(NP_4x6, XXXXXXX, MS_BTN1, NP_THUMBS, KC_PDOT, XXXXXXX, XXXXXXX, XXXXXXX),
    [_MK] = LAYOUT_split_4x6_5_w(MK_4x6, XXXXXXX, XXXXXXX, MK_THUMBS, MS_BTN2, MS_WHLD, XXXXXXX, XXXXXXX),
    [_FN] = LAYOUT_split_4x6_5_w(FN_4x6, WC_F4  , KC_DOT , FN_THUMBS, KC_PGDN, WC_D   , XXXXXXX, XXXXXXX)
};
