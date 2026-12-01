#ifndef PROLIN_PROP_H
#define PROLIN_PROP_H

#include <fcntl.h>
#include <stdint.h>
#include <string.h>
#include <sys/mman.h>
#include <unistd.h>

#define PROLIN_PROP_MAGIC   0x504F5250u /* "PROP" */
#define PROLIN_PROP_VERSION 0x45434F76u /* "ECOv" */
#define PROLIN_PROP_SIZE    0x8000u

typedef struct {
	char name[32];
	volatile uint32_t serial;
	char value[92];
} prolin_prop_entry_t;

typedef struct {
	uint32_t count;
	uint32_t pad[1];
	uint32_t magic;
	uint32_t version;
	uint32_t reserved[4];
	uint32_t toc[];
} prolin_prop_area_t;

static inline prolin_prop_area_t *prolin_prop_map(void) {
	int fd = open("/dev/__properties__", O_RDONLY);

	prolin_prop_area_t *area = mmap(NULL, PROLIN_PROP_SIZE, PROT_READ, MAP_SHARED, fd, 0);
	close(fd);
	if (area == MAP_FAILED)
		return NULL;

	if (area->magic != PROLIN_PROP_MAGIC || area->version != PROLIN_PROP_VERSION) {
		munmap(area, PROLIN_PROP_SIZE);
		return NULL;
	}

	return area;
}

static inline const prolin_prop_entry_t *prolin_getprop_find(const char *name) {
	prolin_prop_area_t *area = prolin_prop_map();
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

#endif
