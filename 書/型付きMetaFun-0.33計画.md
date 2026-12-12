# 型付き MetaFun 0.33 計画

- 作成日: 2026-08-28
- 基準バージョン: 0.32.0
- 状態: 0.33 完成
- 主題: パス接続を挿入する式形式の型付き`for`
- 実装経路: Lua 前処理。型消去後は配布版MPLIBで実行する

## 1. 目標

0.33では、Scalar範囲の`for`がパス接続の断片を挿入する式形式を追加する。

```metapost
scalar n;
path marks;
n := 5;
marks := for i = 1 upto n:
  point(i, 0)--
endfor point(0, 0);
draw marks;
```

ループ変数と接続断片、および`endfor`直後の末尾をMPLIB実行前に検査する。0.33はパス接続の挿入だけを扱い、符号や演算子だけを差し込むトークン断片、値リスト、`forsuffixes`、`forever`、`exitif`は別版へ送る。0.32の文形式`for`と0.30 / 0.31の`if`は維持する。

ばね図の`for i=1 upto n-1: (if odd(i):-fi w/2,i)--endfor`は、式形式の`for`に加えてトークン断片の`if`、生のpair、LengthとScalarの混在座標を含む。0.33だけでは型付きにできない。折れ線や閉路の接続だけを`untyped`から外す。

## 2. 採用する構文案

```text
for_expression = "for" identifier "=" expression bound ":"
                 additive path_join
                 "endfor" path_tail ;
bound          = "upto" expression
               | "downto" expression
               | "step" expression "until" expression ;
path_join      = "--" | ".." ;
path_tail      = additive | "cycle" ;
```

式形式の終端は`endfor`であり、直後のセミコロンは囲んでいる代入・描画・方程式のものである。文形式の`endfor;`と混ぜない。

`for_expression`は`primary`とする。末尾は`additive`まで読む。`endfor`直後の`--`は外側のパス接続であり、`scaled`などの後置は末尾だけに掛かる。全体を変形するには括弧で囲む。

範囲見出しは0.32と同じである。`upto`、`downto`、`step`、`until`は`for`見出しの位置だけで文脈的なキーワードとする。

### 2.1 範囲

0.32と同じである。

- ループ変数の初期値、終値、`step`の増分はScalarでなければならない。
- LengthやAngleの範囲は拒否する。
- 始値が終値を越える場合や増分0は型エラーにしない。
- 未決定numericの範囲も静的には追跡しない。

### 2.2 接続断片

- コロンのあとは式一つと、`--`または`..`一つに限る。
- 宣言、代入、方程式、描画、マクロ定義、`untyped`、文形式の`if` / `for`は置かない。
- 式形式の`if`は断片の式位置で使える。
- 断片の式はPointまたはPathでなければならない。`point(i, 0)--`を主対象とし、生の`(i, 0)`は0.33でも拒否する。
- `tension`、`controls`、方向指定は0.33の断片では扱わない。必要な曲線修飾は0.34以降、または`unchecked`へ送る。

### 2.3 末尾

- `endfor`の直後に、接続の右辺となる式または`cycle`を置く。
- 末尾の式はループ変数を見ない。0.32と同じく、`endfor`後は外側環境へ戻る。
- 末尾がPointまたはPathなら結果はPath、`cycle`ならClosedPathとする。
- 空反復の実行時結果は空のpathである。型付き層は実行回数に関係なくPath / ClosedPathを与え、断片と末尾を検査する。空反復の`cycle`末尾はMPLIBが失敗するため、型付き層はClosedPathとして検査し、実行時はMPLIBに任せる。

### 2.4 文形式との切り分け

同じ予約語を共有するため、文脈で形式を決める。

```text
statement position  -> for_statement    (0.32。終端は endfor;)
expression position -> for_expression   (0.33。終端は endfor + 末尾)
```

- 代入右辺、方程式の辺、マクロ引数、描画オペランド、括弧内、式マクロ本体は式位置である。
- `vardef`本体では、対応する`endfor`の直後が`;`なら文形式、式の継続なら式形式とする。入れ子の`endfor`を数えてから決める。
- 式形式の`endfor`は後続セミコロンを消費しない。

