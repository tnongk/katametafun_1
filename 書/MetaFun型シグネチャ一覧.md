# MetaFun 型シグネチャ一覧

- 作成日: 2026-08-20
- 基準処理系: ConTeXt LMTX 2025.06.12 / LuaMetaTeX 2.11.07
- 状態: 1.0.0 完成。シグネチャ追加も Lua 前処理で行う。

## 記法と取り込み方針

- 表の型は型付き表層の意味型である。
- 同名演算子は左辺・右辺の完全一致で解決し、暗黙変換は行わない。
- 未登録のマクロやシグネチャを `Any` で通さず、`untyped` 境界へ隔離する。公式マニュアルのばね図は 0.11 で `\startMPcode` と `untyped` 併用の両方を確認した。
- 表層に属するかは選んだ抽象の閉じ方で決め、着手順だけ実作で決める。手元の図に出たかは会員資格にしない。詳細は [型検査範囲拡張計画](./型検査範囲拡張計画.md) を正本とする。
- ユーザー定義の `def` は型注釈を手書きし、展開前に定義本体と呼出しを検査する。既存 MetaFun マクロの自動解析は後続とする。

## 優先順位

| 優先度 | 表層構文 | 型シグネチャ | 状態 |
|---|---|---|---|
| P0 | `point(x,y)` | `Scalar × Scalar → Point` | 0.1 実装済み |
| P0 | `vector(x,y)` | `Scalar × Scalar → Vector` | 0.1 実装済み |
| P0 | `+`、`-` | `Scalar` / `Point` / `Vector` / `Color` / `CmykColor` の登録済み完全一致シグネチャ | 0.1 / 0.20 実装済み |
| P0 | `--` | `Point × Point → Path`、`Path × Point → Path`、`Path × Path → Path` | 0.2 / 0.19 実装済み |
| P0 | `draw p` | `Path → Statement` | 0.2 実装済み |
| P1 | `pencircle` | `Pen` | 0.3 実装済み |
| P1 | `p scaled s` | `Pen × Scalar → Pen` | 0.3 実装済み |
| P1 | `draw p withpen q` | `Path × Pen → Statement` | 0.3 実装済み |
| P2 | `fullcircle`、`unitsquare` | `ClosedPath` | 0.16 で閉路へ変更 |
| P2 | `cycle` / `..` | `Point/Path/ClosedPath × Point → Path`、`Path/ClosedPath × Path/ClosedPath → Path`、`Path/ClosedPath × cycle → ClosedPath` | 0.16 / 0.19 |
| P2 | `{dir}` / `tension` / `controls` | 接続修飾。`dir Angle → Vector` | 0.18 実装済み |
| P2 | `fill p` | `ClosedPath → Statement` | 0.16 で閉路のみ |
| P2 | `drawarrow p` | `Path/ClosedPath → Statement` | 0.16 実装済み |
| P2 | `if` / `elseif` / `else` / `fi;` | Boolean条件の文形式。各分岐は外側環境の複製 | 0.30 で実装 |
| P2 | `if` / `elseif` / `else` / `fi` | Boolean条件の式形式。同じ型、またはPath / ClosedPathはPath | 0.31 で実装 |
| P2 | `for` / `upto` / `downto` / `step until` / `endfor;` | Scalar範囲の文形式。ループ変数は本体限りのScalar | 0.32 で実装 |
| P2 | `for` / `--` / `..` / `endfor` / `cycle` | パス接続を挿入する式形式。断片と末尾はPointまたはPath。`cycle`末尾はClosedPath | 0.33 で実装 |
| P2 | `if` / `-` / `fi` | 符号を挿入するトークン断片。分岐は空または`-`。結果は後続の式 | 0.34 で実装 |
| P2 | `odd` | `odd Scalar -> Boolean`。前置演算 | 0.34 で実装 |
| P2 | `(x, y)` | `Scalar × Scalar → Point`、`Length × Length → Point`。コンマ無しはグループ化 | 0.35 で実装 |
| P2 | 式形式 `for` の `{dir}` / `tension` / `controls` | 断片の接続修飾。型規則は 0.18 と同じ | 0.36 で実装 |
| P3 | `identity` | `Transform` | 0.5 実装済み |
| P3 | `x transformed t` | `Point/Path/Pen × Transform → 同種型` | 0.5 実装済み |
| P3 | `x shifted v` | `Point/Path/Transform × Vector → 同種型` | 0.5 実装済み |
| P3 | `x rotated a` | `Point/Vector/Path/Pen/Transform × Angle → 同種型` | 0.6 実装済み |
| P3 | `x scaled s` | 複数の幾何型 `× Scalar → 同種型` | Pen / Path / Transform / Picture は実装済み |
| P3 | `x xscaled s` / `x yscaled s` / `x slanted s` | Pen / Path / Transform / Picture の登録済みシグネチャ | 0.27 で実装 |
| P4 | `image(text)` | `TypedStatement* → Picture` | 0.7 実装済み |
| P4 | `draw pic` | `Picture → Statement` | 0.7 実装済み |
| P4 | `boundingbox pic` / `bbox pic` | `Picture → ClosedPath` | 0.16 で閉路へ変更 |
| P4 | `boundingbox p` / `bbox p` | `Path/ClosedPath → ClosedPath` | 0.27 で実装 |
| P4 | `textext(s)` | `String → Picture` | 0.26 で実装 |
| P4 | `thelabel(s,p)` | `String × Point → Picture` | 0.26 で実装 |
| P4 | `label(s,p)` | `String × Point → Statement` | 0.26 で実装 |
| P4 | `thelabel.<position>(s,p)` | `String × Point → Picture` | `top` / `bot` / `lft` / `rt` / 斜め四方向を実装 |
| P4 | `label.<position>(s,p)` | `String × Point → Statement` | `top` / `bot` / `lft` / `rt` / 斜め四方向を実装 |
| P5 | `withcolor c` | `DrawStatement × Color/CmykColor → Statement` | 0.8 / 0.13 実装済み |
| P5 | `color(r,g,b)` | `Scalar × Scalar × Scalar → Color` | 0.8 実装済み |
| P5 | `cmykcolor(c,m,y,k)` | `Scalar⁴ → CmykColor` | 0.13 実装済み |
| P5 | `withtransparency(a,t)` | `DrawStatement × Scalar/MixMode × Scalar → Statement` | 0.17 / 0.21 実装済み |
| P5 | `drawarrow p withpen q` | `Path/ClosedPath × Pen → Statement` | 0.37 で実装。0.8 のスライス制限であり、Picture への `withpen` 拒否とは別 |
| P5 | `dashed d` | 描画文 × `evenly` / `withdots` / `dashpattern` | 0.38 で実装 |
| P5 | `dashed d scaled s` | `DashPattern × Scalar → DashPattern` | Length 倍は拒否 |
| P5 | `fill p withpen q` | `ClosedPath × Pen → Statement` | 0.39 で実装 |
| P5 | `withopacity o` | 描画文 × Scalar または `(Scalar, Scalar)` | 0.38 で実装。`withtransparency` とは併用しない |
| P5 | `(Scalar, Length)` / `(Length, Scalar)` | `Point` | 0.39 で実装。Vector へは推論しない |
| P5 | `Path {dir} -- cycle` | `ClosedPath` | 0.39 で実装 |
| P6 | `forever` / `exitif` | ループ制御 | 0.39 で実装 |
| P6 | `forsuffixes` | suffix ループ | 0.39 で実装。宣言済み identifier のみ |
| P6 | `for i = a, b, c` | 値リストループ | 0.40 で実装。各値は Scalar |
| P6 | `for item within picture` | Picture内オブジェクトのループ | 0.40 で実装。ループ変数は Picture |
| P6 | `{dir ...} .. endfor cycle` | 式形式 for の方向付き閉路 | 0.40 で実装。`endfor {dir ...} cycle` は無効 |
| P6 | 数値 suffix 識別子 | `kmz1` / `点1` など | 0.40 で実装 |
| P6 | ドット付き名前 / 一般 letter suffix | `kmnode.kmstart` / `kmz1r` | 0.42 で実装。suffix 引数は対象外 |
| P5 | `Color / Scalar` / `CmykColor / Scalar` | 同色モデル内の成分除算 | 0.41 で実装 |
| P5 | `Scalar[Color, Color]` | 色補間 | 0.41 で実装 |
| P6 | `scalar name[]` / `name[i]` | Scalar 配列 | 0.40 で実装。添字は Scalar |
| P6 | `point[]` / `color[]` / `cmykcolor[]` | 配列 | 0.41 で実装。二次元は 0.43 |
| P6 | `name[][]` / `name[i][j]` | 二次元配列 | 0.43 で実装。三次元以上は対象外 |
| P6 | `path[]` / `pen[]` など | 全登録型の配列 | 0.44 で実装 |
| P5 | `12pt`、`3mm` など | `Length` | 0.6 実装済み |
| P5 | `30deg` | `Angle` | 0.6 実装済み |
| P5 | `+`、`-`、`*`、`/` | `Length` / `Angle` の登録済み次元シグネチャ | 0.6 実装済み |
| P5 | `+`、`-`、`*` | `Color` / `CmykColor` の同型加減と `Scalar` 倍 | 0.20 実装済み |
| P5 | `point` / `vector` | `Length × Length → Point/Vector` | 0.6 実装済み |
| P5 | `"..."`、`&`、`decimal s` | `String`、`String × String → String`、`Scalar → String` | 0.26 で実装 |
| P5 | `reverse p` / `arclength p` | `Path → Path` / `Path → Length`。reverse は閉路性を保存 | 0.27 で実装 |
| P5 | `unitvector v` / `angle v` | `Vector → Vector` / `Vector → Angle` | 0.27 で実装 |
| P5 | `point t of p` / `direction t of p` | `Scalar × Path → Point/Vector`。ClosedPath も入力可 | 0.28 で実装 |
| P5 | `subpath (a,b) of p` | `Scalar × Scalar × Path → Path`。ClosedPath からも結果は Path | 0.28 で実装 |
| P5 | `<`、`<=`、`>`、`>=`、`=`、`<>` | 同じScalar / Length / Angle同士からBoolean。`=` / `<>`はBoolean同士も可 | 0.29 で実装 |
| P5 | `not b` / `a and b` / `a or b` | `Boolean → Boolean` / `Boolean × Boolean → Boolean` | 0.29 で実装 |
| P6 | `def name(expr T x) : R = e` | `(T, ...) -> R`。0 引数は `name` / `name()` | 0.9 / 0.22 実装済み |
| P6 | `def name(expr T x) = stmts` | `(T, ...) -> Statement`。0 引数は `name;` / `name();` | 0.14 / 0.22 実装済み |
| P6 | `vardef name(expr T x) : R = e` | `(T, ...) -> R`。0 引数可 | 0.15 / 0.22 実装済み |
| P6 | `primarydef T1 x op T2 y : R = e` | `T1 op T2 → R`。識別子の中置。secondary / tertiary も同形 | 0.23 実装済み |
| P6 | `e1 = e2` | `T × T → Statement` | 0.10 実装済み |

