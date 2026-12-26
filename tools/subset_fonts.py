#!/usr/bin/env python3
"""
字型子集化腳本（Phase 3 體積優化工具）
從專案的宜忌詞典、節慶種子、城市名稱與曆法常數蒐集唯一中文字，
搭配 fonttools (pyftsubset) 將標題宋體子集化至 < 300 KB。

用法：
  pip install fonttools brotli
  python3 tools/subset_fonts.py <NotoSerifTC-Bold.ttf> <assets/fonts/title_subset.ttf>
"""
import json
import pathlib
import sys
import subprocess

ROOT = pathlib.Path(__file__).resolve().parents[1]

BASE_CHARS = (
    "0123456789年月日星期一二三四五六日正二三四五六七八九十冬臘閏初廿卅"
    "甲乙丙丁戊己庚辛壬癸子丑寅卯辰巳午未申酉戌亥"
    "鼠牛虎兔龍蛇馬羊猴雞狗豬"
    "立春雨水驚蟄春分清明穀雨立夏小滿芒種夏至小暑大暑"
    "立秋處暑白露秋分寒露霜降立冬小雪大雪冬至小寒大寒"
    "宜忌沖煞吉凶黃黑道建除滿平定執破危成收開閉"
    "東南西北中財喜福貴胎神看好日節氣月相歲次朔望既晦"
    "·：；，。、「」（）｜/—-"
)


def collect_chars() -> str:
    chars = set(BASE_CHARS)
    for rel in (
        "assets/data/dictionary/yi_ji_terms_zh_tw.json",
        "assets/data/festivals/religious_festivals.json",
        "assets/data/cities.json",
    ):
        p = ROOT / rel
        if p.exists():
            chars.update(p.read_text(encoding="utf-8"))
    return "".join(sorted(ch for ch in chars if not ch.isspace()))


def main() -> None:
    if len(sys.argv) < 3:
        print("用法: python3 tools/subset_fonts.py <input.ttf> <output.ttf>")
        raise SystemExit(1)
    src, dst = sys.argv[1], sys.argv[2]
    text = collect_chars()
    print(f"已蒐集 {len(text)} 個唯一字元")
    subprocess.run(
        ["pyftsubset", src, f"--text={text}", f"--output-file={dst}"],
        check=True,
    )
    size_kb = pathlib.Path(dst).stat().st_size / 1024
    print(f"輸出完成: {dst} ({size_kb:.1f} KB)")


if __name__ == "__main__":
    main()