## 3. 型規則案

```text
fragment Point  --  tail Point       = Path
fragment Path   --  tail Point       = Path
fragment Path   --  tail Path        = Path
fragment Point  --  tail cycle       = ClosedPath
fragment Path   --  tail cycle       = ClosedPath
fragment Point  ..  tail Point       = Path
fragment Path   ..  tail Point       = Path
fragment Path   ..  tail Path        = Path
fragment Point  ..  tail cycle       = ClosedPath
fragment Path   ..  tail cycle       = ClosedPath
```

ClosedPathはPathとして断片や末尾に使える。閉路同士をつないでも結果はPathである。`cycle`末尾だけClosedPathにする。

- ループ本体は外側環境の複製にループ変数をScalarとして足した環境で、断片の式だけを検査する。
- 末尾は外側環境で検査する。
- ループが0回でも断片と末尾を検査する。
- 0.33ではループ後の値のマージやdefinite assignmentを追跡しない。

## 4. 対象外

0.33では次を扱わない。

- `(if odd(i):-fi w/2, i)`のトークン断片
- 生のpairリテラル`(i, 0)`
- LengthとScalarを混ぜた座標
- 値リスト`for i = 1, 3, 5:`
- `for item within picture:`
- `forsuffixes`、`forever`、`exitif`
- 数値や文字列を挿入する一般のトークン展開（`for i=1 upto 3: i+ endfor 0`）
- 断片の`tension` / `controls` / 方向指定
- 本体内のマクロ・中置演算子・外部シグネチャ定義
- 分岐後・ループ後のdefinite assignment解析
- 条件による型・閉路性の絞り込み

ばね図は引き続き`\startMPcode`または`untyped`で扱う。0.34候補はトークン断片の`if`とする。

## 5. 実装チェックリスト

### フェーズ A: 基準処理系の確認

- [x] ConTeXt、LuaMetaTeX、MPLIBの基準バージョンを記録する。
- [x] `p := for i=1 upto 3: (i,0)-- endfor origin;`を通常の`\startMPcode`で実行する。
- [x] `downto`と`step ... until`の式形式を実行する。
- [x] `..`と`cycle`末尾を実行する。
- [x] 空反復`for i=2 upto 1: (i,0)-- endfor origin;`の結果型を記録する。
- [x] 空反復の`cycle`末尾が受理されるか記録する。
- [x] `endfor origin -- (4,0)`の結合を確認する。
- [x] `endfor origin scaled 2`と`(for ... endfor origin) scaled 2`の差を確認する。
- [x] ループ変数が末尾から見えるか確認する。
- [x] `vardef`が文形式`for ... endfor;`のあと戻り式を返す形を確認する。
- [x] `vardef`が戻り式だけを式形式`for`にする形を確認する。
- [x] 数値挿入`x := for i=1 upto 3: i+ endfor 0;`を確認し、0.33の対象外として固定する。
- [x] 実機結果から0.33の末尾の層、空反復、結果型を固定する。

基準確認結果（2026-08-28）:

- ConTeXt LMTX 2025.06.12、LuaMetaTeX 2.11.07、MPLIB 3.15で確認した。
- `p := for i=1 upto 3: (i,0)-- endfor origin;`、`downto`、`step ... until`、`..`、`cycle`末尾、変数終値は動いた。
- 空反復`for i=2 upto 1: (i,0)-- endfor origin;`は空のpath（length 0）になった。pairにはならない。型付き層は常にPath / ClosedPathとする。
- 空反復の`cycle`末尾はMPLIBが`A primary expression can't begin with ';'`で失敗した。型付き層はClosedPathとして検査し、実行時はMPLIBに任せる。
- 末尾のループ変数`endfor (i,0)`は`Undefined x coordinate`になった。`i`は末尾から見えない。
- `endfor origin -- (4,0)`はforの後も`--`が続く。forはprimary、末尾はadditive、その後のpath joinは外側の接続である。
- `for i=1 upto 1: (10,0)-- endfor (1,0) scaled 2`は末尾だけをscaleする（firstx=10, lastx=2）。括弧で全体を囲むと全体がscaleする（firstx=20）。末尾は`parse_additive()`とする。
- 数値挿入`x := for i=1 upto 3: i+ endfor 0;`は6になった。0.33の対象外とする。
- `vardef`で文形式`for ... endfor;`のあと式形式`for`を戻りにできる。

