# 型付き MetaFun 0.42 計画

- 作成日: 2026-08-28
- 基準バージョン: 0.41.0
- 状態: 0.42 完成
- 主題: 一般 suffix とドット付き名前
- 実装経路: Lua 前処理。型消去後は配布版 MPLIB で実行する

## 1. 目標

0.42 では、0.41 計画の引き継ぎ項目のうち、多次元配列と suffix 引数付きマクロを除く最小スライスを型付き表層へ足す。0.40 の数値 suffix 識別子と同じく、複合名を一つの identifier として宣言・参照する。

```metapost
point kmnode.kmstart, kmnode.kmstop;
point kmz1r;
kmnode.kmstart := point(0, 0);
kmnode.kmstop := kmnode.kmstart + vector(10, 0);
kmz1r := kmnode.kmstop + vector(4, 0);
draw kmnode.kmstart -- kmnode.kmstop -- kmz1r;
```

## 2. 採用する構文案

### 2.1 ドット付き名前

字句解析で letter 連続（と数値 suffix）の直後に `.` と letter 連続が続くとき、空白なしなら一つの identifier にする。

```text
identifier     = tag (numeric_suffix | dotted_suffix)* ;
tag            = (ASCII英字 | _ | 非ASCII UTF-8文字)+ ;
numeric_suffix = ASCII数字+ ;
dotted_suffix  = "." tag ;
```

`kmnode.kmstart`、`a.b.c`、`点.原点` はそれぞれ一つの名前である。`kmnode` を宣言しても `kmnode.kmstart` は別の未宣言名である。

### 2.2 一般 letter suffix

数値 suffix の直後では `.` なしで tag を続けられる。`kmz1r`、`kmz1l` は一つの identifier である。`kmz1` と `kmz1r` は別の名前である。

### 2.3 対象にしない区切り

- `.` の直後が数字なら数値リテラルのままとする。`kmz1.5` は名前ではない。
- `..` はパス接続のままとする。
- ドットの前後に空白がある `kmnode .start` は二つの identifier である。

予約語判定は完成したトークンに対して行う。`for` は予約語、`for.x` は identifier である。

## 3. 対象外

0.42 では次を扱わない。

- 多次元配列、Path / Pen など未対応型の配列
- `def foo(suffix x)` など suffix 引数付きマクロ
- text / primary / secondary / tertiary 引数
- `image` の suffix 付き位置合わせ、`textext.lft` / `label.bot` などの suffix 付きラベル
- 名前の suffix 木を MetaPost どおりに共有すること（`kmnode` と `kmnode.kmstart` の衝突検査）

## 4. 作業項目

- [x] ドット付き名前を一つの identifier として受理する
- [x] 数値 suffix 直後の letter suffix（`kmz1r`）を受理する
- [x] `kmz1.5` と `..` を名前に取り込まない
- [x] 連続する `]` を分けて、入れ子の添字を受理する
- [x] 試験、仕様、README、CHANGELOG、valid フィクスチャを更新

## 5. 完成条件

1. `point kmnode.kmstart;` と `kmnode.kmstart := ...` が検査できる。
2. `kmz1r` が一つの identifier として宣言・参照できる。
3. `kmnode` だけを宣言しても `kmnode.kmstart` は未宣言として拒否する。
4. 0.41 までの試験を維持する。

## 6. 0.43 以降への引き継ぎ

1. 多次元配列
2. `def foo(suffix x)` など suffix 引数付きマクロ
3. suffix 付きラベルと `image` の位置合わせ

## 7. 関連文書

- [型付きMetaFun-0.41計画.md](./型付きMetaFun-0.41計画.md)
- [型付きMetaFun最小仕様.md](./型付きMetaFun最小仕様.md)
- [型検査範囲拡張計画.md](./型検査範囲拡張計画.md)
