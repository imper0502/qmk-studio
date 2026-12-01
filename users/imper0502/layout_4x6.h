#pragma once

/* The imper0502 keymap of the split 4x6 boards: temperance with 3, 4 or 5 thumb keys a side.
 *
 * Every layer is a 4x6 block of 48 keys (<NAME>_4x6) and the six inner thumb keys (<NAME>_THUMBS),
 * shared by layouts/split_4x6_3, _4 and _5. Each keymap.c only adds the thumb keys its board has
 * on top of those: the outer ones (split_4x6_4, _5) and the lower ones (split_4x6_5).
 * split_4x6_2x3 has a keymap of its own and does not use this file. */

/* LAYOUT_* are macros too: the _w forms expand the blocks below into their arguments first. */
#define LAYOUT_split_4x6_3_w(...) LAYOUT_split_4x6_3(__VA_ARGS__)
#define LAYOUT_split_4x6_4_w(...) LAYOUT_split_4x6_4(__VA_ARGS__)
#define LAYOUT_split_4x6_5_w(...) LAYOUT_split_4x6_5(__VA_ARGS__)

#define BS_4x6 \
    KC_GRV , KC_EXLM, KC_AT  , KC_HASH, KC_LPRN, KC_RPRN,                   KC_CIRC, KC_AMPR, KC_ASTR, KC_DLR , KC_INS , KC_DEL , \
    KC_TAB , KC_Q   , KC_W   , KC_F   , KC_P   , KC_B   ,                   KC_J   , KC_L   , KC_U   , KC_Y   , KC_MINS, KC_EQL , \
    MT_ESC , KC_A   , KC_R   , KC_S   , KC_T   , KC_G   ,                   KC_M   , KC_N   , KC_E   , KC_I   , KC_O   , TD_QUOT, \
    LCA_MOD, KC_Z   , KC_X   , KC_C   , KC_D   , KC_V   ,                   KC_K   , KC_H   , KC_COMM, KC_DOT , KC_SLSH, LM_CAFN
#define BS_THUMBS TD_ALT , TD_SFT , MT_BSPC, TD_ENT , TD_SPC , TD_BSLS

#define QW_4x6 \
    KC_GRV , KC_1   , KC_2   , KC_3   , KC_4   , KC_5   ,                   KC_6   , KC_7   , KC_8   , KC_9   , KC_0   , KC_EQL , \
    KC_TAB , KC_Q   , KC_W   , KC_E   , KC_R   , KC_T   ,                   KC_Y   , KC_U   , KC_I   , KC_O   , KC_P   , KC_MINS, \
    MT_ESC , KC_A   , KC_S   , KC_D   , KC_F   , KC_G   ,                   KC_H   , KC_J   , KC_K   , KC_L   , KC_SCLN, KC_QUOT, \
    KC_LSFT, KC_Z   , KC_X   , KC_C   , KC_V   , KC_B   ,                   KC_N   , KC_M   , KC_COMM, KC_DOT , KC_SLSH, KC_RSFT
#define QW_THUMBS _______, _______, _______, _______, _______, _______

#define NP_4x6 \
    XXXXXXX, XXXXXXX, XXXXXXX, XXXXXXX, XXXXXXX, XXXXXXX,                   XXXXXXX, XXXXXXX, XXXXXXX, XXXXXXX, XXXXXXX, XXXXXXX, \
    KC_TAB , MS_WHLU, MS_WHLL, MS_UP  , MS_WHLR, MS_BTN4,                   KC_PSLS, KC_P7  , KC_P8  , KC_P9  , KC_PMNS, KC_BSPC, \
    KC_ESC , MS_WHLD, MS_LEFT, MS_DOWN, MS_RGHT, MS_BTN5,                   KC_PAST, KC_P4  , KC_P5  , KC_P6  , KC_PPLS, KC_PENT, \
    TO(_BS), KC_LALT, KC_LCTL, KC_LSFT, XXXXXXX, XXXXXXX,                   KC_NUM , KC_P1  , KC_P2  , KC_P3  , KC_EQL , KC_RSFT
#define NP_THUMBS MS_BTN1, MS_BTN3, MS_BTN2, KC_PENT, KC_P0  , KC_PDOT

#define MK_4x6 \
    XXXXXXX, XXXXXXX, XXXXXXX, XXXXXXX, XXXXXXX, XXXXXXX,                   XXXXXXX, XXXXXXX, XXXXXXX, XXXXXXX, XXXXXXX, XXXXXXX, \
    KC_TAB , TG(_QW), CG_TOGG, XXXXXXX, XXXXXXX, XXXXXXX,                   XXXXXXX, MS_BTN4, MS_UP  , MS_BTN5, MS_WHLU, XXXXXXX, \
    KC_ESC , KC_LGUI, KC_LALT, KC_LSFT, KC_LCTL, XXXXXXX,                   XXXXXXX, MS_LEFT, MS_DOWN, MS_RGHT, MS_WHLD, XXXXXXX, \
    XXXXXXX, XXXXXXX, XXXXXXX, XXXXXXX, XXXXXXX, XXXXXXX,                   XXXXXXX, XXXXXXX, MS_WHLL, MS_WHLR, XXXXXXX, XXXXXXX
#define MK_THUMBS XXXXXXX, XXXXXXX, XXXXXXX, MS_BTN1, LT_BTN3, MS_BTN2

#define FN_4x6 \
    KC_F1  , KC_F2  , KC_F3  , KC_F4  , KC_F5  , KC_F6  ,                   KC_F7  , KC_F8  , KC_F9  , KC_F10 , KC_F11 , KC_F12 , \
    WC_D   , WC_F4  , KC_7   , KC_8   , KC_9   , KC_0   ,                   KC_BSPC, KC_HOME, KC_UP  , KC_END , KC_LCBR, KC_RCBR, \
    WC_LEFT, WC_RGHT, KC_4   , KC_5   , KC_6   , CW_TOGG,                   KC_ENT , KC_LEFT, KC_DOWN, KC_RGHT, KC_LBRC, KC_RBRC, \
    TD_ASTB, TD_ATAB, KC_1   , KC_2   , KC_3   , KC_LSFT,                   KC_RSFT, KC_PGUP, KC_SCLN, KC_COLN, KC_PERC, XXXXXXX
#define FN_THUMBS KC_DOT , KC_0   , _______, KC_ENT , XXXXXXX, KC_PGDN
