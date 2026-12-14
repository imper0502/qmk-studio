#pragma once

#include "test_common.h"

/* The tests are not built for a keyboard, so imper0502.h gets its QMK headers from here. */
#define QMK_KEYBOARD_H "quantum.h"

#define RETRO_TAPPING
#define RETRO_TAPPING_PER_KEY

/* The tap dances under test. */
#define IMPER0502_TD_THUMB 1
#define IMPER0502_TD_PRINT_SCREEN 1
#define IMPER0502_TD_GRAVE 1
#define IMPER0502_TD_LBRC 1
#define IMPER0502_TD_SCLN 1
#define IMPER0502_TD_EDGE 1
#define IMPER0502_TD_INSERT_PLUS 1
#define IMPER0502_TD_ALT_TABLE 1
#define IMPER0502_TD_ALT_SFT_TABLE 1
