# 変更履歴

## 1.0.0 — 2026-08-30

- MetaFun 既存の `node`・`z`・`start`・`stop` と衝突していた識別子の例を、利用者固有の `kmnode`・`kmz`・`kmstart`・`kmstop` へ変更した。
- 数値suffixを含む型付き宣言をMPLIBのsuffix family構文へ変換し、実行時の `Illegal suffix of declared variable` を修正した。
- 実行スモーク例の値リスト `1, 3, 5` と配列の初期化添字が一致していなかった問題を修正した。
- `for ... within ...` の誤った Path 型規則を、MetaPost本来のPicture内オブジェクト走査へ修正した。
- 生のMetaFunでは無効な `endfor {dir ...} cycle` を拒否し、方向指定を反復断片の最終点側に置くよう診断を追加した。
- 生のMetaFunでは無効な `-- {dir ...} cycle` を型検査で拒否し、点に方向を付けた有効な閉路を案内するよう修正した。
- `dashed evenly` / `withdots` / `dashpattern(...)` の後に `scaled Scalar` を付け、破線模様の間隔を調整できるようにした。
- `label.top` / `thelabel.top` など、上下左右と斜め四方向の位置付きラベルを追加した。
- `mtxrun --script katametafun --compile` を追加し、`.型.mp` を型検査・型消去して通常の `.mp` へ出力できるようにした。`--check` による無出力の検査と `--output` による出力先指定も行える。
- Lua 公開 API に `transform_file` と `compile_file` を追加した。生成物は同一ディレクトリの一時ファイルから置き換え、型エラー時に既存出力を変更しない。

## 0.45.0 — 2026-08-29

- 内部識別子をエスペラント（x-システム: `cx` `gx` `hx` `jx` `sx` `ux`）に改名し、関数と主要表へ日本語コメントを置いた。公開 API（`transform` / `process` / `format_diagnostic`）と診断の英語フィールドは変えていない。
- 表層の型名へエスペラント別名（`skalaro`、`punkto`、`vektoro`、`vojo`、`fermitavojo`、`plumo`、`transformo`、`longo`、`angulo`、`bildo`、`koloro`、`cmykkoloro`、`cxeno`、`bulea`）を追加した。英語・漢語と同じ位置（宣言、コンストラクタ、マクロ注釈、中置演算子）で使え、一つのブロック内で混在できる。

## 0.44.0 — 2026-08-28

- 配列の要素型を、宣言できるすべての型へ広げた。`path[]`、`closedpath[]`、`pen[]`、`length[]` など。
- 添字規則は 0.43 のままとする。三次元以上、suffix 引数付きマクロ、suffix 付きラベルは対象外である。

## 0.43.0 — 2026-08-28

- 二次元配列（`scalar grid[][]`、`grid[i][j]`）を追加した。要素型は Scalar、Point、Color、CmykColor である。
- 一次元配列と同じく、添字は Scalar とする。二次元配列はちょうど二つの添字を要求する。
- 三次元以上、Path / Pen など他型の配列、suffix 引数付きマクロ、suffix 付きラベルは対象外である。

## 0.42.0 — 2026-08-28

- ドット付き名前（`kmnode.kmstart`、`a.b.c`、`点.原点`）を一つの identifier として受理した。根の名前 `kmnode` と `kmnode.kmstart` は別である。
- 数値 suffix の直後の letter suffix（`kmz1r`、`kmz1l`）を一つの identifier として受理した。
- `.` の直後が数字の場合と `..` は従来どおり数値リテラルとパス接続であり、名前には取り込まない。
- 連続する `]` を一つの記号として読まないようにし、`t[palette[1], palette[2]]` のような入れ子の添字を受理する。
- 多次元配列、suffix 引数付きマクロ、suffix 付きラベルは対象外である。

## 0.41.0 — 2026-08-28

- `Color / Scalar` と `CmykColor / Scalar` を追加した。成分ごとの除算とする。
- `Scalar[Color, Color]` と `Scalar[CmykColor, CmykColor]` による色補間を追加した。
- `point[]`、`color[]`、`cmykcolor[]` 宣言と Scalar 添字アクセスを追加した。多次元配列は対象外である。
- `draw Picture withpen Pen` の拒否を維持した。MetaPost の picture 分岐との整合を文書で確認した。

## 0.40.0 — 2026-08-28

- 値リスト `for i = a, b, c` を追加した。各値は Scalar で、ループ変数は本体限りの Scalar とする。
- `for item within picture` を追加した。右辺とループ変数は Picture とする。
- 式形式 `for` の反復断片で方向指定を受理し、`endfor cycle` の結果を ClosedPath とする。
- 字句解析で数値 suffix 識別子（`kmz1`、`点1` など）を一つの identifier として受理した。
- `scalar name[]` 宣言と Scalar 添字 `name[i]` の読み書きを追加した。Scalar 配列のみが対象である。
- 互換する描画修飾子（`withpen`、`withcolor`、`dashed`、`withopacity`）四種併用の試験を追加した。`withtransparency` と `withopacity` の併用拒否は維持する。

