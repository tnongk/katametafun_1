local katametafun = dofile(
    "texmf/tex/context/third/katametafun/t-katametafun.lua"
)

local provoj = 0

-- 値が等しいことを確認する
local function aserti_egalon(reala, atendita, mesagxo)
    if reala ~= atendita then
        error(string.format(
            "%s\nexpected: %q\nactual:   %q",
            mesagxo or "values differ",
            atendita,
            reala
        ), 2)
    end
end

-- 部分文字列を含むことを確認する
local function aserti_enhavon(reala, atendita, mesagxo)
    if not reala:find(atendita, 1, true) then
        error(string.format(
            "%s\nexpected %q in:\n%s",
            mesagxo or "substring not found",
            atendita,
            reala
        ), 2)
    end
end

-- 型検査が成功することを試す
local function sukcesas(nomo, fonto, kontroli)
    provoj = provoj + 1
    local eligo, problemo = katametafun.transform(fonto, {
        ["filename"] = nomo .. ".tex",
        ["base_line"] = 10,
    })
    if not eligo then
        error(nomo .. " unexpectedly failed:\n" .. katametafun.format_diagnostic(problemo), 2)
    end
    if kontroli then
        kontroli(eligo)
    end
end

-- 型検査が拒否することを試す
local function malsukcesas(nomo, fonto, atendita_mesagxo, atendita_linio, atendita_kolumno)
    provoj = provoj + 1
    local eligo, problemo = katametafun.transform(fonto, {
        ["filename"] = nomo .. ".tex",
        ["base_line"] = 10,
    })
    if eligo then
        error(nomo .. " unexpectedly succeeded:\n" .. eligo, 2)
    end
    aserti_enhavon(problemo["message"], atendita_mesagxo, nomo .. " diagnostic")
    if atendita_linio then
        aserti_egalon(problemo["line"], atendita_linio, nomo .. " source line")
    end
    if atendita_kolumno then
        aserti_egalon(problemo["column"], atendita_kolumno, nomo .. " source column")
    end
    return problemo
end

sukcesas("valid-geometry", [[
point A, B;
point C;
vector v, w;
scalar x;
length width, offset;
angle turn;
path route;
closedpath shape;
closedpath outline;
path curve;
path frame;
pen stroke;
transform placement;
picture badge;
color ink;
color accent;
cmykcolor plate;
def connect(expr point from_point, point to_point) : path =
  from_point -- to_point
enddef;
A = point(0, 0);
B = point(10, 20);
C := point(5mm, 10mm);
width := 2cm;
offset := width / 2;
turn := 30deg;
x := width / 1cm;
v := B - A;
w := vector(2, 3) + v;
A := A + w;
B := v + B;
B := B - w;
x := 1 + 2 - 3;
route := connect(A, B) -- point(20, 30);
outline := A -- B -- C -- cycle;
curve := A{dir turn} .. B .. point(1.5, 2) .. cycle;
shape := fullcircle scaled width;
stroke := pencircle scaled 1pt;
placement := identity scaled 2 rotated turn shifted vector(5mm, 10mm);
A := A transformed placement;
v := v rotated turn;
shape := shape transformed placement;
stroke := stroke transformed placement;
ink := color(0.8, 0.1, 0.1);
accent := darkgreen;
plate := cmykcolor(0.1, 0.4, 0.7, 0);
ink := 0.5 * ink + accent;
plate := plate - 0.2 * plate;
badge := image(
  fill shape withcolor accent;
  draw route withpen stroke withcolor ink;
);
badge := badge shifted vector(3mm, 2mm) rotated turn;
frame := boundingbox badge;
draw route withpen stroke withcolor ink withtransparency("normal", 0.5);
fill outline withcolor plate;
draw curve withpen stroke withcolor ink;
fill shape withcolor accent withtransparency(1, 0.4);
drawarrow route withpen stroke withcolor darkred;
draw badge withcolor black;
draw frame;
untyped {
  draw A -- B withcolor darkred;
}
]], function(eligo)
    aserti_enhavon(eligo, "pair A, B;", "point declaration erasure")
    aserti_enhavon(eligo, "pair v, w;", "vector declaration erasure")
    aserti_enhavon(eligo, "numeric x;", "scalar declaration erasure")
    aserti_enhavon(eligo, "numeric width, offset;", "length declaration erasure")
    aserti_enhavon(eligo, "numeric turn;", "angle declaration erasure")
    aserti_enhavon(eligo, "path route;", "path declaration erasure")
    aserti_enhavon(eligo, "path shape;", "closedpath declaration erasure")
    aserti_enhavon(eligo, "picture badge;", "picture declaration erasure")
    aserti_enhavon(eligo, "color ink;", "color declaration erasure")
    aserti_enhavon(eligo, "cmykcolor plate;", "cmykcolor declaration erasure")
    aserti_enhavon(eligo, "def connect(expr  from_point,  to_point)  =", "typed def erasure")
    aserti_enhavon(eligo, "route := connect(A, B) -- (20, 30);", "typed function call")
    aserti_enhavon(eligo, "outline := A -- B -- C -- cycle;", "polyline cycle")
    aserti_enhavon(eligo, "curve := A{dir turn} .. B .. (1.5, 2) .. cycle;", "curve cycle")
    aserti_enhavon(eligo, "shape := fullcircle scaled width;", "length path scaling")
    aserti_enhavon(eligo, "pen stroke;", "pen declaration erasure")
    aserti_enhavon(eligo, "transform placement;", "transform declaration erasure")
    aserti_enhavon(eligo, "A = (0, 0);", "point equation erasure")
    aserti_enhavon(eligo, "C := (5mm, 10mm);", "length coordinate erasure")
    aserti_enhavon(eligo, "turn := 30;", "degree erasure")
    aserti_enhavon(eligo, "w := (2, 3) + v;", "vector constructor erasure")
    aserti_enhavon(eligo, "stroke := pencircle scaled 1pt;", "typed length pen scaling")
    aserti_enhavon(eligo, "placement := identity scaled 2 rotated turn shifted (5mm, 10mm);", "transform construction")
    aserti_enhavon(eligo, "A := A transformed placement;", "point transformation")
    aserti_enhavon(eligo, "v := v rotated turn;", "vector rotation")
    aserti_enhavon(eligo, "shape := shape transformed placement;", "path transformation")
    aserti_enhavon(eligo, "stroke := stroke transformed placement;", "pen transformation")
    aserti_enhavon(eligo, "ink := (0.8, 0.1, 0.1);", "color constructor erasure")
    aserti_enhavon(eligo, "plate := (0.1, 0.4, 0.7, 0);", "cmykcolor constructor erasure")
    aserti_enhavon(eligo, "ink := 0.5 * ink + accent;", "color add and scale")
    aserti_enhavon(eligo, "plate := plate - 0.2 * plate;", "cmykcolor subtract and scale")
    aserti_enhavon(eligo, "fill outline withcolor plate;", "typed cmykcolor withcolor")
    aserti_enhavon(eligo, "accent := darkgreen;", "builtin color value")
    aserti_enhavon(eligo, "badge := image(", "typed image expression")
    aserti_enhavon(eligo, "fill shape withcolor accent;", "typed fill withcolor")
    aserti_enhavon(eligo, "draw route withpen stroke withcolor ink withtransparency(\"normal\", 0.5);", "typed draw modifiers")
    aserti_enhavon(eligo, "badge := badge shifted (3mm, 2mm) rotated turn;", "picture transform chain")
    aserti_enhavon(eligo, "frame := boundingbox badge;", "boundingbox erasure")
    aserti_enhavon(eligo, "fill shape withcolor accent withtransparency(1, 0.4);", "typed fill color")
    aserti_enhavon(eligo, "drawarrow route withpen stroke withcolor darkred;", "typed drawarrow withpen")
    aserti_enhavon(eligo, "draw badge withcolor black;", "typed picture draw color")
    aserti_enhavon(eligo, "draw frame;", "typed bounding box draw")
    aserti_enhavon(eligo, "draw A -- B withcolor darkred;", "untyped body")
end)

sukcesas("japanese-identifiers", [[
point 原点, 終点;
vector 移動量;
length 線幅;
point かな位置, カナ位置, 𠮷田位置, 点・終点, 点😀;
原点 := point(0, 0);
移動量 := vector(20, 10);
終点 := 原点 + 移動量;
線幅 := 1mm;
かな位置 := 終点;
カナ位置 := かな位置;
𠮷田位置 := カナ位置;
点・終点 := 𠮷田位置;
点😀 := 点・終点;
draw 原点 -- 点😀 withpen pencircle scaled 線幅;
]], function(eligo)
    aserti_enhavon(eligo, "pair 原点, 終点;", "kanji declaration erasure")
    aserti_enhavon(eligo, "pair 移動量;", "kanji vector erasure")
    aserti_enhavon(eligo, "numeric 線幅;", "Japanese identifier erasure")
    aserti_enhavon(eligo, "終点 := 原点 + 移動量;", "Japanese identifier expression")
    aserti_enhavon(eligo, "点😀 := 点・終点;", "MPLIB non-ASCII letter class")
end)

sukcesas("kanji-type-aliases", [[
量型 倍率;
長型 線幅;
角度型 回転角;
点型 始点, 終点;
向量型 移動;
経路型 線;
閉路型 面;
筆型 画筆;
変換型 配置;
図型 図;
色型 墨;
四色型 版;
def 平行移動(expr 点型 位置, 向量型 差分) : 点型 =
  位置 + 差分
enddef;
primarydef 量型 左 平均 量型 右 : 量型 =
  (左 + 右) / 2
enddef;
倍率 := 2 平均 4;
線幅 := 1mm;
回転角 := 30deg;
始点 := 点型(0, 0);
移動 := 向量型(20, 10);
終点 := 平行移動(始点, 移動);
線 := 始点 -- 終点;
面 := 始点 -- 終点 -- 点型(20, 0) -- cycle;
画筆 := pencircle scaled 線幅;
配置 := identity rotated 回転角;
墨 := 色型(0.2, 0.3, 0.4);
版 := 四色型(0.1, 0.2, 0.3, 0.4);
図 := image(
  fill 面 withcolor 版;
  draw 線 withpen 画筆 withcolor 墨;
);
]], function(eligo)
    aserti_enhavon(eligo, "numeric 倍率;", "kanji Scalar declaration erasure")
    aserti_enhavon(eligo, "numeric 線幅;", "kanji Length declaration erasure")
    aserti_enhavon(eligo, "numeric 回転角;", "kanji Angle declaration erasure")
    aserti_enhavon(eligo, "pair 始点, 終点;", "kanji Point declaration erasure")
    aserti_enhavon(eligo, "pair 移動;", "kanji Vector declaration erasure")
    aserti_enhavon(eligo, "path 線;", "kanji Path declaration erasure")
    aserti_enhavon(eligo, "path 面;", "kanji ClosedPath declaration erasure")
    aserti_enhavon(eligo, "pen 画筆;", "kanji Pen declaration erasure")
    aserti_enhavon(eligo, "transform 配置;", "kanji Transform declaration erasure")
    aserti_enhavon(eligo, "picture 図;", "kanji Picture declaration erasure")
    aserti_enhavon(eligo, "color 墨;", "kanji Color declaration erasure")
    aserti_enhavon(eligo, "cmykcolor 版;", "kanji CmykColor declaration erasure")
    aserti_enhavon(eligo, "始点 := (0, 0);", "kanji Point constructor erasure")
    aserti_enhavon(eligo, "移動 := (20, 10);", "kanji Vector constructor erasure")
    aserti_enhavon(eligo, "墨 := (0.2, 0.3, 0.4);", "kanji Color constructor erasure")
    aserti_enhavon(eligo, "版 := (0.1, 0.2, 0.3, 0.4);", "kanji CmykColor constructor erasure")
    aserti_enhavon(eligo, "def 平行移動(expr  位置,  差分)  =", "kanji macro type erasure")
    aserti_enhavon(eligo, "primarydef  左 平均  右  =", "kanji operator type erasure")
end)

