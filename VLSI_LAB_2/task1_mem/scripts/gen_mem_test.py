#!/usr/bin/env python3
"""Read the test spreadsheet (.xlsx or .csv) and write SystemVerilog test cases.

Usage:  python3 scripts/gen_mem_test.py [spreadsheet] [output.sv]
Columns: ID, W/R (1 = write, 0 = read), Addr[2:0] (hex), Data[7:0] (hex; expected data for a read).
Only the standard library is used (no openpyxl needed).
"""
import csv
import os
import re
import sys
import zipfile
import xml.etree.ElementTree as ET

BASE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
NS = {"m": "http://schemas.openxmlformats.org/spreadsheetml/2006/main"}


def read_xlsx(path):
    """First sheet as a list of rows of strings."""
    with zipfile.ZipFile(path) as z:
        shared = []
        if "xl/sharedStrings.xml" in z.namelist():
            for si in ET.fromstring(z.read("xl/sharedStrings.xml")).findall("m:si", NS):
                shared.append("".join(t.text or "" for t in si.iter("{%s}t" % NS["m"])))
        sheet = ET.fromstring(z.read("xl/worksheets/sheet1.xml"))
    rows = []
    for row in sheet.iter("{%s}row" % NS["m"]):
        cells = {}
        for c in row.findall("m:c", NS):
            col = 0
            for ch in re.match(r"[A-Z]+", c.get("r")).group():
                col = col * 26 + ord(ch) - 64
            v = c.find("m:v", NS)
            if c.get("t") == "inlineStr":
                text = "".join(t.text or "" for t in c.iter("{%s}t" % NS["m"]))
            elif v is None:
                text = ""
            elif c.get("t") == "s":
                text = shared[int(v.text)]
            else:
                text = v.text
            cells[col] = text
        rows.append([cells.get(i, "") for i in range(1, 5)])
    return rows


def read_csv(path):
    with open(path, newline="", encoding="utf-8-sig") as f:
        return list(csv.reader(f))


def main():
    src = sys.argv[1] if len(sys.argv) > 1 else os.path.join(BASE, "testdata", "mem_test_data.csv")
    dst = sys.argv[2] if len(sys.argv) > 2 else os.path.join(BASE, "include", "mem_test_cases.sv")
    rows = read_xlsx(src) if src.lower().endswith(".xlsx") else read_csv(src)
    out = []
    for n, row in enumerate(rows, 1):
        cell = [c.strip() for c in row] + [""] * 4
        if not re.match(r"^\d+$", cell[0]) or cell[1] == "":
            continue                              # header or empty line
        tid, wr = int(cell[0]), cell[1]
        try:
            addr, data = int(cell[2], 16), int(cell[3], 16)
        except ValueError:
            sys.exit("line %d (ID %d): Addr/Data is not hex" % (n, tid))
        if wr not in ("0", "1") or not 0 <= addr <= 7 or not 0 <= data <= 0xFF:
            sys.exit("line %d (ID %d): value out of range" % (n, tid))
        out.append("// @ID=%d" % tid)
        out.append("%s(.addr(3'h%x),.data(8'h%02x));" % ("mem_write" if wr == "1" else "mem_read", addr, data))
    if not out:
        sys.exit("no test case found in " + src)
    with open(dst, "w", newline="\n") as f:
        f.write("// Generated from the test spreadsheet by gen_mem_test - do not edit\n")
        f.write("\n".join(out) + "\n")
    print("%s: %d test cases" % (dst, len(out) // 2))


if __name__ == "__main__":
    main()
