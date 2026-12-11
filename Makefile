# Batman2Tweaks: build with the i686 MinGW-w64 toolchain (Arch/CachyOS: pacman -S mingw-w64-gcc)
CC      = i686-w64-mingw32-gcc
CFLAGS  = -O2 -Wall -Wextra
LDFLAGS = -shared -s -static-libgcc
VERSION = 0.1

all: Batman2Tweaks.asi

Batman2Tweaks.asi: src/batman2tweaks.c
	$(CC) $(CFLAGS) $(LDFLAGS) -o $@ $<

dist: Batman2Tweaks.asi
	@mkdir -p dist
	python3 -c "import zipfile; z=zipfile.ZipFile('dist/Batman2Tweaks-$(VERSION).zip','w',zipfile.ZIP_DEFLATED); [z.write(f) for f in ('Batman2Tweaks.asi','Batman2Tweaks.ini','README.md','README.es.md','LICENSE')]; z.close()"

clean:
	rm -rf Batman2Tweaks.asi dist

.PHONY: all dist clean
