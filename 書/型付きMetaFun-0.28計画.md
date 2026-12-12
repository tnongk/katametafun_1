# 型付き MetaFun 0.28 計画

- 作成日: 2026-08-28
- 基準バージョン: 0.27.0
- 状態: 完了
- 主題: パス上の点・方向の参照と部分パスの切り出し
- 実装経路: Lua 前処理。型消去後は配布版 MPLIB で実行する

## 1. 目標

0.28 は、MetaPost で頻用する次の三構文を型付き表層へ追加する。

```metapost
point 1 of route
direction 1 of route
subpath (1, 3) of route
```

対象はこの三構文と、その仕様・診断・試験・文書化に限定する。`boolean`、`if`、`for`、配列、`withopacity` などは同じ版へ入れない。

## 2. 型規則案

```text
point     Scalar of Path       -> Point
direction Scalar of Path       -> Vector
subpath  (Scalar, Scalar) of Path -> Path
```

`ClosedPath <: Path` により、三構文とも ClosedPath を入力に使える。

- `point` はパス上の位置を返すため Point とする。
- `direction` は接線方向を返すため Vector とする。
- `subpath` は ClosedPath から切り出した場合も常に Path とする。切り出し結果が閉路だと静的に保証しない。
- パラメーターは無次元 Scalar に限る。Length と Angle は拒否する。
- 負数、パス長を越える値、始点と終点の大小は型エラーにしない。値域と MetaPost の実行時意味は MPLIB に任せる。
- `subpath` の `(a, b)` は専用の区間構文であり、一般の生 pair リテラルを解禁しない。

## 3. 構文案

```text
path_query = "point" expression "of" path_operand
           | "direction" expression "of" path_operand
           | "subpath" "(" expression "," expression ")"
             "of" path_operand ;
```

最終的な `expression` / `path_operand` の範囲と結合優先順位は、基準処理系の挙動を小さな MetaPost プローブで確認してから仕様へ固定する。

確認対象:

- `point 1 of route shifted vector(2, 3)` の結合
- `direction 1 of reverse route` の結合
- `subpath (1, 3) of route shifted vector(2, 3)` の結合
- 括弧を使った `point (a + b) of route`
- `of` の右側へ変形済み Path とマクロ呼出しを置ける範囲
- `point(...)` コンストラクタと `point ... of ...` の曖昧性
- 型名 `point` とパス参照演算子 `point` の文脈的な判別

## 4. 対象外

0.28 では次を扱わない。

- `length Path`、`arctime Length of Path`、`directiontime`
- `precontrol` / `postcontrol`
- パスの交点、交点時刻、切断演算子
- `point ... on ...` など MetaFun 独自の距離指定マクロ
- 添字の値域検査、パス区間数の静的追跡
- `subpath` 結果を ClosedPath と判定するフロー解析
- 生 pair、配列、suffix 付き Path
- 制御構文と型推論

必要になった項目は0.29以降の別計画へ送る。

## 5. 実装チェックリスト

### フェーズ A: 基準処理系の確認

- [x] 基準 ConTeXt / LuaMetaTeX / MPLIB のバージョンを記録する。
- [x] MetaFun / MetaPost ソースで `point`、`direction`、`subpath` の定義または組み込み扱いを確認する。
- [x] 三構文を通常の `\startMPcode` で実行し、戻り値が描画に使えることを確認する。
- [x] 結合優先順位を判別できる最小プローブを実行する。
- [x] ClosedPath 入力、負数、範囲外パラメーターの MPLIB 挙動を記録する。
- [x] 確認結果に基づき、文法の `expression` / `path_operand` の範囲を確定する。

確認記録（2026-08-28）:

- ConTeXt LMTX 2025.06.12、LuaMetaTeX 2.11.07、MPLIB 3.15で確認した。
- 配布MetaFunソース内の通常用例で三構文を確認し、独自マクロではなくMetaPostの標準構文として扱った。
- `direction 0 of p shifted v` は取得したVectorへ `shifted` が作用する。変形済みPathを右辺に置く場合は `of (p shifted v)` とする。
- `direction 0 of reverse p` は括弧なしで受理されるため、`reverse` は `path_operand` に含める。
- 開いたPathの負値と範囲外の `point` パラメーターはMPLIBが端点へ丸める。型付き層では値域を制限しない。
- ClosedPathの `subpath` は実行結果も開いたパスであり、静的結果型を常にPathとする。

### フェーズ B: 仕様の固定

- [x] [型付きMetaFun最小仕様.md](./型付きMetaFun最小仕様.md) を0.28開発版へ更新する。
- [x] EBNFへ `point ... of ...` を追加する。
- [x] EBNFへ `direction ... of ...` を追加する。
- [x] EBNFへ `subpath (...) of ...` を追加する。
- [x] 三つの型シグネチャを記載する。
- [x] ClosedPath を入力にできることを記載する。
- [x] `subpath` の結果が常に Path であることを記載する。
- [x] Scalar 以外のパラメーターを拒否することを記載する。
- [x] 値域検査を行わない理由を記載する。
- [x] 優先順位と括弧の規則を記載する。
- [x] 型消去では三構文をそのまま残すことを記載する。
- [x] [MetaFun型シグネチャ一覧.md](./MetaFun型シグネチャ一覧.md) に0.28の行を追加する。

### フェーズ C: 字句解析と構文解析

