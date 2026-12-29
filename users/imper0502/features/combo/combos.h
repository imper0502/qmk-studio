#pragma once

const uint16_t PROGMEM left_outside_up_row_combo[] = {KC_W, KC_F, COMBO_END};
const uint16_t PROGMEM left_inside_up_row_combo[] = {KC_F, KC_P, COMBO_END};
const uint16_t PROGMEM right_inside_up_row_combo[] = {KC_L, KC_U, COMBO_END};
const uint16_t PROGMEM right_outside_up_row_combo[] = {KC_U, KC_Y, COMBO_END};

const uint16_t PROGMEM left_outside_down_row_combo[] = {KC_X, KC_C, COMBO_END};
const uint16_t PROGMEM right_outside_down_row_combo[] = {KC_COMM, KC_DOT, COMBO_END};

const uint16_t PROGMEM left_outside_col_combo[] = {KC_F, KC_S, COMBO_END};
const uint16_t PROGMEM left_center_col_combo[] = {KC_P, KC_T, COMBO_END};
const uint16_t PROGMEM left_inside_col_combo[] = {KC_B, KC_G, COMBO_END};
const uint16_t PROGMEM right_inside_col_combo[] = {KC_J, KC_M, COMBO_END};
const uint16_t PROGMEM right_center_col_combo[] = {KC_L, KC_N, COMBO_END};
const uint16_t PROGMEM right_outside_col_combo[] = {KC_U, KC_E, COMBO_END};

#if IMPER0502_TD_THUMB
/* Hold V/D with left thumb Shift or K/H with right thumb Space to turn NumPad or Mouse on: the layer is off again when they are let go. */
const uint16_t PROGMEM left_thumb_numpad_combo[] = {KC_V, TD(SHIFT_DANCE), COMBO_END};
const uint16_t PROGMEM left_thumb_mouse_combo[] = {KC_D, TD(SHIFT_DANCE), COMBO_END};
const uint16_t PROGMEM right_thumb_numpad_combo[] = {KC_K, TD(SPACE_DANCE), COMBO_END};
const uint16_t PROGMEM right_thumb_mouse_combo[] = {KC_H, TD(SPACE_DANCE), COMBO_END};
#endif

enum combos {
  RC_LOU, RC_ROU,
  RC_LIU, RC_RIU,
  RC_LOD, RC_ROD,
  CC_LO, CC_LC, CC_LI,
  CC_RI, CC_RC, CC_RO,
#if IMPER0502_TD_THUMB
  TC_LNP, TC_LMK,
  TC_RNP, TC_RMK,
#endif
};

combo_t key_combos[] = {
  [RC_LOU] = COMBO(left_outside_up_row_combo, KC_ENT),   [RC_ROU] = COMBO(right_outside_up_row_combo, KC_BSPC),
  [RC_LIU] = COMBO(left_inside_up_row_combo, KC_LBRC),   [RC_RIU] = COMBO(right_inside_up_row_combo, KC_RBRC),
  [RC_LOD] = COMBO(left_outside_down_row_combo, KC_DEL), [RC_ROD] = COMBO(right_outside_down_row_combo, KC_INS),

  [CC_LO] = COMBO(left_outside_col_combo, KC_LCBR),
  [CC_LC] = COMBO(left_center_col_combo, KC_LPRN),
  [CC_LI] = COMBO(left_inside_col_combo, KC_BSLS),

  [CC_RI] = COMBO(right_inside_col_combo, KC_SLSH),
  [CC_RC] = COMBO(right_center_col_combo, KC_RPRN),
  [CC_RO] = COMBO(right_outside_col_combo, KC_RCBR),
#if IMPER0502_TD_THUMB
  [TC_LNP] = COMBO(left_thumb_numpad_combo, MO(_NP)),
  [TC_LMK] = COMBO(left_thumb_mouse_combo, MO(_MK)),
  [TC_RNP] = COMBO(right_thumb_numpad_combo, MO(_NP)),
  [TC_RMK] = COMBO(right_thumb_mouse_combo, MO(_MK)),
#endif
};
