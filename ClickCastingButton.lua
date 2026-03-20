local addonName = ...
local addon = CreateFrame("Frame")

local container
local button
local initialized = false

local BUTTON_SIZE = 48
local CONTAINER_WIDTH = BUTTON_SIZE + 20

local ICON = "Interface\\MacroFrame\\MacroFrame-Icon"

local function OpenClickCastingUI()
    if not C_AddOns.IsAddOnLoaded("Blizzard_ClickBindingUI") then
        local loaded = C_AddOns.LoadAddOn("Blizzard_ClickBindingUI")
        if not loaded then
            print("|cffff7f7f[CCB]|r Blizzard_ClickBindingUI could not be loaded.")
            return
        end
    end

    if ToggleClickBindingFrame then
        ToggleClickBindingFrame()
    else
        print("|cffff7f7f[CCB]|r Click Binding UI is not available.")
    end
end

local function IsSpellbookPageVisible()
    if not PlayerSpellsFrame or not PlayerSpellsFrame:IsShown() then
        return false
    end

    if PlayerSpellsFrame.SpellBookFrame and PlayerSpellsFrame.SpellBookFrame:IsShown() then
        return true
    end

    return false
end

local function UpdateButtonTooltip(self)
    GameTooltip:SetOwner(self, "ANCHOR_NONE")
    GameTooltip:SetPoint("LEFT", self, "RIGHT", 12, 0)
    GameTooltip:AddLine("Click Casting", 1, 0.82, 0)
    GameTooltip:AddLine("Click to open", 1, 1, 1)
    GameTooltip:Show()
end

local function UpdateButtonState()
    if not button then
        return
    end

    button.icon:SetAlpha(1)
end

local function CreateMainButton(parent)
    local btn = CreateFrame("Button", addonName .. "Button", parent)
    btn:SetSize(BUTTON_SIZE, BUTTON_SIZE)

    local bg = btn:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.10, 0.09, 0.08, 0.95)
    btn.bg = bg

    local border = btn:CreateTexture(nil, "BORDER")
    border:SetAllPoints()
    border:SetTexture("Interface\\Buttons\\UI-Quickslot2")
    btn.border = border

    local icon = btn:CreateTexture(nil, "ARTWORK")
    icon:SetPoint("TOPLEFT", 5, -5)
    icon:SetPoint("BOTTOMRIGHT", -5, 5)
    icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    icon:SetTexture(ICON)
    btn.icon = icon

    local hoverGlow = btn:CreateTexture(nil, "OVERLAY")
    hoverGlow:SetAllPoints()
    hoverGlow:SetTexture("Interface\\Buttons\\ButtonHilight-Square")
    hoverGlow:SetBlendMode("ADD")
    hoverGlow:SetAlpha(0.55)
    hoverGlow:Hide()
    btn.hoverGlow = hoverGlow

    local selectedGlow = btn:CreateTexture(nil, "OVERLAY")
    selectedGlow:SetTexture("Interface\\Buttons\\CheckButtonGlow")
    selectedGlow:SetBlendMode("ADD")
    selectedGlow:SetAlpha(0.85)
    selectedGlow:SetPoint("TOPLEFT", icon, -20, 20)
    selectedGlow:SetPoint("BOTTOMRIGHT", icon, 20, -20)
    selectedGlow:Show()
    btn.selectedGlow = selectedGlow

    local leftFlair = btn:CreateTexture(nil, "OVERLAY")
    leftFlair:SetWidth(10)
    leftFlair:SetPoint("TOPLEFT", -4, 0)
    leftFlair:SetPoint("BOTTOMLEFT", -4, 0)
    leftFlair:SetTexture("Interface\\Buttons\\UI-ActionButton-Border")
    leftFlair:SetTexCoord(0.05, 0.18, 0.2, 0.8)
    leftFlair:SetBlendMode("ADD")
    leftFlair:SetAlpha(0.7)
    btn.leftFlair = leftFlair

    local pushedShade = btn:CreateTexture(nil, "OVERLAY")
    pushedShade:SetAllPoints()
    pushedShade:SetColorTexture(0, 0, 0, 0.2)
    pushedShade:Hide()
    btn.pushedShade = pushedShade

    btn:SetScript("OnClick", function()
        OpenClickCastingUI()
    end)

    btn:SetScript("OnEnter", function(self)
        self.hoverGlow:Show()
        UpdateButtonTooltip(self)
    end)

    btn:SetScript("OnLeave", function(self)
        self.hoverGlow:Hide()
        GameTooltip_Hide()
    end)

    btn:SetScript("OnMouseDown", function(self)
        self.pushedShade:Show()
        self.icon:ClearAllPoints()
        self.icon:SetPoint("TOPLEFT", 6, -6)
        self.icon:SetPoint("BOTTOMRIGHT", -4, 4)
    end)

    btn:SetScript("OnMouseUp", function(self)
        self.pushedShade:Hide()
        self.icon:ClearAllPoints()
        self.icon:SetPoint("TOPLEFT", 5, -5)
        self.icon:SetPoint("BOTTOMRIGHT", -5, 5)
    end)

    return btn
