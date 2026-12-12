-- Internaj identigiloj estas en Esperanto (x-sistemo: cx gx hx jx sx ux).
-- 内部識別子はエスペラント（x-システム: cx gx hx jx sx ux）である。
-- 公開 API と診断フィールド名は英語のままである。

if not modules then modules = { } end

modules["t-katametafun"] = {
    ["version"] = "1.0.0",
    ["comment"] = "A minimal typed layer for MetaFun",
}

local katametafun = { }
local raporti = logs and logs.reporter and logs.reporter("katametafun") or nil

-- 型のマスター表（キーワード・内部名・消去先・漢語・エスペラント別名）
local tipaj_difinoj = {
    { sxlosilvorto = "scalar", interna = "Scalar", forvisxita = "numeric", kasxnomoj = { "量型", "skalaro" } },
    { sxlosilvorto = "point", interna = "Point", forvisxita = "pair", kasxnomoj = { "点型", "punkto" } },
    { sxlosilvorto = "vector", interna = "Vector", forvisxita = "pair", kasxnomoj = { "向量型", "vektoro" } },
    { sxlosilvorto = "path", interna = "Path", forvisxita = "path", kasxnomoj = { "経路型", "vojo" } },
    { sxlosilvorto = "closedpath", interna = "ClosedPath", forvisxita = "path", kasxnomoj = { "閉路型", "fermitavojo" } },
    { sxlosilvorto = "pen", interna = "Pen", forvisxita = "pen", kasxnomoj = { "筆型", "plumo" } },
    { sxlosilvorto = "transform", interna = "Transform", forvisxita = "transform", kasxnomoj = { "変換型", "transformo" } },
    { sxlosilvorto = "length", interna = "Length", forvisxita = "numeric", kasxnomoj = { "長型", "longo" } },
    { sxlosilvorto = "angle", interna = "Angle", forvisxita = "numeric", kasxnomoj = { "角度型", "angulo" } },
    { sxlosilvorto = "picture", interna = "Picture", forvisxita = "picture", kasxnomoj = { "図型", "bildo" } },
    { sxlosilvorto = "color", interna = "Color", forvisxita = "color", kasxnomoj = { "色型", "koloro" } },
    { sxlosilvorto = "cmykcolor", interna = "CmykColor", forvisxita = "cmykcolor", kasxnomoj = { "四色型", "cmykkoloro" } },
    { sxlosilvorto = "string", interna = "String", forvisxita = "string", kasxnomoj = { "文字列型", "cxeno" } },
    { sxlosilvorto = "boolean", interna = "Boolean", forvisxita = "boolean", kasxnomoj = { "真偽型", "bulea" } },
}

-- 宣言キーワードと内部型・消去先の対応表を作る
local function konstrui_deklarajn_mapojn(difinoj)
    local internaj = { }
    local deklaraj_tipoj = { }
    local forvisxitaj_deklaroj = { }

    for _, difino in ipairs(difinoj) do
        internaj[difino.interna] = difino.interna
        deklaraj_tipoj[difino.sxlosilvorto] = difino.interna
        forvisxitaj_deklaroj[difino.sxlosilvorto] = difino.forvisxita
        for _, kasxnomo in ipairs(difino.kasxnomoj) do
            deklaraj_tipoj[kasxnomo] = difino.interna
            forvisxitaj_deklaroj[kasxnomo] = difino.forvisxita
        end
    end

    return internaj, deklaraj_tipoj, forvisxitaj_deklaroj
end

local internaj_tipoj, deklaraj_tipoj, forvisxitaj_deklaroj =
    konstrui_deklarajn_mapojn(tipaj_difinoj)

local TIPO_SKALARO = internaj_tipoj["Scalar"]
local TIPO_PUNKTO = internaj_tipoj["Point"]
local TIPO_VEKTORO = internaj_tipoj["Vector"]
local TIPO_VOJO = internaj_tipoj["Path"]
local TIPO_FERMITA_VOJO = internaj_tipoj["ClosedPath"]
local TIPO_PLUMO = internaj_tipoj["Pen"]
local TIPO_TRANSFORMO = internaj_tipoj["Transform"]
local TIPO_LONGO = internaj_tipoj["Length"]
local TIPO_ANGULO = internaj_tipoj["Angle"]
local TIPO_BILDO = internaj_tipoj["Picture"]
local TIPO_KOLORO = internaj_tipoj["Color"]
local TIPO_CMYK_KOLORO = internaj_tipoj["CmykColor"]
local TIPO_CXENO = internaj_tipoj["String"]
local TIPO_BULEA = internaj_tipoj["Boolean"]
local TIPO_STREKOMOTIVO = "DashPattern"

-- 組み込み色名
local enkonstruitaj_koloroj = {
    ["red"] = true,
    ["green"] = true,
    ["blue"] = true,
    ["white"] = true,
    ["black"] = true,
    ["darkred"] = true,
    ["darkgreen"] = true,
}

-- 二項演算の結果型表
local duopaj_signaturoj = {
    ["+"] = {
        [TIPO_SKALARO .. ":" .. TIPO_SKALARO] = TIPO_SKALARO,
        [TIPO_LONGO .. ":" .. TIPO_LONGO] = TIPO_LONGO,
        [TIPO_ANGULO  .. ":" .. TIPO_ANGULO ] = TIPO_ANGULO,
        [TIPO_VEKTORO .. ":" .. TIPO_VEKTORO] = TIPO_VEKTORO,
        [TIPO_PUNKTO  .. ":" .. TIPO_VEKTORO] = TIPO_PUNKTO,
        [TIPO_VEKTORO .. ":" .. TIPO_PUNKTO ] = TIPO_PUNKTO,
        [TIPO_KOLORO .. ":" .. TIPO_KOLORO] = TIPO_KOLORO,
        [TIPO_CMYK_KOLORO .. ":" .. TIPO_CMYK_KOLORO] = TIPO_CMYK_KOLORO,
    },
    ["-"] = {
        [TIPO_SKALARO .. ":" .. TIPO_SKALARO] = TIPO_SKALARO,
        [TIPO_LONGO .. ":" .. TIPO_LONGO] = TIPO_LONGO,
        [TIPO_ANGULO  .. ":" .. TIPO_ANGULO ] = TIPO_ANGULO,
        [TIPO_VEKTORO .. ":" .. TIPO_VEKTORO] = TIPO_VEKTORO,
        [TIPO_PUNKTO  .. ":" .. TIPO_PUNKTO ] = TIPO_VEKTORO,
        [TIPO_PUNKTO  .. ":" .. TIPO_VEKTORO] = TIPO_PUNKTO,
        [TIPO_KOLORO .. ":" .. TIPO_KOLORO] = TIPO_KOLORO,
        [TIPO_CMYK_KOLORO .. ":" .. TIPO_CMYK_KOLORO] = TIPO_CMYK_KOLORO,
    },
    ["*"] = {
        [TIPO_SKALARO .. ":" .. TIPO_SKALARO] = TIPO_SKALARO,
        [TIPO_SKALARO .. ":" .. TIPO_LONGO] = TIPO_LONGO,
        [TIPO_LONGO .. ":" .. TIPO_SKALARO] = TIPO_LONGO,
        [TIPO_SKALARO .. ":" .. TIPO_ANGULO ] = TIPO_ANGULO,
        [TIPO_ANGULO  .. ":" .. TIPO_SKALARO] = TIPO_ANGULO,
        [TIPO_SKALARO .. ":" .. TIPO_KOLORO] = TIPO_KOLORO,
        [TIPO_KOLORO .. ":" .. TIPO_SKALARO] = TIPO_KOLORO,
        [TIPO_SKALARO .. ":" .. TIPO_CMYK_KOLORO] = TIPO_CMYK_KOLORO,
        [TIPO_CMYK_KOLORO .. ":" .. TIPO_SKALARO] = TIPO_CMYK_KOLORO,
    },
    ["/"] = {
        [TIPO_SKALARO .. ":" .. TIPO_SKALARO] = TIPO_SKALARO,
        [TIPO_LONGO .. ":" .. TIPO_SKALARO] = TIPO_LONGO,
        [TIPO_LONGO .. ":" .. TIPO_LONGO] = TIPO_SKALARO,
        [TIPO_ANGULO  .. ":" .. TIPO_SKALARO] = TIPO_ANGULO,
        [TIPO_ANGULO  .. ":" .. TIPO_ANGULO ] = TIPO_SKALARO,
        [TIPO_KOLORO .. ":" .. TIPO_SKALARO] = TIPO_KOLORO,
        [TIPO_CMYK_KOLORO .. ":" .. TIPO_SKALARO] = TIPO_CMYK_KOLORO,
    },
    ["&"] = {
        [TIPO_CXENO .. ":" .. TIPO_CXENO] = TIPO_CXENO,
    },
    ["and"] = {
        [TIPO_BULEA .. ":" .. TIPO_BULEA] = TIPO_BULEA,
    },
    ["or"] = {
        [TIPO_BULEA .. ":" .. TIPO_BULEA] = TIPO_BULEA,
    },
}

-- 二項演算の available 行
local disponeblaj_signaturoj = {
    ["+"] = {
        "Scalar + Scalar -> Scalar",
        "Length + Length -> Length",
        "Angle + Angle -> Angle",
        "Vector + Vector -> Vector",
        "Point + Vector -> Point",
        "Vector + Point -> Point",
        "Color + Color -> Color",
        "CmykColor + CmykColor -> CmykColor",
    },
    ["-"] = {
        "Scalar - Scalar -> Scalar",
        "Length - Length -> Length",
        "Angle - Angle -> Angle",
        "Vector - Vector -> Vector",
        "Point - Point -> Vector",
        "Point - Vector -> Point",
        "Color - Color -> Color",
        "CmykColor - CmykColor -> CmykColor",
    },
    ["*"] = {
        "Scalar * Scalar -> Scalar",
        "Scalar * Length -> Length",
        "Length * Scalar -> Length",
        "Scalar * Angle -> Angle",
        "Angle * Scalar -> Angle",
        "Scalar * Color -> Color",
        "Color * Scalar -> Color",
        "Scalar * CmykColor -> CmykColor",
        "CmykColor * Scalar -> CmykColor",
    },
    ["/"] = {
        "Scalar / Scalar -> Scalar",
        "Length / Scalar -> Length",
        "Length / Length -> Scalar",
        "Angle / Scalar -> Angle",
        "Angle / Angle -> Scalar",
        "Color / Scalar -> Color",
        "CmykColor / Scalar -> CmykColor",
    },
    ["&"] = {
        "String & String -> String",
    },
    ["and"] = {
        "Boolean and Boolean -> Boolean",
    },
    ["or"] = {
        "Boolean or Boolean -> Boolean",
    },
}

local rilataj_signaturoj = { }
local disponeblaj_rilataj_signaturoj = { }

for _, simbolo in ipairs({ "<", "<=", ">", ">=", "=", "<>" }) do
    rilataj_signaturoj[simbolo] = {
        [TIPO_SKALARO .. ":" .. TIPO_SKALARO] = TIPO_BULEA,
        [TIPO_LONGO .. ":" .. TIPO_LONGO] = TIPO_BULEA,
        [TIPO_ANGULO .. ":" .. TIPO_ANGULO] = TIPO_BULEA,
    }
    disponeblaj_rilataj_signaturoj[simbolo] = {
        "Scalar " .. simbolo .. " Scalar -> Boolean",
        "Length " .. simbolo .. " Length -> Boolean",
        "Angle " .. simbolo .. " Angle -> Boolean",
    }
end

