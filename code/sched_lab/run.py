"""Run on Ubuntu/WSL with Python 3, RISC-V GCC and QEMU."""
import argparse
import shutil
import subprocess
import tempfile
from pathlib import Path

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent
# Five jobs A..E. Each tuple is (arrival, service, weight, absolute deadline).
CASES = {
    "convoy": [(0,14,1,30),(0,2,1,5),(0,1,1,6),(0,4,1,12),(0,3,1,16)],
    "stagger": [(0,13,1,30),(2,4,2,12),(3,1,5,5),(5,3,3,11),(8,2,4,14)],
    "weights": [(0,16,w,80) for w in range(1,6)],
    "urgent": [(0,7,5,25),(0,4,1,6),(2,3,2,9),(4,2,3,7),(6,5,4,15)],
    "aging": [(0,9,1,18),(0,8,5,32),(3,5,5,18),(7,6,4,25),(10,4,5,21)],
    "equal": [(0,6,1,30)] * 5,
    "conflict": [(0,3,1,20),(0,7,1,10),(1,2,1,3),(3,1,1,16),(4,2,1,19)],
}

def replace_once(path, old, new):
    src = path.read_text()
    if src.count(old) != 1:
        raise RuntimeError(f"Unexpected hook in {path}: {old}")
    path.write_text(src.replace(old, new))

def prepare(tmp):
    for name in ("kern", "tools", "libs", "user"):
        shutil.copytree(ROOT / name, tmp / name)
    shutil.copy(ROOT / "Makefile", tmp)
    sched = tmp / "kern/schedule"
    for name in ("policies.c", "policies.h", "bench.inc"):
        shutil.copy(HERE / name, sched)
    rows = []
    for name, jobs in CASES.items():
        data = ",".join("{" + ",".join(map(str, job)) + "}" for job in jobs)
        rows.append('{"' + name + '",{' + data + '}}')
    size = max(sum(j[1] for j in jobs) for jobs in CASES.values())
    (sched / "cases.h").write_text(
        f"#define NJOB 5\n#define TRACE_SIZE {size}\n"
        "struct job { unsigned arrival, burst, weight, deadline; };\n"
        "struct workload { const char *name; struct job job[NJOB]; };\n"
        "static const struct workload cases[] = {\n" + ",\n".join(rows) + "\n};\n")
    hook = sched / "sched.c"
    replace_once(hook, "void sched_class_proc_tick(",
                 "static void bench_clock(struct proc_struct *p);\nvoid sched_class_proc_tick(")
    replace_once(hook, "sched_class->proc_tick(rq, proc);",
                 "bench_clock(proc);\n        sched_class->proc_tick(rq, proc);")
    with hook.open("a") as f:
        f.write('\n#include "bench.inc"\n')
    replace_once(tmp / "kern/process/proc.c", "user_main(void *arg)\n{",
                 "user_main(void *arg)\n{\n    extern int bench_main(void);\n    return bench_main();")

def run(out):
    with tempfile.TemporaryDirectory(prefix="ucore-policies-") as d:
        tmp = Path(d)
        prepare(tmp)
        prefix = "riscv64-unknown-elf-" if shutil.which("riscv64-unknown-elf-gcc") else "riscv64-linux-gnu-"
        cmd = ["make","-j4","GCCPREFIX="+prefix,"CC="+prefix+"gcc -fno-pie"]
        build = subprocess.run(cmd, cwd=tmp, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
        if build.returncode:
            print(build.stdout.decode(errors="replace"))
            build.check_returncode()
        cmd = ["timeout","150","qemu-system-riscv64","-machine","virt","-nographic",
               "-bios","default","-device","loader,file=bin/ucore.img,addr=0x80200000",
               "-monitor","null","-no-reboot"]
        with (out / "qemu.log").open("w") as log:
            with subprocess.Popen(cmd, cwd=tmp, stdout=subprocess.PIPE,
                                  stderr=subprocess.STDOUT, text=True) as proc:
                for line in proc.stdout:
                    log.write(line)
                    log.flush()
                    if line.startswith(("TRACE", "BENCH", "kernel panic", "init check")):
                        print(line.strip(), flush=True)
                    if "kernel panic" in line:
                        proc.terminate()
                if proc.wait():
                    raise RuntimeError("QEMU failed; see qemu.log")

if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--out", type=Path, default=HERE / "results")
    parser.add_argument("--analyze-only", action="store_true")
    args = parser.parse_args()
    args.out.mkdir(parents=True, exist_ok=True)
    if not args.analyze_only:
        run(args.out)
    from analyze import analyze
    analyze(args.out, CASES)
