"""
驗證 build_food_ref.py 產出的 frontend/assets/data/food_ref.json
是否忠實反映 data/20_2.csv。

檢查項目:
  1. 隨機抽 5 筆樣品，逐欄把 JSON 數值和 CSV 原始「每100克含量」比對
  2. 掃全部 2180 筆：找出 JSON 為 null 但 CSV 其實有值的欄位 (代表 mapping 漏掉)
     並反向檢查 JSON 有值但 CSV 沒有的情形

用法:
    python tools/import_nutrition/verify.py [--seed N] [--samples K]
"""

import argparse
import json
import math
import os
import random

import pandas as pd

HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", ".."))
CSV_PATH = os.path.join(REPO, "data", "20_2.csv").replace("\\", "/")
JSON_PATH = os.path.join(REPO, "frontend", "assets", "data", "food_ref.json").replace("\\", "/")

ANALYTE_MAP = {
    "熱量": "calories",
    "粗蛋白": "protein",
    "粗脂肪": "fat",
    "總碳水化合物": "carbs",
    "膳食纖維": "fiber",
    "鈉": "sodium",
    "水分": "water",
}


def _num(raw):
    if raw is None or (isinstance(raw, float) and math.isnan(raw)):
        return None
    s = str(raw).strip()
    return None if s == "" else float(s)


def expected_from_raw(field, raw):
    """套用和 build_food_ref.py 相同的轉換規則。"""
    v = _num(raw)
    if v is None:
        return None
    return int(round(v)) if field == "calories" else round(v, 4)


def load():
    df = pd.read_csv(CSV_PATH, encoding="utf-8-sig", dtype=str)
    df.columns = [c.strip() for c in df.columns]
    with open(JSON_PATH, encoding="utf-8") as f:
        recs = json.load(f)
    return df, {r["ref_code"]: r for r in recs}


def build_lookup(df):
    """(整合編號, 分析項) -> 原始「每100克含量」字串。"""
    sub = df[df["分析項"].isin(ANALYTE_MAP)]
    lut = {}
    for code, analyte, raw in zip(sub["整合編號"], sub["分析項"], sub["每100克含量"]):
        lut[(code, analyte)] = raw
    return lut


def check_random_samples(df, recs, lut, k, seed):
    rng = random.Random(seed)
    codes = rng.sample(sorted(recs), k)
    print("=" * 70)
    print(f"檢查 1：隨機抽 {k} 筆，JSON vs CSV 逐欄比對  (seed={seed})")
    print("=" * 70)
    all_ok = True
    for code in codes:
        rec = recs[code]
        print(f"\n樣品 {code}  {rec['name']}  ({rec.get('category')})")
        for analyte, field in ANALYTE_MAP.items():
            raw = lut.get((code, analyte))
            exp = expected_from_raw(field, raw)
            got = rec[field]
            ok = exp == got
            all_ok &= ok
            raw_disp = "—" if raw is None or (isinstance(raw, float) and math.isnan(raw)) else repr(str(raw).strip())
            flag = "OK " if ok else "!! 不一致"
            print(f"  {flag}  {field:9s} CSV原始={raw_disp:>12}  期望={exp!s:>10}  JSON={got!s:>10}")
    print("\n檢查 1 結果:", "全部一致 ✅" if all_ok else "有不一致 ❌")
    return all_ok


def check_missing_mapping(df, recs, lut):
    print("\n" + "=" * 70)
    print("檢查 2：JSON null 但 CSV 有值 (mapping 漏掉) / 反向不一致")
    print("=" * 70)

    missing = []       # JSON null，CSV 有值
    extra = []         # JSON 有值，CSV 無值
    mismatch = []      # 兩邊都有值但不相等

    for code, rec in recs.items():
        for analyte, field in ANALYTE_MAP.items():
            raw = lut.get((code, analyte))
            exp = expected_from_raw(field, raw)
            got = rec[field]
            if got is None and exp is not None:
                missing.append((code, rec["name"], field, exp))
            elif got is not None and exp is None:
                extra.append((code, rec["name"], field, got))
            elif exp is not None and got is not None and exp != got:
                mismatch.append((code, rec["name"], field, exp, got))

    def dump(title, rows, fmt):
        print(f"\n{title}: {len(rows)} 筆")
        for r in rows[:15]:
            print("   ", fmt(r))
        if len(rows) > 15:
            print(f"    ... 其餘 {len(rows) - 15} 筆略")

    dump("JSON null 但 CSV 有值 (漏 mapping)", missing,
         lambda r: f"{r[0]} {r[1]} -> {r[2]} 應為 {r[3]}")
    dump("JSON 有值 但 CSV 無值 (多出來)", extra,
         lambda r: f"{r[0]} {r[1]} -> {r[2]} = {r[3]}")
    dump("兩邊都有值但不相等", mismatch,
         lambda r: f"{r[0]} {r[1]} -> {r[2]} CSV={r[3]} JSON={r[4]}")

    # 額外：CSV 裡的樣品數 vs JSON 樣品數
    csv_codes = set(df["整合編號"].dropna())
    json_codes = set(recs)
    print(f"\n樣品數: CSV={len(csv_codes)}  JSON={len(json_codes)}  "
          f"只在CSV={len(csv_codes - json_codes)}  只在JSON={len(json_codes - csv_codes)}")

    ok = not missing and not extra and not mismatch and csv_codes == json_codes
    print("\n檢查 2 結果:", "無漏接、無不一致 ✅" if ok else "發現問題 ❌")
    return ok


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--seed", type=int, default=20250909)
    ap.add_argument("--samples", type=int, default=5)
    args = ap.parse_args()

    df, recs = load()
    lut = build_lookup(df)

    ok1 = check_random_samples(df, recs, lut, args.samples, args.seed)
    ok2 = check_missing_mapping(df, recs, lut)

    print("\n" + "=" * 70)
    print("總結:", "全部通過 ✅" if (ok1 and ok2) else "請看上面標記的問題 ❌")


if __name__ == "__main__":
    main()
