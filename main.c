
#include <stdio.h>
#include <stdlib.h>
#include <time.h>

#include "parser.h"
#include "scanner.h"
#include "mytypes.h"

void* ParseAlloc(void* (*allocProc)(size_t));
void* Parse(void*, int, const char*);
void* ParseFree(void*, void(*freeProc)(void*));


Value ivars[MAX_VARS];
Value avars[MAX_VARS];
Value svars[MAX_VARS];
Value labels[MAX_LABELS];

int count = 0; // the amount of chars printed until the next <nl>

char pspace[MAX_PROGRAM];


int main(int argc, char** argv) {
    srand(time(NULL));  // seed with current time

    // Set up the scanner
    yyscan_t scanner;
    yylex_init(&scanner);
    yyset_in(stdin, scanner);

    void* parser = ParseAlloc(malloc);  // Set up the parser

    printf("> ");

    int lexCode;

    do {
        lexCode = yylex(scanner);
        Parse(parser, lexCode, yyget_text(scanner));
        // This should not be necessary; // EOL should automatically terminate parsing.
        if (lexCode == EOL) {
            Parse(parser, 0, NULL);
        }
    } while (lexCode > 0);

    if (-1 == lexCode) {
        fprintf(stderr, "The scanner encountered an error.\n");
    }

    // Cleanup the scanner and parser
    yylex_destroy(scanner);
    ParseFree(parser, free);

    return 0;
}
