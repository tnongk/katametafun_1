# 型付き MetaFun 0.29 計画

- 作成日: 2026-08-28
- 基準バージョン: 0.28.0
- 状態: 完了
- 主題: Boolean、比較演算、論理演算
- 実装経路: Lua 前処理。型消去後は配布版 MPLIB で実行する

## 1. 目標

0.29では、値を返す真偽式を型付き表層へ追加する。

```metapost
boolean visible, inside;
scalar x, lower, upper;

visible := true;
inside := lower <= x and x < upper;
visible := visible and not false;
```

対象はBooleanの宣言・リテラル、同次元の比較、Booleanの論理演算、既存の方程式と両立する等値比較である。型付き`if`、`for`、実行経路の制御フロー解析は0.30以降へ分離する。

## 2. 型規則案

### 2.1 Boolean値

```text
true  : Boolean
false : Boolean
not Boolean -> Boolean
Boolean and Boolean -> Boolean
Boolean or  Boolean -> Boolean
```

表層型名は`boolean`、漢語の別名は`真偽型`とする。どちらもMetaPostの`boolean`宣言へ型消去する。Booleanコンストラクタは設けない。

### 2.2 順序比較

```text
Scalar <  Scalar -> Boolean
Scalar <= Scalar -> Boolean
Scalar >  Scalar -> Boolean
Scalar >= Scalar -> Boolean

Length <  Length -> Boolean
Length <= Length -> Boolean
Length >  Length -> Boolean
Length >= Length -> Boolean

Angle <  Angle -> Boolean
Angle <= Angle -> Boolean
Angle >  Angle -> Boolean
Angle >= Angle -> Boolean
```

比較の両辺は同じ意味型に限る。`Length < Scalar`や`Angle >= Scalar`などの暗黙変換は行わない。

### 2.3 等値・不等値比較

基準MPLIBの構文と既存方程式との分離方法を確認したうえで、次を候補とする。

```text
Scalar  =  Scalar  -> Boolean
Scalar  <> Scalar  -> Boolean
Length  =  Length  -> Boolean
Length  <> Length  -> Boolean
Angle   =  Angle   -> Boolean
Angle   <> Angle   -> Boolean
Boolean =  Boolean -> Boolean
Boolean <> Boolean -> Boolean
```

`Point`、`Vector`、`Path`、`ClosedPath`、`Pen`、`Transform`、`Picture`、`Color`、`CmykColor`、`String`の比較は0.29では登録しない。特にStringの`=`は、0.28までの「String方程式を拒否する」規則を暗黙に変更しない。

## 3. 文法案

```text
expression          = relation ;
relation            = path_expression
                      (relation_operator path_expression)? ;
relation_operator   = "<" | "<=" | ">" | ">=" | "=" | "<>" ;
path_expression     = additive ... ;
additive            = multiplicative (("+" | "-" | "&" | "or") multiplicative)* ;
multiplicative      = unary (("*" | "/" | "and") unary)* ;
unary               = "not" unary | existing_unary ;
```

- 比較演算子は連鎖させない。`lower <= x < upper`は拒否し、`lower <= x and x < upper`と書く。
- MPLIBと同じく、強い順に`not`、`and`、`or`、比較とする。比較は論理演算より弱い。
- したがって二つの比較を論理結合する場合は`(a < b) and (c < d)`のように各比較を括弧で囲む。`a < b and c < d`は受理しない。
- `tension a and b`と論理`and`を構文位置で区別し、既存のパス接続を壊さない。
- 文の最上位にある`left = right;`は従来どおり方程式とする。
- 値が必要な位置の`left = right`はBoolean比較とする。
- 代入右辺の等値比較はMPLIB自身の曖昧性を避けるため、`b := (left = right);`のように括弧を必須とする。

## 4. 対象外

0.29では次を扱わない。

- 型付き`if`、`elseif`、`else`、条件式
- `for`、`forsuffixes`、`forever`、`exitif`
- 短絡評価を利用した副作用制御
- 比較による型の絞り込み
- 三項以上の比較連鎖
- Point / Vectorの座標辞書順比較
- Path / Picture / Transformなどの構造的等値性
- String比較
- 未決定値を含む比較の静的追跡
- MetaPost方程式ソルバーとの統合

## 5. 実装チェックリスト

### フェーズ A: 基準処理系の確認