### フェーズ B: 仕様の固定

- [x] [型付きMetaFun最小仕様.md](./型付きMetaFun最小仕様.md)を0.33開発版へ更新する。
- [x] `for_expression`を`primary`のEBNFへ追加する。
- [x] 文形式`for_statement`との終端の違いを記載する。
- [x] 接続断片が式一つと`--` / `..`であること、末尾が式または`cycle`であることを記載する。
- [x] ループ変数が断片限りのScalarであることを記載する。
- [x] Path / ClosedPathの結果規則を記載する。
- [x] トークン断片と生pairが対象外であることを記載する。
- [x] 型消去で`for` / `endfor`を変更しないことを記載する。
- [x] [MetaFun型シグネチャ一覧.md](./MetaFun型シグネチャ一覧.md)へ0.33の行を追加する。
- [x] [型検査範囲拡張計画.md](./型検査範囲拡張計画.md)へ0.33の到達点を反映する。

### フェーズ C: 字句と文脈判別

- [x] 既存の`FOR` / `ENDFOR`を式位置でも使う。
- [x] `parse_primary`の式形式拒否を、式形式の解析へ置き換える。
- [x] 文位置の`for`は0.32の`parse_for_statement`のままにする。
- [x] 対応する`endfor`の直後を見て、`vardef`本体の文形式と戻り式を分ける。
- [x] 式形式の`endfor`が代入や描画の`;`を消費しないことを確認する。
- [x] `untyped`内部の`for`トークンには介入しない。

### フェーズ D: `for`式の構文解析

- [x] ループ変数、`=`、Scalar範囲、コロンを0.32と同じ規則で解析する。
- [x] 断片を一つの式として解析し、`--`または`..`を要求する。
- [x] `endfor`のあと末尾の式または`cycle`を要求する。
- [x] 入れ子の式形式`for`を再帰的に解析する。
- [x] 内側の`endfor`で外側の式形式`for`を誤って終了しない。
- [x] 断片が文である場合、末尾不足、範囲キーワード不足を個別診断する。
- [x] 成功時は制御構文を変更せずMPLIBへ渡す。

### フェーズ E: 型検査とスコープ

- [x] 断片の式がPointまたはPathなら受理する。
- [x] 末尾がPointまたはPath、あるいは`cycle`なら受理する。
- [x] Scalarなど非パスの断片・末尾を拒否する。
- [x] `cycle`末尾の結果をClosedPathにする。
- [x] それ以外の結果をPathにする。
- [x] ループ変数を断片でScalarとして参照できるようにする。
- [x] ループ変数を末尾と`endfor`後から参照できないようにする。
- [x] 0回反復でも断片と末尾の型不適合を拒否する。
- [x] 式マクロ本体と`vardef`戻り式の式形式`for`を検査する。
- [x] 代入、描画、文形式`for`本体、式形式`if`との併用を検査する。
- [x] 元`.tex`の行・列とキャレット位置を確認する。

### フェーズ F: 単体試験

- [x] `marks := for i = 1 upto 3: point(i, 0)-- endfor point(0, 0);`の最小成功試験を追加する。
- [x] 既存の`typed for only supports statement form`拒否試験を成功試験へ更新する。
- [x] `downto`と`step ... until`の成功試験を追加する。
- [x] `..`と`cycle`末尾の成功試験を追加する。
- [x] 範囲に変数を使う成功試験を追加する。
- [x] 式マクロ本体と`vardef`戻り式の成功試験を追加する。
- [x] `vardef`文列中の文形式`for`と、その後の戻り式を回帰試験する。
- [x] 描画オペランドと、式形式`if`を断片に含む成功試験を追加する。
- [x] 非パス断片、非パス末尾、末尾からのループ変数参照を拒否する試験を追加する。
- [x] 断片の文混在、末尾不足、式位置の終端誤りを拒否する試験を追加する。
- [x] 0.32までの全単体試験が引き続き通ることを確認する。

