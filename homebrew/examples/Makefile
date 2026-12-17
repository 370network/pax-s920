CFLAGS = -fPIC -shared -nostartfiles -Wall -I$(PREFIX)/include -ldl

SRCS = osal_test.c xui_test.c xui_multitap.c

OBJS = $(SRCS:.c=.o)
TARGETS = $(SRCS:.c=.so)

all: $(TARGETS)

%.so: %.o
	$(CC) $(CFLAGS) -o $@ $^
	#following patchelf is a workaround to make our app look
	#specifically for osal on an absolute path to prevent collisions with our root
	patchelf --replace-needed libosal.so /usr/lib/libosal.so $@

%.o: %.c
	$(CC) $(CFLAGS) -c $< -o $@

clean:
	rm -f $(OBJS) $(TARGETS)

.PHONY: all clean