- [x] ConTeXt、LuaMetaTeX、MPLIBの基準バージョンを記録する。
- [x] `boolean`、`true`、`false`がMetaPost組み込みであることを確認する。
- [x] `<`、`<=`、`>`、`>=`、`=`、`<>`の受理型と戻り値を実機確認する。
- [x] `not`、`and`、`or`の優先順位と結合規則を実機確認する。
- [x] `a < b < c`が基準MPLIBでどう診断されるか確認する。
- [x] `b := x = y;`と`x = y;`の比較・方程式の文脈差を確認する。
- [x] 括弧内、マクロ引数、式マクロ本体で`=`比較が使えるか確認する。
- [x] `tension a and b`と論理`and`が同じ字句トークンで両立することを確認する。
- [x] 未決定numericを比較した場合のMPLIB挙動を記録する。
- [x] 実機結果から0.29に`=`比較を含めるか最終決定する。

確認記録（2026-08-28）:

- ConTeXt LMTX 2025.06.12、LuaMetaTeX 2.11.07、MPLIB 3.15で確認した。
- Booleanリテラル、六つの比較、`not` / `and` / `or`はいずれも組み込み構文として動作した。
- 優先順位は`not`、`and`、`or`、比較の順である。`1 < 2 and 3 < 4`はnumeric同士の`and`として失敗し、`(1 < 2) and (3 < 4)`は成功した。
- `1 < 2 < 3`は二つ目の`<`でBooleanとnumericの未実装演算として失敗した。型付き層では比較連鎖として先に診断する。
- `b := x = 1;`は冗長な方程式として失敗し、`b := (x = 1);`はBoolean代入として成功した。
- 文レベルの`unknown_value = 1;`は方程式として未知量を決定し、式マクロ本体とマクロ引数の`=`はBoolean比較として動作した。
- 未決定numericの比較はMPLIBがエラーを報告し、その関係をfalseとして継続しようとする。型付き層は決定状態を追跡しない。
- `=`比較は括弧規則と方程式回帰試験を条件に0.29へ含める。

### フェーズ B: 仕様の固定

- [x] [型付きMetaFun最小仕様.md](./型付きMetaFun最小仕様.md)を0.29開発版へ更新する。
- [x] Booleanと`boolean` / `真偽型`を型一覧へ追加する。
- [x] 真偽リテラルと論理演算のEBNFを追加する。
- [x] 比較演算のEBNFと非連鎖規則を追加する。
- [x] 型シグネチャを型ごとに明記する。
- [x] `=`比較と方程式文の構文上の区別を明記する。
- [x] 比較できない型と、暗黙変換しない組合せを明記する。
- [x] 未決定値の実行時意味をMPLIBへ任せることを記載する。
- [x] [MetaFun型シグネチャ一覧.md](./MetaFun型シグネチャ一覧.md)へ0.29の行を追加する。

### フェーズ C: 字句解析と型環境

- [x] `boolean`と`真偽型`を宣言型として登録する。
- [x] 両型名をMetaPostの`boolean`へ型消去する。
- [x] `true`と`false`をBooleanリテラルとして認識する。
- [x] `not`と`or`を予約語として認識する。
- [x] 既存の`and`トークンを論理式とパス接続修飾の両方で使う。
- [x] `<`、`<=`、`>`、`>=`、`<>`を最長一致で字句解析する。
- [x] `=`を既存の方程式・定義区切りと比較で共有する。
- [x] Booleanを宣言、マクロ引数、戻り型、`extern def`、`unchecked`で使えるようにする。

### フェーズ D: 式構文解析

- [x] 比較式の構文段を追加する。
- [x] 論理`not`、`and`、`or`の構文段を追加する。
- [x] 実機確認した優先順位と左結合・右結合を再現する。
- [x] 比較演算子の連鎖を専用診断で拒否する。
- [x] 代入右辺の等値比較を方程式文から区別する。
- [x] 括弧内とマクロ引数の等値比較を受理する。
- [x] 型注釈付き`def` / `vardef`のBoolean本体を受理する。
- [x] 文頭の`left = right;`を従来どおり方程式として解析する。
- [x] マクロ定義の戻り型区切り`=`を比較演算子と誤認しない。
- [x] `tension ... and ...`を既存どおり解析する。
- [x] 成功時はBoolean構文を変更せずMPLIBへ渡す。

### フェーズ E: 型検査と診断

