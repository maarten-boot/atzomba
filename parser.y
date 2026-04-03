%include {
    #include <stdio.h>
    #include <assert.h>
    #include "mytypes.h"
}

%token_type {const char*}
%default_type {Value*}

%syntax_error {
    fprintf(stderr, "Error parsing command\n");
}

/////////////////////////////////////////////////////

/*
Commands: LIST, LOAD, NEW.

Connectives: AND, OR, STEP, THEN, TO.

Statements: BPUT, CLEAR, DIM, DO, DRAW, END, FOR, GOSUB, GOTO, IF, INPUT, LET, LINK, MOVE, NEXT, OLD, PLOT, PRINT, PUT, REM, RETURN, RUN, SAVE, SGET, SHUT, SPUT, UNTIL, WAIT.

Operators: !, #, $, &, *, +, -, /, :, < =, >, ?, \ , <>, < >=.

"   // double qoute
'   // single quote

@   // number width
A B C D E F G H I J K L M N O P Q R S T U V W X Y Z // int vars
a b c d e f g h i j k l m n o p q r s t u v w x y z // labels
@@ AA BB CC DD EE FF GG HH II JJ KK LL MM NN 00 PP QQ RR SS TT UU VV WW XX YY ZZ // array vars pointers to allocated space

file: FIN(),FOUT(),GET(),PUT,BGET(),BPUT,SGET,SPUT,SHUT,PTR(),EXT()

Graphic: MOVE,PLOT,DRAW

todo:
    numerical:
        <ptr> = TOP()

    string, array:
        <ptr> = DIM(int),
        <int> = CH(str),
        <int> = LEN(str)

////////////////////////////////////////
Later:

Floating-Point Statements: COLOUR, FDIM,

FPUT,

FINPUT,
FPRINT,

FIF
FUNTIL,

STR( <flt>, <ptr> )

Floating-Point Functions:
    ACS(), ASN(), ATN(), COS(), SIN(), TAN(), HTN(),
    DEG( <factor> ), return the degrees of <factor>
    RAD( <factor> ),    return the radials of <factor>

    EXP(<factor>), return e^<factor>

ABS(),

FGET(),

    <flt> FLT(<int>),

LOG(),

PI, // acts as read only variable

SGN(),
SQR(),
VAL().

Floating-Point Operators
!,
%,
^

*/

// token
%token STRING ARRAY POSITIVE_NUMBER HEX_NUMBER BIN_NUMBER.

%token BAND BOR BXOR.
%token EQ NE GT GE LT LE.
%token PLUS MINUX MULTIPLY DIVIDE REMAINDER.
%token NOT DOLLAR.
%token AND OR.
%token DO UNTIL.
%token IF THEN.
%token FOR TO STEP NEXT.
%token GOTO GOSUB RETURN.
%token INPUT.
%token SAVE AND CH CLEAR COUNT DIM END OLD REM RND RUN TOP WAIT LEN LET.
%token LINK.
%token NEW LIST LOAD. // commands
%token LPAREN RPAREN.
%token EQUALS.
%token LBRACKET.
%token PERCENT QUESTION EXCLAMATION HASH COMMA SEMICOLON.
%token ABS COUNT RND TOP. // int functions

%token PRINT SINGLEQUOTE.

// prio's
/* the top is the lowest prio */

%left BAND.
%left BOR BXOR.
%nonassoc EQ NE GT GE LT LE.
%left PLUS MINUS.
%left MULTIPLY DIVIDE REMAINDER.
%right UNARYMINUS DOLLAR.

/* the bottom is the highest prio */

/////////////////////////////////////////////////////
// rules

%type number int32_t
%type num_expr int32_t
%type bool_expr int32_t
%type nvariable {Value*}

start ::= in .

// in: empty | in statement. // left recursion.
in ::= .
in ::= in statements EOL . {
    printf("> ");fflush(stdout);
}

statements ::= statement.
statements ::= statements SEMICOLON statement.

statement ::= nvariable(V) EQUALS num_expr(E) . {
    printf("statement: var (%x) = expr (%d)\n", V, E);fflush(stdout);

    V->i32 = E;

    printf("var (%x) vas value (%d)\n", V, V->i32);fflush(stdout);
    // statements have no type and no return value
}

p_separator ::= COMMA.

p_separator ::= SINGLEQUOTE. {
    printf("\n");
    count = 0;
}

p_list ::= p_list p_separator p_expr.
p_list ::= p_expr.
// p_list ::= .

p_expr ::= num_expr(A). {
    count += printf("%d", A);
}

p_expr ::= .

statement ::= PRINT LPAREN p_list RPAREN.

nvariable(R) ::= VAR(B) . {
    char v = B[0];
    int offset = ((B[0]) -'A');
    Value *p = ivar(v);

    // printf("ivar: %c %d %x\n", v, offset, p); fflush(stdout);
    // printf("ivar base: %x\n", ivars); fflush(stdout);
    // printf("before\n");fflush(stdout);

    R = (Value*) ivar(v);

    // printf("after\n"); fflush(stdout);
}

