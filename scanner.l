%{
    #include <stdio.h>
    #include "parser.h"
%}

%option reentrant
%option noyywrap

digit         [0-9]
letter        [a-zA-Z]

%%

"="      { return EQUALS; }

"+"      { return PLUS; }
"-"      { return MINUS; }
"/"      { return DIVIDE; }
"*"      { return MULTIPLY; }
"%"      { return REMAINDER; }

"&"      { return BAND; }
"|"      { return BOR; }
":"      { return BXOR; }

">"      { return GT; }
">="     { return GE; }
"<"      { return LT; }
"<="     { return LE; }
"!="     { return NE; }
"=="     { return EQ; }


"("      { return LPAREN; }
")"      { return RPAREN; }
";"      { return SEMICOLON; }

"$"      { return DOLLAR; }

"ABS"    { return ABS; }
"RND"    { return RND; }
"TOP"    { return TOP; }
"COUNT"  { return COUNT; }

"PRINT"  { return PRINT; }
","      { return COMMA; }
"'"      { return SINGLEQUOTE; }
[A-Z]    { return VAR; }
[A-Z]{2} { return ARRAY; }

0[xX][0-9A-Fa-f]+ { return HEX_NUMBER;  }
0[bB][0-9A-Fa-f]+ { return BIN_NUMBER;  }

{digit}+    { return POSITIVE_NUMBER; }

\"[^"]*\" { return STRING; }

[\n]        { return EOL; }

[ \t\r]            /* skip whitespace */

%%