- [x] 同型のScalar、Length、Angle比較を受理する。
- [x] Boolean同士の論理演算を受理する。
- [x] `not`の非Booleanオペランドを拒否する。
- [x] `and` / `or`の片辺または両辺が非Booleanなら拒否する。
- [x] `Length < Scalar`を拒否する。
- [x] `Angle >= Scalar`を拒否する。
- [x] `Point < Point`を拒否する。
- [x] `String = String`を0.29の方針どおり拒否する。
- [x] BooleanをScalar、Lengthなどへ代入する誤りを拒否する。
- [x] 比較結果をBoolean以外へ返すマクロを拒否する。
- [x] 各診断へ利用可能なシグネチャを表示する。
- [x] 元`.tex`の行・列とキャレット位置を確認する。

### フェーズ F: 単体試験

- [x] 英語・漢語のBoolean宣言と型消去を試験する。
- [x] `true` / `false`の代入を試験する。
- [x] Scalarの全比較演算を試験する。
- [x] Lengthの全比較演算を試験する。
- [x] Angleの全比較演算を試験する。
- [x] `not`、`and`、`or`と括弧の優先順位を試験する。
- [x] Boolean引数・戻り値の`def` / `vardef`を試験する。
- [x] Booleanの`extern def`と`unchecked`を試験する。
- [x] 方程式文の既存成功試験を維持する。
- [x] `tension a and b`の既存成功試験を維持する。
- [x] フェーズEの拒否条件を単体試験へ追加する。
- [x] 0.28までの全単体試験が引き続き通ることを確認する。

### フェーズ G: 実用フィクスチャと文書

- [x] `tests/fixtures/katametafun-valid.tex`へBoolean式を追加する。
- [x] Boolean値を型注釈付きマクロへ渡し、MPLIBで実行する。
- [x] 比較と論理演算を組み合わせた実用式を追加する。
- [x] 型検査後のMetaPostソースをMPLIBが受理することを確認する。
- [x] READMEへ対応構文、優先順位、同次元比較の例を追加する。
- [x] `=`比較と方程式の違いをREADMEへ記載する。
- [x] 型エラー実例へ次元の違う比較を追加する。
- [x] CHANGELOGへ0.29の変更を記載する。
- [x] 0.30の型付き`if`が未対応であることを明記する。

### フェーズ H: リリース判定

- [x] `git diff --check`を通す。
- [x] Lua単体試験を基準Nix環境で通す。
- [x] 型エラー実例の自己検査を基準Nix環境で通す。
- [x] ConTeXt / MPLIB縦断スモークを基準Nix環境で通す。
- [x] 0.28で受理した入力を壊していないことを確認する。
- [x] 方程式、パス`tension ... and ...`、マクロ定義の回帰を確認する。
- [x] 仕様、シグネチャ一覧、README、CHANGELOGの版表記を揃える。
- [x] モジュールのバージョンを`0.29.0`に確定する。
- [x] ワークツリーへ生成物が残っていないことを確認する。
- [x] 差分全体をレビューする。
- [x] `Release katametafun 0.29.0`としてコミットする。

## 6. 完成条件

次をすべて満たしたとき0.29を完成とする。

1. Booleanを宣言・代入・マクロ境界で扱える。
2. Scalar、Length、Angleの同型比較がBooleanを返す。
3. `not`、`and`、`or`を型検査し、非Booleanを元ソース位置つきで拒否できる。
4. 比較連鎖、異次元比較、未登録型の比較を明確に拒否できる。
5. `=`比較を採用する場合、既存の方程式文とマクロ定義を壊さない。
6. `tension ... and ...`と論理`and`が両立する。
7. 型消去後の構文を配布版MPLIBが受理し、全回帰試験が通る。
8. 仕様、試験、README、型エラー実例、変更履歴が実装と一致する。

## 7. 0.30への引き継ぎ

0.29のBoolean式を前提として、0.30では型付き`if`を個別計画する。

- 条件式はBooleanだけを受理する。
- 分岐ごとの局所スコープを定義する。
- 式形式と文形式を一括導入せず、実用例に必要な一方から始める。
- 分岐後の代入状態や型の絞り込みは初版では行わない。
- `if`内部で未対応構文が必要なら`untyped`境界を維持する。

## 8. 関連文書

- [型検査範囲拡張計画.md](./型検査範囲拡張計画.md)
- [型付きMetaFun最小仕様.md](./型付きMetaFun最小仕様.md)
- [MetaFun型シグネチャ一覧.md](./MetaFun型シグネチャ一覧.md)
- [型付きMetaFun-0.28計画.md](./型付きMetaFun-0.28計画.md)
