local SOURCES = { "GasTurbine", "Substation" }
local TARGETS = { "MVSwitchgear", "MVCombiner" }

DCT.on("game_ready", function()
  local prog = DCT.object("/Game/DCT/Data/DA_DCT_Progression.DA_DCT_Progression")
  local ksl = DCT.object("/Script/Engine.Default__KismetSystemLibrary")
  if not (prog and ksl) then return DCT.warn("progression not found, nothing changed") end

  -- unlock row per asset name; no row means "buildable from the start"
  local rows, found = prog.BuildableUnlocks, {}
  for i = 1, #rows do
    local def = ksl:Conv_SoftObjectReferenceToObject(rows[i].Definition)
    if DCT.valid(def) then found[def:GetFName():ToString()] = i end
  end

  local level
  for _, name in ipairs(SOURCES) do
    local i = found["DA_Build_" .. name]
    if not i then DCT.warn("source %s: no unlock row found or asset not loaded", name)
    elseif not level or rows[i].Level < level then level = rows[i].Level end
  end
  if not level then return DCT.warn("no unlock level for any MV source, nothing changed") end

  for _, name in ipairs(TARGETS) do
    local i = found["DA_Build_" .. name]
    if not i then
      DCT.warn("%s: no unlock row found or asset not loaded, left alone", name)
    elseif rows[i].Level > level then -- only ever unlocks earlier, never locks
      DCT.log("%s: unlock level %d -> %d", name, rows[i].Level, level)
      rows[i].Level = level
    else
      DCT.log("%s: already unlocked at level %d", name, rows[i].Level)
    end
  end
end)
