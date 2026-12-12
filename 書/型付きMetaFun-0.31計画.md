# 型付き MetaFun 0.31 計画

- 作成日: 2026-08-28
- 基準バージョン: 0.30.0
- 状態: 完了
- 主題: 値を返す式形式の型付き`if`
- 実装経路: Lua 前処理。型消去後は配布版MPLIBで実行する

## 1. 目標

0.31では、Boolean条件で値を選ぶ型付き`if`を追加する。

```metapost
boolean highlighted;
color ink;
path route, chosen;

ink := if highlighted: darkred else: darkgreen fi;
chosen := if arclength route > 10cm: route else: fullcircle fi;
draw chosen withcolor ink;
```

条件と全分岐をMPLIB実行前に検査し、実行時に選ばれない分岐も静的に検査する。0.31は値を返す式形式だけを足し、トークン断片の条件展開、ループ、分岐後の代入状態解析は別版へ送る。0.30の文形式`if ... fi;`は維持する。

## 2. 採用する構文案

```text
if_expression = "if" expression ":" expression
                ("elseif" expression ":" expression)*
                "else" ":" expression
                "fi" ;
```

式形式の終端は`fi`であり、直後のセミコロンは囲んでいる代入・描画・方程式のものである。文形式の`fi;`と混ぜない。

`if_expression`は`primary`とする。基準MPLIBでは`if ... fi + 3`と`(if ... fi) + 3`が同じ値になり、加算の右辺、`scaled`、`draw`、パス接続のオペランドにも置ける。

### 2.1 条件

- `if`と各`elseif`の条件はBooleanでなければならない。
- 0.29の比較・論理演算と、0.30と同じ`if x = y:`のコロン終端比較を使える。
- 未決定numericを含む比較の実行時診断はMPLIBに任せる。
- 条件が`true` / `false`の定数でも、到達不能分岐を省略せず全分岐を検査する。

### 2.2 分岐

- 各分岐は式一つに限る。宣言、代入、方程式、描画、マクロ定義、`untyped`は置かない。
- `elseif`は0個以上とする。
- 値を返すため`else`を必須とする。欠けた場合は元位置つきの構文エラーにする。MPLIBは取られた分岐にトークンがあるときだけ成功し、偽分岐で`else`が無いと`An expression can't begin with ';'`になる。型付き層は実行経路によらない静的な値を要求する。
- 空の分岐は拒否する。MPLIBは空の偽分岐を許すが、空の真分岐を代入すると同じ診断で失敗する。
- トークンを差し込む`(if odd(i):-fi w/2, i)`は対象外のまま`untyped`または`unchecked`へ送る。
- `else`は最後の`elseif`より後にだけ置ける。
- 入れ子の式形式`if`を受理し、最も内側の`fi`へ対応させる。
- 式形式の分岐の中に文形式の`if`は置かない。必要な描画分岐は0.30の文形式を使う。

### 2.3 文形式との切り分け

同じ予約語を共有するため、文脈で形式を決める。

```text
statement position  -> if_statement     (0.30。終端は fi;)
expression position -> if_expression    (0.31。終端は fi)
```

- 代入右辺、方程式の辺、マクロ引数、描画オペランド、括弧内、式マクロ本体は式位置である。
- `vardef`本体では、文形式`if ... fi;`を文列として受理し、戻り式の位置では式形式`if ... fi`を受理する。
- 判別は、対応する`fi`の直後が`SEMICOLON`なら文形式、`ENDDEF`や式の継続なら式形式とする。入れ子の`fi`を数えてから決める。
- 式形式の`fi`は後続セミコロンを消費しない。`vardef`で戻り式の直後に`fi;`を置くと、MPLIBは`Isolated expression`として失敗する。

## 3. 型規則案

全分岐の結果型を合流し、その型を`if`式の型とする。

```text
join(T, T)                    = T
join(Path, ClosedPath)        = Path
join(ClosedPath, Path)        = Path
join(T, U)                    = error   (otherwise)
```

