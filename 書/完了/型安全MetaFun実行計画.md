# 型安全 MetaFun 実行計画

- 作成日: 2026-08-19
- 状態: 完了。0.23 の最終状態は [型付き MetaFun 0.23 完了記録](./型付きMetaFun-0.23計画.md)
- 調査元: [型安全化の現実性.md](./型安全化の現実性.md)

## 目標

LuaMetaTeX 上の MetaFun で利用できる、MetaPost らしい記法を保った型付き層を作る。まず Lua 前処理で小さく検証し、Lua と内蔵 MetaPost 処理系の境界を調べたうえで、LuaMetaTeX 本体の改造が必要かを判断する。

## 固定する制約

- [x] 最終実行環境を LuaMetaTeX + ConTeXt LMTX + MetaFun に限定する。
- [x] OS へ常設した TeX Live に依存しない。
- [x] 開発環境には現行 `shell.nix` の `texlive.combine` による極小・隔離 TeX Live を使う。
- [x] 初期実装は Lua 前処理とし、外部 Python 処理系を必須にしない。
- [x] 型消去後は通常の MetaFun コードとして実行できるようにする。
- [x] MetaFun 全体の完全な静的型付けは初期目標にしない。
- [x] 調査・試作の結果が出るまで LuaMetaTeX 本体の fork を前提にしない。
- [x] Lua 前処理を製品経路とし、本体改造は再検討条件が満たされるまで行わない。

## 完了条件

最初のマイルストーンは、次の全項目を満たした時点で完了とする。

- [x] `nix-shell` 内だけで ConTeXt/LuaMetaTeX のバージョンと実行パスを再現できる。
- [x] `\startMPt ... \stopMPt` 相当の最小インターフェースが動く。
- [x] `point` / `vector` の宣言を `pair` へ型消去し、MetaFun で描画できる。
- [x] `Point - Point -> Vector` と `Point + Vector -> Point` を受理する。
- [x] `Point + Point` を MetaPost 実行前に型エラーとして拒否する。
- [x] 型エラーに元 `.tex` の行番号と問題の式を表示する。
- [x] 通常の MetaFun マクロと型付きコードを同じ図で併用できる。
- [x] 設計判断、実験結果、未解決事項を Markdown に残す。

## フェーズ 0: 再現可能な基準線

- [x] `nix-shell --pure` で開発シェルを起動する。
- [x] `context --version`、`luametatex --version`、`which context`、`which luametatex` を記録する。
- [x] `shell.nix` が必要とする TeX Live パッケージを一覧化する。
- [x] システム側の TeX/ConTeXt を参照していないことを `PATH` と実行パスで確認する。
- [x] 最小の `\startMPcode` から PDF を生成するスモークテストを追加する。
- [x] 生成 PDF の存在と 1 ページ以上あることを自動確認する。
- [x] スモークテストの実行手順を README に書く。

### 判定ゲート 0

- [x] シェル外の TeX 常設環境なしで MetaFun の基準サンプルが実行できる。
- [ ] 実行できない場合は、型検査実装より前に `shell.nix` の不足パッケージのみを追加する。

## フェーズ 1: LuaMetaTeX / MetaFun 境界の調査

- [x] LuaMetaTeX の MetaPost 関連ソースと mplib 由来部分を特定する。
- [x] ConTeXt が MetaPost インスタンスを生成・保持・実行する経路を追う。
- [x] `\startMPcode` から Lua、MetaPost 実行までのコールパスを文書化する。
- [x] Lua から MetaPost へ渡せる値を一覧化する。
- [x] MetaPost から Lua へ取得できる結果・状態・エラーを一覧化する。
- [x] 入力文字列より深い、トークン、展開後式、変数、値へのアクセス可否を確認する。
- [x] ソース行番号が Lua と MetaPost の境界でどう保持されるか確認する。
- [x] 確認できた API と制約を、推測と分けて調査ノートに残す。

### 判定ゲート 1

- [x] Lua が MetaPost 入力文字列を受け取り、変換後の文字列を MetaFun に渡せる最小経路を確定できた。
- [x] それ以上の内部情報に触れるかどうかを、実験で分類できた。

## フェーズ 2: 型付き表層の最小仕様

- [x] 初期構文を `point`、`vector`、宣言、代入、`+`、`-` に限定する。
- [x] 初期型を `Scalar`、`Point`、`Vector` に限定する。
- [x] `Point - Point -> Vector` を定義する。
- [x] `Point + Vector -> Point` と `Vector + Point -> Point` の両方を許可する。
- [x] `Vector + Vector -> Vector` を定義する。
- [x] `Point + Point` を拒否し、`Point - Vector -> Point` を許可する。
- [x] `:=` による再代入は許可し、未知量と `=` 方程式は初期対象外と明記する。
- [x] 型消去後の対応表を `point -> pair`、`vector -> pair`、`scalar -> numeric` として固定する。
- [x] 未知の MetaFun 構文は明示的 `untyped { ... }` 領域に限る。
- [x] 構文、型規則、型消去、エラー形式を「最小仕様」に書く。

### 判定ゲート 2

- [x] 正常例とエラー例から、型規則を一意に説明できる。
- [x] 初期試作で「何を検査しないか」が明文化されている。

