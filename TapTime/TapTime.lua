local TapTime = CreateFrame("Frame", "TapTimeFrame", UIParent)
local icon = CreateFrame("Frame", "TapTimeIcon", UIParent)
local alertShown = false
local pulseTime = 0
local combatEndTime = 0

local FADE_START_CASTS = 5
local GLOW_THRESHOLD = 1  -- Changed to 1 cast left instead of 0
local SHADOW_BOLT_COST = 400
local LINGER_TIME = 5

local function InitializeIcon()
    icon:SetWidth(42)
    icon:SetHeight(42)
    icon:SetPoint("CENTER", UIParent, "CENTER", 150, 0)
    icon:Hide()
    
    -- Main icon texture
    icon.texture = icon:CreateTexture(nil, "ARTWORK")
    icon.texture:SetAllPoints(icon)
    icon.texture:SetTexture("Interface\\Icons\\Spell_Shadow_BurningSpirit")
    
    -- Red overlay for urgency - uses simple vertex coloring
    icon.redOverlay = icon:CreateTexture(nil, "OVERLAY")
    icon.redOverlay:SetAllPoints(icon)
    icon.redOverlay:SetTexture("Interface\\Icons\\Spell_Shadow_BurningSpirit")
    icon.redOverlay:SetBlendMode("ADD")
    icon.redOverlay:SetAlpha(0)
    icon.redOverlay:SetVertexColor(1, 0, 0)  -- Pure red
    
    -- Text for casts remaining
    icon.text = icon:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    icon.text:SetPoint("CENTER", icon, "CENTER", 0, 0)
    icon.text:SetTextColor(1, 1, 1, 1)  -- White text
    icon.text:SetText("")
    
    local sbCost = GetShadowBoltCost()
    print("|cff9482c9TapTime|r loaded! Shadow Bolt cost: "..sbCost.." mana (Level "..UnitLevel("player")..")")
end

local function CalculateOpacity(currentMana, sbCost)
    local castsLeft = currentMana / sbCost
    
    if castsLeft <= GLOW_THRESHOLD then
        return 1.0, true  -- Full opacity and urgent
    elseif castsLeft >= FADE_START_CASTS then
        return 0, false  -- Hidden
    else
        -- Gentler fade-in - more visible at 4-5 casts
        local fadeRange = FADE_START_CASTS - GLOW_THRESHOLD
        local fadeProgress = (FADE_START_CASTS - castsLeft) / fadeRange
        -- Use power of 1.5 instead of 2 for less aggressive fade
        local opacity = math.pow(fadeProgress, 1.5) * 0.95
        -- Minimum opacity of 0.4 so it's always visible when shown
        opacity = math.max(opacity, 0.4)
        return opacity, false
    end
end

local function UpdateAlert()
    local _, class = UnitClass("player")
    if class ~= "WARLOCK" then return end
    
    local inCombat = UnitAffectingCombat("player")
    local currentTime = GetTime()
    
    if not inCombat then
        if combatEndTime == 0 then
            combatEndTime = currentTime
        elseif currentTime - combatEndTime > LINGER_TIME then
            icon:Hide()
            icon.redOverlay:SetAlpha(0)
            alertShown = false
            return
        end
    else
        combatEndTime = 0
    end
    
    local currentMana = UnitPower("player", 0)
    local sbCost = GetShadowBoltCost()
    local opacity, isUrgent = CalculateOpacity(currentMana, sbCost)
    local castsLeft = math.floor(currentMana / sbCost)
    
    if opacity > 0 then
        if not alertShown then
            icon:Show()
            alertShown = true
        end
        
        icon.texture:SetAlpha(opacity)
        
        -- Update the number display
        icon.text:SetText(castsLeft)
        
        if isUrgent then
            -- EXTREME rapid red pulse when urgent (1 cast or less)
            local redPulse = 0.4 + math.abs(math.sin(pulseTime * 8)) * 0.6
            icon.redOverlay:SetAlpha(redPulse)
        else
            -- Subtle red tint that gets stronger as you get lower (before urgent)
            -- This adds to the escalating urgency feeling
            local castsLeft = currentMana / sbCost
            if castsLeft < FADE_START_CASTS and castsLeft > GLOW_THRESHOLD then
                -- Ramp up red tint from 0 to 0.3 as you approach 1 cast
                local urgencyFactor = (FADE_START_CASTS - castsLeft) / (FADE_START_CASTS - GLOW_THRESHOLD)
                local slowPulse = urgencyFactor * urgencyFactor * 0.3  -- Exponential ramp
                icon.redOverlay:SetAlpha(slowPulse)
            else
                icon.redOverlay:SetAlpha(0)
            end
        end
    else
        icon:Hide()
        icon.redOverlay:SetAlpha(0)
        icon.text:SetText("")
        alertShown = false
    end
end

TapTime:RegisterEvent("PLAYER_LOGIN")
TapTime:RegisterEvent("PLAYER_REGEN_DISABLED")
TapTime:RegisterEvent("PLAYER_REGEN_ENABLED")
TapTime:RegisterEvent("UNIT_POWER_UPDATE")

TapTime:SetScript("OnEvent", function(self, event, arg1)
    if event == "PLAYER_LOGIN" then
        InitializeIcon()
    elseif event == "UNIT_POWER_UPDATE" and arg1 == "player" then
        UpdateAlert()
    else
        UpdateAlert()
    end
end)

local elapsed = 0
TapTime:SetScript("OnUpdate", function(self, delta)
    elapsed = elapsed + delta
    pulseTime = pulseTime + delta
    
    if elapsed >= 0.033 then  -- 30fps updates
        UpdateAlert()
        elapsed = 0
    end
end)

print("TapTime: Ready!")