- `ClosedPath <: Path`だけを合流に使う。Scalar / Length、Color / CmykColor、Point / Vectorは合流しない。
- 分岐が3つ以上なら、左から順に`join`する。
- 代入先がある場合も、先に`if`の型を決めてから`is_assignable`する。`closedpath c; c := if true: fullcircle else: (A -- B) fi;`は、`if`の型がPathになるため拒否する。
- 選ばれない分岐の型不適合も拒否する。
- 式形式の分岐は宣言を導入しないため、0.30の分岐局所環境は不要である。外側環境を読み、分岐内で環境を変えない。

## 4. 対象外

0.31では次を扱わない。

- 式の途中へ演算子や符号だけを挿入するトークン断片
- 式形式の分岐に文列を置く形（`if c: draw p; 1 else: 2 fi`）
- `else`なしの式形式
- 分岐後のdefinite assignment解析
- 条件による型・閉路性の絞り込み
- `for`、`forsuffixes`、`forever`、`exitif`
- `begingroup` / `endgroup`の型環境との統合
- 文形式`if`の終端規則の変更
- 分岐内で定義したマクロ・中置演算子・外部シグネチャ

トークン断片が必要な既存例（ばね図の`if odd(i):-fi`）は、引き続き`\startMPcode`または`untyped`で扱う。

## 5. 実装チェックリスト

### フェーズ A: 基準処理系の確認

- [x] ConTeXt、LuaMetaTeX、MPLIBの基準バージョンを記録する。
- [x] `value := if true: 1 else: 2 fi;`を通常の`\startMPcode`で実行する。
- [x] `elseif`を含む式形式を実行する。
- [x] `else`を欠いた`value := if true: 1 fi;`のMPLIB診断を記録する。
- [x] 空分岐`if true: else: 1 fi`の可否を記録する。
- [x] `value := if true: 1 else: 2 fi + 3;`の結合を確認する。
- [x] `(if true: 1 else: 2 fi) + 3`と括弧付きの差を確認する。
- [x] `A -- if true: B else: C fi`がPath接続として受理されるか確認する。
- [x] `value := if true: draw origin; 1 else: 2 fi;`が文混在として動くか確認する。
- [x] `(if odd(1):-fi 1)`のトークン断片が式形式と別物であることを再確認する。
- [x] 式形式の`fi`と`fi;`の差を、代入・`vardef`戻り・括弧内で確認する。
- [x] `vardef`が文形式の`if ... fi;`のあと戻り式を返す形を確認する。
- [x] `vardef`が戻り式だけを式形式`if`にする形を確認する。
- [x] 実機結果から0.31の終端、`else`必須、分岐を式一つに限る規則を固定する。

基準確認結果（2026-08-28）:

- ConTeXt LMTX 2025.06.12、LuaMetaTeX 2.11.07、MPLIB 3.15で確認した。
- `value := if true: 1 else: 2 fi;`、`elseif`、入れ子、`if x = 0:`を受理した。加算の左辺・右辺、`scaled`、`draw`、`A -- if ... fi`も受理した。`if ... fi + 3`は括弧付きと同じく4になった。
- `else`なしは、取られた分岐に値があるときだけ成功する。`if false: 1 fi`は`An expression can't begin with ';'`で失敗する。型付き層は`else`を必須とする。
- 空分岐も実行経路依存である。`if false: else: 1 fi`は1を返すが、`if true: else: 1 fi`は同じ診断で失敗する。型付き層は空分岐を拒否する。
- 分岐内の`draw`は、取られた分岐では`An expression can't begin with 'addto'`で失敗し、取られなかった分岐では成功する。型付き層は文混在を静的に拒否する。
- `(if odd(1):-fi 1, 2)`は`(-1,2)`、偶数では`(1,2)`になる。これは値を返す式形式ではなくトークン断片であり、0.31の対象外とする。
- `vardef`の戻りを`if true: 1 else: 0 fi`にすると成功し、`fi;`を付けると`Isolated expression`になる。文形式`if ... fi;`のあと戻り式を置く形は従来どおり成功する。
- 代入の`value := if ... fi;`では、セミコロンは代入のものであり式形式の一部ではない。