## フェーズ 3: Lua 前処理の縦断試作

- [x] `\startMPt ... \stopMPt` 相当の ConTeXt インターフェースを作る。
- [x] 型付きブロックの原文と開始行を Lua へ渡す。
- [x] Lua に最小の字句解析を実装する。
- [x] 宣言から記号表を作る。
- [x] 演算子の型規則をデータとして定義する。
- [x] 式を型検査し、最初の不適合を MetaPost 実行前に報告する。
- [x] `point` / `vector` 宣言を `pair` 宣言へ消去する。
- [x] 変換後コードを既存 MetaFun 実行経路へ渡す。
- [x] 元の改行数を変えない変換を優先する。
- [x] 変換で改行数を変えないため、0.1 では行ソースマップを不要とする。
- [x] 通常の MetaFun コードと併用するサンプルを作る。

### 判定ゲート 3

- [x] 完了条件の正常例、型エラー例、MetaFun 併用例がすべて自動テストで再現する。
- [x] Lua 前処理方式の制約を、本体改造の要否と分けて記録する。

## フェーズ 4: 型体系の段階的拡張

- [x] `Length`、`Angle`、`Path`、`Transform`、`Pen`、`Picture` の優先順位を決める。
- [x] MetaPost の既存基本型と意味型の対応表を作る。
- [x] MetaFun で頻用する演算子とマクロの型シグネチャを優先順つきで一覧化する。
- [x] オーバーロード解決の規則を決める。
- [x] 型不明値を `Any` とするか、非型付き境界で隔離するか決める。
- [x] MetaFun マクロ定義を手書き型定義と自動解析のどちらで取り込むか決める。
- [x] 新しい型ごとに正常例、不正例、型消去後実行例を追加する。

### Path 縦断スライス 0.2

- [x] `Path -> path` の型消去を定義する。
- [x] `Point -- Point -> Path` と `Path -- Point -> Path` を定義する。
- [x] `draw Path` を型付き文として追加する。
- [x] Path の正常例、不正例、型消去後の MetaFun 実行例を自動テストする。

### Pen 縦断スライス 0.3

- [x] `Pen -> pen` の型消去と `pencircle : Pen` を定義する。
- [x] `Pen scaled Scalar -> Pen` を完全一致シグネチャとして追加する。
- [x] `draw Path withpen Pen` を型付き文として追加する。
- [x] Pen の正常例、型不適合、型消去後の MetaFun 実行例を自動テストする。

### Path 拡張スライス 0.4

- [x] `fullcircle : Path` と `unitsquare : Path` を組み込み値として追加する。
- [x] `Path scaled Scalar -> Path` を完全一致シグネチャとして追加する。
- [x] `fill Path` と `drawarrow Path` を型付き文として追加する。
- [x] 開路・閉路をまだ型で区別しないことを明記する。
- [x] Path 拡張の正常例、型不適合、MetaFun 実行例を自動テストする。

### Transform 縦断スライス 0.5

- [x] `Transform -> transform` と `identity : Transform` を定義する。
- [x] Transform の `scaled Scalar` と `shifted Vector` を定義する。
- [x] Point、Path、Pen の `transformed Transform` を定義する。
- [x] `Vector transformed Transform` を拒否する理由を明記する。
- [x] 後置変換演算子の左結合と連鎖をテストする。
- [x] Transform の正常例、型不適合、MetaFun 実行例を自動テストする。

### Length / Angle 縦断スライス 0.6

- [x] `Scalar` / `Length` / `Angle` を暗黙変換なしで分離する。
- [x] `pt`、`bp`、`mm`、`cm`、`in`、`deg` のリテラルと型消去を定義する。
- [x] Length / Angle の加減算、Scalar倍、同次元の商を定義する。
- [x] `point` / `vector` に Scalar 座標と Length 座標の完全一致シグネチャを並置する。
- [x] Pen / Path の `scaled Length` を定義する。
- [x] Point / Vector / Path / Pen / Transform の `rotated Angle` を定義する。
- [x] 単位混合、不正次元演算、`rotated Scalar` を拒否する。
- [x] Length / Angle の正常例、型不適合、MetaFun 実行例を自動テストする。

### Picture 縦断スライス 0.7

- [x] `Picture -> picture` の型消去と `nullpicture : Picture` を定義する。
- [x] `image( TypedStatement* ) -> Picture` を定義する。
- [x] `draw Picture` を型付き文として追加し、`withpen` は Path に限定する。
- [x] `boundingbox` / `bbox` の `Picture -> Path` を定義する。
- [x] Picture の `scaled` / `shifted` / `transformed` / `rotated` を定義する。
- [x] Picture の正常例、型不適合、MetaFun 実行例を自動テストする。

### Color 縦断スライス 0.8

- [x] `Color -> color` の型消去と `color(Scalar, Scalar, Scalar)` を定義する。
- [x] 組み込み色名を `Color` 値として登録する。
- [x] `draw` / `fill` / `drawarrow` の `withcolor Color` を定義する。
- [x] `draw Path` で `withpen` と `withcolor` の併用を許可する。
- [x] Color の正常例、型不適合、MetaFun 実行例を自動テストする。

## フェーズ 5: MetaPost 独自機能の取り込み

