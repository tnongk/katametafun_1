# 型付き MetaFun 0.36 計画

- 作成日: 2026-08-28
- 基準バージョン: 0.35.0
- 状態: 0.36 完成
- 主題: 式形式`for`断片の方向指定、`tension`、`controls`
- 実装経路: Lua 前処理。型消去後は配布版MPLIBで実行する

## 1. 目標

0.36では、パス接続を挿入する式形式`for`の断片へ、通常のパス接続と同じ接続修飾を付ける。

```metapost
scalar n;
path curve;
n := 5;
curve := for i = 1 upto n:
  (i, 0){dir 90deg} .. tension 1 ..
endfor (0, 0);
draw curve;
```

断片の左右の方向指定と、`..` に付ける`tension` / `controls`をMPLIB実行前に検査する。0.36は接続修飾だけを足し、値リスト、`forsuffixes`、`forever`、`exitif`、混在座標は別版へ送る。0.33の式形式`for`、0.34の符号断片、0.35の生pairは維持する。

ばね図の`(if odd(i):-fi w/2, i)`は混在座標を含む。0.36でも次元を混ぜず、この形は`untyped`のままにする。

## 2. 採用する構文案

```text
for_expression = "for" identifier "=" expression bound ":"
                 direction_specifier? additive direction_specifier?
                 path_join join_specifier? direction_specifier?
                 "endfor" path_tail ;
path_join      = "--" | ".." ;
join_specifier = "tension" additive ("and" additive)? ".."
               | "controls" additive ("and" additive)? ".." ;
path_tail      = direction_specifier? additive | "cycle" ;
```

接続修飾の型規則は0.18と同じである。方向指定は`{ Vector }`、`{ curl Scalar }`、`{ Scalar, Scalar }`。`tension`と`controls`は`..`にだけ付ける。`dir Angle -> Vector`も断片から使える。

- 断片の点の前は、次反復または末尾へ向かう接続の入射方向である。
- 断片の点の直後は、その点の出射方向である。
- 接続子の直後、`endfor`の直前は、次の点へ向かう入射方向である。
- `endfor`直後の方向指定は末尾の点の入射方向である。末尾の`cycle`の直前へは置かない。通常の`A -- {dir} cycle`と同じく、この版では対象外とする。

ループ変数は`endfor`まで見える。断片の座標、方向指定、`tension`、`controls`から参照でき、末尾からは見えない。

### 2.1 対象外

0.36では次を扱わない。

- `{dir} cycle`（通常のパス接続でも未対応）
- `...`、`---`、`atleast`
- 値リスト、`forsuffixes`、`forever`、`exitif`
- LengthとScalarを混ぜた座標
- 数値や文字列を挿入する一般のトークン展開
- 断片へ接続を二つ以上置くこと（0.33どおり一つに限る）

## 3. 型規則案

0.18の接続修飾と0.33の断片・末尾の型を組み合わせる。

```text
{ Vector }
{ curl Scalar }
{ Scalar, Scalar }
dir Angle -> Vector
.. tension Scalar ..
.. tension Scalar and Scalar ..
.. controls Point ..
.. controls Point and Point ..
```

- `{ Point }`は拒否する。
- `tension` / `controls`を`--`に付けることは拒否する。
- 修飾は結果型を変えない。断片と末尾がPointまたはPathならPath、`cycle`末尾ならClosedPathのままである。

## 4. 作業項目

### 4.1 計画と仕様

- [x] 断片の方向指定、`tension`、`controls`の位置を固定する。
- [x] 0.18と同じ型規則を式形式`for`へ適用すると書く。
- [x] 仕様、EBNF、シグネチャ一覧、拡張計画、README、CHANGELOGを0.36へ更新する。

### 4.2 実装

- [x] 式形式`for`断片の接続子の前後で`parse_direction_specifier`と`parse_join_specifier`を呼ぶ。
- [x] 末尾の点の直前の方向指定を検査する。
- [x] 専用の「未対応」診断をやめ、通常のパス接続と同じ診断にする。
- [x] モジュールのバージョンを`0.36.0`にする。

### 4.3 試験

- [x] 方向指定、`curl`、数値方向、`tension`、`controls`の成功試験を追加する。
- [x] `--`への`tension`、`{ Point }`、閉じ`..`不足の拒否試験を追加する。
- [x] 0.33までの式形式`for`と0.18のパス接続試験が引き続き通ることを確認する。
- [x] 型エラー実例を1件追加する。

### 4.4 既存機能の維持

- [x] 修飾なしの`point(i, 0)--`と生pair断片を残す。
- [x] 符号断片を含む座標を壊さない。
- [x] 文形式`for`を壊さない。

## 5. 完成条件

1. 断片の点の左右と接続子の直後へ、0.18と同じ方向指定を付けられる。
2. `.. tension ... ..`と`.. controls ... ..`を断片で使える。
3. `--`への`tension` / `controls`と`{ Point }`を、通常のパス接続と同じ診断で拒否できる。
4. 末尾の点の入射方向を検査できる。
5. 0.35までの全試験を維持する。

## 6. 0.37以降への引き継ぎ

1. `forsuffixes`。
2. `forever`と`exitif`。
3. 混在座標。次元規則と衝突するため会員資格は別判断である。
4. 描画修飾の欠け（`dashed`、`drawarrow withpen`）。制御構文の列とは独立である。
5. 通常のパス接続における`{dir} cycle`。

## 7. 関連文書

- [型付きMetaFun-0.35計画.md](./型付きMetaFun-0.35計画.md)
- [型検査範囲拡張計画.md](./型検査範囲拡張計画.md)
- [型付きMetaFun最小仕様.md](./型付きMetaFun最小仕様.md)
- [MetaFun型シグネチャ一覧.md](./MetaFun型シグネチャ一覧.md)
