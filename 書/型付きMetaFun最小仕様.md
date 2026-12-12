# 型付き MetaFun 最小仕様

- 作成日: 2026-08-20
- バージョン: 1.0.0
- 状態: 1.0.0 完成版として固定

## 1. 目的

Lua 前処理による型検査から MetaFun 実行までの最小縦断スライスを定義する。この仕様は完全な MetaPost 互換言語ではなく、幾何の意味型と MetaPost 基本型の分離が有効かを確認するための実験仕様である。実装経路は Lua 前処理の ConTeXt モジュールであり、LuaMetaTeX 本体の改造は [判定記録](./Lua継続か本体改造か.md) の再検討条件が満たされるまで行わない。

## 2. 表層構文

型名は小文字の英語キーワード、漢語の別名、またはエスペラント（x-システム: `cx` `gx` `hx` `jx` `sx` `ux`）の別名で書く。型規則の説明では概念型を `Scalar`、`Point`、`Vector` と大文字で表す。別名は宣言、コンストラクタ、マクロの引数・戻り型、中置演算子の型注釈で英語名と同じに扱う。

```metapost
scalar scale;
point A, B;
point C;
point D;
vector displacement;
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
B := point(100, 40);
C := point(80, 10);
displacement := B - A;
D := offset(A, displacement);
A := A + displacement;
segment := connect(A, B);
outline := A -- B -- C -- cycle;
curve := A{dir turn} .. B .. point(40mm, 25mm) .. cycle;
linked := segment -- curve;
marker_size := 8mm;
turn := 15deg;
marker := fullcircle scaled marker_size;
stroke := pencircle scaled 1pt;
placement := identity scaled 2 rotated turn shifted vector(5mm, 10mm);
segment := segment transformed placement;
ink := color(0.1, 0.45, 0.2);
plate := cmykcolor(0.15, 0.4, 0.7, 0);
ink := (0.5 avg 1) * ink + darkred;
badge := image(
  fill marker withcolor darkred;
  draw segment withpen stroke withcolor ink;
);
badge := badge shifted vector(5mm, 0mm);
frame := boundingbox badge;
draw segment withpen stroke withcolor ink withtransparency("normal", 0.5);
mark(outline);
draw curve withpen stroke withcolor ink;
draw linked withpen stroke withcolor ink;
fill marker withcolor darkred withtransparency(1, 0.4);
drawarrow segment withpen stroke withcolor darkgreen;
draw badge withcolor black;
draw frame;

untyped {
  drawarrow origin -- displacement;
}
```

### 2.1 識別子

識別子のトークン境界はLuaMetaTeX MPLIBのUTF-8モードに合わせる。ASCII英字と `_`、および非ASCIIのUTF-8文字はMPLIBのletter classとして連続する間を一つの識別子にする。
MPLIBはUTF-8モードで127以上の各入力バイトをletter classに置く。このため漢字、ひらがな、カタカナだけでなく、非ASCIIの記号も識別子の一部になる。予約語はASCII表記だけを予約し、完成したトークンに対して判定する。0.40 では letter 連続の直後に ASCII 数字 `0`–`9` を identifier に含め、`kmz1` や `点1` を一つの識別子として受理する。型消去時には宣言中の数値suffixをMPLIBのsuffix family構文へ変換し、`point kmz1;` は `pair kmz[];` になる。代入・参照側の `kmz1` は維持する。0.42 ではさらにドット付き名前と、数値 suffix 直後の letter suffix を一つの identifier にする。

```text
identifier     = tag (numeric_suffix | dotted_suffix)* ;
tag            = (ASCII英字 | _ | 非ASCII UTF-8文字)+ ;
numeric_suffix = ASCII数字+ ;
dotted_suffix  = "." tag ;
```

数値 suffix の直後では `.` なしで tag を続けられる。`kmz1r` は一つの識別子であり、`kmz1` とは別の名前である。`kmnode.kmstart` と `a.b.c` も一つの識別子である。`kmnode` を宣言しても `kmnode.kmstart` は未宣言である。ドットの前後に空白がある場合は二つの識別子とする。`.` の直後が数字なら数値リテラル、`..` はパス接続のままとする。MetaFun がすでにマクロとして定義している名前（例: `node`、`z`、`start`、`stop`）を変数の根やドット区切りの要素に使うとMPLIBで衝突するため、各要素に使用者固有の名前を使う。

`label` / `thelabel` のドット付き名は、`top` / `bot` / `lft` / `rt` / `ulft` / `urt` / `llft` / `lrt` の8種だけを組み込みマクロとして扱う。一般の suffix 引数付きマクロ、`image` の位置合わせ、`textext.lft` などは未対応とする。

