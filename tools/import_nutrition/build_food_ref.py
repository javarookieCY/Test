"""
把 TFDA 食品營養成分資料庫 (data/20_2.csv, 長格式 226,720 列)
摺疊成每個樣品一列的寬格式，輸出成 frontend/assets/data/food_ref.json，
給 Flutter app 首次啟動時載入 food_ref 參考表。

用法:
    python tools/import_nutrition/build_food_ref.py

路徑一律用正斜線 / 或 raw string，避免 Windows 反斜線跳脫問題。
"""

import json
import math
import os

import pandas as pd

# --- 路徑 (正斜線寫法，Windows 也吃) ---
HERE = os.path.dirname(os.path.abspath(__file__))
REPO = os.path.abspath(os.path.join(HERE, "..", ".."))
CSV_PATH = os.path.join(REPO, "data", "20_2.csv").replace("\\", "/")
OUT_PATH = os.path.join(REPO, "frontend", "assets", "data", "food_ref.json").replace("\\", "/")

ENCODING = "utf-8-sig"  # 檔案是 UTF-8 with BOM

# 分析項 -> 目標欄位。calories 之後四捨五入成 int，其餘保留 float。
ANALYTE_MAP = {
    "熱量": "calories",
    "粗蛋白": "protein",
    "粗脂肪": "fat",
    "總碳水化合物": "carbs",
    "膳食纖維": "fiber",
    "鈉": "sodium",   # 單位 mg
    "水分": "water",   # 單位 g
}
NUM_FIELDS = list(ANALYTE_MAP.values())


def _num(raw):
    """把帶前導空白的字串轉成 float；空字串 / None / NaN -> None。"""
    if raw is None or (isinstance(raw, float) and math.isnan(raw)):
        return None
    s = str(raw).strip()
    if s == "":
        return None
    return float(s)


def _text(raw):
    """把可能是 NaN 的欄位轉成去空白字串；空 -> ''。"""
    if raw is None or (isinstance(raw, float) and math.isnan(raw)):
        return ""
    return str(raw).strip()


def load_csv():
    df = pd.read_csv(CSV_PATH, encoding=ENCODING, dtype=str)
    df.columns = [c.strip() for c in df.columns]  # 欄名保險起見去空白
    needed = {"整合編號", "樣品名稱", "俗名", "食品分類", "分析項", "每100克含量"}
    missing = needed - set(df.columns)
    if missing:
        raise SystemExit(f"CSV 缺少欄位: {missing}；實際欄位: {list(df.columns)}")
    return df


def build():
    df = load_csv()

    # 1. 每個樣品的基本欄位 (整合編號 -> 樣品名稱/俗名/食品分類 為 1:1)
    meta = (
        df.drop_duplicates("整合編號")
        .set_index("整合編號")[["樣品名稱", "俗名", "食品分類"]]
    )

    # 2. 摺疊營養素: 長格式 -> 寬格式
    sub = df[df["分析項"].isin(ANALYTE_MAP)].copy()
    sub["val"] = sub["每100克含量"].map(_num)
    wide = sub.pivot_table(
        index="整合編號", columns="分析項", values="val", aggfunc="first"
    )

    records = []
    for code, m in meta.iterrows():
        rec = {
            "ref_code": code,
            "name": _text(m["樣品名稱"]),
            "alias": (_text(m["俗名"]) or None),
            "category": (_text(m["食品分類"]) or None),
        }
        line = wide.loc[code] if code in wide.index else None
        for analyte, field in ANALYTE_MAP.items():
            v = None if line is None else line.get(analyte)
            if v is None or (isinstance(v, float) and math.isnan(v)):
                rec[field] = None
            elif field == "calories":
                rec[field] = int(round(v))  # 熱量四捨五入成整數
            else:
                rec[field] = round(float(v), 4)
        records.append(rec)

    records.sort(key=lambda d: d["ref_code"])

    os.makedirs(os.path.dirname(OUT_PATH), exist_ok=True)
    with open(OUT_PATH, "w", encoding="utf-8") as f:
        json.dump(records, f, ensure_ascii=False, indent=1)

    # --- 摘要 ---
    total = len(records)
    print(f"寫出: {OUT_PATH}")
    print(f"樣品數: {total}")
    for field in NUM_FIELDS:
        n = sum(1 for d in records if d[field] is not None)
        print(f"  {field:9s} 有值 {n:4d} / {total}")
    print("範例 (前 2 筆):")
    for d in records[:2]:
        print("  ", d)


if __name__ == "__main__":
    build()
