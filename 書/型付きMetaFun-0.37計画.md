# 型付き MetaFun 0.37 計画

- 作成日: 2026-08-28
- 基準バージョン: 0.36.0
- 状態: 0.37 完成
- 主題: `drawarrow Path withpen Pen`
- 実装経路: Lua 前処理。型消去後は配布版MPLIBで実行する

## 1. 目標

0.37では、型付き`draw`と同じ`withpen Pen`を`drawarrow`へ付ける。

```metapost
path route;
pen stroke;
route := (0, 0) -- (10, 0);
stroke := pencircle scaled 1pt;
drawarrow route withpen stroke withcolor darkgreen;
```

Path / ClosedPath の矢印に対して、`withpen`、`withcolor`、`withtransparency`を各一つまで、順不同で検査する。0.37は`drawarrow`の欠けた組み合わせだけを足し、`dashed`、`withopacity`、`fill withpen`、Picture への`withpen`は別版または対象外のままとする。0.36までのパス接続と描画修飾は維持する。

## 2. 採用する構文案

既存の`draw_modifiers`を`drawarrow`でも`withpen`まで使う。新しい構文は導入しない。

```text
drawarrow_statement = "drawarrow" expression draw_modifiers ";" ;
draw_modifiers = (("withpen" expression)
              | ("withcolor" expression)
              | ("withtransparency" "(" expression "," expression ")"))* ;
```

- `drawarrow`の対象は Path または ClosedPath のままである。
- `withpen`は Pen を要求し、各修飾は一つまでとする。
- 順序は`draw`と同じくどれでもよい。
- `fill withpen`は拒否したままとする。pen が塗りに効くかは基準処理系の確認後に属するか決める。
- Picture への`withpen`は MetaPost の picture 分岐が Path 用の pen を適用しないため拒否したままとする。

### 2.1 対象外

0.37では次を扱わない。

- `dashed`、`withopacity`
- `fill withpen`
- `draw Picture withpen Pen`
- 四つ以上の描画修飾子を重ねること
- `forsuffixes`、`forever`、`exitif`
- 混在座標
- 直前の点に方向を付ける閉路

## 3. 型規則案

```text
drawarrow Path withpen Pen
drawarrow ClosedPath withpen Pen
```

`withcolor`と`withtransparency`との併用規則は0.8 / 0.17の`draw`と同じである。修飾は文の結果型を変えない。

## 4. 作業項目

### 4.1 計画と仕様

- [x] `drawarrow withpen`が`draw Path withpen`と同系統であると固定する。
- [x] `fill withpen`と Picture への`withpen`を混ぜないと書く。
- [x] 仕様、シグネチャ一覧、拡張計画、README、CHANGELOGを0.37へ更新する。

### 4.2 実装

- [x] `drawarrow`の修飾解析で`withpen`を許可する。
- [x] `fill`の`withpen`拒否を維持する。
- [x] モジュールのバージョンを`0.37.0`にする。

### 4.3 試験

- [x] `drawarrow`へ`withpen`を付けた成功試験を追加する。
- [x] Pen 以外の`withpen`と、`fill withpen`の拒否試験を維持・追加する。
- [x] 型エラー実例を1件追加する。

### 4.4 既存機能の維持

- [x] 型付き`draw`の`withpen`と Picture 拒否を壊さない。
- [x] `drawarrow`の`withcolor` / `withtransparency`を壊さない。

## 5. 完成条件

1. `drawarrow Path/ClosedPath withpen Pen`を検査できる。
2. `withcolor` / `withtransparency`と各一つまで併用できる。
3. Pen 以外と二重指定を拒否できる。
4. `fill withpen`と`draw Picture withpen`を拒否したままである。
5. 0.36までの全試験を維持する。

## 6. 0.38以降への引き継ぎ

1. `dashed`、`withopacity`。破線パターンの型は実装時に固定する。
2. `forsuffixes`。suffix 全般は範囲外のため、会員資格は別判断である。
3. `forever`と`exitif`。
4. 混在座標。次元規則と衝突するため会員資格は別判断である。
5. 通常のパス接続における方向付き閉路。
6. `fill withpen`。基準処理系で pen が塗りに効くかを確認してから属するか決める。

## 7. 関連文書

- [型付きMetaFun-0.36計画.md](./型付きMetaFun-0.36計画.md)
- [型検査範囲拡張計画.md](./型検査範囲拡張計画.md)
- [型付きMetaFun最小仕様.md](./型付きMetaFun最小仕様.md)
- [MetaFun型シグネチャ一覧.md](./MetaFun型シグネチャ一覧.md)
