# 型付き MetaFun 0.23 完了記録

- 作成日: 2026-08-20
- 完了日: 2026-08-21
- 状態: 型付き MetaFun **0.23.0 完成**
- 経路: Lua 前処理。本体改造は [判定記録](../Lua継続か本体改造か.md) の再検討条件が立つまで行わない

0.23 の機能、試験、内部整理が完了した時点の記録である。新しい言語機能は別バージョンの計画を作って扱う。

試験と内部整理の詳細は [試験とリファクタ計画.md](./試験とリファクタ計画.md) を見る。

## 完了項目

- [x] `Path -- Path` / `Path .. Path`
- [x] 色演算（`Color` / `CmykColor` の加減乗）
- [x] 文字列の混合モード名（`"normal"`）または `withopacity`
- [x] 引数なし `def` / `vardef`
- [x] `primarydef` など演算子定義
- [x] 先行研究の借りる設計 / 採用しない設計を記録する
- [x] 単体の拒否と消去を仕様へ揃える
- [x] 診断ハーネスを強くする
- [x] 代入可能性と演算子解決を一本化する
- [x] パーサー内の重複を削る

## いま使えること（0.23）

型: `Scalar`、`Length`、`Angle`、`Point`、`Vector`、`Path`、`ClosedPath`、`Pen`、`Transform`、`Picture`、`Color`、`CmykColor`

- [x] `\startMPt` で型検査し、型消去して MetaFun 実行
- [x] `Point` / `Vector` を分離し、`Point + Point` を実行前に拒否
- [x] `--` / `..` / `cycle`。`ClosedPath <: Path`。`fill` は閉路のみ
- [x] `Path -- Path` / `Path .. Path`。閉路同士も開路の `Path`。`Point -- Path` は未定義
- [x] `{ Vector }` / `{ curl Scalar }` / `{a, b}`、`dir Angle`、`.. tension ..`、`.. controls Point ..`
- [x] `Color` / `CmykColor` の加減と `Scalar` 倍。RGB と CMYK は混ぜない
- [x] `withpen` / `withcolor` / `withtransparency(Scalar|MixMode, Scalar)` を各一つ。`"normal"` など 16 種のモード名
- [x] 式 `def`、文 `def`、戻り型必須の `vardef`。引数なしは `name` / `name()` / `name;`
- [x] `primarydef` / `secondarydef` / `tertiarydef`。識別子の中置演算子。同じ名前を別段に置くことは拒否
- [x] `untyped { }` と `\startMPcode` で既存 MetaFun を併用
- [x] フェーズ 6: Lua 前処理を製品経路とする

仕様: [型付きMetaFun最小仕様.md](../型付きMetaFun最小仕様.md)  
シグネチャ: [MetaFun型シグネチャ一覧.md](../MetaFun型シグネチャ一覧.md)  
先行研究: [先行研究の設計判断.md](../先行研究の設計判断.md)  
品質: [試験とリファクタ計画.md](./試験とリファクタ計画.md)

## 先送り（意図的）

いまの目標では着手しない。必要になったら「次にやる」へ上げる。

- [ ] `whatever`、未知量の決定状態、ソルバーと型の統合
- [ ] `suffix` / `text` / 優先度つき引数
- [ ] 無注釈マクロ、既存 MetaFun マクロの自動解析
- [ ] 生 `pair` / `boolean` / `string`
- [ ] `rad`、複合次元、面積型、単位の自動換算表示
- [ ] `boundingbox Path`、`image` の suffix 付き位置合わせ
- [ ] 比較、内積
- [ ] 制御構文、ループ、配列
- [ ] 型推論による無注釈宣言
- [ ] ブロックを跨いだ型環境の共有
- [ ] LuaMetaTeX / MPLIB の fork

## 完了した計画

| 文書 | 内容 |
|---|---|
| [型安全MetaFun実行計画.md](./型安全MetaFun実行計画.md) | フェーズ 0〜6 と 0.1〜0.17 の作業記録 |
| [型拡張優先順位.md](./型拡張優先順位.md) | 型を足す順と各バージョンの取り込み範囲 |
| [LuaMetaTeX-MetaFun境界調査.md](./LuaMetaTeX-MetaFun境界調査.md) | Lua と MPLIB の境界 |
| [型安全化の現実性.md](./型安全化の現実性.md) | 調査対話ログ |

生きている判断・仕様は `書/` に残す。

- [Lua継続か本体改造か.md](../Lua継続か本体改造か.md)
- [単位次元設計.md](../単位次元設計.md)
- [先行研究の設計判断.md](../先行研究の設計判断.md)
- [試験とリファクタ計画.md](./試験とリファクタ計画.md)
