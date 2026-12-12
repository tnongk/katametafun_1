# 型付き MetaFun 0.43 計画

- 作成日: 2026-08-28
- 基準バージョン: 0.42.0
- 状態: 0.43 完成
- 主題: 二次元配列
- 実装経路: Lua 前処理。型消去後は配布版 MPLIB で実行する

## 1. 目標

0.43 では、0.42 計画の引き継ぎ項目のうち、suffix 引数付きマクロと suffix 付きラベルを除く最小スライスを型付き表層へ足す。0.40 / 0.41 の一次元配列と同じ要素型に、ちょうど二つの Scalar 添字を付ける。

```metapost
scalar grid[][];
point lattice[][];
grid[1][2] := 3;
lattice[1][2] := point(grid[1][2], 0);
draw lattice[1][1] -- lattice[1][2];
```

## 2. 採用する構文案

```text
array_suffix = "[]" | "[][]" ;
array_access = identifier "[" Scalar "]"
             | identifier "[" Scalar "]" "[" Scalar "]" ;
```

要素型は 0.41 と同じく Scalar、Point、Color、CmykColor に限る。添字はどちらも Scalar である。

`grid[][]` は一つの名前であり、ちょうど二つの添字を要求する。`grid[i]` だけで行を取り出すことはしない。これは 0.42 が `kmnode` と `kmnode.kmstart` を共有しないのと同じく、suffix 木を MetaPost どおりに再現しない判断である。

一次元配列の `values[i][c1, c2]` は、要素が Scalar なら 0.41 の色補間のままとする。コンマの無い第二の `[]` は余分な添字として拒否する。

型消去では `[][]` と添字を変更しない。`scalar grid[][]` は `numeric grid[][]` になる。

## 3. 対象外

0.43 では次を扱わない。

- 三次元以上の配列
- Path / Pen / Vector など未対応型の配列
- 部分添字（`grid[i]` を一次元配列として扱うこと）
- 名前の suffix 木を MetaPost どおりに共有すること（`a[]` と `a[][]` の衝突は通常の重複宣言）
- `def foo(suffix x)` など suffix 引数付きマクロ
- suffix 付きラベルと `image` の位置合わせ

## 4. 作業項目

- [x] `[][]` 宣言を受理する
- [x] `name[i][j]` の読み書きを検査する
- [x] 添字不足・余剰・非 Scalar 添字・三次元宣言を拒否する
- [x] 一次元配列と色補間 `t[a, b]` を維持する
- [x] 試験、仕様、README、CHANGELOG、valid フィクスチャを更新

## 5. 完成条件

1. `scalar grid[][]; grid[1][2] := 3;` が検査できる。
2. `point` / `color` / `cmykcolor` の `[][]` も同じ添字規則で使える。
3. `grid[1]` や `grid` だけでは拒否する。
4. `values[][][]` は拒否する。
5. 0.42 までの試験を維持する。

## 6. 0.44 以降への引き継ぎ

1. 三次元以上の配列、Path / Pen など未対応型の配列
2. `def foo(suffix x)` など suffix 引数付きマクロ
3. suffix 付きラベルと `image` の位置合わせ

## 7. 関連文書

- [型付きMetaFun-0.42計画.md](./型付きMetaFun-0.42計画.md)
- [型付きMetaFun最小仕様.md](./型付きMetaFun最小仕様.md)
- [型検査範囲拡張計画.md](./型検査範囲拡張計画.md)
