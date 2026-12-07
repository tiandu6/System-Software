#ifndef COW_TEST_H
#define COW_TEST_H
#include <defs.h>
#define SYS_cow_test_event 63
int cow_test_event(uint64_t args[]);
void cow_kernel_tests(void);
#endif
