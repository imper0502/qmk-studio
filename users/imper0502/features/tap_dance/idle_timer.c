#include "imper0502.h"

#if IMPER0502_TD_LAYER
bool is_idle_timeout = true;
uint16_t is_idle_timer = 0;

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
    if (!record->event.pressed) {
        is_idle_timeout = false;
        is_idle_timer = timer_read();
    }
}

void idle_timer_task(void) {
    if (!is_idle_timeout) {
        is_idle_timeout = timer_elapsed(is_idle_timer) > TAPPING_TERM;
    }
}
#endif
