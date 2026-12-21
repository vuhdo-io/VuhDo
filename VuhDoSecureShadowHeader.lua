local _;

local _G = _G;

local pairs = pairs;
local tostring = tostring;
local type = type;
local format = string.format;
local strmatch = string.match;
local floor = math.floor;
local tinsert = table.insert;
local tremove = table.remove;
local tconcat = table.concat;
local twipe = table.wipe;

local CreateFrame = CreateFrame;
local InCombatLockdown = InCombatLockdown;
local IsInRaid = IsInRaid;
local IsInGroup = IsInGroup;
local GetNumGroupMembers = GetNumGroupMembers;
local GetRaidRosterInfo = GetRaidRosterInfo;
local UnitName = UnitName;
local UnitExists = UnitExists;
local RegisterStateDriver = RegisterStateDriver;
local SecureHandlerExecute = SecureHandlerExecute;
local SecureHandlerSetFrameRef = SecureHandlerSetFrameRef;
local issecretvalue = issecretvalue;

local VUHDO_SECURE_NUM_ID_HEADERS = 6;
local VUHDO_SECURE_MAX_HEADER_CHILDREN = 40;
local VUHDO_SECURE_UNIT_TYPE_PLAYER = 0;
local VUHDO_SECURE_UNIT_TYPE_PET = 1;
local VUHDO_SECURE_UNIT_TYPE_VEHICLE = 2;
local VUHDO_SECURE_SPARE_UNIT = "raid40";
local VUHDO_SECURE_MAX_GROUP_SIZE = 5;
local VUHDO_SECURE_GROUP_HEADER_FILTERS = { "2,4,6,8", "3,4,7,8", "5,6,7,8" };

local VUHDO_SECURE_INIT_SNIPPET = [=[

	sButtons = newtable();
	sTargetButtons = newtable();
	sTotButtons = newtable();
	sHeaderChildren = newtable();
	sIdButtons = newtable();
	sIdUnits = newtable();
	sIdNames = newtable();
	sFallbackSpareKeys = newtable();
	sGroupSpareKeys = newtable();
	sUsedSpareKeys = newtable();
	sIdSpareKeys = newtable();
	sIdGroupNums = newtable();
	sNewMemberSpareKeys = newtable();
	sNewMemberGroupNums = newtable();
	sAllocatedSpareKeys = newtable();
	sIconFrames = newtable();
	sMacroUnits = newtable();
	sMacroNames = newtable();
	sMacroAttrNames = newtable();
	sTargetMacroAttrNames = newtable();

	sClickHeader = self:GetFrameRef("vuhdo_click_header");

	sIsActive = false;
	sIsCliqueCompat = false;

	sNumIds = 0;
	sPlayerId = 0;

]=];

local VUHDO_SECURE_REGISTER_BUTTON_SNIPPET = [=[

	local tButtonKey = self:GetAttribute("vuhdo_button_key");

	sButtons[tButtonKey] = self:GetFrameRef("vuhdo_heal_button");
	sTargetButtons[tButtonKey] = self:GetFrameRef("vuhdo_target_button");
	sTotButtons[tButtonKey] = self:GetFrameRef("vuhdo_tot_button");

]=];

local VUHDO_SECURE_REGISTER_ICONS_SNIPPET = [=[

	local tButtonKey = self:GetAttribute("vuhdo_button_key");
	local tIconFrames = sIconFrames[tButtonKey];

	if not tIconFrames then
		tIconFrames = newtable();
		sIconFrames[tButtonKey] = tIconFrames;
	end

	local tIndex = 1;

	while tIconFrames[tIndex] do
		tIndex = tIndex + 1;
	end

	for tCnt = 1, self:GetAttribute("vuhdo_icon_frame_count") do
		tIconFrames[tIndex] = self:GetFrameRef("vuhdo_icon_frame" .. tCnt);
		tIndex = tIndex + 1;
	end

]=];

local VUHDO_SECURE_REWRITE_SNIPPET = [=[

	local tButtonKey, tButtonType, tOldUnit, tNewUnit, tOldPet, tNewPet, tNamePattern, tNameReplacement = ...;

	local tButton;
	local tAttrNames;

	if tButtonType == 0 then
		tButton = sButtons[tButtonKey];
		tAttrNames = sMacroAttrNames;
	elseif tButtonType == 1 then
		tButton = sTargetButtons[tButtonKey];
		tAttrNames = sTargetMacroAttrNames;
	else
		tButton = sTotButtons[tButtonKey];
		tAttrNames = sTargetMacroAttrNames;
	end

	if not tButton then
		return;
	end

	local tIndex = 1;
	local tMacroText;
	local tNewMacroText;

	while tAttrNames[tIndex] do
		tMacroText = tButton:GetAttribute(tAttrNames[tIndex]);

		if rawtype(tMacroText) == "string" then
			tNewMacroText = gsub(tMacroText, tOldUnit .. "%f[%D]", tNewUnit);

			if tOldPet then
				tNewMacroText = gsub(tNewMacroText, tOldPet .. "%f[%D]", tNewPet);
			end

			if tNamePattern then
				tNewMacroText = gsub(tNewMacroText, tNamePattern, tNameReplacement);
			end

			if tNewMacroText ~= tMacroText then
				tButton:SetAttribute(tAttrNames[tIndex], tNewMacroText);
			end
		end

		tIndex = tIndex + 1;
	end

]=];

local VUHDO_SECURE_REGISTER_HEADER_SNIPPET = [=[

	local tChildren = newtable();

	for tCnt = 1, 40 do
		tChildren[tCnt] = self:GetFrameRef("vuhdo_header_child" .. tCnt);
	end

	sHeaderChildren[self:GetAttribute("vuhdo_header_num")] = tChildren;

]=];

local VUHDO_SECURE_TRIGGER_SNIPPET = [=[

	self:GetFrameRef("vuhdo_manager"):SetAttribute("state-vuhdo_roster", "dirty");

]=];

local VUHDO_SECURE_STATE_SNIPPET = [=[

	if newstate == "dirty" or not sIsActive or not PlayerInCombat() then
		return;
	end

	self:RunAttribute("vuhdo_decode");

]=];