end

local function EnsureUI()
    if initialized then
        return
    end

    if not PlayerSpellsFrame then
        return
    end

    container = CreateFrame("Frame", addonName .. "Container", PlayerSpellsFrame)
    container:SetWidth(CONTAINER_WIDTH)
    container:SetPoint("BOTTOMLEFT", PlayerSpellsFrame, "BOTTOMRIGHT", 0, 60)
    container:SetFrameStrata("HIGH")
    container:SetFrameLevel(PlayerSpellsFrame:GetFrameLevel() + 5)

    container.bg = container:CreateTexture(nil, "BACKGROUND")
    container.bg:SetAllPoints()
    container.bg:SetColorTexture(0.14, 0.12, 0.10, 0.94)

    container.top = container:CreateTexture(nil, "BORDER")
    container.top:SetPoint("TOPLEFT")
    container.top:SetPoint("TOPRIGHT")
    container.top:SetHeight(2)
    container.top:SetColorTexture(0.6, 0.6, 0.6, 0.8)

    container.right = container:CreateTexture(nil, "BORDER")
    container.right:SetPoint("TOPRIGHT")
    container.right:SetPoint("BOTTOMRIGHT")
    container.right:SetWidth(2)
    container.right:SetColorTexture(0.6, 0.6, 0.6, 0.8)

    container.bottom = container:CreateTexture(nil, "BORDER")
    container.bottom:SetPoint("BOTTOMLEFT")
    container.bottom:SetPoint("BOTTOMRIGHT")
    container.bottom:SetHeight(2)
    container.bottom:SetColorTexture(0.6, 0.6, 0.6, 0.8)

    button = CreateMainButton(container)
    button:SetPoint("TOPLEFT", container, "TOPLEFT", 9, -7)

    container:SetHeight(BUTTON_SIZE + 14)
    container:Hide()

    initialized = true
end

local function UpdateButton()
    EnsureUI()
    if not initialized then
        return
    end

    UpdateButtonState()

    if IsSpellbookPageVisible() then
        container:Show()
    else
        container:Hide()
    end
end

local function OnPlayerSpellsFrameShown()
    UpdateButton()
end

local function OnPlayerSpellsFrameHidden()
    if container then
        container:Hide()
    end
end

local function TryHookPlayerSpellsFrame()
    if not PlayerSpellsFrame then
        return
    end

    EnsureUI()

    if not PlayerSpellsFrame.__ClickCastingButtonHooked then
        PlayerSpellsFrame:HookScript("OnShow", OnPlayerSpellsFrameShown)
        PlayerSpellsFrame:HookScript("OnHide", OnPlayerSpellsFrameHidden)
        PlayerSpellsFrame.__ClickCastingButtonHooked = true
    end

    if PlayerSpellsFrame.SpellBookFrame and not PlayerSpellsFrame.SpellBookFrame.__ClickCastingButtonHooked then
        PlayerSpellsFrame.SpellBookFrame:HookScript("OnShow", UpdateButton)
        PlayerSpellsFrame.SpellBookFrame:HookScript("OnHide", UpdateButton)
        PlayerSpellsFrame.SpellBookFrame.__ClickCastingButtonHooked = true
    end
end

addon:SetScript("OnEvent", function(self, event, arg1)
    if event == "PLAYER_LOGIN" then
        TryHookPlayerSpellsFrame()
        return
    end

    if event == "ADDON_LOADED" and arg1 == "Blizzard_PlayerSpells" then
        TryHookPlayerSpellsFrame()
        return
    end

    if event == "PLAYER_ENTERING_WORLD" or event == "SPELLS_CHANGED" then
        UpdateButton()
        return
    end
end)

addon:RegisterEvent("PLAYER_LOGIN")
addon:RegisterEvent("ADDON_LOADED")
addon:RegisterEvent("PLAYER_ENTERING_WORLD")
addon:RegisterEvent("SPELLS_CHANGED")
