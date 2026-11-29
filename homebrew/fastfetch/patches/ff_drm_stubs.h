#ifndef _FF_COMPAT_FF_DRM_STUBS_H
#define _FF_COMPAT_FF_DRM_STUBS_H

#include <stddef.h>

struct FFGPUOptions;
struct FFGPUResult;

static inline const char* ffDrmDetectRadeon(const struct FFGPUOptions* options, struct FFGPUResult* gpu, const char* renderPath) {
(void) options; (void) gpu; (void) renderPath;
return NULL;
}

static inline const char* ffDrmDetectAmdgpu(const struct FFGPUOptions* options, struct FFGPUResult* gpu, const char* renderPath) {
(void) options; (void) gpu; (void) renderPath;
return NULL;
}

static inline const char* ffDrmDetectI915(struct FFGPUResult* gpu, int fd) {
(void) gpu; (void) fd;
return NULL;
}

static inline const char* ffDrmDetectXe(struct FFGPUResult* gpu, int fd) {
(void) gpu; (void) fd;
return NULL;
}

static inline const char* ffDrmDetectNouveau(struct FFGPUResult* gpu, int fd) {
(void) gpu; (void) fd;
return NULL;
}

#endif