### フェーズ G: 実用フィクスチャと文書

- [x] `tests/fixtures/katametafun-valid.tex`へ式形式のパス接続`for`を追加する。
- [x] 既存の文形式`for`と文形式・式形式`if`を残し、併用する。
- [x] 型検査後のMetaPostソースをMPLIBが受理することを確認する。
- [x] 生成PDFが空でないことを確認する。
- [x] READMEへ最小例、文形式との違い、ばね図がまだ`untyped`であることを記載する。
- [x] 非パス断片の型エラー実例を追加する。
- [x] CHANGELOGへ0.33の変更を記載する。
- [x] 0.34候補としてトークン断片の`if`を記録する。

### フェーズ H: リリース判定

- [x] `git diff --check`を通す。
- [x] Lua単体試験を基準Nix環境で通す。
- [x] 型エラー実例の自己検査を基準Nix環境で通す。
- [x] ConTeXt / MPLIB縦断スモークを基準Nix環境で通す。
- [x] 0.32で受理した文形式`for`を壊していないことを確認する。
- [x] 方程式、Boolean比較、パス`tension ... and ...`、式形式`if`の回帰を確認する。
- [x] `untyped`内の既存`if` / `for`フィクスチャを壊していないことを確認する。
- [x] 仕様、README、CHANGELOG、計画の版表記を揃える。
- [x] モジュールのバージョンを`0.33.0`に確定する。
- [x] ワークツリーへ生成物が残っていないことを確認する。
- [x] 差分全体をレビューする。
- [x] `Release katametafun 0.33.0`としてコミットする。

## 6. 完成条件

次をすべて満たしたとき0.33を完成とする。

1. Scalar範囲の式形式`for`を、`--` / `..`断片と末尾式 / `cycle`で解析できる。
2. ループ変数が断片限りのScalarであり、末尾や`endfor`後へ漏れない。
3. 断片と末尾を実行回数に関係なく型検査できる。
4. 非パス断片、末尾不足、文混在を元ソース位置つきで拒否できる。
5. 文形式`for`、文形式・式形式`if`、`vardef`戻り、描画オペランドと両立する。
6. 型消去後の式形式`for`を配布版MPLIBが受理し、実用フィクスチャがPDFを生成する。
7. 0.32までの全試験と`untyped`互換経路を維持する。
8. 仕様、試験、README、型エラー実例、変更履歴が実装と一致する。

## 7. 0.34以降への引き継ぎ

制御構文の次候補は、0.33の利用実績と実装コストを見て着手順を決める。属するかは別軸である。

1. 式中へ符号だけを挿入するトークン断片の`if`。
2. 断片の方向指定、`tension`、`controls`。
3. `forsuffixes`。
4. `forever`と`exitif`。
5. 分岐後・ループ後のdefinite assignment解析。
6. 条件による型・閉路性の絞り込み。

トークン断片の`if`を追加する場合は、空分岐の再解禁、結果型のない構文、パス座標リテラルとの境界を別計画で決める。ばね図を型付きにするには、それに加えて`odd`と混在座標の扱いも必要である。

描画修飾の欠け（`dashed`、`drawarrow withpen`）は、この制御構文の列とは独立である。選んだ描画抽象に属するため将来の型付き表層の対象であり、着手版は[型検査範囲拡張計画](./型検査範囲拡張計画.md)で決める。手元の図に出たかは会員資格にしない。

## 8. 関連文書

- [型付きMetaFun-0.32計画.md](./型付きMetaFun-0.32計画.md)
- [型付きMetaFun-0.31計画.md](./型付きMetaFun-0.31計画.md)
- [型検査範囲拡張計画.md](./型検査範囲拡張計画.md)
- [型付きMetaFun最小仕様.md](./型付きMetaFun最小仕様.md)
- [MetaFun型シグネチャ一覧.md](./MetaFun型シグネチャ一覧.md)
