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

-- "Export raid": every group member, one "First Last" per line, ready for Check PUG.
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

-- The button lives in two places, because WoW Forever has two social windows:
-- the new Social window (SocialUIFrame, Raid tab), which is what O opens by default,
-- and the classic Friends window (FriendsFrame > Raid), used when the new one is turned off.
local buttons = {}

local function UpdateExportButtons()
	local inGroup = IsInGroup()
	for _, b in pairs(buttons) do b:SetEnabled(inGroup) end
end

local function MakeButton(key, parent, template, width, height)
	local ok, b = pcall(CreateFrame, "Button", nil, parent, template)
	if not ok then b = CreateFrame("Button", nil, parent, "UIPanelButtonTemplate") end
	b:SetText(L.EXPORT_RAID)
	b:SetSize(math.max(width, b:GetTextWidth() + 32), height)
	b:SetFrameLevel(parent:GetFrameLevel() + 20)
	b:SetScript("OnClick", ExportRaid)
	b:SetScript("OnEnter", function(self)
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:SetText(L.EXPORT_RAID)
		GameTooltip:AddLine(L.EXPORT_HINT, 1, 1, 1, true)
		GameTooltip:Show()
	end)
	b:SetScript("OnLeave", GameTooltip_Hide)
	b:SetScript("OnShow", UpdateExportButtons)
	buttons[key] = b
	return b
end

local hookedSocial = false

local function CreateExportButtons()
	-- New Social window: the Raid tab has no free space, so the button sits just under the window.
	local social = SocialUIFrame and SocialUIFrame.RaidFrame
	if social and not buttons.social then
		local b = MakeButton("social", social, "SharedButtonTemplate", 160, 32)
		b:SetPoint("TOPRIGHT", social, "BOTTOMRIGHT", 0, -6)
	end
	if SocialUIFrame and not hookedSocial then
		-- The tab's content frame can be created later; check again whenever the window opens.
		SocialUIFrame:HookScript("OnShow", CreateExportButtons)
		hookedSocial = true
	end
	-- Classic Friends window.
	if RaidFrame and not buttons.classic then
		local b = MakeButton("classic", RaidFrame, "UIPanelButtonTemplate", 110, 21)
		b:SetPoint("BOTTOMLEFT", 7, 5)
	end
	UpdateExportButtons()
end

local events = CreateFrame("Frame")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("GROUP_ROSTER_UPDATE")
events:SetScript("OnEvent", function(_, event)
	if event == "GROUP_ROSTER_UPDATE" then
		UpdateExportButtons()
	else
		CreateExportButtons()
	end
end)

-- "Copy name" in the right-click menu of LFG Forever's players list (the LFG Forever addon).
-- The game's own Copy Character Name is not in that menu, and the menu has no tag
-- (MenuUtil.CreateContextMenu from LFGForever/core/listpanel.lua), so Menu.ModifyMenu cannot reach it.
-- Instead, right after LFG Forever opens it, we open the same menu again with one more entry
-- under the player's name. Opening a menu closes the one before, so only ours stays on screen.
local LFG_FOREVER_LIST = "LFGForever[/\\]core[/\\]listpanel%.lua"
local reopening = false

local function CanRead(value)
	return value ~= nil and (canaccessvalue == nil or canaccessvalue(value)) and not IsSecret(value)
end

local function AddCopyNameEntry(rootDescription)
	-- The menu starts with a title holding the player's name. When the name is hidden,
	-- LFG Forever shows only Report Advertisement: no title, so nothing to add.
	local elements = {}
	for _, element in rootDescription:EnumerateElementDescriptions() do
		elements[#elements + 1] = element
		if #elements == 2 then break end
	end
	if #elements < 2 then return end
	local title = MenuUtil.GetElementText(elements[1])
	if not CanRead(title) or type(title) ~= "string" then return end
	local name = FormatName(title)
	if not name then return end
	rootDescription:Insert(MenuUtil.CreateButton(L.COPY_NAME, function()
		ShowCopy(name, L.COPY_HINT, 1)
	end), 2)
end

local function OnContextMenu(owner, generator, ...)
	-- LFG Forever opens this menu with no owner; almost every other menu has one.
	if reopening or owner ~= nil or type(generator) ~= "function" then return end
	local stack = debugstack(1, 12, 0)
	if not (stack and stack:find(LFG_FOREVER_LIST)) then return end
	reopening = true
	pcall(MenuUtil.CreateContextMenu, nil, function(menuOwner, rootDescription, ...)
		generator(menuOwner, rootDescription, ...)
		AddCopyNameEntry(rootDescription)
	end, ...)
	reopening = false
end

if MenuUtil and MenuUtil.CreateContextMenu then
	hooksecurefunc(MenuUtil, "CreateContextMenu", OnContextMenu)
end

SLASH_RAIDCHECK1 = "/raidcheck"
SLASH_RAIDCHECK2 = "/rcheck"
SlashCmdList.RAIDCHECK = ExportRaid
