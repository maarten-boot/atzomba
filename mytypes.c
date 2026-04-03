#include "mytypes.h"

/**
 * hex2int
 * take a hex string and convert it to a 32bit number (max 8 hex digits)
 * note: this does not look at the prefix 0x/0X
 */
uint32_t hex2int(const char* hex) {
    uint32_t val = 0;

    while (*hex) {
        uint8_t byte = *hex;        // get current character then increment

        // transform hex character to the 4bit equivalent number, using the ascii table indexes
        if (byte >= '0' && byte <= '9') {
            byte = byte - '0';
        } else if (byte >= 'a' && byte <= 'f') {
            byte = byte - 'a' + 10;
        } else if (byte >= 'A' && byte <= 'F') {
            byte = byte - 'A' + 10;
        }

        // shift 4 to make space for new digit, and add the 4 bits of the new digit
        val = (val << 4) | (byte & 0xF);
        hex++;
    }
    return val;
}