number(R) ::= POSITIVE_NUMBER(N). {
    // printf("pos_number %s\n", N);fflush(stdout);
    int v = atoi(N); // test for value overflow

    // printf("pos_number: %d\n", v); fflush(stdout);
    R = v;
}

number(R) ::= HEX_NUMBER(H). {
    int v = 0;
    int result = sscanf(H, "%x", &v);
    R = v;
}

number(R) ::= MINUS num_expr(B).  [UNARYMINUS] {
    // printf("neg_number: %d\n", B); fflush(stdout);
    R = -(B);
}

num_expr(A) ::= number(B). {
    // printf("nexpr: number %d\n", B); fflush(stdout);
    A = B;
}

num_expr(A) ::= nvariable(B). {
    // printf("num_expr: = nvariable\n"); fflush(stdout);
    A = B->i32;
}

num_expr(R) ::= num_expr(A) PLUS num_expr(B). {
    // printf("nexpr: %d + %d\n", A, B); fflush(stdout);
    R = A + B;
}

num_expr(R) ::= num_expr(A) MINUS num_expr(B). {
    // printf("nexpr: %d - %d\n", A, B); fflush(stdout);
    R = A - B;
}

num_expr(R) ::= num_expr(A) DIVIDE num_expr(B). {
    // printf("nexpr: %d / %d\n", A, B); fflush(stdout);
    // assert B != 0 then fail
    if( B != 0 ) {
        R = A / B;
    } else {
        fprintf(stderr,"divident can not be zero(0)\n"); fflush(stdout);
    }
}

num_expr(R) ::= num_expr(A) MULTIPLY num_expr(B). {
    // printf("nexpr: %d * %d\n", A, B); fflush(stdout);
    R = A * B;
}

num_expr(R) ::= num_expr(A) REMAINDER num_expr(B). {
    // printf("nexpr: %d % %d\n", A, B); fflush(stdout);
    R = A % B;
}

num_expr(R) ::= num_expr(A) BXOR num_expr(B) . {
    // printf("nexpr: %d bxor(^) %d\n", A, B); fflush(stdout);
    R = A ^ B;
}

num_expr(R) ::= num_expr(A) BAND num_expr(B) . {
    // printf("nexpr: %d band(&) %d\n", A, B); fflush(stdout);
    R = A & B;
}

num_expr(R) ::= num_expr(A) BOR num_expr(B) . {
    // printf("nexpr: %d bor(|) %d\n", A, B); fflush(stdout);
    R = A | B;
}

num_expr(R) ::= LPAREN num_expr(E) RPAREN. {
    // printf("nexpr: ( %d )\n", E); fflush(stdout);
    R = E;
}

%type num_func int32_t

num_expr ::= num_func.

num_func(R) ::= COUNT LPAREN RPAREN. {
    // function returns the number of characters printed since the last return.
    R = count;
}

num_func(R) ::= RND LPAREN RPAREN. {
    R = rand();
}

num_func(R) ::= ABS LPAREN num_expr(A) RPAREN. {
    R = abs(A);
}

num_expr ::= bool_expr.

bool_expr(R) ::= num_expr(A) GT num_expr(B) . {
    R = A > B;
    // printf("bexpr: %d > %d -> %d\n", A, B , R); fflush(stdout);
}

bool_expr(R) ::= num_expr(A) GE num_expr(B) . {
    R = A >= B;
    // printf("bexpr: %d >= %d -> %d\n", A, B , R); fflush(stdout);
}

bool_expr(R) ::= num_expr(A) LT num_expr(B) . {
    R = A < B;
    // printf("bexpr: %d < %d -> %d\n", A, B , R); fflush(stdout);
}

bool_expr(R) ::= num_expr(A) LE num_expr(B) . {
    R = A <= B;
    // printf("bexpr: %d <= %d -> %d\n", A, B , R); fflush(stdout);
}

bool_expr(R) ::= num_expr(A) EQ num_expr(B) . {
    R = A == B;
    // printf("bexpr: %d == %d -> %d\n", A, B , R); fflush(stdout);
}

bool_expr(R) ::= num_expr(A) NE num_expr(B) . {
    R = A != B;
    // printf("bexpr: %d != %d -> %d\n", A, B , R); fflush(stdout);
}

///////////////////////////////////////
// arrays
/*
avariable(R) ::= ARRAY(B) . {
    printf("avar: %c %d %x\n", B[0], ((B[0]) -'A'), avar(B[0]));
    R = avar(B[0]);
}
*/

///////////////////////////////////////
// strings
/*
svariable(R) ::= DOLLAR VAR(B) . {
    printf("svar: %c %d %x\n", B[0], ((B[0]) -'A'), svar(B[0]));
    R = svar(B[0]);
}
*/
// %type string {void*}
// string ::= STRING. {}
