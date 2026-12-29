#include <stdio.h>
#include <unistd.h>
#include <termios.h>

int main(void)
{
    struct termios original;
    struct termios raw;

    if (tcgetattr(STDIN_FILENO, &original) != 0) {
        perror("tcgetattr");
        return 1;
    }

    printf("sizeof(termios) = %zu\n", sizeof(struct termios));
    printf("VMIN index      = %d\n", VMIN);
    printf("VTIME index     = %d\n", VTIME);

    printf("\nBEFORE cfmakeraw()\n");
    printf("VMIN  = %u\n", (unsigned)original.c_cc[VMIN]);
    printf("VTIME = %u\n", (unsigned)original.c_cc[VTIME]);

    raw = original;

    cfmakeraw(&raw);

    printf("\nAFTER cfmakeraw()\n");
    printf("VMIN  = %u\n", (unsigned)raw.c_cc[VMIN]);
    printf("VTIME = %u\n", (unsigned)raw.c_cc[VTIME]);

    printf("\nExpected for our TUI:\n");
    printf("VMIN  = 1\n");
    printf("VTIME = 0\n");

    return 0;
}
