#pragma once

const key_override_t at_override   = ko_make_basic(MOD_MASK_SHIFT, KC_AT         , KC_AUDIO_MUTE);
const key_override_t hash_override = ko_make_basic(MOD_MASK_SHIFT, KC_HASH       , KC_AUDIO_VOL_DOWN);
const key_override_t lprn_override = ko_make_basic(MOD_MASK_SHIFT, KC_LEFT_PAREN , KC_AUDIO_VOL_UP);
const key_override_t rprn_override = ko_make_basic(MOD_MASK_SHIFT, KC_RIGHT_PAREN, SWIN(KC_S));

const key_override_t circ_override = ko_make_basic(MOD_MASK_SHIFT, KC_CIRCUMFLEX , KC_CALCULATOR);
const key_override_t ampr_override = ko_make_basic(MOD_MASK_SHIFT, KC_AMPERSAND  , KC_MEDIA_PREV_TRACK);
const key_override_t astr_override = ko_make_basic(MOD_MASK_SHIFT, KC_ASTERISK   , KC_MEDIA_PLAY_PAUSE);
const key_override_t dlr_override  = ko_make_basic(MOD_MASK_SHIFT, KC_DOLLAR     , KC_MEDIA_NEXT_TRACK);

const key_override_t *key_overrides[] = {
    &at_override  ,
    &hash_override,
    &lprn_override,
    &rprn_override,

    &circ_override,
    &ampr_override,
    &astr_override,
    &dlr_override ,
};
