local addonName, ns = ...
local L = ns.L

-- WoW Forever characters have a first name and a surname, and no realm.
-- raid-check.com reads one "First Last" per line, so that is the format we produce.

local function IsSecret(value)
	return issecretvalue ~= nil and issecretvalue(value)
end

local function SurnameSeparator()
	local consts = Constants and Constants.CharacterNameSeparatorConsts
	return consts and consts.CHARACTERNAME_SURNAME_SEPARATOR
end

-- Returns "First Last", or nil when the name is missing or hidden by the game.
local function FormatName(name, surname)
	if name == nil or IsSecret(name) or IsSecret(surname) then return nil end
	if name == "" or name == UNKNOWNOBJECT then return nil end
	if surname and surname ~= "" then
		name = name .. " " .. surname
	else
		-- Some sources (chat links, roster) give the full name as one string.
		local sep = SurnameSeparator()
		if sep and sep ~= "" and sep ~= " " then
			name = name:gsub(sep:gsub("%p", "%%%0"), " ")
		end
	end
	name = name:gsub("%s+", " "):gsub("^ ", ""):gsub(" $", "")
	return name
end

-- Copy window: WoW cannot write to the clipboard, so we select the text and the player presses Ctrl+C.
local window

local function CreateWindow()
	local f = CreateFrame("Frame", "RaidCheckCopyFrame", UIParent, "BasicFrameTemplateWithInset")
	f:SetSize(360, 140)
	f:SetPoint("CENTER")
	f:SetFrameStrata("DIALOG")
	f:SetToplevel(true)
	f:SetMovable(true)
	f:EnableMouse(true)
	f:RegisterForDrag("LeftButton")
	f:SetScript("OnDragStart", f.StartMoving)
	f:SetScript("OnDragStop", f.StopMovingOrSizing)
	f:SetClampedToScreen(true)
	f:Hide()
	tinsert(UISpecialFrames, f:GetName()) -- Escape closes it

	f.title = f:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
	f.title:SetPoint("TOP", 0, -5)
	f.title:SetText(L.COPY_TITLE)

	f.hint = f:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
	f.hint:SetPoint("BOTTOMLEFT", 12, 10)
	f.hint:SetPoint("BOTTOMRIGHT", -12, 10)
	f.hint:SetJustifyH("LEFT")

	local scroll = CreateFrame("ScrollFrame", nil, f, "UIPanelScrollFrameTemplate")
	scroll:SetPoint("TOPLEFT", 12, -30)
	scroll:SetPoint("BOTTOMRIGHT", -32, 30)

	local box = CreateFrame("EditBox", nil, scroll)
	box:SetMultiLine(true)
	box:SetAutoFocus(false)
	box:SetFontObject(ChatFontNormal)
	box:SetWidth(300)
	box:SetScript("OnEscapePressed", function() f:Hide() end)
	-- Read-only: any typing puts the text back and selects it again.
	box:SetScript("OnTextChanged", function(self, userInput)
		if userInput and self:GetText() ~= f.text then
			self:SetText(f.text)
			self:HighlightText()
		end
	end)
	box:SetScript("OnEditFocusGained", function(self) self:HighlightText() end)
	box:SetScript("OnMouseUp", function(self) self:HighlightText() end)
	-- Close shortly after Ctrl+C (Cmd+C on Mac), once the copy has happened.
	box:SetScript("OnKeyDown", function(_, key)
		if key == "C" and (IsControlKeyDown() or IsMetaKeyDown()) then
			C_Timer.After(0.1, function() f:Hide() end)
		end
	end)
	scroll:SetScrollChild(box)
	scroll:EnableMouse(true)
	scroll:SetScript("OnMouseDown", function() box:SetFocus() end)
	f.box = box

	f:SetScript("OnHide", function() box:ClearFocus() end)
	return f
end

local function ShowCopy(text, hint, lines)
	window = window or CreateWindow()
	window.text = text
	window.hint:SetText(hint)
	window:SetHeight(lines > 1 and math.min(110 + lines * 14, 420) or 110)
	window.box:SetText(text)
	window:Show()
	window:Raise()
	window.box:SetFocus()
	window.box:HighlightText()
	window.box:SetCursorPosition(0)
	window.box:HighlightText()
end

