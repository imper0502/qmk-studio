#pragma once

#include QMK_KEYBOARD_H

#include "features/switches.h"

#ifdef CONSOLE_ENABLE
#    include "print.h"
#endif

enum layer_names {
    _BS,
    _QW,
    _NP,
    _MK,
    _FN
};

#ifdef TAP_DANCE_ENABLE
#    include "features/tap_dance/tap_dance.h"
#endif

#if IMPER0502_TD_LAYER
#    ifndef IMPER0502_IDLE_TIMEOUT
#        define IMPER0502_IDLE_TIMEOUT (TAPPING_TERM * 3 / 4)
#    endif
extern bool is_idle_timeout;
extern uint16_t is_idle_timer;
void idle_timer_task(void);
#else
#    define is_idle_timeout true
#endif

void led_indicators_task(void);

#define MT_ESC  GUI_T(KC_ESC)
#define MT_BSPC LCTL_T(KC_BSPC)
#define MT_BSLS LCA_T(KC_BSLS)
#define MT_QUOT GUI_T(KC_QUOT)
#define MT_PSCR LCA_T(KC_PSCR)
#define LT_BTN3 LT(_FN, MS_BTN3)