sukcesas("esperanto-type-aliases", [[
skalaro oblo;
longo linilargo;
angulo turnangulo;
punkto komenco, fino;
vektoro movo;
vojo linio;
fermitavojo areo;
plumo pentroplumo;
transformo lokigo;
bildo desegno;
koloro inko;
cmykkoloro plato;
cxeno nomo;
bulea videbla;
点型 mikspunkto;
def paralela_movo(expr punkto pozicio, vektoro diferenco) : punkto =
  pozicio + diferenco
enddef;
primarydef skalaro maldekstra mezo skalaro dekstra : skalaro =
  (maldekstra + dekstra) / 2
enddef;
oblo := 2 mezo 4;
linilargo := 1mm;
turnangulo := 30deg;
komenco := punkto(0, 0);
movo := vektoro(20, 10);
fino := paralela_movo(komenco, movo);
mikspunkto := 点型(1, 2);
linio := komenco -- fino;
areo := komenco -- fino -- punkto(20, 0) -- cycle;
pentroplumo := pencircle scaled linilargo;
lokigo := identity rotated turnangulo;
inko := koloro(0.2, 0.3, 0.4);
plato := cmykkoloro(0.1, 0.2, 0.3, 0.4);
nomo := "ok";
videbla := true;
desegno := image(
  fill areo withcolor plato;
  draw linio withpen pentroplumo withcolor inko;
);
]], function(eligo)
    aserti_enhavon(eligo, "numeric oblo;", "esperanto Scalar declaration erasure")
    aserti_enhavon(eligo, "numeric linilargo;", "esperanto Length declaration erasure")
    aserti_enhavon(eligo, "numeric turnangulo;", "esperanto Angle declaration erasure")
    aserti_enhavon(eligo, "pair komenco, fino;", "esperanto Point declaration erasure")
    aserti_enhavon(eligo, "pair movo;", "esperanto Vector declaration erasure")
    aserti_enhavon(eligo, "path linio;", "esperanto Path declaration erasure")
    aserti_enhavon(eligo, "path areo;", "esperanto ClosedPath declaration erasure")
    aserti_enhavon(eligo, "pen pentroplumo;", "esperanto Pen declaration erasure")
    aserti_enhavon(eligo, "transform lokigo;", "esperanto Transform declaration erasure")
    aserti_enhavon(eligo, "picture desegno;", "esperanto Picture declaration erasure")
    aserti_enhavon(eligo, "color inko;", "esperanto Color declaration erasure")
    aserti_enhavon(eligo, "cmykcolor plato;", "esperanto CmykColor declaration erasure")
    aserti_enhavon(eligo, "string nomo;", "esperanto String declaration erasure")
    aserti_enhavon(eligo, "boolean videbla;", "esperanto Boolean declaration erasure")
    aserti_enhavon(eligo, "pair mikspunkto;", "mixed kanji Point among esperanto aliases")
    aserti_enhavon(eligo, "komenco := (0, 0);", "esperanto Point constructor erasure")
    aserti_enhavon(eligo, "movo := (20, 10);", "esperanto Vector constructor erasure")
    aserti_enhavon(eligo, "mikspunkto := (1, 2);", "mixed kanji Point constructor erasure")
    aserti_enhavon(eligo, "inko := (0.2, 0.3, 0.4);", "esperanto Color constructor erasure")
    aserti_enhavon(eligo, "plato := (0.1, 0.2, 0.3, 0.4);", "esperanto CmykColor constructor erasure")
    aserti_enhavon(eligo, "def paralela_movo(expr  pozicio,  diferenco)  =",
        "esperanto macro type erasure")
    aserti_enhavon(eligo, "primarydef  maldekstra mezo  dekstra  =",
        "esperanto operator type erasure")
end)

sukcesas("typed-strings-and-labels", [[
string prefix;
文字列型 音名;
scalar accidental;
point position;
picture glyph, placed;
def typeset(expr 文字列型 content) : 図型 =
  textext(content)
enddef;
prefix := "$\sharp^{";
accidental := 2;
音名 := prefix & decimal accidental & "}$";
position := point(20, 30);
glyph := typeset(音名);
placed := thelabel(音名, position);
placed := thelabel.top(音名, position);
draw glyph;
draw placed;
label(音名, position);
label.top(音名, position);
label.bot(音名, position);
label.lft(音名, position);
label.rt(音名, position);
label.ulft(音名, position);
label.urt(音名, position);
label.llft(音名, position);
label.lrt(音名, position);
]], function(eligo)
    aserti_enhavon(eligo, "string prefix;", "String declaration erasure")
    aserti_enhavon(eligo, "string 音名;", "kanji String declaration erasure")
    aserti_enhavon(eligo, 'prefix := "$\\sharp^{";', "TeX string literal preservation")
    aserti_enhavon(eligo, '音名 := prefix & decimal accidental & "}$";',
        "String concatenation and decimal preservation")
    aserti_enhavon(eligo, "def typeset(expr  content)  =", "String macro annotation erasure")
    aserti_enhavon(eligo, "glyph := typeset(音名);", "typed textext call")
    aserti_enhavon(eligo, "placed := thelabel(音名, position);", "typed thelabel call")
    aserti_enhavon(eligo, "placed := thelabel.top(音名, position);", "positioned thelabel call")
    aserti_enhavon(eligo, "label(音名, position);", "typed label statement")
    aserti_enhavon(eligo, "label.lrt(音名, position);", "positioned label statement")
end)

sukcesas("nested-untyped", [[
point A;
A := point(0, 0);
untyped {
  draw image(
    fill unitsquare withcolor \"{not a block}\";
  ); % } in a comment
}
]], function(eligo)
    local eniraj_linioj = select(2, ([[
point A;
A := point(0, 0);
untyped {
  draw image(
    fill unitsquare withcolor \"{not a block}\";
  ); % } in a comment
}
]]):gsub("\n", "\n"))
    local eligaj_linioj = select(2, eligo:gsub("\n", "\n"))
    aserti_egalon(eligaj_linioj, eniraj_linioj, "line count is preserved")
end)

sukcesas("comment-tokens-ignored", [[
point A;
% ) ( := path(1, 2) would fail if parsed
A := point(0, 0);
]], function(eligo)
    aserti_enhavon(eligo,
        "% ) ( := path(1, 2) would fail if parsed\nA := (0, 0);",
        "comment keeps tokens and newline")
    local eniraj_linioj = select(2, ([[
point A;
% ) ( := path(1, 2) would fail if parsed
A := point(0, 0);
]]):gsub("\n", "\n"))
    local eligaj_linioj = select(2, eligo:gsub("\n", "\n"))
    aserti_egalon(eligaj_linioj, eniraj_linioj, "comment does not remove newline")
end)

sukcesas("untyped-block-metafun-sample", [[
point A, B;
A = point(2cm, 0cm);
B = point(0cm, 2cm);
untyped {
  vardef spring (expr a, b, w, h, n) =
    pair vec ; path pat ;
    vec := (b-a) ;
    pat := for i=1 upto n-1: (if odd(i):-fi w/2,i)--endfor (0,n) ;
    (pat shifted a)
  enddef ;
  draw spring(A, B, .75cm, 2, 10);
}
]], function(eligo)
    aserti_enhavon(eligo, "vardef spring (expr a, b, w, h, n) =", "untyped vardef is kept")
    aserti_enhavon(eligo, "pat := for i=1 upto n-1:", "untyped for loop is kept")
    aserti_enhavon(eligo, "draw spring(A, B, .75cm, 2, 10);", "typed names remain usable")
    if eligo:find("untyped", 1, true) then
        error("untyped keyword should be erased")
    end
end)

sukcesas("unchecked-expressions", [[
point A;
path route;
closedpath shape;
picture badge;
transform placement;
A := unchecked point { origin };
route := unchecked path {
  spring(A, (20, 30), .75cm, 2, 10)
};
shape := unchecked closedpath {
  (fullcircle scaled 20)
};
badge := unchecked picture {
  image(draw route; fill shape;)
};
placement := unchecked transform { identity slanted .2 };
route := unchecked path {
  begingroup
    save p; path p; p := route;
    p
  endgroup
} transformed placement;
draw route;
fill shape;
draw badge;
]], function(eligo)
    if eligo:find("unchecked", 1, true) then
        error("unchecked keyword should be erased")
    end
    aserti_enhavon(eligo, "( origin );", "unchecked point grouping")
    aserti_enhavon(eligo, "spring(A, (20, 30), .75cm, 2, 10)", "raw path expression")
    aserti_enhavon(eligo, "identity slanted .2", "unsupported transform expression")
    aserti_enhavon(eligo, ") transformed placement;", "typed transform after unchecked expression")
    aserti_enhavon(eligo, "fill shape;", "closed path result remains typed")
end)

sukcesas("unchecked-nested-braces", [[
string text;
text := unchecked string {
  "{raw}" & "% not a comment"
}; % a real } comment
]], function(eligo)
    aserti_enhavon(eligo, '(\n  "{raw}" & "% not a comment"\n)',
        "strings and braces in unchecked expression")
end)

sukcesas("unchecked-remains-contextual", [[
scalar unchecked;
unchecked := 1;
]], function(eligo)
    aserti_enhavon(eligo, "numeric unchecked;", "unchecked remains an identifier")
    aserti_enhavon(eligo, "unchecked := 1;", "contextual unchecked assignment")
end)

sukcesas("common-metapost-operators", [[
point A, B;
vector tangent, normalized;
angle heading;
length distance;
path route, backwards;
closedpath shape, reversed_shape, frame;
pen stroke;
picture badge;
transform placement;
A := point(0, 0);
B := point(30, 40);
tangent := B - A;
normalized := unitvector tangent;
heading := angle(tangent);
route := A -- B;
distance := arclength route;
backwards := reverse route;
shape := fullcircle xscaled 20mm yscaled 10mm slanted .2;
reversed_shape := reverse shape;
frame := boundingbox route;
stroke := pencircle xscaled 2pt yscaled 1pt slanted .1;
placement := identity xscaled 2 yscaled 3 slanted .2;
badge := image(draw route;) xscaled 2 yscaled 3 slanted .1;
draw backwards withpen stroke;
fill reversed_shape;
draw frame;
draw badge;
]], function(eligo)
    aserti_enhavon(eligo, "normalized := unitvector tangent;", "unitvector operator")
    aserti_enhavon(eligo, "heading := angle(tangent);", "angle operator")
    aserti_enhavon(eligo, "distance := arclength route;", "arclength operator")
    aserti_enhavon(eligo, "backwards := reverse route;", "reverse path")
    aserti_enhavon(eligo, "fullcircle xscaled 20mm yscaled 10mm slanted .2;",
        "axis scaling and slant")
    aserti_enhavon(eligo, "frame := boundingbox route;", "path bounding box")
end)

sukcesas("path-query-expressions", [[
scalar t;
point A, B, C;
vector tangent;
path route, segment;
closedpath ring;
t := 1;
route := point(0, 0) -- point(10, 0) -- point(10, 20);
ring := fullcircle;
A := point t of route;
B := point (t / 2 + .5) of ring;
C := point 0 of (route shifted vector(2, 3));
tangent := direction t of reverse route;
segment := subpath (0, t + 1) of ring;
]], function(eligo)
    aserti_enhavon(eligo, "A := point t of route;", "point query preserved")
    aserti_enhavon(eligo, "B := point (t / 2 + .5) of ring;", "point expression preserved")
    aserti_enhavon(eligo, "C := point 0 of (route shifted (2, 3));", "transformed path operand")
    aserti_enhavon(eligo, "tangent := direction t of reverse route;", "direction query preserved")
    aserti_enhavon(eligo, "segment := subpath (0, t + 1) of ring;", "subpath query preserved")
end)

sukcesas("path-query-result-precedence", [[
path route;
point A;
route := point(0, 0) -- point(10, 0);
A := point 0 of route shifted vector(2, 3);
]], function(eligo)
    aserti_enhavon(eligo, "A := point 0 of route shifted (2, 3);", "point result transformation")
end)

sukcesas("path-query-in-macros", [[
def sample(expr scalar t, path p) : point =
  point t of p
enddef;
def tangent_at(expr scalar t, path p) : vector =
  direction t of p
enddef;
vardef trim(expr scalar a, scalar b, closedpath p) : path =
  subpath (a, b) of p
enddef;
point A;
vector tangent;
path route, segment;
closedpath ring;
route := point(0, 0) -- point(10, 0);
ring := fullcircle;
A := sample(-1, route);
tangent := tangent_at(10, route);
segment := trim(0, 2, ring);
]])

malsukcesas("direction-query-result-precedence", [[
path route;
vector tangent;
route := point(0, 0) -- point(10, 0);
tangent := direction 0 of route shifted vector(2, 3);
]], "Vector shifted Vector is undefined")

malsukcesas("point-query-length-parameter", [[
path route;
point A;
route := point(0, 0) -- point(1, 1);
A := point 1cm of route;
]], "point parameter requires Scalar, got Length", 13, 6)

malsukcesas("point-query-angle-parameter", [[
path route;
point A;
route := point(0, 0) -- point(1, 1);
A := point 30deg of route;
]], "point parameter requires Scalar, got Angle")

malsukcesas("direction-query-length-parameter", [[
path route;
vector tangent;
route := point(0, 0) -- point(1, 1);
tangent := direction 1cm of route;
]], "direction parameter requires Scalar, got Length")

malsukcesas("direction-query-angle-parameter", [[
path route;
vector tangent;
route := point(0, 0) -- point(1, 1);
tangent := direction 30deg of route;
]], "direction parameter requires Scalar, got Angle")

malsukcesas("subpath-query-parameter-types", [[
path route, segment;
route := point(0, 0) -- point(1, 1);
segment := subpath (1cm, 30deg) of route;
]], "subpath parameters require Scalar, got Length and Angle")

malsukcesas("subpath-query-first-parameter", [[
path route, segment;
route := point(0, 0) -- point(1, 1);
segment := subpath (1cm, 1) of route;
]], "subpath parameters require Scalar, got Length and Scalar")

malsukcesas("subpath-query-second-parameter", [[
path route, segment;
route := point(0, 0) -- point(1, 1);
segment := subpath (0, 30deg) of route;
]], "subpath parameters require Scalar, got Scalar and Angle")

malsukcesas("point-query-non-path", [[
point A, B;
A := point(0, 0);
B := point 0 of A;
]], "point requires Path after 'of', got Point")

malsukcesas("direction-query-non-path", [[
vector tangent, v;
v := vector(1, 0);
tangent := direction 0 of v;
]], "direction requires Path after 'of', got Vector")

malsukcesas("subpath-query-non-path", [[
picture badge;
path segment;
badge := nullpicture;
segment := subpath (0, 1) of badge;
]], "subpath requires Path after 'of', got Picture")

malsukcesas("point-query-missing-of", [[
path route;
point A;
route := point(0, 0) -- point(1, 1);
A := point 0 route;
]], "expected 'of' in point expression")

malsukcesas("subpath-query-missing-comma", [[
path route, segment;
route := point(0, 0) -- point(1, 1);
segment := subpath (0 1) of route;
]], "expected ',' between subpath parameters")