local VUHDO_SECURE_ASSIGN_SNIPPET = [=[

	local tButtonKey, tUnitType, tRosterUnit, tId = ...;

	local tButton = sButtons[tButtonKey];

	if not tButton then
		return;
	end

	local tTargetButton = sTargetButtons[tButtonKey];
	local tTotButton = sTotButtons[tButtonKey];
	local tIconFrames = sIconFrames[tButtonKey];
	local tIndex = 1;
	local tUnit = tRosterUnit;

	if tUnit and tUnitType ~= 0 then
		if tUnit == "player" then
			tUnit = "pet";
		else
			tUnit = (gsub(tUnit, "^(%a+)(%d+)$", "%1pet%2"));
		end
	end

	if not tUnit then
		tButton:SetAttribute("unit", nil);

		if tTargetButton then
			tTargetButton:SetAttribute("unit", nil);
		end

		if tTotButton then
			tTotButton:SetAttribute("unit", nil);
		end

		while tIconFrames and tIconFrames[tIndex] do
			tIconFrames[tIndex]:SetAttribute("unit", nil);

			tIndex = tIndex + 1;
		end

		tButton:Hide();

		return;
	end

	local tMacroUnit = sMacroUnits[tButtonKey];
	local tMacroName = sMacroNames[tButtonKey];
	local tNewName = sIdNames[tId];

	local tNamePattern;
	local tNameReplacement;

	if tUnitType == 0 and tMacroName ~= false and tMacroName ~= tNewName then
		if tMacroName then
			tNamePattern = "%f[%w\128-\255]" .. gsub(tMacroName, "%p", "%%%0") .. "%f[^%w\128-\255]";
		else
			tNamePattern = "[Vv][Dd][Nn][Aa][Mm][Ee]";
		end

		tNameReplacement = tNewName and gsub(tNewName, "%%", "%%%%") or "vdname";
	end

	if tMacroUnit and (tMacroUnit ~= tUnit or tNamePattern) then
		local tOldPet;
		local tNewPet;

		if tUnitType == 0 then
			tOldPet = (gsub(tMacroUnit, "^(%a+)(%d+)$", "%1pet%2"));

			if tUnit == "player" then
				tNewPet = "pet";
			else
				tNewPet = (gsub(tUnit, "^(%a+)(%d+)$", "%1pet%2"));
			end
		end

		self:RunAttribute("vuhdo_rewrite", tButtonKey, 0, tMacroUnit, tUnit, tOldPet, tNewPet, tNamePattern, tNameReplacement);
		self:RunAttribute("vuhdo_rewrite", tButtonKey, 1, tMacroUnit, tUnit, tOldPet, tNewPet);
		self:RunAttribute("vuhdo_rewrite", tButtonKey, 2, tMacroUnit, tUnit, tOldPet, tNewPet);

		sMacroUnits[tButtonKey] = tUnit;

		if tNamePattern then
			sMacroNames[tButtonKey] = tNewName;

			tButton:SetAttribute("vuhdo-macro-name", tNewName);
		end
	end

	tButton:SetAttribute("unit", tUnit);

	if tTargetButton then
		tTargetButton:SetAttribute("unit", tUnit .. "target");
	end

	if tTotButton then
		tTotButton:SetAttribute("unit", tUnit .. "targettarget");
	end

	while tIconFrames and tIconFrames[tIndex] do
		tIconFrames[tIndex]:SetAttribute("unit", tUnit);

		tIndex = tIndex + 1;
	end

	if tUnitType ~= 2 and not sIsCliqueCompat and sClickHeader then
		if tUnitType == 0 then
			tButton:SetAttribute("vuhdo-name", sIdNames[tId] or "");

			if tUnit == "player" then
				tButton:SetAttribute("vuhdo-pet", "pet");
			else
				tButton:SetAttribute("vuhdo-pet", (gsub(tUnit, "^(%a+)(%d+)$", "%1pet%2")));
			end
		end

		tButton:SetAttribute("vuhdo-target", tUnit .. "target");

		local tClickSnippet = sClickHeader:GetAttribute("vuhdo_setup_clicks");

		if tClickSnippet then
			sClickHeader:RunFor(tButton, tClickSnippet);
		end
	end

	tButton:Show();

]=];

local VUHDO_SECURE_DECODE_SNIPPET = [=[

	local tUnitIds = newtable();

	local tBitMask = 1;

	local tChildren;
	local tUnit;

	for tHeaderNum = 1, 6 do
		tChildren = sHeaderChildren[tHeaderNum];

		for tCnt = 1, 40 do
			tUnit = tChildren[tCnt]:GetAttribute("unit");

			if not tUnit then
				break;
			end

			tUnitIds[tUnit] = (tUnitIds[tUnit] or 0) + tBitMask;
		end

		tBitMask = tBitMask * 2;
	end

	local tUnitGroupMasks = newtable();

	tBitMask = 1;

	for tHeaderNum = 7, 9 do
		tChildren = sHeaderChildren[tHeaderNum];

		for tCnt = 1, 40 do
			tUnit = tChildren[tCnt]:GetAttribute("unit");

			if not tUnit then
				break;
			end

			tUnitGroupMasks[tUnit] = (tUnitGroupMasks[tUnit] or 0) + tBitMask;
		end

		tBitMask = tBitMask * 2;
	end

	local tIdUnits = newtable();

	for tRosterUnit, tId in pairs(tUnitIds) do
		tIdUnits[tId] = tRosterUnit;
	end

	local tPendingIds = newtable();
	local tPendingCanFallback = newtable();

	local tNumPending = 0;

	local tNewUnit;
	local tNewGroupNum;
	local tHasGroupChanged;
	local tHasGroupButton;
	local tHasLostButton;
	local tButtons;
	local tSpareKeys;
	local tButtonGroupNum;
	local tIndex;

	for tId = 1, sNumIds do
		if tId ~= sPlayerId then
			tNewUnit = tIdUnits[tId];
			tNewGroupNum = sIdGroupNums[tId] or 0;

			if tNewUnit and tNewGroupNum ~= 0 then
				tNewGroupNum = (tUnitGroupMasks[tNewUnit] or 0) + 1;
			end

			tHasGroupChanged = tNewGroupNum ~= (sIdGroupNums[tId] or 0);

			if tHasGroupChanged or tNewUnit ~= sIdUnits[tId] then
				sIdUnits[tId] = tNewUnit;
				sIdGroupNums[tId] = tNewGroupNum;

				tHasGroupButton = false;
				tHasLostButton = false;
				tButtons = sIdButtons[tId];
				tIndex = 1;

				while tButtons and tButtons[tIndex] do
					tButtonGroupNum = tButtons[tIndex + 2];

					if tButtonGroupNum == 0 or tButtonGroupNum == tNewGroupNum then
						if tButtonGroupNum ~= 0 then
							tHasGroupButton = true;
						end

						self:RunAttribute("vuhdo_assign", tButtons[tIndex], tButtons[tIndex + 1], tNewUnit, tId);
					else
						tHasLostButton = true;

						if tHasGroupChanged then
							self:RunAttribute("vuhdo_assign", tButtons[tIndex], tButtons[tIndex + 1], nil, tId);
						end
					end

					tIndex = tIndex + 3;
				end

				tSpareKeys = sIdSpareKeys[tId];

				if tSpareKeys and (tHasGroupChanged or not tNewUnit) then
					tIndex = 1;

					while tSpareKeys[tIndex] do
						sUsedSpareKeys[tSpareKeys[tIndex]] = nil;

						self:RunAttribute("vuhdo_assign", tSpareKeys[tIndex], 0, nil, 0);

						tIndex = tIndex + 1;
					end

					sIdSpareKeys[tId] = nil;
					tSpareKeys = nil;
				end

				if tSpareKeys then
					tIndex = 1;

					while tSpareKeys[tIndex] do
						self:RunAttribute("vuhdo_assign", tSpareKeys[tIndex], 0, tNewUnit, tId);

						tIndex = tIndex + 1;
					end
				elseif tNewUnit and tHasGroupChanged and not tHasGroupButton then
					tNumPending = tNumPending + 1;
					tPendingIds[tNumPending] = tId;
					tPendingCanFallback[tId] = tHasLostButton;
				end
			end
		end
	end

	local tNewMemberGroupNums = newtable();

	tChildren = sHeaderChildren[0];

	for tCnt = 1, 40 do
		tUnit = tChildren[tCnt]:GetAttribute("unit");

		if not tUnit then
			break;
		end

		if not tUnitIds[tUnit] then
			tNewMemberGroupNums[tUnit] = (tUnitGroupMasks[tUnit] or 0) + 1;
		end
	end

	for tRosterUnit, tNewMemberKeys in pairs(sNewMemberSpareKeys) do
		if tNewMemberGroupNums[tRosterUnit] ~= sNewMemberGroupNums[tRosterUnit] then
			tIndex = 1;

			while tNewMemberKeys[tIndex] do
				sUsedSpareKeys[tNewMemberKeys[tIndex]] = nil;

				self:RunAttribute("vuhdo_assign", tNewMemberKeys[tIndex], 0, nil, 0);

				tIndex = tIndex + 1;
			end

			sNewMemberSpareKeys[tRosterUnit] = nil;
			sNewMemberGroupNums[tRosterUnit] = nil;
		end
	end

	local tId;

	for tCnt = 1, tNumPending do
		tId = tPendingIds[tCnt];

		self:RunAttribute("vuhdo_allocate", sIdGroupNums[tId], sIdUnits[tId], tId, tPendingCanFallback[tId]);

		sIdSpareKeys[tId] = sAllocatedSpareKeys;
	end

	for tRosterUnit, tNewMemberGroupNum in pairs(tNewMemberGroupNums) do
		if not sNewMemberSpareKeys[tRosterUnit] then
			self:RunAttribute("vuhdo_allocate", tNewMemberGroupNum, tRosterUnit, 0, true);

			sNewMemberSpareKeys[tRosterUnit] = sAllocatedSpareKeys;
			sNewMemberGroupNums[tRosterUnit] = tNewMemberGroupNum;
		end
	end

]=];

