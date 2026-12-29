-- NicheForever - Core: startup, defaults, AddOns panel, coexistence guard, and /niche

local ADDON, ns = ...
_G.NicheForever = ns

local function Print(...)
  print("|cffd93a3aNiche|r |cffe7c45bForever|r:", ...)
end
ns.Print = Print

ns.DEFAULTS = {
  minimapButton = true,     -- Niche Forever button on the minimap
  minimapAngle = 300,       -- angle around the minimap
  scale = 1.0,              -- Torch helper button scale
  fastLoot = false,         -- take everything from a corpse at once (Loot.lua)
  itemLock = true,          -- Alt+Right-click locks bag items against selling and destroying (ItemLock.lua)
  mountSwap = true,         -- wear mount trinkets while mounted (MountSwap.lua)
  mountSwapTarget = true,   -- restore worn trinkets when targeting an enemy while mounted
  restockEnabled = false,   -- show vendor confirmation popup to restock supplies (Restock.lua)
  restockBestAmmo = true,   -- buy best usable Arrows/Bullets sold by the vendor for equipped ranged weapon
  restockAmmoTarget = 1600, -- target count fallback for Best Usable Ammo
  torchHelper = false,      -- relight prompt for Night Watchman's Torch when in bags (Torch.lua)
  torchNightOnly = false,   -- only show torch prompt at night (20:00-06:00) or indoors
  torchKey = "",            -- optional keybind to light Night Watchman's Torch
}

local function IsArsenalLoaded()
  if _G.ArsenalForever ~= nil then return true end
  if C_AddOns and C_AddOns.IsAddOnLoaded then
    local ok, loaded = pcall(C_AddOns.IsAddOnLoaded, "ArsenalForever")
    if ok and loaded then return true end
  elseif IsAddOnLoaded then
    local ok, loaded = pcall(IsAddOnLoaded, "ArsenalForever")
    if ok and loaded then return true end
  end
  return false
end
ns.IsArsenalLoaded = IsArsenalLoaded

function ns:ApplySettings()
  if ns.Minimap then ns.Minimap:Init() end
  if ns.Loot then ns.Loot:ApplySettings() end
  if ns.ItemLock then ns.ItemLock:Refresh() end
  if ns.MountSwap then ns.MountSwap:Update() end
  if ns.Restock then ns.Restock:ApplySettings() end
  if ns.Torch then ns.Torch:ApplySettings() end
end

function ns:OpenSettings()
  if ns.Options then ns.Options:Toggle() end
end

---------------------------------------------------------------------------
-- Options > AddOns > Niche Forever
---------------------------------------------------------------------------
local function RegisterSettings()
  if not (Settings and Settings.RegisterCanvasLayoutCategory and Settings.RegisterAddOnCategory) then return end
  local canvas = CreateFrame("Frame")
  local title = canvas:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
  title:SetPoint("TOPLEFT", 16, -16)
  title:SetText("Niche Forever")
  local desc = canvas:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
  desc:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -8)
  desc:SetText("Small-utilities bundle: Fast Loot, Item Lock, Mount Trinket Swap, Vendor Restock, and Night Watchman's Torch Helper.")

  local open = CreateFrame("Button", nil, canvas, "UIPanelButtonTemplate")
  open:SetSize(220, 24)
  open:SetPoint("TOPLEFT", desc, "BOTTOMLEFT", 0, -16)
  open:SetText("Open Niche Forever settings")
  open:SetScript("OnClick", function()
    if SettingsPanel and SettingsPanel:IsShown() and not InCombatLockdown() then HideUIPanel(SettingsPanel) end
    if ns.Options then ns.Options:Show() end
  end)

  local ok, cat = pcall(Settings.RegisterCanvasLayoutCategory, canvas, "Niche Forever")
  if ok and cat then pcall(Settings.RegisterAddOnCategory, cat) end
end

---------------------------------------------------------------------------
-- Startup
---------------------------------------------------------------------------
local frame = CreateFrame("Frame")
frame:RegisterEvent("ADDON_LOADED")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function(_, event, arg)
  if event == "ADDON_LOADED" then
    if arg == ADDON then
      NicheForeverDB = NicheForeverDB or {}
      ns.db = NicheForeverDB
      for k, v in pairs(ns.DEFAULTS) do
        if ns.db[k] == nil then ns.db[k] = v end
      end
      NicheForeverCharDB = NicheForeverCharDB or {}
    end
  elseif event == "PLAYER_LOGIN" then
    ns.arsenalActive = IsArsenalLoaded()
    pcall(RegisterSettings)
    ns:ApplySettings()
    if ns.arsenalActive then
      Print("Arsenal Forever is already enabled and includes Niche Forever's features. Pausing Niche Forever's Fast Loot, Item Lock, Mount Trinket Swap, Vendor Restock, and Torch Helper to avoid duplicates — you can safely disable standalone Niche Forever.")
    end
    frame:UnregisterEvent("ADDON_LOADED")
    frame:UnregisterEvent("PLAYER_LOGIN")
  end
end)

---------------------------------------------------------------------------
-- /niche, /nicheforever
---------------------------------------------------------------------------
SLASH_NICHEFOREVER1 = "/niche"
SLASH_NICHEFOREVER2 = "/nicheforever"
SlashCmdList.NICHEFOREVER = function(msg)
  msg = strtrim(msg or ""):lower()
  if msg == "" or msg == "settings" or msg == "options" then
    if ns.Options then ns.Options:Toggle() end
  elseif msg == "lockdebug" then
    if ns.ItemLock then ns.ItemLock:Debug() end
  elseif msg == "restockdebug" then
    if ns.Restock then ns.Restock:Debug() end
  elseif msg == "torchdebug" then
    if ns.Torch then ns.Torch:Debug() end
  else
    Print("small utilities: Fast Loot, Item Lock, Mount Trinket Swap, Vendor Restock, and Night Watchman's Torch Helper.")
    print("  /niche - settings")
  end
end
