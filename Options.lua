-- NicheForever - Settings window (/niche, minimap Left-click, Options > AddOns > Niche Forever)
-- Dark metal window frame over a dark stone body, dark crimson header band with
-- the Niche emblem and Minimap button toggle, and an aged-parchment page.

local ADDON, ns = ...

local O = {}
ns.Options = O

local SERIF = "Fonts\\MORPHEUS.TTF"
local SANS = "Fonts\\FRIZQT__.TTF"
local WHITE = "Interface\\Buttons\\WHITE8x8"

local C = {
  INK = { 0.14, 0.09, 0.04 },
  INK_MUTED = { 0.36, 0.27, 0.19 },
  PARCHMENT = { 0.90, 0.81, 0.61 },
  PARCHMENT_EDGE = { 0.35, 0.23, 0.09 },
  SECTION = { 0.13, 0.05, 0.05 },
  RULE = { 0.75, 0.16, 0.13 },
  GOLD = { 0.91, 0.77, 0.36 },
  LIGHT_TITLE = { 0.91, 0.83, 0.63 },
  LIGHT_TEXT = { 0.85, 0.78, 0.63 },
}

local CHROME_LAYOUTS = { "ButtonFrameTemplateNoPortrait", "PortraitFrameTemplateMinimizable" }
local PARCHMENT_ATLASES = { "QuestBG-Parchment", "QuestDetailsBackgrounds", "Professions-Recipe-Background" }

local frame

---------------------------------------------------------------------------
-- Small widget helpers
---------------------------------------------------------------------------
local function Text(parent, size, color, serif, justify)
  local fs = parent:CreateFontString(nil, "OVERLAY")
  fs:SetFont(serif and SERIF or SANS, size, "")
  fs:SetTextColor(color[1], color[2], color[3])
  fs:SetShadowOffset(0, 0)
  fs:SetJustifyH(justify or "LEFT")
  return fs
end

local function Rule(parent, color, alpha, height)
  local t = parent:CreateTexture(nil, "ARTWORK")
  t:SetColorTexture(color[1], color[2], color[3], alpha or 0.6)
  if t.SetSnapToPixelGrid then t:SetSnapToPixelGrid(true) end
  if t.SetTexelSnappingBias then t:SetTexelSnappingBias(0) end
  local h = height or 1
  if PixelUtil and PixelUtil.SetHeight then
    PixelUtil.SetHeight(t, h, h)
  else
    t:SetHeight(h)
  end
  return t
end

local function Window(f)
  local bg = f:CreateTexture(nil, "BACKGROUND", nil, -8)
  bg:SetPoint("TOPLEFT", 3, -3)
  bg:SetPoint("BOTTOMRIGHT", -3, 3)
  bg:SetColorTexture(0.07, 0.06, 0.06, 0.97)
  local rock = f:CreateTexture(nil, "BACKGROUND", nil, -7)
  rock:SetAllPoints(bg)
  rock:SetTexture("Interface\\FrameGeneral\\UI-Background-Rock", "REPEAT", "REPEAT")
  rock:SetHorizTile(true)
  rock:SetVertTile(true)
  rock:SetVertexColor(0.42, 0.38, 0.38, 0.6)

  local applied = false
  if NineSliceUtil and NineSliceUtil.ApplyLayoutByName then
    local ok, border = pcall(CreateFrame, "Frame", nil, f, "NineSlicePanelTemplate")
    if ok and border then
      border:SetAllPoints()
      border:SetFrameLevel(f:GetFrameLevel() + 20)
      for _, layout in ipairs(CHROME_LAYOUTS) do
        if pcall(NineSliceUtil.ApplyLayoutByName, border, layout) then
          applied = true
          break
        end
      end
      if not applied then border:Hide() end
    end
  end
  if not applied then
    f:SetBackdrop({ edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border", edgeSize = 24,
      insets = { left = 6, right = 6, top = 6, bottom = 6 } })
    f:SetBackdropBorderColor(0.6, 0.58, 0.55, 1)
  end
  f.inset = applied and { top = 26, side = 8, bottom = 8 } or { top = 26, side = 10, bottom = 10 }

  local titleLayer = CreateFrame("Frame", nil, f)
  titleLayer:SetAllPoints()
  titleLayer:SetFrameLevel(f:GetFrameLevel() + 25)
  local title = Text(titleLayer, 12, C.LIGHT_TITLE, false, "CENTER")
  title:SetPoint("TOP", 0, applied and -5 or -9)
  title:SetText("Niche Forever")

  local close = CreateFrame("Button", nil, f, "UIPanelCloseButton")
  close:SetFrameLevel(f:GetFrameLevel() + 30)
  close:SetPoint("TOPRIGHT", applied and 1 or -4, applied and 0 or -4)
  close:SetScript("OnClick", function() f:Hide() end)
