local katametafun = dofile(
    "texmf/tex/context/third/katametafun/t-katametafun.lua"
)

local ekzemploj = {
    "examples/type-errors/01-point-plus-point.tex",
    "examples/type-errors/02-fill-open-path.tex",
    "examples/type-errors/03-length-plus-scalar.tex",
    "examples/type-errors/04-mixed-color-models.tex",
    "examples/type-errors/05-rotate-by-scalar.tex",
    "examples/type-errors/06-extern-argument-type.tex",
    "examples/type-errors/07-unchecked-result-type.tex",
    "examples/type-errors/08-path-query-parameter.tex",
    "examples/type-errors/09-compare-different-dimensions.tex",
    "examples/type-errors/10-if-non-boolean.tex",
    "examples/type-errors/11-if-expression-branch-types.tex",
    "examples/type-errors/12-for-non-scalar-range.tex",
    "examples/type-errors/13-for-expression-non-path-fragment.tex",
    "examples/type-errors/14-if-sign-fragment-point.tex",
    "examples/type-errors/15-raw-pair-mixed-coordinates.tex",
    "examples/type-errors/16-for-expression-tension-on-straight.tex",
    "examples/type-errors/17-drawarrow-withpen-path.tex",
    "examples/type-errors/18-dashed-invalid-pattern.tex",
    "examples/type-errors/19-withopacity-withtransparency.tex",
    "examples/type-errors/20-undeclared-dotted-name.tex",
    "examples/type-errors/21-array-2d-missing-index.tex",
    "examples/type-errors/22-fill-path-array.tex",
}

-- ファイル全体を読む
local function legi_dosieron(vojo)
    local dosiero, malferma_eraro = io.open(vojo, "rb")
    if not dosiero then
        error(string.format("cannot open %s: %s", vojo, malferma_eraro), 0)
    end
    local enhavo = dosiero:read("*a")
    dosiero:close()
    return enhavo
end

for _, vojo in ipairs(ekzemploj) do
    local enhavo = legi_dosieron(vojo)
    local atendita = enhavo:match(
        "^%% katametafun%-error: ([^\r\n]+)"
    )
    if not atendita then
        error(vojo .. ": missing katametafun-error header", 0)
    end

    local korpa_komenco = enhavo:match("\\startMPt[^\n]*\n()")
    local korpa_fino = korpa_komenco
        and enhavo:find("\\stopMPt", korpa_komenco, true)
    if not korpa_komenco or not korpa_fino then
        error(vojo .. ": missing startMPt/stopMPt block", 0)
    end

    local prefikso = enhavo:sub(1, korpa_komenco - 1)
    local _, linifeoj = prefikso:gsub("\n", "")
    local fonto = enhavo:sub(korpa_komenco, korpa_fino - 1)
    local eligo, problemo = katametafun.transform(fonto, {
        ["filename"] = vojo,
        ["base_line"] = linifeoj + 1,
    })

    if eligo then
        error(vojo .. ": unexpectedly passed type checking", 0)
    end
    if problemo["message"] ~= atendita then
        error(string.format(
            "%s: diagnostic changed\nexpected: %s\nactual:   %s",
            vojo,
            atendita,
            problemo["message"]
        ), 0)
    end
end

io.write(string.format(
    "ok: %d typed MetaFun error examples rejected as expected\n",
    #ekzemploj
))
