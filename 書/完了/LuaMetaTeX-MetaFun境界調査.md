# LuaMetaTeX / MetaFun 境界調査

- 開始日: 2026-08-19
- 対象: ConTeXt LMTX 2025.06.12 / LuaMetaTeX 2.11.07 / MPLIB 3.15
- 状態: 完了。判定は [Lua継続か本体改造か.md](../Lua継続か本体改造か.md)

## 確認済みの実行経路

`\startMPcode ... \stopMPcode` の基本経路は次の通り。

```text
\startMPcode
  ↓ meta-ini.mkxl: \meta_start_mpcode_nop / \meta_start_mpcode_yes
\meta_process_graphic{MetaPost source}
  ↓ meta-ini.mkxl: \clf_mpgraphic data { ... }
Lua: metapost.graphic(specification)
  ↓ mlib-ctx.lmt
Lua: metapost.graphic_base_pass(specification)
  ↓ mlib-pps.lmt
Lua: metapost.run { mpx = ..., data = ... }
  ↓ mlib-run.lmt
LuaMetaTeX binding: mpx:execute(data)
  ↓
MPLIB result: status / term / error / log / fig
  ↓ metapost.convert(...)
ConTeXtのPDFバックエンド
```

## 入力文字列のフック位置

`meta-ini.mkxl` は MP ブロックを TeX マクロ引数 `#2` として受け取り、`\clf_mpgraphic` の `data` フィールドで Lua へ渡す。`mlib-ctx.lmt` の `interfaces.implement` により、Lua 側では `metapost.graphic(specification)` の `specification.data` として受け取る。

この関数は `metapost.graphic_base_pass` より前に呼ばれるため、型検査・型消去後の文字列に `specification.data` を差し替えてから既存実行経路へ戻せる。

`interfaces.implement` は登録時の `metapost.graphic` 関数参照を保持するため、後から `metapost.graphic` を差し替えても `\clf_mpgraphic` の実行には介入できない。一方、`metapost.graphic` が実行時に参照する `metapost.graphic_base_pass` はフックできる。

`tests/fixtures/metafun-boundary.tex` で `metapost.graphic_base_pass` を一時的に包み、`specification.data` が Lua 文字列であることを確認する。さらに、MetaPost としては未定義の `TYPED_COLOR` を Lua 側で `darkblue` へ書き換え、その後の MetaFun PDF 生成が成功することを自動テストする。これにより、MPLIB 実行前の変換経路も確定できた。

同フック位置での `tex.inputlineno` は `0` だった。MP ソースの元行番号は `specification` にも含まれない。そのため、型付き環境の開始時に TeX 側で行番号を取得し、専用インターフェースの別フィールドとして Lua へ渡す必要がある。

製品実装ではグローバルな差し替えではなく、型付きブロック専用の ConTeXt–Lua インターフェースを追加する。

## Lua から渡される主な項目

`メタポストグラフィック` の入力仕様として、`mpgraphic` に次のフィールドが定義されている。

- `instance`
- `format`
- `data`
- `initializations`
- `extensions`
- `inclusions`
- `definitions`
- `figure`
- `method`
- `namespace`

型付き前処理の最小実装で必要なのは `data` である。`instance` / `format` / `method` は実行先の MetaFun インスタンスを維持するため、原則として変更しない。

## LuaMetaTeX MPLIB の実行境界

`mlib-run.lmt` は `mplib.new` で MP インスタンスを作り、実行時は `mpx:execute(data)` を呼ぶ。ConTeXt 側は実行結果の次のフィールドを使っている。

- `status`: 成否。`0` なら通常成功。
- `term`: 端末出力。
- `error`: エラー文字列。
- `log`: MetaPost ログ。
- `fig`: 生成図形。ConTeXt 側の `metapost.convert` へ渡される。

## スキャナーと内部値 API

LMTX の `mlib-lua.lmt` は、LuaMetaTeX の MPLIB 結合を次のように公開している。

- `mp.scan`: `next`、`expression`、`token`、`symbol`、`property`、`numeric`、`integer`、`boolean`、`string`、`pair`、`color`、`cmykcolor`、`transform`、`path`、`pen`。
- `mp.skip.token`: 現在の MP スキャナーのトークンを飛ばす。
- `mp.get.hashentry`: MP 記号表のエントリと種類を取得する。
- `mp.inject`: numeric、pair、boolean、integer、string、color、cmykcolor、transform、path などを MP 評価器へ戻す。

ただし、これらは独立した静的解析 API ではない。`metapost.pushscriptrunner(mpx)` が設定した「現在実行中の MP インスタンス」に対して動き、MetaPost 側から `runscript` によって Lua を呼び出した間に利用される。このため、前処理の静的型検査器にそのまま利用するものではない。

MetaFun にはこの API を使う `showhashentry` と `showproperty` がある。境界テストで `numeric typed_probe;` の宣言と代入の前後に両方を実行する。

宣言直後の `showhashentry "typed_probe";` は `command = tag`、`detail = numeric` を返した。値 `42` の代入後は `command = tag`、`detail = known` へ変化した。したがって、この API から宣言直後の種類は読めるが、評価が進むと記号表の現在状態を反映した種類に変わる。実行済み範囲の内省には使えるが、実行前の全構文木を取得する API ではない。

## 現時点の判断

- [x] MP 入力文字列は、MPLIB 実行前に Lua で取得できる。
- [x] Lua で文字列を検査・変換し、既存 MetaFun 経路へ戻す設計が可能。
- [x] 現段階の縦断試作に LuaMetaTeX 本体改造は不要。
- [x] フェーズ 6 で Lua 前処理を製品経路とし、本体 fork を却下した。詳細は [Lua継続か本体改造か.md](../Lua継続か本体改造か.md)。
- [x] MPLIB 直前では `tex.inputlineno` が `0` となり、元行番号を利用できないことを実測した。
- [x] TeX 側の元行番号を型付き専用インターフェースから Lua へ渡す。`\startMPt` が `\inputlineno+1` を `base_line` として渡す。
- [x] 実行中の MetaPost スキャナー、トークン、式、記号表、値への Lua API を特定した。
- [x] `showhashentry` 経由で実行中の記号表を読み、宣言直後の `tag` / `numeric` が代入後に `tag` / `known` へ変わることを実測した。
- [x] 現行 API は `runscript` 中の内省・スキャン用で、独立した事前構文解析 API ではないと分類した。
- [ ] MetaPost マクロ展開後の構文全体へ前処理層から介入できる API は未確定。

## 主な参照ソース

- `tex/context/base/mkxl/meta-ini.mkxl`: `\startMPcode`、`\meta_process_graphic`、`\clf_mpgraphic`。
- `tex/context/base/mkxl/mlib-ctx.lmt`: `metapost.graphic`、`mpgraphic` インターフェース。
- `tex/context/base/mkxl/mlib-pps.lmt`: `metapost.graphic_base_pass`。
- `tex/context/base/mkxl/mlib-run.lmt`: `metapost.pushformat`、`metapost.run`、`mpx:execute`。
- `tex/context/base/mkxl/mlib-lua.lmt`: `mp.scan`、`mp.get`、`mp.inject`、現在の MP インスタンス管理。
- `tex/context/base/mkxl/mlib-lmp.lmt`: `showproperty`、`showhashentry` とスキャナー API の実用例。
