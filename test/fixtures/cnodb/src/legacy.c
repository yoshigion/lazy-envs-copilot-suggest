/* 古いコードによくある、ヘッダを include していない呼び出し */
int legacy_main(void)
{
    return uart_send(1, "x");
}