- [x] `of` をMetaPostの識別子規則と矛盾しない形で認識する。
- [x] `direction` と `subpath` を式位置で認識する。
- [x] `point(...)` コンストラクタを壊さず `point ... of ...` を判別する。
- [x] 宣言文頭の `point A;` を壊さない。
- [x] `point` のパラメーター式を解析する。
- [x] `direction` のパラメーター式を解析する。
- [x] `subpath` の二つのパラメーター式とコンマを解析する。
- [x] `of` の右側を確定した優先順位で解析する。
- [x] Path / ClosedPath の入力を受理する。
- [x] `point` の結果型を Point とする。
- [x] `direction` の結果型を Vector とする。
- [x] `subpath` の結果型を常に Path とする。
- [x] 成功時は入力文字列を変更せず、MPLIBへそのまま渡す。

### フェーズ D: 診断

- [x] `point Length of Path` を型エラーにする。
- [x] `point Angle of Path` を型エラーにする。
- [x] `direction Length of Path` を型エラーにする。
- [x] `subpath (Length, Scalar) of Path` を型エラーにする。
- [x] `subpath (Scalar, Angle) of Path` を型エラーにする。
- [x] `point Scalar of Point` を型エラーにする。
- [x] `direction Scalar of Vector` を型エラーにする。
- [x] `subpath (Scalar, Scalar) of Picture` を型エラーにする。
- [x] `of` の欠落を構文エラーにする。
- [x] `subpath` のコンマや閉じ括弧の欠落を構文エラーにする。
- [x] 診断へ期待するシグネチャを表示する。
- [x] 元 `.tex` の行・列とキャレット位置を確認する。

### フェーズ E: 単体試験

- [x] `point Scalar of Path -> Point` の成功試験を追加する。
- [x] `point Scalar of ClosedPath -> Point` の成功試験を追加する。
- [x] `direction Scalar of Path -> Vector` の成功試験を追加する。
- [x] `direction Scalar of ClosedPath -> Vector` の成功試験を追加する。
- [x] `subpath (Scalar, Scalar) of Path -> Path` の成功試験を追加する。
- [x] `subpath (Scalar, Scalar) of ClosedPath -> Path` の成功試験を追加する。
- [x] パラメーターへ変数と算術式を使う成功試験を追加する。
- [x] 右側へ変形済み Path を置く成功試験を追加する。
- [x] 三構文を型注釈付き `def` / `vardef` 本体で使う成功試験を追加する。
- [x] 三構文の出力が型消去で変わらないことを確認する。
- [x] フェーズ D の各拒否条件を単体試験へ追加する。
- [x] 既存の全単体試験が引き続き通ることを確認する。

### フェーズ F: 実用フィクスチャと縦断試験

- [x] `tests/fixtures/katametafun-valid.tex` に三構文を使う図を追加する。
- [x] 取得した Point を描画またはラベル位置へ使う。
- [x] 取得した Vector を方向指定または移動量へ使う。
- [x] 切り出した Path を `draw` する。
- [x] ClosedPath からの `subpath` を `fill` できないことを単体で確認する。
- [x] 型検査後のMetaPostソースをMPLIBが受理することを確認する。
- [x] 生成PDFが空でないことを確認する。
- [x] 通常 MetaFun、境界、互換フィクスチャを含む全スモーク試験を通す。

### フェーズ G: 利用者向け文書

- [x] README の対応構文一覧へ三構文を追加する。
- [x] README に最小の成功例を追加する。
- [x] `subpath` が常に Path を返す注意を記載する。
- [x] Scalar と Length / Angle の違いを例示する。
- [x] 型エラー実例を少なくとも一件追加する。
- [x] `unchecked` を使わず三構文を直接検査できることを示す。
- [x] CHANGELOG の未リリース欄へ0.28の変更を記載する。

### フェーズ H: リリース判定

- [x] `git diff --check` を通す。
- [x] Lua単体試験を基準Nix環境で通す。
- [x] 型エラー実例の自己検査を基準Nix環境で通す。
- [x] ConTeXt / MPLIB 縦断スモークを基準Nix環境で通す。
- [x] 0.27で受理した入力を壊していないことを確認する。
- [x] 仕様、シグネチャ一覧、README、CHANGELOGの版表記を揃える。
- [x] モジュールのバージョンを `0.28.0` に確定する。
- [x] ワークツリーへ生成物が残っていないことを確認する。
- [x] 差分全体をレビューする。
- [x] `Release katametafun 0.28.0` としてコミットする。

## 6. 完成条件

次をすべて満たしたとき0.28を完成とする。

1. `point`、`direction`、`subpath` の三構文をMPLIB実行前に型検査できる。
2. Path と ClosedPath を入力に使え、戻り型が上記の規則どおりになる。
3. Scalar以外のパラメーターとPath以外の入力を元ソース位置つきで拒否できる。
4. `point(...)` コンストラクタと既存の型宣言・式・マクロを壊さない。
5. 型消去後の構文を配布版MPLIBが受理し、実用フィクスチャがPDFを生成する。
6. 仕様、試験、README、型エラー実例、変更履歴が実装と一致する。

## 7. 関連文書

- [型検査範囲拡張計画.md](./型検査範囲拡張計画.md)
- [型付きMetaFun最小仕様.md](./型付きMetaFun最小仕様.md)
- [MetaFun型シグネチャ一覧.md](./MetaFun型シグネチャ一覧.md)
- [Lua継続か本体改造か.md](./Lua継続か本体改造か.md)
