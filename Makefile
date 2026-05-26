CC     = gcc
CFLAGS = -Wall

# Auto-detect platform: use Homebrew paths on Apple Silicon Mac,
# fall back to system PATH on Linux / Windows (WSL, MSYS2, Cygwin).
UNAME_S := $(shell uname -s)
UNAME_M := $(shell uname -m)

ifeq ($(UNAME_S),Darwin)
  ifeq ($(UNAME_M),arm64)
    YACC = /opt/homebrew/opt/bison/bin/bison
    LEX  = /opt/homebrew/opt/flex/bin/flex
  else
    YACC = /usr/local/opt/bison/bin/bison
    LEX  = /usr/local/opt/flex/bin/flex
  endif
else
  YACC = bison
  LEX  = flex
endif

all: calc

calc: y.tab.c lex.yy.c
	$(CC) $(CFLAGS) y.tab.c lex.yy.c -o calc

y.tab.c y.tab.h: calc.y
	$(YACC) -y -d calc.y

lex.yy.c: calc.l y.tab.h
	$(LEX) calc.l

clean:
	rm -f calc lex.yy.c y.tab.c y.tab.h