## 0.39.0 — 2026-08-28

- 通常の `--` / `..` 接続で、直前の点に方向を付けた閉路を追加した。結果は ClosedPath とする。
- `forever` / `exitif` / `exitunless` を追加した。typed `for`、`forsuffixes`、`if` 分岐内でも使える。
- 生 pair と `point(...)` / `vector(...)` で `(Scalar, Length)` と `(Length, Scalar)` を Point として受理した。
- `forsuffixes S = id1, id2, ...` を追加した。本体は各対象 identifier へエイリアスして検査する。
- `fill ClosedPath withpen Pen` を追加した。Picture への `withpen` 拒否は維持する。

## 0.38.0 — 2026-08-28

- `draw` / `fill` / `drawarrow` へ `dashed evenly` / `withdots` / `dashpattern(on/off ...)` を追加した。`on` / `off` 値は Scalar または Length とする。
- `withopacity Scalar` と `withopacity (Scalar, Scalar)` を追加した。`withtransparency` とは併用しない。
- `fill withpen` と Picture への `withpen` は拒否したままとする。

## 0.37.0 — 2026-08-28

- `drawarrow Path/ClosedPath withpen Pen`を追加した。`withcolor` / `withtransparency`と各一つまで併用できる。
- `fill withpen`と Picture への`withpen`は拒否したままとする。

## 0.36.0 — 2026-08-28

- 式形式`for`の断片へ、通常のパス接続と同じ方向指定、`tension`、`controls`を付けられるようにした。
- `--`への`tension` / `controls`と`{ Point }`を、0.18と同じ診断で拒否する。末尾の点の入射方向も検査する。

## 0.35.0 — 2026-08-28

- 生の pair リテラル`(Scalar, Scalar)`と`(Length, Length)`を Point として追加した。コンマ無しの括弧はグループ化のままとする。
- 混在座標と三項以上の色リテラルを専用診断で拒否する。Vector へは推論せず、`vector(...)`を維持する。`subpath (a, b)`は専用構文のままである。

## 0.34.0 — 2026-08-28

- 式の直前へ単項マイナスを差し込むトークン断片の`if`を追加した。分岐は空または`-`、`else`は省略可、結果型は後続の式とする。
- `odd Scalar -> Boolean`を前置演算として追加した。`odd(n)`と`odd n`を受理する。
- 非Boolean条件、Pointなどへ符号を付けること、Lengthの`odd`、分岐混在、オペランド不足を専用診断で拒否する。生pairは0.35候補とした。

## 0.33.0 — 2026-08-28

- Scalar範囲の式形式`for`を追加した。断片はPointまたはPathと`--` / `..`、末尾はPoint / Path / `cycle`とし、結果はPathまたはClosedPathにする。ループ変数は断片限りのScalarとする。
- 非パス断片、末尾不足、文混在、断片の`tension` / `controls` / 方向指定を専用診断で拒否する。トークン断片の`if`と生pairは0.34候補とした。

## 0.32.0 — 2026-08-28

- Scalar範囲の文形式`for` / `upto` / `downto` / `step ... until` / `endfor;`を追加した。ループ変数は本体限りのScalarとし、本体内宣言は`endfor`後へ出さない。
- 非Scalar範囲、終端不足、式位置の`for`、本体内のマクロ・中置演算子・外部定義を専用診断で拒否する。式形式の`for`とトークン断片は0.33候補とした。

## 0.31.0 — 2026-08-28

- Boolean条件の式形式`if` / `elseif` / `else` / `fi`を追加した。各分岐は式一つで`else`は必須とし、同じ型またはPath / ClosedPathの合流を結果型とする。
- 文形式`if ... fi;`と式形式`if ... fi`を文脈で切り分け、`vardef`の戻り式でも使えるようにした。トークン断片と分岐内の文混在は対象外とした。

## 0.30.0 — 2026-08-28

- Boolean条件の文形式`if` / `elseif` / `else` / `fi;`を追加した。入れ子と空分岐を許可し、実行経路にかかわらず全分岐を静的に検査する。
- 各分岐を同じ外側型環境の複製から検査し、分岐内の宣言が他分岐や`fi`後へ漏れないスコープを追加した。
- 非Boolean条件、不正な分岐順、終端不足、分岐内のマクロ・中置演算子・外部定義を専用診断で拒否する。式形式の`if`は0.31候補とした。

## 0.29.0 — 2026-08-28