malsukcesas("subpath-query-missing-close", [[
path route, segment;
route := point(0, 0) -- point(1, 1);
segment := subpath (0, 1 of route;
]], "expected ')' after subpath parameters")

malsukcesas("fill-subpath-of-closedpath", [[
closedpath ring;
ring := fullcircle;
fill subpath (0, 4) of ring;
]], "fill requires ClosedPath, got Path")

sukcesas("boolean-comparisons", [[
boolean visible, equal, different, combined;
真偽型 真, 偽;
scalar x, y;
length short, long;
angle small_turn, large_turn;
x := 1;
y := 2;
short := 1cm;
long := 2cm;
small_turn := 30deg;
large_turn := 60deg;
visible := true;
真 := true;
偽 := false;
visible := x < y;
visible := x <= y;
visible := y > x;
visible := y >= x;
equal := (x = 1);
different := x <> y;
visible := short < long;
visible := small_turn <= large_turn;
equal := (true = 真);
different := true <> false;
combined := (x < y) and not false;
combined := false or true and true;
]], function(eligo)
    aserti_enhavon(eligo, "boolean visible, equal, different, combined;",
        "boolean declaration")
    aserti_enhavon(eligo, "boolean 真, 偽;", "boolean alias erasure")
    aserti_enhavon(eligo, "equal := (x = 1);", "parenthesized equality")
    aserti_enhavon(eligo, "combined := (x < y) and not false;", "logical expression")
    aserti_enhavon(eligo, "small_turn := 30;", "angle erasure in comparison fixture")
end)

sukcesas("boolean-macro-boundaries", [[
def less(expr scalar a, scalar b) : boolean = a < b enddef;
def equal(expr scalar a, scalar b) : boolean = a = b enddef;
vardef positive(expr scalar value) : boolean =
  value > 0
enddef;
extern def external_flag(expr boolean fallback) : boolean;
boolean result;
result := less(1, 2);
result := equal(2, 2);
result := positive(3);
result := external_flag(true);
result := unchecked boolean { true };
]], function(eligo)
    aserti_enhavon(eligo, "def less(expr  a,  b)  = a < b enddef;",
        "boolean def erasure")
    aserti_enhavon(eligo, "vardef positive(expr  value)  =",
        "boolean vardef erasure")
    aserti_enhavon(eligo, "( true );", "unchecked boolean erasure")
    aserti_enhavon(eligo, "result := external_flag(true);", "external boolean call")
end)

sukcesas("equation-regression-with-boolean", [[
scalar x;
boolean known;
x = 1;
known := (x = 1);
]])

sukcesas("vardef-equation-regression", [[
vardef solved : scalar =
  scalar unknown_value;
  unknown_value = 1;
  unknown_value
enddef;
scalar result;
result := solved;
]])

for _, comparison in ipairs({
    { "scalar", "1", "2" },
    { "length", "1cm", "2cm" },
    { "angle", "30deg", "60deg" },
}) do
    for _, operatoro in ipairs({ "<", "<=", ">", ">=", "=", "<>" }) do
        local esprimo = comparison[2] .. " " .. operatoro .. " " .. comparison[3]
        if operatoro == "=" then
            esprimo = "(" .. esprimo .. ")"
        end
        sukcesas("compare-" .. comparison[1] .. "-" .. operatoro, string.format([[
boolean result;
result := %s;
]], esprimo))
    end
end

malsukcesas("not-scalar", [[
boolean result;
result := not 1;
]], "not requires Boolean, got Scalar")

malsukcesas("and-scalar", [[
boolean result;
result := true and 1;
]], "Boolean and Scalar is undefined")

malsukcesas("or-scalar", [[
boolean result;
result := 1 or false;
]], "Scalar or Boolean is undefined")

local dimensia_komparo = malsukcesas("compare-length-scalar", [[
boolean result;
result := 1cm < 2;
]], "Length < Scalar is undefined", 11, 15)
aserti_enhavon(katametafun.format_diagnostic(dimensia_komparo),
    "Length < Length -> Boolean", "comparison available signature")

malsukcesas("compare-angle-scalar", [[
boolean result;
result := 30deg >= 2;
]], "Angle >= Scalar is undefined")

malsukcesas("compare-points", [[
boolean result;
result := point(0, 0) < point(1, 1);
]], "Point < Point is undefined")

malsukcesas("compare-strings", [[
boolean result;
result := ("a" = "a");
]], "String = String is undefined")

malsukcesas("comparison-chain", [[
boolean result;
result := (1 < 2 < 3);
]], "comparison operators cannot be chained")

malsukcesas("bare-equality-assignment", [[
boolean result;
result := 1 = 1;
]], "wrap an '=' comparison in parentheses")

malsukcesas("assign-boolean-to-scalar", [[
scalar value;
value := true;
]], "cannot assign Boolean to Scalar")

malsukcesas("comparison-macro-result-mismatch", [[
def less(expr scalar a, scalar b) : scalar = a < b enddef;
]], "def less returns Scalar, but body has type Boolean")

malsukcesas("boolean-constructor", [[
boolean value;
value := boolean(1, 0);
]], "boolean is not a constructor")

sukcesas("typed-if-statements", [[
def decorate(expr path route) =
  if arclength route > 0pt:
    draw route withcolor darkred;
  else:
    draw route;
  fi;
enddef;
vardef choose(expr boolean enabled, path route) : path =
  if enabled:
    path branch_route;
    branch_route := route;
  elseif false:
  else:
    scalar branch_route;
    branch_route := 1;
  fi;
  route
enddef;
boolean enabled;
scalar result;
path route, chosen;
picture badge;
enabled := true;
result := 0;
route := point(0, 0) -- point(10, 0);
if enabled and not false:
  scalar local_value;
  local_value := 1;
  result := local_value;
  result = 1;
  decorate(route);
  if 1 = 1:
    draw route withcolor darkgreen;
  fi;
elseif arclength route > 1cm:
  scalar local_value;
  local_value := 2;
  result := local_value;
else:
fi;
badge := image(
  if enabled:
    draw route;
  else:
  fi;
);
chosen := choose(enabled, route);
]], function(eligo)
    aserti_enhavon(eligo, "if enabled and not false:", "logical if condition")
    aserti_enhavon(eligo, "if 1 = 1:", "bare equality if condition")
    aserti_enhavon(eligo, "elseif arclength route > 1cm:", "elseif condition")
    aserti_enhavon(eligo, "numeric local_value;", "branch-local declaration erasure")
    aserti_enhavon(eligo, "badge := image(", "if inside image")
    aserti_enhavon(eligo, "vardef choose(expr  enabled,  route)  =",
        "if inside vardef")
end)

for _, kondicxo in ipairs({
    { "scalar", "1", "Scalar" },
    { "length", "1cm", "Length" },
    { "angle", "30deg", "Angle" },
    { "point", "point(0, 0)", "Point" },
    { "path", "fullcircle", "ClosedPath" },
}) do
    malsukcesas("if-condition-" .. kondicxo[1], string.format([[
if %s:
fi;
]], kondicxo[2]), "if condition requires Boolean, got " .. kondicxo[3], 10, 1)
end

malsukcesas("elseif-condition-non-boolean", [[
if true:
elseif 1:
fi;
]], "elseif condition requires Boolean, got Scalar", 11, 1)

malsukcesas("if-branch-local-after-fi", [[
if true:
  scalar local_value;
  local_value := 1;
fi;
local_value := 2;
]], "undeclared identifier local_value", 14)

malsukcesas("if-branch-local-in-sibling", [[
if true:
  scalar local_value;
elseif false:
  local_value := 1;
fi;
]], "undeclared identifier local_value", 13)

malsukcesas("if-checks-unselected-branch", [[
scalar value;
if true:
  value := 1;
else:
  value := 1cm;
fi;
]], "cannot assign Length to Scalar", 14)

malsukcesas("if-missing-colon", [[
if true
fi;
]], "expected ':' after if condition")

malsukcesas("elseif-missing-colon", [[
if false:
elseif true
fi;
]], "expected ':' after elseif condition")

malsukcesas("else-missing-colon", [[
if false:
else
fi;
]], "expected ':' after else")

malsukcesas("if-missing-fi", [[
if true:
]], "unterminated typed if; expected 'fi;'", 10, 1)

malsukcesas("if-missing-fi-in-def", [[
def render =
  if true:
    draw fullcircle;
enddef;
]], "unterminated typed if; expected 'fi;'", 11, 3)

malsukcesas("if-missing-fi-in-image", [[
picture result;
result := image(
  if true:
    draw fullcircle;
);
]], "unterminated typed if; expected 'fi;'", 12, 3)

malsukcesas("if-missing-semicolon", [[
if true:
fi
]], "expected ';' after fi")

malsukcesas("elseif-after-else", [[
if true:
else:
elseif false:
fi;
]], "elseif cannot appear after else")

malsukcesas("duplicate-if-else", [[
if true:
else:
else:
fi;
]], "duplicate else in typed if")

for _, vaga in ipairs({ "elseif", "else", "fi" }) do
    malsukcesas("stray-" .. vaga, vaga .. ";\n",
        "unexpected '" .. vaga .. "' outside typed if")
end

for _, difino in ipairs({
    { "def", "def local : scalar = 1 enddef;" },
    { "vardef", "vardef local : scalar = 1 enddef;" },
    { "operator", "primarydef scalar a local scalar b : scalar = a enddef;" },
    { "extern", "extern def local : scalar;" },
}) do
    malsukcesas("if-branch-definition-" .. difino[1], string.format([[
if true:
  %s
fi;
]], difino[2]),
        "macro, operator, and external definitions are not supported inside typed if branches")
end

sukcesas("typed-if-expression", [[
def pick(expr boolean enabled) : scalar =
  if enabled: 1 else: 0 fi
enddef;
vardef choose(expr boolean enabled, path route) : path =
  if enabled:
    path branch_route;
    branch_route := route;
  else:
  fi;
  if enabled: route else: fullcircle fi
enddef;
boolean enabled;
scalar value, nested;
color ink;
path route, chosen, joined;
point A, B, C;
enabled := true;
route := point(0, 0) -- point(10, 0);
A := point(0, 0);
B := point(10, 0);
C := point(0, 10);
value := if true: 1 else: 2 fi;
value := if false: 1 elseif true: 2 else: 3 fi;
value := if enabled and not false: 1 else: 0 fi;
value := if 1 = 1: 1 else: 0 fi;
value := if true: 1 else: 2 fi + 3;
value := 10 + if true: 1 else: 2 fi;
nested := if true: if false: 1 else: 2 fi else: 3 fi;
ink := if enabled: darkred else: darkgreen fi;
chosen := choose(enabled, route);
joined := A -- if true: B else: C fi;
chosen := if enabled: route else: fullcircle fi;
draw if enabled: fullcircle else: unitsquare fi;
]], function(eligo)
    aserti_enhavon(eligo, "value := if true: 1 else: 2 fi;", "assignment if expression")
    aserti_enhavon(eligo, "if false: 1 elseif true: 2 else: 3 fi;", "elseif if expression")
    aserti_enhavon(eligo, "if true: 1 else: 2 fi + 3;", "if expression plus")
    aserti_enhavon(eligo, "if enabled: route else: fullcircle fi", "vardef return if")
    aserti_enhavon(eligo, "A -- if true: B else: C fi;", "path join if expression")
end)

malsukcesas("if-expression-requires-else", [[
scalar value;
value := if true: 1 fi;
]], "expression-form if requires else", 11)

malsukcesas("if-expression-empty-then-with-value-else", [[
scalar value;
value := if true: else: 1 fi;
]], "token-fragment if branch must be empty or '-'")

malsukcesas("if-expression-empty-branch", [[
scalar value;
value := if true: 1 else: fi;
]], "expression-form if branch cannot be empty", 11)

malsukcesas("if-expression-statement-mix", [[
scalar value;
value := if true: draw origin; 1 else: 2 fi;
]], "expression-form if branch must be a single expression", 11)

malsukcesas("if-expression-branch-types", [[
scalar value;
value := if true: 1 else: 1cm fi;
]], "typed if branches have types Scalar and Length", 11)

malsukcesas("if-expression-closedpath-open", [[
point A, B;
closedpath shape;
A := point(0, 0);
B := point(10, 0);
shape := if true: fullcircle else: A -- B fi;
]], "cannot assign Path to ClosedPath", 14)

malsukcesas("if-expression-non-boolean", [[
scalar value;
value := if 1: 1 else: 2 fi;
]], "if condition requires Boolean, got Scalar", 11)

malsukcesas("if-expression-elseif-non-boolean", [[
scalar value;
value := if true: 1 elseif 1cm: 2 else: 3 fi;
]], "elseif condition requires Boolean, got Length", 11)

malsukcesas("if-expression-elseif-after-else", [[
scalar value;
value := if true: 1 else: 2 elseif false: 3 fi;
]], "elseif cannot appear after else")

malsukcesas("if-expression-duplicate-else", [[
scalar value;
value := if true: 1 else: 2 else: 3 fi;
]], "duplicate else in typed if")

sukcesas("typed-if-sign-fragment", [[
def signed(expr scalar n) : scalar =
  if odd(n): - fi 1
enddef;
vardef zigzag(expr scalar n) : path =
  for i = 1 upto n:
    draw point(0, 0) -- point(if odd(i): - fi i, 0);
  endfor;
  for i = 1 upto n: point(if odd(i): - fi i, 0)-- endfor point(0, 0)
enddef;
scalar n, offset, nested;
length width, signed_width;
boolean flipped;
color ink;
path route;
n := 3;
flipped := odd(n);
flipped := odd n;
offset := if odd(n): - fi 1;
offset := if true: - fi 1;
offset := if false: - fi 1;
offset := if odd(n): - else: fi 1;
offset := if odd(n): - else: - fi 1;
offset := if false: fi 1;
offset := if true: - fi 1 + 3;
offset := signed(n);
nested := if odd(n): - fi if true: 2 else: 3 fi;
route := if true: fi fullcircle scaled 1;
width := 2cm;
signed_width := if true: - fi width;
ink := if true: - fi darkred;
route := zigzag(n);
draw point(0, 0) -- point(if odd(n): - fi n, 0);
]], function(eligo)
    aserti_enhavon(eligo, "offset := if odd(n): - fi 1;", "sign fragment assignment")
    aserti_enhavon(eligo, "flipped := odd(n);", "odd call")
    aserti_enhavon(eligo, "flipped := odd n;", "odd prefix")
    aserti_enhavon(eligo, "if odd(n): - else: fi 1;", "empty else fragment")
    aserti_enhavon(eligo, "draw (0, 0) -- (if odd(n): - fi n, 0);", "signed point coordinate")
    aserti_enhavon(eligo, "def signed(expr  n)  =", "sign fragment in def")
    aserti_enhavon(eligo, "for i = 1 upto n: (if odd(i): - fi i, 0)-- endfor (0, 0)",
        "sign fragment in for expression")
end)

malsukcesas("if-sign-fragment-non-boolean", [[
scalar value;
value := if 1: - fi 1;
]], "if condition requires Boolean, got Scalar", 11)

malsukcesas("if-sign-fragment-point", [[
point A;
A := point(0, 0);
A := if true: - fi A;
]], "unary - is undefined for Point", 12)

malsukcesas("if-sign-fragment-plus", [[
scalar value;
value := if true: + fi 1;
]], "token-fragment if branch must be empty or '-'")

malsukcesas("if-sign-fragment-elseif", [[
scalar value;
value := if true: - elseif false: fi 1;
]], "token-fragment if does not support elseif")

malsukcesas("if-sign-fragment-missing-operand", [[
scalar value;
value := if true: - fi;
]], "token-fragment if requires a following expression")

malsukcesas("if-sign-fragment-leading-minus-operand", [[
scalar value;
value := if true: - fi -1;
]], "expected an expression")

malsukcesas("odd-length", [[
boolean flag;
flag := odd(1cm);
]], "odd requires Scalar, got Length")

malsukcesas("odd-boolean", [[
boolean flag;
flag := odd(true);
]], "odd requires Scalar, got Boolean")

sukcesas("typed-for-statements", [[
def decorate(expr path route) =
  for i = 1 upto 3:
    draw route;
  endfor;
enddef;
vardef ticks(expr scalar n) : path =
  path marks;
  marks := point(0, 0) -- point(0, 0);
  for i = 1 upto n:
    path local_marks;
    local_marks := point(0, 0) -- point(i, 0);
    marks := local_marks;
  endfor;
  marks
enddef;
scalar n, result;
path route, marks;
picture badge;
boolean enabled;
n := 4;
result := 0;
enabled := true;
route := point(0, 0) -- point(10, 0);
for i = 1 upto n:
  scalar local_value;
  local_value := i;
  result := local_value;
  result = i;
  decorate(route);
  draw point(0, 0) -- point(i, 0);
endfor;
for i = 3 downto 1:
  result := i;
endfor;
for i = 1 step 2 until n:
  result := i;
endfor;
for i = 1 upto 3:
endfor;
for i = 1 upto 2:
  for j = 1 upto 2:
    result := i;
    result := j;
  endfor;
endfor;
for i = 1 upto 3:
  if enabled:
    draw route withcolor darkred;
  else:
    draw route;
  fi;
  result := if i = 1: 1 else: 0 fi;
endfor;
badge := image(
  for i = 1 upto 3:
    draw point(0, 0) -- point(i, 0);
  endfor;
);
marks := ticks(n);
]], function(eligo)
    aserti_enhavon(eligo, "for i = 1 upto n:", "upto range is kept")
    aserti_enhavon(eligo, "for i = 3 downto 1:", "downto range is kept")
    aserti_enhavon(eligo, "for i = 1 step 2 until n:", "step until range is kept")
    aserti_enhavon(eligo, "numeric local_value;", "loop-local declaration erasure")
    aserti_enhavon(eligo, "badge := image(", "for inside image")
    aserti_enhavon(eligo, "vardef ticks(expr  n)  =", "for inside vardef")
    aserti_enhavon(eligo, "if enabled:", "statement if inside for")
    aserti_enhavon(eligo, "result := if i = 1: 1 else: 0 fi;", "expression if inside for")
end)

malsukcesas("for-loop-variable-after-endfor", [[
for i = 1 upto 3:
  draw point(0, 0) -- point(i, 0);
endfor;
i := 1;
]], "undeclared identifier i", 13)

malsukcesas("for-body-local-after-endfor", [[
for i = 1 upto 3:
  scalar local_value;
  local_value := i;
endfor;
local_value := 2;
]], "undeclared identifier local_value", 14)

sukcesas("for-outer-name-restored", [[
scalar i;
i := 9;
for i = 1 upto 3:
  draw point(0, 0) -- point(i, 0);
endfor;
i := i + 1;
]])

sukcesas("for-contextual-keywords-remain-identifiers", [[
scalar upto, downto, step, until;
upto := 3;
downto := 1;
step := 1;
until := 5;
for i = downto upto upto:
  downto := i;
endfor;
for i = downto step step until until:
endfor;
]])

malsukcesas("for-loop-variable-redeclare", [[
for i = 1 upto 3:
  scalar i;
endfor;
]], "duplicate declaration of i", 11)

malsukcesas("for-checks-unselected-body", [[
scalar value;
value := 0;
for i = 5 upto 1:
  value := 1cm;
endfor;
]], "cannot assign Length to Scalar", 13)

for _, intervalo in ipairs({
    { "length-start", "1cm", "1", "Length", 9 },
    { "length-end", "1", "1cm", "Length", 16 },
    { "angle-start", "30deg", "1", "Angle", 9 },
    { "angle-end", "1", "30deg", "Angle", 16 },
    { "point-start", "point(0, 0)", "1", "Point", 9 },
    { "boolean-start", "true", "1", "Boolean", 9 },
}) do
    malsukcesas("for-range-" .. intervalo[1], string.format([[
for i = %s upto %s:
endfor;
]], intervalo[2], intervalo[3]), "for range requires Scalar, got " .. intervalo[4], 10, intervalo[5])
end

malsukcesas("for-step-non-scalar", [[
for i = 1 step 1cm until 3:
endfor;
]], "for step requires Scalar, got Length", 10, 16)

malsukcesas("for-missing-variable", [[
for = 1 upto 3:
endfor;
]], "expected a loop variable after for")

malsukcesas("for-missing-equals", [[
for i 1 upto 3:
endfor;
]], "expected '=' after for loop variable")

malsukcesas("for-missing-bound", [[
for i = 1:
endfor;
]], "expected 'upto', 'downto', 'step', or a value list in typed for")

sukcesas("for-value-list", [[
scalar total;
total := 0;
for i = 1, 3, 5:
  total := total + i;
endfor;
]], function(eligo)
    aserti_enhavon(eligo, "for i = 1, 3, 5:", "for value list")
end)

sukcesas("for-within-picture", [[
picture source;
picture item;
source := image(draw point(0, 0) -- point(10, 0););
for item within source:
  draw item withcolor darkred;
endfor;
]], function(eligo)
    aserti_enhavon(eligo, "for item within source:", "for within")
end)

malsukcesas("for-expression-dir-cycle", [[
closedpath ring;
ring := for i = 1 upto 3: point(i, 0)-- endfor {dir 90deg} cycle;
]], "direction before cycle is invalid; put it on the final fragment knot")

sukcesas("numeric-suffix-declaration", [[
point kmz1, kmz2;
kmz1 := point(0, 0);
kmz2 := kmz1 + vector(1, 0);
draw kmz1 -- kmz2;
]], function(eligo)
    aserti_enhavon(eligo, "pair kmz[], kmz[];", "numeric suffix declaration")
    aserti_enhavon(eligo, "kmz2 := kmz1 + (1, 0);", "numeric suffix use")
end)

sukcesas("dotted-name-declaration", [[
point kmnode.kmstart, kmnode.kmstop;
kmnode.kmstart := point(0, 0);
kmnode.kmstop := kmnode.kmstart + vector(10, 0);
draw kmnode.kmstart -- kmnode.kmstop;
]], function(eligo)
    aserti_enhavon(eligo, "pair kmnode.kmstart, kmnode.kmstop;", "dotted name declaration")
    aserti_enhavon(eligo, "kmnode.kmstop := kmnode.kmstart + (10, 0);", "dotted name use")
end)

sukcesas("general-letter-suffix", [[
point kmz1r, kmz1l;
kmz1l := point(0, 0);
kmz1r := kmz1l + vector(8, 0);
draw kmz1l -- kmz1r;
]], function(eligo)
    aserti_enhavon(eligo, "pair kmz[]r, kmz[]l;", "letter suffix after digits")
    aserti_enhavon(eligo, "kmz1r := kmz1l + (8, 0);", "letter suffix use")
end)

sukcesas("dotted-name-chain", [[
scalar a.b.c;
a.b.c := 1;
]], function(eligo)
    aserti_enhavon(eligo, "numeric a.b.c;", "chained dotted name")
end)

sukcesas("dotted-name-japanese", [[
point 点.原点, 点.終点;
点.原点 := point(0, 0);
点.終点 := 点.原点 + vector(4, 0);
draw 点.原点 -- 点.終点;
]], function(eligo)
    aserti_enhavon(eligo, "pair 点.原点, 点.終点;", "japanese dotted name")
end)

sukcesas("dotted-name-forsuffixes", [[
point kmnode.kmstart, kmnode.kmstop;
vector offset;
kmnode.kmstart := point(0, 0);
kmnode.kmstop := point(10, 0);
offset := vector(0, 2);
forsuffixes p = kmnode.kmstart, kmnode.kmstop:
  p := p shifted offset;
endfor;
]], function(eligo)
    aserti_enhavon(eligo, "forsuffixes p = kmnode.kmstart, kmnode.kmstop:", "dotted forsuffixes")
end)

sukcesas("scalar-array", [[
scalar values[];
scalar total;
values[1] := 2;
values[2] := 3;
total := values[1] + values[2];
]], function(eligo)
    aserti_enhavon(eligo, "numeric values[];", "array declaration erasure")
    aserti_enhavon(eligo, "values[1] := 2;", "array assignment")
end)

sukcesas("scalar-array-2d", [[
scalar grid[][];
scalar total;
grid[1][2] := 3;
total := grid[1][2];
]], function(eligo)
    aserti_enhavon(eligo, "numeric grid[][];", "2d array declaration erasure")
    aserti_enhavon(eligo, "grid[1][2] := 3;", "2d array assignment")
end)

sukcesas("point-array-2d", [[
point lattice[][];
lattice[1][2] := point(0, 0);
draw lattice[1][1] -- lattice[1][2];
]], function(eligo)
    aserti_enhavon(eligo, "pair lattice[][];", "2d point array declaration")
    aserti_enhavon(eligo, "lattice[1][2] := (0, 0);", "2d point array assignment")
end)

sukcesas("color-array-2d-interpolate", [=[
color cells[][];
scalar t;
color mix;
cells[1][1] := red;
cells[1][2] := blue;
t := 0.5;
mix := t[cells[1][1], cells[1][2]];
]=], function(eligo)
    aserti_enhavon(eligo, "color cells[][];", "2d color array declaration")
    aserti_enhavon(eligo, "mix := t[cells[1][1], cells[1][2]];", "2d color interpolate")
end)

sukcesas("scalar-array-interpolate-element", [=[
scalar weights[];
color mix;
weights[1] := 0.5;
mix := weights[1][red, blue];
]=], function(eligo)
    aserti_enhavon(eligo, "mix := weights[1][red, blue];", "1d scalar interpolation")
end)

sukcesas("draw-all-modifiers", [[
path route;
pen stroke;
color ink;
route := point(0, 0) -- point(10, 0);
stroke := pencircle scaled 1pt;
ink := color(0.8, 0.1, 0.1);
draw route withpen stroke withcolor ink
  dashed evenly withopacity 0.75;
]], function(eligo)
    aserti_enhavon(eligo, "draw route withpen stroke withcolor ink", "draw modifiers base")
    aserti_enhavon(eligo, "dashed evenly withopacity 0.75;", "draw modifiers tail")
end)

malsukcesas("for-list-non-scalar", [[
for i = 1, 1cm, 3:
endfor;
]], "for value requires Scalar, got Length", 10)

malsukcesas("for-within-non-path", [[
scalar n;
n := 1;
for p within n:
  draw p;
endfor;
]], "for within requires Picture, got Scalar", 12)

malsukcesas("for-within-path", [[
path route;
route := point(0, 0) -- point(1, 0);
for item within route:
  draw item;
endfor;
]], "for within requires Picture, got Path", 12)

malsukcesas("array-without-subscript", [[
scalar values[];
values := 1;
]], "values is an array and requires a subscript", 11)

malsukcesas("array-2d-without-subscript", [[
scalar grid[][];
grid := 1;
]], "grid is an array and requires a subscript", 11)

malsukcesas("array-2d-missing-second-index", [[
scalar grid[][];
grid[1] := 1;
]], "grid is a 2-dimensional array and requires 2 subscripts", 11)

malsukcesas("array-1d-extra-subscript", [[
scalar values[];
values[1][2] := 1;
]], "values is a 1-dimensional array and does not take another subscript", 11)

malsukcesas("array-2d-extra-subscript", [[
scalar grid[][];
grid[1][2][3] := 1;
]], "grid is a 2-dimensional array and does not take another subscript", 11)

malsukcesas("array-3d-declaration", [[
scalar cube[][][];
]], "array declarations support at most two dimensions", 10)

malsukcesas("array-non-scalar-index", [[
scalar values[];
length width;
width := 1cm;
values[width] := 1;
]], "array index requires Scalar, got Length", 13)

malsukcesas("array-2d-non-scalar-index", [[
scalar grid[][];
length width;
width := 1cm;
grid[1][width] := 1;
]], "array index requires Scalar, got Length", 13)

malsukcesas("undeclared-dotted-name", [[
point kmnode;
kmnode.kmstart := point(0, 0);
]], "undeclared identifier kmnode.kmstart", 11)

malsukcesas("dotted-name-not-root", [[
point kmnode.kmstart;
kmnode := point(0, 0);
]], "undeclared identifier kmnode", 11)

malsukcesas("period-digit-not-name", [[
point kmz1.5;
]], "expected ';' after declaration", 10)

malsukcesas("for-missing-until", [[
for i = 1 step 2:
endfor;
]], "expected 'until' after for step")

malsukcesas("for-missing-colon", [[
for i = 1 upto 3
endfor;
]], "expected ':' after for range")

malsukcesas("for-missing-endfor", [[
for i = 1 upto 3:
]], "unterminated typed for; expected 'endfor;'", 10, 1)

malsukcesas("for-missing-endfor-in-def", [[
def render =
  for i = 1 upto 3:
    draw fullcircle;
enddef;
]], "unterminated typed for; expected 'endfor;'", 11, 3)

malsukcesas("for-missing-endfor-in-image", [[
picture result;
result := image(
  for i = 1 upto 3:
    draw fullcircle;
);
]], "unterminated typed for; expected 'endfor;'", 12, 3)

malsukcesas("for-missing-semicolon", [[
for i = 1 upto 3:
endfor
]], "expected ';' after endfor")

malsukcesas("stray-endfor", [[
endfor;
]], "unexpected 'endfor' outside typed for")

sukcesas("typed-for-expression", [[
def ticks(expr scalar n) : path =
  for i = 1 upto n: point(i, 0)-- endfor point(0, 0)
enddef;
vardef marks(expr scalar n) : path =
  for i = 1 upto 2:
    draw point(0, 0) -- point(i, 0);
  endfor;
  for i = 1 upto n: point(i, 0)-- endfor point(0, 0)
enddef;
scalar n;
path route, chosen;
closedpath ring;
n := 4;
route := for i = 1 upto n: point(i, 0)-- endfor point(0, 0);
route := for i = 3 downto 1: point(i, 0)-- endfor point(0, 0);
route := for i = 1 step 2 until n: point(i, 0)-- endfor point(0, 0);
route := for i = 1 upto 3: point(i, 0) .. endfor point(0, 0);
ring := for i = 1 upto 3: point(i, 0)-- endfor cycle;
chosen := ticks(n);
route := marks(n);
route := for i = 1 upto 3: if i = 1: point(1, 0) else: point(i, 0) fi-- endfor point(0, 0);
route := for i = 2 upto 1: point(i, 0)-- endfor point(0, 0);
route := for i = 1 upto 2: for j = 1 upto 2: point(i, j)-- endfor point(i, 0)-- endfor point(0, 0);
route := for i = 1 upto 2: point(i, 0)-- endfor point(0, 0) -- point(4, 0);
draw for i = 1 upto 3: point(i, 0)-- endfor point(0, 0);
]], function(eligo)
    aserti_enhavon(eligo, "route := for i = 1 upto n: (i, 0)-- endfor (0, 0);",
        "upto for expression")
    aserti_enhavon(eligo, "for i = 3 downto 1:", "downto for expression")
    aserti_enhavon(eligo, "for i = 1 step 2 until n:", "step for expression")
    aserti_enhavon(eligo, "endfor cycle;", "cycle tail")
    aserti_enhavon(eligo, "def ticks(expr  n)  =", "for expression in def")
    aserti_enhavon(eligo, "vardef marks(expr  n)  =", "for expression in vardef")
    aserti_enhavon(eligo, "for j = 1 upto 2:", "nested for expression")
    aserti_enhavon(eligo, "endfor (0, 0) -- (4, 0);", "outer path join after for")
end)

sukcesas("typed-for-expression-raw-pair", [[
scalar n;
path marks, zigzag;
point A, B;
n := 3;
A := (0, 0);
B := (1cm, 2mm);
marks := for i = 1 upto 3: (i, 0)-- endfor (0, 0);
zigzag := for i = 1 upto n: (if odd(i): - fi i, 0)-- endfor (0, n);
draw (0, 0) -- (n, 0);
]], function(eligo)
    aserti_enhavon(eligo, "A := (0, 0);", "scalar pair assignment")
    aserti_enhavon(eligo, "B := (1cm, 2mm);", "length pair assignment")
    aserti_enhavon(eligo, "marks := for i = 1 upto 3: (i, 0)-- endfor (0, 0);",
        "raw pair for fragment")
    aserti_enhavon(eligo, "(if odd(i): - fi i, 0)-- endfor (0, n);",
        "sign fragment inside raw pair")
end)

sukcesas("raw-pair-mixed-coordinates", [[
point A;
length width;
width := 1cm;
A := (width, 0);
A := point(width, 0);
]], function(eligo)
    aserti_enhavon(eligo, "A := (width, 0);", "mixed coordinates")
end)

malsukcesas("raw-pair-invalid-coordinates", [[
point A;
A := (1cm, darkred);
]], "raw pair requires two Scalar or two Length coordinates, or one of each")

malsukcesas("raw-pair-three-coordinates", [[
color ink;
ink := (0.1, 0.45, 0.2);
]], "raw pair has two coordinates; use color(...) or cmykcolor(...) for color literals")

malsukcesas("raw-pair-to-vector", [[
vector v;
v := (1, 0);
]], "cannot assign Point to Vector")

malsukcesas("for-expression-fragment-scalar", [[
path marks;
marks := for i = 1 upto 3: i-- endfor point(0, 0);
]], "expression-form for fragment requires Point or Path, got Scalar", 11, 10)

malsukcesas("for-expression-tail-scalar", [[
path marks;
marks := for i = 1 upto 3: point(i, 0)-- endfor 0;
]], "expression-form for tail requires Point or Path, got Scalar", 11, 10)

malsukcesas("for-expression-tail-loop-variable", [[
path marks;
marks := for i = 1 upto 3: point(i, 0)-- endfor point(i, 0);
]], "undeclared identifier i", 11, 55)

malsukcesas("for-expression-missing-join", [[
path marks;
marks := for i = 1 upto 3: point(i, 0) endfor point(0, 0);
]], "expected '--' or '..' in expression-form for")

malsukcesas("for-expression-missing-tail", [[
path marks;
marks := for i = 1 upto 3: point(i, 0)-- endfor;
]], "expected a path tail after endfor")

malsukcesas("for-expression-statement-fragment", [[
path marks;
marks := for i = 1 upto 3: draw point(0, 0); endfor point(0, 0);
]], "expression-form for fragment must be a path join")

malsukcesas("for-expression-empty-fragment", [[
path marks;
marks := for i = 1 upto 3: endfor point(0, 0);
]], "expression-form for fragment cannot be empty")

malsukcesas("for-expression-empty-iteration-type", [[
path marks;
marks := for i = 2 upto 1: i-- endfor point(0, 0);
]], "expression-form for fragment requires Point or Path, got Scalar", 11, 10)

sukcesas("typed-for-expression-direction-tension-controls", [[
point P, Q;
vector v;
angle turn;
path curve, spline, ring;
P := (2, 3);
Q := (8, 3);
v := vector(1, 0);
turn := 90deg;
curve := for i = 1 upto 3: (i, 0){dir turn} .. endfor (0, 0);
curve := for i = 1 upto 3: {v}(i, 0) .. endfor (0, 0);
curve := for i = 1 upto 3: (i, 0){curl 1} .. {dir turn} endfor (0, 0);
curve := for i = 1 upto 3: (i, 0){1, 0} -- endfor {v} (0, 0);
spline := for i = 1 upto 3: (i, 0) .. tension 1 .. endfor (0, 0);
spline := for i = 1 upto 3: (i, 0) .. tension 1 and 1.5 .. endfor (0, 0);
spline := for i = 1 upto 3: (i, 0) .. controls P and Q .. endfor (0, 0);
ring := for i = 1 upto 3: (i, 0){dir 90deg} .. tension 1 .. endfor cycle;
]], function(eligo)
    aserti_enhavon(eligo, "(i, 0){dir turn} .. endfor (0, 0);", "outgoing direction")
    aserti_enhavon(eligo, "{v}(i, 0) .. endfor (0, 0);", "incoming direction")
    aserti_enhavon(eligo, "(i, 0){curl 1} .. {dir turn} endfor (0, 0);",
        "curl and join direction")
    aserti_enhavon(eligo, "(i, 0){1, 0} -- endfor {v} (0, 0);", "numeric and tail direction")
    aserti_enhavon(eligo, "(i, 0) .. tension 1 .. endfor (0, 0);", "single tension")
    aserti_enhavon(eligo, "(i, 0) .. tension 1 and 1.5 .. endfor (0, 0);", "two tensions")
    aserti_enhavon(eligo, "(i, 0) .. controls P and Q .. endfor (0, 0);", "controls")
    aserti_enhavon(eligo, "{dir 90} .. tension 1 .. endfor cycle;", "cycle with tension")
end)

malsukcesas("for-expression-tension-on-straight", [[
path marks;
marks := for i = 1 upto 3: (i, 0) -- tension 1 .. endfor (0, 0);
]], "tension is only allowed with ..")

malsukcesas("for-expression-tension-missing-closer", [[
path marks;
marks := for i = 1 upto 3: (i, 0) .. tension 1 endfor (0, 0);
]], "expected '..' after tension")

malsukcesas("for-expression-direction-point", [[
point A;
path marks;
A := (0, 0);
marks := for i = 1 upto 3: (i, 0){A} .. endfor (0, 0);
]], "direction specifier requires Vector, got Point")

malsukcesas("for-expression-controls-vector", [[
vector v;
path marks;
v := vector(1, 1);
marks := for i = 1 upto 3: (i, 0) .. controls v .. endfor (0, 0);
]], "controls requires Point, got Vector")

malsukcesas("for-expression-tail-loop-variable-in-direction", [[
path marks;
marks := for i = 1 upto 3: (i, 0)-- endfor {dir (i * 90deg)} (0, 0);
]], "undeclared identifier i")

for _, difino in ipairs({
    { "def", "def local : scalar = 1 enddef;" },
    { "vardef", "vardef local : scalar = 1 enddef;" },
    { "operator", "primarydef scalar a local scalar b : scalar = a enddef;" },
    { "extern", "extern def local : scalar;" },
}) do
    malsukcesas("for-body-definition-" .. difino[1], string.format([[
for i = 1 upto 3:
  %s
endfor;
]], difino[2]),
        "macro, operator, and external definitions are not supported inside typed for bodies")
end

malsukcesas("unitvector-point", [[
point A;
vector v;
v := unitvector A;
]], "unitvector requires Vector, got Point")

malsukcesas("angle-point", [[
point A;
angle heading;
heading := angle A;
]], "angle requires Vector, got Point")

malsukcesas("arclength-vector", [[
vector v;
length distance;
distance := arclength v;
]], "arclength requires Path, got Vector")

malsukcesas("reverse-vector", [[
vector v;
v := reverse v;
]], "reverse requires Path, got Vector")

malsukcesas("slanted-length", [[
closedpath shape;
shape := fullcircle slanted 2mm;
]], "ClosedPath slanted Length is undefined")

malsukcesas("unchecked-result-mismatch", [[
closedpath shape;
shape := unchecked path { fullcircle };
]], "cannot assign Path to ClosedPath")

malsukcesas("unchecked-fill-open-path", [[
fill unchecked path { fullcircle };
]], "fill requires ClosedPath, got Path")

malsukcesas("empty-unchecked-expression", [[
point A;
A := unchecked point {   };
]], "unchecked expression must not be empty")

malsukcesas("unterminated-unchecked-expression", [[
point A;
A := unchecked point { origin;
]], "unterminated unchecked expression")

sukcesas("typed-equation", [[
point A, B;
vector v;
A = point(0, 0);
v = vector(1, 2);
B = A + v;
A + v = B;
point(3, 4) = B;
]], function(eligo)
    aserti_enhavon(eligo, "A = (0, 0);", "unknown point equation")
    aserti_enhavon(eligo, "v = (1, 2);", "unknown vector equation")
    aserti_enhavon(eligo, "B = A + v;", "declared point equation")
    aserti_enhavon(eligo, "A + v = B;", "expression equation")
    aserti_enhavon(eligo, "(3, 4) = B;", "constructor equation")
end)

sukcesas("statement-def", [[
point A;
closedpath outline;
cmykcolor plate;
A := point(0, 0);
outline := A -- point(10, 0) -- point(10, 10) -- cycle;
plate := cmykcolor(0.1, 0.4, 0.7, 0);
def mark(expr closedpath shape) =
  fill shape withcolor plate;
enddef;
mark(outline);
]], function(eligo)
    aserti_enhavon(eligo, "def mark(expr  shape) =", "statement def erasure")
    aserti_enhavon(eligo, "fill shape withcolor plate;", "statement def body")
    aserti_enhavon(eligo, "mark(outline);", "statement macro call")
end)

sukcesas("closedpath-as-path-result", [[
def disk(expr scalar s) : path =
  fullcircle scaled s
enddef;
path shape;
shape := disk(2);
draw shape;
]], function(eligo)
    aserti_enhavon(eligo, "shape := disk(2);", "closedpath returned as path")
end)

sukcesas("closedpath-subtype", [[
point A, B;
closedpath ring;
path route;
A := point(0, 0);
B := point(1, 1);
ring := A -- B -- cycle;
route := ring;
route := ring -- point(2, 2);
draw route;
fill ring;
]], function(eligo)
    aserti_enhavon(eligo, "path ring;", "closedpath subtype erasure")
    aserti_enhavon(eligo, "route := ring;", "closedpath assigned to path")
    aserti_enhavon(eligo, "route := ring -- (2, 2);", "closedpath opened by join")
    aserti_enhavon(eligo, "fill ring;", "fill closedpath")
end)

sukcesas("closedpath-operator-operand", [[
path route;
closedpath ring;
primarydef path a grow scalar b : path =
  a
enddef;
ring := fullcircle;
route := ring grow 2;
]], function(eligo)
    aserti_enhavon(eligo, "primarydef  a grow  b  =", "path operand erasure")
    aserti_enhavon(eligo, "route := ring grow 2;", "closedpath used as path operand")
end)

local punkto_adicio = malsukcesas("point-add", [[
point A, B, C;
C := A + B;
]], "Point + Point is undefined", 11, 8)
aserti_egalon(punkto_adicio["filename"], "point-add.tex", "point addition filename")
aserti_egalon(katametafun.format_diagnostic(punkto_adicio), table.concat({
    "point-add.tex:11:8: type error: Point + Point is undefined",
    "C := A + B;",
    "       ^",
    "available:",
    "  Scalar + Scalar -> Scalar",
    "  Length + Length -> Length",
    "  Angle + Angle -> Angle",
    "  Vector + Vector -> Vector",
    "  Point + Vector -> Point",
    "  Vector + Point -> Point",
    "  Color + Color -> Color",
    "  CmykColor + CmykColor -> CmykColor",
}, "\n"), "point-add formatted diagnostic")

local aritmetikaj_literaloj = {
    Scalar = "1",
    Length = "1pt",
    Angle = "30deg",
    Vector = "vector(1, 0)",
    Point = "point(0, 0)",
    Color = "color(1, 0, 0)",
    CmykColor = "cmykcolor(0, 1, 0, 0)",
}

local operatoraj_vortoj = {
    ["+"] = "plus",
    ["-"] = "minus",
    ["*"] = "times",
    ["/"] = "div",
}

for _, case in ipairs({
    { "Length", "+", "Scalar" },
    { "Scalar", "+", "Length" },
    { "Point", "+", "Scalar" },
    { "Color", "+", "CmykColor" },
    { "CmykColor", "+", "Color" },
    { "Vector", "-", "Point" },
    { "Scalar", "-", "Length" },
    { "Length", "*", "Length" },
    { "Color", "*", "Length" },
    { "Length", "*", "Color" },
    { "Scalar", "/", "Length" },
}) do
    local maldekstra, operatoro, dekstra = case[1], case[2], case[3]
    malsukcesas(
        string.format("undefined-%s-%s-%s", maldekstra, operatoraj_vortoj[operatoro], dekstra),
        string.format("scalar s;\ns := %s %s %s;\n",
            aritmetikaj_literaloj[maldekstra], operatoro, aritmetikaj_literaloj[dekstra]),
        string.format("%s %s %s is undefined", maldekstra, operatoro, dekstra),
        11
    )
end

malsukcesas("assignment-mismatch", [[
point A;
vector v;
A := v;
]], "cannot assign Vector to Point", 12)

malsukcesas("undeclared", [[
point A;
A := missing + vector(1, 2);
]], "undeclared identifier missing", 11)

malsukcesas("negative-point", [[
point A, B;
B := -A;
]], "unary - is undefined for Point", 11)

malsukcesas("raw-metafun-outside-untyped", [[
point A;
A := point(0, 0);
draw A;
]], "draw requires Path or Picture, got Point", 12)

malsukcesas("invalid-path-join", [[
point A;
vector v;
path route;
route := A -- v;
]], "Point -- Vector is undefined", 13)

malsukcesas("invalid-curve-join", [[
point A;
vector v;
path route;
route := A .. v;
]], "Point .. Vector is undefined", 13)

sukcesas("path-direction-tension-controls", [[
point A, B, P, Q;
vector v;
angle turn;
path curve;
A := point(0, 0);
B := point(10, 0);
P := point(2, 3);
Q := point(8, 3);
v := vector(1, 0);
turn := 90deg;
curve := A{v} .. {dir turn} B;
curve := A .. tension 1.2 .. B;
curve := A .. tension 1 and 1.5 .. B;
curve := A .. controls P and Q .. B;
curve := A{curl 1} .. B{curl 1};
curve := A{1, 0} -- B;
]], function(eligo)
    aserti_enhavon(eligo, "curve := A{v} .. {dir turn} B;", "vector direction")
    aserti_enhavon(eligo, "curve := A .. tension 1.2 .. B;", "single tension")
    aserti_enhavon(eligo, "curve := A .. tension 1 and 1.5 .. B;", "two tensions")
    aserti_enhavon(eligo, "curve := A .. controls P and Q .. B;", "controls")
    aserti_enhavon(eligo, "curve := A{curl 1} .. B{curl 1};", "curl")
    aserti_enhavon(eligo, "curve := A{1, 0} -- B;", "numeric direction")
end)

malsukcesas("direction-point", [[
point A, B;
path route;
A := point(0, 0);
B := point(1, 0);
route := A{A} -- B;
]], "direction specifier requires Vector, got Point", 14)

malsukcesas("tension-on-straight", [[
point A, B;
path route;
A := point(0, 0);
B := point(1, 0);
route := A -- tension 1 .. B;
]], "tension is only allowed with ..", 14)

malsukcesas("controls-vector", [[
point A, B;
vector v;
path route;
A := point(0, 0);
B := point(1, 0);
v := vector(1, 1);
route := A .. controls v .. B;
]], "controls requires Point, got Vector", 16)

malsukcesas("dir-scalar", [[
point A, B;
path route;
A := point(0, 0);
B := point(1, 0);
route := A{dir 90} .. B;
]], "dir requires Angle, got Scalar", 14)

malsukcesas("curl-vector", [[
point A, B;
vector v;
path route;
A := point(0, 0);
B := point(1, 0);
v := vector(1, 0);
route := A{curl v} .. B;
]], "curl requires Scalar, got Vector", 16)

sukcesas("path-concat", [[
point A, B;
path route;
closedpath ring;
path linked;
A := point(0, 0);
B := point(10, 0);
route := A -- B;
ring := fullcircle;
linked := route -- ring;
linked := ring .. route;
linked := ring -- fullcircle;
draw linked;
]], function(eligo)
    aserti_enhavon(eligo, "linked := route -- ring;", "path concat closed")
    aserti_enhavon(eligo, "linked := ring .. route;", "curve concat")
    aserti_enhavon(eligo, "linked := ring -- fullcircle;", "two closedpaths open")
end)

malsukcesas("point-to-path-join", [[
point A;
path route;
A := point(0, 0);
route := A -- A;
route := A -- route;
]], "Point -- Path is undefined", 14)

malsukcesas("concat-not-closed", [[
closedpath ring;
ring := fullcircle -- unitsquare;
]], "cannot assign Path to ClosedPath", 11)

malsukcesas("fill-concat-paths", [[
closedpath ring;
path linked;
ring := fullcircle;
linked := ring -- unitsquare;
fill linked;
]], "fill requires ClosedPath, got Path", 14)

malsukcesas("point-cycle", [[
point A;
path route;
route := A -- cycle;
]], "Point -- cycle is undefined", 12)

malsukcesas("path-constructor", [[
path route;
route := path(1, 2);
]], "path is not a constructor", 11)

malsukcesas("invalid-withpen", [[
point A, B;
path route;
route := A -- B;
draw route withpen route;
]], "withpen requires Pen, got Path", 13)

malsukcesas("picture-withpen", [[
picture badge;
badge := nullpicture;
draw badge withpen pencircle;
]], "withpen is only allowed on Path draws", 12)

malsukcesas("invalid-withcolor", [[
point A, B;
path route;
route := A -- B;
draw route withcolor A;
]], "withcolor requires Color or CmykColor, got Point", 13)

malsukcesas("invalid-color-constructor", [[
color ink;
ink := color(1, 0);
]], "expected ',' in color constructor", 11)

malsukcesas("color-non-scalar", [[
color ink;
length width;
width := 1cm;
ink := color(width, 0, 0);
]], "color constructor requires three Scalar arguments", 13)

malsukcesas("invalid-cmykcolor-constructor", [[
cmykcolor plate;
plate := cmykcolor(0.1, 0.4, 0.7);
]], "expected ',' in cmykcolor constructor", 11)

malsukcesas("cmykcolor-non-scalar", [[
cmykcolor plate;
length width;
width := 1cm;
plate := cmykcolor(width, 0, 0, 0);
]], "cmykcolor constructor requires four Scalar arguments", 13)

malsukcesas("cmykcolor-to-color", [[
color ink;
cmykcolor plate;
plate := cmykcolor(0.1, 0.4, 0.7, 0);
ink := plate;
]], "cannot assign CmykColor to Color", 13)

sukcesas("color-arithmetic", [[
color ink;
color shade;
cmykcolor plate;
ink := color(0.8, 0.1, 0.1);
shade := 0.5 * ink + darkred;
ink := ink - shade;
ink := -white;
plate := cmykcolor(0.1, 0.4, 0.7, 0);
plate := plate * 0.8;
draw fullcircle withcolor shade;
fill unitsquare withcolor plate;
]], function(eligo)
    aserti_enhavon(eligo, "shade := 0.5 * ink + darkred;", "rgb mix")
    aserti_enhavon(eligo, "ink := ink - shade;", "rgb subtract")
    aserti_enhavon(eligo, "ink := -white;", "rgb unary minus")
    aserti_enhavon(eligo, "plate := plate * 0.8;", "cmyk scale")
end)

malsukcesas("color-plus-cmyk", [[
color ink;
cmykcolor plate;
ink := color(1, 0, 0);
plate := cmykcolor(0, 1, 0, 0);
ink := ink + plate;
]], "Color + CmykColor is undefined", 14)

malsukcesas("color-times-color", [[
color ink;
ink := color(1, 0, 0) * color(0, 1, 0);
]], "Color * Color is undefined", 11)

malsukcesas("color-times-length", [[
color ink;
length width;
width := 1cm;
ink := width * darkred;
]], "Length * Color is undefined", 13)

sukcesas("color-div-scalar", [[
color ink;
ink := color(1, 0, 0);
ink := ink / 2;
]], function(eligo)
    aserti_enhavon(eligo, "ink := ink / 2;", "color division")
end)

sukcesas("cmykcolor-div-scalar", [[
cmykcolor plate;
plate := cmykcolor(0.1, 0.4, 0.7, 0);
plate := plate / 2;
]], function(eligo)
    aserti_enhavon(eligo, "plate := plate / 2;", "cmykcolor division")
end)

sukcesas("color-interpolate", [[
color a, b, mid;
scalar t;
a := red;
b := blue;
t := 0.5;
mid := t[a, b];
draw fullcircle withcolor mid;
]], function(eligo)
    aserti_enhavon(eligo, "mid := t[a, b];", "color interpolation")
end)

sukcesas("cmykcolor-interpolate", [[
cmykcolor a, b, mid;
scalar t;
a := cmykcolor(0, 1, 0, 0);
b := cmykcolor(0, 0, 1, 0);
t := 0.25;
mid := t[a, b];
fill unitsquare withcolor mid;
]], function(eligo)
    aserti_enhavon(eligo, "mid := t[a, b];", "cmykcolor interpolation")
end)

sukcesas("color-interpolate-array-elements", [=[
color palette[];
scalar t;
color mix;
palette[1] := red;
palette[2] := blue;
t := 0.5;
mix := t[palette[1], palette[2]];
]=], function(eligo)
    aserti_enhavon(eligo, "mix := t[palette[1], palette[2]];", "nested brackets")
end)

malsukcesas("color-interpolate-mixed", [[
color a;
cmykcolor b;
scalar t;
t := 0.5;
a := red;
b := cmykcolor(0, 1, 0, 0);
draw fullcircle withcolor t[a, b];
]], "color interpolation requires the same color type", 16)

malsukcesas("color-interpolate-non-scalar", [[
color a, b, mid;
length w;
w := 1cm;
a := red;
b := blue;
mid := w[a, b];
]], "color interpolation requires Scalar[Color, Color]", 15)

sukcesas("point-array", [[
point pts[];
point sample;
pts[1] := point(0, 0);
pts[2] := point(1, 1);
sample := pts[1];
draw sample -- pts[2];
]], function(eligo)
    aserti_enhavon(eligo, "pair pts[];", "point array declaration")
    aserti_enhavon(eligo, "pts[1] := (0, 0);", "point array assignment")
end)

sukcesas("color-array", [[
color palette[];
color shade;
palette[1] := red;
palette[2] := blue;
shade := palette[1];
draw fullcircle withcolor shade;
]], function(eligo)
    aserti_enhavon(eligo, "color palette[];", "color array declaration")
    aserti_enhavon(eligo, "palette[1] := red;", "color array assignment")
end)

sukcesas("path-pen-array", [[
path routes[];
pen strokes[];
routes[1] := point(0, 0) -- point(10, 0);
strokes[1] := pencircle scaled 1pt;
draw routes[1] withpen strokes[1];
]], function(eligo)
    aserti_enhavon(eligo, "path routes[];", "path array declaration")
    aserti_enhavon(eligo, "pen strokes[];", "pen array declaration")
    aserti_enhavon(eligo, "draw routes[1] withpen strokes[1];", "path pen array draw")
end)

sukcesas("closedpath-array-fill", [[
closedpath shapes[];
shapes[1] := fullcircle;
fill shapes[1];
]], function(eligo)
    aserti_enhavon(eligo, "path shapes[];", "closedpath array erasure")
    aserti_enhavon(eligo, "fill shapes[1];", "closedpath array fill")
end)

sukcesas("length-array", [[
length widths[];
widths[1] := 1cm;
draw point(0, 0) -- point(10, 0) withpen pencircle scaled widths[1];
]], function(eligo)
    aserti_enhavon(eligo, "numeric widths[];", "length array erasure")
end)

sukcesas("array-remaining-types", [[
vector dirs[];
angle turns[];
boolean flags[];
string names[];
transform ts[];
picture stamps[];
dirs[1] := vector(1, 0);
turns[1] := 90deg;
flags[1] := true;
names[1] := "a";
ts[1] := identity;
stamps[1] := image(
  fill fullcircle;
);
]], function(eligo)
    aserti_enhavon(eligo, "pair dirs[];", "vector array erasure")
    aserti_enhavon(eligo, "numeric turns[];", "angle array erasure")
    aserti_enhavon(eligo, "boolean flags[];", "boolean array")
    aserti_enhavon(eligo, "string names[];", "string array")
    aserti_enhavon(eligo, "transform ts[];", "transform array")
    aserti_enhavon(eligo, "picture stamps[];", "picture array")
end)

sukcesas("path-array-closedpath-element", [[
path routes[];
routes[1] := fullcircle;
draw routes[1];
]], function(eligo)
    aserti_enhavon(eligo, "routes[1] := fullcircle;", "closedpath assignable to path array")
end)

malsukcesas("closedpath-array-open-path", [[
closedpath shapes[];
shapes[1] := point(0, 0) -- point(1, 0);
]], "cannot assign Path to ClosedPath", 11)

malsukcesas("fill-path-array-element", [[
path routes[];
routes[1] := point(0, 0) -- point(1, 0);
fill routes[1];
]], "fill requires ClosedPath, got Path", 12)

malsukcesas("fill-withpen-non-pen", [[
closedpath shape;
path route;
shape := fullcircle;
route := point(0, 0) -- point(1, 0);
fill shape withpen route;
]], "withpen requires Pen, got Path", 14)

sukcesas("fill-withpen", [[
closedpath shape;
pen stroke;
shape := fullcircle;
stroke := pencircle scaled 1pt;
fill shape withpen stroke withcolor darkgreen;
]], function(eligo)
    aserti_enhavon(eligo, "fill shape withpen stroke withcolor darkgreen;", "typed fill withpen")
end)

malsukcesas("drawarrow-withpen-path", [[
path route;
route := point(0, 0) -- point(1, 0);
drawarrow route withpen route;
]], "withpen requires Pen, got Path")

malsukcesas("drawarrow-withpen-twice", [[
path route;
pen stroke;
route := point(0, 0) -- point(1, 0);
stroke := pencircle;
drawarrow route withpen stroke withpen stroke;
]], "withpen may appear at most once")

malsukcesas("invalid-transparency", [[
closedpath shape;
shape := fullcircle;
fill shape withtransparency(1pt, 0.5);
]], "withtransparency mix mode requires Scalar or a known name, got Length", 12)

malsukcesas("transparency-arity", [[
path route;
route := point(0, 0) -- point(1, 1);
draw route withtransparency(1);
]], "expected ',' in withtransparency", 12)

malsukcesas("duplicate-transparency", [[
closedpath shape;
shape := fullcircle;
fill shape withtransparency(1, 0.5) withtransparency(1, 0.25);
]], "withtransparency may appear at most once", 12)

malsukcesas("transparency-point", [[
point A;
path route;
A := point(0, 0);
route := A -- point(1, 1);
draw route withtransparency(A, 0.5);
]], "withtransparency mix mode requires Scalar or a known name, got Point", 14)

sukcesas("transparency-mix-name", [[
path route;
closedpath shape;
route := point(0, 0) -- point(1, 1);
shape := fullcircle;
draw route withtransparency("normal", 0.5);
fill shape withtransparency("multiply", 0.4);
]], function(eligo)
    aserti_enhavon(eligo, 'draw route withtransparency("normal", 0.5);', "named mix mode")
    aserti_enhavon(eligo, 'fill shape withtransparency("multiply", 0.4);', "multiply mix mode")
end)

malsukcesas("unknown-mix-mode", [[
path route;
route := point(0, 0) -- point(1, 1);
draw route withtransparency("glow", 0.5);
]], "unknown mix mode \"glow\"", 12)

malsukcesas("string-elsewhere", [[
color ink;
ink := "normal";
]], "cannot assign String to Color", 11)

malsukcesas("string-equation", [[
string text;
text = "value";
]], "String does not support '=' equations; use ':=' for assignment", 11)

malsukcesas("string-constructor", [[
string text;
text := string(1, 2);
]], "string is not a constructor", 11)

malsukcesas("concat-non-string", [[
string text;
text := "value" & 1;
]], "String & Scalar is undefined", 11)

malsukcesas("decimal-length", [[
string text;
length width;
width := 1cm;
text := decimal width;
]], "decimal requires Scalar, got Length", 13)

malsukcesas("textext-non-string", [[
picture glyph;
glyph := textext(1);
]], "textext argument 1 requires String, got Scalar", 11)

malsukcesas("thelabel-non-point", [[
picture glyph;
vector offset;
offset := vector(1, 2);
glyph := thelabel("x", offset);
]], "thelabel argument 2 requires Point, got Vector", 13)

malsukcesas("positioned-thelabel-non-point", [[
picture glyph;
vector offset;
offset := vector(1, 2);
glyph := thelabel.top("x", offset);
]], "thelabel.top argument 2 requires Point, got Vector", 13)

malsukcesas("label-is-statement", [[
picture glyph;
glyph := label("x", point(0, 0));
]], "label is a statement macro", 11)

malsukcesas("mix-mode-opacity-length", [[
path route;
route := point(0, 0) -- point(1, 1);
draw route withtransparency("normal", 1pt);
]], "withtransparency opacity requires Scalar, got Length", 12)

sukcesas("draw-dashed", [[
path route;
pen stroke;
route := point(0, 0) -- point(10, 0);
stroke := pencircle scaled 1pt;
draw route dashed evenly withpen stroke;
draw route dashed withdots scaled 1.1 withcolor darkgreen;
draw route dashed dashpattern(on 3mm off 2mm) scaled 0.8 withpen stroke withcolor darkred;
]], function(eligo)
    aserti_enhavon(eligo, "draw route dashed evenly withpen stroke;", "dashed evenly")
    aserti_enhavon(eligo, "draw route dashed withdots scaled 1.1 withcolor darkgreen;", "scaled withdots")
    aserti_enhavon(eligo,
        "draw route dashed dashpattern(on 3mm off 2mm) scaled 0.8 withpen stroke withcolor darkred;",
        "scaled dashpattern")
end)

sukcesas("fill-drawarrow-dashed-opacity", [[
closedpath shape;
path route;
shape := fullcircle scaled 1cm;
route := point(0, 0) -- point(10, 0);
fill shape dashed evenly withcolor darkgreen withopacity 0.5;
drawarrow route dashed withdots withopacity (1, 0.4);
]], function(eligo)
    aserti_enhavon(eligo, "fill shape dashed evenly withcolor darkgreen withopacity 0.5;", "fill dashed opacity")
    aserti_enhavon(eligo, "drawarrow route dashed withdots withopacity (1, 0.4);", "drawarrow dashed opacity pair")
end)

sukcesas("draw-withopacity", [[
path route;
picture badge;
route := point(0, 0) -- point(10, 0);
badge := image(fill fullcircle scaled 5mm withcolor darkred;);
draw route withopacity 0.5;
draw badge withopacity (1, 0.25);
]], function(eligo)
    aserti_enhavon(eligo, "draw route withopacity 0.5;", "draw scalar opacity")
    aserti_enhavon(eligo, "draw badge withopacity (1, 0.25);", "draw picture opacity pair")
end)

malsukcesas("dashed-twice", [[
path route;
route := point(0, 0) -- point(1, 1);
draw route dashed evenly dashed withdots;
]], "dashed may appear at most once", 12)

malsukcesas("dashed-invalid-pattern", [[
path route;
route := point(0, 0) -- point(1, 1);
draw route dashed route;
]], "dashed requires evenly, withdots, or dashpattern(...)", 12)

malsukcesas("dashpattern-missing-off", [[
path route;
route := point(0, 0) -- point(1, 1);
draw route dashed dashpattern(on 3mm);
]], "expected off in dashpattern", 12)

malsukcesas("dashpattern-point-value", [[
path route;
route := point(0, 0) -- point(1, 1);
draw route dashed dashpattern(on 1 off point(0, 0));
]], "dashpattern off requires Scalar or Length, got Point", 12)

malsukcesas("dashpattern-length-scale", [[
path route;
route := point(0, 0) -- point(1, 1);
draw route dashed withdots scaled 1pt;
]], "DashPattern scaled Length is undefined", 12)

malsukcesas("withopacity-invalid", [[
path route;
route := point(0, 0) -- point(1, 1);
draw route withopacity darkred;
]], "withopacity requires Scalar or (Scalar, Scalar), got Color", 12)

malsukcesas("withopacity-withtransparency", [[
path route;
route := point(0, 0) -- point(1, 1);
draw route withopacity 0.5 withtransparency(1, 0.5);
]], "withtransparency and withopacity may not be combined", 12)

malsukcesas("path-dir-cycle", [[
path route;
closedpath outline;
route := point(0, 0) -- point(10, 0);
outline := route -- point(10, 10) -- {dir 90deg} cycle;
]], "direction before cycle is invalid; put it on the preceding knot")

sukcesas("forever-exitif", [[
scalar count;
count := 0;
forever:
  count := count + 1;
  exitif count = 3;
endfor;
]], function(eligo)
    aserti_enhavon(eligo, "forever:", "forever loop")
    aserti_enhavon(eligo, "exitif count = 3;", "exitif in forever")
end)

sukcesas("for-exitif", [[
scalar count;
count := 0;
for i = 1 upto 10:
  count := count + 1;
  exitif count = 3;
endfor;
]], function(eligo)
    aserti_enhavon(eligo, "exitif count = 3;", "exitif in for")
end)

sukcesas("forsuffixes-shift", [[
path route;
path curve;
vector offset;
route := point(0, 0) -- point(10, 0);
curve := point(0, 5) -- point(10, 5);
offset := vector(2, 1);
forsuffixes p = route, curve:
  p := p shifted offset;
endfor;
]], function(eligo)
    aserti_enhavon(eligo, "forsuffixes p = route, curve:", "forsuffixes header")
    aserti_enhavon(eligo, "p := p shifted offset;", "forsuffixes body")
end)

malsukcesas("forsuffixes-unknown-target", [[
path route;
route := point(0, 0) -- point(1, 0);
forsuffixes p = route, missing:
  p := p;
endfor;
]], "undeclared identifier missing", 12)

malsukcesas("exitif-outside-loop", [[
exitif true;
]], "unexpected 'exitif' outside typed loop", 10)

malsukcesas("invalid-def-argument", [[
def connect(expr point a, point b) : path =
  a -- b
enddef;
path route;
vector v;
route := connect(v, v);
]], "connect argument 1 requires Point, got Vector", 15)

malsukcesas("invalid-def-body", [[
point A;
def displace(expr point a, vector v) : point =
  v
enddef;
A := displace(A, vector(1, 2));
]], "def displace returns Point, but body has type Vector", 11)

malsukcesas("invalid-def-arity", [[
def twice(expr scalar x) : scalar =
  2 * x
enddef;
scalar n;
n := twice(1, 2);
]], "twice expects 1 argument(s), got 2", 14)

sukcesas("external-macro-signatures", [[
extern def midpoint(expr point a, point b) : point;
extern def decorate(expr path route, color ink);
extern def home : point;
extern def finish();
untyped {
  def midpoint(expr a, b) = a + .5 * (b - a) enddef;
  def decorate(expr route, ink) = draw route withcolor ink enddef;
  def home = origin enddef;
  def finish = draw origin -- (1, 1) enddef;
}
point A, B, C;
path route;
A := point(0, 0);
B := point(10, 20);
C := midpoint(A, B);
C := home;
route := A -- C;
decorate(route, darkred);
finish();
]], function(eligo)
    if eligo:find("extern def", 1, true) then
        error("external declarations should be erased")
    end
    aserti_enhavon(eligo, "def midpoint(expr a, b)", "external implementation is preserved")
    aserti_enhavon(eligo, "C := midpoint(A, B);", "external expression call")
    aserti_enhavon(eligo, "decorate(route, darkred);", "external statement call")
    aserti_enhavon(eligo, "C := home;", "external zero-argument expression call")
    aserti_enhavon(eligo, "finish();", "external zero-argument statement call")
end)

sukcesas("extern-remains-contextual", [[
scalar extern;
extern := 1;
]], function(eligo)
    aserti_enhavon(eligo, "numeric extern;", "extern remains available as an identifier")
    aserti_enhavon(eligo, "extern := 1;", "contextual extern assignment")
end)

malsukcesas("external-expression-argument", [[
extern def midpoint(expr point a, point b) : point;
vector v;
point A;
A := midpoint(v, A);
]], "midpoint argument 1 requires Point, got Vector")

malsukcesas("external-statement-as-value", [[
extern def decorate(expr path route, color ink);
picture result;
closedpath shape;
result := decorate(shape, darkred);
]], "decorate is a statement macro")

malsukcesas("external-expression-as-statement", [[
extern def midpoint(expr point a, point b) : point;
point A, B;
midpoint(A, B);
]], "expected ':=' or '=' after expression")

malsukcesas("external-duplicate", [[
extern def home : point;
extern def home : point;
]], "duplicate declaration of home")

malsukcesas("external-name-variable", [[
point home;
extern def home : point;
]], "duplicate declaration of home")

malsukcesas("external-missing-kind", [[
extern def midpoint(expr point a, point b) =
]], "expected ':' for an expression macro or ';' for a statement macro")

malsukcesas("suffix-parameter", [[
def rename(suffix x) : point =
  origin
enddef;
]], "suffix parameters are not supported; only expr parameters are allowed", 10)

malsukcesas("text-parameter", [[
def rename(text x) : point =
  origin
enddef;
]], "text parameters are not supported; only expr parameters are allowed", 10)

malsukcesas("primary-parameter", [[
def rename(primary x) : point =
  origin
enddef;
]], "primary parameters are not supported; only expr parameters are allowed", 10)

malsukcesas("secondary-parameter", [[
def rename(secondary x) : point =
  origin
enddef;
]], "secondary parameters are not supported; only expr parameters are allowed", 10)

malsukcesas("tertiary-parameter", [[
def rename(tertiary x) : point =
  origin
enddef;
]], "tertiary parameters are not supported; only expr parameters are allowed", 10)

sukcesas("operator-defs", [[
scalar x;
length width;
primarydef scalar a avg scalar b : scalar =
  (a + b) / 2
enddef;
primarydef length a avg length b : length =
  (a + b) / 2
enddef;
secondarydef scalar a mid scalar b : scalar =
  (a + b) / 2
enddef;
tertiarydef scalar a mix scalar b : scalar =
  (a + b) / 2
enddef;
x := 1 avg 3;
x := 1 + 2 avg 6;
width := 2pt avg 6pt;
x := 1 + 2 mid 6;
x := 1 * 2 mix 6;
]], function(eligo)
    aserti_enhavon(eligo, "primarydef  a avg  b  =", "primarydef erasure")
    aserti_enhavon(eligo, "secondarydef  a mid  b  =", "secondarydef erasure")
    aserti_enhavon(eligo, "tertiarydef  a mix  b  =", "tertiarydef erasure")
    aserti_enhavon(eligo, "x := 1 avg 3;", "primary infix")
    aserti_enhavon(eligo, "x := 1 + 2 avg 6;", "primary tighter than plus")
    aserti_enhavon(eligo, "width := 2pt avg 6pt;", "overloaded length avg")
    aserti_enhavon(eligo, "x := 1 + 2 mid 6;", "secondary infix")
    aserti_enhavon(eligo, "x := 1 * 2 mix 6;", "tertiary infix")
end)

sukcesas("operator-precedence", [[
scalar x;
length width;
primarydef scalar a avg scalar b : scalar =
  (a + b) / 2
enddef;
secondarydef scalar a mid length b : scalar =
  a
enddef;
tertiarydef scalar a mix length b : scalar =
  a
enddef;
width := 2pt * 3 avg 6;
x := 1 mid 2pt mid 3pt;
x := 1 mix 2pt mix 3pt;
]], function(eligo)
    aserti_enhavon(eligo, "width := 2pt * 3 avg 6;", "primary tighter than times")
    aserti_enhavon(eligo, "x := 1 mid 2pt mid 3pt;", "secondary left assoc")
    aserti_enhavon(eligo, "x := 1 mix 2pt mix 3pt;", "tertiary left assoc")
end)

malsukcesas("primary-looser-than-scaled", [[
primarydef scalar a avg scalar b : scalar =
  (a + b) / 2
enddef;
closedpath shape;
shape := fullcircle scaled 2 avg 3;
]], "ClosedPath avg Scalar is undefined", 14)

malsukcesas("operator-type-mismatch", [[
primarydef scalar a avg scalar b : scalar =
  (a + b) / 2
enddef;
point A;
A := point(0, 0) avg 1;
]], "Point avg Scalar is undefined", 14)

malsukcesas("operator-as-value", [[
primarydef scalar a avg scalar b : scalar =
  (a + b) / 2
enddef;
scalar x;
x := avg;
]], "avg is an operator", 14)

malsukcesas("operator-as-call", [[
primarydef scalar a avg scalar b : scalar =
  (a + b) / 2
enddef;
scalar x;
x := avg(1, 3);
]], "avg is an operator", 14)

malsukcesas("duplicate-operator-level", [[
primarydef scalar a avg scalar b : scalar =
  (a + b) / 2
enddef;
secondarydef scalar a avg scalar b : scalar =
  (a + b) / 2
enddef;
]], "avg is already a primary operator", 13)

malsukcesas("operator-missing-return-type", [[
primarydef scalar a avg scalar b =
  (a + b) / 2
enddef;
]], "expected ':' before return type", 10)

malsukcesas("operator-name-variable", [[
scalar avg;
primarydef scalar a avg scalar b : scalar =
  (a + b) / 2
enddef;
]], "duplicate declaration of avg", 11)

malsukcesas("operator-name-function", [[
def avg(expr scalar x) : scalar =
  x
enddef;
primarydef scalar a avg scalar b : scalar =
  (a + b) / 2
enddef;
]], "duplicate declaration of avg", 13)

malsukcesas("variable-name-operator", [[
primarydef scalar a avg scalar b : scalar =
  (a + b) / 2
enddef;
scalar avg;
]], "duplicate declaration of avg", 13)

malsukcesas("function-name-operator", [[
primarydef scalar a avg scalar b : scalar =
  (a + b) / 2
enddef;
def avg(expr scalar x) : scalar =
  x
enddef;
]], "duplicate declaration of avg", 13)

sukcesas("zero-arg-macros", [[
point A;
closedpath shape;
def origin : point = point(0, 0) enddef;
def box() : closedpath = unitsquare enddef;
def mark =
  fill shape;
enddef;
def finish() =
  draw shape;
enddef;
vardef center : point =
  point(5, 5)
enddef;
A := origin;
A := origin();
shape := box();
A := center;
mark;
finish();
]], function(eligo)
    aserti_enhavon(eligo, "def origin  =", "paren-less expr def")
    aserti_enhavon(eligo, "def box()  =", "empty paren expr def")
    aserti_enhavon(eligo, "A := origin;", "bare zero-arg call")
    aserti_enhavon(eligo, "A := origin();", "empty paren call")
    aserti_enhavon(eligo, "shape := box();", "empty paren closedpath")
    aserti_enhavon(eligo, "A := center;", "bare vardef call")
    aserti_enhavon(eligo, "mark;", "bare statement call")
    aserti_enhavon(eligo, "finish();", "empty paren statement call")
end)

malsukcesas("zero-arg-extra", [[
def origin : point = point(0, 0) enddef;
point A;
A := origin(1);
]], "origin expects 0 argument(s), got 1", 12)

malsukcesas("bare-call-with-args", [[
def twice(expr scalar x) : scalar =
  2 * x
enddef;
scalar n;
n := twice;
]], "twice is a function and must be called", 14)

sukcesas("typed-vardef", [[
point A, B;
vardef offset(expr point p, vector v) : point =
  p + v
enddef;
A := point(0, 0);
B := offset(A, vector(1, 2));
]], function(eligo)
    aserti_enhavon(eligo, "vardef offset(expr  p,  v)  =", "vardef erasure")
    aserti_enhavon(eligo, "B := offset(A, (1, 2));", "vardef call")
end)

sukcesas("vardef-body", [[
point A, B;
vardef offset(expr point p, vector v) : point =
  point q;
  q := p + v;
  q
enddef;
A := point(0, 0);
B := offset(A, vector(3, 4));
]], function(eligo)
    aserti_enhavon(eligo, "pair q;", "vardef local declaration")
    aserti_enhavon(eligo, "q := p + v;", "vardef local assignment")
    aserti_enhavon(eligo, "  q\nenddef;", "vardef return expression")
end)

malsukcesas("invalid-vardef-body", [[
point A;
vardef displace(expr point a, vector v) : point =
  v
enddef;
A := displace(A, vector(1, 2));
]], "vardef displace returns Point, but body has type Vector", 11)

malsukcesas("statement-macro-as-value", [[
def mark(expr closedpath shape) =
  fill shape;
enddef;
path route;
route := mark(fullcircle);
]], "mark is a statement macro", 14)

malsukcesas("expr-macro-as-statement", [[
def origin : point = point(0, 0) enddef;
origin;
]], "expected ':=' or '=' after expression", 11)

malsukcesas("vardef-as-statement", [[
vardef center : point =
  point(5, 5)
enddef;
center;
]], "expected ':=' or '=' after expression", 13)

malsukcesas("invalid-statement-macro-argument", [[
def mark(expr closedpath shape) =
  fill shape;
enddef;
point A;
A := point(0, 0);
mark(A);
]], "mark argument 1 requires ClosedPath, got Point", 15)

malsukcesas("fill-path-parameter", [[
def mark(expr path shape) =
  fill shape;
enddef;
]], "fill requires ClosedPath, got Path", 11)

malsukcesas("assign-path-to-closedpath", [[
path route;
closedpath ring;
route := point(0, 0) -- point(1, 1);
ring := route;
]], "cannot assign Path to ClosedPath", 13)

malsukcesas("fill-open-path", [[
path route;
route := point(0, 0) -- point(1, 1);
fill route;
]], "fill requires ClosedPath, got Path", 12)

malsukcesas("fill-after-widening", [[
path shape;
shape := fullcircle;
fill shape;
]], "fill requires ClosedPath, got Path", 12)

malsukcesas("equation-mismatch", [[
point A;
vector v;
A = v;
]], "cannot equate Point and Vector", 12)

malsukcesas("assignment-to-expression", [[
point A, B;
vector v;
A := point(0, 0);
v := vector(1, 2);
A + v := B;
]], "assignment target must be an identifier", 14)

malsukcesas("invalid-boundingbox", [[
vector displacement;
closedpath frame;
displacement := vector(1, 1);
frame := boundingbox displacement;
]], "boundingbox requires Picture or Path, got Vector", 13)

malsukcesas("picture-constructor", [[
picture badge;
badge := picture(1, 2);
]], "picture is not a constructor", 11)

malsukcesas("invalid-pen-scale", [[
point A;
pen stroke;
stroke := pencircle scaled A;
]], "Pen scaled Point is undefined", 12)

malsukcesas("invalid-path-scale", [[
point A;
path shape;
shape := fullcircle scaled A;
]], "ClosedPath scaled Point is undefined", 12)

malsukcesas("invalid-fill", [[
point A;
A := point(0, 0);
fill A;
]], "fill requires ClosedPath, got Point", 12)

malsukcesas("invalid-drawarrow", [[
pen stroke;
stroke := pencircle;
drawarrow stroke;
]], "drawarrow requires Path, got Pen", 12)

malsukcesas("invalid-vector-transform", [[
vector v;
transform placement;
v := vector(1, 2);
placement := identity shifted vector(5, 10);
v := v transformed placement;
]], "Vector transformed Transform is undefined", 14)

malsukcesas("invalid-transform-shift", [[
point A;
transform placement;
A := point(1, 2);
placement := identity shifted A;
]], "Transform shifted Point is undefined", 13)

malsukcesas("invalid-length-add", [[
length width;
width := 1cm + 2;
]], "Length + Scalar is undefined", 11)

sukcesas("mixed-coordinate-point-constructor", [[
point A;
A := point(1cm, 0);
]], function(eligo)
    aserti_enhavon(eligo, "A := (1cm, 0);", "mixed point constructor erasure")
end)

malsukcesas("scalar-rotation", [[
path shape;
shape := fullcircle rotated 30;
]], "ClosedPath rotated Scalar is undefined", 11)

malsukcesas("duplicate", [[
point A;
vector A;
]], "duplicate declaration of A", 11)

malsukcesas("japanese-identifier-type-error", [[
point 原点;
vector 移動量;
原点 := point(0, 0);
移動量 := 原点 + 原点;
]], "Point + Point is undefined", 13, 11)

sukcesas("numeric-suffix-japanese", [[
point 点1, 点2;
点1 := point(0, 0);
点2 := 点1 + vector(1, 0);
draw 点1 -- 点2;
]], function(eligo)
    aserti_enhavon(eligo, "pair 点[], 点[];", "japanese numeric suffix")
    aserti_enhavon(eligo, "点2 := 点1 + (1, 0);", "japanese numeric suffix use")
end)

malsukcesas("unterminated-untyped", [[
untyped {
  draw origin;
]], "unterminated untyped block", 10)

-- File inclusions preserve the erased source and reject failed reads before emission.
do
    local calls = { }
    context = {
        startMPinclusions = function(options)
            aserti_egalon(options[1], "+", "append file inclusions")
            calls[#calls + 1] = "start"
        end,
        verbatim = function(source) calls[#calls + 1] = source end,
        stopMPinclusions = function() calls[#calls + 1] = "stop" end,
    }
    katametafun.process_file("tests/fixtures/katametafun-file-a.mp")
    aserti_egalon(calls[1], "start", "file inclusion start")
    aserti_enhavon(calls[2], "pair fileA;", "file type erasure")
    aserti_egalon(calls[3], "stop", "file inclusion stop")
    for _, filename in ipairs {
        "tests/fixtures/katametafun-cli-invalid.型.mp",
        "tests/fixtures/nonexistent-file.mp",
    } do
        local ok, problem = pcall(katametafun.process_file, filename)
        aserti_egalon(ok, false, "invalid file rejected")
        aserti_enhavon(problem, filename .. ":", "original filename diagnostic")
        aserti_egalon(#calls, 3, "failed file must not emit inclusions")
    end
    context = nil
    provoj = provoj + 3
end

io.write(string.format("ok: %d typed MetaFun unit tests passed\n", provoj))
