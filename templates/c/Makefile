BIN := hello
CFLAGS ?= -std=c17 -Wall -Wextra -O2 -g
PREFIX ?= /usr/local

SRC := $(wildcard src/*.c)
OBJ := $(SRC:src/%.c=build/%.o)

all: build/$(BIN)

build/$(BIN): $(OBJ)
	$(CC) $(LDFLAGS) -o $@ $^ $(LDLIBS)

build/%.o: src/%.c | build
	$(CC) $(CPPFLAGS) $(CFLAGS) -MMD -MP -c -o $@ $<

build:
	mkdir -p $@

check: build/$(BIN)
	test "$$(./build/$(BIN))" = "Hello, world!"

install: build/$(BIN)
	install -Dm755 build/$(BIN) $(DESTDIR)$(PREFIX)/bin/$(BIN)

clean:
	rm -rf build

-include $(OBJ:.o=.d)

.PHONY: all check install clean