end

local function EdgeShade(parent, point, size, vertical, flip, alpha)
  local c = C.PARCHMENT_EDGE
  local t = parent:CreateTexture(nil, "BACKGROUND", nil, 2)
  t:SetTexture(WHITE)
  if vertical then
    t:SetPoint(point .. "LEFT")
    t:SetPoint(point .. "RIGHT")
    t:SetHeight(size)
  else
    t:SetPoint("TOP" .. point)
    t:SetPoint("BOTTOM" .. point)
    t:SetWidth(size)
  end
  local ok = false
  if CreateColor and t.SetGradient then
    local dark, clear = CreateColor(c[1], c[2], c[3], alpha), CreateColor(c[1], c[2], c[3], 0)
    ok = pcall(t.SetGradient, t, vertical and "VERTICAL" or "HORIZONTAL",
      flip and dark or clear, flip and clear or dark)
  end
  if not ok then t:SetColorTexture(c[1], c[2], c[3], alpha * 0.4) end
end

local function Page(parent)
  local f = CreateFrame("Frame", nil, parent, "BackdropTemplate")
  f:SetBackdrop({ edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border", edgeSize = 12,
    insets = { left = 3, right = 3, top = 3, bottom = 3 } })
  f:SetBackdropBorderColor(0.12, 0.09, 0.06, 1)
  local page = CreateFrame("Frame", nil, f)
  page:SetPoint("TOPLEFT", 3, -3)
  page:SetPoint("BOTTOMRIGHT", -3, 3)
  page:SetFrameLevel(math.max(0, f:GetFrameLevel()))
  local base = page:CreateTexture(nil, "BACKGROUND", nil, 0)
  base:SetAllPoints()
  base:SetColorTexture(C.PARCHMENT[1], C.PARCHMENT[2], C.PARCHMENT[3], 1)
  if C_Texture and C_Texture.GetAtlasInfo then
    for _, name in ipairs(PARCHMENT_ATLASES) do
      local ok, info = pcall(C_Texture.GetAtlasInfo, name)
      if ok and info then
        local art = page:CreateTexture(nil, "BACKGROUND", nil, 1)
        art:SetAllPoints()
        pcall(art.SetAtlas, art, name)
        break
      end
    end
  end
  EdgeShade(page, "TOP", 30, true, false, 0.55)
  EdgeShade(page, "BOTTOM", 30, true, true, 0.55)
  EdgeShade(page, "LEFT", 34, false, true, 0.6)
  EdgeShade(page, "RIGHT", 34, false, false, 0.6)
  return f
end

local function Section(parent)
  local f = CreateFrame("Frame", nil, parent)
  local bg = f:CreateTexture(nil, "BACKGROUND", nil, 1)
  bg:SetAllPoints()
  bg:SetColorTexture(C.SECTION[1], C.SECTION[2], C.SECTION[3], 0.94)
  local top = Rule(f, C.RULE, 0.7)
  top:SetPoint("TOPLEFT")
  top:SetPoint("TOPRIGHT")
  local bottom = f:CreateTexture(nil, "ARTWORK")
  bottom:SetColorTexture(0, 0, 0, 0.8)
  bottom:SetPoint("BOTTOMLEFT")
  bottom:SetPoint("BOTTOMRIGHT")
  bottom:SetHeight(1)
  return f
end

local function Heading(parent, text, x, y, width)
  local h = Text(parent, 15, C.INK, true)
  h:SetPoint("TOPLEFT", x, y)
  h:SetText(text)
  local r = Rule(parent, C.RULE, 0.55, 2)
  if PixelUtil and PixelUtil.SetPoint then
    PixelUtil.SetPoint(r, "TOPLEFT", h, "BOTTOMLEFT", 0, -3)
    PixelUtil.SetWidth(r, width)
  else
    r:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 0, -3)
    r:SetWidth(width)
  end
  return h