local VUHDO_SECURE_ALLOCATE_SNIPPET = [=[

	local tGroupNum, tRosterUnit, tId, tCanUseFallback = ...;

	local tUsedColumns = newtable();

	local tGroupSpareKeys = sGroupSpareKeys[tGroupNum];
	local tNumAllocated = 0;
	local tIndex = 1;

	local tButtonKey;

	sAllocatedSpareKeys = newtable();

	while tGroupSpareKeys and tGroupSpareKeys[tIndex] do
		tButtonKey = tGroupSpareKeys[tIndex + 1];

		if not tUsedColumns[tGroupSpareKeys[tIndex]] and not sUsedSpareKeys[tButtonKey] then
			tUsedColumns[tGroupSpareKeys[tIndex]] = true;
			sUsedSpareKeys[tButtonKey] = true;

			tNumAllocated = tNumAllocated + 1;
			sAllocatedSpareKeys[tNumAllocated] = tButtonKey;
		end

		tIndex = tIndex + 2;
	end

	if tNumAllocated == 0 and tCanUseFallback then
		tIndex = 1;

		while sFallbackSpareKeys[tIndex] do
			tButtonKey = sFallbackSpareKeys[tIndex];

			if not sUsedSpareKeys[tButtonKey] then
				sUsedSpareKeys[tButtonKey] = true;

				tNumAllocated = 1;
				sAllocatedSpareKeys[1] = tButtonKey;

				break;
			end

			tIndex = tIndex + 1;
		end
	end

	for tCnt = 1, tNumAllocated do
		self:RunAttribute("vuhdo_assign", sAllocatedSpareKeys[tCnt], 0, tRosterUnit, tId);
	end

]=];

local VUHDO_SECURE_DUMP_SNIPPET = [=[

	print("[VD:Roster] active=" .. tostring(sIsActive) .. " ids=" .. tostring(sNumIds) .. " player=" .. tostring(sPlayerId) .. " clique=" .. tostring(sIsCliqueCompat));

	local tEntries;
	local tIndex;
	local tText;

	for tId = 1, sNumIds do
		tEntries = sIdButtons[tId];
		tText = "";
		tIndex = 1;

		while tEntries and tEntries[tIndex] do
			tText = tText .. " " .. tEntries[tIndex] .. ":" .. tEntries[tIndex + 1] .. ":" .. tEntries[tIndex + 2];
			tIndex = tIndex + 3;
		end

		print("[VD:Roster] id=" .. tId .. " unit=" .. tostring(sIdUnits[tId]) .. " group=" .. tostring(sIdGroupNums[tId]) .. " name=" .. tostring(sIdNames[tId]) .. " buttons=" .. tText);

		tEntries = sIdSpareKeys[tId];
		tText = "";
		tIndex = 1;

		while tEntries and tEntries[tIndex] do
			tText = tText .. " " .. tEntries[tIndex];
			tIndex = tIndex + 1;
		end

		if tText ~= "" then
			print("[VD:Roster] id=" .. tId .. " moved to spares" .. tText);
		end
	end

	tText = "";
	tIndex = 1;

	while sFallbackSpareKeys[tIndex] do
		tText = tText .. " " .. sFallbackSpareKeys[tIndex] .. (sUsedSpareKeys[sFallbackSpareKeys[tIndex]] and "*" or "");
		tIndex = tIndex + 1;
	end

	print("[VD:Roster] fallback spares=" .. tText);

	for tGroupNum = 1, 8 do
		tEntries = sGroupSpareKeys[tGroupNum];
		tText = "";
		tIndex = 1;

		while tEntries and tEntries[tIndex] do
			tText = tText .. " " .. tEntries[tIndex + 1] .. (sUsedSpareKeys[tEntries[tIndex + 1]] and "*" or "");
			tIndex = tIndex + 2;
		end

		if tText ~= "" then
			print("[VD:Roster] group " .. tGroupNum .. " spares=" .. tText);
		end
	end

	for tRosterUnit, tNewMemberKeys in pairs(sNewMemberSpareKeys) do
		tText = "";
		tIndex = 1;

		while tNewMemberKeys[tIndex] do
			tText = tText .. " " .. tNewMemberKeys[tIndex];
			tIndex = tIndex + 1;
		end

		print("[VD:Roster] new member=" .. tRosterUnit .. " group=" .. tostring(sNewMemberGroupNums[tRosterUnit]) .. " spares=" .. tText);
	end

	local tChildren;
	local tUnit;

	for tHeaderNum = 0, 9 do
		tChildren = sHeaderChildren[tHeaderNum];
		tText = "";

		for tCnt = 1, 40 do
			tUnit = tChildren[tCnt]:GetAttribute("unit");

			if tUnit then
				tText = tText .. " " .. tUnit;
			end
		end

		print("[VD:Roster] header=" .. tHeaderNum .. tText);
	end

]=];

local sManagerFrame;
local sShadowHeaders = { };
local sIsInitialized = false;
local sIsActive = false;
local sInactiveReason = "not initialized";
local sButtonKeys = { };
local sUnitIds = { };
local sIdUnits = { };
local sIdNames = { };
local sIdButtons = { };
local sHeaderNameLists = { };
local sPushLines = { };
local sEmpty = { };
local sNameListParts = { };
local sFallbackSpareKeys = { };
local sRegisteredIconFrames = { };
local sNewIconFrames = { };
local sMacroUnits = { };
local sMacroNames = { };
local sMacroAttrNames = { };
local sTargetMacroAttrNames = { };
local sSampleButton;
local sPanelSpareSlots = { };
local sSpareStartIndices = { };
local sGroupSpareKeys = { };
local sIdGroupNums = { };
local sNumIds = 0;
local sPlayerId = 0;
local sSecretsEnabled = VUHDO_SECRETS_ENABLED;