- [x] `def ... expr ... enddef` の型注釈付き最小仕様を作る。
- [x] suffix、text、primary/secondary/tertiary 引数の扱いを分類する。
- [x] マクロ展開前と展開後のどちらで検査するかを機能ごとに決める。
- [x] 未知量と `=` 方程式の型規則を設計する。
- [x] 循環または未決定の型制約をどう報告するか決める。
- [x] 既存 MetaFun の実用サンプルで後方互換性を確認する。

### 型注釈付き def スライス 0.9

- [x] `def name(expr T x, ...) : R = expression enddef;` を定義する。
- [x] 呼出し `name(args)` を完全一致で型検査する。
- [x] 型注釈を消して通常の MetaPost `def` へ消去する。
- [x] `suffix` / `text` / `vardef` を拒否し、分類を仕様に残す。
- [x] 定義本体と呼出しをマクロ展開前に検査することを固定する。
- [x] def の正常例、型不適合、MetaFun 実行例を自動テストする。

### 方程式スライス 0.10

- [x] `expression = expression` を同型検査する。
- [x] `:=` を識別子代入に限定する。
- [x] 未知量を宣言済み識別子として扱い、初期化は追跡しない。
- [x] 型循環は宣言固定のため起きないと明記し、値の循環は MetaPost へ送る。
- [x] 方程式の正常例、型不適合、MetaFun 実行例を自動テストする。

### 後方互換スライス 0.11

- [x] 公式マニュアルのばね図を未改変 `\startMPcode` で実行する。
- [x] 型付きの点と `untyped` 内の実用 MetaFun を同じ文書で併用する。
- [x] `\startMPcode` が型付き層を通らないことをスモークで確認する。
- [x] `vardef` / `for` が `untyped` で保存されることを単体テストする。

## フェーズ 6: Lua 継続か本体改造かの判定

- [x] Lua だけで解決できない要件を「パーサー」「マクロ展開」「内部型」「方程式」「エラー位置」に分類する。
- [x] LuaMetaTeX の MetaPost 部分への最小改造案を書く。
- [x] 改造に必要な upstream 追従コストを見積もる。
- [x] Lua 前処理を製品化する案と、LuaMetaTeX を fork する案を同じ評価軸で比較する。
- [x] 判断記録に「採用案」「却下案」「再検討条件」を残す。

判断の本文は [Lua継続か本体改造か.md](../Lua継続か本体改造か.md) に置く。

### 本体改造を検討する条件

次のいずれかが実作で確認された場合に限り、LuaMetaTeX 本体改造を次フェーズにする。0.11 までの証拠ではいずれも未成立のため、本体改造へは進まない。判定の詳細は判断記録に残す。

- [ ] マクロ展開後でなければ必要な型情報を得られない。判定: 未成立（`expr` は展開前検査、残りは `untyped`）
- [ ] MetaPost の未知量・方程式ソルバーと型制約を統合する必要がある。判定: 未成立（型は宣言固定、ソルバーは値のみ）
- [ ] Lua 前処理では元ソースに対する十分なエラー位置を得られない。判定: 未成立（TeX 開始行 + 字句位置）
- [ ] 型消去では `Point` / `Vector` の意味を実行時まで保持する要件を満たせない。判定: 未成立（実行時区別は非要件）

## 先行研究の使い分け

記録の本文は [先行研究の設計判断.md](../先行研究の設計判断.md) に置く。

- [x] LuaMetaTeX / MetaFun / LuaMetaFun: Lua と内蔵 MetaPost 処理系の境界調査に使う。
- [x] MPlib: 処理系内部のスキャナー、マクロ、式、方程式ソルバーの基準に使う。
- [x] Functional MetaPost: 型付き表現から MetaPost への写像を参考にする。
- [x] MLPost: 型付き AST と出力層の分離を参考にする。
- [x] Asymptote: 幾何型、演算子、オーバーロードの言語設計を比較する。
- [x] 各資料の「借りる設計」と「採用しない設計」を記録する。

## 実装順序

- [x] 1. フェーズ 0 で Nix 内の MetaFun 実行を固定する。
- [x] 2. フェーズ 1 で Lua/MetaPost 境界を実測する。
- [x] 3. フェーズ 2 で言語の最小仕様を固定する。
- [x] 4. フェーズ 3 で縦断試作を作る。
- [x] 5. テストを通してから型体系と MetaPost 独自機能を広げる。
- [x] 6. Lua 方式の限界を証拠化してから、本体改造の要否を決める。

## 当面着手しないこと

- [ ] MetaFun 全マクロの型定義。
- [ ] 完全な MetaPost 互換パーサー。
- [ ] Hindley–Milner 型推論や汎用的な高階型体系。
- [ ] LuaMetaTeX 以外の MetaPost 実装への移植。
- [ ] Asymptote、Functional MetaPost、MLPost とのソース互換性。
- [ ] OS への TeX Live / ConTeXt のインストール。

## 進捗記録

各作業の完了時に、対応するチェックを `[x]` にし、次の形式で追記する。

```text
YYYY-MM-DD / フェーズ N
- 実行したこと:
- 確認できたこと:
- 判断:
- 追加したテスト:
- 次の作業:
- 未解決:
```

