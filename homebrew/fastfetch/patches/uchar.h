#ifndef _FF_COMPAT_UCHAR_H
#define _FF_COMPAT_UCHAR_H

#include <stdint.h>
#include <stddef.h>
#include <wchar.h>

typedef uint_least16_t char16_t;
typedef uint_least32_t char32_t;

static inline size_t c16rtomb(char *restrict s, char16_t c16, mbstate_t *restrict ps) {
(void) ps;
if (!s) return 1;
uint32_t cp = c16;
if (cp < 0x80) {
    s[0] = (char) cp;
    return 1;
} else if (cp < 0x800) {
    s[0] = (char) (0xC0 | (cp >> 6));
    s[1] = (char) (0x80 | (cp & 0x3F));
    return 2;
} else {
    s[0] = (char) (0xE0 | (cp >> 12));
    s[1] = (char) (0x80 | ((cp >> 6) & 0x3F));
    s[2] = (char) (0x80 | (cp & 0x3F));
    return 3;
}
}

#endif
#ifndef _FF_COMPAT_FF_NET_COMPAT_H
#define _FF_COMPAT_FF_NET_COMPAT_H

#define ifreq __ff_kernel_ifreq
#define ifconf __ff_kernel_ifconf
#include <net/if.h>
#undef ifconf
#undef ifreq

#endif

#ifndef _FF_COMPAT_FF_SOUND_COMPAT_H
#define _FF_COMPAT_FF_SOUND_COMPAT_H

#ifndef SNDRV_CTL_ELEM_ID_NAME_MAXLEN
#define SNDRV_CTL_ELEM_ID_NAME_MAXLEN 44
#endif

#endif

#ifndef _FF_COMPAT_FF_TIME_COMPAT_H
#define _FF_COMPAT_FF_TIME_COMPAT_H

#include <time.h>

#ifndef CLOCK_BOOTTIME
#define CLOCK_BOOTTIME 7
#endif

#endif
#ifndef _FF_COMPAT_FF_NL80211_COMPAT_H
#define _FF_COMPAT_FF_NL80211_COMPAT_H

#ifndef NL80211_RATE_INFO_80_MHZ_WIDTH
#define NL80211_RATE_INFO_80_MHZ_WIDTH 4
#endif
#ifndef NL80211_RATE_INFO_80P80_MHZ_WIDTH
#define NL80211_RATE_INFO_80P80_MHZ_WIDTH 5
#endif
#ifndef NL80211_RATE_INFO_160_MHZ_WIDTH
#define NL80211_RATE_INFO_160_MHZ_WIDTH 6
#endif
#ifndef NL80211_RATE_INFO_10_MHZ_WIDTH
#define NL80211_RATE_INFO_10_MHZ_WIDTH 7
#endif
#ifndef NL80211_RATE_INFO_5_MHZ_WIDTH
#define NL80211_RATE_INFO_5_MHZ_WIDTH 8
#endif
#ifndef NL80211_RATE_INFO_VHT_MCS
#define NL80211_RATE_INFO_VHT_MCS 9
#endif
#ifndef NL80211_RATE_INFO_BITRATE32
#define NL80211_RATE_INFO_BITRATE32 11
#endif

#ifndef NL80211_CHAN_WIDTH_20_NOHT
#define NL80211_CHAN_WIDTH_20_NOHT 0
#endif
#ifndef NL80211_CHAN_WIDTH_20
#define NL80211_CHAN_WIDTH_20 1
#endif
#ifndef NL80211_CHAN_WIDTH_40
#define NL80211_CHAN_WIDTH_40 2
#endif
#ifndef NL80211_CHAN_WIDTH_80
#define NL80211_CHAN_WIDTH_80 3
#endif
#ifndef NL80211_CHAN_WIDTH_80P80
#define NL80211_CHAN_WIDTH_80P80 4
#endif
#ifndef NL80211_CHAN_WIDTH_160
#define NL80211_CHAN_WIDTH_160 5
#endif

#ifndef NL80211_ATTR_CHANNEL_WIDTH
#define NL80211_ATTR_CHANNEL_WIDTH 159
#endif

#endif