字句規則の正本は、LuaMetaTeX公式ソースの [`mp_do_initialize` と `mp_get_next`](https://github.com/contextgarden/context/blob/main/source/luametatex/source/mp/mp.c) とする。型付き表層が対応しないトークンも、可能な限り同じ文字クラス境界で分割してから構文エラーにする。

### 2.2 数値リテラル

符号を含まない整数と小数を `Scalar` リテラルとする。負数は単項 `-` と数値リテラルに分けて解釈する。

```text
0
12
0.5
.5
12.
```

`pt`、`bp`、`mm`、`cm`、`in` を直後に付けた数値は `Length`、`deg` を付けた数値は `Angle` とする。数値と単位の間に空白は許さない。指数表記は 0.6 の対象外とする。

### 2.3 コメント

MetaPost と同様に `%` から行末までをコメントとする。コメント内のトークンは無視するが、改行は保持する。

### 2.4 配列

宣言に使える型の識別子の直後に `[]` または `[][]` を付けて配列を宣言する。添字は Scalar である。二次元配列はちょうど二つの添字を要求し、`grid[i]` を行として取り出さない。三次元以上は対象外である。ClosedPath の部分型規則は要素でも同じである。

```metapost
scalar values[];
path routes[];
pen strokes[];
scalar grid[][];
values[1] := 2;
routes[1] := point(0, 0) -- point(10, 0);
strokes[1] := pencircle scaled 1pt;
grid[1][2] := 3;
draw routes[1] withpen strokes[1];
```

## 3. 文法

EBNF 風の表記で示す。

```text
program       = statement* ;

statement     = declaration
              | external_declaration
              | assignment
              | equation
              | def_statement
              | vardef_statement
              | operator_statement
              | macro_statement
              | draw_statement
              | fill_statement
              | drawarrow_statement
              | label_statement
              | if_statement
              | for_statement
              | untyped_block ;

declaration   = type identifier array_suffix? ("," identifier array_suffix?)* ";" ;
array_suffix  = "[]" | "[][]" ;
identifier    = tag (numeric_suffix | dotted_suffix)* ;
tag           = letter+ ;
numeric_suffix = digit+ ;
dotted_suffix = "." tag ;
external_declaration = "extern" "def" identifier parameter_list?
                     (":" type)? ";" ;
type          = "scalar" | "point" | "vector" | "path" | "closedpath" | "pen"
              | "transform" | "length" | "angle" | "picture" | "color"
              | "cmykcolor" | "string" | "boolean"
              | "量型" | "長型" | "角度型" | "点型" | "向量型" | "経路型"
              | "閉路型" | "筆型" | "変換型" | "図型" | "色型" | "四色型"
              | "文字列型" | "真偽型"
              | "skalaro" | "punkto" | "vektoro" | "vojo" | "fermitavojo" | "plumo"
              | "transformo" | "longo" | "angulo" | "bildo" | "koloro"
              | "cmykkoloro" | "cxeno" | "bulea" ;

assignment    = identifier ":=" expression ";" ;
equation      = expression "=" expression ";" ;

def_statement = "def" identifier parameter_list?
              ( ":" type "=" expression | "=" statement* ) "enddef" ";" ;
vardef_statement = "vardef" identifier parameter_list?
              ":" type "=" statement* expression "enddef" ";" ;
parameter_list = "(" ("expr" typed_param ("," typed_param)*)? ")" ;
typed_param   = type identifier ;
macro_statement = identifier ( "(" (expression ("," expression)*)? ")" )? ";" ;
operator_statement = ("primarydef" | "secondarydef" | "tertiarydef")
                   type identifier identifier type identifier
                   ":" type "=" expression "enddef" ";" ;

draw_modifiers = (("withpen" expression)
              | ("withcolor" expression)
              | ("withtransparency" "(" expression "," expression ")"))* ;
draw_statement = "draw" expression draw_modifiers ";" ;
fill_statement = "fill" expression draw_modifiers ";" ;
drawarrow_statement = "drawarrow" expression draw_modifiers ";" ;
label_statement = ("label" | positioned_label) "(" expression "," expression ")" ";" ;
positioned_label = "label." ("top" | "bot" | "lft" | "rt"
                  | "ulft" | "urt" | "llft" | "lrt") ;
if_statement = "if" expression ":" statement*
               ("elseif" expression ":" statement*)*
               ("else" ":" statement*)?
               "fi" ";" ;
if_expression = "if" expression ":" expression
                ("elseif" expression ":" expression)*
                "else" ":" expression
                "fi" ;
if_sign_fragment = "if" expression ":" ("-")?
                   ("else" ":" ("-")?)?
                   "fi" transformation ;
for_statement = "for" identifier "=" expression bound ":" statement*
                "endfor" ";"
              | "for" identifier "=" expression ("," expression)+ ":" statement*
                "endfor" ";"
              | "for" identifier "within" expression ":" statement*
                "endfor" ";" ;
for_expression = "for" identifier "=" expression bound ":"
                 direction_specifier? additive direction_specifier?
                 path_join join_specifier? direction_specifier?
                 "endfor" path_tail ;
bound         = "upto" expression
              | "downto" expression
              | "step" expression "until" expression ;
string_literal = '"' string_character* '"' ;

expression    = relation ;
relation      = path_expression
                (("<" | "<=" | ">" | ">=" | "=" | "<>")
                 path_expression)? ;
path_expression = additive (direction_specifier? path_join join_specifier? path_tail)*
              direction_specifier? ;
path_join     = "--" | ".." ;
join_specifier = "tension" additive ("and" additive)? ".."
              | "controls" additive ("and" additive)? ".." ;
path_tail     = direction_specifier? additive | "cycle" ;
direction_specifier = "{" ( "curl" additive | additive | additive "," additive ) "}" ;
additive      = multiplicative (("+" | "-" | "&" | "or" | tertiary_op) multiplicative)* ;
multiplicative = primary_op (("*" | "/" | "and" | secondary_op) primary_op)* ;
unary         = "-" unary | "not" unary | "odd" unary | "dir" unary | "decimal" unary
              | "reverse" unary | "arclength" unary | "unitvector" unary
              | "angle" unary | transformation ;
primary_op    = unary (primary_operator unary)* ;
primary_operator = identifier ;
secondary_op     = identifier ;
tertiary_op      = identifier ;
transformation = primary (transform_operator transform_operand)* ;
transform_operator = "scaled" | "xscaled" | "yscaled" | "slanted"
                   | "shifted" | "transformed" | "rotated" ;
transform_operand = "-" transform_operand | primary ;
primary       = number
              | "true" | "false"
              | length_literal
              | angle_literal
              | string_literal
              | identifier
              | "pencircle"
              | "nullpicture"
              | "fullcircle"
              | "unitsquare"
              | "identity"
              | color_value
              | image_expression
              | boundingbox_expression
              | unchecked_expression
              | path_query
              | point_constructor
              | vector_constructor
              | color_constructor
              | cmykcolor_constructor
              | function_call
              | if_expression
              | if_sign_fragment
              | for_expression
              | pair_literal
              | "(" expression ")" ;

pair_literal = "(" expression "," expression ")" ;

point_constructor  = "point"  "(" expression "," expression ")" ;
vector_constructor = "vector" "(" expression "," expression ")" ;
color_constructor  = "color"  "(" expression "," expression "," expression ")" ;
cmykcolor_constructor = "cmykcolor" "(" expression "," expression "," expression "," expression ")" ;
function_call      = identifier "(" (expression ("," expression)*)? ")" ;
color_value        = "red" | "green" | "blue" | "white" | "black"
                   | "darkred" | "darkgreen" ;
image_expression   = "image" "(" statement* ")" ;
boundingbox_expression = ("boundingbox" | "bbox") primary ;
unchecked_expression = "unchecked" type "{" raw_metafun_expression "}" ;
path_query    = "point" expression "of" path_operand
              | "direction" expression "of" path_operand
              | "subpath" "(" expression "," expression ")"
                "of" path_operand ;
path_operand  = "reverse" path_operand | primary ;

length_literal = number ("pt" | "bp" | "mm" | "cm" | "in") ;
angle_literal  = number "deg" ;

untyped_block = "untyped" "{" raw_metafun "}" ;
```

`raw_metafun` は文法解析しない。ただし、文字列、コメント、入れ子の `{ ... }` を考慮して対応する閉じ括弧を探す。

`--` と `..` は `+` / `-` より低い優先順位で左結合とする。`cycle` は接続の右辺にだけ置き、単独の Path 値にはしない。方向指定は接続の左右、またはパス末尾の点に置ける。`tension` と `controls` は `..` のあいだにだけ置く。Boolean演算はMPLIBと同じく、強い順に`not`、`and`、`or`、比較とする。比較は連鎖させない。

## 4. 型環境

宣言は現在の型付きブロックの型環境へ識別子と型を登録する。

- 同じ名前の再宣言はエラー。関数名と変数名の衝突も再宣言とする。
- 未宣言の識別子を型付き式で使うとエラー。
- 代入左辺は宣言済みの変数でなければならない。関数への代入は拒否する。
- 代入左辺の宣言型へ、右辺の推論型が代入可能でなければならない。`ClosedPath` は `Path` へ代入できる。逆はできない。
- `=` 方程式も、右辺が左辺へ代入可能でなければならない。左辺は識別子に限らない。
- `:=` の左辺だけが識別子でなければならない。式への代入は拒否する。
- 宣言済みの名前は、値が未決定でもその宣言型を持つ未知量として式に使える。初期化の有無は追跡しない。
- 暗黙の型変換は行わない。`ClosedPath` から `Path` への部分型だけを認める。
- `untyped` 内の宣言や代入は型環境に反映しない。
- `def` の引数は本体の間だけ型環境へ登録し、本体の後は外す。外側の変数は本体から参照できる。
- 文形式`for`のループ変数は宣言なしで本体にScalarとして入り、`endfor`後へは出ない。本体だけの宣言も`endfor`後へ出さない。外側の同名は本体で隠れ、終了後に復元する。
- 式形式`for`のループ変数は断片の式だけにScalarとして入り、末尾と`endfor`後からは見えない。

## 5. コンストラクタ

```text
point  : Scalar × Scalar → Point
vector : Scalar × Scalar → Vector
point  : Length × Length → Point
vector : Length × Length → Vector
```

二つの引数はどちらも `Scalar`、またはどちらも `Length` でなければならない。混合は拒否する。MetaPost の `(x,y)` は `pair` であり `Point` / `Vector` の区別がないため、型付き領域では裸の pair リテラルを許可しない。

## 6. 演算子の型規則

### 6.1 加算

| 左辺 | 右辺 | 結果 | 判定 |
|---|---|---|---|
| `Scalar` | `Scalar` | `Scalar` | 許可 |
| `Vector` | `Vector` | `Vector` | 許可 |
| `Point` | `Vector` | `Point` | 許可 |
| `Vector` | `Point` | `Point` | 許可 |
| `Point` | `Point` | — | 拒否 |
| `Length` | `Length` | `Length` | 許可 |
| `Angle` | `Angle` | `Angle` | 許可 |
| `Color` | `Color` | `Color` | 許可 |
| `CmykColor` | `CmykColor` | `CmykColor` | 許可 |

### 6.2 減算

| 左辺 | 右辺 | 結果 | 判定 |
|---|---|---|---|
| `Scalar` | `Scalar` | `Scalar` | 許可 |
| `Vector` | `Vector` | `Vector` | 許可 |
| `Point` | `Point` | `Vector` | 許可 |
| `Point` | `Vector` | `Point` | 許可 |
| `Vector` | `Point` | — | 拒否 |
| `Length` | `Length` | `Length` | 許可 |
| `Angle` | `Angle` | `Angle` | 許可 |
| `Color` | `Color` | `Color` | 許可 |
| `CmykColor` | `CmykColor` | `CmykColor` | 許可 |

### 6.3 単項マイナス

```text
- : Scalar → Scalar
- : Vector → Vector
- : Length → Length
- : Angle → Angle
- : Color → Color
- : CmykColor → CmykColor
```

`Point` の符号反転は幾何的な意味が不明確なため拒否する。

### 6.4 パス接続

```text
-- : Point × Point → Path
-- : Path × Point → Path
-- : ClosedPath × Point → Path
-- : Path × Path → Path
-- : ClosedPath × Path → Path
-- : Path × ClosedPath → Path
-- : ClosedPath × ClosedPath → Path
-- : Path × cycle → ClosedPath
-- : ClosedPath × cycle → ClosedPath
.. : Point × Point → Path
.. : Path × Point → Path
.. : ClosedPath × Point → Path
.. : Path × Path → Path
.. : ClosedPath × Path → Path
.. : Path × ClosedPath → Path
.. : ClosedPath × ClosedPath → Path
.. : Path × cycle → ClosedPath
.. : ClosedPath × cycle → ClosedPath
```

`--` は直線、`..` は曲線として消去せず MetaPost へ渡す。`cycle` は既存の Path または ClosedPath を閉じる。`Point -- cycle` と `Point .. cycle` は拒否する。`ClosedPath -- Point` は開路の `Path` になる。パスどうしの接続も開路の `Path` になる。閉路を二つ繋いでも一つの閉路にはしない。`Point -- Path` は未定義とする。

方向指定、テンション、制御点は接続の修飾であり、結果型は変えない。

```text
{ Vector }
{ curl Scalar }
{ Scalar, Scalar }
dir Angle -> Vector
.. tension Scalar ..
.. tension Scalar and Scalar ..
.. controls Point ..
.. controls Point and Point ..
```

`{ Point }` は拒否する。方向は Vector である。`tension` / `controls` を `--` に付けることは拒否する。`...`、`---`、`atleast` は後続とする。

`ClosedPath` は `Path` の部分型である。`Path` を要求する代入、方程式、`expr path` 引数、`draw` / `drawarrow` では `ClosedPath` を使える。逆に開路の `Path` を `ClosedPath` が必要な場所へは置けない。宣言型は広げない。`path shape; shape := fullcircle;` の `shape` は `Path` のままなので `fill` できない。

```text
reverse Path       -> Path
reverse ClosedPath -> ClosedPath
arclength Path       -> Length
arclength ClosedPath -> Length
point Scalar of Path       -> Point
point Scalar of ClosedPath -> Point
direction Scalar of Path       -> Vector
direction Scalar of ClosedPath -> Vector
subpath (Scalar, Scalar) of Path       -> Path
subpath (Scalar, Scalar) of ClosedPath -> Path
```

`reverse` はパスの向きを反転し、開閉の性質を保存する。`arclength` はパスに沿った長さを返すため `Length` とする。

`point` と `direction` の位置パラメーター、および `subpath` の区間端は無次元 `Scalar` に限る。負値、パス区間数を越える値、区間端の大小は静的に検査せず、MPLIB の値意味に任せる。`ClosedPath` から切り出しても `subpath` の結果は常に開閉を保証しない `Path` とする。

`of` の右辺は単一の `path_operand` である。したがって `direction 0 of p shifted v` の `shifted` は取得後の Vector に作用する。変形済み Path を参照する場合は `direction 0 of (p shifted v)` と括弧で囲む。三構文は型消去で変更しない。

### 6.5 描画

```text
draw : Path → Statement
draw : ClosedPath → Statement
draw : Picture → Statement
```

型付き `draw` は、省略可能な `withpen Pen`（Path / ClosedPath のみ）、`withcolor Color` または `withcolor CmykColor`、`withtransparency (Scalar, Scalar)` または `withtransparency ("normal", Scalar)`、`withopacity Scalar` または `withopacity (Scalar, Scalar)`、`dashed evenly` / `withdots` / `dashpattern(on/off ...)` を各一つまで取れる。破線模様の後には `scaled Scalar` を0回以上付けられ、結果は再び DashPattern になる。Length 倍は拒否する。`fill` も `withpen Pen` を取れる。Picture への `withpen` は拒否する。`withtransparency` と `withopacity` は併用しない。互換する修飾は順不同で重ねられる。

`drawarrow` も Path / ClosedPath に対して同じ `withpen` と `dashed` / `withopacity` を取れる。`fill withpen` は、基準処理系で pen が塗りに効くかを確認してから属するか決める。手元の図に出たかは、属するかの判定に使わない。詳細は [型検査範囲拡張計画](./型検査範囲拡張計画.md) を正本とする。

### 6.6 Pen と拡大

```text
pencircle : Pen
scaled    : Pen × Scalar → Pen
withpen   : DrawStatement × Pen → Statement
```

0.11 では `scaled` を Pen、Path、Transform、Picture に定義する。Pen、Path、Picture は Scalar / Length の両方を取れるが、Transform は無次元 Scalar だけを取る。

```text
scaled : Path × Scalar → Path
scaled : Path × Length → Path
scaled : ClosedPath × Scalar → ClosedPath
scaled : ClosedPath × Length → ClosedPath
scaled : Pen × Length → Pen
scaled : Picture × Scalar → Picture
scaled : Picture × Length → Picture
```

`xscaled` と `yscaled` は Pen、Path、ClosedPath、Picture について Scalar / Length を受け、同じ型を返す。Transform については無次元 Scalar だけを受ける。`slanted` はこれらの型に無次元 Scalar だけを受ける。いずれも ClosedPath の閉路性を保存する。

### 6.7 組み込み Path と出力文

```text
fullcircle : ClosedPath
unitsquare : ClosedPath
fill       : ClosedPath → Statement
drawarrow  : Path → Statement
drawarrow  : ClosedPath → Statement
```

`fill` は閉路だけを受理する。`fullcircle` / `unitsquare` / `Path -- cycle` / `boundingbox` は `ClosedPath` である。`fill` と `drawarrow` は省略可能な `withcolor`、`withtransparency`、`withopacity`、`dashed` を各一つ取れる。`fill` と Path / ClosedPath 向け `draw` / `drawarrow` は `withpen` も取れる。Picture への `withpen` 拒否とは理由が違う。

### 6.8 Transform

```text
identity    : Transform
scaled      : Transform × Scalar → Transform
shifted     : Transform × Vector → Transform
shifted     : Point × Vector → Point
shifted     : Path × Vector → Path
shifted     : ClosedPath × Vector → ClosedPath
shifted     : Picture × Vector → Picture
transformed : Point × Transform → Point
transformed : Path × Transform → Path
transformed : ClosedPath × Transform → ClosedPath
transformed : Pen × Transform → Pen
transformed : Picture × Transform → Picture
xscaled     : Transform × Scalar → Transform
yscaled     : Transform × Scalar → Transform
slanted     : Transform × Scalar → Transform
```

後置変換演算子は左結合とする。たとえば `identity scaled 2 shifted vector(5,10)` は、拡大した Transform をその後に平行移動する。

`Vector transformed Transform` は 0.11 でも拒否する。平行移動を含むアフィン変換を MetaPost の pair 演算で Vector へ適用すると、方向量に位置オフセットが加わるためである。将来 `LinearTransform` を分離する場合に再検討する。

### 6.9 Length / Angle と次元演算

```text
Length + Length -> Length      Angle + Angle -> Angle
Length - Length -> Length      Angle - Angle -> Angle
Scalar * Length -> Length      Length * Scalar -> Length
Scalar * Angle  -> Angle       Angle  * Scalar -> Angle
Length / Scalar -> Length      Length / Length -> Scalar
Angle  / Scalar -> Angle       Angle  / Angle  -> Scalar
```

`Scalar * Scalar -> Scalar` と `Scalar / Scalar -> Scalar` も定義する。`Length * Length` など結果次元が未登録の演算は拒否する。詳細は [Length / Angle 単位・次元設計](./単位次元設計.md) に固定する。

```text
Point     rotated Angle -> Point
Vector    rotated Angle -> Vector
Path      rotated Angle -> Path
ClosedPath rotated Angle -> ClosedPath
Pen       rotated Angle -> Pen
Transform rotated Angle -> Transform
Picture   rotated Angle -> Picture
```

`rotated Scalar` は拒否する。回転は平行移動を含まないため、Vectorにも安全に適用できる。

```text
unitvector Vector -> Vector
angle Vector      -> Angle
```

`unitvector` は方向量だけを受け、Point を拒否する。MetaPost の `angle` は pair を受けるが、型付き表層では方向を測る演算として Vector だけを受ける。型名 `angle` と同じ綴りなので、宣言文頭では型名、式位置では単項演算子として文脈的に解釈する。

### 6.10 Picture

```text
nullpicture : Picture
image( TypedStatement* ) -> Picture
boundingbox : Picture → ClosedPath
bbox        : Picture → ClosedPath
boundingbox : Path → ClosedPath
bbox        : Path → ClosedPath
```

`image(...)` の本文は、外側ブロックと同じ型付き文（宣言、代入、`def`、draw / fill / drawarrow、文形式`if` / `for`、`untyped`）を受理する。本文の宣言は外側の型環境へ登録する。これは MetaPost の `image(text)` が名前空間を切らないことに合わせた最小判断である。

`boundingbox` / `bbox` は前置演算子として primary を取る。0.11 では Picture だけを許可し、Path への適用は後続スライスへ送る。

### 6.11 Color

```text
color(Scalar, Scalar, Scalar) -> Color
cmykcolor(Scalar, Scalar, Scalar, Scalar) -> CmykColor
red, green, blue, white, black : Color
darkred, darkgreen : Color
withcolor : DrawStatement × Color → Statement
withcolor : DrawStatement × CmykColor → Statement
withtransparency : DrawStatement × Scalar × Scalar → Statement
withtransparency : DrawStatement × MixMode × Scalar → Statement
Color + Color -> Color
Color - Color -> Color
Scalar * Color -> Color
Color * Scalar -> Color
CmykColor + CmykColor -> CmykColor
CmykColor - CmykColor -> CmykColor
Scalar * CmykColor -> CmykColor
CmykColor * Scalar -> CmykColor
```

`color(r,g,b)` は型消去で `(r,g,b)` になり、`cmykcolor(c,m,y,k)` は `(c,m,y,k)` になる。`Color` と `CmykColor` は別型であり、暗黙変換しない。組み込み色名は RGB の `Color` のまま MetaFun へ渡す。

色演算は MetaPost と同様に成分ごとの加減、無次元スカラー倍、および同色モデル内の除算である。`Scalar[Color, Color]` と `Scalar[CmykColor, CmykColor]` による補間も受理する。RGB と CMYK の混在、`Color * Color`、`Length * Color` は拒否する。

`withtransparency(a, t)` は消去せず渡す。`a` は PDF の混合モードで、無次元 Scalar（`1` が normal）または次の文字列リテラルである。`t` は不透明度の Scalar である。Length は拒否する。混合モードの文字列は既知の名前のリテラルに限り、未知の名前と String 変数は拒否する。

```text
"normal" "multiply" "screen" "overlay"
"softlight" "hardlight" "colordodge" "colorburn"
"darken" "lighten" "difference" "exclusion"
"hue" "saturation" "color" "luminosity"
```

### 6.12 String とラベル

```text
"..." : String
String & String -> String
decimal Scalar -> String
textext(String) -> Picture
thelabel(String, Point) -> Picture
label(String, Point) -> Statement
thelabel.<position>(String, Point) -> Picture
label.<position>(String, Point) -> Statement
```

`<position>` は `top` / `bot` / `lft` / `rt` / `ulft` / `urt` / `llft` / `lrt` のいずれかである。これらは一般の suffix 引数を解析するのではなく、限定された組み込み名として扱う。

`string` と `文字列型` は同じ String 型である。文字列リテラルと `&`、`decimal`、上のラベルマクロは型消去せず MetaFun へ渡す。`decimal` は無次元 Scalar のみを受け取り、Length / Angle の内部数値を意図せず文字列化することを防ぐ。

String は `:=` で代入する。MetaPost の数値方程式に入れないため、String を含む `=` は型エラーにする。`textext` と `thelabel` は Picture を返す式だが、`label` は `normaldraw thelabel` へ展開される描画文であり、式位置では使えない。

```metapost
scalar accidental;
string name;
picture glyph;
accidental := 2;
name := "$\sharp^{" & decimal accidental & "}$";
glyph := textext(name);
label(name, point(20, 30));
```

### 6.13 外部マクロの型シグネチャ

```text
extern def name(expr T1 x1, T2 x2, ...) : R;
extern def name() : R;
extern def name : R;
name(T1, T2, ...) -> R

extern def name(expr T1 x1, T2 x2, ...);
extern def name();
extern def name;
name(T1, T2, ...) -> Statement
```

`extern def` は、既存 MetaFun マクロや `untyped` 内で定義したマクロの本体を解析せず、呼出しシグネチャだけを型環境へ登録する。戻り型がある宣言は式マクロ、戻り型がない宣言は文マクロである。宣言より後の呼出しについて、引数個数、引数型、戻り値の利用位置を通常の型付き `def` と同じ規則で検査する。

```metapost
untyped {
  vardef spring(expr a, b, w, h, n) =
    % 型付き表層が扱わない for / if / suffix を含む実装
  enddef;
}

extern def spring(
  expr point a, point b, length w, scalar h, scalar n
) : path;

draw spring(point(0, 0), point(20, 30), 3mm, 2, 8);
```

外部宣言は実装を検査したという意味ではない。次は利用者が保証する。

- 消去後の MetaFun 実行時に、宣言した名前の実体が存在する。
- 実体が宣言と同じ個数・種類の引数を受け取る。
- 式マクロの実体が宣言した戻り型に対応する MetaPost 値を返す。
- 文マクロの実体を式として使わない。

宣言と実体が食い違っても Lua 前処理は検出できない。実体が存在しない場合や MetaPost 基本型が食い違う場合は、型検査成功後に MPLIB の通常エラーとなる。`Point` / `Vector` や `Scalar` / `Length` / `Angle` は消去後には同じ MetaPost 基本型になるため、意味型の虚偽は実行時にも検出できないことがある。

`extern` は文頭で直後に `def` が続く場合だけ文脈的なキーワードとして扱う。それ以外では既存入力との互換性のため識別子に使える。同名の変数、型付きマクロ、外部マクロ、演算子、組み込み関数との衝突は拒否する。仮引数は型付き `def` と同じく `expr` だけを扱う。

型消去では外部宣言全体を改行以外の空白に置換する。実体は通常の MetaFun、先行する `untyped`、または読み込み済みの MetaFun モジュールから提供される。

### 6.14 型を明示する未検査式

```text
unchecked T { raw_metafun_expression } : T
```

`unchecked` は、型付き表層が解析できない一つの MetaFun 式へ利用者が結果型を明示する信頼境界である。内部は型検査しないが、式全体には指定した型が付き、外側の代入、演算、マクロ呼出し、`draw` / `fill` などは通常どおり型検査を再開する。

```metapost
extern def spring(
  expr point a, point b, length w, scalar h, scalar n
) : path;

point A, B;
path route;
A := point(0, 0);
B := point(20, 30);
route := unchecked path {
  spring(A, B, .75cm, 2, 10) softened 0.2
};
draw route;
```

指定型は検査結果ではなく利用者の表明である。例えば `unchecked closedpath { open_path }` と書けば型付き層は `fill` を受理するが、実体が開路なら保証は破られる。MetaPost 基本型が食い違えば MPLIB がエラーにする場合がある一方、`Point` / `Vector` や `Path` / `ClosedPath` のように消去後の基本型が同じなら実行時にも検出されない場合がある。

内部から外側で宣言済みの名前を参照できる。内部の宣言や名前は型環境へ追加しない。本文全体は一つの MetaPost 式でなければならないが、式として有効なら `begingroup ... endgroup` の内部に局所宣言や文を含められる。空の本文と閉じていない波括弧は Lua 側で拒否し、それ以外の生式の構文誤りは型検査後の MPLIB エラーとなる。

`unchecked` は、直後に型名が続く式位置だけで文脈的なキーワードになる。それ以外では識別子に使える。生走査は入れ子の波括弧、文字列、コメントを区別する。

型消去では `unchecked` と型名を改行以外の空白へ置換し、外側の `{ ... }` を `( ... )` へ変える。丸括弧により、生式が周囲の演算子や変形に対して一つの式であることを保つ。

### 6.15 型注釈付き `def`

```text
def name(expr T1 x1, T2 x2, ...) : R = expression enddef;
def name() : R = expression enddef;
def name : R = expression enddef;
name(T1, T2, ...) -> R
name() -> R

def name(expr T1 x1, T2 x2, ...) = statement* enddef;
def name() = statement* enddef;
def name = statement* enddef;
name(T1, T2, ...) -> Statement
name() -> Statement
```

引数は 0 個以上の `expr` で、ある場合はそれぞれに型注釈が必須である。空の `()` と括弧なしの定義はどちらも 0 引数である。式を返す `def` は戻り型注釈が必須で、本体は 1 つの型付き式であり、その型は戻り型へ代入可能でなければならない。文列本体の `def` は戻り型を書かず、呼出しは文 `name(args);` または 0 引数なら `name;` とする。式の位置で文マクロを使うこと、文の位置で式マクロだけを呼んで終わることは拒否する。

検査はマクロ展開前に行う。

- 定義時: 注釈を仮引数の型として本体を検査する。文列本体で宣言した名前は、`enddef` の後の型環境へ出さない。`def mark(expr path shape) = fill shape; enddef;` は、仮引数が開路になり得るため静的に拒否する。
- 呼出し時: 実引数の個数は一致し、各実引数は対応する仮引数型へ代入可能でなければならない。

これは展開結果を検査する方式ではない。本文が定義時点の型環境にない名前へ依存するマクロは、展開後なら通る場合でも拒否する。

`suffix`、`text`、`primary` / `secondary` / `tertiary` 引数は定義せず、`untyped` へ送る。分類は次の通り。

| 構文 | 意味 | 0.23 の扱い |
|---|---|---|
| `expr` | 評価済みの値 | 型注釈付きで検査する |
| 文列本体の `def` | 副作用のあるマクロ | 展開前に本文を検査する |
| `vardef` | 値を返すマクロ | 展開前に本文と戻り式を検査する |
| `primarydef` / `secondarydef` / `tertiarydef` | 中置演算子 | 展開前に両辺と本体を検査する |
| `suffix` | 名前の断片であり値ではない | 未対応 |
| `text` | 未評価のトークン列 | 未対応 |
| `primary` / `secondary` / `tertiary` 引数 | 演算子優先度つきの引数 | 未対応 |

関数呼出しは、引数があるとき `name(args)` 形式とする。0 引数の式マクロと `vardef` は `name` または `name()`、0 引数の文マクロは `name;` または `name();` で呼ぶ。引数がある関数を括弧なしで書くことは拒否する。式マクロと `vardef` は primary、文マクロは文としてだけ呼ぶ。

### 6.16 型注釈付き `vardef`

```text
vardef name(expr T1 x1, T2 x2, ...) : R = statement* expression enddef;
vardef name() : R = statement* expression enddef;
vardef name : R = statement* expression enddef;
name(T1, T2, ...) -> R
name() -> R
```

`vardef` は戻り型が必須である。本体は文のあと、`enddef` 直前の式が戻り値である。局所宣言は `enddef` の後へ出さない。`vardef` を文としてだけ呼ぶことは、式マクロと同様に `:=` / `=` を要求して拒否する。

### 6.17 方程式と未知量

```text
= : T × T → Statement
```

`:=` は識別子への再代入、`=` は MetaPost の方程式である。0.16 では右辺が左辺へ代入可能であることだけを検査し、値を解かない。`ClosedPath` を `Path` と方程式で結ぶことはできる。逆はできない。

未知量は、宣言済みでまだ値が決まっていない識別子である。型付き層は「未初期化」を状態として持たない。`whatever` や線形従属性の判定は MetaPost 実行時へ送る。

型は宣言から決まり、方程式から推論しない。そのため 0.11 では型制約の循環は発生しない。値が循環・未決定・過剰決定なのは型エラーではなく、型消去後の MetaPost ソルバーの問題として扱う。

将来、方程式から型を推論する場合は、循環を検出した最初の識別子で type error を出し、MPLIB には渡さない。未決定の型は「型が決まらない」と報告し、`Any` には落とさない。

### 6.18 演算子定義

```text
primarydef   T1 x op T2 y : R = expression enddef;
secondarydef T1 x op T2 y : R = expression enddef;
tertiarydef  T1 x op T2 y : R = expression enddef;
T1 op T2 -> R
```

`op` は識別子である。`++` や `--` などの記号演算子は定義しない。戻り型は必須で、本体は 1 つの型付き式である。`expr` キーワードと括弧は書かない。

優先順位は MetaPost に合わせる。`primarydef` は `scaled` より低く `*` より高い。`secondarydef` は `*` / `/` と同じ段で左結合。`tertiarydef` は `+` / `-` と同じ段で左結合。同じ名前を別段に置くことは拒否する。同じ段での型オーバーロードは許可する。

呼出しは中置だけである。`avg` を値として書いたり `avg(a, b)` と関数呼出ししたりすることは拒否する。

型消去は両辺の型と戻り型を除き、`primarydef a avg b = ... enddef;` にする。

### 6.19 Boolean、比較、論理演算

```text
true  : Boolean
false : Boolean
not Boolean -> Boolean
Boolean and Boolean -> Boolean
Boolean or Boolean -> Boolean

Scalar op Scalar -> Boolean
Length op Length -> Boolean
Angle op Angle -> Boolean
  where op = < | <= | > | >= | = | <>

Boolean = Boolean -> Boolean
Boolean <> Boolean -> Boolean
```

順序比較と数値系の等値比較は同じ意味型の間だけに定義する。`Length < Scalar`のような異次元比較、PointやStringなど未登録型の比較は拒否する。比較結果はBooleanであり、比較演算子は連鎖させない。

MPLIBの優先順位では比較が`and` / `or`より弱いため、二つの比較は`(a < b) and (c < d)`のように括弧で囲む。`a < b and c < d`はnumeric同士の`and`として解釈されるため拒否する。

文レベルの`a = b;`は従来どおり方程式である。式マクロ本体、括弧内、マクロ引数の`a = b`はBoolean比較になる。代入右辺ではMPLIB自身の曖昧性を避け、`flag := (a = b);`のように等値比較を括弧で囲む。未決定numericの比較はMPLIBが実行時に診断し、型付き層は決定状態を追跡しない。

### 6.20 文形式の型付き`if`

`if`と各`elseif`の条件はBooleanでなければならない。`else`は省略でき、空の分岐と入れ子を許可する。表層構文の終端は`fi;`に統一する。

```metapost
if visible:
  draw route withcolor darkred;
elseif arclength route > 10cm:
  draw route withcolor darkgreen;
else:
  draw route;
fi;
```

条件の値にかかわらず、実行時に選ばれない分岐も含めて全分岐を静的に検査する。各分岐は`if`直前の型環境の独立した複製から始まる。外側の変数への代入・方程式は許可するが、分岐内の宣言はその分岐と内側の入れ子にだけ見え、他の分岐や`fi`後へは出ない。分岐後の値の決定状態はマージしない。

0.30では分岐内の`def`、`vardef`、中置演算子定義、`extern def`を拒否する。通常の型宣言、代入、方程式、描画、文マクロ呼出し、`image`、`untyped`、入れ子の`if`は許可する。

### 6.21 式形式の型付き`if`

文脈が式のときは、同じ予約語で値を返す`if`を書く。終端は`fi`であり、直後のセミコロンは代入や描画のものとする。各分岐は式一つに限り、値を返すため`else`を必須とする。

```metapost
ink := if highlighted: darkred else: darkgreen fi;
chosen := if arclength route > 10cm: route else: fullcircle fi;
```

条件と全分岐を実行経路に関係なく検査する。全分岐が同じ型ならその型を結果とする。PathとClosedPathだけはPathへ合流する。ScalarとLengthなどそれ以外の組合せは拒否する。

`vardef`本体では、対応する`fi`の直後が`;`なら文形式、`enddef`や式の継続なら式形式とする。符号だけを挿入するトークン断片は 6.24 で扱う。分岐へ文を置く形は対象外である。

### 6.22 文形式の型付き`for`

0.32の`for`は文位置のScalar範囲だけを扱う。終端は`endfor;`に統一する。`upto`、`downto`、`step`、`until`は`for`見出しの位置だけで文脈的なキーワードとし、それ以外では識別子として残す。`for`と`endfor`は予約語である。

```metapost
scalar n;
n := 5;
for i = 1 upto n:
  draw origin -- point(i, 0);
endfor;
for i = n downto 1:
  draw origin -- point(i, 0);
endfor;
for i = 1 step 2 until n:
  draw origin -- point(i, 0);
endfor;
```

初期値、終値、`step`の増分はScalarでなければならない。LengthやAngleの範囲は拒否する。始値が終値を越える場合や増分0は型エラーにしない。値域と停止条件はMPLIBに任せる。空の本体、入れ子の`for`、本体の文形式`if`と式形式`if`を許可する。

ループ本体は`for`直前の外側型環境の複製に、ループ変数をScalarとして足した環境で検査する。ループ変数は本体と内側の入れ子だけで使え、`endfor`後からは見えない。外側の同名は本体で隠れ、終了後に復元する。本体でのループ変数の再宣言は拒否する。本体内だけの宣言は`endfor`後へ出さない。ループが0回でも本体は検査する。ループ後の値のマージやdefinite assignmentは追跡しない。

0.32では本体内の`def`、`vardef`、中置演算子定義、`extern def`を拒否する。通常の型宣言、代入、方程式、描画、文マクロ呼出し、`image`、`untyped`、入れ子の`if` / `for`は許可する。値リスト、`forsuffixes`、`forever`、`exitif`は対象外である。パス接続を挿入する式形式は 6.23 で扱う。

### 6.23 式形式の型付き`for`

文脈が式のときは、同じ予約語でパス接続の断片を挿入する`for`を書く。終端は`endfor`であり、直後のセミコロンは囲んでいる代入・描画・方程式のものである。文形式の`endfor;`と混ぜない。`for_expression`は`primary`である。

```metapost
scalar n;
path marks;
path curve;
closedpath ring;
n := 5;
marks := for i = 1 upto n:
  point(i, 0)--
endfor point(0, 0);
ring := for i = 1 upto n:
  point(i, 0)--
endfor cycle;
curve := for i = 1 upto n:
  (i, 0){dir 90deg} .. tension 1 ..
endfor (0, 0);
```

コロンのあとは式一つと、`--`または`..`一つに限る。断片の式はPointまたはPathでなければならない。接続の左右には0.18と同じ方向指定を置ける。`tension`と`controls`は`..`にだけ付ける。末尾はPoint、Path、または`cycle`である。末尾の点の直前にも方向指定を置ける。末尾がPointまたはPathなら結果はPath、`cycle`ならClosedPathとする。空反復でも断片と末尾を検査し、同じ結果型を与える。空反復の`cycle`末尾は型付き層ではClosedPathとし、実行時の成否はMPLIBに任せる。

末尾は`additive`まで読む。`endfor point(0, 0) -- point(4, 0)`の後続`--`は外側のパス接続である。`endfor point(0, 0) scaled 2`の`scaled`は末尾だけに掛かる。全体を変形するには括弧で囲む。

ループ変数は断片限りのScalarであり、末尾からは見えない。断片の方向指定、`tension`、`controls`からも参照できる。`vardef`本体では、対応する`endfor`の直後が`;`なら文形式、式の継続なら式形式とする。入れ子の`endfor`を数えてから決める。

一般のトークン展開は対象外である。生の`(i, 0)`は 6.25 で扱う。

### 6.24 符号を挿入するトークン断片の`if`

式位置の`if`で、最初の分岐が空または`-`だけのときは、値を返す式形式ではなく符号断片とする。終端は`fi`であり、直後に符号を付ける対象の式を置く。`else`は省略でき、省略時の偽分岐は空（符号なし）である。

```metapost
scalar n, offset;
n := 3;
offset := if odd(n): - fi 1;
draw (0, 0) -- (if odd(n): - fi n, 0);
```

条件はBooleanでなければならない。`fi`の直後のオペランドは`transformation`まで読む。`if cond: - fi w scaled 2`は`-(w scaled 2)`である。結果型はオペランドの型である。いずれかの分岐が`-`なら、その型へ単項マイナスが定義されていなければならない。Point、Path、Boolean、Stringなどへ符号を付けることは拒否する。

`elseif`、`+`、数値や演算子を分岐へ置く一般のトークン展開は対象外である。`if true: - else: 1 fi x`のように符号断片と値形式を混ぜることも拒否する。`if true: - fi -1`は挿入された`-`と後続の`-`が`--`になるため拒否する。

`odd`は無次元Scalarを取りBooleanを返す前置演算である。`odd(n)`と`odd n`を受理し、LengthやAngleは拒否する。

ばね図の`(if odd(i):-fi w/2, i)`は混在座標を含むため対象外である。同じ形を`(if odd(i): - fi i, 0)`のように無次元座標で書く場合は型付きにできる。

### 6.25 生の pair リテラル

括弧内にコンマがあるときは Point の座標リテラルとする。コンマが無ければグループ化である。

```metapost
point A, B;
path marks;
A := (0, 0);
B := (10mm, 5mm);
marks := for i = 1 upto 3: (i, 0)-- endfor (0, 0);
```

両座標が Scalar、または両座標が Length のとき Point になる。結果は常に Point であり、Vector へは推論しない。混在座標と三項以上は拒否する。RGB / CMYK は`color(...)` / `cmykcolor(...)`、パス区間は`subpath (a, b) of ...`のままである。型消去では括弧とコンマを変更しない。

## 7. 型消去

型消去後の文字列は verbatim catcode で ConTeXt の `\startMPcode` 実行経路へ渡す。TeX 本文の catcode で再トークン化しない。これにより MetaPost の `endgroup` と、`%`、`$`、バックスラッシュを TeX 側が先に解釈することを防ぐ。MPLIB の実行器と ConTeXt の図配置経路は変更しない。

型検査成功後、次の対応で通常の MetaFun へ変換する。

| 型付き表層 | MetaFun 出力 |
|---|---|
| `scalar` 宣言 | `numeric` 宣言 |
| `point` 宣言 | `pair` 宣言 |
| `vector` 宣言 | `pair` 宣言 |
| `path` 宣言 | `path` 宣言 |
| `closedpath` 宣言 | `path` 宣言 |
| `pen` 宣言 | `pen` 宣言 |
| `transform` 宣言 | `transform` 宣言 |
| `length` 宣言 | `numeric` 宣言 |
| `angle` 宣言 | `numeric` 宣言 |
| `picture` 宣言 | `picture` 宣言 |
| `color` 宣言 | `color` 宣言 |
| `cmykcolor` 宣言 | `cmykcolor` 宣言 |
| `string` / `文字列型` 宣言 | `string` 宣言 |
| `boolean` / `真偽型` 宣言 | `boolean` 宣言 |
| `30deg` | `30` |
| `point(x,y)` | `(x,y)` |
| `vector(x,y)` | `(x,y)` |
| `color(r,g,b)` | `(r,g,b)` |
| `cmykcolor(c,m,y,k)` | `(c,m,y,k)` |
| `def f(expr point a) : path = ... enddef;` | `def f(expr a) = ... enddef;` |
| `vardef f(expr point a) : point = ... enddef;` | `vardef f(expr a) = ... enddef;` |
| `primarydef scalar a avg scalar b : scalar = ...` | `primarydef a avg b = ...` |
| `extern def f(expr point a) : path;` | 改行以外を空白へ置換 |
| `unchecked path { raw_expression }` | `( raw_expression )`。キーワードと型名は空白化 |
| `A = point(x,y)` | `A = (x,y)` |
| `untyped { body }` | `body` |

演算子、代入、方程式と比較の `=`、数値、Booleanリテラル、Lengthリテラル、文字列リテラル、識別子、括弧、`draw`、`fill`、`drawarrow`、`label`、`pencircle`、`nullpicture`、`fullcircle`、`unitsquare`、`identity`、`image`、`textext`、`thelabel`、`decimal`、`odd`、`boundingbox`、`bbox`、`scaled`、`shifted`、`transformed`、`rotated`、`withpen`、`withcolor`、`withtransparency`、`dir`、`curl`、`tension`、`controls`、`not`、`and`、`or`、比較演算子、`if`、`elseif`、`else`、`fi`、`for`、`upto`、`downto`、`step`、`until`、`endfor`、方向指定の `{ }`、組み込み色名、`def`、`vardef`、`primarydef`、`secondarydef`、`tertiarydef`、`expr`、`enddef`、関数呼出しはそのまま出力する。

### 7.1 位置の保持

- 型消去前後で改行数を変えない。
- 削除する `untyped` と外側括弧は、改行以外を空白に置き換える。
- 初期エラー形式は行・列を元入力に対して計算する。
- 出力の文字列長は保証しないが、行対応は保証する。

## 8. `untyped` 境界

0.23 で検査しない MetaFun は必ず `untyped { ... }` に入れる。未知構文の自動的なパススルーは行わない。

この選択により、型付きのつもりで書いた文がパーサー未対応という理由で黙って未検査になることを防ぐ。

`untyped` 内から型付き領域で宣言した変数を利用できる。逆に、`untyped` 内だけで宣言した名前を後続の型付き式から参照することはできない。

`\startMPcode` は型付き層を通らない。既存の MetaFun 文書はモジュールを読まなければ変化しない。0.11 では公式マニュアルのばね図（`vardef`、`for`、`z` suffix、`drawoptions`、`pickup`）を未改変の `\startMPcode` と、型付き点＋`untyped` の併用の両方で実行できることを確認する。

## 9. エラー

エラーは少なくとも次を含む。

```text
source.tex:27:10: type error: Point + Point is undefined
    C := A + B;
         ^^^^^
available:
    Point + Vector -> Point
    Vector + Point -> Point
    Vector + Vector -> Vector
    Scalar + Scalar -> Scalar
```

- 入力ファイル名。
- 型付きブロック開始行を加算した元ソース行番号。
- 1 始まりの列番号。
- エラー種別。
- 問題の型またはトークン。
- 可能な場合は対象行とキャレット。
- 演算子不適合では利用可能なシグネチャ。

最初のエラーで型検査を中断し、MPLIB には何も渡さない。

## 10. 受理する例

```metapost
point A, B;
vector v, w;
scalar x;
path route;
closedpath shape;
closedpath outline;
path curve;
pen stroke;
transform placement;

A := point(0, 0);
B := point(10, 20);
v := B - A;
w := vector(2, 3) + v;
A := A + w;
B := v + B;
B := B - w;
x := 1 + 2 - 3;
route := A -- B -- point(20, 30);
outline := A -- B -- cycle;
curve := A{dir 30deg} .. B .. point(1.5, 2) .. cycle;
shape := fullcircle scaled 20;
stroke := pencircle scaled 2;
placement := identity scaled 2 shifted vector(5, 10);
route := route transformed placement;
draw route withpen stroke withtransparency("normal", 0.5);
fill outline;
draw curve;
fill shape withtransparency(1, 0.4);
drawarrow route;

untyped {
  draw A -- B;
}
```

## 11. 拒否する例

### Point どうしの加算

```metapost
point A, B, C;
C := A + B;
```

### 代入型の不一致

```metapost
point A;
vector v;
A := v;
```

### 未宣言名

```metapost
point A;
A := missing + vector(1, 2);
```

### Point の符号反転

```metapost
point A, B;
B := -A;
```

### `draw` の型不適合

```metapost
point A;
A := point(0, 0);
draw A;
```

`draw` は `Path` を要求するため、`Point` である `A` は型エラーとする。

### マクロ引数の型不適合

```metapost
def connect(expr point a, point b) : path =
  a -- b
enddef;
path route;
vector v;
route := connect(v, v);
```

### 方程式の型不適合

```metapost
point A;
vector v;
A = v;
```

### 点だけの cycle

```metapost
point A;
path route;
route := A -- cycle;
```

`cycle` は Path の接続右辺にだけ置く。

### 点を方向に使う

```metapost
point A, B;
path route;
A := point(0, 0);
B := point(1, 0);
route := A{A} -- B;
```

方向指定は Vector、`curl Scalar`、または二つの Scalar である。

### 文マクロを値として使う

```metapost
def mark(expr closedpath shape) =
  fill shape;
enddef;
path route;
route := mark(fullcircle);
```

### 開路への fill

```metapost
path route;
route := point(0, 0) -- point(1, 1);
fill route;
```

`fill` は `ClosedPath` を要求する。`path` へ代入した閉路も、宣言型は `Path` のままなので `fill` できない。

### 開路を閉路へ代入

```metapost
path route;
closedpath ring;
route := point(0, 0) -- point(1, 1);
ring := route;
```

### Length の透明度

```metapost
closedpath shape;
shape := fullcircle;
fill shape withtransparency(1pt, 0.5);
```

混合モードは無次元の Scalar、または登録済みのモード名である。不透明度は無次元の Scalar である。

### 未知の混合モード名

```metapost
path route;
route := point(0, 0) -- point(1, 1);
draw route withtransparency("glow", 0.5);
```

### Color と CmykColor の混在

```metapost
color ink;
cmykcolor plate;
plate := cmykcolor(0.1, 0.4, 0.7, 0);
ink := plate;
```

### RGB と CMYK の加算

```metapost
color ink;
cmykcolor plate;
ink := color(1, 0, 0);
plate := cmykcolor(0, 1, 0, 0);
ink := ink + plate;
```

RGB と CMYK は加算でも混ぜない。

### 演算子の型不適合

```metapost
primarydef scalar a avg scalar b : scalar =
  (a + b) / 2
enddef;
point A;
A := point(0, 0) avg 1;
```

### 非Scalarの`for`範囲

```metapost
length width;
width := 1cm;
for i = 1cm upto width:
  draw origin -- point(i, 0);
endfor;
```

範囲の初期値、終値、増分は無次元の Scalar である。Length のまま走査しない。

### 非パスの式形式`for`断片

```metapost
path marks;
marks := for i = 1 upto 3: i-- endfor point(0, 0);
```

パスへつなぐ断片は Point または Path である。Scalar を`--`でつなぐ形は拒否する。

### 直線接続へ tension を付ける

```metapost
path marks;
marks := for i = 1 upto 3: (i, 0) -- tension 1 .. endfor (0, 0);
```

`tension` と `controls` は `..` にだけ付ける。

### 点へ符号断片を付ける

```metapost
point A;
A := point(0, 0);
A := if true: - fi A;
```

符号断片の後続が Point のとき、単項マイナスは定義されていない。

### 混在座標の生 pair

```metapost
point A;
A := (1cm, 0);
```

両座標の次元を揃える。長さなら`(1cm, 0mm)`、無次元なら`(1, 0)`である。

### 矢印の withpen に経路を渡す

```metapost
path route;
route := (0, 0) -- (1, 0);
drawarrow route withpen route;
```

`withpen` は Pen を要求する。経路を筆にするには `pencircle scaled ...` を使う。

## 12. 1.0.0 の対象外

### 12.1 1.0.0 で意図的に扱わない構文・演算

- text / primary / secondary / tertiary 引数、suffix 引数付きマクロ
- 三次元以上の配列
- `Color * Color`、色モデル混在

### 12.2 型付き表層の範囲外

次は、完全互換を目標にしない判断として範囲外である。必要なコードは `untyped`、`unchecked`、または通常の `\startMPcode` を使う。

- `whatever`、未知量の決定状態の追跡、ソルバーとの統合。
- 記号の演算子定義（`++`、`**` など）。
- 無注釈マクロ。
- `(r, g, b)` / `(c, m, y, k)`の生の色リテラル。
- `...`、`---`、`atleast`、`Point -- Path`。
- `rad`、複合次元、面積型、単位の自動換算表示。
- `image` の suffix 付き位置合わせ。
- `textext.lft` など、上記の `label` / `thelabel` 8方向以外の suffix 付きマクロ。
- Point / Vector / Stringなど未登録型の比較、比較連鎖、内積。
- 符号以外のトークン断片、分岐後・ループ後のdefinite assignment解析、条件による型の絞り込み。
- 値リスト以外の MetaPost ループ変数変換、Length / Angle を添字にする範囲。
- 型推論による無注釈宣言。
- ブロックを跨いだ型環境の共有。
- `draw Picture withpen Pen`（MetaPost の picture 分岐が Path 用の pen を適用しない）。

## 13. 将来の互換性規則

0.1 の入力は、将来バージョンでも次を保つ。

- 現在受理する型付き式の意味を変えない。
- `Point + Point` は暗黙に許可しない。
- `untyped` を明示的な非検査境界として維持する。
- より強い型を追加する場合も、`Point` / `Vector` の意味を維持する。
