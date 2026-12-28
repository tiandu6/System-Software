"""Validate the real per-tick trace, then compute job and workload metrics."""
import csv
from statistics import mean

MODES = ("RR1 RR5 RR10 FIFO SJF LJF HRRN PRIORITY SRTF LRTF PPRIO AGING "
         "EDF LLF WRR LOTTERY STRIDE MLQ MLFQ LCFS LAS RANDOM NEDF").split()
IDS = "ABCDE"

def check(condition, message):
    if not condition:
        raise ValueError(message)

def write_csv(path, rows):
    with path.open("w", newline="", encoding="utf-8") as f:
        writer = csv.DictWriter(f, fieldnames=list(rows[0]))
        writer.writeheader()
        writer.writerows(rows)

def validate(traces, cases):
    check(set(traces) == {(m, c) for m in MODES for c in cases}, "incomplete matrix")
    for (mode, name), trace in traces.items():
        jobs = cases[name]
        check(set(trace) == set(IDS), (mode, name, "invalid jobs"))
        for label, (arrival, burst, _, _) in zip(IDS, jobs):
            check(trace.count(label) == burst and trace.index(label) >= arrival,
                  (mode, name, label, "arrival/service"))
            if mode in ("FIFO","SJF","LJF","HRRN","PRIORITY","LCFS","NEDF"):
                check(label * burst in trace, (mode, name, "unexpected preemption"))
        # Validate decisions independently of the kernel's list order on ties.
        left = [j[1] for j in jobs]
        for t, label in enumerate(trace):
            idx = IDS.index(label)
            ready = [i for i, j in enumerate(jobs) if j[0] <= t and left[i]]
            if not t or label != trace[t-1] or mode in ("SRTF","LRTF","PPRIO","EDF","LLF","LAS"):
                keys = {
                    "SJF": lambda i: left[i], "SRTF": lambda i: left[i],
                    "LJF": lambda i: -left[i], "LRTF": lambda i: -left[i],
                    "PRIORITY": lambda i: -jobs[i][2], "PPRIO": lambda i: -jobs[i][2],
                    "HRRN": lambda i: -(t-jobs[i][0])/left[i],
                    "EDF": lambda i: jobs[i][3], "LLF": lambda i: jobs[i][3]-left[i],
                    "FIFO": lambda i: (jobs[i][0], i),
                    "LCFS": lambda i: (-jobs[i][0], -i),
                    "LAS": lambda i: jobs[i][1]-left[i],
                    "NEDF": lambda i: jobs[i][3],
                }
                if mode in keys:
                    key = keys[mode]
                    check(key(idx) == min(map(key, ready)), (mode, name, t, "wrong choice"))
            left[idx] -= 1
    check(traces["RR1","equal"] == IDS * 6, "RR1")
    check(traces["RR5","equal"] == "".join(i*5 for i in IDS) + IDS, "RR5")
    check(traces["RR10","equal"] == "".join(i*6 for i in IDS), "RR10")
    check(traces["WRR","weights"].startswith("ABBCCCDDDDEEEEE"), "WRR")
    check(traces["MLFQ","equal"].startswith("ABCDEAABBCCDDEE"), "MLFQ")
    check(traces["MLQ","weights"].startswith("CCDDEE"), "MLQ")
    check(traces["STRIDE","weights"][:5] == IDS, "Stride")
    check(traces["AGING","aging"].index("A") < traces["PRIORITY","aging"].index("A"),
          "aging did not improve A's response")

def analyze(out, cases):
    raw = (out / "qemu.log").read_text()
    check("BENCH PASS" in raw and "init check memory pass." in raw and "panic" not in raw,
          "incomplete kernel run")
    traces = {}
    for line in raw.splitlines():
        if line.startswith("TRACE "):
            _, mode, name, trace = line.split()
            check((mode, name) not in traces, "duplicate trace")
            traces[mode, name] = trace
    validate(traces, cases)
    details, summary, shares = [], [], []
    for (mode, name), trace in traces.items():
        rows = []
        for label, (arrival, burst, weight, deadline) in zip(IDS, cases[name]):
            start, finish = trace.index(label), trace.rindex(label)+1
            turn = finish - arrival
            rows.append(dict(policy=mode, case=name, job=label, arrival=arrival,
                             burst=burst, weight=weight, deadline=deadline, start=start,
                             finish=finish, response=start-arrival, turnaround=turn,
                             wait=turn-burst, slowdown=turn/burst, missed=int(finish>deadline),
                             tardiness=max(0,finish-deadline)))
        details.extend(rows)
        summary.append(dict(policy=mode, case=name,
                            **{k:round(mean(r[k] for r in rows), 4)
                               for k in ("response","turnaround","wait","slowdown")},
                            max_wait=max(r["wait"] for r in rows),
                            switches=sum(a!=b for a,b in zip(trace,trace[1:])),
                            misses=sum(r["missed"] for r in rows),
                            tardiness=sum(r["tardiness"] for r in rows)))
        if name == "weights":
            counts = [trace[:15].count(i) for i in IDS]
            error = sum(abs(n-r["weight"]) for n,r in zip(counts,rows))/30
            shares.append(dict(policy=mode, **dict(zip(IDS,counts)),
                               equal_jain=round(225/(5*sum(n*n for n in counts)),4),
                               weighted_TV=round(error,4)))
    write_csv(out/"jobs.csv", details)
    write_csv(out/"metrics.csv", summary)
    write_csv(out/"shares.csv", shares)
    print("Time in ticks. Misses count jobs finishing after their deadline.")
    print("Policy    Convoy wait  Stagger resp  Equal switches  Conflict misses")
    index = {(r["policy"], r["case"]): r for r in summary}
    for m in MODES:
        print(f"{m:<10}{index[m,'convoy']['wait']:11.1f}"
              f"{index[m,'stagger']['response']:14.1f}"
              f"{index[m,'equal']['switches']:16d}{index[m,'conflict']['misses']:17d}")
    print(f"PASS: {len(summary)} schedules, {len(details)} jobs, {sum(map(len,traces.values()))} ticks")
