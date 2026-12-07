#include <cow_test.h>
#include <error.h>
#include <kmalloc.h>
#include <pmm.h>
#include <proc.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>
#include <vmm.h>

static const uintptr_t ro = USERBASE;
static const uintptr_t lo = USERBASE + PGSIZE;
static const uintptr_t hi = USERBASE + 2 * PTSIZE;
static unsigned events;

// Only linked into the single-hart test kernel. No user pointers are accepted.
int cow_test_event(uint64_t args[])
{
    events |= args[0] & 3;
    return events;
}

static struct mm_struct *empty_mm(void)
{
    struct mm_struct *mm = mm_create();
    struct Page *root = alloc_page();
    assert(mm && root);
    mm->pgdir = page2kva(root);
    memcpy(mm->pgdir, boot_pgdir_va, PGSIZE);
    return mm;
}

static void drop_mm(struct mm_struct *mm)
{
    exit_mmap(mm);
    free_page(kva2page(mm->pgdir));
    mm_destroy(mm);
}

static pte_t entry(struct mm_struct *mm, uintptr_t addr)
{
    pte_t *pte = get_pte(mm->pgdir, addr, 0);
    assert(pte && (*pte & PTE_V));
    return *pte;
}

static struct Page *at(struct mm_struct *mm, uintptr_t addr)
{
    return pte2page(entry(mm, addr));
}

static unsigned char *bytes(struct mm_struct *mm, uintptr_t addr)
{
    return (unsigned char *)page2kva(at(mm, addr)) + PGOFF(addr);
}

static void duplicate(struct mm_struct *dst, struct mm_struct *src)
{
    lock_mm(src);
    assert(dup_mmap(dst, src) == 0);
    unlock_mm(src);
}

static const struct pmm_manager *original;
static struct pmm_manager limited;
static struct Page *watch;
static int budget;

// Fail the next allocation either after the budget or after fork has
// installed its first shared leaf. The real free/refcount paths still run.
static struct Page *limited_alloc(size_t n)
{
    if (watch != NULL ? page_ref(watch) > 1 : budget-- == 0)
        return NULL;
    return original->alloc_pages(n);
}

static void limit_alloc(int allowed, struct Page *installed)
{
    original = pmm_manager;
    limited = *original;
    limited.alloc_pages = limited_alloc;
    watch = installed;
    budget = allowed;
    pmm_manager = &limited;
}

static int shared_worker(void *arg)
{
    assert(current->mm == arg && mm_count(current->mm) == 2);
    unsigned char value = 19;
    assert(copy_to_user(current->mm, (void *)lo, &value, 1));
    return 0;
}

