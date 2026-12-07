#include <ulib.h>
#include <error.h>
#include <stdio.h>
#include <cow_test.h>

static volatile unsigned char data[8192] __attribute__((aligned(4096)));
static int status __attribute__((aligned(4096)));

// Test-only rendezvous: a query returns the published event bits.
static unsigned event(unsigned bits)
{
    register uintptr_t number asm("a0") = SYS_cow_test_event;
    register uintptr_t value asm("a1") = bits;
    asm volatile("ecall" : "+r"(number) : "r"(value) : "memory");
    return number;
}

static void await_event(unsigned bit)
{
    while (!(event(0) & bit))
        yield();
}

int main(void)
{
    data[0] = 13;
    data[4096] = 29;
    status = -123;
    int observer = fork();
    assert(observer >= 0);
    if (observer == 0)
    {
        await_event(1);
        assert(data[0] == 13 && data[4096] == 29 && status == -123);
        data[4096] = 57;
        event(2);
        exit(41);
    }

    data[0] = 14;
    data[0] = 15;
    int writer = fork();
    assert(writer >= 0);
    if (writer == 0)
        exit(72);
    // observer still shares the original page containing status.
    assert(waitpid(writer, &status) == 0 && status == 72);
    event(1);
    await_event(2);
    assert(data[0] == 15 && data[4096] == 29);
    assert(waitpid(observer, &status) == 0 && status == 41);
    data[4096] = 58;

    int child = fork();
    assert(child >= 0);
    if (child == 0)
    {
        *(volatile unsigned char *)(uintptr_t)main = 0;
        exit(55);
    }
    assert(waitpid(child, &status) == 0 && status == -E_KILLED);
    cprintf("COW user PASS\n");
    return 0;
}