local VUHDO_CONFIG;
local VUHDO_RAID;
local VUHDO_GROUPS;
local VUHDO_UNIT_BUTTONS;
local VUHDO_UNIT_BUTTONS_PANEL;
local VUHDO_BUTTON_CACHE;
local VUHDO_INTERNAL_TOGGLES;
local VUHDO_MODIFIER_KEYS;
local VUHDO_PANEL_SETUP;
local VUHDO_PANEL_DYN_MODELS;

local VUHDO_getGroupMembers;
local VUHDO_isPanelHorizontal;
local VUHDO_getPanelButtons;
local VUHDO_getTargetButton;
local VUHDO_getTotButton;
local VUHDO_getPlayerRaidUnit;
local VUHDO_resetButtonVisuals;
local VUHDO_syncAuraContainersForButton;
local VUHDO_customizeHealButton;
local VUHDO_fullAuraRefresh;
local VUHDO_getBarIconFrame;
local VUHDO_clearUnitAuraFrames;
local VUHDO_updateTargetBars;
local VUHDO_refreshUI;
local VUHDO_getMacroTemplateName;



--
function VUHDO_secureShadowHeaderInitLocalOverrides()

	VUHDO_CONFIG = _G["VUHDO_CONFIG"];
	VUHDO_RAID = _G["VUHDO_RAID"];
	VUHDO_GROUPS = _G["VUHDO_GROUPS"];
	VUHDO_UNIT_BUTTONS = _G["VUHDO_UNIT_BUTTONS"];
	VUHDO_UNIT_BUTTONS_PANEL = _G["VUHDO_UNIT_BUTTONS_PANEL"];
	VUHDO_BUTTON_CACHE = _G["VUHDO_BUTTON_CACHE"];
	VUHDO_INTERNAL_TOGGLES = _G["VUHDO_INTERNAL_TOGGLES"];
	VUHDO_MODIFIER_KEYS = _G["VUHDO_MODIFIER_KEYS"];
	VUHDO_PANEL_SETUP = _G["VUHDO_PANEL_SETUP"];
	VUHDO_PANEL_DYN_MODELS = _G["VUHDO_PANEL_DYN_MODELS"];

	VUHDO_getGroupMembers = _G["VUHDO_getGroupMembers"];
	VUHDO_isPanelHorizontal = _G["VUHDO_isPanelHorizontal"];
	VUHDO_getPanelButtons = _G["VUHDO_getPanelButtons"];
	VUHDO_getTargetButton = _G["VUHDO_getTargetButton"];
	VUHDO_getTotButton = _G["VUHDO_getTotButton"];
	VUHDO_getPlayerRaidUnit = _G["VUHDO_getPlayerRaidUnit"];
	VUHDO_resetButtonVisuals = _G["VUHDO_resetButtonVisuals"];
	VUHDO_syncAuraContainersForButton = _G["VUHDO_syncAuraContainersForButton"];
	VUHDO_customizeHealButton = _G["VUHDO_customizeHealButton"];
	VUHDO_fullAuraRefresh = _G["VUHDO_fullAuraRefresh"];
	VUHDO_getBarIconFrame = _G["VUHDO_getBarIconFrame"];
	VUHDO_clearUnitAuraFrames = _G["VUHDO_clearUnitAuraFrames"];
	VUHDO_updateTargetBars = _G["VUHDO_updateTargetBars"];
	VUHDO_refreshUI = _G["VUHDO_refreshUI"];
	VUHDO_getMacroTemplateName = _G["VUHDO_getMacroTemplateName"];

	return;

end



--
function VUHDO_isCombatRosterEnabled()

	return (VUHDO_CONFIG["COMBAT_ROSTER"] or sEmpty)["enabled"];

end



