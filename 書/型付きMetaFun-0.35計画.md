# 型付き MetaFun 0.35 計画

- 作成日: 2026-08-28
- 基準バージョン: 0.34.0
- 状態: 0.35 完成
- 主題: 生の pair リテラルを Point として型検査する
- 実装経路: Lua 前処理。型消去後は配布版MPLIBで実行する

## 1. 目標

0.35では、括弧とコンマによる座標リテラルを Point として検査する。

```metapost
scalar n;
path zigzag;
n := 5;
zigzag := for i = 1 upto n:
  (if odd(i): - fi i, 0)--
endfor (0, 0);
draw zigzag;
```

0.34の符号断片と組み合わせ、ばね図に近いパス接続を`point(...)`なしで書けるようにする。0.34の符号断片、0.33の式形式`for`、`point(x, y)`コンストラクタは維持する。

ばね図の`(if odd(i):-fi w/2, i)`は Length と Scalar の混在座標を含む。0.35でも次元を混ぜず、この形は`untyped`のままにする。

## 2. 採用する構文案

```text
pair_literal = "(" expression "," expression ")" ;
```

`pair_literal`は`primary`とする。コンマが無ければ従来どおりグループ化である。

```text
(1 + 2)        -> grouping, Scalar
(1, 2)         -> Point
(1cm, 2mm)     -> Point
(1, 2, 3)      -> error
(1cm, 0)       -> error
```

- `subpath (a, b) of p`は0.28の専用構文のままである。`subpath`トークンのあとで区間を読むため、生pairとは衝突しない。
- 結果は常に Point である。Vector が必要なら`vector(x, y)`を書く。期待型からの推論はしない。
- RGB の三項`(r, g, b)`と CMYK の四項は`color(...)` / `cmykcolor(...)`のままとする。
- 型消去では括弧とコンマを変更しない。`point(x, y)`は従来どおり`point`を消して`(x, y)`になる。

### 2.1 座標の型

`point(...)`コンストラクタと同じである。

- 両座標が Scalar なら Point。
- 両座標が Length なら Point。
- Length と Scalar、Angle、Path などの混在は拒否する。
- 三項以上は構文エラーにし、色リテラルへ`color(...)`を案内する。

## 3. 対象外

0.35では次を扱わない。

- Length と Scalar の混在座標
- 生 pair を Vector と解釈すること
- `(r, g, b)` / `(c, m, y, k)`の色リテラル
- 断片の`tension` / `controls` / 方向指定
- `forsuffixes`、`forever`、`exitif`

## 4. 実装チェックリスト

### フェーズ A: 基準処理系の確認

- [x] 0.33が`p := for i=1 upto 3: (i,0)-- endfor origin;`をMPLIBで実行済みであることを再掲する。
- [x] 0.31が`(if odd(1):-fi 1, 2)`を`(-1,2)`と記録したことを再掲する。
- [x] `subpath (a, b)`が専用構文であり、式位置の生pairと衝突しないことを固定する。
- [x] 生 pair の結果を Point に固定し、Vector へは推論しない。

基準確認結果（2026-08-28）:

- ConTeXt LMTX 2025.06.12、LuaMetaTeX 2.11.07、MPLIB 3.15。
- 式形式`for`の`(i,0)--`と、符号断片を含む`(if odd(1):-fi 1, 2)`は既にMPLIBで動く。型付き層が拒否していたのは会員として未実装だったためである。
- MetaPostの pair は Point と Vector を区別しない。型付き層はパス接続の左辺として使うため Point に固定する。`shifted`の変位は従来どおり`vector(...)`である。

### フェーズ B〜H

- [x] 仕様、EBNF、シグネチャ一覧、拡張計画、README、CHANGELOGを0.35へ更新する。
- [x] `parse_primary`の括弧を、コンマの有無でグループ化と生pairへ分ける。
- [x] 混在座標と三項以上を診断する。
- [x] `subpath`、`point(...)`、値を返す`if`、符号断片を壊さない。
- [x] 単体試験と型エラー実例を追加する。
- [x] 実用フィクスチャの折れ線を生pairへ更新する。
- [x] モジュールのバージョンを`0.35.0`にする。

## 5. 完成条件

1. `(Scalar, Scalar)`と`(Length, Length)`を Point として解析できる。
2. コンマ無しの`(expr)`はグループ化のままである。
3. 混在座標と三項以上を元ソース位置つきで拒否できる。
4. 符号断片と式形式`for`の断片・末尾で生pairを使える。
5. `subpath (a, b)`と`point(x, y)`を壊さない。
6. 0.34までの全試験を維持する。

## 6. 0.36以降への引き継ぎ

1. 断片の方向指定、`tension`、`controls`。
2. `forsuffixes`。
3. `forever`と`exitif`。
4. 混在座標。次元規則と衝突するため会員資格は別判断である。
5. 描画修飾の欠け（`dashed`、`drawarrow withpen`）。制御構文の列とは独立である。

## 7. 関連文書

- [型付きMetaFun-0.34計画.md](./型付きMetaFun-0.34計画.md)
- [型検査範囲拡張計画.md](./型検査範囲拡張計画.md)
- [型付きMetaFun最小仕様.md](./型付きMetaFun最小仕様.md)
- [MetaFun型シグネチャ一覧.md](./MetaFun型シグネチャ一覧.md)