### 2026-08-19 / フェーズ 0

- 実行したこと: `nix-shell --pure` の実行経路を確認し、空の `HOME` / `TEXMFCACHE` から ConTeXt フォーマットを生成して MetaFun の PDF スモークテストを実行した。
- 確認できたこと: ConTeXt LMTX 2025.06.12、LuaMetaTeX 2.11.07、MPLIB 3.15 が動作し、`context` と `luametatex` はともに `/nix/store/wph0ahzx1jf3rj4f33r1iz37dfc0fgcx-texlive-combined-2025/bin` から解決された。
- 判断: 現行 `shell.nix` の TeX Live 構成でフェーズ 1 へ進める。パッケージ追加は不要。
- 追加したテスト: `tests/fixtures/metafun-smoke.tex`、`scripts/test-smoke.sh`。PDF の存在、1ページ以上、Nix store 実行パス、MPLIB 実行ログを検証する。
- 次の作業: `\startMPcode` から Lua、MetaPost までのコールパスを実ソースで追う。
- 未解決: サンドボックス内からの Nix daemon アクセスは実行環境により許可が必要。処理系自体の問題ではない。

### 2026-08-20 / フェーズ 1

- 実行したこと: LMTX の `meta-ini.mkxl`、`mlib-ctx.lmt`、`mlib-pps.lmt`、`mlib-run.lmt`、`mlib-lua.lmt`、`mlib-lmp.lmt` を追跡し、TeX から Lua、MPLIB までの経路を調べた。
- 確認できたこと: `specification.data` で MP 入力文字列を取得・変換できる。`mp.scan`、`mp.get`、`mp.inject` は実行中の `runscript` から使う API である。
- 判断: 最初の型検査と型消去は `specification.data` を対象とする Lua 前処理で実装できる。実行中のスキャナー API は初期パーサーの代替にはならない。
- 追加したテスト: `tests/fixtures/metafun-boundary.tex`。Lua による入力変換、MPLIB 内省、変換後のPDF生成を検証する。
- 次の作業: フェーズ 2 として `Point`、`Vector`、宣言、代入、`+`、`-` の最小仕様を固定する。
- 未解決: MPLIB 直前の `tex.inputlineno` は `0` であり、元行番号は型付き専用 TeX 環境の入口で別途取得する必要がある。マクロ展開後の構文全体への事前介入 API は確認できていない。

### 2026-08-20 / フェーズ 2

- 実行したこと: `Scalar`、`Point`、`Vector` の型、宣言、代入、コンストラクタ、`+`、`-`、`untyped` 境界、型消去、エラーの 0.1 仕様を作成した。
- 確認できたこと: 初期実装の受理例と拒否例を、暗黙の型変換に頼らず一意に記述できる。
- 判断: `Point - Vector -> Point`、`Vector + Point -> Point` を許可し、`Point + Point`、`Vector - Point`、`-Point` を拒否する。未知の MetaFun 構文は黙って通さず `untyped { ... }` を必須にする。
- 追加したテスト: このフェーズでは仕様内に受理例と拒否例を固定した。自動テスト化はフェーズ 3 のパーサー実装と同時に行う。
- 次の作業: 仕様 0.1 に対応する Lua 字句解析・構文解析・型検査・型消去を実装する。
- 未解決: `\startMPt` 開始行の取得と、ConTeXt 側から型付き専用 Lua インターフェースへデータを渡す最終形はフェーズ 3 で実装する。

### 2026-08-20 / フェーズ 3

- 実行したこと: 純粋 Lua の字句解析・構文解析・型検査・型消去を実装し、ConTeXt モジュール `katametafun` と `\startMPt` 環境を追加した。
- 確認できたこと: 型付き入力から MetaFun PDF を生成できる。`Point + Point` は `katametafun-invalid.tex:7:10` で拒否され、拒否時は MPLIB が実行されない。
- 判断: Lua 前処理方式で初回マイルストーンの必要条件を満たせた。LuaMetaTeX 本体の改造は現時点で不要。
- 追加したテスト: `tests/katametafun-unit.lua` の9件、`katametafun-valid.tex`、`katametafun-invalid.tex`。通常MetaFunと境界テストも `scripts/test-smoke.sh` で一括実行する。
- 次の作業: フェーズ 4 の優先順位を決め、`Length` / `Angle` と MetaPost 既存型のどちらを先に追加するか比較する。
- 未解決: 現在はブロック間で型環境を共有しない。`untyped` 内は無検査。マクロ、suffix、方程式、単位、基本型の大半は未対応。型エラー後の ConTeXt 自身のエラー表示行はバッファ実行上の位置になるが、`katametafun` ロガーは元ファイルの正しい行・列を表示する。

### 2026-08-20 / フェーズ 4、Path 縦断スライス 0.2

