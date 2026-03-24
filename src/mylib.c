#include "mylib.h"

int add(int a, int b)
{
    return a + b;
}

int clamp(int value, int lo, int hi)
{
    if (value < lo) return lo;
    if (value > hi) return hi;
    return value;
}

int my_abs(int x)
{
    return (x < 0) ? -x : x;
}
