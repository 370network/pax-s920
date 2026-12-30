/**
 * @file prop.h
 * @brief Header for Android/ProlinOS property service.
 *
 * This file is a hack which implements a bit of the boilerplate used by other homebrew, mainly the custom getprop.
 * Authors:
 * - Richard Gráčik (Morc), 2026
 */

#ifndef PROLIN_PROP_H
#define PROLIN_PROP_H

#include <fcntl.h>
#include <stdint.h>
#include <string.h>
#include <sys/mman.h>
#include <unistd.h>

#define PROLIN_PROP_SIZE    0x8000u
#define PROLIN_PROP_NAME_MAX 32
#define PROLIN_PROP_VALUE_MAX 92

typedef struct {
        char **items;
        size_t count;
        size_t cap;
} prolin_prop_list_t;

typedef struct {
	char name[PROLIN_PROP_NAME_MAX];
	volatile uint32_t serial;
	char value[PROLIN_PROP_VALUE_MAX];
} prolin_prop_entry_t;

typedef struct {
	uint32_t count;
	uint32_t pad[1];
	uint32_t magic;
	uint32_t version;
	uint32_t reserved[4];
	uint32_t toc[];
} prolin_prop_area_t;

static inline prolin_prop_area_t *prolin_getprop_map(void) {
	int fd = open("/dev/__properties__", O_RDONLY);

	prolin_prop_area_t *area = mmap(NULL, PROLIN_PROP_SIZE, PROT_READ, MAP_SHARED, fd, 0);
	close(fd);
	if (area == MAP_FAILED)
		return NULL;

	return area;
}

static inline const prolin_prop_entry_t *prolin_getprop_find(const char *name) {
	prolin_prop_area_t *area = prolin_getprop_map();
	if (!area || !name)
		return NULL;

	size_t len = strlen(name);
	const char *base = (const char *)area;

	for (uint32_t i = 0; i < area->count; i++) {
		uint32_t entry = area->toc[i];
		if ((entry >> 24) == len) {
			const prolin_prop_entry_t *prop = (const prolin_prop_entry_t *)(base + (entry & 0xFFFFFFu));
			if (memcmp(name, prop->name, len) == 0)
				return prop;
		}
	}

	return NULL;
}

static inline int prolin_getprop_read(const prolin_prop_entry_t *prop, char *out) {
	uint32_t serial;
	size_t len;

	if (!prop || !out)
		return -1;

	do {
		do {
			serial = prop->serial;
		} while (serial & 1u);

		len = serial >> 24;
		memcpy(out, prop->value, len);
		out[len] = '\0';
	} while (serial != prop->serial);

	return (int)len;
}

static inline int prolin_getprop_get(const char *name, char *out, const char *def_val) {
	const prolin_prop_entry_t *prop = prolin_getprop_find(name);
	int len = prop ? prolin_getprop_read(prop, out) : -1;

	if (len <= 0) {
		const char *fallback = def_val ? def_val : "";
		snprintf(out, PROLIN_PROP_VALUE_MAX, "%s", fallback);
		return (int)strlen(out);
	}

	return len;
}

static inline void prolin_getprop_list(void (*fn)(const char *key, const char *val, void *opaque), void *opaque) {
	prolin_prop_area_t *area = prolin_getprop_map();
	if (!area || !fn)
		return;

	const char *base = (const char *)area;
	for (uint32_t i = 0; i < area->count; i++) {
		uint32_t entry = area->toc[i];
		size_t name_len = entry >> 24;
		const prolin_prop_entry_t *prop = (const prolin_prop_entry_t *)(base + (entry & 0xFFFFFFu));

		char name[PROLIN_PROP_NAME_MAX + 1];
		memcpy(name, prop->name, name_len);
		name[name_len] = '\0';

		char val[PROLIN_PROP_VALUE_MAX];
		prolin_getprop_read(prop, val);
		fn(name, val, opaque);
    }
}

#endif