void cow_kernel_tests(void)
{
    size_t baseline = nr_free_pages();
    struct mm_struct *a = empty_mm(), *b = empty_mm(), *c = empty_mm();
    assert(mm_map(a, lo, hi + PGSIZE - lo, VM_READ | VM_WRITE, NULL) == 0);
    assert(mm_map(a, ro, PGSIZE, VM_READ, NULL) == 0);
    uint32_t flags = PTE_U | PTE_R | PTE_W | PTE_A | PTE_D;
    struct Page *old = pgdir_alloc_page(a->pgdir, lo, flags);
    assert(old && pgdir_alloc_page(a->pgdir, lo + PGSIZE, flags));
    assert(pgdir_alloc_page(a->pgdir, hi, flags));
    assert(pgdir_alloc_page(a->pgdir, ro, PTE_U | PTE_R));
    memset(bytes(a, lo), 0x35, PGSIZE);
    memset(bytes(a, lo + PGSIZE), 0x26, PGSIZE);
    *bytes(a, ro) = 44;

    assert(current->mm == NULL);
    mm_count_inc(a);
    current->mm = a;
    current->pgdir = PADDR(a->pgdir);
    lsatp(current->pgdir);
    flush_tlb();
    int pid = kernel_thread(shared_worker, a, CLONE_VM);
    assert(pid > 0 && do_wait(pid, NULL) == 0);
    assert(*bytes(a, lo) == 19 && mm_count(a) == 1);

    size_t before = nr_free_pages();
    bool intr;
    local_intr_save(intr);
    limit_alloc(0, old);
    int ret = do_fork(0, 0, current->tf);
    pmm_manager = original;
    local_intr_restore(intr);
    assert(ret == -E_NO_MEM && current->cptr == NULL && nr_free_pages() == before);
    assert(page_ref(old) == 1 && (entry(a, lo) & (PTE_COW | PTE_W)) == PTE_COW);
    assert(cow_store_fault(a, lo) == 0 && at(a, lo) == old && *bytes(a, lo) == 19);

    duplicate(b, a);
    // The fresh root existed before the measurement. Exactly three lower
    // tables cover the two populated PT regions; no user data page was allocated.
    assert(before - nr_free_pages() == 3);
    assert(b->map_count == 2 && find_vma(b, lo) != find_vma(a, lo));
    assert(entry(a, lo) == entry(b, lo) && at(b, lo) == old && page_ref(old) == 2);
    assert((entry(b, lo) & PTE_FLAGS_MASK) == ((flags & ~PTE_W) | PTE_COW | PTE_V));
    assert(at(a, ro) == at(b, ro) && !(entry(b, ro) & (PTE_COW | PTE_W)));
    assert(get_page(b->pgdir, USERBASE + PTSIZE, NULL) == NULL && at(a, hi) == at(b, hi));

    duplicate(c, b);
    assert(page_ref(old) == 3 && entry(c, lo) == entry(b, lo));
    pte_t saved = entry(c, lo);
    local_intr_save(intr);
    limit_alloc(0, NULL);
    ret = cow_store_fault(c, lo);
    pmm_manager = original;
    local_intr_restore(intr);
    assert(ret == -E_NO_MEM && entry(c, lo) == saved && page_ref(old) == 3);
    assert(*bytes(c, lo) == 19 && bytes(c, lo)[1] == 0x35);

    unsigned char pair[] = {91, 92};
    uintptr_t edge = lo + PGSIZE - 1;
    // The second COW split fails; even the first byte must remain unchanged.
    local_intr_save(intr);
    limit_alloc(1, NULL);
    bool wrote = copy_to_user(c, (void *)edge, pair, sizeof(pair));
    pmm_manager = original;
    local_intr_restore(intr);
    assert(!wrote && *bytes(c, edge) == 0x35 && *bytes(c, edge + 1) == 0x26);
    struct Page *private = at(c, lo);
    assert(private != old && page_ref(old) == 2);
    for (size_t i = 0; i < PGSIZE; i++)
        assert(bytes(c, lo)[i] == bytes(a, lo)[i]);
    assert(at(c, lo + PGSIZE) == at(a, lo + PGSIZE));
    assert(copy_to_user(c, (void *)edge, pair, sizeof(pair)));
    before = nr_free_pages();
    assert(copy_to_user(c, (void *)edge, pair, sizeof(pair)) && before == nr_free_pages());
    assert(at(c, lo) == private && at(c, lo + PGSIZE) != at(a, lo + PGSIZE));
    assert(*bytes(c, edge) == 91 && *bytes(c, edge + 1) == 92);
    assert(*bytes(a, edge) == 0x35 && *bytes(a, edge + 1) == 0x26);
    assert(at(a, hi) == at(c, hi));

    // Earlier VMA approval becomes stale: replace the target leaf with a
    // genuinely read-only mapping. Commit must consult the current PTE.
    assert(user_mem_check(c, lo, 1, 1));
    assert(page_insert(c->pgdir, at(a, ro), lo, PTE_U | PTE_R) == 0);
    assert(!copy_to_user(c, (void *)lo, pair, 1) && *bytes(a, ro) == 44);
    assert(cow_store_fault(c, lo) == -E_INVAL && !(entry(c, lo) & PTE_W));
    assert(!copy_to_user(c, (void *)ro, pair, 1));
    assert(!copy_to_user(c, (void *)(uintptr_t)-2, pair, 4));

    drop_mm(b);
    assert(page_ref(old) == 1);
    before = nr_free_pages();
    assert(cow_store_fault(a, lo) == 0 && at(a, lo) == old && before == nr_free_pages());
    assert((entry(a, lo) & (PTE_W | PTE_COW)) == PTE_W);
    drop_mm(c);
    assert(cow_store_fault(a, ro) == -E_INVAL && page_ref(at(a, ro)) == 1);
    // Reverse the exit order: the child keeps its mapping after its parent exits.
    struct mm_struct *survivor = empty_mm();
    duplicate(survivor, a);
    current->mm = NULL;
    current->pgdir = boot_pgdir_pa;
    lsatp(boot_pgdir_pa);
    flush_tlb();
    assert(mm_count_dec(a) == 0);
    drop_mm(a);
    assert(at(survivor, lo) == old && page_ref(old) == 1);
    local_intr_save(intr);
    limit_alloc(0, NULL);
    ret = cow_store_fault(survivor, lo);
    pmm_manager = original;
    local_intr_restore(intr);
    assert(ret == 0 && at(survivor, lo) == old && *bytes(survivor, lo) == 19);
    drop_mm(survivor);
    assert(nr_free_pages() == baseline);
    cprintf("COW kernel PASS\n");
}
