# 型エラー実例集

型付き MetaFun 0.44 が実行前に見つける、代表的な誤りと直し方です。各リンクは単独で実行できる ConTeXt 文書です。いずれも型エラーで終了し、MPLIB には渡りません。

個別の診断を見るには、プロジェクトルートから次のように実行します。

```sh
TEXMFHOME="$PWD/texmf" context --once --nonstopmode \
  examples/type-errors/01-point-plus-point.tex
```

全例の診断が実装と一致しているかは、軽量な Lua 検査で確認できます。

```sh
nix-shell --pure --run \
  'luametatex --luaonly scripts/check-type-error-examples.lua'
```

## 1. 点どうしを加算する

[失敗する文書](./01-point-plus-point.tex)

```metapost
point A, B, C;
C := A + B;
```

```text
type error: Point + Point is undefined
```

点に足せるのは移動量を表す `Vector` です。`C := A + v;` のように書きます。2点の差 `B - A` は `Vector` になります。

## 2. 開いたパスを塗る

[失敗する文書](./02-fill-open-path.tex)

```metapost
path route;
route := point(0, 0) -- point(40, 20);
fill route;
```

```text
type error: fill requires ClosedPath, got Path
```

`fill` には閉路が必要です。宣言を `closedpath shape;` とし、`point(0, 0) -- point(40, 20) -- cycle` のように閉じます。

## 3. 長さと無次元数を加算する

[失敗する文書](./03-length-plus-scalar.tex)

```metapost
length width;
width := 1cm + 2;
```

```text
type error: Length + Scalar is undefined
```

加算する値の次元を揃え、例えば `width := 1cm + 2mm;` と書きます。無次元の倍率なら `width := 2 * 1cm;` です。

## 4. RGB色とCMYK色を混ぜる

[失敗する文書](./04-mixed-color-models.tex)

```metapost
color ink;
cmykcolor plate;
ink := ink + plate;
```

```text
type error: Color + CmykColor is undefined
```

色演算は同じ色モデルの値どうしに限ります。両方を `color` にするか、両方を `cmykcolor` にします。型付き層はモデル間の暗黙変換を行いません。

## 5. 無次元数で回転する

[失敗する文書](./05-rotate-by-scalar.tex)

```metapost
path shape;
shape := fullcircle rotated 30;
```

```text
type error: ClosedPath rotated Scalar is undefined
```

回転角には `Angle` が必要です。`shape := fullcircle rotated 30deg;`、または `angle turn; turn := 30deg;` と書きます。

## 6. 外部マクロへ違う型の引数を渡す

[失敗する文書](./06-extern-argument-type.tex)

```metapost
extern def midpoint(expr point a, point b) : point;
vector displacement;
point A, center;
center := midpoint(displacement, A);
```

```text
type error: midpoint argument 1 requires Point, got Vector
```

`extern def` は実装本体を検査しませんが、宣言後の呼出しでは引数個数と型を検査します。ここでは第1引数を `Point` にするか、外部宣言が誤っているなら実装の実際の契約に合わせて宣言を直します。

## 7. 未検査式の明示型と代入先が合わない

[失敗する文書](./07-unchecked-result-type.tex)

```metapost
closedpath shape;
shape := unchecked path {
  fullcircle
};
```

```text
type error: cannot assign Path to ClosedPath
```

`unchecked` の内部は検査しませんが、外へ出た後は明示した `Path` として検査を再開します。内部が確実に閉路を返すと利用者が保証できる場合だけ `unchecked closedpath` と書きます。保証できない場合は `path` のまま使い、`fill` しません。

## 8. パス位置へ長さを渡す

[失敗する文書](./08-path-query-parameter.tex)

```metapost
path route;
point sample;
sample := point 1cm of route;
```

```text
type error: point parameter requires Scalar, got Length
```

`point ... of ...` の位置は距離ではなくパスの時刻を表す無次元 `Scalar` です。`point 1 of route` のように単位を外します。実距離による参照は0.28の対象外です。

## 9. 異なる次元を比較する

[失敗する文書](./09-compare-different-dimensions.tex)

```metapost
boolean result;
result := 1cm < 2;
```

```text
type error: Length < Scalar is undefined
```

比較の両辺は同じ意味型に揃えます。長さのしきい値なら`result := 1cm < 2cm;`、無次元数の比較なら`result := 1 < 2;`とします。型付き層はLengthとScalarを暗黙変換しません。

## 10. `if`の条件にBoolean以外を使う

[失敗する文書](./10-if-non-boolean.tex)

```metapost
length width;
width := 1cm;
if width:
  draw fullcircle;
fi;
```

```text
type error: if condition requires Boolean, got Length
```

`if`と`elseif`の条件にはBooleanが必要です。長さをそのまま真偽とみなさず、`if width > 0cm:`のように意図した比較を明示します。

## 11. 式形式`if`の分岐型が合わない

[失敗する文書](./11-if-expression-branch-types.tex)

```metapost
scalar value;
value := if true: 1 else: 1cm fi;
```

```text
type error: typed if branches have types Scalar and Length
```

