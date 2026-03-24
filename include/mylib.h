#ifndef MYLIB_H
#define MYLIB_H

/*
 * mylib.h
 * Public API for mylib.
 *
 * Usage:
 *   #include "mylib.h"
 *
 *   int result = add(3, 4);   // returns 7
 *   int clamped = clamp(15, 0, 10);  // returns 10
 */

#ifdef __cplusplus
extern "C" {
#endif

/**
 * @brief Returns the sum of two integers.
 *
 * @param a  First operand.
 * @param b  Second operand.
 * @return   a + b
 */
int add(int a, int b);

/**
 * @brief Clamps a value to [lo, hi].
 *
 * @param value  Value to clamp.
 * @param lo     Lower bound (inclusive).
 * @param hi     Upper bound (inclusive).
 * @return       value if lo <= value <= hi, lo if value < lo, hi if value > hi.
 */
int clamp(int value, int lo, int hi);

/**
 * @brief Returns the absolute value of an integer.
 *
 * @param x  Input value.
 * @return   |x|
 */
int my_abs(int x);

#ifdef __cplusplus
} /* extern "C" */
#endif

#endif /* MYLIB_H */
