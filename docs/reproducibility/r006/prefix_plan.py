"""Make a non-executable schedule from the verified configuration inventory."""
import csv
import sys
from collections import Counter
from pathlib import Path


def schedule():
    data = Path(__file__).resolve().parent / "data"
    with (data / "dynamic_map.csv").open() as stream:
        routes = list(csv.DictReader(stream))
    assert len(routes) == len({r["key"] for r in routes}) == 168
    for row in routes:
        _, family, size, model, level, method = row["key"].split("/")
        assert row["permission"] == "NO_TEST"
        if not row["initial_receipt"]:
            assert method == "mcmc" and model == "exdqlm"
            continue
        n = int(size)
        assert n in (500, 1300)
        assert len(row["initial_receipt"].split(";")) == (1 if method == "vb" else 3)
        for i in range(33):
            cutoff = 9000 + 30*i
            yield dict(key=row["key"], method=method, block=i+1, first=9001-n,
                       source_first=11001-n, cutoff=cutoff, length=n+30*i,
                       target_first=cutoff+1, target_last=cutoff+30,
                       fit_tasks=(1 if method == "vb" else 3) if i else 0,
                       dependency=("verified initial" if not i else
                                   "prefix VB" if method == "mcmc" else "fresh prefix"),
                       permission="NO_TEST")


if __name__ == "__main__":
    if not __debug__:
        raise RuntimeError("Assertions required")
    rows = list(schedule())
    keys = {(r["key"], r["block"]) for r in rows}
    assert len(rows) == len(keys) == 126*33
    assert Counter(r["method"] for r in rows if r["fit_tasks"]) == {"vb": 2688, "mcmc": 1344}
    assert sum(r["fit_tasks"] for r in rows) == 6720
    assert all((r["key"].removesuffix("mcmc")+"vb", r["block"]) in keys
               for r in rows if r["method"] == "mcmc")
    writer = csv.DictWriter(sys.stdout, fieldnames=rows[0], lineterminator="\n")
    writer.writeheader()
    writer.writerows(rows)
