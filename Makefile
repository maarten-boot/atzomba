# ======================================

CFLAGS 		:= $(CFLAGS) -g -D_POSIX_SOURCE -std=c99
PARSER_OUT 	:= parser.h parser.c
SCANNER_OUT := scanner.h scanner.c

# Prevent yacc from trying to build parsers.
# http://stackoverflow.com/a/5395195/79202
%.c: %.y

.PHONY: clean

# ======================================

all: clean lemon a.out

clean:
	rm -f *.o a.out
	rm -f $(PARSER_OUT) $(SCANNER_OUT) parser.out
	rm -f lemon

lemon: lemon.c
	$(CC) -o lemon lemon.c

a.out: main.o parser.o scanner.o mytypes.o
	$(CC) -o $@ $^

main.o: main.c $(PARSER_OUT) $(SCANNER_OUT)

parser.o: $(PARSER_OUT)

$(PARSER_OUT): parser.y lemon
	./lemon $<

scanner.o: scanner.h

$(SCANNER_OUT): scanner.l
	flex --outfile=scanner.c --header-file=scanner.h $<
