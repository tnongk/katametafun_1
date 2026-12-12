# 型付き MetaFun 0.32 計画

- 作成日: 2026-08-28
- 基準バージョン: 0.31.0
- 状態: 完了
- 主題: 文形式の型付き`for`
- 実装経路: Lua 前処理。型消去後は配布版MPLIBで実行する

## 1. 目標

0.32では、Scalar範囲を走査する型付き`for`を追加する。

```metapost
scalar n;
path marks;
n := 5;
marks := origin -- origin;

for i = 1 upto n:
  draw origin -- point(i, 0);
endfor;
```

ループ変数と本体をMPLIB実行前に検査する。0.32は文形式の数値範囲だけを扱い、式の途中へパス断片を挿入する`for`、`forsuffixes`、`forever`、`exitif`は別版へ送る。0.30の文形式`if`と0.31の式形式`if`は維持する。

## 2. 採用する構文案

```text
for_statement = "for" identifier "=" expression bound ":" statement*
                "endfor" ";" ;
bound         = "upto" expression
              | "downto" expression
              | "step" expression "until" expression ;
```

表層の終端は`endfor;`に統一する。基準MPLIBが`endfor`単独と`endfor;`をどう扱うかはPhase Aで確認してから固定する。

`upto`、`downto`、`step`、`until`は`for`見出しの位置だけで文脈的なキーワードとする。それ以外では識別子として残す。`for`と`endfor`は予約語とする。

### 2.1 範囲

- ループ変数の初期値、`upto` / `downto`の終値、`step`の増分と`until`の終値はScalarでなければならない。
- LengthやAngleの範囲は拒否する。MPLIBではnumericとして動いても、型付き層は次元を混ぜない。
- 始値が終値を越える場合や、増分が0の場合は型エラーにしない。値域と停止条件はMPLIBに任せる。
- 未決定numericの範囲も静的には追跡しない。

### 2.2 本体

- 空の本体を許すかは基準MPLIBで確認して固定する。
- 入れ子の`for`と、本体の文形式`if`を受理する。
- 式形式`if`は本体の代入右辺など式位置で使える。
- 実装を小さく保つため、本体内の`def`、`vardef`、中置演算子定義、`extern def`は0.32では拒否する。通常の型宣言、代入、方程式、描画、文マクロ呼出し、`image`、`untyped`、入れ子の`if` / `for`は許可する。

### 2.3 文形式に限定する

`for`は文位置だけとする。式位置に現れた場合は、文形式だけ対応していることを診断する。

```metapost
% 0.32の対象外。ばね図は引き続き untyped
pat := for i=1 upto n-1: (i, 0)-- endfor origin;
```

この形は値を返すというより、パス接続のトークンを挿入する。0.31が式形式`if`からトークン断片を分けたのと同じ理由で、0.32では扱わない。

## 3. スコープ規則案

ループ本体は、`for`直前の外側型環境の複製に、ループ変数をScalarとして足した環境で検査する。

```text
outer environment
  └─ for body  -> copy + (loop variable : Scalar)
after endfor   -> original outer environment
```

- ループ変数は宣言なしで本体から参照できる。型はScalarに固定する。
- ループ変数は本体と内側の入れ子だけで使える。`endfor`後からは見えない。
- 外側に同名がある場合は本体で隠す。終了後は外側の束縛を復元する。
- 本体で同名を再宣言することは拒否する。
- 外側変数への代入、方程式、描画は本体で許可する。
- 本体内だけの宣言は`endfor`後へ出さない。MPLIBが実行後に残しても、型付き層は実行経路によらない静的保証を優先する。
- ループが0回でも本体は検査する。
- 0.32ではループ後の値のマージやdefinite assignmentを追跡しない。

## 4. 対象外

0.32では次を扱わない。

- `pat := for i=1 upto n: (i,0)-- endfor origin;`の式形式
- 値リスト`for i = 1, 3, 5:`
- `for item within picture:`
- `forsuffixes`
- `forever`、`exitif`、`exitunless`
- Length / Angleを添字にする範囲
- ループ変数をPointなどへ変えること
- 本体内のマクロ・中置演算子・外部シグネチャ定義
- トークン断片の条件展開
- 分岐後・ループ後のdefinite assignment解析
- 条件による型・閉路性の絞り込み

ばね図の`for i=1 upto n-1: (if odd(i):-fi w/2,i)--endfor`は、式形式とトークン断片の両方を含むため、引き続き`\startMPcode`または`untyped`で扱う。

## 5. 実装チェックリスト

### フェーズ A: 基準処理系の確認

