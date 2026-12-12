#!/usr/bin/env python3
"""ChatGPT の共有リンク (https://chatgpt.com/share/...) を Markdown に変換する。

ページはスクロールで前後が破棄される仮想リストだが、共有ページの HTML には
React Router のローダーデータ (turbo-stream 形式) として会話全体が埋め込まれている。
そこを直接デコードするので、ブラウザ操作もスクロールも不要。

使い方:
    python3 chatgpt_share_to_md.py <share_url> [-o out.md] [--thoughts] [--no-tools] [--json out.json]
"""

from __future__ import annotations

import argparse
import datetime
import json
import re
import sys
import urllib.request

UA = (
    "Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 "
    "(KHTML, like Gecko) Chrome/131.0 Safari/537.36"
)

# turbo-stream の負インデックスは特殊定数を指す
CONSTS = {-1: None, -2: None, -3: float("nan"), -4: None, -5: None, -6: None, -7: True, -8: False}


def fetch_html(url: str) -> str:
    req = urllib.request.Request(url, headers={"User-Agent": UA, "Accept-Language": "ja,en"})
    with urllib.request.urlopen(req, timeout=60) as r:
        return r.read().decode("utf-8", "replace")


def extract_stream(html: str) -> list:
    """streamController.enqueue("...") に積まれた turbo-stream 本体を復元する。"""
    chunks = re.findall(r'streamController\.enqueue\(\s*("(?:[^"\\]|\\.)*")\s*\)', html, re.S)
    if not chunks:
        raise SystemExit("会話データが見つかりません（共有リンクが無効か、ページ構造が変わった可能性）")
    payload = "".join(json.loads(c) for c in chunks)
    # turbo-stream は改行区切りで、先頭の配列が本体。以降は遅延解決分なので先頭だけ取る。
    arr, _ = json.JSONDecoder().raw_decode(payload)
    return arr


def hydrate(arr: list):
    """turbo-stream のフラット配列を通常の Python オブジェクトへ復元する。"""
    sys.setrecursionlimit(200000)
    memo: dict[int, object] = {}

    def dec(i):
        if isinstance(i, int) and i < 0:
            return CONSTS.get(i)
        if i in memo:
            return memo[i]
        v = arr[i]
        if isinstance(v, dict):
            o: dict = {}
            memo[i] = o
            for k, val in v.items():
                key = dec(int(k[1:])) if isinstance(k, str) and k.startswith("_") else k
                o[key] = dec(val) if isinstance(val, int) else val
            return o
        if isinstance(v, list):
            o2: list = []
            memo[i] = o2
            for x in v:
                o2.append(dec(x) if isinstance(x, int) else x)
            return o2
        memo[i] = v
        return v

    return dec(0)


def find_conversation(root) -> dict:
    """loaderData の中から mapping を持つ会話データを探す。"""
    loader = (root or {}).get("loaderData") or {}
    for value in loader.values():
        node = value
        for key in ("serverResponse", "data"):
            if isinstance(node, dict) and key in node:
                node = node[key]
        if isinstance(node, dict) and isinstance(node.get("mapping"), dict):
            return node
    raise SystemExit("mapping が見つかりません（ページ構造が変わった可能性）")


def linearize(mapping: dict) -> list[str]:
    roots = [k for k, n in mapping.items() if not n.get("parent")]
    order: list[str] = []
    stack = list(reversed(roots))
    while stack:
        i = stack.pop()
        n = mapping.get(i)
        if not n:
            continue
        order.append(i)
        stack.extend(reversed(n.get("children") or []))
    return order


def render_body(msg: dict) -> str:
    c = msg.get("content") or {}
    ct = c.get("content_type")
    if ct == "text":
        return "\n".join(c.get("parts") or [])
    if ct == "multimodal_text":
        out = []
        for p in c.get("parts") or []:
            if isinstance(p, str):
                out.append(p)
            else:
                out.append(p.get("text") or f"[{p.get('content_type', 'attachment')}]")
        return "\n".join(out)
    if ct == "code":
        return "```python\n" + (c.get("text") or "") + "\n```"
    if ct == "execution_output":
        return "```\n" + (c.get("text") or "") + "\n```"
    if ct == "thoughts":
        return "\n\n".join(
            f"**{t.get('summary', '')}**\n{t.get('content', '')}" for t in (c.get("thoughts") or [])
        )
    if ct == "reasoning_recap":
        return c.get("content") or ""
    return ""


