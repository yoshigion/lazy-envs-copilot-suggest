#include "drv_uart.h"
static int uart_ready(int ch) { return ch >= 0; }

int uart_send(int ch, const char *buf)
{
    if (!uart_ready(ch)) return -1;
    return buf[0];
}
