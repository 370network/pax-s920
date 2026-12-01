INCLUDES += -I$(PREFIX)/include
CFLAGS += -shared -fPIC -nostartfiles -losal

SOURCES = main.c app.c applist.c ui.c apploader.c
HEADERS = app.h applist.h ui.h apploader.h
TARGET = Launcher.so
OBJECTS = $(SOURCES:.c=.o)

all: $(TARGET)

$(TARGET): $(OBJECTS)
	$(CC) $(CFLAGS) $(INCLUDES) $(OBJECTS) $(LDFLAGS) -o $@
	#following patchelf is a workaround to make our app look
	#specifically for osal on an absolute path to prevent collisions with our root
	patchelf --replace-needed libosal.so /usr/lib/libosal.so $@

%.o: %.c
	$(CC) $(CFLAGS) $(INCLUDES) -c $< -o $@

clean:
	rm -f $(OBJECTS) $(TARGET)

.PHONY: all clean
