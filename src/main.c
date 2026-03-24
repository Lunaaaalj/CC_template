#include <stdio.h>
#include "mylib.h"

int main(void)
{
    printf("add(3, 4)        = %d\n", add(3, 4));
    printf("clamp(15, 0, 10) = %d\n", clamp(15, 0, 10));
    printf("clamp(-5, 0, 10) = %d\n", clamp(-5, 0, 10));
    printf("my_abs(-7)       = %d\n", my_abs(-7));
    return 0;
}