-- (1) "Copy name" in the right-click menu of a player name (chat, raid, party, guild, target...).
local function NameFromContext(contextData)
	if not contextData then return nil end
	if contextData.unit and UnitIsPlayer(contextData.unit) then
		local name, surname = UnitNameUnmodified(contextData.unit)
		local full = FormatName(name, surname)
		if full then return full end
	end
	return FormatName(contextData.name, contextData.surname)
end

local MENUS = {
	"FRIEND", "FRIEND_OFFLINE", "PLAYER", "PARTY", "RAID", "RAID_PLAYER", "ENEMY_PLAYER",
	"TARGET", "FOCUS", "GUILD", "GUILD_OFFLINE", "CHAT_ROSTER",
	"COMMUNITIES_WOW_MEMBER", "COMMUNITIES_GUILD_MEMBER", "RECENT_ALLY", "RECENT_ALLY_OFFLINE",
}

local function AddCopyName(_, rootDescription, contextData)
	if not contextData or contextData.bnetIDAccount then return end
	if contextData.unit and not UnitIsPlayer(contextData.unit) then return end
	if not contextData.unit and not contextData.name then return end
	rootDescription:CreateDivider()
	rootDescription:CreateButton(L.COPY_NAME, function()
		local name = NameFromContext(contextData)
		if name then
			ShowCopy(name, L.COPY_HINT, 1)
		else
			print("|cffffd100Raid Check:|r " .. L.NAME_HIDDEN)
		end
	end)
end

if Menu and Menu.ModifyMenu then
	for _, which in ipairs(MENUS) do
		Menu.ModifyMenu("MENU_UNIT_" .. which, AddCopyName)
	end
end

-- (2) "Export raid": every group member, one "First Last" per line, ready for Check PUG.
local function GroupNames()
	local names, skipped = {}, 0
	local function add(unit, rosterName)
		local name, surname = UnitNameUnmodified(unit)
		local full = FormatName(name, surname) or FormatName(rosterName)
		if full then names[#names + 1] = full else skipped = skipped + 1 end
	end
	if IsInRaid() then
		for i = 1, GetNumGroupMembers() do
			add("raid" .. i, (GetRaidRosterInfo(i)))
		end
	elseif IsInGroup() then
		add("player")
		for i = 1, GetNumSubgroupMembers() do
			add("party" .. i)
		end
	end
	return names, skipped
end

local function ExportRaid()
	if not IsInGroup() then
		print("|cffffd100Raid Check:|r " .. L.NOT_IN_GROUP)
		return
	end
	local names, skipped = GroupNames()
	if #names > 0 then
		ShowCopy(table.concat(names, "\n"), L.EXPORT_HINT, #names)
		print("|cffffd100Raid Check:|r " .. L.EXPORTED:format(#names))
	end
	if skipped > 0 then
		print("|cffffd100Raid Check:|r " .. L.SKIPPED:format(skipped))
	end
end
ns.ExportRaid = ExportRaid

local exportButton

local function UpdateExportButton()
	if exportButton then exportButton:SetEnabled(IsInGroup()) end
end

local function CreateExportButton()
	if exportButton or not RaidFrame then return end
	local b = CreateFrame("Button", "RaidCheckExportButton", RaidFrame, "UIPanelButtonTemplate")
	b:SetText(L.EXPORT_RAID)
	b:SetSize(math.max(110, b:GetTextWidth() + 24), 21)
	b:SetPoint("BOTTOMLEFT", 7, 5)
	b:SetScript("OnClick", ExportRaid)
	b:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetText(L.EXPORT_RAID)
		GameTooltip:AddLine(L.EXPORT_HINT, 1, 1, 1, true)
		GameTooltip:Show()
	end)
	b:SetScript("OnLeave", GameTooltip_Hide)
	b:SetScript("OnShow", UpdateExportButton)
	exportButton = b
	UpdateExportButton()
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("GROUP_ROSTER_UPDATE")
events:SetScript("OnEvent", function(_, event)
	if event == "GROUP_ROSTER_UPDATE" then
		UpdateExportButton()
	else
		CreateExportButton()
	end
end)

SLASH_RAIDCHECK1 = "/raidcheck"
SLASH_RAIDCHECK2 = "/rcheck"
SlashCmdList.RAIDCHECK = ExportRaid