- 実行したこと: 型拡張の優先順位を記録し、`Path`、`--`、型付き `draw` を仕様・Lua 実装・ConTeXt 縦断例へ追加した。
- 確認できたこと: `Point -- Point -> Path`、`Path -- Point -> Path`、`draw Path` が型検査後に通常の MetaFun として実行される。`draw Point` と `Point -- Vector` は MPLIB 実行前に拒否できる。
- 判断: `Length` / `Angle` は MetaPost の `numeric` へ直接対応させる前に、単位リテラルと積・商の次元規則を設計する。そのため、既存の MetaPost 基本型へ安全に消去できる `Path` を先行した。
- 追加したテスト: Lua 単体テストを 9 件から 11 件へ増やし、Path の宣言・連結・描画・不正連結・不正コンストラクタを検査した。極小 `shell.nix` 内の縦断スモークテストも成功した。
- 次の作業: MetaFun で頻用する演算子とマクロの型シグネチャを優順付きで一覧化し、次の縦断スライスを選ぶ。
- 未解決: `..`、`cycle`、パス修飾、`Pen`、`Picture`、`Transform`、単位付き `Length` / `Angle` は未対応。

### 2026-08-20 / フェーズ 4、Pen 縦断スライス 0.3

- 実行したこと: 極小 Nix 環境に含まれる `metafun.mpiv`、`mp-base.mpiv`、`mp-tool.mpiv`、`mp-mlib.mpiv` を調べ、頻用演算子とマクロの優先順位付き型シグネチャ台帳を作った。その P1 として `Pen`、`pencircle`、`scaled`、`withpen` を実装した。
- 確認できたこと: `pen stroke; stroke := pencircle scaled 2; draw route withpen stroke;` が型検査され、通常の MetaFun コードとして PDF を生成できる。`withpen Path` と `Pen scaled Point` は実行前に拒否される。
- 判断: オーバーロードは引数型の完全一致で解決する。`Any` は導入せず、未登録構文は `untyped` に隔離する。MetaFun マクロの型は当面、処理系ソースを確認して手書き登録する。
- 追加したテスト: Lua 単体テストを 11 件から 13 件へ増やし、Pen の型消去、拡大、draw 修飾、不正修飾、不正拡大を検査した。極小 `shell.nix` 内の縦断スモークテストも成功した。
- 次の作業: P2 のパス記法を先に拡張するか、P3 の `Transform` で多相シグネチャを検証するかを選ぶ。
- 未解決: `scaled` の Pen 以外の型、複数の draw 修飾子、`withcolor`、`Picture`、`Transform`、`Length` / `Angle` は未対応。

### 2026-08-20 / フェーズ 4、Path 拡張スライス 0.4

- 実行したこと: `fullcircle`、`unitsquare`、Path の `scaled`、`fill`、`drawarrow` を型付き表層へ追加した。
- 確認できたこと: `shape := fullcircle scaled 20; fill shape; drawarrow route;` が型検査後に MetaFun で実行され、PDF を生成できる。`Path scaled Point`、`fill Point`、`drawarrow Pen` は実行前に拒否される。
- 判断: 0.4 では開路・閉路を別型にせず、`fill` は `Path` 全般を受理する。閉路制約は `cycle` とパス構築構文の設計時に再検討する。
- 追加したテスト: Lua 単体テストを 13 件から 16 件へ増やし、組み込み Path、Path 拡大、fill、drawarrow とそれぞれの型不適合を検査した。極小 `shell.nix` 内の縦断スモークテストも成功した。
- 次の作業: `Transform` の最小表層と、幾何型ごとの `transformed` シグネチャを設計する。
- 未解決: `..`、`cycle`、開路・閉路の型区別、複数の描画修飾子、`withcolor`、`Picture`、`Transform`、`Length` / `Angle` は未対応。

### 2026-08-20 / フェーズ 4、Transform 縦断スライス 0.5

- 実行したこと: `Transform`、`identity`、Transform の `scaled` / `shifted`、Point / Path / Pen の `transformed` を型付き表層へ追加した。後置変換演算子を左結合で連鎖するようパーサーを整理した。
- 確認できたこと: `identity scaled 2 shifted vector(5,10)` で Transform を構築し、Point、Path、Pen へ適用して MetaFun PDF を生成できる。
- 判断: 平行移動を含む Transform をVectorへ適用すると位置成分が混入するため、`Vector transformed Transform` は登録しない。将来、線形成分だけを表す `LinearTransform` で再検討する。
- 追加したテスト: Lua 単体テストを 16 件から 18 件へ増やし、宣言消去、変換連鎖、3種の適用、Vector適用と不正shiftの拒否を検査した。極小 `shell.nix` 内の縦断スモークテストも成功した。
- 次の作業: `Length` / `Angle` 導入前の単位・次元設計を固定する。
- 未解決: `rotated`、`xscaled`、`yscaled`、`slanted`、Transform合成、`LinearTransform`、`Picture`、`Length` / `Angle` は未対応。

### 2026-08-20 / フェーズ 4、Length / Angle 縦断スライス 0.6