do
	--
	local function VUHDO_removeSecureButtonFromList(aButtons, aButton)

		if not aButtons then
			return;
		end

		for tIndex = #aButtons, 1, -1 do
			if aButtons[tIndex] == aButton then
				tremove(aButtons, tIndex);
			end
		end

		return;

	end



	--
	local tIconFrame;
	local function VUHDO_setSecureIconFrameUnits(aButton, aUnit)

		for tCnt = 40, VUHDO_CONFIG["CUSTOM_DEBUFF"]["max_num"] + 39 do
			tIconFrame = VUHDO_getBarIconFrame(aButton, tCnt);

			if tIconFrame then
				tIconFrame["raidid"] = aUnit;
			end
		end

		return;

	end



	--
	local tPanelNum;
	local tOldUnit;
	local function VUHDO_secureHealButtonOnAttributeChanged(aButton, anAttrName, aNewUnit)

		if anAttrName ~= "unit" or aButton["raidid"] == aNewUnit or not InCombatLockdown() then
			return;
		end

		tPanelNum = VUHDO_BUTTON_CACHE[aButton];
		tOldUnit = aButton["raidid"];

		if tOldUnit then
			VUHDO_removeSecureButtonFromList(VUHDO_UNIT_BUTTONS[tOldUnit], aButton);
			VUHDO_removeSecureButtonFromList((VUHDO_UNIT_BUTTONS_PANEL[tOldUnit] or sEmpty)[tPanelNum], aButton);
		end

		aButton["raidid"] = aNewUnit;
		aButton["isSpareSetUp"] = nil;

		VUHDO_setSecureIconFrameUnits(aButton, aNewUnit);

		if not aNewUnit then
			VUHDO_clearUnitAuraFrames(aButton);

			return;
		end

		if not VUHDO_UNIT_BUTTONS[aNewUnit] then
			VUHDO_UNIT_BUTTONS[aNewUnit] = { };
			VUHDO_UNIT_BUTTONS_PANEL[aNewUnit] = { };
		end

		if not VUHDO_UNIT_BUTTONS_PANEL[aNewUnit][tPanelNum] then
			VUHDO_UNIT_BUTTONS_PANEL[aNewUnit][tPanelNum] = { };
		end

		tinsert(VUHDO_UNIT_BUTTONS[aNewUnit], aButton);
		tinsert(VUHDO_UNIT_BUTTONS_PANEL[aNewUnit][tPanelNum], aButton);

		VUHDO_resetButtonVisuals(aButton);
		VUHDO_syncAuraContainersForButton(aButton, aNewUnit);

		if VUHDO_RAID[aNewUnit] then
			VUHDO_customizeHealButton(aButton);
			VUHDO_fullAuraRefresh(aNewUnit);

			if VUHDO_INTERNAL_TOGGLES[22] then -- VUHDO_UPDATE_UNIT_TARGET
				VUHDO_updateTargetBars(aNewUnit);
			end
		end

		return;

	end



	--
	local tTargetButton;
	local tTotButton;
	function VUHDO_registerSecureHealButton(aButton, aPanelNum, aButtonNum)

		if not sIsInitialized or sButtonKeys[aButton] or InCombatLockdown() then
			return;
		end

		tTargetButton = VUHDO_getTargetButton(aButton);
		tTotButton = VUHDO_getTotButton(aButton);

		if not tTargetButton or not tTotButton then
			return;
		end

		SecureHandlerSetFrameRef(sManagerFrame, "vuhdo_heal_button", aButton);
		SecureHandlerSetFrameRef(sManagerFrame, "vuhdo_target_button", tTargetButton);
		SecureHandlerSetFrameRef(sManagerFrame, "vuhdo_tot_button", tTotButton);

		sManagerFrame:SetAttribute("vuhdo_button_key", aPanelNum * 100 + aButtonNum);

		SecureHandlerExecute(sManagerFrame, VUHDO_SECURE_REGISTER_BUTTON_SNIPPET);

		aButton:HookScript("OnAttributeChanged", VUHDO_secureHealButtonOnAttributeChanged);

		sButtonKeys[aButton] = aPanelNum * 100 + aButtonNum;

		return;

	end



	--
	local tIconFrame;
	local function VUHDO_registerSecureIconFrames(aButton)

		if not sButtonKeys[aButton] then
			return;
		end

		twipe(sNewIconFrames);

		for tCnt = 40, VUHDO_CONFIG["CUSTOM_DEBUFF"]["max_num"] + 39 do
			tIconFrame = VUHDO_getBarIconFrame(aButton, tCnt);

			if tIconFrame and not sRegisteredIconFrames[tIconFrame] then
				tinsert(sNewIconFrames, tIconFrame);
			end
		end

		if #sNewIconFrames == 0 then
			return;
		end

		for tIndex, tNewIconFrame in pairs(sNewIconFrames) do
			SecureHandlerSetFrameRef(sManagerFrame, format("vuhdo_icon_frame%d", tIndex), tNewIconFrame);

			sRegisteredIconFrames[tNewIconFrame] = true;
		end

		sManagerFrame:SetAttribute("vuhdo_button_key", sButtonKeys[aButton]);
		sManagerFrame:SetAttribute("vuhdo_icon_frame_count", #sNewIconFrames);

		SecureHandlerExecute(sManagerFrame, VUHDO_SECURE_REGISTER_ICONS_SNIPPET);

		return;

	end



	--
	function VUHDO_registerAllSecureHealButtons()

		if not sIsInitialized or InCombatLockdown() then
			return;
		end

		for tPanelNum = 1, 10 do -- VUHDO_MAX_PANELS
			for tButtonNum, tButton in pairs(VUHDO_getPanelButtons(tPanelNum)) do
				VUHDO_registerSecureHealButton(tButton, tPanelNum, tButtonNum);
				VUHDO_registerSecureIconFrames(tButton);
			end
		end

		return;

	end
end



do
	--
	local tHeader;
	local function VUHDO_createSecureShadowHeader(aHeaderNum, aChildTemplate, aNameList, aGroupFilter)

		tHeader = CreateFrame("Frame", format("VuhDoSecureShadowHeader%d", aHeaderNum), UIParent, "SecureGroupHeaderTemplate");

		tHeader:SetAttribute("template", aChildTemplate);
		tHeader:SetAttribute("templateType", "Frame");
		tHeader:SetAttribute("showRaid", true);
		tHeader:SetAttribute("showParty", true);
		tHeader:SetAttribute("showPlayer", true);
		tHeader:SetAttribute("showSolo", true);
		tHeader:SetAttribute("nameList", aNameList);
		tHeader:SetAttribute("groupFilter", aGroupFilter);
		tHeader:SetAttribute("startingIndex", 1 - VUHDO_SECURE_MAX_HEADER_CHILDREN);

		tHeader:Show();

		tHeader:SetAttribute("startingIndex", 1);

		for tCnt = 1, VUHDO_SECURE_MAX_HEADER_CHILDREN do
			SecureHandlerSetFrameRef(sManagerFrame, format("vuhdo_header_child%d", tCnt), tHeader:GetAttribute(format("child%d", tCnt)));
		end

		sManagerFrame:SetAttribute("vuhdo_header_num", aHeaderNum);

		SecureHandlerExecute(sManagerFrame, VUHDO_SECURE_REGISTER_HEADER_SNIPPET);

		sShadowHeaders[aHeaderNum] = tHeader;
		sHeaderNameLists[aHeaderNum] = aNameList;

		return tHeader;

	end



	--
	local tHeader;
	local tTriggerFrame;
	function VUHDO_initSecureShadowHeader()

		if sIsInitialized or not VUHDO_isCombatRosterEnabled() or InCombatLockdown() then
			return;
		end

		sManagerFrame = CreateFrame("Frame", "VuhDoSecureManagerFrame", UIParent, "SecureHandlerStateTemplate");

		SecureHandlerSetFrameRef(sManagerFrame, "vuhdo_click_header", _G["VuhDoHealButtonSecureHeaderFrame"]);
		SecureHandlerExecute(sManagerFrame, VUHDO_SECURE_INIT_SNIPPET);

		sManagerFrame:SetAttribute("vuhdo_decode", VUHDO_SECURE_DECODE_SNIPPET);
		sManagerFrame:SetAttribute("vuhdo_assign", VUHDO_SECURE_ASSIGN_SNIPPET);
		sManagerFrame:SetAttribute("vuhdo_rewrite", VUHDO_SECURE_REWRITE_SNIPPET);
		sManagerFrame:SetAttribute("vuhdo_allocate", VUHDO_SECURE_ALLOCATE_SNIPPET);
		sManagerFrame:SetAttribute("_onstate-vuhdo_roster", VUHDO_SECURE_STATE_SNIPPET);

		for tHeaderNum = 1, VUHDO_SECURE_NUM_ID_HEADERS do
			VUHDO_createSecureShadowHeader(tHeaderNum, "SecureFrameTemplate", "", nil);
		end

		for tFilterIndex, tGroupFilter in pairs(VUHDO_SECURE_GROUP_HEADER_FILTERS) do
			VUHDO_createSecureShadowHeader(VUHDO_SECURE_NUM_ID_HEADERS + tFilterIndex, "SecureFrameTemplate", nil, tGroupFilter);
		end

		tHeader = VUHDO_createSecureShadowHeader(0, "SecureFrameTemplate", nil, nil);
		tTriggerFrame = tHeader:GetAttribute("child1");

		SecureHandlerSetFrameRef(tTriggerFrame, "vuhdo_manager", sManagerFrame);
		tTriggerFrame:SetAttribute("refreshUnitChange", VUHDO_SECURE_TRIGGER_SNIPPET);

		RegisterStateDriver(sManagerFrame, "vuhdo_roster", "idle");

		sIsInitialized = true;
		sInactiveReason = "no mappings pushed yet";

		VUHDO_registerAllSecureHealButtons();

		return;

	end
end



do
	--
	function VUHDO_getSecureSpareUnit()

		return VUHDO_SECURE_SPARE_UNIT;

	end



	--
	local function VUHDO_canUseSecureSpareSlots()

		return sIsInitialized and VUHDO_isCombatRosterEnabled() and IsInGroup();

	end



	--
	function VUHDO_resetSecureSpareSlots(aPanelNum)

		if sPanelSpareSlots[aPanelNum] then
			twipe(sPanelSpareSlots[aPanelNum]);
		else
			sPanelSpareSlots[aPanelNum] = { };
		end

		sSpareStartIndices[aPanelNum] = nil;

		return;

	end



	--
	local tGroupNum;
	function VUHDO_getSecureModelGroupNum(aModelId)

		if aModelId >= 1 and aModelId <= 8 then -- VUHDO_ID_GROUP_1 .. VUHDO_ID_GROUP_8
			return aModelId;
		end

		if aModelId == 10 then -- VUHDO_ID_GROUP_OWN
			tGroupNum = _G["VUHDO_PLAYER_GROUP"];

			return tGroupNum and tGroupNum >= 1 and tGroupNum <= 8 and tGroupNum or nil;
		end

		return nil;

	end



	--
	local tModels;
	local tScaling;
	local tPlacesPerLine;
	local tLineIndex;
	local tMaxBars;
	local tNumBars;
	local function VUHDO_getSecureGridLineInfo(aPanelNum, aPlaceNum)

		tModels = VUHDO_PANEL_DYN_MODELS[aPanelNum];
		tScaling = VUHDO_PANEL_SETUP[aPanelNum]["SCALING"];
		tPlacesPerLine = VUHDO_isPanelHorizontal(aPanelNum) and tScaling["maxRowsWhenLoose"] or tScaling["maxColumnsWhenStructured"];
		tLineIndex = floor((aPlaceNum - 1) / tPlacesPerLine);
		tMaxBars = 0;

		for tPlaceNum = tLineIndex * tPlacesPerLine + 1, (tLineIndex + 1) * tPlacesPerLine do
			if tModels[tPlaceNum] then
				tNumBars = #VUHDO_getGroupMembers(tModels[tPlaceNum], aPanelNum, tPlaceNum);

				if tNumBars > tMaxBars then
					tMaxBars = tNumBars;
				end
			end
		end

		return tMaxBars, tLineIndex == floor((#tModels - 1) / tPlacesPerLine);

	end



	--
	local tModels;
	local tScaling;
	local tCapacity;
	local tIsLastLine;
	local tSlots;
	local tBarsPerPlace;
	function VUHDO_addSecureGroupSpareSlots(aPanelNum, aModelIndex, aModelId, aGroupNum, aGroupSize)

		if not aGroupNum or not VUHDO_canUseSecureSpareSlots() then
			return 0;
		end

		tScaling = VUHDO_PANEL_SETUP[aPanelNum]["SCALING"];
		tModels = VUHDO_PANEL_DYN_MODELS[aPanelNum];

		for tModelIndex, tModelId in pairs(tModels) do
			if tModelId == aModelId and tModelIndex ~= aModelIndex then
				return 0;
			end
		end

		tCapacity, tIsLastLine = VUHDO_getSecureGridLineInfo(aPanelNum, aModelIndex);

		if (tIsLastLine and not tScaling["alignBottom"]) or tCapacity > VUHDO_SECURE_MAX_GROUP_SIZE then
			tCapacity = VUHDO_SECURE_MAX_GROUP_SIZE;
		end

		tBarsPerPlace = VUHDO_isPanelHorizontal(aPanelNum) and tScaling["maxColumnsWhenStructured"] or tScaling["maxRowsWhenLoose"];

		if tCapacity > tBarsPerPlace then
			tCapacity = tBarsPerPlace;
		end

		tSlots = sPanelSpareSlots[aPanelNum];

		for tRow = aGroupSize + 1, tCapacity do
			tinsert(tSlots, aGroupNum);
			tinsert(tSlots, aModelIndex);
			tinsert(tSlots, tScaling["alignBottom"] and aGroupSize + 1 - tRow or tRow);
		end

		return tCapacity > aGroupSize and tCapacity - aGroupSize or 0;

	end



	--
	local tSlots;
	local tScaling;
	local tBarsPerPlace;
	local tPlaceNum;
	local tNumInPlace;
	local tLineMaxBars;
	local tPlaceCapacity;
	function VUHDO_addSecureFallbackSpareSlots(aPanelNum, aNumPlaces, aLastColumnSize)

		if not VUHDO_canUseSecureSpareSlots() or aPanelNum ~= VUHDO_CONFIG["COMBAT_ROSTER"]["fallbackPanel"] then
			return;
		end

		tSlots = sPanelSpareSlots[aPanelNum];

		if VUHDO_PANEL_SETUP[aPanelNum]["MODEL"]["ordering"] ~= 0 then -- VUHDO_ORDERING_STRICT
			for tCnt = 1, VUHDO_CONFIG["COMBAT_ROSTER"]["spareButtons"] or 0 do
				tinsert(tSlots, 0);
				tinsert(tSlots, 1);
				tinsert(tSlots, aLastColumnSize + tCnt);
			end

			return;
		end

		tScaling = VUHDO_PANEL_SETUP[aPanelNum]["SCALING"];
		tBarsPerPlace = VUHDO_isPanelHorizontal(aPanelNum) and tScaling["maxColumnsWhenStructured"] or tScaling["maxRowsWhenLoose"];

		if tBarsPerPlace < 1 then
			tBarsPerPlace = 1;
		end

		tPlaceNum = aNumPlaces;
		tNumInPlace = tBarsPerPlace;
		tPlaceCapacity = tBarsPerPlace;
		tLineMaxBars = 0;

		for tCnt = 1, VUHDO_CONFIG["COMBAT_ROSTER"]["spareButtons"] or 0 do
			if tNumInPlace >= tPlaceCapacity then
				tPlaceNum = tPlaceNum + 1;
				tNumInPlace = 0;
				tLineMaxBars = tScaling["alignBottom"] and VUHDO_getSecureGridLineInfo(aPanelNum, tPlaceNum) or 0;
				tPlaceCapacity = tLineMaxBars > 0 and tLineMaxBars < tBarsPerPlace and tLineMaxBars or tBarsPerPlace;
			end

			tNumInPlace = tNumInPlace + 1;

			tinsert(tSlots, 0);
			tinsert(tSlots, tPlaceNum);
			tinsert(tSlots, tLineMaxBars > 0 and tLineMaxBars - tNumInPlace + 1 or tNumInPlace);
		end

		return;

	end



	--
	function VUHDO_getSecureSpareSlotCount(aPanelNum)

		return #sPanelSpareSlots[aPanelNum] / 3;

	end



	--
	local tSlots;
	function VUHDO_getSecureSpareSlot(aPanelNum, anIndex)

		tSlots = sPanelSpareSlots[aPanelNum];

		return tSlots[anIndex * 3 - 1], tSlots[anIndex * 3];

	end



	--
	function VUHDO_setSecureSpareButtonStartIndex(aPanelNum, aStartIndex)

		sSpareStartIndices[aPanelNum] = aStartIndex;

		return;

	end
end



do
	--
	local function VUHDO_deactivateSecureRoster(aReason)

		if sIsActive then
			SecureHandlerExecute(sManagerFrame, "sIsActive = false;");
		end

		sIsActive = false;
		sInactiveReason = aReason;

		return;

	end



	--
	local function VUHDO_isSecureRosterNameUsable(aName)

		if not aName then
			return false;
		end

		if sSecretsEnabled and issecretvalue(aName) then
			return false;
		end

		return aName ~= UNKNOWNOBJECT;

	end



	--
	local tPlayerRaidUnit;
	local tUnit;
	local tName;
	local tRealm;
	local tGroupNum;
	local function VUHDO_buildSecureRosterIds()

		twipe(sUnitIds);
		twipe(sIdUnits);
		twipe(sIdNames);
		twipe(sIdGroupNums);

		sNumIds = 0;
		sPlayerId = 0;

		if IsInRaid() then
			tPlayerRaidUnit = VUHDO_getPlayerRaidUnit();

			for tIndex = 1, GetNumGroupMembers() do
				tName, _, tGroupNum = GetRaidRosterInfo(tIndex);

				if not VUHDO_isSecureRosterNameUsable(tName) then
					return false;
				end

				if not tGroupNum or (sSecretsEnabled and issecretvalue(tGroupNum)) then
					tGroupNum = 0;
				end

				tUnit = format("raid%d", tIndex);

				sNumIds = sNumIds + 1;
				sIdUnits[sNumIds] = tUnit;
				sIdNames[sNumIds] = tName;
				sIdGroupNums[sNumIds] = tGroupNum;

				if tUnit == tPlayerRaidUnit then
					sPlayerId = sNumIds;
					sUnitIds["player"] = sNumIds;
				else
					sUnitIds[tUnit] = sNumIds;
				end
			end

			return true;
		end

		for tIndex = 0, 4 do
			tUnit = tIndex == 0 and "player" or format("party%d", tIndex);

			if UnitExists(tUnit) then
				tName, tRealm = UnitName(tUnit);

				if not VUHDO_isSecureRosterNameUsable(tName) or (sSecretsEnabled and issecretvalue(tRealm)) then
					return false;
				end

				if tRealm and tRealm ~= "" then
					tName = format("%s-%s", tName, tRealm);
				end

				sNumIds = sNumIds + 1;
				sIdUnits[sNumIds] = tUnit;
				sIdNames[sNumIds] = tName;
				sIdGroupNums[sNumIds] = 1;
				sUnitIds[tUnit] = sNumIds;

				if tIndex == 0 then
					sPlayerId = sNumIds;
				end
			end
		end

		return true;

	end



	--
	local tUnitPrefix;
	local tUnitNum;
	local function VUHDO_getSecureOwnerAndUnitType(aUnit)

		if aUnit == "player" then
			return "player", VUHDO_SECURE_UNIT_TYPE_PLAYER;
		elseif aUnit == "pet" then
			return "player", VUHDO_SECURE_UNIT_TYPE_PET;
		end

		tUnitPrefix, tUnitNum = strmatch(aUnit, "^(%a+)pet(%d+)$");

		if tUnitPrefix then
			return format("%s%s", tUnitPrefix, tUnitNum), VUHDO_SECURE_UNIT_TYPE_PET;
		end

		if strmatch(aUnit, "^raid%d+$") or strmatch(aUnit, "^party%d+$") then
			return aUnit, VUHDO_SECURE_UNIT_TYPE_PLAYER;
		end

		return nil, nil;

	end



	--
	local function VUHDO_isSecureVehicleUnit(aUnit)

		for _, tUnit in pairs(VUHDO_GROUPS[70] or sEmpty) do -- VUHDO_ID_VEHICLES
			if tUnit == aUnit then
				return true;
			end
		end

		return false;

	end



	--
	local tUnit;
	local tOwner;
	local tUnitType;
	local tId;
	local tButtonKey;
	local tGroupNum;
	local function VUHDO_collectSecureButtonMappings()

		for tCnt = 1, sNumIds do
			if sIdButtons[tCnt] then
				twipe(sIdButtons[tCnt]);
			else
				sIdButtons[tCnt] = { };
			end
		end

		twipe(sMacroUnits);
		twipe(sMacroNames);

		sSampleButton = nil;

		for tPanelNum = 1, 10 do -- VUHDO_MAX_PANELS
			for _, tButton in pairs(VUHDO_getPanelButtons(tPanelNum)) do
				tUnit = tButton["raidid"];
				tButtonKey = sButtonKeys[tButton];

				if tUnit and tButtonKey and tButton:GetAttribute("unit") == tUnit then
					tOwner, tUnitType = VUHDO_getSecureOwnerAndUnitType(tUnit);
					tId = tOwner and sUnitIds[tOwner];

					if tId and tId ~= sPlayerId then
						if tUnitType == VUHDO_SECURE_UNIT_TYPE_PET and VUHDO_isSecureVehicleUnit(tUnit) then
							tUnitType = VUHDO_SECURE_UNIT_TYPE_VEHICLE;
						end

						tGroupNum = tButton["rosterGroupNum"];

						if tUnitType ~= VUHDO_SECURE_UNIT_TYPE_PLAYER or not tGroupNum or tGroupNum ~= sIdGroupNums[tId] then
							tGroupNum = 0;
						end

						tinsert(sIdButtons[tId], tButtonKey);
						tinsert(sIdButtons[tId], tUnitType);
						tinsert(sIdButtons[tId], tGroupNum);

						sMacroUnits[tButtonKey] = tUnit;
						sMacroNames[tButtonKey] = tUnitType == VUHDO_SECURE_UNIT_TYPE_PLAYER and tButton:GetAttribute("vuhdo-macro-name");

						if tUnitType == VUHDO_SECURE_UNIT_TYPE_PLAYER and not sSampleButton then
							sSampleButton = tButton;
						end
					end
				end
			end
		end

		return;

	end



	--
	local tButtons;
	local tButton;
	local tSlots;
	local tGroupNum;
	local tButtonKey;
	local function VUHDO_collectSecureSpareButtonKeys()

		twipe(sFallbackSpareKeys);

		for tCnt = 1, 8 do
			if sGroupSpareKeys[tCnt] then
				twipe(sGroupSpareKeys[tCnt]);
			else
				sGroupSpareKeys[tCnt] = { };
			end
		end

		for tPanelNum, tStartIndex in pairs(sSpareStartIndices) do
			tSlots = sPanelSpareSlots[tPanelNum];
			tButtons = VUHDO_getPanelButtons(tPanelNum);

			for tIndex = 1, #tSlots / 3 do
				tButton = tButtons[tStartIndex + tIndex - 1];
				tButtonKey = tButton and sButtonKeys[tButton];

				if tButtonKey and not tButton["raidid"] and tButton["isSpareSetUp"] then
					tGroupNum = tSlots[tIndex * 3 - 2];

					if tGroupNum == 0 then
						tinsert(sFallbackSpareKeys, tButtonKey);
					else
						tinsert(sGroupSpareKeys[tGroupNum], tPanelNum * 100 + tSlots[tIndex * 3 - 1]);
						tinsert(sGroupSpareKeys[tGroupNum], tButtonKey);
					end

					sMacroUnits[tButtonKey] = VUHDO_SECURE_SPARE_UNIT;
					sMacroNames[tButtonKey] = tButton:GetAttribute("vuhdo-macro-name");
				end
			end
		end

		return;

	end



	--
	local tAttrName;
	local tKeyboard;
	local function VUHDO_collectSecureMacroAttributeNames(aButton, anAttrNames)

		twipe(anAttrNames);

		if not aButton then
			return;
		end

		tKeyboard = _G["VUHDO_SPELLS_KEYBOARD"];

		for _, tWithMinus in pairs(VUHDO_MODIFIER_KEYS) do
			for tCnt = 1, 16 do -- VUHDO_NUM_MOUSE_BUTTONS
				tAttrName = format("%smacrotext%d", tWithMinus, tCnt);

				if type(aButton:GetAttribute(tAttrName)) == "string" then
					tinsert(anAttrNames, format("%q", tAttrName));
				end
			end
		end

		for _, tSpellDescr in pairs(tKeyboard["WHEEL"]) do
			tAttrName = format("macrotext%s", tSpellDescr[2]);

			if type(aButton:GetAttribute(tAttrName)) == "string" then
				tinsert(anAttrNames, format("%q", tAttrName));
			end
		end

		for tIndex, _ in pairs(tKeyboard["INTERNAL"]) do
			tAttrName = format("macrotext-ik%s", tIndex);

			if type(aButton:GetAttribute(tAttrName)) == "string" then
				tinsert(anAttrNames, format("%q", tAttrName));
			end
		end

		return;

	end



	--
	local tNameList;
	local function VUHDO_pushSecureShadowHeaderNameLists()

		for tHeaderNum = 1, VUHDO_SECURE_NUM_ID_HEADERS do
			twipe(sNameListParts);

			for tId = 1, sNumIds do
				if floor(tId / 2 ^ (tHeaderNum - 1)) % 2 == 1 then
					tinsert(sNameListParts, sIdNames[tId]);
				end
			end

			tNameList = tconcat(sNameListParts, ",");

			if sHeaderNameLists[tHeaderNum] ~= tNameList then
				sHeaderNameLists[tHeaderNum] = tNameList;

				sShadowHeaders[tHeaderNum]:SetAttribute("nameList", tNameList);
			end
		end

		return;

	end



	--
	local tName;
	function VUHDO_pushSecureRosterMappings()

		if not sIsInitialized or InCombatLockdown() then
			return;
		end

		if not VUHDO_isCombatRosterEnabled() then
			VUHDO_deactivateSecureRoster("disabled");

			return;
		end

		if not IsInGroup() then
			VUHDO_deactivateSecureRoster("not in a group");

			return;
		end

		if not VUHDO_buildSecureRosterIds() then
			VUHDO_deactivateSecureRoster("a group member's name is unavailable or secret");

			return;
		end

		VUHDO_registerAllSecureHealButtons();
		VUHDO_collectSecureButtonMappings();
		VUHDO_collectSecureSpareButtonKeys();
		VUHDO_collectSecureMacroAttributeNames(sSampleButton, sMacroAttrNames);
		VUHDO_collectSecureMacroAttributeNames(sSampleButton and VUHDO_getTargetButton(sSampleButton), sTargetMacroAttrNames);
		VUHDO_pushSecureShadowHeaderNameLists();

		twipe(sPushLines);

		tinsert(sPushLines, format("sIsActive = true; sNumIds = %d; sPlayerId = %d; sIsCliqueCompat = %s;", sNumIds, sPlayerId, VUHDO_CONFIG["IS_CLIQUE_COMPAT_MODE"] and "true" or "false"));
		tinsert(sPushLines, "sIdButtons = newtable(); sIdUnits = newtable(); sIdNames = newtable(); sIdGroupNums = newtable();");
		tinsert(sPushLines, "sNewMemberSpareKeys = newtable(); sNewMemberGroupNums = newtable(); sUsedSpareKeys = newtable(); sIdSpareKeys = newtable(); sGroupSpareKeys = newtable();");
		tinsert(sPushLines, format("sFallbackSpareKeys = newtable(%s);", tconcat(sFallbackSpareKeys, ",")));

		for tGroupNum = 1, 8 do
			if #sGroupSpareKeys[tGroupNum] > 0 then
				tinsert(sPushLines, format("sGroupSpareKeys[%d] = newtable(%s);", tGroupNum, tconcat(sGroupSpareKeys[tGroupNum], ",")));
			end
		end
		tinsert(sPushLines, format("sMacroAttrNames = newtable(%s);", tconcat(sMacroAttrNames, ",")));
		tinsert(sPushLines, format("sTargetMacroAttrNames = newtable(%s);", tconcat(sTargetMacroAttrNames, ",")));
		tinsert(sPushLines, "sMacroUnits = newtable(); sMacroNames = newtable();");

		for tButtonKey, tUnit in pairs(sMacroUnits) do
			tinsert(sPushLines, format("sMacroUnits[%d] = %q;", tButtonKey, tUnit));

			tName = sMacroNames[tButtonKey];

			if tName == false or tName == "" then
				tinsert(sPushLines, format("sMacroNames[%d] = false;", tButtonKey));
			elseif tName then
				tinsert(sPushLines, format("sMacroNames[%d] = %q;", tButtonKey, tName));
			end
		end

		for tId = 1, sNumIds do
			if tId ~= sPlayerId then
				tName = VUHDO_getMacroTemplateName(sIdUnits[tId]);

				if not tName or tName == "" then
					tName = sIdNames[tId];
				end

				tinsert(sPushLines, format("sIdUnits[%d] = %q; sIdNames[%d] = %q; sIdGroupNums[%d] = %d;", tId, sIdUnits[tId], tId, tName, tId, sIdGroupNums[tId]));

				if #sIdButtons[tId] > 0 then
					tinsert(sPushLines, format("sIdButtons[%d] = newtable(%s);", tId, tconcat(sIdButtons[tId], ",")));
				end
			end
		end

		SecureHandlerExecute(sManagerFrame, tconcat(sPushLines, "\n"));

		sIsActive = true;
		sInactiveReason = nil;

		return;

	end
end



do
	--
	function VUHDO_setCombatRosterEnabled(anIsEnabled)

		if not VUHDO_CONFIG["COMBAT_ROSTER"] then
			VUHDO_CONFIG["COMBAT_ROSTER"] = { ["fallbackPanel"] = 1, ["spareButtons"] = 5 };
		end

		VUHDO_CONFIG["COMBAT_ROSTER"]["enabled"] = anIsEnabled and true or false;

		if InCombatLockdown() then
			VUHDO_Msg(format("Combat roster tracking will be %s after combat.", anIsEnabled and "enabled" or "disabled"));

			return;
		end

		if anIsEnabled then
			VUHDO_initSecureShadowHeader();
		else
			VUHDO_pushSecureRosterMappings();
		end

		VUHDO_refreshUI();

		VUHDO_Msg(format("Combat roster tracking %s.", anIsEnabled and "enabled" or "disabled"));

		return;

	end



	--
	function VUHDO_dumpSecureShadowHeaderState()

		VUHDO_Msg(format("Combat roster: enabled=%s ready=%s active=%s ids=%d spares=%d%s",
			tostring(VUHDO_isCombatRosterEnabled()), tostring(sIsInitialized), tostring(sIsActive), sNumIds, #sFallbackSpareKeys,
			sInactiveReason and format(" (%s)", sInactiveReason) or ""));

		if sIsInitialized and not InCombatLockdown() then
			SecureHandlerExecute(sManagerFrame, VUHDO_SECURE_DUMP_SNIPPET);
		end

		return;

	end



	--
	function VUHDO_slashCmdSecureShadowHeader(anArgument)

		if anArgument == "on" then
			VUHDO_setCombatRosterEnabled(true);
		elseif anArgument == "off" then
			VUHDO_setCombatRosterEnabled(false);
		else
			VUHDO_dumpSecureShadowHeaderState();
		end

		return;

	end
end