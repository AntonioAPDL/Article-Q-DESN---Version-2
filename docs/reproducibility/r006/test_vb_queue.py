import json
import socket
import tempfile
import time
import unittest
from pathlib import Path

from vb_queue import read_release, sha, slots, verified_blocks


class Admission(unittest.TestCase):
    def test_completion(self):
        with tempfile.TemporaryDirectory() as tmp:
            dest = Path(tmp)
            for i in range(1, 34):
                block = dest / f"block{i:02d}.rds"
                block.write_bytes(b"synthetic")
                block.with_suffix(".rds.sha").write_text(sha(block)+"\n")
                self.assertEqual(verified_blocks(dest, 1), i == 1)
            self.assertTrue(verified_blocks(dest, 33))
            block.write_bytes(b"changed")
            self.assertFalse(verified_blocks(dest, 33))
            block.unlink()
            self.assertFalse(verified_blocks(dest, 33))

    def test_siblings_and_reserves(self):
        a = dict(host="a", boot="b", time=0, ram=300, disk=170,
                 iowait=.01, inodes=300000, free=list(range(15)))
        b = dict(a, time=121, free=list(range(3,18)))
        self.assertEqual(slots(a,b,{}), [11,12,13,14])
        self.assertEqual(slots(a,b,{11: True}), [12,13,14])
        for change in (dict(time=119),dict(time=361),dict(free=list(range(8))),
                       dict(ram=120),dict(disk=125),dict(iowait=.1)):
            self.assertEqual(slots(a,dict(b,**change),{}), [])

    def test_stage(self):
        with tempfile.TemporaryDirectory() as tmp:
            run = Path(tmp)
            path = run / "release.csv"
            header = "id,key,scope,host,observer,expires,last\n"
            row = ("1,dynamic/normal/500/dqlm/0.05/vb,VB_ISSUE_ONLY,"
                   f"{socket.gethostname()},observer,{int(time.time())+600},1\n")

            def load(content):
                path.write_text(header+content)
                return read_release(run,sha(path))

            self.assertEqual(len(load(row)),1)
            with self.assertRaises(RuntimeError):
                read_release(run,"invalid")
            for bad in (row+row,row.replace("vb,","mcmc,"),row.replace("VB_ISSUE_ONLY","NO_TEST"),
                        row.rsplit(",",2)[0]+",0,1\n"):
                with self.assertRaises(RuntimeError):
                    load(bad)
            full = row[:-2]+"33\n"
            with self.assertRaises(FileNotFoundError):
                load(full)
            block = run / "1/block01.rds"
            block.parent.mkdir()
            block.write_bytes(b"synthetic")
            Path(str(block)+".sha").write_text(sha(block))
            review = dict(decision="ACCEPT", id=1, block_sha=sha(block), release=sha(path))
            (run/"first_review.json").write_text(json.dumps(review))
            self.assertEqual(len(load(full)),1)
            block.write_bytes(b"altered")
            with self.assertRaises(RuntimeError):
                load(full)


if __name__ == "__main__":
    unittest.main()