### フェーズ B: 仕様の固定

- [x] [型付きMetaFun最小仕様.md](./型付きMetaFun最小仕様.md)を0.31開発版へ更新する。
- [x] `if_expression`を`primary`のEBNFへ追加する。
- [x] 文形式`if_statement`との終端の違いを記載する。
- [x] Boolean条件、`elseif`、必須の`else`、式一つの分岐を記載する。
- [x] 全分岐の検査とPath / ClosedPathの合流を記載する。
- [x] `vardef`本体での文形式と式形式の切り分けを記載する。
- [x] トークン断片と文混在が対象外であることを記載する。
- [x] 型消去で`if` / `elseif` / `else` / `fi`を変更しないことを記載する。
- [x] [MetaFun型シグネチャ一覧.md](./MetaFun型シグネチャ一覧.md)へ0.31の行を追加する。
- [x] [型検査範囲拡張計画.md](./型検査範囲拡張計画.md)へ0.31の到達点を反映する。

### フェーズ C: 字句と文脈判別

- [x] 既存の`IF` / `ELSEIF` / `ELSE` / `FI`トークンを式位置でも使う。
- [x] `parse_primary`の式形式拒否を、式形式の解析へ置き換える。
- [x] 文位置の`if`は0.30の`parse_if_statement`のままにする。
- [x] 対応する`fi`の直後を見て、`vardef`本体の文形式と戻り式を分ける。
- [x] 式形式の`fi`が代入や描画の`;`を消費しないことを確認する。
- [x] `untyped`内部の`if`トークンには介入しない。

### フェーズ D: `if`式の構文解析

- [x] `if`条件を一つの式として解析し、コロンを要求する。
- [x] 各分岐を一つの式として解析する。
- [x] 0個以上の`elseif`条件と式を解析する。
- [x] `else`式を必須として解析する。
- [x] 最後に`fi`を要求し、セミコロンは要求しない。
- [x] 入れ子の式形式`if`を再帰的に解析する。
- [x] 内側の`fi`で外側の式形式`if`を誤って終了しない。
- [x] `else`後の`elseif`を拒否する。
- [x] 二つ目の`else`を拒否する。
- [x] `else`不足、コロン不足、分岐が式でないことを個別診断する。
- [x] 成功時は制御構文を変更せずMPLIBへ渡す。

### フェーズ E: 型検査

- [x] `if`条件がBooleanなら受理する。
- [x] 各`elseif`条件がBooleanなら受理する。
- [x] 全分岐が同じ型なら、その型を結果とする。
- [x] PathとClosedPathの混在をPathへ合流する。
- [x] ScalarとLengthなど合流できない組合せを拒否する。
- [x] 選ばれない分岐の型不適合も拒否する。
- [x] 式マクロ本体と`vardef`戻り式の式形式`if`を検査する。
- [x] 代入、描画、マクロ引数、パス接続のオペランドとして検査する。
- [x] 分岐内の文・宣言・定義を専用診断で拒否する。
- [x] 元`.tex`の行・列とキャレット位置を確認する。

### フェーズ F: 単体試験

- [x] `value := if true: 1 else: 2 fi;`の最小成功試験を追加する。
- [x] 既存の`expression-form-if`拒否試験を成功試験へ更新する。
- [x] 比較条件と`not` / `and` / `or`条件の成功試験を追加する。
- [x] 複数の`elseif`と必須`else`の成功試験を追加する。
- [x] 入れ子の式形式`if`成功試験を追加する。
- [x] Path / ClosedPathの合流成功試験を追加する。
- [x] 式マクロ本体と`vardef`戻り式の成功試験を追加する。
- [x] `vardef`文列中の文形式`if`と、その後の戻り式を回帰試験する。
- [x] 描画オペランドとパス接続の成功試験を追加する。
- [x] 非Boolean条件を拒否する試験を追加する。
- [x] 分岐型の不一致を拒否する試験を追加する。
- [x] `else`不足、空分岐、文混在、不正な分岐順を拒否する試験を追加する。
- [x] ClosedPathへの代入が開路分岐で失敗する試験を追加する。
- [x] 0.30までの全単体試験が引き続き通ることを確認する。

