-- Omnitrix (relógio) -> GALVAN, versão dos inscritos.
-- NÃO desbloqueia nada: só conta ao relógio o que o jogador já tem e transforma nos aliens que ele já liberou.
-- canal/pedido.txt (da ponte): alien <Nome> <Relogio> | ult <Nome> | ben      canal/lista.txt (para a ponte): situação de cada alien
local PASTA = "ue4ss/Mods/OmnitrixInscritos/canal/"       -- relativo à pasta do jogo: funciona mesmo com acento no nome do usuário
local TAGS = "Tags_31_0E0B04E0496EAF26471D0B933CD5C12E"
local pend, ocupado, ultimo, proxLista, anterior = nil, false, 0, 0, nil

local function log(s) local f = io.open(PASTA .. "registro.log", "a"); if f then f:write(os.date("%d/%m %H:%M:%S ") .. s .. "\n"); f:close() end end
local function acha(c) local o = FindFirstOf(c); if o and o:IsValid() then return o end; error("jogo ainda carregando (" .. c .. ")") end
local function gi() return acha("Galvan_GameInstance_C") end
local function nm(k) local s = StaticFindObject("/Script/Engine.Default__KismetSystemLibrary"):Conv_SoftObjectReferenceToString(k); if type(s) ~= "string" then s = s:ToString() end; return s:match("([^%.]+)$") or "" end
local function itens(g, m)
  local l = {}
  g[m]:ForEach(function(k, v) local t = ""; v:get()[TAGS].GameplayTags:ForEach(function(_, x) t = t .. x:get().TagName:ToString() .. "," end)
    l[#l + 1] = { k = k:get(), n = nm(k:get()), disp = t:find("State.Available") ~= nil, lib = t:find("State.Unlocked") ~= nil } end)
  return l
end
local function pega(g, m, n) for _, i in ipairs(itens(g, m)) do if i.n == n then return i end end end
local function forma()
  local p = acha("GALVAN_PlayerController_C").Pawn
  if not p or not p:IsValid() then error("sem personagem (menu ou carregando)") end      -- sem isto o jogo cai
  return (p:GetClass():GetFName():ToString():gsub("_C$", ""))
end
local function limpa(s) return (s:lower():gsub("[^%w]", "")) end
local function eh(n, ult) local f = limpa(forma()); return f:find(limpa(n), 1, true) ~= nil and (f:find("ult") ~= nil) == ult end

-- + desbloqueado   - ainda bloqueado   ? o criador do jogo ainda não terminou
local function lista()
  local g, r = gi(), {}
  for _, m in ipairs{ "Transformations", "Omnitrixes", "Features" } do
    local l = {}
    for _, i in ipairs(itens(g, m)) do l[#l + 1] = i.n .. (not i.disp and "?" or i.lib and "+" or "-") end
    r[#r + 1] = m .. "=" .. table.concat(l, ",")
  end
  local ok, f = pcall(forma); r[#r + 1] = "Forma=" .. (ok and f or "")
  local txt = table.concat(r, "\n") .. "\n"
  local a = io.open(PASTA .. "lista.tmp", "w"); if not a then return end
  a:write(txt); a:close(); os.remove(PASTA .. "lista.txt"); os.rename(PASTA .. "lista.tmp", PASTA .. "lista.txt")
  if r[1] ~= anterior then anterior = r[1]; local _, n = r[1]:gsub("%+", ""); log("aliens desbloqueados: " .. n) end
end

local function equipar(g, n) local o = pega(g, "Omnitrixes", n); if o and o.lib then g["Equip Omnitrix"](g, o.k) end end
local function virar(n, rel)
  local g, om = gi(), acha("BPC_Omnitrix_C"); local a = pega(g, "Transformations", n)
  if not a or not a.disp then log(n .. ": ainda não existe no jogo"); return false end
  if not a.lib then log(n .. ": bloqueado, recusado"); return false end
  if rel and forma():find("BenTennyson") then equipar(g, rel) end
  om["BPI_Trigger_Transformation"](om, a.k); log("virar " .. n); return true
end
local function ordem(l)
  local c, n, rel = l:match("^(%a+)%s*(%S*)%s*(%S*)")
  if c == "alien" then pend = nil; if not eh(n, false) then virar(n, rel ~= "" and rel or nil) end
  elseif c == "ult" then
    local a = pega(gi(), "Transformations", n)
    local u = pega(gi(), "Features", "OmnitrixFeature_Ultimate")
    if a and a.lib and u and u.lib then pend = { n = n, ate = os.time() + 20 }; if not eh(n, false) then virar(n, "DA_Ultimatrix") end else log(n .. ": supremo bloqueado, recusado") end
  elseif c == "ben" then pend = nil; if not forma():find("BenTennyson") then local om = acha("BPC_Omnitrix_C"); om["Transform to Default User"](om); log("voltar ao Ben") end end
end

LoopAsync(100, function()
  if ocupado then return false end
  local f, txt = io.open(PASTA .. "pedido.txt", "r"), nil
  if f then txt = f:read("a"); f:close(); os.remove(PASTA .. "pedido.txt") end
  local agora = os.time(); local vez = agora >= proxLista
  if not txt and not vez and not (pend and agora > ultimo) then return false end
  ocupado = true
  ExecuteInGameThread(function()
    if txt then for l in txt:gmatch("[^\r\n]+") do local ok, e = pcall(ordem, l); if not ok then log("não deu '" .. l .. "': " .. tostring(e):sub(1, 160)) end end end
    if vez then proxLista = agora + 3; pcall(lista) end
    if pend then ultimo = agora; pcall(function()
      if eh(pend.n, true) then log("supremo " .. pend.n); pend = nil
      elseif agora > pend.ate then log("supremo não saiu: " .. pend.n); pend = nil
      elseif eh(pend.n, false) and not pend.tentou then pend.tentou = true; local om = acha("BPC_Omnitrix_C"); om["Transform into Ultimate"](om) end end) end
    ocupado = false
  end)
  return false
end)
log("mod pronto")