- 実行したこと: Length / Angle の単位・次元設計を固定し、単位付きリテラル、次元付き加減乗除、Length座標、Length拡大、Angle回転を実装した。
- 確認できたこと: `8mm`、`1pt` は MetaPost の単位定義を保持したまま実行でき、`15deg` は `15` へ消去して `rotated` に渡せる。Length どうしの商は Scalar になる。
- 判断: 従来の Scalar 座標と `scaled Scalar` は後方互換性のため維持する。ただし Scalar を Length / Angle へ暗黙変換せず、必要な構文にだけ別シグネチャを登録する。
- 追加したテスト: Lua 単体テストを 18 件から 21 件へ増やし、単位消去、次元演算、Length座標、Length拡大、Vector回転、不正混合を検査した。極小 `shell.nix` 内の縦断スモークテストも成功した。
- 次の作業: フェーズ 4 の完了判定を行い、Picture / Color へ進むか、フェーズ 5 の型注釈付きマクロへ進むかを決める。
- 未解決: `rad`、面積などの複合次元、単位の自動換算表示、`Picture`、`Color`、型注釈付きマクロは未対応。

### 2026-08-20 / フェーズ 4、Picture 縦断スライス 0.7

- 実行したこと: `Picture`、`nullpicture`、`image(...)`、`draw Picture`、`boundingbox` / `bbox`、Picture への後置変換を型付き表層へ追加した。
- 確認できたこと: `badge := image( fill marker; draw segment withpen stroke; ); draw badge; frame := boundingbox badge;` が型検査後に MetaFun で実行され、PDF を生成できる。`draw Picture withpen Pen` と `boundingbox Path` は実行前に拒否される。
- 判断: フェーズ 4 の意味型縦断として Picture を先に閉じ、`Color` / `withcolor` は別スライスとする。`image` 本文は外側と同じ型付き文を検査し、宣言は外側環境へ登録する。
- 追加したテスト: Lua 単体テストを 21 件から 24 件へ増やし、Picture 宣言消去、image、boundingbox、Picture 描画、withpen拒否、不正 boundingbox を検査した。極小 `shell.nix` 内の縦断スモークテストも成功した。
- 次の作業: `Color` / `withcolor` を進めるか、フェーズ 5 の型注釈付きマクロへ進むかを決める。
- 未解決: `Color`、複数描画修飾子、`boundingbox Path`、`image` suffix、型注釈付きマクロは未対応。

### 2026-08-20 / フェーズ 4、Color 縦断スライス 0.8

- 実行したこと: `Color`、`color(r,g,b)`、組み込み色名、`withcolor` を型付き表層へ追加し、`draw` / `fill` / `drawarrow` で色修飾を検査できるようにした。
- 確認できたこと: `ink := color(0.1, 0.45, 0.2); draw segment withpen stroke withcolor ink; fill marker withcolor darkred;` が型検査後に MetaFun で実行され、PDF を生成できる。Point への `withcolor` と `fill` への `withpen` は実行前に拒否される。
- 判断: フェーズ 4 の描画修飾として Color を閉じ、`cmykcolor` / 透明度 / 色演算は後続とする。`withpen` は引き続き `draw Path` 専用とする。
- 追加したテスト: Lua 単体テストを 24 件から 28 件へ増やし、色宣言消去、コンストラクタ、withcolor、不正色引数、fill の withpen 拒否を検査した。極小 `shell.nix` 内の縦断スモークテストも成功した。
- 次の作業: フェーズ 5 の型注釈付きマクロへ進むか、`cmykcolor` / 透明度などの描画修飾を続けるかを決める。
- 未解決: `cmykcolor`、色演算、透明度、`boundingbox Path`、`image` suffix、型注釈付きマクロは未対応。

### 2026-08-20 / フェーズ 5、型注釈付き def スライス 0.9

- 実行したこと: `def name(expr T x, ...) : R = expression enddef;` と呼出し `name(args)` を型付き表層へ追加し、型注釈を消して通常の MetaPost マクロへ消去した。
- 確認できたこと: `def connect(expr point a, point b) : path = a -- b enddef; segment := connect(A, B);` が型検査後に MetaFun で実行され、PDF を生成できる。引数型、戻り型、引数個数、`suffix`、`vardef` は実行前に拒否される。
- 判断: `expr` マクロは展開せず、定義本体と呼出しを展開前に検査する。`suffix` / `text` は値ではないため 0.9 では扱わない。`vardef` と演算子定義も後続とする。
- 追加したテスト: Lua 単体テストを 28 件から 33 件へ増やし、def 消去、不正引数、本体の戻り型不一致、引数個数、suffix / vardef 拒否を検査した。極小 `shell.nix` 内の縦断スモークテストも成功した。
- 次の作業: 未知量と `=` 方程式の型規則へ進むか、`vardef` / 文列本体、`cmykcolor` へ進むかを決める。
- 未解決: 方程式、未知量、`vardef`、文列本体の `def`、`suffix` / `text`、`cmykcolor`、透明度は未対応。

### 2026-08-20 / フェーズ 5、方程式スライス 0.10

- 実行したこと: `expression = expression` を同型の方程式文として追加し、`:=` を識別子代入に限定した。未知量は宣言済み識別子とし、初期化も値の求解も型検査では扱わない。
- 確認できたこと: `A = point(0, 0); A + v = B;` が型検査後に MetaFun で実行される。`Point = Vector` と `A + v := B` は実行前に拒否される。
- 判断: 型は宣言から固定し、方程式から推論しない。型の循環は 0.10 では起きない。値の循環・未決定は MetaPost ソルバーへ送り、将来型推論を入れる場合は最初の循環識別子で type error にする。
- 追加したテスト: Lua 単体テストを 33 件から 36 件へ増やし、方程式消去、式どうしの方程式、型不適合、式への代入拒否を検査した。極小 `shell.nix` 内の縦断スモークテストも成功した。
- 次の作業: 既存 MetaFun サンプルでの後方互換、`vardef` / 文列本体、または `cmykcolor` へ進む。
- 未解決: `whatever`、決定状態の追跡、ソルバー統合、`vardef`、`cmykcolor`、透明度は未対応。