### フェーズ G: 実用フィクスチャと文書

- [x] `tests/fixtures/katametafun-valid.tex`へ式形式の条件付き値を追加する。
- [x] 既存の文形式`if`（`image`内）を残し、式形式と併用する。
- [x] 型検査後のMetaPostソースをMPLIBが受理することを確認する。
- [x] 生成PDFが空でないことを確認する。
- [x] READMEへ最小例、`else`必須、文形式との違いを記載する。
- [x] トークン断片は`unchecked`または`untyped`が必要だと記載する。
- [x] 分岐型不一致の型エラー実例を追加する。
- [x] CHANGELOGへ0.31の変更を記載する。
- [x] 0.32候補としてトークン断片と型付き`for`を記録する。

### フェーズ H: リリース判定

- [x] `git diff --check`を通す。
- [x] Lua単体試験を基準Nix環境で通す。
- [x] 型エラー実例の自己検査を基準Nix環境で通す。
- [x] ConTeXt / MPLIB縦断スモークを基準Nix環境で通す。
- [x] 0.30で受理した文形式`if`を壊していないことを確認する。
- [x] 方程式、Boolean比較、パス`tension ... and ...`の回帰を確認する。
- [x] `untyped`内の既存`if` / `for`フィクスチャを壊していないことを確認する。
- [x] 仕様、README、CHANGELOG、計画の版表記を揃える。
- [x] モジュールのバージョンを`0.31.0`に確定する。
- [x] ワークツリーへ生成物が残っていないことを確認する。
- [x] 差分全体をレビューする。
- [x] `Release katametafun 0.31.0`としてコミットする。

## 6. 完成条件

次をすべて満たしたとき0.31を完成とする。

1. Boolean条件の式形式`if`、複数`elseif`、必須の`else`、入れ子を解析できる。
2. 各分岐が式一つであり、全分岐を実行経路に関係なく型検査できる。
3. 同じ型、およびPath / ClosedPathの合流を結果型にできる。
4. 非Boolean条件、分岐型の不一致、`else`不足、文混在、終端不足を元ソース位置つきで拒否できる。
5. 文形式`if ... fi;`と式形式`if ... fi`を文脈で切り分け、`vardef`と両立する。
6. 代入、描画、マクロ引数、式マクロ、`vardef`戻り式と両立する。
7. 型消去後の式形式`if`を配布版MPLIBが受理し、実用フィクスチャがPDFを生成する。
8. 0.30までの全試験と`untyped`互換経路を維持する。
9. 仕様、試験、README、型エラー実例、変更履歴が実装と一致する。

## 7. 0.32以降への引き継ぎ

0.31の利用実績を見て、次の順に必要性を評価する。

1. 式中へトークン断片を挿入するMetaPost固有の条件展開。
2. 単純なScalar範囲の型付き`for`。
3. 分岐後のdefinite assignment解析。
4. 分岐条件に基づく型・閉路性の絞り込み。

トークン断片を追加する場合は、空分岐の再解禁、結果型のない構文、パス座標リテラルとの境界を別計画で決める。`for`を追加する場合は、ループ変数のスコープと、文形式に限定するか式形式も許すかを先に決める。

## 8. 関連文書

- [型付きMetaFun-0.30計画.md](./型付きMetaFun-0.30計画.md)
- [型検査範囲拡張計画.md](./型検査範囲拡張計画.md)
- [型付きMetaFun最小仕様.md](./型付きMetaFun最小仕様.md)
- [MetaFun型シグネチャ一覧.md](./MetaFun型シグネチャ一覧.md)
