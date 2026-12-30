#include "../include/drv_uart.h"
int app_main(void)
{
    return uart_send(0, "hello");
}