end

local function Button(parent, text, w, onClick)
  local b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate")
  b:SetSize(w, 22)
  b:SetText(text)
  if onClick then b:SetScript("OnClick", onClick) end
  return b
end

local function AttachTooltip(widget, tip)
  if not tip then return end
  widget:SetScript("OnEnter", function(self)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    GameTooltip:SetText(tip, 1, 1, 1, 1, true)
    GameTooltip:Show()
  end)
  widget:SetScript("OnLeave", function() GameTooltip:Hide() end)
end

local function Set(key, value)
  ns.db[key] = value
  ns:ApplySettings()
end

local function Check(parent, label, key, tip)
  local cb = CreateFrame("CheckButton", nil, parent, "UICheckButtonTemplate")
  cb:SetSize(24, 24)
  cb.label = Text(cb, 12, C.INK)
  cb.label:SetPoint("LEFT", cb, "RIGHT", 2, 0)
  cb.label:SetText(label)
  cb:SetScript("OnClick", function(self) Set(key, self:GetChecked() and true or false) end)
  AttachTooltip(cb, tip)
  function cb:Refresh() self:SetChecked(ns.db[key] and true or false) end
  return cb
end

local function LightCheck(parent, label, key, tip)
  local cb = Check(parent, label, key, tip)
  cb.label:SetTextColor(C.LIGHT_TITLE[1], C.LIGHT_TITLE[2], C.LIGHT_TITLE[3])
  return cb
end

local SLOT = 40
local function TrinketSlot(parent, slot, label)
  local b = CreateFrame("Button", nil, parent)
  b:SetSize(SLOT, SLOT)
  b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  local bg = b:CreateTexture(nil, "OVERLAY")
  bg:SetTexture("Interface\\Buttons\\UI-Quickslot2")
  local pad = math.floor(SLOT * 11 / 40 + 0.5)
  bg:SetPoint("TOPLEFT", -pad, pad)
  bg:SetPoint("BOTTOMRIGHT", pad, -pad)
  b.icon = b:CreateTexture(nil, "ARTWORK")
  b.icon:SetPoint("TOPLEFT", 3, -3)
  b.icon:SetPoint("BOTTOMRIGHT", -3, 3)
  b.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
  b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
  b.label = Text(b, 12, C.INK)
  b.label:SetPoint("LEFT", b, "RIGHT", 10, 0)
  b.label:SetText(label)

  local function Drop()
    local kind, id = GetCursorInfo()
    if kind ~= "item" then return end
    if not ns.MountSwap.IsTrinket(id) then
      ns.Print("only trinkets go in the mount slots.")
      return
    end
    ClearCursor()
    ns.MountSwap:Set(slot, id)
    b:Refresh()
  end
  b:SetScript("OnReceiveDrag", Drop)
  b:SetScript("OnClick", function(_, btn)
    if btn == "RightButton" then
      ns.MountSwap:Set(slot, nil)
      b:Refresh()
    elseif GetCursorInfo() then
      Drop()
    end
  end)
  b:SetScript("OnEnter", function(self)
    local id = ns.MountSwap:Get(slot)
    GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
    if id then
      GameTooltip:SetItemByID(id)
      GameTooltip:AddLine("Right-click to clear.", 0.6, 0.6, 0.6, true)
    else
      GameTooltip:SetText(label, 1, 1, 1)
      GameTooltip:AddLine("Drag a trinket here from your bags or character window. Empty: this slot is left alone.", 0.8, 0.8, 0.8, true)
    end
    GameTooltip:Show()
  end)
  b:SetScript("OnLeave", function() GameTooltip:Hide() end)
  function b:Refresh()
    local icon = ns.MountSwap.Icon(ns.MountSwap:Get(slot))
    self.icon:SetTexture(icon)
    self.icon:SetShown(icon ~= nil)
  end
  return b
end

