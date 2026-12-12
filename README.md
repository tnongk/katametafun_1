# かたメタファン

**失敗作です。** 当初は MetaPost の構文も含めて静的に検査しようとしましたが、実装は点・向量・長さ・角度などの精密型の検査と型消去が中心になってしまいました。
後継は、[かたメタファン其二](https://github.com/tnongk/katametafun_2) です。

型で堅めた MetaFun 。
LuaMetaTeX 上の MetaFun に、Lua 前処理による型付き層を追加する企画です。

以下、人工知能が書いています。

[![Unit tests](https://github.com/tnongk/katametafun_1/actions/workflows/unit-tests.yml/badge.svg)](https://github.com/tnongk/katametafun_1/actions/workflows/unit-tests.yml)

## 関連企画との比較

作るにあたって、通常の MetaFun に型を持ち込む方法だけでなく、既存の型付き作図言語や宿主言語への埋め込み、LuaMetaTeX / MPLIB 本体の改造も比較しました。

| 性質 | かたメタファン | 通常の MetaFun | Asymptote | Functional MetaPost | MLPost | LuaMetaTeX / MPLIB 改造案 |
|---|---|---|---|---|---|---|
| 位置づけ | Lua 前処理層 | 作図マクロ | 独立言語 | Haskell DSL | OCaml ライブラリ | 改造エンジン |
| 図を書く言語 | MetaPost 風 | MetaPost | Asymptote | Haskell | OCaml | MetaPost |
| 幾何・数量の型 | 点・向量・長さ・角度などを区別 | `pair` / `numeric` など | 組み込み型 | Haskell の型 | OCaml の型 | エンジン内の型タグ（案） |
| 型付け | 静的 | 動的 | 静的 | 静的（Haskell） | 静的（OCaml） | 動的（案） |
| 型の検査時期 | Lua 前処理時（MPLIB 実行前） | MPLIB 実行時 | コンパイル時 | Haskell の型検査時 | OCaml の型検査時 | マクロ展開後の実行時（案） |
| 型の実現方式 | 型消去 | MPLIB の値型 | 処理系内の型 | Haskell の型で検査し MetaPost を生成 | OCaml の型で検査し MetaPost を生成 | MPLIB の値に補助タグを保持（案） |
| 描画の実行系 | 配布版 MPLIB | 配布版 MPLIB | 独自処理系 | MetaPost | MetaPost | 改造版 MPLIB |
| 既存 MetaFun との併用 | 可 | — | ソース非互換 | 直接併用しない | 直接併用しない | 全 MP 実行に影響し得る |
| 追加導入 | ConTeXt モジュール | 不要 | 専用処理系 | Haskell 環境 | OCaml 環境 | カスタムエンジン |

かたメタファンでは、MetaPost の `pair` や `numeric` などを作図上の用途に応じて細かく区別する型を**精密型**と呼びます。Lua で静的に検査した後、精密型を消去して通常の MetaFun として実行します。

MLPost の論文は結論（14頁）で、より精密な OCaml の型を使い、閉じた経路と開いた経路、あるいは点と向量を区別することを将来の課題として挙げています。かたメタファンでは `Path` と閉路を保証する `ClosedPath`、`Point` と `Vector` の区別を静的検査に使います。[Faire bonne figure avec MLPost（2009年）](https://usr.lmf.cnrs.fr/~jcf/publis/mlpost-fra.pdf#page=14)

設計判断の詳細と採用しなかった案は、[先行研究の設計判断](./%E6%9B%B8/%E5%85%88%E8%A1%8C%E7%A0%94%E7%A9%B6%E3%81%AE%E8%A8%AD%E8%A8%88%E5%88%A4%E6%96%AD.md) と [Lua 継続か本体改造か](./%E6%9B%B8/Lua%E7%B6%99%E7%B6%9A%E3%81%8B%E6%9C%AC%E4%BD%93%E6%94%B9%E9%80%A0%E3%81%8B.md) に記録しています。

### この企画の特色と利点

- **MetaPost の書き味を保つ:** 別の宿主言語や C 系の作図言語を学び直さず、`point A;` や `A -- B` のような MetaPost らしいコードで書ける。
- **図形の意味の取り違えを早く見つける:** `Point + Point`、`Length + Angle`、開いた `Path` への `fill` などを MPLIB で描画する前に拒否し、元の `.tex` の行・列とともに報告する。
- **MPLIB の実績ある機能をそのまま使う:** 型検査後は通常の MetaFun に戻すため、経路計算、方程式ソルバー、描画を再実装しない。
- **既存資産と段階的に併用できる:** `\startMPcode` には介入せず、型付き層がまだ扱わない MetaFun 構文は `untyped { ... }` で局所的に使える。
- **導入と保守が軽い:** ConTeXt モジュールとして追加でき、LuaMetaTeX / MPLIB の fork や専用実行ファイルの配布、エンジン更新ごとのパッチ追従がいらない。

## 開発環境

OS へ常設した TeX Live は使わず、[`shell.nix`](./shell.nix) が作る極小 TeX Live 環境を使います。

```sh
nix-shell --pure
```

現在の基準環境は次の通りです。

- ConTeXt LMTX 2025.06.12
- LuaMetaTeX 2.11.07
- MPLIB for LuaMetaTeX 3.15

`shell.nix` の TeX Live 構成は次に限定しています。

- `scheme-infraonly`
- `luatex`
- `pdftex`
- `context`
- `pdfcrop`

PDF の検査用に `poppler-utils`、変換・調査用に `ghostscript` もシェルへ入ります。

## スモークテスト

```sh
nix-shell --pure --run 'bash scripts/test-smoke.sh'
```

テストは `HOME` と `TEXMFCACHE` を空の一時ディレクトリへ隔離し、ConTeXt のデータベースとフォーマットもそこに生成します。そのうえで次を確認します。

- `context` と `luametatex` がどちらも `/nix/store` から読み込まれる。
- MetaFun が LuaMetaTeX 内蔵 MPLIB で実行される。
- PDF が生成され、1 ページ以上ある。

成功時に表示される `artifacts` ディレクトリに、PDF と ConTeXt の実行ログが残ります。

## 型付き MetaFun 1.0.0

外部の型付き `.mp` ファイルは、モジュールだけで読み込めます。

```tex
\usemodule[katametafun]
\processMPtfile{xy.mp}

\starttext
\startMPcode
  % xy.mp で定義した変数やマクロを使う
\stopMPcode
\stoptext
```

`\processMPtfile` はファイルを型検査・型消去して、通常の MetaFun の inclusions に登録します。ファイル名は ConTeXt の検索機構で解決します。補助の `typed-mp-file.tex` や中間ファイルは不要で、複数のファイルを順に登録できます。型検査はファイルごとに独立して行います。エラー時は元ファイルの行・列を報告し、その内容を登録しません。

ローカルモジュールを読み、`\startMPt` を使います。

```tex
\usemodule[katametafun]

\starttext

\startMPt
  point A, B;
  point 原点, 終点;
  point D;
  vector v;
  path segment;
  closedpath marker;
  closedpath outline;
  path curve;
  path frame;
  path linked;
  pen stroke;
  transform placement;
  length marker_size;
  angle turn;
  picture badge;
  color ink;
  cmykcolor plate;
  point kmnode.kmstart, kmnode.kmstop;
  scalar grid[][];
  path routes[];
  pen strokes[];

  def connect(expr point from_point, point to_point) : path =
    from_point -- to_point
  enddef;

  def home : point = point(0, 0) enddef;

  primarydef scalar a avg scalar b : scalar =
    (a + b) / 2
  enddef;

  def mark(expr closedpath shape) =
    fill shape withcolor plate;
  enddef;

  vardef offset(expr point p, vector v) : point =
    point q;
    q := p + v;
    q
  enddef;

  A = home;
  原点 := point(0, 0);
  終点 := point(20, 20);
  B := point(100, 40);
  v := B - A;
  D := offset(A, v);
  segment := connect(A, B);
  outline := A -- B -- point(80, 10) -- cycle;
  curve := A{dir turn} .. B .. point(40mm, 25mm) .. cycle;
  linked := segment -- curve;
  marker_size := 8mm;
  turn := 15deg;
  marker := fullcircle scaled marker_size;
  stroke := pencircle scaled 1pt;
  placement := identity scaled 1.2 rotated turn shifted vector(10mm, 5mm);
  v := v rotated turn;
  segment := segment transformed placement;
  ink := color(0.1, 0.45, 0.2);
  plate := cmykcolor(0.15, 0.4, 0.7, 0);
  ink := (0.5 avg 1) * ink + darkred;
  badge := image(
    fill marker withcolor darkred;
    draw segment withpen stroke withcolor ink;
  );
  frame := boundingbox badge;

  draw segment withpen stroke withcolor ink withtransparency("normal", 0.5);
  draw curve dashed dashpattern(on 2pt off 1pt) withpen stroke withcolor ink;
  draw linked withpen stroke withcolor ink withopacity 0.75;
  fill marker withcolor darkred withtransparency(1, 0.4);
  fill marker withpen stroke;
  drawarrow segment withpen stroke withcolor darkgreen dashed withdots;
  forsuffixes p = segment, linked:
    draw p withcolor ink;
  endfor;
  kmnode.kmstart := point(0, 0);
  kmnode.kmstop := kmnode.kmstart + vector(20, 0);
  grid[1][1] := 0;
  grid[1][2] := 20;
  routes[1] := kmnode.kmstart -- kmnode.kmstop;
  strokes[1] := stroke;
  draw routes[1] withpen strokes[1] withcolor darkred;
  draw badge withcolor black;
  draw frame;
  draw 原点 -- 終点 withcolor darkred;
\stopMPt

\stoptext
```

実行時はプロジェクトの `texmf` を `TEXMFHOME` へ渡します。

```sh
TEXMFHOME="$PWD/texmf" context example.tex
```

型検査・型消去後の MetaPost ソースは verbatim catcode で配布版 MPLIB へ渡します。そのため、`untyped` 内の MetaPost `begingroup` / `endgroup` や、文字列内の `%`、`$`、バックスラッシュを TeX のグループ・注釈・数式・制御綴として再解釈しません。

### `.型.mp` のコンパイル

型付き MetaFun ソースを `.型.mp` として保存し、CLI から型消去済みの `.mp` を生成できます。

```sh
TEXMFHOME="$PWD/texmf" \
  mtxrun --script katametafun --compile 図形.型.mp
```

`図形.型.mp` の出力名は `図形.mp` になります。別の出力先は `--output` で指定します。

```sh
TEXMFHOME="$PWD/texmf" \
  mtxrun --script katametafun --compile 図形.型.mp --output=build/図形.mp
```

出力せずに型検査だけを行う場合は `--check` を使います。

```sh
TEXMFHOME="$PWD/texmf" \
  mtxrun --script katametafun --check 図形.型.mp
```

型エラーの診断は元の `.型.mp` の行・列を指します。エラー時は出力を作成・更新しません。出力は plain MetaPost 限定ではなく、`textext` や `withtransparency` などの MetaFun 機能を含み得る「型消去済み MetaFun ソース」です。

識別子の境界はMPLIBのUTF-8モードに合わせています。ASCII英字と `_`、および非ASCIIのUTF-8文字が同じletter classとして一つの名前になります。漢字・ひらがな・カタカナをそのまま使えます。letter の直後の ASCII 数字も identifier に含め、`kmz1` や `点1` を一つの名前として書けます。宣言はMPLIBで有効なsuffix family（`kmz[]`、`点[]`）へ自動変換され、代入・参照側の名前は維持されます。ドット付き名前（`kmnode.kmstart`）と、数値 suffix 直後の letter suffix（`kmz1r`）も一つの identifier です。ドットの前後に空白を入れると別の名前になります。`kmnode.kmstart` は `kmnode` とは別の名前なので、使う側も宣言が必要です。MetaFun がすでに定義している名前（例: `node`、`z`、`start`、`stop`）は、根だけでなくドット区切りの各要素でも避けてください。

型名は英語に加え、漢語またはエスペラント（x-システム: `cx` `gx` `hx` `jx` `sx` `ux`）の別名でも書けます。三者は同じ型であり、一つのブロック内で混在できます。これらの別名自体は型キーワードとなるため、変数名には使えません。

| 英語 | 漢語の別名 | エスペラント |
|---|---|---|
| `scalar` | `量型` | `skalaro` |
| `length` | `長型` | `longo` |
| `angle` | `角度型` | `angulo` |
| `point` | `点型` | `punkto` |
| `vector` | `向量型` | `vektoro` |
| `path` | `経路型` | `vojo` |
| `closedpath` | `閉路型` | `fermitavojo` |
| `pen` | `筆型` | `plumo` |
| `transform` | `変換型` | `transformo` |
| `picture` | `図型` | `bildo` |
| `color` | `色型` | `koloro` |
| `cmykcolor` | `四色型` | `cmykkoloro` |
| `string` | `文字列型` | `cxeno` |
| `boolean` | `真偽型` | `bulea` |

```metapost
点型 原点;
向量型 移動量;
色型 墨;
原点 := 点型(0, 0);
移動量 := 向量型(20, 10);
墨 := 色型(0.1, 0.2, 0.3);
```

```metapost
punkto origino;
vektoro transsxovo;
koloro inko;
origino := punkto(0, 0);
transsxovo := vektoro(20, 10);
inko := koloro(0.1, 0.2, 0.3);
```

文字列は `string` / `文字列型` / `cxeno` で宣言し、`"..."` と `&`、`decimal Scalar` を型付き式として使えます。`textext(String)` と `thelabel(String, Point)` は `Picture` を返し、`label(String, Point);` は描画文です。`thelabel.top` / `label.top` など、`top` / `bot` / `lft` / `rt` / `ulft` / `urt` / `llft` / `lrt` の位置指定も同じ型で使えます。

```metapost
量型 嬰数;
文字列型 音名;
図型 音標;
嬰数 := 2;
音名 := "$\sharp^{" & decimal 嬰数 & "}$";
音標 := thelabel.top(音名, 点型(20, 30));
label.bot(音名, 点型(20, 30));
```

### 1.0.0 の対応範囲

対応する型は `scalar`、`length`、`angle`、`point`、`vector`、`path`、`closedpath`、`pen`、`transform`、`picture`、`color`、`cmykcolor`、`string`、`boolean` です。`ClosedPath` は `Path` の部分型で、`fill` は閉路だけを受け付けます。宣言できる型はすべて一次元・二次元配列の要素になれます。添字は Scalar です。二次元配列はちょうど二つの添字が必要で、`grid[i]` だけを行として取り出すことはしません。

型付き表層では次を検査します。

- パスの接続・方向指定・`tension` / `controls`、部分取得（`point t of`、`direction t of`、`subpath (a, b) of`）
- 幾何変形、描画修飾（`withpen`、`withcolor`、`withtransparency`、`dashed`、`withopacity`。`DashPattern scaled Scalar` と閉路への `fill withpen` を含む）
- RGB / CMYK（同色モデル内の除算・補間含む）、文字列とラベル
- Boolean 比較と論理演算、文形式と式形式の条件分岐、符号断片の `if`、`odd`
- 生の pair リテラル（同次元、および Length と Scalar の混在）
- Scalar 範囲・値リストの文形式 `for`、`for within`、`forever` / `exitif` / `exitunless`、`forsuffixes`
- 式形式の `for`（パス断片、方向指定、方向付き閉路）
- 数値 suffix 識別子、ドット付き名前、一般 letter suffix
- 一次元・二次元配列

`def`、`vardef`、識別子の中置演算子、外部シグネチャ、式単位と文単位の信頼境界を利用できます。この版で検査しない文は `untyped { ... }` へ入れ、既存の `\startMPcode` はそのまま使用できます。

1.0.0 の予定機能は実装済みです。三次元以上の配列、suffix 引数付きマクロ、完全な MetaPost 互換解析は意図的に対応範囲外とし、必要な箇所は `untyped`、`unchecked`、`extern def`、または通常の `\startMPcode` で扱います。`draw Picture withpen` は MetaPost の picture 分岐との整合から拒否します。詳細は[最小仕様](./書/型付きMetaFun最小仕様.md)、[型検査範囲拡張計画](./書/型検査範囲拡張計画.md)、[単位・次元設計](./書/単位次元設計.md)を参照してください。

```metapost
boolean highlighted;
scalar n;
path marks;
n := 5;
highlighted := (n > 0) and odd(n);
if highlighted:
  draw origin -- (n, 0);
else:
  draw origin -- (0, n);
fi;
marks := for i = 1 upto n:
  (if odd(i): - fi i, 0)--
endfor (0, 0);
draw marks;
```

比較できるのは同じ型の Scalar、Length、Angle です。`=` と `<>` は Boolean 同士にも使えます。文レベルの `a = b;` は方程式なので、代入右辺の等値比較は `same := (a = b);` と括弧で囲みます。

### 信頼境界: `extern def` と `unchecked`

既存 MetaFun マクロや `untyped` 内の実装は、`extern def` で型シグネチャだけを宣言できます。本体は未検査の信頼境界ですが、宣言後の呼出しでは引数個数、引数型、式マクロと文マクロの区別を検査します。宣言自体は型消去時に空白となります。

```metapost
untyped {
  def midpoint(expr a, b) = a + .5 * (b - a) enddef;
}

extern def midpoint(expr point a, point b) : point;

point A, B, C;
A := point(0, 0);
B := point(20, 30);
C := midpoint(A, B);
```

未対応構文が文列全体ではなく式一つに収まる場合は、`unchecked 型 { ... }` で信頼境界を局所化できます。内部は未検査ですが、外へ戻った値の利用は指定型に基づいて再び検査されます。指定型が正しいことは利用者の責任です。

```metapost
path route;
route := unchecked path {
  existing_metafun_path(origin, 10) softened 0.2
};
draw route;
```

両者が保証する範囲は次のとおりです。

| 境界 | 型付き層が検査すること | 利用者が保証すること |
|---|---|---|
| `extern def` | 呼出しの引数個数・型、戻り値の利用、式と文の区別 | 実体の存在、実体の引数と戻り値が宣言どおりであること |
| `unchecked T { ... }` | 式の外側を明示型 `T` として検査 | 内部が実際に `T` の意味を満たす値を返すこと |
| `untyped { ... }` | 境界の外側だけ | ブロック内の宣言、演算、呼出し、描画のすべて |

次のような虚偽の宣言は検出できません。

```metapost
% 実体は開いた Path を返すのに、ClosedPath と表明している。
extern def existing_route(expr point a, point b) : closedpath;
fill existing_route(A, B);

% open_route が開路でも、型付き層は指定された ClosedPath を信頼する。
fill unchecked closedpath { open_route };
```

型消去後は `Path` と `ClosedPath` がどちらも MetaPost の `path` になるため、この誤りはMPLIBでも検出されない場合があります。信頼境界を安全に使う基準は次のとおりです。

- `extern def` は実装の近くに置き、実際に確認した最も狭いシグネチャを書く。
- `unchecked` は式一つに限定し、確実に保証できる型だけを書く。
- `Path` か `ClosedPath` か断定できない場合は、安全側の `Path` を選ぶ。
- 大きな未検査処理は `untyped` に隠したままにせず、可能なら `extern def` で入出力の境界を作る。
- 型付き表層で直接書ける処理に `extern def` や `unchecked` を使わない。

### 単体テスト

```sh
nix-shell --pure --run \
  'luametatex --luaonly tests/katametafun-unit.lua && \
   luametatex --luaonly scripts/check-type-error-examples.lua && \
   bash scripts/test-cli.sh'
```

同じ検査はGitHub Actionsでも、`main`へのpush、Pull Request、手動実行のたびに自動実行されます。

スモークテストは、通常 MetaFun、Lua/MPLIB 境界、型付き成功例、型エラー例、公式マニュアル由来の併用例をまとめて検証します。

### 型エラー実例集

よくある誤りと直し方は [型エラー実例集](./examples/type-errors/README.md) にまとめています。各例は単独の ConTeXt 文書として実行でき、上の検査コマンドで期待した診断になることも確認できます。

## 計画と調査ログ

- [型付き MetaFun 最小仕様](./書/型付きMetaFun最小仕様.md)
- [型検査範囲拡張計画](./書/型検査範囲拡張計画.md)
- [Length / Angle 単位・次元設計](./書/単位次元設計.md)
- [MetaFun 型シグネチャ一覧](./書/MetaFun型シグネチャ一覧.md)
- [Lua 継続か本体改造か](./書/Lua継続か本体改造か.md)
- [先行研究の設計判断](./書/先行研究の設計判断.md)
- [完了した計画と調査](./書/完了/型安全MetaFun実行計画.md)
