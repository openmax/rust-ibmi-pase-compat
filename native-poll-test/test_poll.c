#include <stdio.h>
#include <unistd.h>
#include <poll.h>
#include <errno.h>

int main(void)
{
    struct pollfd pfd;
    unsigned char ch;
    unsigned int count = 0;

    pfd.fd = STDIN_FILENO;
    pfd.events = POLLIN;

    printf("Native PASE poll test - q to exit\n");

    for (;;) {
        pfd.revents = 0;

        int rc = poll(&pfd, 1, 2000);

        if (rc < 0) {
            if (errno == EINTR)
                continue;

            perror("poll");
            return 1;
        }

        if (rc == 0) {
            printf("TIMEOUT\n");
            fflush(stdout);
            continue;
        }

        printf("EVENT: rc=%d revents=0x%04X\n",
               rc, (unsigned)pfd.revents);

        if (pfd.revents & POLLIN) {
            ssize_t n = read(STDIN_FILENO, &ch, 1);

            if (n < 0) {
                perror("read");
                return 1;
            }

            if (n == 0)
                return 0;

            printf("KEY #%u: 0x%02X\n",
                   ++count, (unsigned)ch);

            fflush(stdout);

            if (ch == 'q')
                break;
        } else {
            return 2;
        }
    }

    return 0;
}
