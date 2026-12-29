#include "imper0502.h"

#if IMPER0502_TD_LAYER
bool is_idle_timeout = true;
uint16_t is_idle_timer = 0;

/* Only prose typing keys pause layer-dance holds; navigation, editing, modifiers and hotkeys do not. */
static bool is_typing_key(uint16_t keycode, const keyrecord_t *record) {
    if ((get_mods() & (MOD_MASK_CG | MOD_BIT_LALT)) != 0) {
        return false;
    }
    if (IS_QK_MOD_TAP(keycode)) {
        if (record->tap.count == 0) {
            return false;
        }
        keycode = QK_MOD_TAP_GET_TAP_KEYCODE(keycode);
    } else if (IS_QK_LAYER_TAP(keycode)) {
        if (record->tap.count == 0) {
            return false;
        }
        keycode = QK_LAYER_TAP_GET_TAP_KEYCODE(keycode);
    }
    switch (keycode) {
    case KC_A ... KC_Z:
    case KC_COMM:
    case KC_DOT:
    case KC_SLSH:
    case KC_SCLN:
    case KC_MINS:
    case KC_EQL:
    case KC_QUOT:
    case KC_BSLS:
    case KC_GRV:
        return true;
    default:
        return false;
    }
}

void post_process_record_user(uint16_t keycode, keyrecord_t *record) {
    switch (keycode) {
    case TO(_BS):
    case TG(_NP):
    case TG(_MK):
    case KC_ESC:
        clear_mods();
        break;
    case MT_ESC:
        if (record->tap.count) {
            clear_mods();
        }
        break;
    default:
        break;
    }
    if (!record->event.pressed && is_typing_key(keycode, record)) {
        is_idle_timeout = false;
        is_idle_timer = timer_read();
    }
}

void idle_timer_task(void) {
    if (!is_idle_timeout) {
        is_idle_timeout = timer_elapsed(is_idle_timer) > IMPER0502_IDLE_TIMEOUT;
    }
}
#endif