値を返す`if`の各分岐は同じ型、またはPathとClosedPathの合流でなければなりません。長さを選ぶなら両側を`1cm`と`2cm`のようにLengthへ揃えます。

## 12. `for`の範囲に長さを使う

[失敗する文書](./12-for-non-scalar-range.tex)

```metapost
length width;
width := 1cm;
for i = 1cm upto width:
  draw origin -- point(i, 0);
endfor;
```

```text
type error: for range requires Scalar, got Length
```

範囲の初期値、終値、増分は無次元の `Scalar` です。長さで走査したい場合は `for i = 1 upto 5:` のように単位を外すか、ループ内で `i * 1cm` と掛けます。MPLIBでは `1cm upto 3cm` が 1bp 刻みの numeric 走査になるため、型付き層は次元を混ぜません。

## 13. 式形式`for`の断片がパスではない

[失敗する文書](./13-for-expression-non-path-fragment.tex)

```metapost
path marks;
marks := for i = 1 upto 3: i-- endfor point(0, 0);
```

```text
type error: expression-form for fragment requires Point or Path, got Scalar
```

パスへつなぐ断片は `Point` または `Path` です。`point(i, 0)-- endfor point(0, 0)` のように点または経路を置きます。数値を挿入する `for i=1 upto 3: i+ endfor 0` は 0.33 の対象外です。

## 14. 点へ符号断片を付ける

[失敗する文書](./14-if-sign-fragment-point.tex)

```metapost
point A;
A := point(0, 0);
A := if true: - fi A;
```

```text
type error: unary - is undefined for Point
```

`if cond: - fi` は後続の式へ単項マイナスを付けます。付くのは Scalar、Length、Angle、Vector、Color、CmykColor です。点の符号を切り替えたい場合は `(if odd(i): - fi i, 0)` のように座標側へ付けます。

## 15. 座標以外を pair に混ぜる

[失敗する文書](./15-raw-pair-mixed-coordinates.tex)

```metapost
point A;
A := (1cm, darkred);
```

```text
type error: raw pair requires two Scalar or two Length coordinates, or one of each
```

生の `(x, y)` は Scalar / Length の組み合わせだけを取ります。`(1cm, 0)` のような長さと無次元の混在は 0.39 から Point として受理します。色は `color(...)` を使います。

## 16. 直線の`for`断片へ tension を付ける

[失敗する文書](./16-for-expression-tension-on-straight.tex)

```metapost
path marks;
marks := for i = 1 upto 3: (i, 0) -- tension 1 .. endfor (0, 0);
```

```text
type error: tension is only allowed with ..
```

`tension` と `controls` は曲線の `..` にだけ付けます。直線なら `--` のまま、曲線にするなら `.. tension 1 ..` と閉じの `..` も書きます。

## 17. 矢印の withpen に経路を渡す

[失敗する文書](./17-drawarrow-withpen-path.tex)

```metapost
path route;
route := (0, 0) -- (1, 0);
drawarrow route withpen route;
```

```text
type error: withpen requires Pen, got Path
```

`withpen` は `Pen` です。筆にするには `pencircle scaled 1pt` のようにします。`drawarrow` の `withpen` は型付き `draw` と同じ組み合わせです。

## 18. 不正な破線パターン

[失敗する文書](./18-dashed-invalid-pattern.tex)

```metapost
path route;
route := (0, 0) -- (10, 0);
draw route dashed route;
```

```text
type error: dashed requires evenly, withdots, or dashpattern(...)
```

`dashed` の後ろは `evenly`、`withdots`、または `dashpattern(on ... off ...)` です。経路を渡すことはできません。

## 19. withopacity と withtransparency の併用

[失敗する文書](./19-withopacity-withtransparency.tex)

```metapost
path route;
route := (0, 0) -- (10, 0);
draw route withopacity 0.5 withtransparency(1, 0.5);
```

```text
type error: withtransparency and withopacity may not be combined
```

不透明度修飾はどちらか一方だけを使います。通常モードと係数を分けて書くなら `withtransparency("normal", 0.5)`、MetaFun の単引数修飾なら `withopacity 0.5` または `withopacity (1, 0.5)` を選びます。

## 20. 根だけ宣言したドット付き名前

[失敗する文書](./20-undeclared-dotted-name.tex)

```metapost
point node;
node.start := point(0, 0);
```

```text
name error: undeclared identifier node.start
```

`node.start` は `node` とは別の identifier です。ドット付き名前を使うときは、使う名前そのものを宣言します。

## 21. 二次元配列の添字不足

[失敗する文書](./21-array-2d-missing-index.tex)

```metapost
scalar grid[][];
grid[1] := 1;
```

```text
type error: grid is a 2-dimensional array and requires 2 subscripts
```

二次元配列は `grid[i][j]` のように添字を二つ書きます。`grid[i]` を行として取り出すことはありません。

## 22. 開いた経路の配列要素を塗る

[失敗する文書](./22-fill-path-array.tex)

```metapost
path routes[];
routes[1] := point(0, 0) -- point(1, 0);
fill routes[1];
```

```text
type error: fill requires ClosedPath, got Path
```

`path[]` の要素は Path です。塗るなら `closedpath shapes[]` に閉路を入れます。
