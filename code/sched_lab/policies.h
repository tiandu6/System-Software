#ifndef LAB6_POLICIES_H
#define LAB6_POLICIES_H
#include <sched.h>
extern struct sched_class *policies[];
void policy_hint(struct proc_struct *p, unsigned burst, unsigned deadline);
#endif
