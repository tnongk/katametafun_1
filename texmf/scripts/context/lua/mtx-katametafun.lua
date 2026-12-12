if not modules then modules = { } end

modules["mtx-katametafun"] = {
    version = "1.0.0",
    comment = "Compile typed MetaFun source to ordinary MetaFun source",
    author = "katametafun contributors",
    license = "MIT",
}

local function usage()
    io.write([[
Usage:
  mtxrun --script katametafun --compile SOURCE.型.mp [--output=OUTPUT.mp]
  mtxrun --script katametafun --check SOURCE.型.mp

Options:
  --compile        Type-check, erase types, and write an ordinary .mp file
  --check          Type-check without writing a file
  --output=FILE    Set the output filename for --compile
  --help           Show this help
]])
end

local function fail(mesagxo, kodo)
    io.stderr:write("mtx-katametafun: ", mesagxo, "\n")
    os.exit(kodo or 2)
end

local modula_dosiero = resolvers.findfile("t-katametafun.lua")
if not modula_dosiero or modula_dosiero == "" then
    fail("cannot find t-katametafun.lua; set TEXMFHOME to the installed texmf tree", 2)
end
local katametafun = dofile(modula_dosiero)

local kompili = environment.argument("compile")
local kontroli = environment.argument("check")
local helpi = environment.argument("help")
local elira_dosiernomo = environment.argument("output")
local dosieroj = environment.files or { }

if helpi or (not kompili and not kontroli) then
    usage()
    os.exit(helpi and 0 or 2)
end
if kompili and kontroli then
    fail("--compile and --check are mutually exclusive")
end
if #dosieroj ~= 1 then
    fail("exactly one input file is required")
end
if kontroli and elira_dosiernomo then
    fail("--output is only valid with --compile")
end

local enira_dosiernomo = dosieroj[1]

if kontroli then
    local transformita, problemo = katametafun.transform_file(enira_dosiernomo)
    if not transformita then
        io.stderr:write(katametafun.format_diagnostic(problemo), "\n")
        os.exit(1)
    end
    io.write(string.format("ok: %s\n", enira_dosiernomo))
    os.exit(0)
end

if not elira_dosiernomo or elira_dosiernomo == "" then
    local sufikso = ".型.mp"
    if enira_dosiernomo:sub(-#sufikso) ~= sufikso or #enira_dosiernomo == #sufikso then
        fail("--output is required unless the input filename ends in .型.mp")
    end
    elira_dosiernomo = enira_dosiernomo:sub(1, #enira_dosiernomo - #sufikso) .. ".mp"
end

local konservita, problemo = katametafun.compile_file(enira_dosiernomo, elira_dosiernomo)
if not konservita then
    io.stderr:write(katametafun.format_diagnostic(problemo), "\n")
    os.exit(1)
end
io.write(string.format("wrote: %s\n", konservita))
