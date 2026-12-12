# 型付き MetaFun 0.38 計画

- 作成日: 2026-08-28
- 基準バージョン: 0.37.0
- 状態: 0.38 完成
- 主題: `dashed DashPattern` と `withopacity`
- 実装経路: Lua 前処理。型消去後は配布版 MPLIB で実行する

## 1. 目標

0.38 では、型付き `draw` / `fill` / `drawarrow` へ `dashed` と `withopacity` を付ける。

```metapost
path route;
closedpath shape;
route := (0, 0) -- (10, 0);
shape := fullcircle scaled 1cm;
draw route dashed evenly withpen stroke withopacity 0.5;
fill shape dashed dashpattern(on 2mm off 1mm) withcolor darkgreen;
drawarrow route dashed withdots withopacity (1, 0.4);
```

`evenly` / `withdots` / `dashpattern(on/off ...)` を破線パターンとして検査する。`withopacity` は MetaFun の単引数修飾に合わせ、無次元 `Scalar` または `(Scalar, Scalar)` の pair を受理する。`withtransparency` とは併用しない。0.37 までの描画修飾と制御構文は維持する。

## 2. 採用する構文案

既存の `draw_modifiers` を拡張する。新しい文法は導入しない。

```text
draw_modifiers = (("withpen" expression)
              | ("withcolor" expression)
              | ("withtransparency" "(" expression "," expression ")")
              | ("withopacity" expression)
              | ("dashed" dash_pattern))* ;

dash_pattern = "evenly"
             | "withdots"
             | "dashpattern" "(" on_off_list ")" ;

on_off_list = "on" expression "off" expression ("on" expression "off" expression)* ;
```

- 各修飾は一つまで。順序はどれでもよい。
- `dashpattern` の `on` / `off` 値は `Scalar` または `Length` とする。
- `withopacity` の `(Scalar, Scalar)` は 0.35 の生 pair として `Point` 型で表す。幾何の点ではなく不透明度 pair として解釈する。
- `withtransparency` と `withopacity` は同時に書けない。
- `fill withpen` と Picture への `withpen` は拒否したままとする。

### 2.1 対象外

0.38 では次を扱わない。

- 五つ以上の描画修飾子を重ねること（各一つ・順不同の規則は維持し、個数上限はスライスとする）
- `fill withpen`
- `draw Picture withpen Pen`
- `forsuffixes`、`forever`、`exitif`
- 混在座標
- 直前の点に方向を付ける閉路

## 3. 型規則案

```text
draw Path dashed evenly
draw Path dashed withdots
draw Path dashed dashpattern(on Length off Length)
draw Path withopacity Scalar
draw Path withopacity (Scalar, Scalar)
fill ClosedPath dashed evenly
fill ClosedPath withopacity Scalar
drawarrow ClosedPath dashed withdots
drawarrow Path withopacity (Scalar, Scalar)
```

`withpen` / `withcolor` / `withtransparency` との併用規則は 0.37 と同じである。修飾は文の結果型を変えない。

## 4. 作業項目

### 4.1 計画と仕様

- [x] `dashed` が `withpen` / `withcolor` と同系統であると固定する。
- [x] `withopacity` が MetaFun の単引数修飾であると固定する。
- [x] `withtransparency` との排他を仕様へ書く。
- [x] 仕様、シグネチャ一覧、拡張計画、README、CHANGELOG を 0.38 へ更新する。

### 4.2 実装

- [x] `draw_modifiers` で `dashed` と `withopacity` を許可する。
- [x] `dashpattern` の `on` / `off` 列を検査する。
- [x] `withtransparency` との併用を拒否する。
- [x] モジュールのバージョンを `0.38.0` にする。

### 4.3 試験

- [x] `dashed` / `withopacity` の成功試験を追加する。
- [x] 二重指定、不正パターン、併用拒否の試験を追加する。
- [x] 型エラー実例を 2 件追加する。

### 4.4 既存機能の維持

- [x] 0.37 までの `withpen` / `withcolor` / `withtransparency` を壊さない。
- [x] 制御構文とパス接続を壊さない。

## 5. 完成条件

1. `draw` / `fill` / `drawarrow` で `dashed evenly` / `withdots` / `dashpattern(...)` を検査できる。
2. `withopacity Scalar` と `withopacity (Scalar, Scalar)` を検査できる。
3. 各修飾の二重指定と `withtransparency` 併用を拒否できる。
4. `fill withpen` と `draw Picture withpen` を拒否したままである。
5. 0.37 までの全試験を維持する。

## 6. 0.39 以降への引き継ぎ

1. `forsuffixes`。suffix 全般は範囲外のため、会員資格は別判断である。
2. `forever` と `exitif`。
3. 混在座標。次元規則と衝突するため会員資格は別判断である。
4. 通常のパス接続における方向付き閉路。
5. `fill withpen`。基準処理系で pen が塗りに効くかを確認してから属するか決める。

## 7. 関連文書

- [型付きMetaFun-0.37計画.md](./型付きMetaFun-0.37計画.md)
- [型検査範囲拡張計画.md](./型検査範囲拡張計画.md)
- [型付きMetaFun最小仕様.md](./型付きMetaFun最小仕様.md)
- [MetaFun型シグネチャ一覧.md](./MetaFun型シグネチャ一覧.md)
