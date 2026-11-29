#include "../logo.h"
#include "logo_builtin.h"
#include "common/color.h"

static const FFlogo L[] = {
    // Linux
    {
        .names = { "Linux", "linux-generic" },
        .lines = FASTFETCH_DATATEXT_LOGO_LINUX,
        .colors = {
            FF_COLOR_FG_WHITE,
            FF_COLOR_FG_LIGHT_BLACK,
            FF_COLOR_FG_LIGHT_BLUE,
        },
        .colorKeys = FF_COLOR_FG_DEFAULT,
        .colorTitle = FF_COLOR_FG_LIGHT_BLUE,
    },
    {},
};
