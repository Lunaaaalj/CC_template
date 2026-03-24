/*
 * test_mylib.c
 *
 * Minimal self-contained test runner (no external framework required).
 * Each TEST() macro records pass/fail; main() returns 0 on all-pass, 1 on
 * any failure so that CTest picks up the result automatically.
 */

#include <stdio.h>
#include <stdlib.h>
#include "mylib.h"

/* ── Tiny test framework ──────────────────────────────────────────────────── */

static int g_pass = 0;
static int g_fail = 0;

#define TEST(description, expr)                                         \
    do {                                                                \
        if (expr) {                                                     \
            printf("  PASS  %s\n", description);                       \
            g_pass++;                                                   \
        } else {                                                        \
            printf("  FAIL  %s  (line %d)\n", description, __LINE__);  \
            g_fail++;                                                   \
        }                                                               \
    } while (0)

/* ── Test cases ───────────────────────────────────────────────────────────── */

static void test_add(void)
{
    printf("\n[add]\n");
    TEST("add(0, 0) == 0",     add(0, 0)   == 0);
    TEST("add(1, 2) == 3",     add(1, 2)   == 3);
    TEST("add(-1, 1) == 0",    add(-1, 1)  == 0);
    TEST("add(-3, -4) == -7",  add(-3, -4) == -7);
}

static void test_clamp(void)
{
    printf("\n[clamp]\n");
    TEST("clamp(5,  0, 10) == 5",   clamp(5,  0, 10) == 5);
    TEST("clamp(-1, 0, 10) == 0",   clamp(-1, 0, 10) == 0);
    TEST("clamp(15, 0, 10) == 10",  clamp(15, 0, 10) == 10);
    TEST("clamp(0,  0, 10) == 0",   clamp(0,  0, 10) == 0);
    TEST("clamp(10, 0, 10) == 10",  clamp(10, 0, 10) == 10);
}

static void test_my_abs(void)
{
    printf("\n[my_abs]\n");
    TEST("my_abs(0)  == 0",   my_abs(0)  == 0);
    TEST("my_abs(5)  == 5",   my_abs(5)  == 5);
    TEST("my_abs(-5) == 5",   my_abs(-5) == 5);
    TEST("my_abs(-1) == 1",   my_abs(-1) == 1);
}

/* ── Entry point ──────────────────────────────────────────────────────────── */

int main(void)
{
    printf("Running mylib tests...\n");

    test_add();
    test_clamp();
    test_my_abs();

    printf("\n──────────────────────────────────────\n");
    printf("Results: %d passed, %d failed\n", g_pass, g_fail);
    printf("──────────────────────────────────────\n\n");

    return (g_fail > 0) ? EXIT_FAILURE : EXIT_SUCCESS;
}