- [x] ConTeXt、LuaMetaTeX、MPLIBの基準バージョンを記録する。
- [x] `for i=1 upto 3: draw origin; endfor;`を通常の`\startMPcode`で実行する。
- [x] `downto`と`step ... until`を実行する。
- [x] `endfor`、`endfor;`、直後に別文を置く各終端形式を確認する。
- [x] 空本体が受理されるか確認する。
- [x] 入れ子の`for`と、`for`本体の`if`を確認する。
- [x] `for i=1 upto n:`の`n`が変数でも動くことを確認する。
- [x] ループ変数が`endfor`後にMPLIB上で見えるか確認する。
- [x] 本体内のnumeric宣言が`endfor`後に残るか確認する。
- [x] 外側の同名変数をループが隠すか確認する。
- [x] `for i=1cm upto 3cm:`の実行時意味を記録する。
- [x] 式形式`p := for i=1 upto 3: (i,0)-- endfor origin;`を確認し、0.32の対象外として固定する。
- [x] `for i=1,3,5:`、`forsuffixes`、`forever`、`exitif`が別構文であることを確認する。
- [x] 実機結果から0.32の終端、空本体、ループ変数の局所規則を固定する。

基準確認結果（2026-08-28）:

- ConTeXt LMTX 2025.06.12、LuaMetaTeX 2.11.07、MPLIB 3.15で確認した。
- `upto`、`downto`、`step ... until`、入れ子、本体の`if`、変数終値、空本体を受理した。
- MPLIB自体は`endfor`と`endfor;`の両方を受理し、直後に別文を置いても動く。0.32の型付き表層は誤りを局所化するため`endfor;`に統一する。
- ループ変数は`endfor`後に`known`ではなかった。型付き層も本体限りのScalarとする。
- 本体内のnumeric宣言はMPLIBでは`endfor`後に残った。型付き層は実行経路によらない静的保証を優先し、本体局所とする。
- 外側の同名numericは本体で隠れ、`endfor`後に元の値へ戻った。型付き層も終了後に外側の束縛を復元する。
- `for i=1cm upto 3cm:`はnumericとして1ずつ進み、約28.35から84.35まで反復した。型付き層はLength / Angleの範囲を拒否する。
- `p := for i=1 upto 3: (i,0)-- endfor origin;`の式形式、値リスト、`forsuffixes`、`forever` / `exitif`は別構文として動いた。0.32の対象外とする。

### フェーズ B: 仕様の固定

- [x] [型付きMetaFun最小仕様.md](./型付きMetaFun最小仕様.md)を0.32開発版へ更新する。
- [x] `for_statement`をstatementのEBNFへ追加する。
- [x] Scalar範囲、`upto` / `downto` / `step until`、`endfor;`を記載する。
- [x] ループ変数が本体限りのScalarであることを記載する。
- [x] 本体を外側環境の複製から検査することを記載する。
- [x] 本体内で許可・拒否する文の一覧を記載する。
- [x] 式形式の`for`が対象外であることを記載する。
- [x] 型消去で`for` / `upto` / `downto` / `step` / `until` / `endfor`を変更しないことを記載する。
- [x] [MetaFun型シグネチャ一覧.md](./MetaFun型シグネチャ一覧.md)へ0.32の行を追加する。
- [x] [型検査範囲拡張計画.md](./型検査範囲拡張計画.md)へ0.32の到達点を反映する。

### フェーズ C: 字句解析と文分類

- [x] `for`と`endfor`を予約語として認識する。
- [x] `upto`、`downto`、`step`、`until`を`for`見出しの位置だけで文脈的に認識する。
- [x] `for`を構造化された文の開始として分類する。
- [x] `endfor`を本体の終端候補として分類する。
- [x] 文のない位置に現れた`endfor`を専用構文エラーにする。
- [x] `for`を式位置で使った場合、文形式だけ対応していることを診断する。
- [x] `untyped`内部の`for`トークンには介入しない。

### フェーズ D: `for`構文解析

- [x] ループ変数名を識別子として要求する。
- [x] `=`のあとに初期値の式を解析する。
- [x] `upto` / `downto`または`step ... until`を解析する。
- [x] コロンのあとに`endfor`まで文列を解析する。
- [x] 最後に`endfor;`を要求する。
- [x] 入れ子の`for`を再帰的に解析する。
- [x] 内側の`endfor`で外側のループを誤って終了しない。
- [x] `for`不足の対応として、`endfor`不足を開始位置と対応づけて診断する。
- [x] 範囲キーワードやコロン、`endfor`後セミコロンの不足を個別診断する。
- [x] 成功時は制御構文を変更せずMPLIBへ渡す。

### フェーズ E: 型検査とスコープ

- [x] 初期値と終値がScalarなら受理する。
- [x] `step`の増分がScalarなら受理する。
- [x] Length / Angle / Pointなどの範囲を拒否する。
- [x] ループ変数を本体でScalarとして参照できるようにする。
- [x] ループ変数を`endfor`後から参照できないようにする。
- [x] 外側の同名を本体で隠し、終了後に復元する。
- [x] 本体でのループ変数の再宣言を拒否する。
- [x] 本体の型不適合を、実行回数が0でも拒否する。
- [x] 本体内のマクロ・演算子・外部シグネチャ定義を専用診断で拒否する。
- [x] 本体の文形式`if`と式形式`if`を回帰確認する。
- [x] 元`.tex`の行・列とキャレット位置を確認する。

