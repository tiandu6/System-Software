"""Run the COW fixtures in a fresh build without reusing grading objects."""
import os
from pathlib import Path
import shutil
import subprocess
import tempfile

tools = Path(__file__).resolve().parent
root = tools.parents[1]
with tempfile.TemporaryDirectory(prefix="ucore-cow-") as temp:
    build = Path(temp) / "code"
    shutil.copytree(root, build, ignore=shutil.ignore_patterns(".git", "obj", "bin"))
    shutil.copy(tools / "kernel.c", build / "kern/mm/cow_checks.c")
    shutil.copy(tools / "user.c", build / "user/cowtest.c")
    subprocess.run(["make", "-j4", "COW_TEST=1", "build-cowtest"], cwd=build, check=True)
    run = subprocess.run(
        [os.environ.get("QEMU", "qemu-system-riscv64"), "-machine", "virt",
         "-bios", "default", "-nographic", "-device",
         "loader,file=bin/ucore.img,addr=0x80200000"],
        cwd=build, stdin=subprocess.DEVNULL, stdout=subprocess.PIPE,
        stderr=subprocess.STDOUT, timeout=60, check=True,
    )
    output = run.stdout.decode(errors="replace")
    print(output)
    for marker in ["COW kernel PASS", "COW user PASS", "init check memory pass."]:
        if marker not in output.splitlines():
            raise SystemExit("Missing result: " + marker)
