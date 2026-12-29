#pragma once

#ifdef RXLED
    #define LED_CAPS_LOCK_PIN RXLED
#endif

#define ONESHOT_TIMEOUT 4096

#ifdef COMBO_ENABLE
#    define COMBO_ONLY_FROM_LAYER 0 /* _BS: the combos are the keys of the base layer, at the same positions on every layer */
#endif

/* Keyboards may define TAPPING_TERM in keyboard.json (info_config.h is included before this file). */
#undef TAPPING_TERM
#define TAPPING_TERM 256
#ifndef TAPPING_TERM_PER_KEY
#    define TAPPING_TERM_PER_KEY
#endif
#define IMPER0502_THUMB_TAPPING_TERM 192

#define RETRO_TAPPING
#define RETRO_TAPPING_PER_KEY
#define DUMMY_MOD_NEUTRALIZER_KEYCODE KC_RIGHT_CTRL

#ifndef MK_KINETIC_SPEED
    #define MK_KINETIC_SPEED
#endif
#ifndef MOUSEKEY_INTERVAL
    #define MOUSEKEY_INTERVAL 32
#endif
#ifndef MOUSEKEY_MOVE_DELTA
    #define MOUSEKEY_MOVE_DELTA 4
#endif
#ifndef MOUSEKEY_INITIAL_SPEED
    #define MOUSEKEY_INITIAL_SPEED 128
#endif
#ifndef MOUSEKEY_ACCELERATED_SPEED
    #define MOUSEKEY_ACCELERATED_SPEED 128
#endif
