# 型付き MetaFun 0.39 計画

- 作成日: 2026-08-28
- 基準バージョン: 0.38.0
- 状態: 0.39 完成
- 主題: 方向付き閉路、`forever` / `exitif`、`混在座標`、`forsuffixes`、`fill withpen`
- 実装経路: Lua 前処理。型消去後は配布版 MPLIB で実行する

## 1. 目標

0.39 では、0.38 計画の引き継ぎ項目を型付き表層へ足す。

```metapost
closedpath outline;
path route, curve;
vector offset;
outline := route -- point(10, 10){dir 90deg} .. cycle;
offset := vector(2, 1);
forsuffixes p = route, curve:
  p := p shifted offset;
endfor;
fill outline withpen pencircle scaled 1pt;
point spring;
length w;
spring := (if odd(3): - fi w / 2, 3);
forever:
  exitif true;
endfor;
```

## 2. 採用する構文案

### 2.1 方向付き閉路

通常の `--` / `..` 接続で、join の後に `{dir}` を置いてから `cycle` できる。

### 2.2 `forever` / `exitif`

```text
forever_statement = "forever" ":" statement* "endfor" ";" ;
loop_terminator = "exitif" expression (";")? | "exitunless" expression (";")? ;
```

`exitif` / `exitunless` は typed `for`、`forever`、`forsuffixes`、および typed `if` 分岐内で使える。条件は Boolean。

### 2.3 混在座標

生 pair と `point(...)` / `vector(...)` で `(Scalar, Length)` と `(Length, Scalar)` を Point として受理する。RGB / CMYK など座標以外は拒否する。

### 2.4 `forsuffixes`

```text
forsuffixes_statement = "forsuffixes" identifier "=" identifier ("," identifier)* ":" statement* "endfor" ";" ;
```

suffix 変数は各対象 identifier へエイリアスして本体を検査する。対象は宣言済み identifier に限る。

### 2.5 `fill withpen`

`fill ClosedPath withpen Pen` を許可する。Picture への `withpen` 拒否は維持する。

## 3. 作業項目

- [x] 直前の点に方向を付ける閉路を通常パス接続へ追加
- [x] `forever` / `exitif` / `exitunless` を追加
- [x] 混在座標 pair を追加
- [x] `forsuffixes` を追加
- [x] `fill withpen` を追加
- [x] 試験、型エラー実例、仕様、README、CHANGELOG を更新

## 4. 完成条件

1. `Path -- Point{dir ...} .. cycle` が ClosedPath になる。
2. `forever` / `exitif` が for / if / forsuffixes 本体で使える。
3. `(Length, Scalar)` / `(Scalar, Length)` が Point になる。
4. `forsuffixes` が宣言済み identifier 列表を検査できる。
5. `fill ClosedPath withpen Pen` が検査できる。
6. 0.38 までの試験を維持する。

## 5. 0.40 以降への引き継ぎ

1. 値リストの `for i = a, b, c`
2. `for item within picture`
3. 式形式 `for` の方向付き閉路（通常接続側と同じ規則）
4. 一般 suffix / 数値 suffix / 配列
5. 五つ以上の描画修飾子

## 6. 関連文書

- [型付きMetaFun-0.38計画.md](./型付きMetaFun-0.38計画.md)
- [型付きMetaFun最小仕様.md](./型付きMetaFun最小仕様.md)
- [型検査範囲拡張計画.md](./型検査範囲拡張計画.md)