def to_markdown(conv: dict, url: str, thoughts: bool, tools: bool) -> str:
    mapping = conv["mapping"]
    items: list[tuple[str, str]] = []
    for i in linearize(mapping):
        msg = mapping[i].get("message")
        if not msg:
            continue
        if (msg.get("metadata") or {}).get("is_visually_hidden_from_conversation"):
            continue
        role = (msg.get("author") or {}).get("role")
        if role == "system":
            continue
        ct = (msg.get("content") or {}).get("content_type")
        if ct in ("thoughts", "reasoning_recap") and not thoughts:
            continue
        if role == "tool" and not tools:
            continue
        text = render_body(msg).strip()
        if not text:
            continue
        if ct in ("thoughts", "reasoning_recap"):
            text = f"<details><summary>思考</summary>\n\n{text}\n\n</details>"
            role = "assistant"
        elif role == "tool":
            name = (msg.get("author") or {}).get("name") or "tool"
            text = f"<details><summary>ツール出力: {name}</summary>\n\n{text}\n\n</details>"
            role = "assistant"
        items.append((role, text))

    merged: list[list] = []
    for role, text in items:
        if merged and merged[-1][0] == role:
            merged[-1][1].append(text)
        else:
            merged.append([role, [text]])

    created = conv.get("create_time")
    stamp = (
        datetime.datetime.fromtimestamp(created).strftime("%Y-%m-%d %H:%M") if created else "不明"
    )
    lines = [
        f"# {conv.get('title') or '(無題)'}",
        "",
        f"- 出典: {url}",
        f"- 作成日時: {stamp}",
        f"- ターン数: {len(merged)}",
        "",
    ]
    if not thoughts:
        lines += ["> 注: モデルの思考要約 (thoughts / reasoning recap) は除外しています。", ""]
    for role, parts in merged:
        lines += ["---", "", f"## {'👤 User' if role == 'user' else '🤖 ChatGPT'}", ""]
        lines.append("\n\n".join(parts))
        lines.append("")
    return "\n".join(lines)


def safe_name(title: str) -> str:
    name = re.sub(r'[\\/:*?"<>|\n\r\t]', "_", title or "chatgpt_conversation").strip() or "chatgpt"
    return name[:80] + ".md"


def main() -> None:
    ap = argparse.ArgumentParser(description="ChatGPT 共有リンクを Markdown 化する")
    ap.add_argument("url", help="https://chatgpt.com/share/... の URL")
    ap.add_argument("-o", "--output", help="出力先 .md（省略時はタイトルから自動命名）")
    ap.add_argument("--thoughts", action="store_true", help="モデルの思考要約も含める")
    ap.add_argument("--no-tools", action="store_true", help="ツール出力を含めない")
    ap.add_argument("--json", help="復元した会話データを JSON でも保存する")
    args = ap.parse_args()

    if "/share/" not in args.url:
        sys.exit("共有リンク (…/share/…) を指定してください。通常のチャット URL は非公開のため取得できません。")

    conv = find_conversation(hydrate(extract_stream(fetch_html(args.url))))
    out = args.output or safe_name(conv.get("title"))
    md = to_markdown(conv, args.url, thoughts=args.thoughts, tools=not args.no_tools)
    with open(out, "w", encoding="utf-8") as f:
        f.write(md)
    if args.json:
        with open(args.json, "w", encoding="utf-8") as f:
            json.dump(conv, f, ensure_ascii=False, indent=2)
    print(f"{out}  ({len(md):,} 文字 / {len(conv['mapping'])} ノード)")


if __name__ == "__main__":
    main()