rilataj_signaturoj["="][TIPO_BULEA .. ":" .. TIPO_BULEA] = TIPO_BULEA
rilataj_signaturoj["<>"][TIPO_BULEA .. ":" .. TIPO_BULEA] = TIPO_BULEA
disponeblaj_rilataj_signaturoj["="][#disponeblaj_rilataj_signaturoj["="] + 1] =
    "Boolean = Boolean -> Boolean"
disponeblaj_rilataj_signaturoj["<>"][#disponeblaj_rilataj_signaturoj["<>"] + 1] =
    "Boolean <> Boolean -> Boolean"

local rilataj_specoj = {
    LESS = true,
    LESS_EQUAL = true,
    GREATER = true,
    GREATER_EQUAL = true,
    EQUALS = true,
    NOT_EQUAL = true,
}

local disponeblaj_decimalaj_signaturoj = {
    "decimal Scalar -> String",
}

local disponeblaj_odaj_signaturoj = {
    "odd Scalar -> Boolean",
}

local disponeblaj_kolorinterpolaj_signaturoj = {
    "Scalar[Color, Color] -> Color",
    "Scalar[CmykColor, CmykColor] -> CmykColor",
}

local disponeblaj_nudparaj_signaturoj = {
    "(Scalar, Scalar) -> Point",
    "(Length, Length) -> Point",
    "(Scalar, Length) -> Point",
    "(Length, Scalar) -> Point",
}

local disponeblaj_direktaj_signaturoj = {
    "{ Vector }",
    "{ curl Scalar }",
    "{ Scalar, Scalar }",
}

local disponeblaj_diraj_signaturoj = {
    "dir Angle -> Vector",
}

local disponeblaj_vojaj_kunigoj = {
    ["--"] = {
        "Point -- Point -> Path",
        "Path -- Point -> Path",
        "ClosedPath -- Point -> Path",
        "Path -- Path -> Path",
        "ClosedPath -- Path -> Path",
        "Path -- ClosedPath -> Path",
        "ClosedPath -- ClosedPath -> Path",
        "Path -- cycle -> ClosedPath",
        "ClosedPath -- cycle -> ClosedPath",
        "Path { Vector } -- cycle -> ClosedPath",
        "ClosedPath { Vector } -- cycle -> ClosedPath",
        "Point { Vector } -- Point -> Path",
    },
    [".."] = {
        "Point .. Point -> Path",
        "Path .. Point -> Path",
        "ClosedPath .. Point -> Path",
        "Path .. Path -> Path",
        "ClosedPath .. Path -> Path",
        "Path .. ClosedPath -> Path",
        "ClosedPath .. ClosedPath -> Path",
        "Path .. cycle -> ClosedPath",
        "ClosedPath .. cycle -> ClosedPath",
        "Path { Vector } .. cycle -> ClosedPath",
        "ClosedPath { Vector } .. cycle -> ClosedPath",
        "Point { Vector } .. Point -> Path",
        ".. tension Scalar ..",
        ".. tension Scalar and Scalar ..",
        ".. controls Point ..",
        ".. controls Point and Point ..",
    },
}

local skalaj_signaturoj = {
    [TIPO_PLUMO  .. ":" .. TIPO_SKALARO] = TIPO_PLUMO,
    [TIPO_VOJO .. ":" .. TIPO_SKALARO] = TIPO_VOJO,
    [TIPO_TRANSFORMO .. ":" .. TIPO_SKALARO] = TIPO_TRANSFORMO,
    [TIPO_BILDO .. ":" .. TIPO_SKALARO] = TIPO_BILDO,
    [TIPO_PLUMO  .. ":" .. TIPO_LONGO] = TIPO_PLUMO,
    [TIPO_VOJO .. ":" .. TIPO_LONGO] = TIPO_VOJO,
    [TIPO_BILDO .. ":" .. TIPO_LONGO] = TIPO_BILDO,
}

local disponeblaj_skalaj_signaturoj = {
    "Pen scaled Scalar -> Pen",
    "Path scaled Scalar -> Path",
    "ClosedPath scaled Scalar -> ClosedPath",
    "Transform scaled Scalar -> Transform",
    "Picture scaled Scalar -> Picture",
    "Pen scaled Length -> Pen",
    "Path scaled Length -> Path",
    "ClosedPath scaled Length -> ClosedPath",
    "Picture scaled Length -> Picture",
}

local sxovaj_signaturoj = {
    [TIPO_PUNKTO .. ":" .. TIPO_VEKTORO] = TIPO_PUNKTO,
    [TIPO_VOJO  .. ":" .. TIPO_VEKTORO] = TIPO_VOJO,
    [TIPO_TRANSFORMO .. ":" .. TIPO_VEKTORO] = TIPO_TRANSFORMO,
    [TIPO_BILDO .. ":" .. TIPO_VEKTORO] = TIPO_BILDO,
}

local disponeblaj_sxovaj_signaturoj = {
    "Point shifted Vector -> Point",
    "Path shifted Vector -> Path",
    "ClosedPath shifted Vector -> ClosedPath",
    "Transform shifted Vector -> Transform",
    "Picture shifted Vector -> Picture",
}

local transformaj_signaturoj = {
    [TIPO_PUNKTO .. ":" .. TIPO_TRANSFORMO] = TIPO_PUNKTO,
    [TIPO_VOJO  .. ":" .. TIPO_TRANSFORMO] = TIPO_VOJO,
    [TIPO_PLUMO   .. ":" .. TIPO_TRANSFORMO] = TIPO_PLUMO,
    [TIPO_BILDO .. ":" .. TIPO_TRANSFORMO] = TIPO_BILDO,
}

local disponeblaj_transformaj_signaturoj = {
    "Point transformed Transform -> Point",
    "Path transformed Transform -> Path",
    "ClosedPath transformed Transform -> ClosedPath",
    "Pen transformed Transform -> Pen",
    "Picture transformed Transform -> Picture",
}

local turnaj_signaturoj = {
    [TIPO_PUNKTO .. ":" .. TIPO_ANGULO] = TIPO_PUNKTO,
    [TIPO_VEKTORO .. ":" .. TIPO_ANGULO] = TIPO_VEKTORO,
    [TIPO_VOJO .. ":" .. TIPO_ANGULO] = TIPO_VOJO,
    [TIPO_PLUMO .. ":" .. TIPO_ANGULO] = TIPO_PLUMO,
    [TIPO_TRANSFORMO .. ":" .. TIPO_ANGULO] = TIPO_TRANSFORMO,
    [TIPO_BILDO .. ":" .. TIPO_ANGULO] = TIPO_BILDO,
}

local disponeblaj_turnaj_signaturoj = {
    "Point rotated Angle -> Point",
    "Vector rotated Angle -> Vector",
    "Path rotated Angle -> Path",
    "ClosedPath rotated Angle -> ClosedPath",
    "Pen rotated Angle -> Pen",
    "Transform rotated Angle -> Transform",
    "Picture rotated Angle -> Picture",
}

local aksoskalaj_signaturoj = {
    [TIPO_PLUMO .. ":" .. TIPO_SKALARO] = TIPO_PLUMO,
    [TIPO_VOJO .. ":" .. TIPO_SKALARO] = TIPO_VOJO,
    [TIPO_TRANSFORMO .. ":" .. TIPO_SKALARO] = TIPO_TRANSFORMO,
    [TIPO_BILDO .. ":" .. TIPO_SKALARO] = TIPO_BILDO,
    [TIPO_PLUMO .. ":" .. TIPO_LONGO] = TIPO_PLUMO,
    [TIPO_VOJO .. ":" .. TIPO_LONGO] = TIPO_VOJO,
    [TIPO_BILDO .. ":" .. TIPO_LONGO] = TIPO_BILDO,
}

local disponeblaj_aksoskalaj_signaturoj = {
    "Pen axis-scaled Scalar/Length -> Pen",
    "Path axis-scaled Scalar/Length -> Path",
    "ClosedPath axis-scaled Scalar/Length -> ClosedPath",
    "Transform axis-scaled Scalar -> Transform",
    "Picture axis-scaled Scalar/Length -> Picture",
}

local klinaj_signaturoj = {
    [TIPO_PLUMO .. ":" .. TIPO_SKALARO] = TIPO_PLUMO,
    [TIPO_VOJO .. ":" .. TIPO_SKALARO] = TIPO_VOJO,
    [TIPO_TRANSFORMO .. ":" .. TIPO_SKALARO] = TIPO_TRANSFORMO,
    [TIPO_BILDO .. ":" .. TIPO_SKALARO] = TIPO_BILDO,
}

local disponeblaj_klinaj_signaturoj = {
    "Pen slanted Scalar -> Pen",
    "Path slanted Scalar -> Path",
    "ClosedPath slanted Scalar -> ClosedPath",
    "Transform slanted Scalar -> Transform",
    "Picture slanted Scalar -> Picture",
}

-- 描画の available 行を一つ足す
local function aldoni_disponeblan_desegnon(rezulto, komando, celo, sufikso)
    rezulto[#rezulto + 1] = komando .. " " .. celo .. (sufikso and (" " .. sufikso) or "")
end

-- 描画コマンドの available 表を組み立てる
local function konstrui_disponeblan_desegnon(komando, specifo)
    local rezulto = { }

    for _, celo in ipairs(specifo.celoj) do
        aldoni_disponeblan_desegnon(rezulto, komando, celo)
    end

    if specifo.kunplumo then
        for _, celo in ipairs(specifo.kunplumo) do
            aldoni_disponeblan_desegnon(rezulto, komando, celo, "withpen Pen")
        end
    end

    if specifo.kunkoloro then
        for _, celo in ipairs(specifo.kunkoloro.celoj) do
            for _, koloro in ipairs(specifo.kunkoloro.koloroj) do
                aldoni_disponeblan_desegnon(rezulto, komando, celo, "withcolor " .. koloro)
            end
        end
    end

    if specifo.kunplumo_kunkoloro then
        for _, celo in ipairs(specifo.kunplumo_kunkoloro.celoj) do
            for _, koloro in ipairs(specifo.kunplumo_kunkoloro.koloroj) do
                aldoni_disponeblan_desegnon(rezulto, komando, celo,
                    "withpen Pen withcolor " .. koloro)
            end
        end
    end

    if specifo.kundiafaneco then
        for _, ero in ipairs(specifo.kundiafaneco) do
            for _, celo in ipairs(ero.celoj) do
                aldoni_disponeblan_desegnon(rezulto, komando, celo,
                    "withtransparency " .. ero.formo)
            end
        end
    end

    if specifo.kunkoloro_kundiafaneco then
        for _, celo in ipairs(specifo.kunkoloro_kundiafaneco.celoj) do
            for _, koloro in ipairs(specifo.kunkoloro_kundiafaneco.koloroj) do
                aldoni_disponeblan_desegnon(rezulto, komando, celo,
                    "withcolor " .. koloro .. " withtransparency "
                        .. specifo.kunkoloro_kundiafaneco.formo)
            end
        end
    end

    if specifo.kunplumo_kunkoloro_kundiafaneco then
        for _, celo in ipairs(specifo.kunplumo_kunkoloro_kundiafaneco.celoj) do
            for _, koloro in ipairs(specifo.kunplumo_kunkoloro_kundiafaneco.koloroj) do
                aldoni_disponeblan_desegnon(rezulto, komando, celo,
                    "withpen Pen withcolor " .. koloro .. " withtransparency "
                        .. specifo.kunplumo_kunkoloro_kundiafaneco.formo)
            end
        end
    end

    if specifo.strekita then
        for _, ero in ipairs(specifo.strekita) do
            aldoni_disponeblan_desegnon(rezulto, komando, ero.celo, "dashed " .. ero.motivo)
        end
    end

    if specifo.kunopakeco then
        for _, ero in ipairs(specifo.kunopakeco) do
            aldoni_disponeblan_desegnon(rezulto, komando, ero.celo,
                "withopacity " .. ero.formo)
        end
    end

    return rezulto
end

local desegna_disponebla_specifo = {
    celoj = { "Path", "ClosedPath", "Picture" },
    kunplumo = { "Path", "ClosedPath" },
    kunkoloro = {
        celoj = { "Path", "ClosedPath", "Picture" },
        koloroj = { "Color", "CmykColor" },
    },
    kunplumo_kunkoloro = {
        celoj = { "Path", "ClosedPath" },
        koloroj = { "Color", "CmykColor" },
    },
    kundiafaneco = {
        {
            celoj = { "Path", "ClosedPath", "Picture" },
            formo = "(Scalar, Scalar)",
        },
        {
            celoj = { "Path" },
            formo = "(\"normal\", Scalar)",
        },
    },
    kunplumo_kunkoloro_kundiafaneco = {
        celoj = { "Path", "ClosedPath" },
        koloroj = { "Color" },
        formo = "(Scalar, Scalar)",
    },
    strekita = {
        { celo = "Path", motivo = "evenly" },
        { celo = "ClosedPath", motivo = "withdots" },
        { celo = "Path", motivo = "dashpattern(on Length off Length)" },
    },
    kunopakeco = {
        { celo = "Path", formo = "Scalar" },
        { celo = "Path", formo = "(Scalar, Scalar)" },
        { celo = "Picture", formo = "Scalar" },
    },
}

local pleniga_disponebla_specifo = {
    celoj = { "ClosedPath" },
    kunkoloro = {
        celoj = { "ClosedPath" },
        koloroj = { "Color", "CmykColor" },
    },
    kundiafaneco = {
        {
            celoj = { "ClosedPath" },
            formo = "(Scalar, Scalar)",
        },
        {
            celoj = { "ClosedPath" },
            formo = "(\"normal\", Scalar)",
        },
    },
    kunkoloro_kundiafaneco = {
        celoj = { "ClosedPath" },
        koloroj = { "Color" },
        formo = "(Scalar, Scalar)",
    },
    strekita = {
        { celo = "ClosedPath", motivo = "evenly" },
    },
    kunplumo = { "ClosedPath" },
    kunopakeco = {
        { celo = "ClosedPath", formo = "Scalar" },
    },
}

local sago_disponebla_specifo = {
    celoj = { "Path", "ClosedPath" },
    kunplumo = { "Path", "ClosedPath" },
    kunkoloro = {
        celoj = { "Path", "ClosedPath" },
        koloroj = { "Color", "CmykColor" },
    },
    kunplumo_kunkoloro = {
        celoj = { "Path", "ClosedPath" },
        koloroj = { "Color", "CmykColor" },
    },
    kundiafaneco = {
        {
            celoj = { "Path", "ClosedPath" },
            formo = "(Scalar, Scalar)",
        },
        {
            celoj = { "Path" },
            formo = "(\"normal\", Scalar)",
        },
    },
    kunplumo_kunkoloro_kundiafaneco = {
        celoj = { "Path", "ClosedPath" },
        koloroj = { "Color" },
        formo = "(Scalar, Scalar)",
    },
    strekita = {
        { celo = "Path", motivo = "evenly" },
    },
    kunopakeco = {
        { celo = "ClosedPath", formo = "Scalar" },
    },
}

local disponeblaj_desegnaj_signaturoj = konstrui_disponeblan_desegnon("draw", desegna_disponebla_specifo)
local disponeblaj_plenigaj_signaturoj = konstrui_disponeblan_desegnon("fill", pleniga_disponebla_specifo)
local disponeblaj_sagaj_signaturoj = konstrui_disponeblan_desegnon("drawarrow", sago_disponebla_specifo)

local disponeblaj_strekomotivaj_signaturoj = {
    "evenly",
    "withdots",
    "dashpattern(on Scalar off Scalar)",
    "dashpattern(on Length off Length)",
    "DashPattern scaled Scalar -> DashPattern",
}

local disponeblaj_opakecaj_signaturoj = {
    "withopacity Scalar",
    "withopacity (Scalar, Scalar)",
}

local disponeblaj_cxirkauxkadraj_signaturoj = {
    "boundingbox Picture -> ClosedPath",
    "bbox Picture -> ClosedPath",
    "boundingbox Path -> ClosedPath",
    "bbox Path -> ClosedPath",
}

local disponeblaj_punkto_el_signaturoj = {
    "point Scalar of Path -> Point",
    "point Scalar of ClosedPath -> Point",
}

local disponeblaj_direkto_el_signaturoj = {
    "direction Scalar of Path -> Vector",
    "direction Scalar of ClosedPath -> Vector",
}

local disponeblaj_subvojaj_signaturoj = {
    "subpath (Scalar, Scalar) of Path -> Path",
    "subpath (Scalar, Scalar) of ClosedPath -> Path",
}

local diafanaj_miksaregximoj = {
    ["normal"] = true,
    ["multiply"] = true,
    ["screen"] = true,
    ["overlay"] = true,
    ["softlight"] = true,
    ["hardlight"] = true,
    ["colordodge"] = true,
    ["colorburn"] = true,
    ["darken"] = true,
    ["lighten"] = true,
    ["difference"] = true,
    ["exclusion"] = true,
    ["hue"] = true,
    ["saturation"] = true,
    ["color"] = true,
    ["luminosity"] = true,
}

local disponeblaj_miksaregximoj = {
    '"normal"',
    '"multiply"',
    '"screen"',
    '"overlay"',
    '"softlight"',
    '"hardlight"',
    '"colordodge"',
    '"colorburn"',
    '"darken"',
    '"lighten"',
    '"difference"',
    '"exclusion"',
    '"hue"',
    '"saturation"',
    '"color"',
    '"luminosity"',
}

-- 部分型関係かどうかを返す
local function estas_subtipo(fonto, celtipo)
    return fonto == celtipo
        or (fonto == TIPO_FERMITA_VOJO and celtipo == TIPO_VOJO)
end

-- 代入可能かどうかを返す
local function estas_asignable(fonto, celtipo)
    return estas_subtipo(fonto, celtipo)
end

-- Path または ClosedPath かどうかを返す
local function estas_voja(tipnomo)
    return estas_subtipo(tipnomo, TIPO_VOJO)
end

-- 座標ペアが Scalar / Length として妥当か
local function koordinata_paro_validas(unua_tipo, dua_tipo)
    return (unua_tipo == TIPO_SKALARO or unua_tipo == TIPO_LONGO)
        and (dua_tipo == TIPO_SKALARO or dua_tipo == TIPO_LONGO)
end

-- 前置演算子の記述子
local prefiksaj_operatoraj_reguloj = {
    DIR = {
        ["name"] = "dir",
        postulata = TIPO_ANGULO,
        postulata_nomo = "Angle",
        rezulto = TIPO_VEKTORO,
        disponeblaj = disponeblaj_diraj_signaturoj,
    },
    DECIMAL = {
        ["name"] = "decimal",
        postulata = TIPO_SKALARO,
        postulata_nomo = "Scalar",
        rezulto = TIPO_CXENO,
        disponeblaj = disponeblaj_decimalaj_signaturoj,
    },
    ODD = {
        ["name"] = "odd",
        postulata = TIPO_SKALARO,
        postulata_nomo = "Scalar",
        rezulto = TIPO_BULEA,
        disponeblaj = disponeblaj_odaj_signaturoj,
    },
    REVERSE = {
        ["name"] = "reverse",
        kontroli = function(operanda_tipo)
            return estas_voja(operanda_tipo)
        end,
        postulata_nomo = "Path",
        rezulto = "operand",
        disponeblaj = {
            "reverse Path -> Path",
            "reverse ClosedPath -> ClosedPath",
        },
    },
    ARCLENGTH = {
        ["name"] = "arclength",
        kontroli = function(operanda_tipo)
            return estas_voja(operanda_tipo)
        end,
        postulata_nomo = "Path",
        rezulto = TIPO_LONGO,
        disponeblaj = {
            "arclength Path -> Length",
            "arclength ClosedPath -> Length",
        },
    },
    UNITVECTOR = {
        ["name"] = "unitvector",
        postulata = TIPO_VEKTORO,
        postulata_nomo = "Vector",
        rezulto = TIPO_VEKTORO,
        disponeblaj = { "unitvector Vector -> Vector" },
    },
}

-- draw / fill / drawarrow の記述子
local desegnaj_komandaj_priskriboj = {
    DRAW = {
        disponeblaj = disponeblaj_desegnaj_signaturoj,
        permesi_plumon = true,
        validigi = function(esprima_tipo)
            return estas_voja(esprima_tipo) or esprima_tipo == TIPO_BILDO
        end,
        tipa_eraro = function(_, esprima_tipo)
            return string.format("draw requires Path or Picture, got %s", esprima_tipo)
        end,
    },
    FILL = {
        disponeblaj = disponeblaj_plenigaj_signaturoj,
        permesi_plumon = true,
        validigi = function(esprima_tipo)
            return esprima_tipo == TIPO_FERMITA_VOJO
        end,
        tipa_eraro = function(komando, esprima_tipo)
            return string.format("%s requires ClosedPath, got %s", komando, esprima_tipo)
        end,
    },
    DRAWARROW = {
        disponeblaj = disponeblaj_sagaj_signaturoj,
        permesi_plumon = true,
        validigi = function(esprima_tipo)
            return estas_voja(esprima_tipo)
        end,
        tipa_eraro = function(komando, esprima_tipo)
            return string.format("%s requires Path, got %s", komando, esprima_tipo)
        end,
    },
}

-- if 分岐の型を合流させる
local function kunigi_se_branxajn_tipojn(maldekstra, dekstra)
    if maldekstra == dekstra then
        return maldekstra
    end
    if estas_voja(maldekstra) and estas_voja(dekstra) then
        return TIPO_VOJO
    end
    return nil
end

-- ClosedPath を Path へ広げたオペランド候補
local function plilargxigitaj_operandoj(tipnomo)
    if estas_subtipo(tipnomo, TIPO_VOJO) and tipnomo ~= TIPO_VOJO then
        return { tipnomo, TIPO_VOJO }
    end
    return { tipnomo }
end

-- 演算子表から結果型を引く
local function sercxi_operatoran_rezulton(signaturoj, maldekstra_tipo, dekstra_tipo)
    local maldekstraj = plilargxigitaj_operandoj(maldekstra_tipo)
    local dekstraj = plilargxigitaj_operandoj(dekstra_tipo)
    local sxlosiloj = { maldekstraj[1] .. ":" .. dekstraj[1] }
    if maldekstraj[2] then
        sxlosiloj[#sxlosiloj + 1] = maldekstraj[2] .. ":" .. dekstraj[1]
    end
    if dekstraj[2] then
        sxlosiloj[#sxlosiloj + 1] = maldekstraj[1] .. ":" .. dekstraj[2]
    end
    if maldekstraj[2] and dekstraj[2] then
        sxlosiloj[#sxlosiloj + 1] = maldekstraj[2] .. ":" .. dekstraj[2]
    end
    for _, sxlosilo in ipairs(sxlosiloj) do
        local rezulto = signaturoj[sxlosilo]
        if rezulto then
            return rezulto
        end
    end
    return nil
end

-- 変換演算の結果型（ClosedPath を保つ）
local function transforma_rezulto(signaturoj, maldekstra_tipo, dekstra_tipo)
    local rezulto = sercxi_operatoran_rezulton(signaturoj, maldekstra_tipo, dekstra_tipo)
    if rezulto == TIPO_VOJO and maldekstra_tipo == TIPO_FERMITA_VOJO then
        return TIPO_FERMITA_VOJO
    end
    return rezulto
end

-- 変換演算子のシグネチャ
local transformaj_operatoroj = {
    ["scaled"] = {
        signaturoj = skalaj_signaturoj,
        disponeblaj = disponeblaj_skalaj_signaturoj,
    },
    ["shifted"] = {
        signaturoj = sxovaj_signaturoj,
        disponeblaj = disponeblaj_sxovaj_signaturoj,
    },
    ["transformed"] = {
        signaturoj = transformaj_signaturoj,
        disponeblaj = disponeblaj_transformaj_signaturoj,
    },
    ["rotated"] = {
        signaturoj = turnaj_signaturoj,
        disponeblaj = disponeblaj_turnaj_signaturoj,
    },
    ["xscaled"] = {
        signaturoj = aksoskalaj_signaturoj,
        disponeblaj = disponeblaj_aksoskalaj_signaturoj,
    },
    ["yscaled"] = {
        signaturoj = aksoskalaj_signaturoj,
        disponeblaj = disponeblaj_aksoskalaj_signaturoj,
    },
    ["slanted"] = {
        signaturoj = klinaj_signaturoj,
        disponeblaj = disponeblaj_klinaj_signaturoj,
    },
}

-- 型・構文診断を投げる
local function diagnozi(speco, jxetono, mesagxo, aldono)
    error({
        ["katametafun"] = true,
        ["kind"] = speco,
        ["token"] = jxetono,
        ["message"] = mesagxo,
        ["extra"] = aldono,
    }, 0)
end

-- 字句解析器
local Leksilo = { }
Leksilo.__index = Leksilo

-- UTF-8 一文字のバイト長
local function utf8_signa_longo(fonto, indekso)
    local byte = fonto:byte(indekso)
    if not byte or byte < 0x80 then
        return 1
    elseif byte < 0xE0 then
        return 2
    elseif byte < 0xF0 then
        return 3
    end
    return 4
end

-- 位置にある UTF-8 一文字
local function utf8_signo_cxe(fonto, indekso)
    if indekso > #fonto then
        return ""
    end
    local signa_longo = utf8_signa_longo(fonto, indekso)
    return fonto:sub(indekso, indekso + signa_longo - 1)
end

-- LuaMetaTeX's MPLIB assigns ASCII letters and underscore to mp_letter_class.
-- In utf8_mode it assigns every byte from 127 through 255 to that same class.
-- mp_get_next joins adjacent bytes only while their class stays equal.
local function mplib_signa_klaso(signo)
    local byte = signo:byte()
    if not byte then
        return nil
    elseif byte >= 127 or signo:match("[A-Za-z_]") then
        return "letter"
    elseif signo:match("[0-9]") then
        return "digit"
    elseif signo == "." then
        return "period"
    elseif signo == " " or signo == "\t" or signo == "\r"
            or signo == "\n" or signo == "\f" then
        return "space"
    elseif signo == "%" then
        return "percent"
    elseif signo == '"' or signo == "'" then
        return "string"
    elseif signo == "," then
        return "comma"
    elseif signo == ";" then
        return "semicolon"
    elseif signo == "(" then
        return "left_parenthesis"
    elseif signo == ")" then
        return "right_parenthesis"
    elseif signo:match("[<=>:|]") then
        return "relation"
    elseif signo == "`" then
        return "backtick"
    elseif signo:match("[+-]") then
        return "additive"
    elseif signo == "*" or signo == "/" or signo == "\\" then
        return "multiplicative"
    elseif signo:match("[!?]") then
        return "question"
    elseif signo:match("[#&@$]") then
        return "suffix"
    elseif signo:match("[~^]") then
        return "caret"
    elseif signo == "[" then
        return "left_bracket"
    elseif signo == "]" then
        return "right_bracket"
    elseif signo == "{" or signo == "}" then
        return "brace"
    end
    return "invalid"
end

-- 字句解析器または構文解析器を作る
function Leksilo.nova(fonto)
    return setmetatable({
        fonto = fonto,
        longo = #fonto,
        indekso = 1,
        ["line"] = 1,
        ["column"] = 1,
    }, Leksilo)
end

-- 先のバイトを見る（進めない）
function Leksilo:antauxrigardi(desxovo)
    desxovo = desxovo or 0
    local indekso = self.indekso + desxovo
    if indekso > self.longo then
        return ""
    end
    return self.fonto:sub(indekso, indekso)
end

-- 先の UTF-8 文字を見る
function Leksilo:antauxrigardi_signon()
    return utf8_signo_cxe(self.fonto, self.indekso)
end

-- 一文字または一字句進める
function Leksilo:antauxenigi()
    local signo = self:antauxrigardi_signon()
    if signo == "" then
        return ""
    end
    self.indekso = self.indekso + #signo
    if signo == "\n" then
        self["line"] = self["line"] + 1
        self["column"] = 1
    else
        self["column"] = self["column"] + 1
    end
    return signo
end

-- 現在位置から字句を組み立てる
function Leksilo:jxetono(speco, komenca_indekso, komenca_linio, komenca_kolumno)
    return {
        ["kind"] = speco,
        ["text"] = self.fonto:sub(komenca_indekso, self.indekso - 1),
        komenca_indekso = komenca_indekso,
        fina_indekso = self.indekso - 1,
        ["line"] = komenca_linio,
        ["column"] = komenca_kolumno,
    }
end

-- 空白とコメントを飛ばす
function Leksilo:preterpasi_ignoratajn()
    while true do
        local signo = self:antauxrigardi()
        if signo == " " or signo == "\t" or signo == "\r"
                or signo == "\n" or signo == "\f" then
            self:antauxenigi()
        elseif signo == "%" then
            while self:antauxrigardi() ~= "" and self:antauxrigardi() ~= "\n" do
                self:antauxenigi()
            end
        else
            return
        end
    end
end

-- letter クラスの連続を読む
function Leksilo:skani_literan_serion()
    while mplib_signa_klaso(self:antauxrigardi_signon()) == "letter" do
        self:antauxenigi()
    end
end

-- 数値 suffix とドット付き名前を読む
function Leksilo:skani_identigilajn_sufiksojn()
    -- 0.40 glued trailing digits (`kmz1`). 0.42 also glues dotted tags
    -- (`kmnode.kmstart`) and letter suffixes after digits (`kmz1r`).
    -- A period before a digit stays a numeric token (`.5`); `..` stays
    -- a path join.
    while true do
        local konsumis_ciferojn = false
        while self:antauxrigardi():match("[0-9]") do
            self:antauxenigi()
            konsumis_ciferojn = true
        end
        local post_punkto = utf8_signo_cxe(self.fonto, self.indekso + 1)
        if self:antauxrigardi() == "." and mplib_signa_klaso(post_punkto) == "letter" then
            self:antauxenigi()
            self:skani_literan_serion()
        elseif konsumis_ciferojn
                and mplib_signa_klaso(self:antauxrigardi_signon()) == "letter" then
            self:skani_literan_serion()
        else
            return
        end
    end
end

-- 次の字句を返す
function Leksilo:sekva_jxetono()
    self:preterpasi_ignoratajn()

    local komenca_indekso = self.indekso
    local komenca_linio = self["line"]
    local komenca_kolumno = self["column"]
    local signo = self:antauxrigardi()

    if signo == "" then
        return {
            ["kind"] = "EOF",
            ["text"] = "",
            komenca_indekso = self.indekso,
            fina_indekso = self.indekso,
            ["line"] = self["line"],
            ["column"] = self["column"],
        }
    end

    if mplib_signa_klaso(self:antauxrigardi_signon()) == "letter" then
        self:antauxenigi()
        self:skani_literan_serion()
        self:skani_identigilajn_sufiksojn()
        local jxetono = self:jxetono("IDENTIFIER", komenca_indekso, komenca_linio, komenca_kolumno)
        if deklaraj_tipoj[jxetono["text"]] then
            jxetono["kind"] = "TYPE"
        elseif jxetono["text"] == "untyped" then
            jxetono["kind"] = "UNTYPED"
        elseif jxetono["text"] == "def" then
            jxetono["kind"] = "DEF"
        elseif jxetono["text"] == "vardef" then
            jxetono["kind"] = "VARDEF"
        elseif jxetono["text"] == "primarydef" then
            jxetono["kind"] = "PRIMARYDEF"
        elseif jxetono["text"] == "secondarydef" then
            jxetono["kind"] = "SECONDARYDEF"
        elseif jxetono["text"] == "tertiarydef" then
            jxetono["kind"] = "TERTIARYDEF"
        elseif jxetono["text"] == "expr" then
            jxetono["kind"] = "EXPR"
        elseif jxetono["text"] == "enddef" then
            jxetono["kind"] = "ENDDEF"
        elseif jxetono["text"] == "if" then
            jxetono["kind"] = "IF"
        elseif jxetono["text"] == "elseif" then
            jxetono["kind"] = "ELSEIF"
        elseif jxetono["text"] == "else" then
            jxetono["kind"] = "ELSE"
        elseif jxetono["text"] == "fi" then
            jxetono["kind"] = "FI"
        elseif jxetono["text"] == "for" then
            jxetono["kind"] = "FOR"
        elseif jxetono["text"] == "forsuffixes" then
            jxetono["kind"] = "FORSUFFIXES"
        elseif jxetono["text"] == "forever" then
            jxetono["kind"] = "FOREVER"
        elseif jxetono["text"] == "exitif" then
            jxetono["kind"] = "EXITIF"
        elseif jxetono["text"] == "exitunless" then
            jxetono["kind"] = "EXITUNLESS"
        elseif jxetono["text"] == "endfor" then
            jxetono["kind"] = "ENDFOR"
        elseif jxetono["text"] == "within" then
            jxetono["kind"] = "WITHIN"
        elseif jxetono["text"] == "draw" then
            jxetono["kind"] = "DRAW"
        elseif jxetono["text"] == "fill" then
            jxetono["kind"] = "FILL"
        elseif jxetono["text"] == "drawarrow" then
            jxetono["kind"] = "DRAWARROW"
        elseif jxetono["text"] == "withpen" then
            jxetono["kind"] = "WITHPEN"
        elseif jxetono["text"] == "withcolor" then
            jxetono["kind"] = "WITHCOLOR"
        elseif jxetono["text"] == "withtransparency" then
            jxetono["kind"] = "WITHTRANSPARENCY"
        elseif jxetono["text"] == "withopacity" then
            jxetono["kind"] = "WITHOPACITY"
        elseif jxetono["text"] == "dashed" then
            jxetono["kind"] = "DASHED"
        elseif jxetono["text"] == "evenly" or jxetono["text"] == "withdots" then
            jxetono["kind"] = "DASH_PATTERN_VALUE"
        elseif enkonstruitaj_koloroj[jxetono["text"]] then
            jxetono["kind"] = "COLOR_VALUE"
        elseif jxetono["text"] == "scaled" then
            jxetono["kind"] = "SCALED"
        elseif jxetono["text"] == "shifted" then
            jxetono["kind"] = "SHIFTED"
        elseif jxetono["text"] == "transformed" then
            jxetono["kind"] = "TRANSFORMED"
        elseif jxetono["text"] == "rotated" then
            jxetono["kind"] = "ROTATED"
        elseif jxetono["text"] == "xscaled" then
            jxetono["kind"] = "XSCALED"
        elseif jxetono["text"] == "yscaled" then
            jxetono["kind"] = "YSCALED"
        elseif jxetono["text"] == "slanted" then
            jxetono["kind"] = "SLANTED"
        elseif jxetono["text"] == "reverse" then
            jxetono["kind"] = "REVERSE"
        elseif jxetono["text"] == "arclength" then
            jxetono["kind"] = "ARCLENGTH"
        elseif jxetono["text"] == "direction" then
            jxetono["kind"] = "DIRECTION"
        elseif jxetono["text"] == "subpath" then
            jxetono["kind"] = "SUBPATH"
        elseif jxetono["text"] == "of" then
            jxetono["kind"] = "OF"
        elseif jxetono["text"] == "unitvector" then
            jxetono["kind"] = "UNITVECTOR"
        elseif jxetono["text"] == "image" then
            jxetono["kind"] = "IMAGE"
        elseif jxetono["text"] == "boundingbox" or jxetono["text"] == "bbox" then
            jxetono["kind"] = "BOUNDINGBOX"
        elseif jxetono["text"] == "pencircle" then
            jxetono["kind"] = "PEN_VALUE"
        elseif jxetono["text"] == "nullpicture" then
            jxetono["kind"] = "PICTURE_VALUE"
        elseif jxetono["text"] == "fullcircle" or jxetono["text"] == "unitsquare" then
            jxetono["kind"] = "PATH_VALUE"
        elseif jxetono["text"] == "identity" then
            jxetono["kind"] = "TRANSFORM_VALUE"
        elseif jxetono["text"] == "cycle" then
            jxetono["kind"] = "CYCLE"
        elseif jxetono["text"] == "dir" then
            jxetono["kind"] = "DIR"
        elseif jxetono["text"] == "curl" then
            jxetono["kind"] = "CURL"
        elseif jxetono["text"] == "tension" then
            jxetono["kind"] = "TENSION"
        elseif jxetono["text"] == "controls" then
            jxetono["kind"] = "CONTROLS"
        elseif jxetono["text"] == "and" then
            jxetono["kind"] = "AND"
        elseif jxetono["text"] == "or" then
            jxetono["kind"] = "OR"
        elseif jxetono["text"] == "not" then
            jxetono["kind"] = "NOT"
        elseif jxetono["text"] == "true" or jxetono["text"] == "false" then
            jxetono["kind"] = "BOOLEAN_VALUE"
        elseif jxetono["text"] == "decimal" then
            jxetono["kind"] = "DECIMAL"
        elseif jxetono["text"] == "odd" then
            jxetono["kind"] = "ODD"
        end
        return jxetono
    end

    if signo:match("[0-9]") or (signo == "." and self:antauxrigardi(1):match("[0-9]")) then
        if signo == "." then
            self:antauxenigi()
            while self:antauxrigardi():match("[0-9]") do
                self:antauxenigi()
            end
        else
            while self:antauxrigardi():match("[0-9]") do
                self:antauxenigi()
            end
            if self:antauxrigardi() == "." and self:antauxrigardi(1) ~= "." then
                self:antauxenigi()
                while self:antauxrigardi():match("[0-9]") do
                    self:antauxenigi()
                end
            end
        end
        local nombra_fino = self.indekso - 1
        local sufiksoj = {
            { ["text"] = "deg", ["kind"] = "ANGLE_LITERAL" },
            { ["text"] = "pt",  ["kind"] = "LENGTH_LITERAL" },
            { ["text"] = "bp",  ["kind"] = "LENGTH_LITERAL" },
            { ["text"] = "mm",  ["kind"] = "LENGTH_LITERAL" },
            { ["text"] = "cm",  ["kind"] = "LENGTH_LITERAL" },
            { ["text"] = "in",  ["kind"] = "LENGTH_LITERAL" },
        }
        for _, sufikso in ipairs(sufiksoj) do
            local sufiksa_fino = self.indekso + #sufikso["text"] - 1
            local sekvanta = utf8_signo_cxe(self.fonto, sufiksa_fino + 1)
            if self.fonto:sub(self.indekso, sufiksa_fino) == sufikso["text"]
                    and mplib_signa_klaso(sekvanta) ~= "letter" then
                local unuo_komenco = self.indekso
                for _ = 1, #sufikso["text"] do
                    self:antauxenigi()
                end
                local jxetono = self:jxetono(sufikso["kind"],
                    komenca_indekso, komenca_linio, komenca_kolumno)
                jxetono.nombra_fino = nombra_fino
                jxetono.unuo_komenco = unuo_komenco
                return jxetono
            end
        end
        return self:jxetono("NUMBER", komenca_indekso, komenca_linio, komenca_kolumno)
    end

    -- mp_get_next discards a lone period before a higher character class.
    -- Attached dotted names are consumed in scan_identifier_suffixes;
    -- this branch still skips a stray period that is not part of a name.
    if signo == "." then
        local sekvanta_klaso = mplib_signa_klaso(
            utf8_signo_cxe(self.fonto, self.indekso + 1)
        )
        if sekvanta_klaso ~= "digit" and sekvanta_klaso ~= "period" then
            self:antauxenigi()
            return self:sekva_jxetono()
        end
    end

    if signo == '"' then
        self:antauxenigi()
        local valoraj_partoj = { }
        while true do
            local sekva_signo = self:antauxrigardi_signon()
            if sekva_signo == "" or sekva_signo == "\n" then
                diagnozi("syntax error",
                    self:jxetono("STRING", komenca_indekso, komenca_linio, komenca_kolumno),
                    "unterminated string")
            end
            self:antauxenigi()
            if sekva_signo == '"' then
                if self:antauxrigardi() == '"' then
                    self:antauxenigi()
                    valoraj_partoj[#valoraj_partoj + 1] = '"'
                else
                    break
                end
            else
                valoraj_partoj[#valoraj_partoj + 1] = sekva_signo
            end
        end
        local jxetono = self:jxetono("STRING", komenca_indekso, komenca_linio, komenca_kolumno)
        jxetono.valoro = table.concat(valoraj_partoj)
        return jxetono
    end

    local simbolaj_jxetonoj = {
        [","] = "COMMA",
        [";"] = "SEMICOLON",
        ["("] = "LPAREN",
        [")"] = "RPAREN",
        ["{"] = "LBRACE",
        ["}"] = "RBRACE",
        ["["] = "LBRACKET",
        ["]"] = "RBRACKET",
        ["+"] = "PLUS",
        ["-"] = "MINUS",
        ["*"] = "STAR",
        ["/"] = "SLASH",
        ["&"] = "AMPERSAND",
        ["="] = "EQUALS",
        ["<"] = "LESS",
        ["<="] = "LESS_EQUAL",
        [">"] = "GREATER",
        [">="] = "GREATER_EQUAL",
        ["<>"] = "NOT_EQUAL",
        [":"] = "COLON",
        [":="] = "ASSIGN",
        ["--"] = "PATHJOIN",
        [".."] = "PATHJOIN",
    }

    local klaso = mplib_signa_klaso(self:antauxrigardi_signon())
    local izolita = klaso == "comma" or klaso == "semicolon"
        or klaso == "left_parenthesis" or klaso == "right_parenthesis"
        or klaso == "left_bracket" or klaso == "right_bracket"
    self:antauxenigi()
    if not izolita then
        while mplib_signa_klaso(self:antauxrigardi_signon()) == klaso do
            self:antauxenigi()
        end
    end
    local jxetono = self:jxetono("SYMBOL", komenca_indekso, komenca_linio, komenca_kolumno)
    local speco = simbolaj_jxetonoj[jxetono["text"]]
    if speco then
        jxetono["kind"] = speco
        return jxetono
    end

    diagnozi("syntax error", jxetono,
        "unexpected symbolic token " .. string.format("%q", jxetono["text"]))
end

-- 中括弧の生の本体を深さごと読む
function Leksilo:skani_krudan_kunigan_korpon(malferma_kunigo, priskribo)
    -- The parser keeps two tokens of lookahead, so the lexer may already be
    -- beyond the first token in the raw body. Rewind to the byte immediately
    -- after the opening brace and discard those buffered tokens after scanning.
    self.indekso = malferma_kunigo.fina_indekso + 1
    self["line"] = malferma_kunigo["line"]
    self["column"] = malferma_kunigo["column"] + 1

    local korpa_komenco = self.indekso
    local profundo = 1
    local en_cxeno = false
    local en_komento = false

    while self.indekso <= self.longo do
        local signo = self:antauxrigardi()

        if en_komento then
            self:antauxenigi()
            if signo == "\n" then
                en_komento = false
            end
        elseif en_cxeno then
            self:antauxenigi()
            if signo == '"' then
                if self:antauxrigardi() == '"' then
                    self:antauxenigi()
                else
                    en_cxeno = false
                end
            end
        elseif signo == "%" then
            en_komento = true
            self:antauxenigi()
        elseif signo == '"' then
            en_cxeno = true
            self:antauxenigi()
        elseif signo == "{" then
            profundo = profundo + 1
            self:antauxenigi()
        elseif signo == "}" then
            profundo = profundo - 1
            if profundo == 0 then
                local ferma_indekso = self.indekso
                local ferma_linio = self["line"]
                local ferma_kolumno = self["column"]
                self:antauxenigi()
                return {
                    korpa_komenco = korpa_komenco,
                    korpa_fino = ferma_indekso - 1,
                    ferma_jxetono = {
                        ["kind"] = "RBRACE",
                        ["text"] = "}",
                        komenca_indekso = ferma_indekso,
                        fina_indekso = ferma_indekso,
                        ["line"] = ferma_linio,
                        ["column"] = ferma_kolumno,
                    },
                }
            end
            self:antauxenigi()
        else
            self:antauxenigi()
        end
    end

    diagnozi("syntax error", malferma_kunigo, "unterminated " .. priskribo)
end

-- 構文解析器
local Analizilo = { }
Analizilo.__index = Analizilo

-- 組み込みマクロのシグネチャ
local function enkonstruitaj_funkcioj()
    local funkcioj = {
        ["textext"] = {
            parametroj = { TIPO_CXENO },
            rezulto = TIPO_BILDO,
        },
        ["thelabel"] = {
            parametroj = { TIPO_CXENO, TIPO_PUNKTO },
            rezulto = TIPO_BILDO,
        },
        ["label"] = {
            parametroj = { TIPO_CXENO, TIPO_PUNKTO },
            ordono = true,
        },
    }

    for _, pozicio in ipairs({ "top", "bot", "lft", "rt", "ulft", "urt", "llft", "lrt" }) do
        funkcioj["thelabel." .. pozicio] = {
            parametroj = { TIPO_CXENO, TIPO_PUNKTO },
            rezulto = TIPO_BILDO,
        }
        funkcioj["label." .. pozicio] = {
            parametroj = { TIPO_CXENO, TIPO_PUNKTO },
            ordono = true,
        }
    end

    return funkcioj
end

-- 字句解析器または構文解析器を作る
function Analizilo.nova(fonto)
    local leksilo = Leksilo.nova(fonto)
    return setmetatable({
        fonto = fonto,
        leksilo = leksilo,
        nuna = leksilo:sekva_jxetono(),
        sekva = leksilo:sekva_jxetono(),
        medio = { },
        funkcioj = enkonstruitaj_funkcioj(),
        operatoroj = {
            ["primary"] = { },
            ["secondary"] = { },
            ["tertiary"] = { },
        },
        anstatauxoj = { },
        sufiksa_kasxnomo = nil,
        tabelaj_variabloj = { },
    }, Analizilo)
end

-- 字句位置と先読みを保存する
function Analizilo:konservi_leksilan_staton()
    return {
        indekso = self.leksilo.indekso,
        ["line"] = self.leksilo["line"],
        ["column"] = self.leksilo["column"],
        nuna = self.nuna,
        sekva = self.sekva,
    }
end

-- 字句位置と先読みを戻す
function Analizilo:restarigi_leksilan_staton(stato)
    self.leksilo.indekso = stato.indekso
    self.leksilo["line"] = stato["line"]
    self.leksilo["column"] = stato["column"]
    self.nuna = stato.nuna
    self.sekva = stato.sekva
end

-- forsuffixes の別名を解決する
function Analizilo:solvi_identigilan_nomon(nomo)
    if self.sufiksa_kasxnomo and nomo == self.sufiksa_kasxnomo.de then
        return self.sufiksa_kasxnomo.al
    end
    return nomo
end

-- 一文字または一字句進める
function Analizilo:antauxenigi()
    local antauxa = self.nuna
    self.nuna = self.sekva
    self.sekva = self.leksilo:sekva_jxetono()
    return antauxa
end

-- 生スキャンのあと先読みを張り直す
function Analizilo:sinkronigi_post_kruda_skano()
    self.nuna = self.leksilo:sekva_jxetono()
    self.sekva = self.leksilo:sekva_jxetono()
end

-- この字句種別を要求する
function Analizilo:postuli(speco, mesagxo)
    if self.nuna["kind"] ~= speco then
        diagnozi("syntax error", self.nuna, mesagxo or ("expected " .. speco))
    end
    return self:antauxenigi()
end

-- 型消去の置換を記録する
function Analizilo:aldoni_anstatauxon(komenca_indekso, fina_indekso, teksto, masko)
    self.anstatauxoj[#self.anstatauxoj + 1] = {
        komenca_indekso = komenca_indekso,
        fina_indekso = fina_indekso,
        ["text"] = teksto,
        masko = masko,
    }
end

-- MPLIBの宣言では明示的な数値suffixを書けないため、型付き表層で
-- 一つの識別子として扱う `kmz1` / `kmz1r` を `kmz[]` / `kmz[]r`
-- というsuffix family宣言へ下げる。代入・参照側の綴りは変更しない。
local function forvisxi_numerajn_deklarajn_sufiksojn(nomo)
    return (nomo:gsub("[0-9]+", "[]"))
end

-- 座標ペアの型を検査する
function Analizilo:kontroli_koordinatan_paron(jxetono, unua_tipo, dua_tipo, mesagxo, disponeblaj)
    if not koordinata_paro_validas(unua_tipo, dua_tipo) then
        diagnozi("type error", jxetono, mesagxo, disponeblaj)
    end
end

-- 型宣言を解析する
function Analizilo:analizi_deklaron()
    local tipa_jxetono = self:postuli("TYPE")
    local tipnomo = deklaraj_tipoj[tipa_jxetono["text"]]
    self:aldoni_anstatauxon(tipa_jxetono.komenca_indekso, tipa_jxetono.fina_indekso,
        forvisxitaj_deklaroj[tipa_jxetono["text"]])

    while true do
        local nomo = self:postuli("IDENTIFIER", "expected an identifier in declaration")
        if self.medio[nomo["text"]] or self.funkcioj[nomo["text"]]
                or self:operatora_nivelo(nomo["text"]) then
            diagnozi("declaration error", nomo, "duplicate declaration of " .. nomo["text"])
        end
        local forvisxita_nomo = forvisxi_numerajn_deklarajn_sufiksojn(nomo["text"])
        if forvisxita_nomo ~= nomo["text"] then
            self:aldoni_anstatauxon(nomo.komenca_indekso, nomo.fina_indekso,
                forvisxita_nomo)
        end
        if self.nuna["kind"] == "LBRACKET" then
            local rango = 0
            while self.nuna["kind"] == "LBRACKET" do
                self:antauxenigi()
                self:postuli("RBRACKET", "expected ']' after array declaration")
                rango = rango + 1
                if rango > 2 then
                    diagnozi("type error", nomo,
                        "array declarations support at most two dimensions")
                end
            end
            self.tabelaj_variabloj[nomo["text"]] = {
                tipo = tipnomo,
                rango = rango,
            }
        end
        self.medio[nomo["text"]] = tipnomo

        if self.nuna["kind"] ~= "COMMA" then
            break
        end
        self:antauxenigi()
    end

    self:postuli("SEMICOLON", "expected ';' after declaration")
end

-- 利用者演算子の優先順位を返す
function Analizilo:operatora_nivelo(nomo)
    for _, nivelo in ipairs({ "primary", "secondary", "tertiary" }) do
        if self.operatoroj[nivelo][nomo] then
            return nivelo
        end
    end
    return nil
end

-- 現在字句が利用者演算子か
function Analizilo:estas_uzanta_operatoro(nivelo)
    return self.nuna["kind"] == "IDENTIFIER"
        and self.operatoroj[nivelo][self.nuna["text"]] ~= nil
end

-- 定義された中置演算子を適用する
function Analizilo:apliki_difinitan_operatoron(nivelo, maldekstra, analizi_dekstran)
    local operatoro = self:antauxenigi()
    local ero = self.operatoroj[nivelo][operatoro["text"]]
    local dekstra = analizi_dekstran()
    local rezulta_tipo = sercxi_operatoran_rezulton(ero.signaturoj, maldekstra.tipo, dekstra.tipo)
    if not rezulta_tipo then
        diagnozi("type error", operatoro,
            string.format("%s %s %s is undefined", maldekstra.tipo, operatoro["text"], dekstra.tipo),
            ero.disponeblaj)
    end
    return {
        tipo = rezulta_tipo,
        komenca_indekso = maldekstra.komenca_indekso,
        fina_indekso = dekstra.fina_indekso,
    }
end

-- 方程式または代入を解析する
function Analizilo:analizi_ekvacion_aux_asignon()
    local maldekstra = self:analizi_vojan_esprimon()
    self:fini_ekvacion_aux_asignon(maldekstra)
end

-- 方程式・代入の右辺と型を閉じる
function Analizilo:fini_ekvacion_aux_asignon(maldekstra)
    if self.nuna["kind"] == "ASSIGN" then
        local operatoro = self:antauxenigi()
        if not maldekstra.asignable then
            diagnozi("syntax error", operatoro, "assignment target must be an identifier")
        end
        local dekstra = self:analizi_esprimon({ malpermesi_nudan_egalon = true })
        self:postuli("SEMICOLON", "expected ';' after assignment")
        if not estas_asignable(dekstra.tipo, maldekstra.tipo) then
            diagnozi("type error", operatoro,
                string.format("cannot assign %s to %s", dekstra.tipo, maldekstra.tipo))
        end
        return
    end

    if self.nuna["kind"] == "EQUALS" then
        local operatoro = self:antauxenigi()
        local dekstra = self:analizi_esprimon({ malpermesi_nudan_egalon = true })
        self:postuli("SEMICOLON", "expected ';' after equation")
        if maldekstra.tipo == TIPO_CXENO or dekstra.tipo == TIPO_CXENO then
            diagnozi("type error", operatoro,
                "String does not support '=' equations; use ':=' for assignment")
        end
        if not estas_asignable(dekstra.tipo, maldekstra.tipo) then
            diagnozi("type error", operatoro,
                string.format("cannot equate %s and %s", maldekstra.tipo, dekstra.tipo))
        end
        return
    end

    diagnozi("syntax error", self.nuna, "expected ':=' or '=' after expression")
end

-- 式を解析する
function Analizilo:analizi_esprimon(opcioj)
    local maldekstra = self:analizi_vojan_esprimon()
    return self:analizi_rilatan_voston(maldekstra, opcioj)
end

-- 比較演算の右辺を解析する
function Analizilo:analizi_rilatan_voston(maldekstra, opcioj)
    if not rilataj_specoj[self.nuna["kind"]] then
        return maldekstra
    end

    local operatoro = self.nuna
    if operatoro["kind"] == "EQUALS" and opcioj and opcioj.malpermesi_nudan_egalon then
        diagnozi("syntax error", operatoro,
            "wrap an '=' comparison in parentheses in an assignment or equation")
    end
    self:antauxenigi()
    local dekstra = self:analizi_vojan_esprimon()
    local rezulta_tipo = sercxi_operatoran_rezulton(
        rilataj_signaturoj[operatoro["text"]], maldekstra.tipo, dekstra.tipo)
    if not rezulta_tipo then
        diagnozi("type error", operatoro,
            string.format("%s %s %s is undefined",
                maldekstra.tipo, operatoro["text"], dekstra.tipo),
            disponeblaj_rilataj_signaturoj[operatoro["text"]])
    end
    if rilataj_specoj[self.nuna["kind"]] then
        diagnozi("syntax error", self.nuna,
            "comparison operators cannot be chained; combine parenthesized comparisons")
    end
    return {
        tipo = rezulta_tipo,
        komenca_indekso = maldekstra.komenca_indekso,
        fina_indekso = dekstra.fina_indekso,
    }
end

-- パス接続を含む式を解析する
function Analizilo:analizi_vojan_esprimon()
    local maldekstra = self:analizi_adician()

    while true do
        if self.nuna["kind"] == "LBRACE" then
            self:analizi_direktan_specifilon()
            if self.nuna["kind"] ~= "PATHJOIN" then
                break
            end
        end

        if self.nuna["kind"] ~= "PATHJOIN" then
            break
        end

        local operatoro = self:antauxenigi()
        local kunigo = operatoro["text"]
        self:analizi_kunigan_specifilon(operatoro)

        local dekstra
        local rezulta_tipo

        local enira_direkto
        if self.nuna["kind"] == "LBRACE" then
            enira_direkto = self.nuna
            self:analizi_direktan_specifilon()
        end

        if self.nuna["kind"] == "CYCLE" then
            if enira_direkto then
                diagnozi("syntax error", enira_direkto,
                    "direction before cycle is invalid; put it on the preceding knot")
            end
            dekstra = self:antauxenigi()
            if estas_voja(maldekstra.tipo) then
                rezulta_tipo = TIPO_FERMITA_VOJO
            end
            if not rezulta_tipo then
                diagnozi("type error", operatoro,
                    string.format("%s %s cycle is undefined", maldekstra.tipo, kunigo),
                    disponeblaj_vojaj_kunigoj[kunigo])
            end
        else
            if self.nuna["kind"] == "LBRACE" then
                self:analizi_direktan_specifilon()
            end
            dekstra = self:analizi_adician()
            if maldekstra.tipo == TIPO_PUNKTO and dekstra.tipo == TIPO_PUNKTO then
                rezulta_tipo = TIPO_VOJO
            elseif estas_voja(maldekstra.tipo) and dekstra.tipo == TIPO_PUNKTO then
                rezulta_tipo = TIPO_VOJO
            elseif estas_voja(maldekstra.tipo) and estas_voja(dekstra.tipo) then
                rezulta_tipo = TIPO_VOJO
            end
            if not rezulta_tipo then
                diagnozi("type error", operatoro,
                    string.format("%s %s %s is undefined", maldekstra.tipo, kunigo, dekstra.tipo),
                    disponeblaj_vojaj_kunigoj[kunigo])
            end
        end

        maldekstra = {
            tipo = rezulta_tipo,
            komenca_indekso = maldekstra.komenca_indekso,
            fina_indekso = dekstra.fina_indekso,
        }
    end

    return maldekstra
end

-- 方向指定 { ... } を解析する
function Analizilo:analizi_direktan_specifilon()
    local malfermo = self:postuli("LBRACE", "expected '{' to start a direction specifier")

    if self.nuna["kind"] == "CURL" then
        local sxlosilvorto = self:antauxenigi()
        local kvanto = self:analizi_adician()
        if kvanto.tipo ~= TIPO_SKALARO then
            diagnozi("type error", sxlosilvorto,
                string.format("curl requires Scalar, got %s", kvanto.tipo),
                disponeblaj_direktaj_signaturoj)
        end
        self:postuli("RBRACE", "expected '}' after curl")
        return
    end

    local unua = self:analizi_adician()
    if self.nuna["kind"] == "COMMA" then
        self:antauxenigi()
        local dua = self:analizi_adician()
        if unua.tipo ~= TIPO_SKALARO or dua.tipo ~= TIPO_SKALARO then
            diagnozi("type error", malfermo,
                "direction {a, b} requires two Scalar components",
                disponeblaj_direktaj_signaturoj)
        end
    elseif unua.tipo ~= TIPO_VEKTORO then
        diagnozi("type error", malfermo,
            string.format("direction specifier requires Vector, got %s", unua.tipo),
            disponeblaj_direktaj_signaturoj)
    end

    self:postuli("RBRACE", "expected '}' after direction specifier")
end

-- tension / controls を解析する
function Analizilo:analizi_kunigan_specifilon(kunigo)
    if self.nuna["kind"] ~= "TENSION" and self.nuna["kind"] ~= "CONTROLS" then
        return
    end

    local sxlosilvorto = self.nuna
    if kunigo["text"] ~= ".." then
        diagnozi("type error", sxlosilvorto,
            sxlosilvorto["text"] .. " is only allowed with ..",
            disponeblaj_vojaj_kunigoj[".."])
    end

    if sxlosilvorto["kind"] == "TENSION" then
        self:antauxenigi()
        local unua = self:analizi_adician(false)
        if unua.tipo ~= TIPO_SKALARO then
            diagnozi("type error", sxlosilvorto,
                string.format("tension requires Scalar, got %s", unua.tipo),
                disponeblaj_vojaj_kunigoj[".."])
        end
        if self.nuna["kind"] == "AND" then
            self:antauxenigi()
            local dua = self:analizi_adician(false)
            if dua.tipo ~= TIPO_SKALARO then
                diagnozi("type error", sxlosilvorto,
                    string.format("tension requires Scalar, got %s", dua.tipo),
                    disponeblaj_vojaj_kunigoj[".."])
            end
        end
    else
        self:antauxenigi()
        local unua = self:analizi_adician(false)
        if unua.tipo ~= TIPO_PUNKTO then
            diagnozi("type error", sxlosilvorto,
                string.format("controls requires Point, got %s", unua.tipo),
                disponeblaj_vojaj_kunigoj[".."])
        end
        if self.nuna["kind"] == "AND" then
            self:antauxenigi()
            local dua = self:analizi_adician(false)
            if dua.tipo ~= TIPO_PUNKTO then
                diagnozi("type error", sxlosilvorto,
                    string.format("controls requires Point, got %s", dua.tipo),
                    disponeblaj_vojaj_kunigoj[".."])
            end
        end
    end

    local fermilo = self:postuli("PATHJOIN", "expected '..' after " .. sxlosilvorto["text"])
    if fermilo["text"] ~= ".." then
        diagnozi("syntax error", fermilo, "expected '..' after " .. sxlosilvorto["text"])
    end
end

-- 同一優先順位の中置演算を回す
function Analizilo:analizi_infiksan_nivelon(simbolaj_specoj, uzanta_nivelo, analizi_operandon)
    local maldekstra = analizi_operandon()

    while true do
        if simbolaj_specoj[self.nuna["kind"]] then
            local operatoro = self:antauxenigi()
            local dekstra = analizi_operandon()
            local simbolo = operatoro["text"]
            local rezulta_tipo = sercxi_operatoran_rezulton(
                duopaj_signaturoj[simbolo], maldekstra.tipo, dekstra.tipo)

            if not rezulta_tipo then
                diagnozi("type error", operatoro,
                    string.format("%s %s %s is undefined", maldekstra.tipo, simbolo, dekstra.tipo),
                    disponeblaj_signaturoj[simbolo])
            end

            maldekstra = {
                tipo = rezulta_tipo,
                komenca_indekso = maldekstra.komenca_indekso,
                fina_indekso = dekstra.fina_indekso,
            }
        elseif self:estas_uzanta_operatoro(uzanta_nivelo) then
            maldekstra = self:apliki_difinitan_operatoron(uzanta_nivelo, maldekstra, analizi_operandon)
        else
            break
        end
    end

    return maldekstra
end

-- 加減と or を解析する
function Analizilo:analizi_adician(permesi_logikon)
    local simboloj = {
        PLUS = true,
        MINUS = true,
        AMPERSAND = true,
    }
    if permesi_logikon ~= false then
        simboloj.OR = true
    end
    return self:analizi_infiksan_nivelon(simboloj, "tertiary", function()
        return self:analizi_multiplikan(permesi_logikon)
    end)
end

-- 乗除と and を解析する
function Analizilo:analizi_multiplikan(permesi_logikon)
    local simboloj = {
        STAR = true,
        SLASH = true,
    }
    if permesi_logikon ~= false then
        simboloj.AND = true
    end
    return self:analizi_infiksan_nivelon(simboloj, "secondary", function()
        return self:analizi_primaran_op()
    end)
end

-- 一次の利用者演算子を解析する
function Analizilo:analizi_primaran_op()
    local maldekstra = self:analizi_unuopan()

    while self:estas_uzanta_operatoro("primary") do
        maldekstra = self:apliki_difinitan_operatoron("primary", maldekstra, function()
            return self:analizi_unuopan()
        end)
    end

    return self:analizi_kolorinterpolan_voston(maldekstra)
end

-- 色補間 Scalar[a, b] を解析する
function Analizilo:analizi_kolorinterpolan_voston(maldekstra)
    if self.nuna["kind"] ~= "LBRACKET" then
        return maldekstra
    end

    if maldekstra.tipo ~= TIPO_SKALARO then
        diagnozi("type error", self.nuna,
            "color interpolation requires Scalar[Color, Color] or Scalar[CmykColor, CmykColor]",
            disponeblaj_kolorinterpolaj_signaturoj)
    end

    local malfermo = self:antauxenigi()
    local unua = self:analizi_esprimon()
    if self.nuna["kind"] ~= "COMMA" then
        diagnozi("type error", malfermo,
            "color interpolation requires Scalar[Color, Color] or Scalar[CmykColor, CmykColor]",
            disponeblaj_kolorinterpolaj_signaturoj)
    end
    self:antauxenigi()
    local dua = self:analizi_esprimon()
    local fermo = self:postuli("RBRACKET", "expected ']' after color interpolation")

    if unua.tipo ~= dua.tipo then
        diagnozi("type error", malfermo,
            string.format("color interpolation requires the same color type, got %s and %s",
                unua.tipo, dua.tipo),
            disponeblaj_kolorinterpolaj_signaturoj)
    end
    if unua.tipo ~= TIPO_KOLORO and unua.tipo ~= TIPO_CMYK_KOLORO then
        diagnozi("type error", malfermo,
            string.format("color interpolation requires Color or CmykColor, got %s",
                unua.tipo),
            disponeblaj_kolorinterpolaj_signaturoj)
    end

    return {
        tipo = unua.tipo,
        komenca_indekso = maldekstra.komenca_indekso,
        fina_indekso = fermo.fina_indekso,
    }
end


-- 単項マイナスが定義される型か
function Analizilo:unuopa_minuso_difinita(tipnomo)
    return tipnomo == TIPO_SKALARO or tipnomo == TIPO_VEKTORO
        or tipnomo == TIPO_LONGO or tipnomo == TIPO_ANGULO
        or tipnomo == TIPO_KOLORO or tipnomo == TIPO_CMYK_KOLORO
end

-- 前置演算子を適用する
function Analizilo:apliki_prefiksan_operatoron(regulo, analizi_operandon)
    local sxlosilvorto = self:antauxenigi()
    local operando = analizi_operandon()
    local valida = regulo.kontroli and regulo.kontroli(operando.tipo)
        or operando.tipo == regulo.postulata
    if not valida then
        diagnozi("type error", sxlosilvorto,
            string.format("%s requires %s, got %s",
                regulo["name"], regulo.postulata_nomo, operando.tipo),
            regulo.disponeblaj)
    end
    local rezulta_tipo = regulo.rezulto == "operand" and operando.tipo or regulo.rezulto
    return {
        tipo = rezulta_tipo,
        komenca_indekso = sxlosilvorto.komenca_indekso,
        fina_indekso = operando.fina_indekso,
    }
end

-- 単項マイナスを適用する
function Analizilo:apliki_unuopan_minuson(analizi_operandon)
    local operatoro = self:antauxenigi()
    local operando = analizi_operandon()
    if not self:unuopa_minuso_difinita(operando.tipo) then
        diagnozi("type error", operatoro, "unary - is undefined for " .. operando.tipo)
    end
    return {
        tipo = operando.tipo,
        komenca_indekso = operatoro.komenca_indekso,
        fina_indekso = operando.fina_indekso,
    }
end

-- 単項・前置を解析する
function Analizilo:analizi_unuopan()
    if self.nuna["kind"] == "MINUS" then
        return self:apliki_unuopan_minuson(function()
            return self:analizi_unuopan()
        end)
    end

    if self.nuna["kind"] == "NOT" then
        local sxlosilvorto = self:antauxenigi()
        local operando = self:analizi_unuopan()
        if operando.tipo ~= TIPO_BULEA then
            diagnozi("type error", sxlosilvorto,
                string.format("not requires Boolean, got %s", operando.tipo),
                { "not Boolean -> Boolean" })
        end
        return {
            tipo = TIPO_BULEA,
            komenca_indekso = sxlosilvorto.komenca_indekso,
            fina_indekso = operando.fina_indekso,
        }
    end

    local prefiksa_regulo = prefiksaj_operatoraj_reguloj[self.nuna["kind"]]
    if prefiksa_regulo then
        return self:apliki_prefiksan_operatoron(prefiksa_regulo, function()
            return self:analizi_unuopan()
        end)
    end

    if self.nuna["kind"] == "TYPE" and self.nuna["text"] == "angle" then
        local sxlosilvorto = self:antauxenigi()
        local operando = self:analizi_unuopan()
        if operando.tipo ~= TIPO_VEKTORO then
            diagnozi("type error", sxlosilvorto,
                string.format("angle requires Vector, got %s", operando.tipo),
                { "angle Vector -> Angle" })
        end
        return {
            tipo = TIPO_ANGULO,
            komenca_indekso = sxlosilvorto.komenca_indekso,
            fina_indekso = operando.fina_indekso,
        }
    end

    return self:analizi_transformojn()
end

-- 変換演算の右オペランドを解析する
function Analizilo:analizi_transforman_operandon()
    if self.nuna["kind"] == "MINUS" then
        return self:apliki_unuopan_minuson(function()
            return self:analizi_transforman_operandon()
        end)
    end
    return self:analizi_primaron()
end

-- scaled などの変換列を解析する
function Analizilo:analizi_transformojn()
    local maldekstra = self:analizi_primaron()

    while self.nuna["kind"] == "SCALED" or self.nuna["kind"] == "SHIFTED"
            or self.nuna["kind"] == "TRANSFORMED" or self.nuna["kind"] == "ROTATED"
            or self.nuna["kind"] == "XSCALED" or self.nuna["kind"] == "YSCALED"
            or self.nuna["kind"] == "SLANTED" do
        local operatoro = self:antauxenigi()
        local dekstra = self:analizi_transforman_operandon()
        local reguloj = transformaj_operatoroj[operatoro["text"]]
        local rezulta_tipo = transforma_rezulto(reguloj.signaturoj, maldekstra.tipo, dekstra.tipo)
        if not rezulta_tipo then
            diagnozi("type error", operatoro,
                string.format("%s %s %s is undefined",
                    maldekstra.tipo, operatoro["text"], dekstra.tipo),
                reguloj.disponeblaj)
        end
        maldekstra = {
            tipo = rezulta_tipo,
            komenca_indekso = maldekstra.komenca_indekso,
            fina_indekso = dekstra.fina_indekso,
        }
    end

    return maldekstra
end

-- point / vector / color コンストラクタを解析する
function Analizilo:analizi_konstruilon()
    local konstruilo = self:postuli("TYPE")
    local konstruila_tipo = deklaraj_tipoj[konstruilo["text"]]
    if konstruila_tipo == TIPO_SKALARO or konstruila_tipo == TIPO_VOJO
            or konstruila_tipo == TIPO_FERMITA_VOJO
            or konstruila_tipo == TIPO_PLUMO or konstruila_tipo == TIPO_TRANSFORMO
            or konstruila_tipo == TIPO_LONGO or konstruila_tipo == TIPO_ANGULO
            or konstruila_tipo == TIPO_BILDO or konstruila_tipo == TIPO_CXENO
            or konstruila_tipo == TIPO_BULEA then
        diagnozi("syntax error", konstruilo, konstruilo["text"] .. " is not a constructor")
    end

    self:postuli("LPAREN", "expected '(' after " .. konstruilo["text"])

    if konstruila_tipo == TIPO_KOLORO then
        local unua = self:analizi_esprimon()
        self:postuli("COMMA", "expected ',' in color constructor")
        local dua = self:analizi_esprimon()
        self:postuli("COMMA", "expected ',' in color constructor")
        local tria = self:analizi_esprimon()
        local fermo = self:postuli("RPAREN", "expected ')' after color constructor")

        if unua.tipo ~= TIPO_SKALARO or dua.tipo ~= TIPO_SKALARO
                or tria.tipo ~= TIPO_SKALARO then
            diagnozi("type error", konstruilo,
                "color constructor requires three Scalar arguments")
        end

        self:aldoni_anstatauxon(konstruilo.komenca_indekso, konstruilo.fina_indekso, "")

        return {
            tipo = TIPO_KOLORO,
            komenca_indekso = konstruilo.komenca_indekso,
            fina_indekso = fermo.fina_indekso,
        }
    end

    if konstruila_tipo == TIPO_CMYK_KOLORO then
        local unua = self:analizi_esprimon()
        self:postuli("COMMA", "expected ',' in cmykcolor constructor")
        local dua = self:analizi_esprimon()
        self:postuli("COMMA", "expected ',' in cmykcolor constructor")
        local tria = self:analizi_esprimon()
        self:postuli("COMMA", "expected ',' in cmykcolor constructor")
        local kvara = self:analizi_esprimon()
        local fermo = self:postuli("RPAREN", "expected ')' after cmykcolor constructor")

        if unua.tipo ~= TIPO_SKALARO or dua.tipo ~= TIPO_SKALARO
                or tria.tipo ~= TIPO_SKALARO or kvara.tipo ~= TIPO_SKALARO then
            diagnozi("type error", konstruilo,
                "cmykcolor constructor requires four Scalar arguments")
        end

        self:aldoni_anstatauxon(konstruilo.komenca_indekso, konstruilo.fina_indekso, "")

        return {
            tipo = TIPO_CMYK_KOLORO,
            komenca_indekso = konstruilo.komenca_indekso,
            fina_indekso = fermo.fina_indekso,
        }
    end

    local unua = self:analizi_esprimon()
    self:postuli("COMMA", "expected ',' in " .. konstruilo["text"] .. " constructor")
    local dua = self:analizi_esprimon()
    local fermo = self:postuli("RPAREN", "expected ')' after " .. konstruilo["text"] .. " constructor")

    self:kontroli_koordinatan_paron(konstruilo, unua.tipo, dua.tipo,
        konstruilo["text"] .. " constructor requires two Scalar or two Length arguments, or one of each")

    self:aldoni_anstatauxon(konstruilo.komenca_indekso, konstruilo.fina_indekso, "")

    return {
        tipo = konstruila_tipo,
        komenca_indekso = konstruilo.komenca_indekso,
        fina_indekso = fermo.fina_indekso,
    }
end

-- dashpattern(...) を解析する
function Analizilo:analizi_strekomotivan_vokon(nomo)
    self:postuli("LPAREN", "expected '(' after dashpattern")
    if self.nuna["kind"] ~= "IDENTIFIER" or self.nuna["text"] ~= "on" then
        diagnozi("syntax error", self.nuna,
            "dashpattern must start with on",
            disponeblaj_strekomotivaj_signaturoj)
    end

    while true do
        local on_sxlosilvorto = self:antauxenigi()
        local on_valoro = self:analizi_esprimon()
        if on_valoro.tipo ~= TIPO_SKALARO and on_valoro.tipo ~= TIPO_LONGO then
            diagnozi("type error", on_sxlosilvorto,
                string.format("dashpattern on requires Scalar or Length, got %s", on_valoro.tipo),
                disponeblaj_strekomotivaj_signaturoj)
        end

        if self.nuna["kind"] ~= "IDENTIFIER" or self.nuna["text"] ~= "off" then
            diagnozi("syntax error", self.nuna,
                "expected off in dashpattern",
                disponeblaj_strekomotivaj_signaturoj)
        end
        self:antauxenigi()
        local off_valoro = self:analizi_esprimon()
        if off_valoro.tipo ~= TIPO_SKALARO and off_valoro.tipo ~= TIPO_LONGO then
            diagnozi("type error", on_sxlosilvorto,
                string.format("dashpattern off requires Scalar or Length, got %s", off_valoro.tipo),
                disponeblaj_strekomotivaj_signaturoj)
        end

        if self.nuna["kind"] == "IDENTIFIER" and self.nuna["text"] == "on" then
            -- continue with another on/off pair
        elseif self.nuna["kind"] == "RPAREN" then
            break
        else
            diagnozi("syntax error", self.nuna,
                "expected on or ')' in dashpattern",
                disponeblaj_strekomotivaj_signaturoj)
        end
    end

    local fermo = self:postuli("RPAREN", "expected ')' after dashpattern")
    return {
        tipo = TIPO_STREKOMOTIVO,
        komenca_indekso = nomo.komenca_indekso,
        fina_indekso = fermo.fina_indekso,
    }
end

-- 破線模様を解析する
function Analizilo:analizi_strekomotivon()
    local strekomotivo

    if self.nuna["kind"] == "DASH_PATTERN_VALUE" then
        local valoro = self:antauxenigi()
        strekomotivo = {
            tipo = TIPO_STREKOMOTIVO,
            komenca_indekso = valoro.komenca_indekso,
            fina_indekso = valoro.fina_indekso,
        }
    elseif self.nuna["kind"] == "IDENTIFIER" and self.nuna["text"] == "dashpattern" then
        strekomotivo = self:analizi_strekomotivan_vokon(self:antauxenigi())
    else
        diagnozi("type error", self.nuna,
            "dashed requires evenly, withdots, or dashpattern(...)",
            disponeblaj_strekomotivaj_signaturoj)
    end

    while self.nuna["kind"] == "SCALED" do
        local operatoro = self:antauxenigi()
        local skalo = self:analizi_transforman_operandon()
        if skalo.tipo ~= TIPO_SKALARO then
            diagnozi("type error", operatoro,
                string.format("DashPattern scaled %s is undefined", skalo.tipo),
                disponeblaj_strekomotivaj_signaturoj)
        end
        strekomotivo.fina_indekso = skalo.fina_indekso
    end

    return strekomotivo
end

-- withopacity の引数を解析する
function Analizilo:analizi_opakecan_argumenton(modifilo)
    local opakeco = self:analizi_esprimon()
    if opakeco.tipo == TIPO_SKALARO then
        return opakeco
    end
    if opakeco.tipo == TIPO_PUNKTO then
        return opakeco
    end
    diagnozi("type error", modifilo,
        string.format("withopacity requires Scalar or (Scalar, Scalar), got %s", opakeco.tipo),
        disponeblaj_opakecaj_signaturoj)
end

-- 描画修飾子を解析する
function Analizilo:analizi_desegnajn_modifilojn(esprima_tipo, disponeblaj, permesi_plumon)
    local vidis_plumon = false
    local vidis_koloron = false
    local vidis_diafaneco = false
    local vidis_strekojn = false
    local vidis_opakeco = false

    while self.nuna["kind"] == "WITHPEN" or self.nuna["kind"] == "WITHCOLOR"
            or self.nuna["kind"] == "WITHTRANSPARENCY"
            or self.nuna["kind"] == "WITHOPACITY"
            or self.nuna["kind"] == "DASHED" do
        if self.nuna["kind"] == "WITHPEN" then
            local modifilo = self:antauxenigi()
            if not permesi_plumon then
                diagnozi("type error", modifilo,
                    "withpen is only allowed on Path draws",
                    disponeblaj)
            end
            if vidis_plumon then
                diagnozi("type error", modifilo,
                    "withpen may appear at most once",
                    disponeblaj)
            end
            if not estas_voja(esprima_tipo) then
                diagnozi("type error", modifilo,
                    "withpen is only allowed on Path draws",
                    disponeblaj)
            end
            local plumo = self:analizi_esprimon()
            if plumo.tipo ~= TIPO_PLUMO then
                diagnozi("type error", modifilo,
                    string.format("withpen requires Pen, got %s", plumo.tipo))
            end
            vidis_plumon = true
        elseif self.nuna["kind"] == "WITHCOLOR" then
            local modifilo = self:antauxenigi()
            if vidis_koloron then
                diagnozi("type error", modifilo,
                    "withcolor may appear at most once",
                    disponeblaj)
            end
            local koloro = self:analizi_esprimon()
            if koloro.tipo ~= TIPO_KOLORO and koloro.tipo ~= TIPO_CMYK_KOLORO then
                diagnozi("type error", modifilo,
                    string.format("withcolor requires Color or CmykColor, got %s", koloro.tipo))
            end
            vidis_koloron = true
        elseif self.nuna["kind"] == "WITHTRANSPARENCY" then
            local modifilo = self:antauxenigi()
            if vidis_diafaneco then
                diagnozi("type error", modifilo,
                    "withtransparency may appear at most once",
                    disponeblaj)
            end
            if vidis_opakeco then
                diagnozi("type error", modifilo,
                    "withtransparency and withopacity may not be combined",
                    disponeblaj)
            end
            self:postuli("LPAREN", "expected '(' after withtransparency")
            if self.nuna["kind"] == "STRING" then
                local regximo = self:antauxenigi()
                if not diafanaj_miksaregximoj[regximo.valoro] then
                    diagnozi("type error", regximo,
                        string.format("unknown mix mode %q", regximo.valoro),
                        disponeblaj_miksaregximoj)
                end
            else
                local alternativo = self:analizi_esprimon()
                if alternativo.tipo ~= TIPO_SKALARO then
                    diagnozi("type error", modifilo,
                        string.format(
                            "withtransparency mix mode requires Scalar or a known name, got %s",
                            alternativo.tipo),
                        disponeblaj)
                end
            end
            self:postuli("COMMA", "expected ',' in withtransparency")
            local faktoro = self:analizi_esprimon()
            self:postuli("RPAREN", "expected ')' after withtransparency arguments")
            if faktoro.tipo ~= TIPO_SKALARO then
                diagnozi("type error", modifilo,
                    string.format("withtransparency opacity requires Scalar, got %s", faktoro.tipo),
                    disponeblaj)
            end
            vidis_diafaneco = true
        elseif self.nuna["kind"] == "WITHOPACITY" then
            local modifilo = self:antauxenigi()
            if vidis_opakeco then
                diagnozi("type error", modifilo,
                    "withopacity may appear at most once",
                    disponeblaj)
            end
            if vidis_diafaneco then
                diagnozi("type error", modifilo,
                    "withopacity and withtransparency may not be combined",
                    disponeblaj)
            end
            self:analizi_opakecan_argumenton(modifilo)
            vidis_opakeco = true
        elseif self.nuna["kind"] == "DASHED" then
            local modifilo = self:antauxenigi()
            if vidis_strekojn then
                diagnozi("type error", modifilo,
                    "dashed may appear at most once",
                    disponeblaj)
            end
            self:analizi_strekomotivon()
            vidis_strekojn = true
        end
    end
end

-- draw / fill / drawarrow を解析する
function Analizilo:analizi_desegnan_ordonon(speco)
    local priskribo = desegnaj_komandaj_priskriboj[speco]
    local sxlosilvorto = self:postuli(speco)
    local esprimo = self:analizi_esprimon()

    if not priskribo.validigi(esprimo.tipo) then
        diagnozi("type error", sxlosilvorto,
            priskribo.tipa_eraro(sxlosilvorto["text"], esprimo.tipo),
            priskribo.disponeblaj)
    end

    self:analizi_desegnajn_modifilojn(esprimo.tipo, priskribo.disponeblaj, priskribo.permesi_plumon)
    self:postuli("SEMICOLON", "expected ';' after " .. sxlosilvorto["text"])
end

-- image(...) を解析する
function Analizilo:analizi_bildon()
    local sxlosilvorto = self:postuli("IMAGE")
    self:postuli("LPAREN", "expected '(' after image")

    while self.nuna["kind"] ~= "RPAREN" do
        if self.nuna["kind"] == "EOF" then
            diagnozi("syntax error", sxlosilvorto, "unterminated image expression")
        end
        self:analizi_ordonon()
    end

    local fermo = self:postuli("RPAREN", "expected ')' after image body")
    return {
        tipo = TIPO_BILDO,
        komenca_indekso = sxlosilvorto.komenca_indekso,
        fina_indekso = fermo.fina_indekso,
    }
end

-- boundingbox / bbox を解析する
function Analizilo:analizi_cxirkauxkadron()
    local sxlosilvorto = self:postuli("BOUNDINGBOX")
    local operando = self:analizi_primaron()
    if operando.tipo ~= TIPO_BILDO and not estas_voja(operando.tipo) then
        diagnozi("type error", sxlosilvorto,
            string.format("%s requires Picture or Path, got %s", sxlosilvorto["text"], operando.tipo),
            disponeblaj_cxirkauxkadraj_signaturoj)
    end
    return {
        tipo = TIPO_FERMITA_VOJO,
        komenca_indekso = sxlosilvorto.komenca_indekso,
        fina_indekso = operando.fina_indekso,
    }
end

-- パス演算のオペランドを解析する
function Analizilo:analizi_vojan_operandon()
    if self.nuna["kind"] == "REVERSE" then
        return self:apliki_prefiksan_operatoron(prefiksaj_operatoraj_reguloj.REVERSE, function()
            return self:analizi_vojan_operandon()
        end)
    end
    return self:analizi_primaron()
end

-- point/direction/subpath of を解析する
function Analizilo:analizi_vojan_informpeton()
    local sxlosilvorto = self:antauxenigi()
    local unua
    local dua
    local disponeblaj
    local rezulta_tipo

    if sxlosilvorto["kind"] == "SUBPATH" then
        self:postuli("LPAREN", "expected '(' after subpath")
        unua = self:analizi_esprimon()
        self:postuli("COMMA", "expected ',' between subpath parameters")
        dua = self:analizi_esprimon()
        self:postuli("RPAREN", "expected ')' after subpath parameters")
        disponeblaj = disponeblaj_subvojaj_signaturoj
        rezulta_tipo = TIPO_VOJO
        if unua.tipo ~= TIPO_SKALARO or dua.tipo ~= TIPO_SKALARO then
            diagnozi("type error", sxlosilvorto,
                string.format("subpath parameters require Scalar, got %s and %s",
                    unua.tipo, dua.tipo), disponeblaj)
        end
    else
        unua = self:analizi_esprimon()
        if sxlosilvorto["kind"] == "DIRECTION" then
            disponeblaj = disponeblaj_direkto_el_signaturoj
            rezulta_tipo = TIPO_VEKTORO
        else
            disponeblaj = disponeblaj_punkto_el_signaturoj
            rezulta_tipo = TIPO_PUNKTO
        end
        if unua.tipo ~= TIPO_SKALARO then
            diagnozi("type error", sxlosilvorto,
                string.format("%s parameter requires Scalar, got %s",
                    sxlosilvorto["text"], unua.tipo), disponeblaj)
        end
    end

    self:postuli("OF", "expected 'of' in " .. sxlosilvorto["text"] .. " expression")
    local vojo = self:analizi_vojan_operandon()
    if not estas_voja(vojo.tipo) then
        diagnozi("type error", sxlosilvorto,
            string.format("%s requires Path after 'of', got %s",
                sxlosilvorto["text"], vojo.tipo), disponeblaj)
    end

    return {
        tipo = rezulta_tipo,
        komenca_indekso = sxlosilvorto.komenca_indekso,
        fina_indekso = vojo.fina_indekso,
    }
end

-- point t of p 形式を解析する
function Analizilo:analizi_punktan_formon()
    local sxlosilvorto = self:antauxenigi()
    local parametro

    if self.nuna["kind"] == "LPAREN" then
        self:antauxenigi()
        parametro = self:analizi_esprimon()
        if self.nuna["kind"] == "COMMA" then
            self:antauxenigi()
            local dua = self:analizi_esprimon()
            local fermo = self:postuli("RPAREN", "expected ')' after point constructor")
            self:kontroli_koordinatan_paron(sxlosilvorto, parametro.tipo, dua.tipo,
                "point constructor requires two Scalar or two Length arguments, or one of each")
            self:aldoni_anstatauxon(sxlosilvorto.komenca_indekso, sxlosilvorto.fina_indekso, "")
            return {
                tipo = TIPO_PUNKTO,
                komenca_indekso = sxlosilvorto.komenca_indekso,
                fina_indekso = fermo.fina_indekso,
            }
        end
        self:postuli("RPAREN", "expected ')' after point parameter")
    else
        parametro = self:analizi_esprimon()
    end

    if parametro.tipo ~= TIPO_SKALARO then
        diagnozi("type error", sxlosilvorto,
            string.format("point parameter requires Scalar, got %s", parametro.tipo),
            disponeblaj_punkto_el_signaturoj)
    end
    self:postuli("OF", "expected 'of' in point expression")
    local vojo = self:analizi_vojan_operandon()
    if not estas_voja(vojo.tipo) then
        diagnozi("type error", sxlosilvorto,
            string.format("point requires Path after 'of', got %s", vojo.tipo),
            disponeblaj_punkto_el_signaturoj)
    end
    return {
        tipo = TIPO_PUNKTO,
        komenca_indekso = sxlosilvorto.komenca_indekso,
        fina_indekso = vojo.fina_indekso,
    }
end

-- 一次式を解析する
function Analizilo:analizi_primaron()
    if self.nuna["kind"] == "FOR" then
        return self:analizi_poran_esprimon()
    elseif self.nuna["kind"] == "IF" then
        return self:analizi_se_esprimon()
    elseif self.nuna["kind"] == "IDENTIFIER" and self.nuna["text"] == "unchecked"
            and self.sekva["kind"] == "TYPE" then
        return self:analizi_nekontrolitan_esprimon()
    elseif self.nuna["kind"] == "NUMBER" then
        local nombro = self:antauxenigi()
        return {
            tipo = TIPO_SKALARO,
            komenca_indekso = nombro.komenca_indekso,
            fina_indekso = nombro.fina_indekso,
        }
    elseif self.nuna["kind"] == "LENGTH_LITERAL" then
        local literalo = self:antauxenigi()
        return {
            tipo = TIPO_LONGO,
            komenca_indekso = literalo.komenca_indekso,
            fina_indekso = literalo.fina_indekso,
        }
    elseif self.nuna["kind"] == "ANGLE_LITERAL" then
        local literalo = self:antauxenigi()
        self:aldoni_anstatauxon(literalo.unuo_komenco, literalo.fina_indekso, "")
        return {
            tipo = TIPO_ANGULO,
            komenca_indekso = literalo.komenca_indekso,
            fina_indekso = literalo.fina_indekso,
        }
    elseif self.nuna["kind"] == "PEN_VALUE" then
        local valoro = self:antauxenigi()
        return {
            tipo = TIPO_PLUMO,
            komenca_indekso = valoro.komenca_indekso,
            fina_indekso = valoro.fina_indekso,
        }
    elseif self.nuna["kind"] == "PATH_VALUE" then
        local valoro = self:antauxenigi()
        return {
            tipo = TIPO_FERMITA_VOJO,
            komenca_indekso = valoro.komenca_indekso,
            fina_indekso = valoro.fina_indekso,
        }
    elseif self.nuna["kind"] == "TRANSFORM_VALUE" then
        local valoro = self:antauxenigi()
        return {
            tipo = TIPO_TRANSFORMO,
            komenca_indekso = valoro.komenca_indekso,
            fina_indekso = valoro.fina_indekso,
        }
    elseif self.nuna["kind"] == "PICTURE_VALUE" then
        local valoro = self:antauxenigi()
        return {
            tipo = TIPO_BILDO,
            komenca_indekso = valoro.komenca_indekso,
            fina_indekso = valoro.fina_indekso,
        }
    elseif self.nuna["kind"] == "COLOR_VALUE" then
        local valoro = self:antauxenigi()
        return {
            tipo = TIPO_KOLORO,
            komenca_indekso = valoro.komenca_indekso,
            fina_indekso = valoro.fina_indekso,
        }
    elseif self.nuna["kind"] == "BOOLEAN_VALUE" then
        local valoro = self:antauxenigi()
        return {
            tipo = TIPO_BULEA,
            komenca_indekso = valoro.komenca_indekso,
            fina_indekso = valoro.fina_indekso,
        }
    elseif self.nuna["kind"] == "IMAGE" then
        return self:analizi_bildon()
    elseif self.nuna["kind"] == "BOUNDINGBOX" then
        return self:analizi_cxirkauxkadron()
    elseif self.nuna["kind"] == "DIRECTION" or self.nuna["kind"] == "SUBPATH" then
        return self:analizi_vojan_informpeton()
    elseif self.nuna["kind"] == "TYPE" and self.nuna["text"] == "point" then
        return self:analizi_punktan_formon()
    elseif self.nuna["kind"] == "IDENTIFIER" then
        local nomo = self:antauxenigi()
        local solvita_nomo = self:solvi_identigilan_nomon(nomo["text"])
        if self:operatora_nivelo(nomo["text"]) or self:operatora_nivelo(solvita_nomo) then
            diagnozi("type error", nomo, nomo["text"] .. " is an operator")
        end
        if self.nuna["kind"] == "LPAREN" then
            if self.sufiksa_kasxnomo and nomo["text"] == self.sufiksa_kasxnomo.de then
                local kasxnomita = {
                    ["kind"] = nomo["kind"],
                    ["text"] = solvita_nomo,
                    komenca_indekso = nomo.komenca_indekso,
                    fina_indekso = nomo.fina_indekso,
                    ["line"] = nomo["line"],
                    ["column"] = nomo["column"],
                }
                return self:analizi_vokon(kasxnomita)
            end
            return self:analizi_vokon(nomo)
        end
        if self.funkcioj[solvita_nomo] then
            local signaturo = self.funkcioj[solvita_nomo]
            if signaturo.ordono then
                diagnozi("type error", nomo, solvita_nomo .. " is a statement macro")
            end
            if #signaturo.parametroj == 0 then
                return {
                    tipo = signaturo.rezulto,
                    komenca_indekso = nomo.komenca_indekso,
                    fina_indekso = nomo.fina_indekso,
                }
            end
            diagnozi("type error", nomo, solvita_nomo .. " is a function and must be called")
        end
        local tipnomo = self.medio[solvita_nomo]
        if not tipnomo then
            diagnozi("name error", nomo, "undeclared identifier " .. solvita_nomo)
        end
        if self.tabelaj_variabloj[solvita_nomo] then
            if self.nuna["kind"] == "LBRACKET" then
                return self:analizi_tabelan_atingon(nomo)
            end
            diagnozi("type error", nomo,
                string.format("%s is an array and requires a subscript", solvita_nomo))
        end
        return {
            tipo = tipnomo,
            komenca_indekso = nomo.komenca_indekso,
            fina_indekso = nomo.fina_indekso,
            asignable = true,
            ["name"] = solvita_nomo,
        }
    elseif self.nuna["kind"] == "TYPE" then
        return self:analizi_konstruilon()
    elseif self.nuna["kind"] == "STRING" then
        local valoro = self:antauxenigi()
        return {
            tipo = TIPO_CXENO,
            komenca_indekso = valoro.komenca_indekso,
            fina_indekso = valoro.fina_indekso,
        }
    elseif self.nuna["kind"] == "LPAREN" then
        local malfermo = self:antauxenigi()
        local unua = self:analizi_esprimon()
        if self.nuna["kind"] == "COMMA" then
            self:antauxenigi()
            local dua = self:analizi_esprimon()
            if self.nuna["kind"] == "COMMA" then
                diagnozi("syntax error", self.nuna,
                    "raw pair has two coordinates; use color(...) or cmykcolor(...) for color literals")
            end
            local fermo = self:postuli("RPAREN", "expected ')' after pair")
            self:kontroli_koordinatan_paron(malfermo, unua.tipo, dua.tipo,
                "raw pair requires two Scalar or two Length coordinates, or one of each",
                disponeblaj_nudparaj_signaturoj)
            return {
                tipo = TIPO_PUNKTO,
                komenca_indekso = malfermo.komenca_indekso,
                fina_indekso = fermo.fina_indekso,
            }
        end
        local fermo = self:postuli("RPAREN", "expected ')'")
        unua.komenca_indekso = malfermo.komenca_indekso
        unua.fina_indekso = fermo.fina_indekso
        return unua
    end

    diagnozi("syntax error", self.nuna, "expected an expression")
end

-- unchecked 式を解析する
function Analizilo:analizi_nekontrolitan_esprimon()
    local sxlosilvorto = self:antauxenigi()
    local tipa_jxetono = self:postuli("TYPE", "expected a result type after unchecked")
    local rezulta_tipo = deklaraj_tipoj[tipa_jxetono["text"]]
    if self.nuna["kind"] ~= "LBRACE" then
        diagnozi("syntax error", self.nuna, "expected '{' after unchecked result type")
    end
    local malferma_kunigo = self.nuna
    local kruda = self.leksilo:skani_krudan_kunigan_korpon(malferma_kunigo, "unchecked expression")
    local korpo = self.fonto:sub(kruda.korpa_komenco, kruda.korpa_fino)
    if korpo:match("^%s*$") then
        diagnozi("syntax error", malferma_kunigo, "unchecked expression must not be empty")
    end

    self:aldoni_anstatauxon(sxlosilvorto.komenca_indekso, tipa_jxetono.fina_indekso, nil, true)
    self:aldoni_anstatauxon(malferma_kunigo.komenca_indekso, malferma_kunigo.fina_indekso, "(")
    self:aldoni_anstatauxon(kruda.ferma_jxetono.komenca_indekso, kruda.ferma_jxetono.fina_indekso, ")")
    self:sinkronigi_post_kruda_skano()

    return {
        tipo = rezulta_tipo,
        komenca_indekso = sxlosilvorto.komenca_indekso,
        fina_indekso = kruda.ferma_jxetono.fina_indekso,
    }
end

local nesubtenataj_parametraj_specoj = {
    ["suffix"] = true,
    ["text"] = true,
    ["primary"] = true,
    ["secondary"] = true,
    ["tertiary"] = true,
}

local operatoraj_difinaj_niveloj = {
    PRIMARYDEF = "primary",
    SECONDARYDEF = "secondary",
    TERTIARYDEF = "tertiary",
}

-- 関数シグネチャを診断用に書く
local function formatumi_funkcian_signaturon(nomo, signaturo)
    local rezulto = signaturo.ordono and "Statement" or signaturo.rezulto
    local parametroj = #signaturo.parametroj == 0 and "()" or table.concat(signaturo.parametroj, " × ")
    return nomo .. " : " .. parametroj .. " -> " .. rezulto
end

-- 呼び出しの引数を検査して閉じる
function Analizilo:fini_vokon(nomo, signaturo)
    self:postuli("LPAREN", "expected '(' after " .. nomo["text"])
    local argumentoj = { }
    if self.nuna["kind"] ~= "RPAREN" then
        while true do
            argumentoj[#argumentoj + 1] = self:analizi_esprimon()
            if self.nuna["kind"] ~= "COMMA" then
                break
            end
            self:antauxenigi()
        end
    end
    local fermo = self:postuli("RPAREN", "expected ')' after arguments")

    if #argumentoj ~= #signaturo.parametroj then
        diagnozi("type error", nomo,
            string.format("%s expects %d argument(s), got %d",
                nomo["text"], #signaturo.parametroj, #argumentoj),
            { formatumi_funkcian_signaturon(nomo["text"], signaturo) })
    end

    for indekso, argumento in ipairs(argumentoj) do
        if not estas_asignable(argumento.tipo, signaturo.parametroj[indekso]) then
            diagnozi("type error", nomo,
                string.format("%s argument %d requires %s, got %s",
                    nomo["text"], indekso, signaturo.parametroj[indekso], argumento.tipo),
                { formatumi_funkcian_signaturon(nomo["text"], signaturo) })
        end
    end

    return fermo
end

-- 関数呼び出しを解析する
function Analizilo:analizi_vokon(nomo)
    local signaturo = self.funkcioj[nomo["text"]]
    if not signaturo then
        if self.medio[nomo["text"]] then
            diagnozi("type error", nomo, nomo["text"] .. " is not a function")
        end
        diagnozi("name error", nomo, "undeclared identifier " .. nomo["text"])
    end

    if signaturo.ordono then
        diagnozi("type error", nomo, nomo["text"] .. " is a statement macro")
    end

    local fermo = self:fini_vokon(nomo, signaturo)
    return {
        tipo = signaturo.rezulto,
        komenca_indekso = nomo.komenca_indekso,
        fina_indekso = fermo.fina_indekso,
    }
end

-- 文マクロの呼び出しを解析する
function Analizilo:analizi_makroan_ordonon()
    local nomo = self:antauxenigi()
    local signaturo = self.funkcioj[nomo["text"]]
    if self.nuna["kind"] == "LPAREN" then
        self:fini_vokon(nomo, signaturo)
    elseif #signaturo.parametroj ~= 0 then
        diagnozi("type error", nomo, nomo["text"] .. " is a function and must be called")
    end
    self:postuli("SEMICOLON", "expected ';' after " .. nomo["text"])
end

-- 型付き expr 引数並びを解析する
function Analizilo:analizi_tipajn_parametrojn(makroa_nomo, forvisxi_tipojn)
    if self.nuna["kind"] == "IDENTIFIER" and nesubtenataj_parametraj_specoj[self.nuna["text"]] then
        diagnozi("syntax error", self.nuna,
            self.nuna["text"] .. " parameters are not supported; only expr parameters are allowed")
    end
    self:postuli("EXPR", "expected 'expr' parameter kind")

    local parametroj = { }
    local parametraj_tipoj = { }
    local viditaj = { }

    while true do
        local tipa_jxetono = self:postuli("TYPE", "expected a parameter type")
        local parametra_nomo = self:postuli("IDENTIFIER", "expected a parameter name")

        if parametra_nomo["text"] == makroa_nomo then
            diagnozi("declaration error", parametra_nomo,
                "parameter " .. parametra_nomo["text"] .. " shadows the function name")
        end
        if viditaj[parametra_nomo["text"]] then
            diagnozi("declaration error", parametra_nomo,
                "duplicate parameter " .. parametra_nomo["text"])
        end
        if self.funkcioj[parametra_nomo["text"]] then
            diagnozi("declaration error", parametra_nomo,
                "parameter " .. parametra_nomo["text"] .. " shadows a function")
        end
        if self:operatora_nivelo(parametra_nomo["text"]) then
            diagnozi("declaration error", parametra_nomo,
                "parameter " .. parametra_nomo["text"] .. " shadows an operator")
        end

        viditaj[parametra_nomo["text"]] = true
        local parametra_tipo = deklaraj_tipoj[tipa_jxetono["text"]]
        parametroj[#parametroj + 1] = {
            ["name"] = parametra_nomo["text"],
            tipo = parametra_tipo,
        }
        parametraj_tipoj[#parametraj_tipoj + 1] = parametra_tipo
        if forvisxi_tipojn ~= false then
            self:aldoni_anstatauxon(tipa_jxetono.komenca_indekso, tipa_jxetono.fina_indekso, "")
        end

        if self.nuna["kind"] ~= "COMMA" then
            break
        end
        self:antauxenigi()
    end

    self:postuli("RPAREN", "expected ')' after parameters")
    return parametroj, parametraj_tipoj
end

-- extern def の先頭か
function Analizilo:estas_ekstera_deklaro()
    return self.nuna["kind"] == "IDENTIFIER"
        and self.nuna["text"] == "extern"
        and self.sekva["kind"] == "DEF"
end

-- extern 宣言を解析する
function Analizilo:analizi_eksteran_deklaron()
    local sxlosilvorto = self:antauxenigi()
    self:postuli("DEF", "expected 'def' after extern")
    local nomo = self:postuli("IDENTIFIER", "expected a function name after extern def")

    if self.medio[nomo["text"]] or self.funkcioj[nomo["text"]]
            or self:operatora_nivelo(nomo["text"]) then
        diagnozi("declaration error", nomo, "duplicate declaration of " .. nomo["text"])
    end

    local parametraj_tipoj = { }
    if self.nuna["kind"] == "LPAREN" then
        self:antauxenigi()
        if self.nuna["kind"] ~= "RPAREN" then
            local _
            _, parametraj_tipoj = self:analizi_tipajn_parametrojn(nomo["text"], false)
        else
            self:antauxenigi()
        end
    end

    local signaturo = {
        parametroj = parametraj_tipoj,
        ekstera = true,
    }
    if self.nuna["kind"] == "COLON" then
        self:antauxenigi()
        local revena_jxetono = self:postuli("TYPE", "expected a return type")
        signaturo.rezulto = deklaraj_tipoj[revena_jxetono["text"]]
    elseif self.nuna["kind"] == "SEMICOLON" then
        signaturo.ordono = true
    else
        diagnozi("syntax error", self.nuna,
            "expected ':' for an expression macro or ';' for a statement macro")
    end

    local punktokomo = self:postuli("SEMICOLON", "expected ';' after extern declaration")
    self.funkcioj[nomo["text"]] = signaturo
    self:aldoni_anstatauxon(sxlosilvorto.komenca_indekso, punktokomo.fina_indekso, nil, true)
end

-- 文マクロ呼び出しの先頭か
function Analizilo:estas_ordona_makroa_voko()
    if self.nuna["kind"] ~= "IDENTIFIER" then
        return false
    end
    local signaturo = self.funkcioj[self.nuna["text"]]
    if not signaturo or not signaturo.ordono then
        return false
    end
    if self.sekva["kind"] == "LPAREN" then
        return true
    end
    return #signaturo.parametroj == 0 and self.sekva["kind"] == "SEMICOLON"
end

-- 型環境を複製する
function Analizilo:kopii_medion(fonto)
    local konservita = { }
    for sxlosilo, tipnomo in pairs(fonto or self.medio) do
        konservita[sxlosilo] = tipnomo
    end
    return konservita
end

-- 構造を持つ文の先頭か
function Analizilo:estas_struktura_ordono()
    local speco = self.nuna["kind"]
    if self:estas_ekstera_deklaro() then
        return true
    end
    if speco == "TYPE" and self.sekva["kind"] ~= "LPAREN" then
        return true
    end
    if speco == "IF" or speco == "FOR" or speco == "FORSUFFIXES" or speco == "FOREVER"
            or speco == "DEF" or speco == "VARDEF"
            or speco == "UNTYPED" or speco == "DRAW" or speco == "FILL"
            or speco == "DRAWARROW" or speco == "PRIMARYDEF"
            or speco == "SECONDARYDEF" or speco == "TERTIARYDEF" then
        return true
    end
    return self:estas_ordona_makroa_voko()
end

-- if 分岐内で禁止する定義か
function Analizilo:estas_se_branxa_difino()
    local speco = self.nuna["kind"]
    return self:estas_ekstera_deklaro()
        or speco == "DEF" or speco == "VARDEF"
        or speco == "PRIMARYDEF" or speco == "SECONDARYDEF" or speco == "TERTIARYDEF"
end

-- if の一文分岐を解析する
function Analizilo:analizi_se_branxon(ekstera_medio)
    self.medio = self:kopii_medion(ekstera_medio)
    while self.nuna["kind"] ~= "ELSEIF" and self.nuna["kind"] ~= "ELSE"
            and self.nuna["kind"] ~= "FI" and self.nuna["kind"] ~= "ENDFOR"
            and self.nuna["kind"] ~= "ENDDEF" and self.nuna["kind"] ~= "RPAREN"
            and self.nuna["kind"] ~= "EOF" do
        if self.nuna["kind"] == "EXITIF" or self.nuna["kind"] == "EXITUNLESS" then
            self:analizi_iteracian_finilon()
        elseif self:estas_se_branxa_difino() then
            diagnozi("declaration error", self.nuna,
                "macro, operator, and external definitions are not supported inside typed if branches")
        else
            self:analizi_ordonon()
        end
    end
end

-- if / elseif の条件を解析する
function Analizilo:analizi_se_kondicxon(sxlosilvorto)
    local kondicxo = self:analizi_esprimon()
    if kondicxo.tipo ~= TIPO_BULEA then
        diagnozi("type error", sxlosilvorto,
            string.format("%s condition requires Boolean, got %s", sxlosilvorto["text"], kondicxo.tipo))
    end
    self:postuli("COLON", "expected ':' after " .. sxlosilvorto["text"] .. " condition")
end

-- 対になる終端の次の字句を先読みする
function Analizilo:jxetono_post_kongruo(malferma_speco, ferma_speco)
    local leksilo = self.leksilo
    local konservita_indekso = leksilo.indekso
    local konservita_linio = leksilo["line"]
    local konservita_kolumno = leksilo["column"]
    local profundo = 1
    local kuniga_profundo = 0
    local jxetono = self.sekva

    while jxetono["kind"] ~= "EOF" do
        if jxetono["kind"] == "LBRACE" then
            kuniga_profundo = kuniga_profundo + 1
        elseif jxetono["kind"] == "RBRACE" then
            if kuniga_profundo > 0 then
                kuniga_profundo = kuniga_profundo - 1
            end
        elseif kuniga_profundo == 0 then
            if jxetono["kind"] == malferma_speco then
                profundo = profundo + 1
            elseif jxetono["kind"] == ferma_speco then
                profundo = profundo - 1
                if profundo == 0 then
                    local poste = leksilo:sekva_jxetono()
                    leksilo.indekso = konservita_indekso
                    leksilo["line"] = konservita_linio
                    leksilo["column"] = konservita_kolumno
                    return poste
                end
            end
        end
        jxetono = leksilo:sekva_jxetono()
    end

    leksilo.indekso = konservita_indekso
    leksilo["line"] = konservita_linio
    leksilo["column"] = konservita_kolumno
    return jxetono
end

-- 符号断片 if の分岐終端か
function Analizilo:estas_signa_fragmenta_finilo(speco)
    return speco == "FI" or speco == "ELSE" or speco == "ELSEIF"
end

-- 符号断片 if の分岐か
function Analizilo:estas_signa_fragmenta_branxo()
    if self:estas_signa_fragmenta_finilo(self.nuna["kind"]) then
        return true
    end
    return (self.nuna["kind"] == "MINUS" or self.nuna["kind"] == "PLUS")
        and self:estas_signa_fragmenta_finilo(self.sekva["kind"])
end

-- 符号断片 if の分岐を解析する
function Analizilo:analizi_signan_fragmentan_branxon()
    if self:estas_signa_fragmenta_finilo(self.nuna["kind"]) then
        return false
    end
    if self.nuna["kind"] == "MINUS"
            and self:estas_signa_fragmenta_finilo(self.sekva["kind"]) then
        self:antauxenigi()
        return true
    end
    diagnozi("syntax error", self.nuna,
        "token-fragment if branch must be empty or '-'")
end

-- 式形式 if の分岐を解析する
function Analizilo:analizi_se_espriman_branxon()
    if self.nuna["kind"] == "ELSEIF" or self.nuna["kind"] == "ELSE"
            or self.nuna["kind"] == "FI" or self.nuna["kind"] == "EOF"
            or self.nuna["kind"] == "ENDDEF" or self.nuna["kind"] == "SEMICOLON"
            or self.nuna["kind"] == "RPAREN" then
        diagnozi("syntax error", self.nuna,
            "expression-form if branch cannot be empty")
    end
    if self.nuna["kind"] ~= "IF" and self.nuna["kind"] ~= "FOR"
            and self:estas_struktura_ordono() then
        diagnozi("syntax error", self.nuna,
            "expression-form if branch must be a single expression")
    end
    local esprimo = self:analizi_esprimon()
    if self.nuna["kind"] ~= "ELSEIF" and self.nuna["kind"] ~= "ELSE"
            and self.nuna["kind"] ~= "FI" then
        diagnozi("syntax error", self.nuna,
            "expression-form if branch must be a single expression")
    end
    return esprimo
end

-- 符号断片 if を解析する
function Analizilo:analizi_se_signan_fragmenton(malfermo)
    local tiam_minuso = self:analizi_signan_fragmentan_branxon()

    if self.nuna["kind"] == "ELSEIF" then
        diagnozi("syntax error", self.nuna,
            "token-fragment if does not support elseif")
    end

    local alie_minuso = false
    if self.nuna["kind"] == "ELSE" then
        self:antauxenigi()
        self:postuli("COLON", "expected ':' after else")
        alie_minuso = self:analizi_signan_fragmentan_branxon()
        if self.nuna["kind"] == "ELSEIF" then
            diagnozi("syntax error", self.nuna, "elseif cannot appear after else")
        elseif self.nuna["kind"] == "ELSE" then
            diagnozi("syntax error", self.nuna, "duplicate else in typed if")
        end
    end

    local fermo = self:postuli("FI", "expected 'fi' to close typed if")
    if self.nuna["kind"] == "SEMICOLON" or self.nuna["kind"] == "EOF"
            or self.nuna["kind"] == "ENDDEF" or self.nuna["kind"] == "RPAREN"
            or self.nuna["kind"] == "FI" or self.nuna["kind"] == "ELSEIF"
            or self.nuna["kind"] == "ELSE" or self.nuna["kind"] == "ENDFOR"
            or self.nuna["kind"] == "COMMA" or self.nuna["kind"] == "PATHJOIN" then
        diagnozi("syntax error", fermo,
            "token-fragment if requires a following expression")
    end

    local operando = self:analizi_transformojn()
    if tiam_minuso or alie_minuso then
        if not self:unuopa_minuso_difinita(operando.tipo) then
            diagnozi("type error", malfermo,
                "unary - is undefined for " .. operando.tipo)
        end
    end

    return {
        tipo = operando.tipo,
        komenca_indekso = malfermo.komenca_indekso,
        fina_indekso = operando.fina_indekso,
    }
end

-- 式形式 if を解析する
function Analizilo:analizi_se_valoran_esprimon(malfermo)
    local branxoj = { }
    branxoj[#branxoj + 1] = self:analizi_se_espriman_branxon()

    while self.nuna["kind"] == "ELSEIF" do
        local sxlosilvorto = self:antauxenigi()
        self:analizi_se_kondicxon(sxlosilvorto)
        branxoj[#branxoj + 1] = self:analizi_se_espriman_branxon()
    end

    if self.nuna["kind"] ~= "ELSE" then
        diagnozi("syntax error", malfermo, "expression-form if requires else")
    end
    self:antauxenigi()
    self:postuli("COLON", "expected ':' after else")
    branxoj[#branxoj + 1] = self:analizi_se_espriman_branxon()
    if self.nuna["kind"] == "ELSEIF" then
        diagnozi("syntax error", self.nuna, "elseif cannot appear after else")
    elseif self.nuna["kind"] == "ELSE" then
        diagnozi("syntax error", self.nuna, "duplicate else in typed if")
    end

    local fermo = self:postuli("FI", "expected 'fi' to close typed if")

    local rezulta_tipo = branxoj[1].tipo
    for indekso = 2, #branxoj do
        local kunigita = kunigi_se_branxajn_tipojn(rezulta_tipo, branxoj[indekso].tipo)
        if not kunigita then
            diagnozi("type error", malfermo, string.format(
                "typed if branches have types %s and %s",
                rezulta_tipo, branxoj[indekso].tipo))
        end
        rezulta_tipo = kunigita
    end

    return {
        tipo = rezulta_tipo,
        komenca_indekso = malfermo.komenca_indekso,
        fina_indekso = fermo.fina_indekso,
    }
end

-- 式位置の if を符号断片と式形式に振り分ける
function Analizilo:analizi_se_esprimon()
    local malfermo = self:postuli("IF")
    self:analizi_se_kondicxon(malfermo)
    if self:estas_signa_fragmenta_branxo() then
        return self:analizi_se_signan_fragmenton(malfermo)
    end
    return self:analizi_se_valoran_esprimon(malfermo)
end

-- 文形式 if を解析する
function Analizilo:analizi_se_ordonon()
    local malfermo = self:postuli("IF")
    local ekstera_medio = self:kopii_medion()

    self:analizi_se_kondicxon(malfermo)
    self:analizi_se_branxon(ekstera_medio)

    while self.nuna["kind"] == "ELSEIF" do
        local sxlosilvorto = self:antauxenigi()
        self:analizi_se_kondicxon(sxlosilvorto)
        self:analizi_se_branxon(ekstera_medio)
    end

    if self.nuna["kind"] == "ELSE" then
        self:antauxenigi()
        self:postuli("COLON", "expected ':' after else")
        self:analizi_se_branxon(ekstera_medio)
        if self.nuna["kind"] == "ELSEIF" then
            diagnozi("syntax error", self.nuna, "elseif cannot appear after else")
        elseif self.nuna["kind"] == "ELSE" then
            diagnozi("syntax error", self.nuna, "duplicate else in typed if")
        end
    end

    if self.nuna["kind"] == "EOF" or self.nuna["kind"] == "ENDDEF"
            or self.nuna["kind"] == "RPAREN" or self.nuna["kind"] == "ENDFOR" then
        diagnozi("syntax error", malfermo, "unterminated typed if; expected 'fi;'")
    end
    self:postuli("FI", "expected 'fi' to close typed if")
    self:postuli("SEMICOLON", "expected ';' after fi")
    self.medio = ekstera_medio
end

-- for 範囲の upto / downto / step / until か
function Analizilo:estas_pora_intervala_sxlosilvorto(nomo)
    return self.nuna["kind"] == "IDENTIFIER" and self.nuna["text"] == nomo
end

-- for 範囲の Scalar 式を解析する
function Analizilo:analizi_skalaran_intervalan_esprimon(temo)
    local jxetono = self.nuna
    local esprimo = self:analizi_esprimon()
    if esprimo.tipo ~= TIPO_SKALARO then
        diagnozi("type error", jxetono,
            string.format("for %s requires Scalar, got %s", temo, esprimo.tipo))
    end
    return esprimo
end

-- exitif / exitunless を解析する
function Analizilo:analizi_iteracian_finilon()
    local sxlosilvorto = self:antauxenigi()
    local kondicxo = self:analizi_esprimon()
    if kondicxo.tipo ~= TIPO_BULEA then
        diagnozi("type error", sxlosilvorto,
            string.format("%s condition requires Boolean, got %s", sxlosilvorto["text"], kondicxo.tipo))
    end
    if self.nuna["kind"] == "SEMICOLON" then
        self:antauxenigi()
    end
end

-- ループ本体の終端か
function Analizilo:iteracia_korpa_fina_speco()
    return self.nuna["kind"] == "ENDFOR" or self.nuna["kind"] == "ENDDEF"
        or self.nuna["kind"] == "RPAREN" or self.nuna["kind"] == "EOF"
        or self.nuna["kind"] == "FI" or self.nuna["kind"] == "ELSEIF"
        or self.nuna["kind"] == "ELSE"
end

-- ループ本体を解析する
function Analizilo:analizi_iteracian_korpon(ekstera_medio, opcioj)
    opcioj = opcioj or { }
    self.medio = self:kopii_medion(ekstera_medio)
    if opcioj.iteracia_variablo then
        self.medio[opcioj.iteracia_variablo["text"]] = opcioj.iteracia_tipo or TIPO_SKALARO
    end
    while not self:iteracia_korpa_fina_speco() do
        if self.nuna["kind"] == "EXITIF" or self.nuna["kind"] == "EXITUNLESS" then
            self:analizi_iteracian_finilon()
        elseif opcioj.rifuzi_difinojn and self:estas_se_branxa_difino() then
            diagnozi("declaration error", self.nuna,
                opcioj.rifuzi_difinojn)
        else
            self:analizi_ordonon()
        end
    end
end

-- 次の [ が色補間リストかどうかを先読みする
function Analizilo:krampa_listo_havas_komon()
    if self.nuna["kind"] ~= "LBRACKET" then
        return false
    end
    local stato = self:konservi_leksilan_staton()
    self:antauxenigi()
    local profundo = 1
    local vidis_komon = false
    while profundo > 0 and self.nuna["kind"] ~= "EOF" do
        if self.nuna["kind"] == "LBRACKET" then
            profundo = profundo + 1
        elseif self.nuna["kind"] == "RBRACKET" then
            profundo = profundo - 1
        elseif self.nuna["kind"] == "COMMA" and profundo == 1 then
            vidis_komon = true
            break
        end
        self:antauxenigi()
    end
    self:restarigi_leksilan_staton(stato)
    return vidis_komon
end

-- 配列添字を解析する
function Analizilo:analizi_tabelan_atingon(nomo)
    local solvita = self:solvi_identigilan_nomon(nomo["text"])
    local informo = self.tabelaj_variabloj[solvita]
    local fermo
    for _ = 1, informo.rango do
        if self.nuna["kind"] ~= "LBRACKET" then
            diagnozi("type error", nomo,
                string.format("%s is a %d-dimensional array and requires %d subscripts",
                    solvita, informo.rango, informo.rango))
        end
        local malfermo = self:antauxenigi()
        local indekso = self:analizi_esprimon()
        fermo = self:postuli("RBRACKET", "expected ']' after array index")
        if indekso.tipo ~= TIPO_SKALARO then
            diagnozi("type error", malfermo,
                string.format("array index requires Scalar, got %s", indekso.tipo))
        end
    end
    if self.nuna["kind"] == "LBRACKET" and not self:krampa_listo_havas_komon() then
        diagnozi("type error", self.nuna,
            string.format("%s is a %d-dimensional array and does not take another subscript",
                solvita, informo.rango))
    end
    return {
        tipo = informo.tipo,
        komenca_indekso = nomo.komenca_indekso,
        fina_indekso = fermo.fina_indekso,
        asignable = true,
        ["name"] = solvita,
        tabela_atingo = true,
    }
end

-- for の頭部を解析する
function Analizilo:analizi_poran_kapon()
    local malfermo = self:postuli("FOR")
    local ekstera_medio = self:kopii_medion()
    local iteracia_variablo = self:postuli("IDENTIFIER", "expected a loop variable after for")
    local iteracia_tipo = TIPO_SKALARO

    if self.nuna["kind"] == "WITHIN" then
        self:antauxenigi()
        local bildo = self:analizi_esprimon()
        if bildo.tipo ~= TIPO_BILDO then
            diagnozi("type error", malfermo,
                string.format("for within requires Picture, got %s", bildo.tipo))
        end
        iteracia_tipo = TIPO_BILDO
        self:postuli("COLON", "expected ':' after for within picture")
        return malfermo, ekstera_medio, iteracia_variablo, iteracia_tipo
    end

    self:postuli("EQUALS", "expected '=' after for loop variable")
    self:analizi_skalaran_intervalan_esprimon("range")

    if self.nuna["kind"] == "COMMA" then
        while self.nuna["kind"] == "COMMA" do
            self:antauxenigi()
            self:analizi_skalaran_intervalan_esprimon("value")
        end
        self:postuli("COLON", "expected ':' after for value list")
        return malfermo, ekstera_medio, iteracia_variablo, iteracia_tipo
    end

    if self:estas_pora_intervala_sxlosilvorto("upto") or self:estas_pora_intervala_sxlosilvorto("downto") then
        self:antauxenigi()
        self:analizi_skalaran_intervalan_esprimon("range")
    elseif self:estas_pora_intervala_sxlosilvorto("step") then
        self:antauxenigi()
        self:analizi_skalaran_intervalan_esprimon("step")
        if not self:estas_pora_intervala_sxlosilvorto("until") then
            diagnozi("syntax error", self.nuna, "expected 'until' after for step")
        end
        self:antauxenigi()
        self:analizi_skalaran_intervalan_esprimon("range")
    else
        diagnozi("syntax error", self.nuna,
            "expected 'upto', 'downto', 'step', or a value list in typed for")
    end

    self:postuli("COLON", "expected ':' after for range")
    return malfermo, ekstera_medio, iteracia_variablo, iteracia_tipo
end

-- for の本体を解析する
function Analizilo:analizi_poran_korpon(ekstera_medio, iteracia_variablo, iteracia_tipo)
    self:analizi_iteracian_korpon(ekstera_medio, {
        rifuzi_difinojn = "macro, operator, and external definitions are not supported inside typed for bodies",
        iteracia_variablo = iteracia_variablo,
        iteracia_tipo = iteracia_tipo,
    })
end

-- 文形式 for を解析する
function Analizilo:analizi_poran_ordonon()
    local malfermo, ekstera_medio, iteracia_variablo, iteracia_tipo = self:analizi_poran_kapon()
    self:analizi_poran_korpon(ekstera_medio, iteracia_variablo, iteracia_tipo)

    if self.nuna["kind"] == "EOF" or self.nuna["kind"] == "ENDDEF"
            or self.nuna["kind"] == "RPAREN" or self.nuna["kind"] == "FI"
            or self.nuna["kind"] == "ELSEIF" or self.nuna["kind"] == "ELSE" then
        diagnozi("syntax error", malfermo, "unterminated typed for; expected 'endfor;'")
    end
    self:postuli("ENDFOR", "expected 'endfor' to close typed for")
    self:postuli("SEMICOLON", "expected ';' after endfor")
    self.medio = ekstera_medio
end

-- forever を解析する
function Analizilo:analizi_cxiaman_ordonon()
    local malfermo = self:postuli("FOREVER")
    self:postuli("COLON", "expected ':' after forever")
    local ekstera_medio = self:kopii_medion()
    self:analizi_iteracian_korpon(ekstera_medio, {
        rifuzi_difinojn = "macro, operator, and external definitions are not supported inside typed forever bodies",
    })

    if self.nuna["kind"] == "EOF" or self.nuna["kind"] == "ENDDEF"
            or self.nuna["kind"] == "RPAREN" or self.nuna["kind"] == "FI"
            or self.nuna["kind"] == "ELSEIF" or self.nuna["kind"] == "ELSE" then
        diagnozi("syntax error", malfermo, "unterminated typed forever; expected 'endfor;'")
    end
    self:postuli("ENDFOR", "expected 'endfor' to close typed forever")
    self:postuli("SEMICOLON", "expected ';' after endfor")
    self.medio = ekstera_medio
end

-- forsuffixes を解析する
function Analizilo:analizi_porsufiksan_ordonon()
    local malfermo = self:postuli("FORSUFFIXES")
    local sufiksa_variablo = self:postuli("IDENTIFIER", "expected a suffix variable after forsuffixes")
    self:postuli("EQUALS", "expected '=' after forsuffixes suffix variable")

    local celoj = { }
    while true do
        local celo = self:postuli("IDENTIFIER", "expected an identifier in forsuffixes list")
        if not self.medio[celo["text"]] then
            diagnozi("name error", celo, "undeclared identifier " .. celo["text"])
        end
        celoj[#celoj + 1] = celo["text"]
        if self.nuna["kind"] ~= "COMMA" then
            break
        end
        self:antauxenigi()
    end

    self:postuli("COLON", "expected ':' after forsuffixes list")
    local ekstera_medio = self:kopii_medion()
    local korpa_stato = self:konservi_leksilan_staton()

    for _, cela_nomo in ipairs(celoj) do
        self:restarigi_leksilan_staton(korpa_stato)
        self.sufiksa_kasxnomo = {
            de = sufiksa_variablo["text"],
            al = cela_nomo,
        }
        self:analizi_iteracian_korpon(ekstera_medio, {
            rifuzi_difinojn = "macro, operator, and external definitions are not supported inside typed forsuffixes bodies",
        })
    end

    self.sufiksa_kasxnomo = nil
    if self.nuna["kind"] == "EOF" or self.nuna["kind"] == "ENDDEF"
            or self.nuna["kind"] == "RPAREN" or self.nuna["kind"] == "FI"
            or self.nuna["kind"] == "ELSEIF" or self.nuna["kind"] == "ELSE" then
        diagnozi("syntax error", malfermo, "unterminated typed forsuffixes; expected 'endfor;'")
    end
    self:postuli("ENDFOR", "expected 'endfor' to close typed forsuffixes")
    self:postuli("SEMICOLON", "expected ';' after endfor")
    self.medio = ekstera_medio
end

-- 式形式 for を解析する
function Analizilo:analizi_poran_esprimon()
    local malfermo, ekstera_medio, iteracia_variablo, iteracia_tipo = self:analizi_poran_kapon()
    self.medio = self:kopii_medion(ekstera_medio)
    self.medio[iteracia_variablo["text"]] = iteracia_tipo

    if self.nuna["kind"] == "ENDFOR" or self.nuna["kind"] == "EOF"
            or self.nuna["kind"] == "ENDDEF" or self.nuna["kind"] == "SEMICOLON"
            or self.nuna["kind"] == "RPAREN" then
        diagnozi("syntax error", self.nuna,
            "expression-form for fragment cannot be empty")
    end
    if self.nuna["kind"] ~= "IF" and self.nuna["kind"] ~= "FOR"
            and self:estas_struktura_ordono() then
        diagnozi("syntax error", self.nuna,
            "expression-form for fragment must be a path join")
    end

    if self.nuna["kind"] == "LBRACE" then
        self:analizi_direktan_specifilon()
    end

    local fragmento = self:analizi_adician()
    if fragmento.tipo ~= TIPO_PUNKTO and not estas_voja(fragmento.tipo) then
        diagnozi("type error", malfermo, string.format(
            "expression-form for fragment requires Point or Path, got %s", fragmento.tipo))
    end
    if self.nuna["kind"] == "LBRACE" then
        self:analizi_direktan_specifilon()
    end
    if self.nuna["kind"] ~= "PATHJOIN" then
        diagnozi("syntax error", self.nuna,
            "expected '--' or '..' in expression-form for")
    end
    local operatoro = self:antauxenigi()
    self:analizi_kunigan_specifilon(operatoro)
    if self.nuna["kind"] == "LBRACE" then
        self:analizi_direktan_specifilon()
    end

    if self.nuna["kind"] == "EOF" or self.nuna["kind"] == "ENDDEF"
            or self.nuna["kind"] == "RPAREN" or self.nuna["kind"] == "SEMICOLON" then
        diagnozi("syntax error", malfermo, "unterminated typed for; expected 'endfor'")
    end
    local fermo = self:postuli("ENDFOR", "expected 'endfor' to close typed for")
    self.medio = ekstera_medio

    local rezulta_tipo
    local fina_indekso
    local vosta_direkto
    if self.nuna["kind"] == "LBRACE" then
        vosta_direkto = self.nuna
        self:analizi_direktan_specifilon()
    end
    if self.nuna["kind"] == "CYCLE" then
        if vosta_direkto then
            diagnozi("syntax error", vosta_direkto,
                "direction before cycle is invalid; put it on the final fragment knot")
        end
        local vosto = self:antauxenigi()
        rezulta_tipo = TIPO_FERMITA_VOJO
        fina_indekso = vosto.fina_indekso
    else
        if self.nuna["kind"] == "LBRACE" then
            self:analizi_direktan_specifilon()
        end
        if self.nuna["kind"] == "ENDDEF" or self.nuna["kind"] == "SEMICOLON"
                or self.nuna["kind"] == "RPAREN" or self.nuna["kind"] == "EOF"
                or self.nuna["kind"] == "FI" or self.nuna["kind"] == "ELSEIF"
                or self.nuna["kind"] == "ELSE" or self.nuna["kind"] == "ENDFOR" then
            diagnozi("syntax error", fermo, "expected a path tail after endfor")
        end
        local vosto = self:analizi_adician()
        if vosto.tipo ~= TIPO_PUNKTO and not estas_voja(vosto.tipo) then
            diagnozi("type error", malfermo, string.format(
                "expression-form for tail requires Point or Path, got %s", vosto.tipo))
        end
        rezulta_tipo = TIPO_VOJO
        fina_indekso = vosto.fina_indekso
    end

    return {
        tipo = rezulta_tipo,
        komenca_indekso = malfermo.komenca_indekso,
        fina_indekso = fina_indekso,
    }
end

-- 戻り型注釈を解析して消す
function Analizilo:analizi_revenan_tipon()
    local dupunkto = self:postuli("COLON", "expected ':' before return type")
    local revena_jxetono = self:postuli("TYPE", "expected a return type")
    local revena_tipo = deklaraj_tipoj[revena_jxetono["text"]]
    self:aldoni_anstatauxon(dupunkto.komenca_indekso, revena_jxetono.fina_indekso, "")
    self:postuli("EQUALS", "expected '=' after return type")
    return revena_jxetono, revena_tipo
end

-- primarydef などの演算子定義を解析する
function Analizilo:analizi_operatoran_difinon()
    local sxlosilvorto = self:antauxenigi()
    local nivelo = operatoraj_difinaj_niveloj[sxlosilvorto["kind"]]

    local maldekstra_tipa_jxetono = self:postuli("TYPE", "expected a left operand type")
    local maldekstra_nomo = self:postuli("IDENTIFIER", "expected a left operand name")
    local operatoro = self:postuli("IDENTIFIER", "expected an operator name")
    local dekstra_tipa_jxetono = self:postuli("TYPE", "expected a right operand type")
    local dekstra_nomo = self:postuli("IDENTIFIER", "expected a right operand name")

    if maldekstra_nomo["text"] == dekstra_nomo["text"] then
        diagnozi("declaration error", dekstra_nomo,
            "duplicate parameter " .. dekstra_nomo["text"])
    end
    if maldekstra_nomo["text"] == operatoro["text"] then
        diagnozi("declaration error", maldekstra_nomo,
            "parameter " .. maldekstra_nomo["text"] .. " shadows the operator name")
    end
    if dekstra_nomo["text"] == operatoro["text"] then
        diagnozi("declaration error", dekstra_nomo,
            "parameter " .. dekstra_nomo["text"] .. " shadows the operator name")
    end
    if self.funkcioj[maldekstra_nomo["text"]] or self.funkcioj[dekstra_nomo["text"]] then
        local ombrita = self.funkcioj[maldekstra_nomo["text"]] and maldekstra_nomo or dekstra_nomo
        diagnozi("declaration error", ombrita,
            "parameter " .. ombrita["text"] .. " shadows a function")
    end

    if self.medio[operatoro["text"]] or self.funkcioj[operatoro["text"]] then
        diagnozi("declaration error", operatoro,
            "duplicate declaration of " .. operatoro["text"])
    end

    local ekzistanta_nivelo = self:operatora_nivelo(operatoro["text"])
    if ekzistanta_nivelo and ekzistanta_nivelo ~= nivelo then
        diagnozi("declaration error", operatoro,
            string.format("%s is already a %s operator", operatoro["text"], ekzistanta_nivelo))
    end

    local revena_jxetono, revena_tipo = self:analizi_revenan_tipon()
    local maldekstra_tipo = deklaraj_tipoj[maldekstra_tipa_jxetono["text"]]
    local dekstra_tipo = deklaraj_tipoj[dekstra_tipa_jxetono["text"]]
    local sxlosilo = maldekstra_tipo .. ":" .. dekstra_tipo

    local ero = self.operatoroj[nivelo][operatoro["text"]]
    if not ero then
        ero = {
            signaturoj = { },
            disponeblaj = { },
        }
        self.operatoroj[nivelo][operatoro["text"]] = ero
    end
    if ero.signaturoj[sxlosilo] then
        diagnozi("declaration error", operatoro,
            string.format("duplicate %s of %s", sxlosilvorto["text"], operatoro["text"]))
    end
    ero.signaturoj[sxlosilo] = revena_tipo
    ero.disponeblaj[#ero.disponeblaj + 1] = string.format(
        "%s %s %s -> %s", maldekstra_tipo, operatoro["text"], dekstra_tipo, revena_tipo)

    local konservita_maldekstra = self.medio[maldekstra_nomo["text"]]
    local konservita_dekstra = self.medio[dekstra_nomo["text"]]
    self.medio[maldekstra_nomo["text"]] = maldekstra_tipo
    self.medio[dekstra_nomo["text"]] = dekstra_tipo

    local korpo = self:analizi_esprimon()
    if not estas_asignable(korpo.tipo, revena_tipo) then
        diagnozi("type error", revena_jxetono,
            string.format("%s %s returns %s, but body has type %s",
                sxlosilvorto["text"], operatoro["text"], revena_tipo, korpo.tipo))
    end

    self.medio[maldekstra_nomo["text"]] = konservita_maldekstra
    self.medio[dekstra_nomo["text"]] = konservita_dekstra
    self:aldoni_anstatauxon(maldekstra_tipa_jxetono.komenca_indekso, maldekstra_tipa_jxetono.fina_indekso, "")
    self:aldoni_anstatauxon(dekstra_tipa_jxetono.komenca_indekso, dekstra_tipa_jxetono.fina_indekso, "")

    self:postuli("ENDDEF", "expected 'enddef'")
    self:postuli("SEMICOLON", "expected ';' after enddef")
end

-- def / vardef を解析する
function Analizilo:analizi_makroan_difinon()
    local sxlosilvorto = self:antauxenigi()
    local nomo = self:postuli("IDENTIFIER", "expected a function name after " .. sxlosilvorto["text"])

    if self.medio[nomo["text"]] or self.funkcioj[nomo["text"]]
            or self:operatora_nivelo(nomo["text"]) then
        diagnozi("declaration error", nomo, "duplicate declaration of " .. nomo["text"])
    end

    local parametroj = { }
    local parametraj_tipoj = { }
    if self.nuna["kind"] == "LPAREN" then
        self:antauxenigi()
        if self.nuna["kind"] ~= "RPAREN" then
            parametroj, parametraj_tipoj = self:analizi_tipajn_parametrojn(nomo["text"])
        else
            self:antauxenigi()
        end
    end

    if sxlosilvorto["kind"] == "VARDEF" then
        local revena_jxetono, revena_tipo = self:analizi_revenan_tipon()
        self.funkcioj[nomo["text"]] = {
            parametroj = parametraj_tipoj,
            rezulto = revena_tipo,
        }

        local konservita = self:kopii_medion()
        for _, parametro in ipairs(parametroj) do
            self.medio[parametro["name"]] = parametro.tipo
        end

        while true do
            if self.nuna["kind"] == "ENDDEF" then
                diagnozi("syntax error", nomo,
                    "vardef " .. nomo["text"] .. " is missing a return expression")
            end
            if self.nuna["kind"] == "EOF" then
                diagnozi("syntax error", nomo, "unterminated vardef " .. nomo["text"])
            end
            if self.nuna["kind"] == "IF"
                    and self:jxetono_post_kongruo("IF", "FI")["kind"] ~= "SEMICOLON" then
                local korpo = self:analizi_esprimon()
                if self.nuna["kind"] ~= "ENDDEF" then
                    diagnozi("syntax error", self.nuna,
                        "expected ':=', '=', or 'enddef'")
                end
                if not estas_asignable(korpo.tipo, revena_tipo) then
                    diagnozi("type error", revena_jxetono,
                        string.format("vardef %s returns %s, but body has type %s",
                            nomo["text"], revena_tipo, korpo.tipo))
                end
                break
            elseif self.nuna["kind"] == "FOR"
                    and self:jxetono_post_kongruo("FOR", "ENDFOR")["kind"] ~= "SEMICOLON" then
                local korpo = self:analizi_esprimon()
                if self.nuna["kind"] ~= "ENDDEF" then
                    diagnozi("syntax error", self.nuna,
                        "expected ':=', '=', or 'enddef'")
                end
                if not estas_asignable(korpo.tipo, revena_tipo) then
                    diagnozi("type error", revena_jxetono,
                        string.format("vardef %s returns %s, but body has type %s",
                            nomo["text"], revena_tipo, korpo.tipo))
                end
                break
            elseif self:estas_struktura_ordono() then
                self:analizi_ordonon()
            else
                local korpo = self:analizi_vojan_esprimon()
                if self.nuna["kind"] == "ASSIGN" or self.nuna["kind"] == "EQUALS" then
                    self:fini_ekvacion_aux_asignon(korpo)
                else
                    korpo = self:analizi_rilatan_voston(korpo)
                    if self.nuna["kind"] ~= "ENDDEF" then
                        diagnozi("syntax error", self.nuna,
                            "expected ':=', '=', or 'enddef'")
                    end
                    if not estas_asignable(korpo.tipo, revena_tipo) then
                        diagnozi("type error", revena_jxetono,
                            string.format("vardef %s returns %s, but body has type %s",
                                nomo["text"], revena_tipo, korpo.tipo))
                    end
                    break
                end
            end
        end

        self.medio = konservita
    elseif self.nuna["kind"] == "COLON" then
        local revena_jxetono, revena_tipo = self:analizi_revenan_tipon()
        self.funkcioj[nomo["text"]] = {
            parametroj = parametraj_tipoj,
            rezulto = revena_tipo,
        }

        local konservita = { }
        for _, parametro in ipairs(parametroj) do
            konservita[parametro["name"]] = self.medio[parametro["name"]]
            self.medio[parametro["name"]] = parametro.tipo
        end

        local korpo = self:analizi_esprimon()
        if not estas_asignable(korpo.tipo, revena_tipo) then
            diagnozi("type error", revena_jxetono,
                string.format("def %s returns %s, but body has type %s",
                    nomo["text"], revena_tipo, korpo.tipo))
        end

        for _, parametro in ipairs(parametroj) do
            self.medio[parametro["name"]] = konservita[parametro["name"]]
        end
    elseif self.nuna["kind"] == "EQUALS" then
        self:antauxenigi()
        self.funkcioj[nomo["text"]] = {
            parametroj = parametraj_tipoj,
            ordono = true,
        }

        local konservita = self:kopii_medion()
        for _, parametro in ipairs(parametroj) do
            self.medio[parametro["name"]] = parametro.tipo
        end

        while self.nuna["kind"] ~= "ENDDEF" do
            if self.nuna["kind"] == "EOF" then
                diagnozi("syntax error", nomo, "unterminated def " .. nomo["text"])
            end
            self:analizi_ordonon()
        end

        self.medio = konservita
    else
        diagnozi("syntax error", self.nuna, "expected ':' or '=' after parameters")
    end

    self:postuli("ENDDEF", "expected 'enddef'")
    self:postuli("SEMICOLON", "expected ';' after enddef")
end

-- untyped ブロックを解析する
function Analizilo:analizi_sentipan()
    local sxlosilvorto = self:postuli("UNTYPED")
    if self.nuna["kind"] ~= "LBRACE" then
        diagnozi("syntax error", self.nuna, "expected '{' after untyped")
    end
    local malferma_kunigo = self.nuna
    local kruda = self.leksilo:skani_krudan_kunigan_korpon(malferma_kunigo, "untyped block")

    self:aldoni_anstatauxon(sxlosilvorto.komenca_indekso, sxlosilvorto.fina_indekso, nil, true)
    self:aldoni_anstatauxon(malferma_kunigo.komenca_indekso, malferma_kunigo.fina_indekso, nil, true)
    self:aldoni_anstatauxon(kruda.ferma_jxetono.komenca_indekso, kruda.ferma_jxetono.fina_indekso, nil, true)

    self:sinkronigi_post_kruda_skano()
end

-- 文を解析する
function Analizilo:analizi_ordonon()
    if self.nuna["kind"] == "IF" then
        self:analizi_se_ordonon()
    elseif self.nuna["kind"] == "FOR" then
        self:analizi_poran_ordonon()
    elseif self.nuna["kind"] == "FORSUFFIXES" then
        self:analizi_porsufiksan_ordonon()
    elseif self.nuna["kind"] == "FOREVER" then
        self:analizi_cxiaman_ordonon()
    elseif self.nuna["kind"] == "EXITIF" or self.nuna["kind"] == "EXITUNLESS" then
        diagnozi("syntax error", self.nuna,
            "unexpected '" .. self.nuna["text"] .. "' outside typed loop")
    elseif self.nuna["kind"] == "ELSEIF" or self.nuna["kind"] == "ELSE"
            or self.nuna["kind"] == "FI" then
        diagnozi("syntax error", self.nuna,
            "unexpected '" .. self.nuna["text"] .. "' outside typed if")
    elseif self.nuna["kind"] == "ENDFOR" then
        diagnozi("syntax error", self.nuna,
            "unexpected 'endfor' outside typed for")
    elseif self:estas_ekstera_deklaro() then
        self:analizi_eksteran_deklaron()
    elseif self.nuna["kind"] == "TYPE" and self.sekva["kind"] ~= "LPAREN" then
        self:analizi_deklaron()
    elseif self.nuna["kind"] == "DEF" or self.nuna["kind"] == "VARDEF" then
        self:analizi_makroan_difinon()
    elseif self.nuna["kind"] == "PRIMARYDEF"
            or self.nuna["kind"] == "SECONDARYDEF"
            or self.nuna["kind"] == "TERTIARYDEF" then
        self:analizi_operatoran_difinon()
    elseif self:estas_ordona_makroa_voko() then
        self:analizi_makroan_ordonon()
    elseif self.nuna["kind"] == "UNTYPED" then
        self:analizi_sentipan()
    elseif desegnaj_komandaj_priskriboj[self.nuna["kind"]] then
        self:analizi_desegnan_ordonon(self.nuna["kind"])
    else
        self:analizi_ekvacion_aux_asignon()
    end
end

-- ブロック全体を解析する
function Analizilo:analizi()
    while self.nuna["kind"] ~= "EOF" do
        self:analizi_ordonon()
    end
end

-- 型名を空白で覆う
local function maskita(teksto)
    return (teksto:gsub("[^\n]", " "))
end

-- 置換を適用した MetaFun を返す
function Analizilo:eligo()
    table.sort(self.anstatauxoj, function(maldekstra, dekstra)
        return maldekstra.komenca_indekso > dekstra.komenca_indekso
    end)

    local eligo = self.fonto
    for _, anstatauxo in ipairs(self.anstatauxoj) do
        local originala = eligo:sub(anstatauxo.komenca_indekso, anstatauxo.fina_indekso)
        local teksto = anstatauxo.masko and maskita(originala) or anstatauxo["text"]
        eligo = eligo:sub(1, anstatauxo.komenca_indekso - 1)
            .. teksto
            .. eligo:sub(anstatauxo.fina_indekso + 1)
    end
    return eligo
end

-- 指定行の本文を取り出す
local function fonta_linio(fonto, dezirata_linio)
    local nuna_linio = 1
    local komenca_indekso = 1
    for indekso = 1, #fonto + 1 do
        local signo = fonto:sub(indekso, indekso)
        if signo == "\n" or indekso == #fonto + 1 then
            if nuna_linio == dezirata_linio then
                return fonto:sub(komenca_indekso, indekso - 1)
            end
            nuna_linio = nuna_linio + 1
            komenca_indekso = indekso + 1
        end
    end
    return ""
end

-- 内部診断を公開用の英語フィールドへ整える
local function normigi_diagnozon(problemo, fonto, opcioj)
    opcioj = opcioj or { }
    local jxetono = problemo["token"] or { ["line"] = 1, ["column"] = 1, ["text"] = "" }
    local baza_linio = opcioj["base_line"] or 1
    return {
        ["kind"] = problemo["kind"] or "error",
        ["message"] = problemo["message"] or tostring(problemo),
        ["filename"] = opcioj["filename"] or "<katametafun>",
        ["line"] = baza_linio + jxetono["line"] - 1,
        ["block_line"] = jxetono["line"],
        ["column"] = jxetono["column"],
        ["token"] = jxetono["text"],
        ["source_line"] = fonta_linio(fonto, jxetono["line"]),
        ["extra"] = problemo["extra"],
    }
end

-- 型検査して MetaFun へ消去する（公開）
function katametafun.transform(fonto, opcioj)
    fonto = fonto:gsub("\r\n", "\n"):gsub("\r", "\n")
    local analizilo
    local bone, problemo = pcall(function()
        analizilo = Analizilo.nova(fonto)
        analizilo:analizi()
    end)

    if not bone then
        if type(problemo) == "table" and problemo["katametafun"] then
            return nil, normigi_diagnozon(problemo, fonto, opcioj)
        end
        error(problemo, 0)
    end

    return analizilo:eligo()
end

-- ファイル I/O の失敗を型診断と同じ公開形式に整える
local function dosiera_diagnozo(dosiernomo, mesagxo)
    return {
        ["kind"] = "I/O error",
        ["message"] = mesagxo,
        ["filename"] = dosiernomo,
        ["line"] = 1,
        ["block_line"] = 1,
        ["column"] = 1,
        ["token"] = "",
        ["source_line"] = "",
    }
end

-- 型付き MetaFun ファイルを読み、型消去した文字列を返す（公開）
function katametafun.transform_file(dosiernomo, opcioj)
    local dosiero, malferma_eraro = io.open(dosiernomo, "rb")
    if not dosiero then
        return nil, dosiera_diagnozo(
            dosiernomo,
            string.format("cannot read file: %s", malferma_eraro or "unknown error")
        )
    end

    local fonto, lega_eraro = dosiero:read("*a")
    dosiero:close()
    if not fonto then
        return nil, dosiera_diagnozo(
            dosiernomo,
            string.format("cannot read file: %s", lega_eraro or "unknown error")
        )
    end

    local transformaj_opcioj = { }
    for sxlosilo, valoro in pairs(opcioj or { }) do
        transformaj_opcioj[sxlosilo] = valoro
    end
    transformaj_opcioj["filename"] = transformaj_opcioj["filename"] or dosiernomo
    transformaj_opcioj["base_line"] = transformaj_opcioj["base_line"] or 1
    return katametafun.transform(fonto, transformaj_opcioj)
end

-- 型消去したファイルを同じディレクトリの一時ファイルから原子的に置き換える
local function konservi_atomforme(dosiernomo, enhavo)
    local provizora
    local tenilo
    for provo = 1, 100 do
        provizora = string.format("%s.katametafun-tmp-%d-%d", dosiernomo, os.time(), provo)
        local ekzistanta = io.open(provizora, "rb")
        if ekzistanta then
            ekzistanta:close()
        else
            tenilo = io.open(provizora, "wb")
            if tenilo then
                break
            end
        end
    end

    if not tenilo then
        return nil, string.format("cannot create a temporary file beside %s", dosiernomo)
    end

    local skribita, skriba_eraro = tenilo:write(enhavo)
    local fermita, ferma_eraro = tenilo:close()
    if not skribita or not fermita then
        os.remove(provizora)
        return nil, skriba_eraro or ferma_eraro or "cannot finish writing the file"
    end

    local renomita, renoma_eraro = os.rename(provizora, dosiernomo)
    if not renomita then
        os.remove(provizora)
        return nil, renoma_eraro or "cannot replace the output file"
    end
    return true
end

-- 型付きファイルを型消去し、通常の MetaFun ファイルとして保存する（公開）
function katametafun.compile_file(enira_dosiernomo, elira_dosiernomo, opcioj)
    if enira_dosiernomo == elira_dosiernomo then
        return nil, dosiera_diagnozo(
            elira_dosiernomo,
            "input and output filenames must differ"
        )
    end

    local transformita, problemo = katametafun.transform_file(enira_dosiernomo, opcioj)
    if not transformita then
        return nil, problemo
    end

    local konservita, konserva_eraro = konservi_atomforme(elira_dosiernomo, transformita)
    if not konservita then
        return nil, dosiera_diagnozo(
            elira_dosiernomo,
            string.format("cannot write file: %s", konserva_eraro)
        )
    end
    return elira_dosiernomo
end

-- 診断を人向け文字列にする（公開）
function katametafun.format_diagnostic(problemo)
    local linioj = {
        string.format("%s:%d:%d: %s: %s",
            problemo["filename"],
            problemo["line"],
            problemo["column"],
            problemo["kind"],
            problemo["message"]),
    }

    if problemo["source_line"] and problemo["source_line"] ~= "" then
        linioj[#linioj + 1] = problemo["source_line"]
        linioj[#linioj + 1] = string.rep(" ", math.max(problemo["column"] - 1, 0))
            .. string.rep("^", math.max(#problemo["token"], 1))
    end

    if problemo["extra"] then
        linioj[#linioj + 1] = "available:"
        for _, signaturo in ipairs(problemo["extra"]) do
            linioj[#linioj + 1] = "  " .. signaturo
        end
    end

    return table.concat(linioj, "\n")
end

-- ConTeXt からブロックを処理する（公開）
function katametafun.process(fonto, baza_linio, dosiernomo)
    local transformita, problemo = katametafun.transform(fonto, {
        ["base_line"] = baza_linio,
        ["filename"] = dosiernomo,
    })

    if not transformita then
        local formatita = katametafun.format_diagnostic(problemo)
        if raporti then
            raporti("%s", formatita)
        end
        if tex and tex.error then
            tex.error("typed MetaFun rejected the block", { formatita })
        else
            error(formatita, 0)
        end
        return
    end

    context.startMPcode()
    -- Keep the erased MetaPost source out of TeX's document catcodes.
    context.verbatim(transformita)
    context.stopMPcode()
end

-- バッファ名から処理する（公開）
function katametafun.process_buffer(nomo, baza_linio, dosiernomo)
    local fonto = buffers.getcontent(nomo) or ""
    katametafun.process(fonto, baza_linio, dosiernomo)
end

-- 外部ファイルを検査し、遅延実行される MP inclusions に直接渡す。
function katametafun.process_file(dosiernomo)
    local trovita = resolvers and resolvers.findfile(dosiernomo) or ""
    local transformita, problemo = katametafun.transform_file(
        trovita ~= "" and trovita or dosiernomo, { filename = dosiernomo })
    if not transformita then
        local formatita = katametafun.format_diagnostic(problemo)
        if raporti then
            raporti("%s", formatita)
        end
        if tex and tex.error then
            tex.error("typed MetaFun rejected the file", { formatita })
        else
            error(formatita, 0)
        end
        return
    end
    context.startMPinclusions({ "+" })
    context.verbatim(transformita)
    context.stopMPinclusions()
end

if interfaces and interfaces.implement then
    interfaces.implement {
        ["name"] = "katametafunprocessfile",
        ["actions"] = katametafun.process_file,
        ["arguments"] = "string",
    }
    interfaces.implement {
        ["name"] = "katametafunprocessbuffer",
        ["actions"] = katametafun.process_buffer,
        ["arguments"] = { "string", "integer", "string" },
    }
end

return katametafun
