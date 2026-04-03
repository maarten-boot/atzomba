# include <stdint.h>
# include <stdlib.h>

#define MAX_VARS 32
#define MAX_LABELS 32
#define MAX_ARRAYS 32

#define MAX_PROGRAM (1024*64) // 64k basic program size

union value {
    int32_t i32;
    uint32_t u32;
    void* str;    // ptr to str
    void* arr;    // ptr to array
};

typedef union value Value;

#define ivar(a) (&ivars[(a)-'A']) // assert a >='A' && <= 'Z'
#define avar(a) (&avars[(a)-'A']) // assert a >='A' && <= 'Z'
#define svar(a) (&svars[(a)-'A']) // assert a >='A' && <= 'Z'

extern Value ivars[];
extern Value svars[];
extern Value avars[];

extern int count;

uint32_t hex2int(const char*);
