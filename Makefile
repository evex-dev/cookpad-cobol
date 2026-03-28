# ============================================================
# Makefile - cookpad-cobol (MSYS2 UCRT64)
#
# Usage:
#   make          ... build cookpad_demo.exe
#   make clean    ... remove build artifacts
# ============================================================

CC   = gcc
COBC = cobc

CFLAGS   = -Wall -O2 -I./cjson -I/ucrt64/include
COBFLAGS = -free -fstatic-call
LDFLAGS  = -L/ucrt64/lib -lcurl

TARGET = cookpad_demo.exe

C_SRCS = src/http_bridge.c src/json_bridge.c cjson/cJSON.c
C_OBJS = $(C_SRCS:.c=.o)

COB_OBJS = src/COOKPAD-HTTP.o src/COOKPAD-PARSE.o src/COOKPAD-API.o

all: $(TARGET)

%.o: %.c
	$(CC) $(CFLAGS) -c -o $@ $<

src/COOKPAD-HTTP.o: src/COOKPAD-HTTP.cbl
	$(COBC) -c $(COBFLAGS) -o $@ $<

src/COOKPAD-PARSE.o: src/COOKPAD-PARSE.cbl
	$(COBC) -c $(COBFLAGS) -o $@ $<

src/COOKPAD-API.o: src/COOKPAD-API.cbl
	$(COBC) -c $(COBFLAGS) -o $@ $<

# DEMO.cbl を用意してから make demo で実行ファイルをビルド
$(TARGET): $(C_OBJS) $(COB_OBJS) src/DEMO.cbl
	$(COBC) -x $(COBFLAGS) \
		-o $@ \
		src/DEMO.cbl \
		$(COB_OBJS) \
		$(C_OBJS) \
		$(LDFLAGS)
	@echo ""
	@echo "Build succeeded: $(TARGET)"
	@echo "Run: ./$(TARGET)"

clean:
	rm -f $(C_OBJS) $(COB_OBJS) $(TARGET)

.PHONY: all clean