## 根拠と注意

- `mp-base.mpiv` の `draw expr p` は実行時に `picture p` を分岐し、それ以外を `doublepath p` として扱う。型付き層では、実行時分岐を `Path` / `Picture` のシグネチャに分解する。
- `withpen` は draw コマンドのオプション列に現れる。0.8 では `draw Path` に対して `withpen` と `withcolor` を各一つまで認める。`drawarrow withpen` は同系統であり、0.37 で実装した。
- `dashed` は `withpen` / `withcolor` と同じ描画修飾の層に属する。0.38 では `evenly` / `withdots` / `dashpattern(on/off ...)` を検査する。`withopacity` も同系統であり、`withtransparency` とは併用しない。
- `image(text t)` は式一つではなく文列を実行して `Picture` を返す。0.7 では `image( ... )` 内を通常の型付き文として検査する。
- `Length` / `Angle` は MetaPost 上では `numeric` だが、型付き層では `Scalar` と同一視しない。Length の単位は MetaPost の定義を保持し、`deg` は数値へ消去する。
- `Vector transformed Transform` は平行移動成分をVectorへ加えてしまうため登録しない。平行移動を持たない `LinearTransform` の導入時に再検討する。
- `draw Picture withpen Pen` は拒否する。MetaPost の `draw` は picture 分岐で `also` を使い、Path 用の `withpen` を適用しないためである。
- `color(r,g,b)` は MetaPost の color リテラル `(r,g,b)` へ消去する。`cmykcolor(c,m,y,k)` は 4 項リテラル `(c,m,y,k)` へ消去し、`Color` とは別型とする。
- 0.9 の `def` は `expr` 引数と式本体だけを展開前検査する。`suffix` / `text` / 優先度つき引数は値ではない、または未評価トークンなので後続とする。
- 0.14 の文列 `def` も展開前検査する。呼出しは文であり、式マクロとは別物とする。
- 0.15 の `vardef` は戻り型必須で、本文の文のあとに戻り式を置く。局所宣言は `enddef` の外へ出さない。
- 0.16 の `ClosedPath` は `Path` の部分型である。`fill` は閉路だけを受理し、宣言を `path` にすると閉路情報は消える。
- 0.17 の `withtransparency(a, t)` は無次元 Scalar 二つを取り、`withpen` / `withcolor` と各一つまで併用できる。0.21 では `"normal"` など MetaFun が `nametransparent` へ解決する 16 種のモード名も受理する。String 導入後も混合モードは既知の文字列リテラルに限る。
- 0.26 の String は `string` / `文字列型`、リテラル、`&`、`decimal Scalar` を扱う。String 方程式は定義せず `:=` だけを使う。`label` は Picture を返す式ではなく描画文である。
- 0.18 の方向指定は `{ Vector }`、`{ curl Scalar }`、`{ Scalar, Scalar }`。`tension` / `controls` は `..` にだけ付ける。`dir Angle` は Vector を返す。
- 0.19 のパス接続は `Path/ClosedPath × Path/ClosedPath → Path`。閉路同士をつないでも開路である。`Point -- Path` は未定義のままとする。
- 0.20 の色演算は同型の加減、無次元 `Scalar` 倍、同色モデル内の除算、および `Scalar[Color, Color]` 補間である。RGB と CMYK は混ぜず、色どうしの乗算は後続とする。
- 0.22 の 0 引数 `def` / `vardef` は括弧なしと空の `()` をどちらも認める。引数がある関数を括弧なしで書くことは拒否する。
- 0.23 の演算子定義は識別子の中置だけである。`primarydef` は `scaled` より低く `*` より高い。`secondarydef` は `*` / `/` と同じ段、`tertiarydef` は `+` / `-` と同じ段。同じ名前を別段に置くことは拒否する。記号演算子と関数呼出し形式は対象外。
- 0.10 の `=` は両辺が同じ意味型であることだけを検査する。0.16 では右辺が左辺へ代入可能であることへ緩める。値の求解と未知量の決定状態は MetaPost に残す。
- 0.12 の `..` / `cycle` は `--` と同じ接続規則で展開せず検査する。方向指定とテンションは 0.18 で追加した。
- 0.30 の文形式 `if` は Boolean 条件の文列分岐である。各分岐は外側環境の複製から始まり、局所宣言は `fi` 後へ出さない。
- 0.31 の式形式 `if` は各分岐が式一つで `else` 必須である。同じ型、または Path / ClosedPath の混在を Path へ合流する。トークン断片は対象外。
- 0.32 の文形式 `for` は Scalar 範囲の `upto` / `downto` / `step until` である。ループ変数は本体限りの Scalar で、本体内宣言は `endfor` 後へ出さない。
- 0.33 の式形式 `for` は Point / Path 断片と `--` / `..`、末尾の Point / Path / `cycle` である。ループ変数は断片限り。トークン断片と生 pair は対象外。
- 0.34 の符号断片 `if` は空または `-` の分岐と後続の式である。`odd Scalar -> Boolean` を前置する。生 pair は対象外。
- 0.35 の生 pair は `(Scalar, Scalar)` / `(Length, Length) -> Point` である。コンマ無しはグループ化。Vector へは推論しない。
- 0.36 の式形式 `for` は断片へ 0.18 と同じ方向指定、`tension`、`controls` を付けられる。`--` への `tension` / `controls` は拒否する。
- 0.37 の `drawarrow withpen` は Path / ClosedPath に Pen を付ける。`fill withpen` と Picture への `withpen` は拒否したままである。
- 0.40 の値リスト `for` は Scalar 列を走査する。`for within` は Picture 内の描画オブジェクトを走査し、ループ変数を Picture とする。式形式 `for` の方向指定は反復断片の最終点側に置き、`endfor cycle` で ClosedPath を返す。Scalar 配列は `scalar name[]` と Scalar 添字だけを受理する。
- 0.43 の二次元配列は `name[][]` とちょうど二つの Scalar 添字である。要素型は Scalar / Point / Color / CmykColor。部分添字と三次元以上は対象外である。
- 0.44 の配列は宣言できるすべての型を要素にする。ClosedPath の部分型規則は要素でも同じである。
- 0.45 は公開シグネチャを変えず、内部識別子をエスペラントへ改名し、表層型名にエスペラント別名を追加する。
- 1.0.0 は表の予定シグネチャを実装済みとし、三次元以上の配列、suffix 引数付きマクロ、完全互換解析を対応範囲外として固定する。

## 確認した処理系ソース

- `metafun.mpiv`: MetaFun の入力モジュール一覧。
- `mp-base.mpiv`: `draw`、`fill`、`image`、`drawarrow`、`pencircle`、`fullcircle`、`unitsquare`。
- `mp-tool.mpiv`: `withcolor`、`boundingbox`、MetaFun 拡張版 `drawarrow`。
- `mp-mlib.mpiv`: `withtransparency`。