### フェーズ F: 単体試験

- [x] `for i = 1 upto 3: ... endfor;`の最小成功試験を追加する。
- [x] `downto`と`step ... until`の成功試験を追加する。
- [x] 範囲に変数を使う成功試験を追加する。
- [x] 空本体を採用する場合、その成功試験を追加する。
- [x] 入れ子の`for`成功試験を追加する。
- [x] 本体内の宣言・代入・方程式・描画・マクロ呼出しを試験する。
- [x] `image(...)`内の型付き`for`を試験する。
- [x] 文列`def`本体と`vardef`文列中の`for`を試験する。
- [x] ループ変数の非漏出と、外側同名の隠蔽を試験する。
- [x] 本体内の文形式`if`と式形式`if`を試験する。
- [x] 非Scalar範囲を型ごとに拒否する試験を追加する。
- [x] 構文欠落と式位置の`for`を拒否する試験を追加する。
- [x] 本体内の定義拒否と、選ばれない本体の型エラーを試験する。
- [x] 0.31までの全単体試験が引き続き通ることを確認する。

### フェーズ G: 実用フィクスチャと文書

- [x] `tests/fixtures/katametafun-valid.tex`へ数値範囲の`for`描画を追加する。
- [x] 既存の文形式`if`と式形式`if`を残し、`for`と併用する。
- [x] 型検査後のMetaPostソースをMPLIBが受理することを確認する。
- [x] 生成PDFが空でないことを確認する。
- [x] READMEへ最小例、ループ変数のスコープ、式形式が対象外であることを記載する。
- [x] ばね図の`for`は引き続き`untyped`が必要だと記載する。
- [x] 非Scalar範囲の型エラー実例を追加する。
- [x] CHANGELOGへ0.32の変更を記載する。
- [x] 0.33候補として式形式の`for`とトークン断片を記録する。

### フェーズ H: リリース判定

- [x] `git diff --check`を通す。
- [x] Lua単体試験を基準Nix環境で通す。
- [x] 型エラー実例の自己検査を基準Nix環境で通す。
- [x] ConTeXt / MPLIB縦断スモークを基準Nix環境で通す。
- [x] 0.31で受理した文形式・式形式`if`を壊していないことを確認する。
- [x] 方程式、Boolean比較、パス`tension ... and ...`の回帰を確認する。
- [x] `untyped`内の既存`if` / `for`フィクスチャを壊していないことを確認する。
- [x] 仕様、README、CHANGELOG、計画の版表記を揃える。
- [x] モジュールのバージョンを`0.32.0`に確定する。
- [x] ワークツリーへ生成物が残っていないことを確認する。
- [x] 差分全体をレビューする。
- [x] `Release katametafun 0.32.0`としてコミットする。

## 6. 完成条件

次をすべて満たしたとき0.32を完成とする。

1. Scalar範囲の文形式`for`を`upto`、`downto`、`step ... until`で解析できる。
2. ループ変数が本体限りのScalarであり、`endfor`後や外側へ漏れない。
3. 本体を実行回数に関係なく型検査できる。
4. 非Scalar範囲、終端不足、式位置の`for`、本体内の定義を元ソース位置つきで拒否できる。
5. 外側変数への代入、描画、マクロ呼出し、`image`、文列`def`、`vardef`、入れ子、文形式・式形式`if`と両立する。
6. 型消去後の`for`を配布版MPLIBが受理し、実用フィクスチャがPDFを生成する。
7. 0.31までの全試験と`untyped`互換経路を維持する。
8. 仕様、試験、README、型エラー実例、変更履歴が実装と一致する。

## 7. 0.33以降への引き継ぎ

0.32の利用実績を見て、次の順に必要性を評価する。

1. パス接続などを挿入する式形式の`for`。
2. 式中へ符号だけを挿入するトークン断片の`if`。
3. `forsuffixes`。
4. `forever`と`exitif`。
5. 分岐後・ループ後のdefinite assignment解析。
6. 条件による型・閉路性の絞り込み。

式形式の`for`を追加する場合は、各反復が同じ接続断片になること、空反復の結果型、`endfor`直後の式との結合を別計画で決める。

## 8. 関連文書

- [型付きMetaFun-0.31計画.md](./型付きMetaFun-0.31計画.md)
- [型付きMetaFun-0.30計画.md](./型付きMetaFun-0.30計画.md)
- [型検査範囲拡張計画.md](./型検査範囲拡張計画.md)
- [型付きMetaFun最小仕様.md](./型付きMetaFun最小仕様.md)
- [MetaFun型シグネチャ一覧.md](./MetaFun型シグネチャ一覧.md)
