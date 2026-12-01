/*
   getprop replacement for ProlinOS
   based on the original toolbox/getprop.c implementation
   but with the use of our custom prop header.

   This thing's existence is rather funny, but that's a topic
   for another day.

   The following code is thereby based on
     https://android.googlesource.com/platform/system/core.git/+/tools_r22/toolbox/getprop.c
   which is licensed under the BSD license.
*/

#include <stdio.h>
#include <stdlib.h>

#include "prop.h"
#include <string.h>

static int cmp_str(const void *a, const void *b)
{
    const char *const *pa = a;
    const char *const *pb = b;
    return strcmp(*pa, *pb);
}

static void record_prop(const char *key, const char *name, void *opaque)
{
    prolin_prop_list_t *list = opaque;
    char temp[PROLIN_PROP_VALUE_MAX + PROLIN_PROP_NAME_MAX + 16];
    snprintf(temp, sizeof(temp), "[%s]: [%s]", key, name);

    // realloc the list by one more prop
    if (list->count == list->cap) {
        size_t next_cap = list->cap ? list->cap * 2 : 32;
        char **next = realloc(list->items, next_cap * sizeof(*next));
        if (!next)
            return;
        list->items = next;
        list->cap = next_cap;
    }

    char *copy = malloc(strlen(temp) + 1);
    memcpy(copy, temp, strlen(temp) + 1);
    list->items[list->count++] = copy;
}

static void list_properties(void)
{
    prolin_prop_list_t list = {0};

    /* Record properties in the string list */
    prolin_getprop_list(record_prop, &list);

    /* Sort everything */
    if (list.count > 1) {
        qsort(list.items, list.count, sizeof(*list.items), cmp_str);
    }
    
    /* print everything */
    for (size_t i = 0; i < list.count; i++) {
        printf("%s\n", list.items[i]);
        free(list.items[i]);
    }

    /* voila */
    free(list.items);
}

int main(int argc, char *argv[])
{
    int n = 0;

    if (argc == 1) {
        list_properties();
    } else {
        char value[PROLIN_PROP_VALUE_MAX];
        char *default_value;
        if (argc > 2) {
            default_value = argv[2];
        } else {
            default_value = "";
        }
        
        prolin_getprop_get(argv[1], value, default_value);
        printf("%s\n", value);
    }
    return 0;
}