### 2026-08-20 / フェーズ 5、後方互換スライス 0.11

- 実行したこと: 公式 MetaFun マニュアル（`metafun-examples.tex` のばね図）を未改変の `\startMPcode` と、型付き点＋`untyped` 併用の両方で実行するフィクスチャを追加した。
- 確認できたこと: `vardef`、`for`、`z` suffix、`drawoptions`、`pickup` を含む実用サンプルが型付きモジュール読み込み後も PDF を生成できる。型付きで宣言した `point` は `untyped` 内のばねマクロへ渡せる。
- 判断: 既存 MetaFun は `\startMPcode` を通るため型付き層の影響を受けない。後方互換の境界は `untyped` であり、Lua 前処理は実用 MetaFun を壊さない。フェーズ 5 をここで閉じる。
- 追加したテスト: Lua 単体テストを 36 件から 37 件へ増やし、`untyped` が `vardef` / `for` を保存することを検査した。縦断スモークに `katametafun-compat.tex` を追加した。
- 次の作業: フェーズ 6 として Lua 継続か本体改造かを、パーサー・マクロ展開・方程式ソルバー・エラー位置の限界から判定する。
- 未解決: `whatever`、ソルバー統合、`vardef` の型付け、`cmykcolor`、透明度は未対応。

### 2026-08-20 / フェーズ 6、Lua 継続判定

- 実行したこと: 0.11 までの実作を「パーサー」「マクロ展開」「内部型」「方程式」「エラー位置」に分類し、MPLIB 最小改造案と upstream 追従コストを同じ評価軸で比較した。判断を [Lua継続か本体改造か.md](../Lua継続か本体改造か.md) に残した。
- 確認できたこと: 型エラーは `base_line` と字句位置から元 `.tex` の行・列を出せる。`Point + Point` は MPLIB 前に拒否される。`expr` マクロは展開前検査で足り、方程式はソルバー統合なしで同型検査できる。実行時の `Point` / `Vector` 区別は仕様が要求していない。
- 判断: 本体改造四条件はいずれも未成立。Lua 前処理を製品経路として採用し、いま LuaMetaTeX を fork することは却下する。再検討は四条件が現行目標を満たせなくなったときに限る。
- 追加したテスト: 既存の `point-add` 診断が `point-add.tex:11:8` を指すことを単体テストで固定した。件数は 37 のまま。
- 次の作業: Lua 経路のまま型付き表層を広げる。候補は `cmykcolor`、パスの `..` / `cycle`、文列本体の `def` / `vardef`。先行研究の借りる設計と採用しない設計も未記録。
- 未解決: 展開後 AST の公開 API は無い。MPLIB 実行時エラーの列マップ、`whatever`、ソルバー統合、`vardef` の型付けは後続。

### 2026-08-20 / パス記法スライス 0.12

- 実行したこと: `..` と `cycle` を型付きパス接続へ追加し、`--` と同じ左結合で検査した。数値 `1.5` と `..` が衝突しないよう、小数点は後続が `.` のときは消費しない。
- 確認できたこと: `A -- B -- C -- cycle` と `A .. B .. point(1.5, 2) .. cycle` が型検査後に MetaFun で実行され、PDF を生成できる。`Point .. Vector` と `Point -- cycle` は実行前に拒否される。
- 判断: `cycle` は Path の接続右辺に限り、点だけの閉じは拒否する。開路と閉路はまだ別型にせず、`fill` は Path 全般を受理する。方向指定、テンション、`controls` は後続とする。
- 追加したテスト: Lua 単体テストを 37 件から 39 件へ増やし、折れ線 cycle、曲線 cycle、不正な `..`、点だけの cycle を検査した。極小 `shell.nix` 内の縦断スモークテストも成功した。
- 次の作業: `cmykcolor`、文列本体の `def` / `vardef`、または開路・閉路の型区別。先行研究の借りる設計と採用しない設計も未記録。
- 未解決: 方向指定、テンション、`controls`、`Path -- Path`、開路・閉路の型区別、`cmykcolor`、`vardef` の型付け。

### 2026-08-20 / Color 拡張スライス 0.13

- 実行したこと: `CmykColor`、`cmykcolor(c,m,y,k)`、`withcolor CmykColor` を型付き表層へ追加した。宣言は `cmykcolor` のまま残し、コンストラクタだけ 4 項リテラルへ消去した。
- 確認できたこと: `plate := cmykcolor(0.15, 0.4, 0.7, 0); fill outline withcolor plate;` が型検査後に MetaFun で実行され、PDF を生成できる。`Color` への `CmykColor` 代入と非 Scalar 引数は実行前に拒否される。
- 判断: RGB と CMYK は MetaPost と同様に別型とし、暗黙変換しない。`withcolor` だけ両方を受理する。組み込み色名は RGB のまま残し、色演算と透明度は後続とする。
- 追加したテスト: Lua 単体テストを 39 件から 42 件へ増やし、宣言消去、コンストラクタ、引数個数、非 Scalar、RGB への代入拒否を検査した。極小 `shell.nix` 内の縦断スモークテストも成功した。
- 次の作業: 文列本体の `def` / `vardef`、開路・閉路の型区別、または透明度。先行研究の借りる設計と採用しない設計も未記録。
- 未解決: 色演算、透明度、CMYK 組み込み名、`vardef` の型付け、開路・閉路の型区別。

