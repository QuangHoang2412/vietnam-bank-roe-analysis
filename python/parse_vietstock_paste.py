"""
Doc cac file .txt copy tu VietstockFinance (Ctrl+A, Ctrl+C trang Tai chinh,
ky = Nam) va chuyen thanh bang dai (long format) de nap vao PostgreSQL.

Chay trong thu muc du an:
    python python/parse_vietstock_paste.py
Ket qua: data/clean/vietstock_long.csv  va  data/clean/parse_report.csv
"""
import csv
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
PASTE = ROOT / "data" / "paste"
OUT = ROOT / "data" / "clean"
N_PERIODS = 5  # tai khoan mien phi hien 5 ky gan nhat
HEADER = re.compile(r"^(Kết quả kinh doanh|Báo cáo tình hình tài chính) - (\w+) \((.+?)\)")
META = {"Giai đoạn", "Hợp nhất", "Kiểm toán", "Công ty kiểm toán", "Ý kiến kiểm toán"}


FALLBACK_ROWS = []


def split_cells(text: str):
    """Tach 5 o gia tri cua mot dong.
    Cach 1: lay moi token (tach theo tab va xuong dong), bo dong % va dau '-'
    (o YoY trong). Neu ra dung 5 gia tri -> dung.
    Cach 2 (khi co o trong): tach theo tab, lay 5 o cuoi, dong dau moi o."""
    tokens = [t.strip() for t in re.split(r"[\t\n]", text)]
    vals = [t for t in tokens if t and not t.endswith("%") and t != "-"]
    if len(vals) == N_PERIODS:
        return vals
    FALLBACK_ROWS.append(text)
    return [c.split("\n")[0] for c in text.split("\t")[-N_PERIODS:]]


def to_number(cell: str):
    """'1,414,986' -> 1414986.0 ; '(12)' -> -12 ; '' -> None. Bo dong % YoY."""
    v = cell.split("\n")[0].strip()
    if v in ("", "-"):
        return None
    neg = v.startswith("(") and v.endswith(")")
    v = v.strip("()").replace(",", "")
    try:
        x = float(v)
    except ValueError:
        return None
    return -x if neg else x


def is_label_start(body, j):
    nxt = body[j + 1].strip() if j + 1 < len(body) else ""
    nxt2 = body[j + 2].strip() if j + 2 < len(body) else ""
    return nxt == "i" or (nxt == "% YoY" and nxt2 == "i")


def parse_file(path: Path):
    lines = path.read_text(encoding="utf-8-sig").replace("\r\n", "\n").split("\n")
    h = next(i for i, l in enumerate(lines) if HEADER.match(l))
    m = HEADER.match(lines[h])
    report = "KQKD" if m.group(1).startswith("Kết") else "CDKT"
    symbol, unit = m.group(2), m.group(3)
    periods = [p.strip() for p in lines[h].split("\t") if p.strip()][1:]
    periods = periods[-N_PERIODS:]
    end = next(i for i, l in enumerate(lines) if l.startswith("* Vietstock"))
    body = lines[h + 1:end]

    rows, meta, order, i = [], {}, 0, 0
    while i < len(body):
        if not is_label_start(body, i):
            i += 1
            continue
        raw_label = body[i].split("\t")[0]
        j = i + (2 if body[i + 1].strip() == "i" else 3)
        block = []
        while j < len(body) and not is_label_start(body, j):
            block.append(body[j])
            j += 1
        cells = split_cells("\n".join(block))
        label = raw_label.strip()
        if label in META:
            meta[label] = [c.split("\n")[0].strip() for c in cells]
        else:
            order += 1
            indent = len(raw_label) - len(raw_label.lstrip(" "))
            for p, c in zip(periods, cells):
                rows.append([symbol, report, order, indent, label, p, to_number(c), unit])
        i = j
    return symbol, report, periods, rows, meta


def main():
    files = sorted(PASTE.glob("*_*.txt"))
    if not files:
        sys.exit(f"Khong thay file trong {PASTE}")
    OUT.mkdir(parents=True, exist_ok=True)
    all_rows, report_rows = [], []
    for f in files:
        try:
            symbol, report, periods, rows, meta = parse_file(f)
        except StopIteration:
            print(f"[LOI] {f.name}: khong tim thay bang (da chon dung trang va Ctrl+A chua?)")
            report_rows.append([f.name, "", "", "", 0, "KHONG TIM THAY BANG"])
            continue
        expected = f.stem.split("_")
        warn = []
        if [symbol, report] != expected:
            warn.append(f"ten file {f.stem} nhung noi dung la {symbol}_{report}")
        if not all(p.isdigit() for p in periods):
            warn.append(f"ky khong phai NAM: {periods}")
        all_rows += rows
        report_rows.append([f.name, symbol, report, " ".join(periods), len(rows),
                            "; ".join(warn) or "OK",
                            " ".join(meta.get("Hợp nhất", [])),
                            " ".join(meta.get("Kiểm toán", []))])
        print(f"[{'OK' if not warn else 'CANH BAO'}] {f.name}: {len(rows)} o so lieu, ky {periods[0]}-{periods[-1]} {'; '.join(warn)}")

    with open(OUT / "vietstock_long.csv", "w", newline="", encoding="utf-8") as fh:
        w = csv.writer(fh)
        w.writerow(["symbol", "report", "line_order", "indent", "item", "period", "value", "unit"])
        w.writerows(all_rows)
    with open(OUT / "parse_report.csv", "w", newline="", encoding="utf-8") as fh:
        w = csv.writer(fh)
        w.writerow(["file", "symbol", "report", "periods", "cells", "status", "consolidated", "audited"])
        w.writerows(report_rows)
    print(f"So dong phai dung cach tach du phong (co o trong): {len(FALLBACK_ROWS)}")
    print(f"\nDa ghi {len(all_rows)} dong vao data/clean/vietstock_long.csv")


if __name__ == "__main__":
    main()