---------------------------------------------------------------------------
-- The window
---------------------------------------------------------------------------
local function Build()
  frame = CreateFrame("Frame", "NicheForeverOptions", UIParent, "BackdropTemplate")
  frame:SetSize(720, 640)
  frame:SetPoint("CENTER", 0, 20)
  -- Same strata as Blizzard's Bags/Spellbook/CharacterFrame (MEDIUM) with SetToplevel(true)
  -- so dragging items into slots works cleanly.
  frame:SetFrameStrata("MEDIUM")
  frame:SetToplevel(true)
  frame:SetClampedToScreen(true)
  frame:SetMovable(true)
  frame:EnableMouse(true)
  frame:RegisterForDrag("LeftButton")
  frame:SetScript("OnDragStart", frame.StartMoving)
  frame:SetScript("OnDragStop", frame.StopMovingOrSizing)
  tinsert(UISpecialFrames, "NicheForeverOptions")
  Window(frame)
  local inset = frame.inset

  -- Header band with the Niche emblem
  local header = Section(frame)
  header:SetPoint("TOPLEFT", inset.side, -inset.top)
  header:SetPoint("TOPRIGHT", -inset.side, -inset.top)
  header:SetHeight(58)

  local logo = header:CreateTexture(nil, "ARTWORK")
  logo:SetTexture("Interface\\AddOns\\NicheForever\\Media\\minimap", "CLAMP", "CLAMP", "TRILINEAR")
  logo:SetSize(44, 44)
  logo:SetPoint("LEFT", 10, 0)

  local title = Text(header, 22, C.LIGHT_TITLE, true)
  title:SetPoint("TOPLEFT", logo, "TOPRIGHT", 10, -4)
  title:SetText("NICHE FOREVER")

  local page = Page(frame)
  page:SetPoint("TOPLEFT", header, "BOTTOMLEFT", 0, -6)
  page:SetPoint("BOTTOMRIGHT", -inset.side, inset.bottom)

  frame.controls = {}
  local function Track(c) frame.controls[#frame.controls + 1] = c; return c end

  local mini = Track(LightCheck(header, "Minimap button", "minimapButton",
    "The Niche Forever button on the minimap. Hidden, open settings with /niche."))
  mini:SetPoint("RIGHT", header, "RIGHT", -114, 0)

  local sub = Text(header, 11, C.LIGHT_TEXT)
  sub:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -2)
  sub:SetPoint("RIGHT", mini, "LEFT", -12, 0)
  sub:SetWordWrap(false)
  sub:SetText("Fast loot, item lock, mount trinket swap, vendor restock, and torch helper.")
  frame.subtitle = sub

  -- Section 1 (Left col): Looting
  local h = Heading(page, "Looting", 20, -12, 318)
  local fastLoot = Track(Check(page, "Fast loot", "fastLoot",
    "Takes everything from a corpse the moment you open it, without waiting for the loot window. Hold Shift (your auto loot key) to see the loot window instead. Addons can't open several corpses at once: you still open each one."))
  fastLoot:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 0, -8)
  local lootNote = Text(page, 11, C.INK_MUTED)
  lootNote:SetPoint("TOPLEFT", fastLoot, "BOTTOMLEFT", 2, -4)
  lootNote:SetWidth(314)
  lootNote:SetSpacing(2)
  lootNote:SetText("Takes everything from a corpse the moment it opens, without waiting for the loot window. Hold Shift to see the loot window instead. 0% CPU when off.")

  -- Section 2 (Right col): Item Lock
  h = Heading(page, "Item Lock", 366, -12, 318)
  local itemLock = Track(Check(page, "Lock items with Alt+Right-click", "itemLock",
    "Alt+Right-click an item in your bags to lock or unlock it. A locked item can't be sold to a vendor or destroyed."))
  itemLock:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 0, -8)
  local lockNote = Text(page, 11, C.INK_MUTED)
  lockNote:SetPoint("TOPLEFT", itemLock, "BOTTOMLEFT", 2, -4)
  lockNote:SetWidth(314)
  lockNote:SetSpacing(2)
  lockNote:SetText("Padlocks bag items against selling and destroying. Sold items are bought back at once; saved per character.")
  local unlockAll = Button(page, "Unlock all", 104, function()
    if ns.ItemLock then ns.ItemLock:UnlockAll() end
    if O.lockCount then O.lockCount:Refresh() end
  end)
  unlockAll:SetPoint("TOPLEFT", lockNote, "BOTTOMLEFT", -2, -8)
  local lockCount = Text(page, 12, C.INK)
  lockCount:SetPoint("LEFT", unlockAll, "RIGHT", 10, 0)
  function lockCount:Refresh()
    local n = ns.ItemLock and ns.ItemLock:Count() or 0
    self:SetText(n == 1 and "1 item locked" or (n .. " items locked"))
  end
  O.lockCount = Track(lockCount)

  -- Section 3 (Full width): Mount Trinket Swap
  h = Heading(page, "Mount Trinket Swap", 20, -142, 664)
  local mountSwap = Track(Check(page, "Swap trinkets when mounted", "mountSwap",
    "Puts on the trinkets below when you mount, and puts your own trinkets back when you dismount."))
  mountSwap:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 0, -8)
  local mountTarget = Track(Check(page, "Swap back when I target an enemy", "mountSwapTarget",
    "While mounted, targeting an enemy puts your own trinkets back on before the fight. The game doesn't allow trinket swaps in combat."))
  mountTarget:SetPoint("LEFT", mountSwap, "LEFT", 346, 0)
  local mountNote = Text(page, 11, C.INK_MUTED)
  mountNote:SetPoint("TOPLEFT", mountSwap, "BOTTOMLEFT", 2, -4)
  mountNote:SetWidth(662)
  mountNote:SetSpacing(2)
  mountNote:SetText("Drag trinkets below; blocked swaps run right after combat, casting, or looting. Right-click a slot to clear.")
  local upper = Track(TrinketSlot(page, 13, "Upper trinket slot"))
  upper:SetPoint("TOPLEFT", mountNote, "BOTTOMLEFT", 6, -10)
  local lower = Track(TrinketSlot(page, 14, "Lower trinket slot"))
  lower:SetPoint("LEFT", upper, "LEFT", 346, 0)

  -- Section 4 (Full width): Vendor Restock
  h = Heading(page, "Vendor Restock", 20, -280, 664)
  local restockOn = Track(Check(page, "Vendor restock popup", "restockEnabled",
    "Opens a confirmation popup whenever you visit a vendor that stocks items you need, showing each item's name, quantity, line price, and total cost before buying. Hold Shift when opening a vendor to skip."))
  restockOn:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 0, -8)

  local restockAmmo = Track(Check(page, "Best usable", "restockBestAmmo",
    "Automatically selects the highest usable tier of supported supplies sold by the vendor without downgrading higher-tier supplies already equipped, and auto-fills matching specialty bags to capacity."))
  restockAmmo:SetPoint("LEFT", restockOn, "LEFT", 210, 0)

  local restockStatus
  local function RefreshRestockUI()
    if restockStatus then restockStatus:Refresh() end
  end

  local testRestock = Button(page, "Test Popup", 96, function()
    if ns.Restock then ns.Restock:TestPopup() end
  end)
  testRestock:SetPoint("LEFT", restockOn, "LEFT", 568, 0)
  AttachTooltip(testRestock, "Preview the vendor confirmation popup with sample supplies, quantity, and pricing (spends no gold).")

  local restockNote = Text(page, 11, C.INK_MUTED)
  restockNote:SetPoint("TOPLEFT", restockOn, "BOTTOMLEFT", 2, -6)
  restockNote:SetWidth(662)
  restockNote:SetSpacing(2)
  restockNote:SetText("Opens a confirmation popup at vendors listing each item, quantity, and price before buying. Detects specialty bags (Reagent Bags, Quivers, Ammo Pouches, and profession bags), buys the best usable Arrows or Bullets this vendor sells (for your equipped Bow, Crossbow, or Gun), tops up only the free space so better ammo you already carry is kept, and routes purchases into matching specialty bags. Hold Shift when opening a vendor to skip.")

  restockStatus = Text(page, 11, C.INK)
  restockStatus:SetPoint("TOPLEFT", restockNote, "BOTTOMLEFT", 0, -8)
  restockStatus:SetWidth(662)
  function restockStatus:Refresh()
    self:SetText(ns.Restock and ns.Restock:StatusText() or "")
  end
  Track(restockStatus)

  restockOn:HookScript("OnClick", RefreshRestockUI)
  restockAmmo:HookScript("OnClick", RefreshRestockUI)
  if ns.Restock then
    ns.Restock.OnStateChanged = function()
      if frame and frame:IsShown() then
        RefreshRestockUI()
      end
    end
  end

  -- Section 5 (Full width): Night Watchman's Torch Helper (always visible)
  h = Heading(page, "Night Watchman's Torch", 20, -434, 664)

  local torchOn = Track(Check(page, "Torch relight prompt", "torchHelper",
    "Shows a small Shift+draggable relight button out of combat whenever your Night Watchman's Torch goes out. WoW requires a click or keypress to use bag items."))
  torchOn:SetPoint("TOPLEFT", h, "BOTTOMLEFT", 0, -8)

  local torchNight = Track(Check(page, "Night & indoors only", "torchNightOnly",
    "Only show the torch prompt at night (20:00–06:00 server time) or indoors (caves and crypts)."))
  torchNight:SetPoint("LEFT", torchOn, "LEFT", 164, 0)

  local torchKeyLbl = Text(page, 12, C.INK)
  torchKeyLbl:SetPoint("LEFT", torchOn, "LEFT", 322, 0)
  torchKeyLbl:SetText("Key")

  local torchKeyBtn = Button(page, "Not bound", 114)
  torchKeyBtn:SetPoint("LEFT", torchKeyLbl, "RIGHT", 6, 0)
  torchKeyBtn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
  torchKeyBtn:EnableKeyboard(false)
  torchKeyBtn:EnableMouseWheel(false)
  if torchKeyBtn.SetPropagateKeyboardInput then
    pcall(torchKeyBtn.SetPropagateKeyboardInput, torchKeyBtn, true)
  end
  AttachTooltip(torchKeyBtn, "Optional keybind to light Night Watchman's Torch (or use /click NicheForeverTorchBtn). Left-click and press a key, mouse button, or Shift+Scroll; Esc cancels; Right-click clears.")

  local torchPreview = Button(page, "Preview", 76, function()
    if ns.Torch then ns.Torch:Preview() end
  end)
  torchPreview:SetPoint("LEFT", torchOn, "LEFT", 512, 0)
  AttachTooltip(torchPreview, "Show the relight button for 12 seconds so you can Shift+Drag it to a comfortable spot (Right-click to close).")

  local torchReset = Button(page, "Reset", 68, function()
    if ns.Torch then ns.Torch:ResetPosition() end
  end)
  torchReset:SetPoint("LEFT", torchPreview, "RIGHT", 8, 0)
  AttachTooltip(torchReset, "Reset the torch relight button back to its default screen position.")

  local torchStatus = Text(page, 11, C.INK_MUTED)
  torchStatus:SetPoint("TOPLEFT", torchOn, "BOTTOMLEFT", 2, -6)
  torchStatus:SetWidth(662)

  local TORCH_IGNORE_KEYS = {
    LSHIFT = true, RSHIFT = true, LCTRL = true, RCTRL = true,
    LALT = true, RALT = true, LMETA = true, RMETA = true, UNKNOWN = true,
  }
  local TORCH_MOUSE_MAP = {
    MiddleButton = "BUTTON3",
    Button4 = "BUTTON4",
    Button5 = "BUTTON5",
  }
  local torchCapturing = false

  local function TorchModPrefix()
    local p = ""
    if IsAltKeyDown and IsAltKeyDown() then p = p .. "ALT-" end
    if IsControlKeyDown and IsControlKeyDown() then p = p .. "CTRL-" end
    if IsShiftKeyDown and IsShiftKeyDown() then p = p .. "SHIFT-" end
    return p
  end

  local function RefreshTorchSection()
    local on = ns.db and ns.db.torchHelper and true or false
    torchNight:SetEnabled(on)
    torchNight:SetAlpha(on and 1 or 0.45)
    if not torchCapturing and ns.Torch then
      torchKeyBtn:SetText(ns.Torch:FormatKey(ns.Torch:GetBinding()))
    end
    torchStatus:SetText(ns.Torch and ns.Torch:StatusText() or "")
  end

  local function StopTorchCapture()
    if not torchCapturing then return end
    torchCapturing = false
    pcall(frame.UnregisterEvent, frame, "PLAYER_REGEN_DISABLED")
    torchKeyBtn:SetScript("OnKeyDown", nil)
    torchKeyBtn:SetScript("OnMouseWheel", nil)
    torchKeyBtn:EnableKeyboard(false)
    torchKeyBtn:EnableMouseWheel(false)
    if not InCombatLockdown() and torchKeyBtn.SetPropagateKeyboardInput then
      pcall(torchKeyBtn.SetPropagateKeyboardInput, torchKeyBtn, true)
    end
    RefreshTorchSection()
  end

  local function OnTorchKeyDown(self, key)
    if not torchCapturing then
      self:SetScript("OnKeyDown", nil)
      self:EnableKeyboard(false)
      if not InCombatLockdown() and self.SetPropagateKeyboardInput then
        pcall(self.SetPropagateKeyboardInput, self, true)
      end
      return
    end
    if key == "ESCAPE" then
      StopTorchCapture()
      return
    end
    if TORCH_IGNORE_KEYS[key] then return end
    if ns.Torch then ns.Torch:SetBinding(TorchModPrefix() .. key) end
    StopTorchCapture()
  end

  local function OnTorchMouseWheel(self, delta)
    if not torchCapturing then
      self:SetScript("OnMouseWheel", nil)
      self:EnableMouseWheel(false)
      return
    end
    local wheel = delta > 0 and "MOUSEWHEELUP" or "MOUSEWHEELDOWN"
    if ns.Torch then ns.Torch:SetBinding(TorchModPrefix() .. wheel) end
    StopTorchCapture()
  end

  torchKeyBtn:SetScript("OnClick", function(_, btn)
    if btn == "RightButton" then
      if torchCapturing then
        StopTorchCapture()
      else
        if ns.Torch then ns.Torch:SetBinding("") end
        RefreshTorchSection()
      end
      return
    end
    if torchCapturing then
      StopTorchCapture()
      return
    end
    if InCombatLockdown() then
      ns.Print("Cannot change torch keybind while in combat.")
      return
    end
    torchCapturing = true
    torchKeyBtn:SetText("Press a key...")
    torchKeyBtn:SetScript("OnKeyDown", OnTorchKeyDown)
    torchKeyBtn:SetScript("OnMouseWheel", OnTorchMouseWheel)
    torchKeyBtn:EnableKeyboard(true)
    torchKeyBtn:EnableMouseWheel(true)
    if torchKeyBtn.SetPropagateKeyboardInput then
      pcall(torchKeyBtn.SetPropagateKeyboardInput, torchKeyBtn, false)
    end
    pcall(frame.RegisterEvent, frame, "PLAYER_REGEN_DISABLED")
  end)

  torchKeyBtn:HookScript("OnMouseDown", function(_, mouseBtn)
    if not torchCapturing then return end
    local mapped = TORCH_MOUSE_MAP[mouseBtn]
    if mapped and ns.Torch then
      ns.Torch:SetBinding(TorchModPrefix() .. mapped)
      StopTorchCapture()
    end
  end)

  torchOn:HookScript("OnClick", RefreshTorchSection)
  torchNight:HookScript("OnClick", RefreshTorchSection)

  local torchCtrl = { Refresh = RefreshTorchSection }
  Track(torchCtrl)

  if ns.Torch then
    ns.Torch.OnStateChanged = function()
      if frame and frame:IsShown() then
        RefreshTorchSection()
      end
    end
  end

  frame:SetScript("OnShow", function(self)
    if self.subtitle then
      if ns.arsenalActive then
        self.subtitle:SetText("Paused while Arsenal Forever is enabled")
        self.subtitle:SetTextColor(C.GOLD[1], C.GOLD[2], C.GOLD[3])
      else
        self.subtitle:SetText("Fast loot, item lock, mount trinket swap, vendor restock, and torch helper.")
        self.subtitle:SetTextColor(C.LIGHT_TEXT[1], C.LIGHT_TEXT[2], C.LIGHT_TEXT[3])
      end
    end
    page:SetAlpha(ns.arsenalActive and 0.65 or 1)
    if ns.Torch then ns.Torch:SetOptionsOpen(true) end
    for _, c in ipairs(self.controls) do c:Refresh() end
  end)
  frame:SetScript("OnHide", function()
    StopTorchCapture()
    if ns.Torch then ns.Torch:SetOptionsOpen(false) end
  end)
  frame:SetScript("OnEvent", function(_, ev)
    if ev == "PLAYER_REGEN_DISABLED" then StopTorchCapture() end
  end)
  frame:Hide()
end

function O:Show()
  if not ns.db then return end
  if not frame then Build() end
  frame:Show()
  if frame.Raise then frame:Raise() end
end

function O:Hide()
  if frame then frame:Hide() end
end

function O:Toggle()
  if frame and frame:IsShown() then self:Hide() else self:Show() end
end