- `boolean` / `真偽型`、`true` / `false`、`not` / `and` / `or`を追加した。
- Scalar、Length、Angleの同型比較`<`、`<=`、`>`、`>=`、`=`、`<>`を追加し、`=` / `<>`はBoolean同士にも対応した。
- 文レベルの`=`方程式を維持し、代入右辺の等値比較はMPLIB互換のため括弧を必須とした。比較連鎖と異次元比較は型付き層で拒否する。

## 0.28.0 — 2026-08-28

- `point Scalar of Path -> Point`、`direction Scalar of Path -> Vector`、`subpath (Scalar, Scalar) of Path -> Path` を追加した。三構文は ClosedPath も入力にできる。
- `point(...)` コンストラクタと `point (...) of ...` をコンマの有無で文脈的に判別する。
- `subpath` の結果は常に Path とし、位置・区間パラメーターは Scalar に限定する。値域は MPLIB の実行時意味に任せる。

## 0.27.0 — 2026-08-28

- `extern def` による外部マクロの型シグネチャ宣言を追加した。既存 MetaFun または `untyped` 内の実装を解析せず、宣言後の呼出しについて引数個数、引数型、式と文の区別を検査する。
- 外部宣言は改行以外を空白へ置換して消去し、元ソースの行対応を保つ。`extern` は `extern def` の位置だけで文脈的なキーワードとなり、それ以外では識別子として使える。
- `unchecked T { ... }` を追加した。内部の生 MetaFun 式は未検査のまま明示型 `T` を与え、外側の代入、演算、マクロ呼出し、描画文から型検査を再開する。
- 未検査式の波括弧は型消去時に丸括弧へ変え、周囲の演算子に対して一つの式であることを保つ。入れ子の波括弧、文字列、コメントを区別して走査する。
- `xscaled`、`yscaled`、`slanted`、`reverse Path`、`arclength Path`、`unitvector Vector`、`angle Vector`、`boundingbox Path` の型検査を追加した。
- `extern def` と `unchecked` の信頼境界、検出できない虚偽の型表明、安全な利用基準を README と仕様へ記載した。
- 外部マクロの引数型不一致と、未検査式の明示型不一致を型エラー実例集へ追加した。

## 0.26.0 — 2026-08-27

- `String` 型と `string` / `文字列型` 宣言、文字列リテラル、`String & String`、`decimal Scalar` を追加した。String へは `:=` で代入し、`=` 方程式は拒否する。
- `textext(String) -> Picture`、`thelabel(String, Point) -> Picture`、`label(String, Point) -> Statement` を組み込みシグネチャとして追加した。
- 型消去後の MetaPost ソースを verbatim catcode で `\startMPcode` へ渡すようにし、`endgroup`、`%`、`$`、バックスラッシュが TeX に再解釈される注入境界の問題を修正した。
- MetaPost の `begingroup` / `endgroup` と TeX 特殊文字を含む型付きブロックが、空でない図を生成する回帰テストを追加した。

## 0.25.0 — 2026-08-27

- 12 種類の型に漢語の別名（`量型`、`長型`、`角度型`、`点型`、`向量型`、`経路型`、`閉路型`、`筆型`、`変換型`、`図型`、`色型`、`四色型`）を追加した。
- 漢語の型名は宣言、コンストラクタ、マクロの引数・戻り型、中置演算子の型注釈で使える。

## 0.24.0 — 2026-08-27

- 識別子の文字クラスとトークン境界をMPLIBのUTF-8モードに合わせ、漢字・ひらがな・カタカナを使えるようにした。
- ASCII数字はMPLIBと同じく識別子へ結合せず、未対応の数値suffixとして扱う。
- 日本語識別子の宣言、式、代入、型エラーと、MPLIB 実行までを回帰テストに追加した。
- `for` / `if` を含む制御構文は引き続き `untyped` 境界で扱う。
- GitHub ActionsでLua単体テストと型エラー実例を自動検査するワークフローを追加した。

## 0.23.0 — 2026-08-21

型付き MetaFun の最初の完成版。

- Lua 前処理で `\startMPt` を型検査し、通常の MetaFun へ型消去する経路を完成させた。
- 幾何、単位、描画、色、変換、マクロ、中置演算子を含む 12 の意味型を実装した。
- `ClosedPath <: Path`、`Point` / `Vector` の分離、`Length` / `Angle` の次元規則を固定した。
- 元の行・列、該当箇所、利用可能な演算シグネチャを示す診断を実装した。
- Lua 単体テスト 113 件と、ConTeXt・MPLIB を通る5経路のスモークテストを完成させた。
- よくある誤りと修正方法を示す、自己検査可能な型エラー実例集を追加した。

0.30 以降の機能は、[型検査範囲拡張計画](./書/型検査範囲拡張計画.md) で必要性が確認されたものから扱う。
