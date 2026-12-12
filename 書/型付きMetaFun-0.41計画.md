# 型付き MetaFun 0.41 計画

- 作成日: 2026-08-28
- 基準バージョン: 0.40.0
- 状態: 0.41 完成
- 主題: 色除算、色補間、Point / Color 配列、`draw Picture withpen` の扱い確認
- 実装経路: Lua 前処理。型消去後は配布版 MPLIB で実行する

## 1. 目標

0.41 では、0.40 計画の引き継ぎ項目のうち、一般 suffix とドット付き名前を除く最小スライスを型付き表層へ足す。

```metapost
color a, b, mid;
cmykcolor plate;
scalar t;
point pts[];
a := red;
b := blue;
t := 0.5;
mid := t[a, b];
plate := cmykcolor(0.1, 0.4, 0.7, 0);
plate := plate / 2;
pts[1] := point(0, 0);
pts[2] := point(10, 10);
draw pts[1] -- pts[2] withcolor mid;
```

## 2. 採用する構文案

### 2.1 色除算

```text
Color / Scalar -> Color
CmykColor / Scalar -> CmykColor
```

成分ごとの除算とし、RGB と CMYK の混在は拒否する。

### 2.2 色補間

```text
Scalar[Color, Color] -> Color
Scalar[CmykColor, CmykColor] -> CmykColor
```

重みは Scalar である。`identifier[Scalar]` の配列添字と区別する。

### 2.3 Point / Color 配列

```text
array_declaration = ("scalar" | "point" | "color" | "cmykcolor") identifier "[]" ";" ;
array_access = identifier "[" Scalar "]" ;
```

0.40 の Scalar 配列と同じ添字規則を使う。多次元配列と他型の配列は対象外である。

### 2.4 `draw Picture withpen Pen`

MetaPost の `draw` は picture 分岐で `also` を使い、Path 用の `withpen` を適用しない。0.41 でも **拒否を維持** する。必要な場合は `untyped` または `image` 内で Path を描く。

## 3. 対象外

0.41 では次を扱わない。

- 一般 suffix、ドット付き名前、text / primary / secondary / tertiary 引数
- 多次元配列、Path / Pen など他型の配列
- `Color * Color`、色モデル混在、Length × Color

## 4. 作業項目

- [x] `Color / Scalar` と `CmykColor / Scalar` を追加
- [x] `Scalar[Color, Color]` 補間を追加
- [x] `point[]` / `color[]` / `cmykcolor[]` 配列を追加
- [x] `draw Picture withpen` の拒否を文書で確認
- [x] 試験、仕様、README、CHANGELOG、valid フィクスチャを更新

## 5. 完成条件

1. `ink / 2` が Color / CmykColor を返す。
2. `t[a, b]` が同色モデルの補間になる。
3. `point pts[]` と `color palette[]` が宣言・添字アクセスできる。
4. `draw Picture withpen` は拒否したままである。
5. 0.40 までの試験を維持する。

## 6. 0.42 以降への引き継ぎ

1. 一般 suffix とドット付き名前
2. 多次元配列
3. `def foo(suffix x)` など suffix 引数付きマクロ

## 7. 関連文書

- [型付きMetaFun-0.40計画.md](./型付きMetaFun-0.40計画.md)
- [型付きMetaFun最小仕様.md](./型付きMetaFun最小仕様.md)
- [型検査範囲拡張計画.md](./型検査範囲拡張計画.md)