### 2026-08-20 / 文列 def スライス 0.14

- 実行したこと: 戻り型なしの `def name(expr T x, ...) = statement* enddef;` と呼出し文 `name(args);` を追加した。本体は展開前に検査し、本体で宣言した名前は `enddef` の後へ出さない。
- 確認できたこと: `def mark(expr path shape) = fill shape withcolor plate; enddef; mark(outline);` が型検査後に MetaFun で実行され、PDF を生成できる。文マクロを値として使うことと、引数型の不一致は実行前に拒否される。
- 判断: 式マクロ（`: R = expression`）と文マクロ（`= statements`）を構文で分ける。`vardef` は値として使えるマクロなので後続とする。
- 追加したテスト: Lua 単体テストを 42 件から 45 件へ増やし、文 def の消去、値としての使用拒否、引数型不適合を検査した。極小 `shell.nix` 内の縦断スモークテストも成功した。
- 次の作業: `vardef`、開路・閉路の型区別、または透明度。先行研究の借りる設計と採用しない設計も未記録。
- 未解決: `vardef`、引数なし `def`、無注釈マクロ、色演算、透明度、開路・閉路の型区別。

### 2026-08-20 / vardef スライス 0.15

- 実行したこと: `vardef name(expr T x, ...) : R = statement* expression enddef;` を追加し、戻り型と最終式を展開前に検査した。局所宣言は `enddef` の後へ出さない。
- 確認できたこと: `vardef offset(expr point p, vector v) : point = point q; q := p + v; q enddef;` が型検査後に MetaFun で実行され、PDF を生成できる。戻り型の不一致は実行前に拒否される。
- 判断: `vardef` は値マクロなので戻り型を必須にする。文だけの `def` とは構文で分ける。`primarydef` は後続とする。
- 追加したテスト: Lua 単体テストを 45 件から 48 件へ増やし、式だけの vardef、局所宣言つき vardef、戻り型不一致、`primarydef` 拒否を検査した。極小 `shell.nix` 内の縦断スモークテストも成功した。
- 次の作業: 開路・閉路の型区別、または透明度。先行研究の借りる設計と採用しない設計も未記録。
- 未解決: 演算子定義、引数なしマクロ、色演算、透明度、開路・閉路の型区別。

### 2026-08-20 / 開路・閉路スライス 0.16

- 実行したこと: `ClosedPath` と宣言キーワード `closedpath` を追加し、`fill` を閉路だけに制限した。`ClosedPath` は `Path` が必要な場所で使える部分型とし、逆は拒否する。
- 確認できたこと: `closedpath ring; ring := A -- B -- cycle; fill ring;` が型検査後に MetaFun で実行され、PDF を生成できる。開路への `fill` と `Path` の `ClosedPath` への代入は実行前に拒否される。
- 判断: 宣言型は広げない。`path shape; shape := fullcircle; fill shape;` は、代入で閉路情報が消えるため拒否する。`def mark(expr path shape) = fill shape;` も静的に破綻する。
- 追加したテスト: Lua 単体テストを 48 件から 54 件へ増やし、部分型代入、閉路を開く接続、開路への fill、宣言の widening 後の fill 拒否を検査した。極小 `shell.nix` 内の縦断スモークテストも成功した。
- 次の作業: 透明度、または方向指定 / テンション / `controls`。先行研究の借りる設計と採用しない設計も未記録。
- 未解決: 演算子定義、引数なしマクロ、色演算、透明度、方向指定、テンション、`controls`、`Path -- Path`。

### 2026-08-20 / 透明度スライス 0.17

- 実行したこと: `withtransparency(Scalar, Scalar)` を型付き描画修飾子として追加した。`withpen` / `withcolor` と各一つまで、順不同で併用できる。
- 確認できたこと: `draw route withpen stroke withcolor ink withtransparency(1, 0.5);` と `fill shape withcolor accent withtransparency(1, 0.4);` が型検査後に MetaFun で実行され、PDF を生成できる。Length 引数と二重指定は実行前に拒否される。
- 判断: 混合モードは MetaFun の数値形式だけを型付けする。`"normal"` などの文字列は String 型がないため `untyped` に残す。
- 追加したテスト: Lua 単体テストを 54 件から 58 件へ増やし、三修飾子の併用、Length 拒否、引数不足、二重指定、Point 引数を検査した。極小 `shell.nix` 内の縦断スモークテストも成功した。
- 次の作業: 方向指定 / テンション / `controls`、または色演算。先行研究の借りる設計と採用しない設計も未記録。
- 未解決: 演算子定義、引数なしマクロ、色演算、文字列モード名、方向指定、テンション、`controls`、`Path -- Path`。
