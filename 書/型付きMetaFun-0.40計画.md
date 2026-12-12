# 型付き MetaFun 0.40 計画

- 作成日: 2026-08-28
- 基準バージョン: 0.39.0
- 状態: 0.40 完成
- 主題: 値リスト `for`、`for within`、式 `for` の方向付き閉路、数値 suffix 識別子、Scalar 配列、描画修飾子の併用試験
- 実装経路: Lua 前処理。型消去後は配布版 MPLIB で実行する

## 1. 目標

0.40 では、0.39 計画の引き継ぎ項目のうち、一般 suffix と多次元配列を除く最小スライスを型付き表層へ足す。

```metapost
scalar values[];
point kmz1, kmz2;
path route;
picture source, item;
values[1] := 1;
values[2] := 3;
kmz1 := point(0, 0);
kmz2 := kmz1 + vector(1, 0);
route := kmz1 -- point(10, 0) -- point(10, 10) -- cycle;
source := image(draw route;);
for i = 1, 3, 5:
  draw point(0, i) -- point(i, 0);
endfor;
for item within source:
  draw item withcolor darkred;
endfor;
closedpath ring;
ring := for i = 1 upto 3: point(i, 0){dir 90deg} .. endfor cycle;
draw route withpen stroke withcolor ink dashed evenly withopacity 0.75;
```

## 2. 採用する構文案

### 2.1 値リスト `for`

```text
for_statement = "for" identifier "=" expression ("," expression)+ ":" statement* "endfor" ";" ;
```

各値は Scalar である。ループ変数は本体限りの Scalar で、0.32 の範囲 `for` と同じスコープ規則を使う。

### 2.2 `for item within picture`

```text
for_within = "for" identifier "within" expression ":" statement* "endfor" ";" ;
```

右辺は Path または ClosedPath である。ループ変数の型は Path で、本体は各部分経路を順に検査する。

### 2.3 式形式 `for` の方向付き閉路

0.39 の通常パス接続と同じ規則で、`endfor` の直後に方向指定を置いてから `cycle` できる。結果は ClosedPath である。

### 2.4 数値 suffix 識別子

字句解析で letter 連続の後に ASCII 数字 `0`–`9` を identifier に含める。`kmz1`、`点1` のように一つの識別子として宣言・参照できる。一般 suffix、ドット付き名前、text 引数は対象外である。

### 2.5 Scalar 配列

```text
array_declaration = "scalar" identifier "[]" ";" ;
array_access = identifier "[" expression "]" ;
```

添字は Scalar である。宣言は `scalar` に限る。多次元配列と他型の配列は対象外である。

### 2.6 描画修飾子の併用

0.38 / 0.39 までの各修飾は各一つまで、順不同で併用できる。0.40 では `withpen` + `withcolor` + `dashed` + `withopacity` の四種併用試験を追加する。`withtransparency` と `withopacity` は引き続き併用しない。

## 3. 対象外

0.40 では次を扱わない。

- 一般 suffix、ドット付き名前、text / primary / secondary / tertiary 引数
- Scalar 以外の配列、多次元配列
- 五つ以上の修飾子を同一文へ重ねること（各一つの規則は維持する）
- 色の除算、`a[c1,c2]` による補間

## 4. 作業項目

- [x] 値リスト `for` を追加
- [x] `for within` を追加
- [x] 式形式 `for` の方向付き閉路を追加
- [x] 数値 suffix 識別子の字句解析を追加
- [x] Scalar 配列の宣言と添字アクセスを追加
- [x] 描画修飾子四種併用の試験を追加
- [x] 試験、仕様、README、CHANGELOG、valid フィクスチャを更新

## 5. 完成条件

1. `for i = a, b, c` が Scalar 値列を走査できる。
2. `for item within picture` が Picture 内の描画オブジェクトを検査できる。
3. 反復断片の最終点に方向指定を置いた `endfor cycle` が ClosedPath になる。
4. `kmz1` / `点1` のような数値 suffix 識別子が宣言・参照できる。
5. `scalar values[]` と `values[i]` の読み書きが検査できる。
6. 互換する描画修飾子四種の併用試験が通る。
7. 0.39 までの試験を維持する。

## 6. 0.41 以降への引き継ぎ

1. 一般 suffix とドット付き名前
2. Scalar 以外の配列、多次元配列
3. 色の除算、`a[c1,c2]` による補間
4. `draw Picture withpen Pen` の扱い再検討（MetaPost の picture 分岐との整合）

## 7. 関連文書

- [型付きMetaFun-0.39計画.md](./型付きMetaFun-0.39計画.md)
- [型付きMetaFun最小仕様.md](./型付きMetaFun最小仕様.md)
- [型検査範囲拡張計画.md](./型検査範囲拡張計画.md)
