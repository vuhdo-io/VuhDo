local _;

local GetSpellName = C_Spell.GetSpellName;
local GetBuildInfo = GetBuildInfo;
local GetLocale = GetLocale;
local InCombatLockdown = InCombatLockdown;
local GetTime = GetTime;
local debugprofilestop = debugprofilestop;
local pairs = pairs;
local next = next;
local type = type;
local twipe = table.wipe;

local VUHDO_SPELL_NAME_SCAN_BUDGET_MS = 2;
local VUHDO_SPELL_NAME_SCAN_BATCH_SIZE = 500;
local VUHDO_SPELL_NAME_SCAN_MAX_SPELL_ID = 1600001;
local VUHDO_SPELL_NAME_SCAN_START_DELAY_SEC = 2;

local sCachedSpellNameToSpellIds = { };
local sScanSpellNameToSpellIds = { };
local sFinishedSpellNameToSpellIds = { };
local sNextScanSpellNames = { };
local sLastScannedSpellId = 0;
local sScanStartTime = 0;
local sIsScanActive = false;

local VUHDO_onSpellNameScanFinished;



do
	--
	local tScanCache;
	local tBuild;
	local tLocale;
	function VUHDO_spellNameScanInitLocalOverrides()

		VUHDO_onSpellNameScanFinished = _G["VUHDO_onSpellNameScanFinished"];

		_, tBuild = GetBuildInfo();
		tLocale = GetLocale();

		tScanCache = _G["VUHDO_SPELL_NAME_SCAN_CACHE"];

		if type(tScanCache) ~= "table" or type(tScanCache["spellNameToSpellIds"]) ~= "table" or tScanCache["build"] ~= tBuild or tScanCache["locale"] ~= tLocale then
			tScanCache = {
				["build"] = tBuild,
				["locale"] = tLocale,
				["spellNameToSpellIds"] = { },
			};

			_G["VUHDO_SPELL_NAME_SCAN_CACHE"] = tScanCache;
		end

		sCachedSpellNameToSpellIds = tScanCache["spellNameToSpellIds"];

		return;

	end
end



do
	--
	local tSpellIds;
	function VUHDO_getOrRequestScannedSpellIds(aSpellName)

		tSpellIds = sCachedSpellNameToSpellIds[aSpellName];

		if tSpellIds then
			return tSpellIds;
		end

		if type(aSpellName) ~= "string" or aSpellName == "" or sScanSpellNameToSpellIds[aSpellName] or sNextScanSpellNames[aSpellName] then
			return nil;
		end

		if sIsScanActive and sLastScannedSpellId > 0 then
			sNextScanSpellNames[aSpellName] = true;
		else
			sScanSpellNameToSpellIds[aSpellName] = { };

			sIsScanActive = true;
			sScanStartTime = GetTime() + VUHDO_SPELL_NAME_SCAN_START_DELAY_SEC;
		end

		return nil;

	end
end



do
	--
	local tHasNewSpellIds;
	local function VUHDO_finishSpellNameScan()

		tHasNewSpellIds = false;

		twipe(sFinishedSpellNameToSpellIds);

		for tSpellName, tSpellIds in pairs(sScanSpellNameToSpellIds) do
			sCachedSpellNameToSpellIds[tSpellName] = tSpellIds;
			sFinishedSpellNameToSpellIds[tSpellName] = tSpellIds;

			if #tSpellIds > 0 then
				tHasNewSpellIds = true;
			end
		end

		twipe(sScanSpellNameToSpellIds);

		sLastScannedSpellId = 0;
		sIsScanActive = next(sNextScanSpellNames) ~= nil;

		for tSpellName, _ in pairs(sNextScanSpellNames) do
			sScanSpellNameToSpellIds[tSpellName] = { };
		end

		twipe(sNextScanSpellNames);

		if tHasNewSpellIds then
			VUHDO_onSpellNameScanFinished(sFinishedSpellNameToSpellIds);
		end

		return;

	end



	--
	local tEndTime;
	local tBatchLastSpellId;
	local tSpellName;
	local tSpellIds;
	function VUHDO_processSpellNameScan()

		if not sIsScanActive or InCombatLockdown() or GetTime() < sScanStartTime then
			return;
		end

		tEndTime = debugprofilestop() + VUHDO_SPELL_NAME_SCAN_BUDGET_MS;

		repeat
			tBatchLastSpellId = sLastScannedSpellId + VUHDO_SPELL_NAME_SCAN_BATCH_SIZE;

			if tBatchLastSpellId > VUHDO_SPELL_NAME_SCAN_MAX_SPELL_ID then
				tBatchLastSpellId = VUHDO_SPELL_NAME_SCAN_MAX_SPELL_ID;
			end

			for tSpellId = sLastScannedSpellId + 1, tBatchLastSpellId do
				tSpellName = GetSpellName(tSpellId);

				if tSpellName then
					tSpellIds = sScanSpellNameToSpellIds[tSpellName];

					if tSpellIds then
						tSpellIds[#tSpellIds + 1] = tSpellId;
					end
				end
			end

			sLastScannedSpellId = tBatchLastSpellId;
		until sLastScannedSpellId >= VUHDO_SPELL_NAME_SCAN_MAX_SPELL_ID or debugprofilestop() >= tEndTime;

		if sLastScannedSpellId >= VUHDO_SPELL_NAME_SCAN_MAX_SPELL_ID then
			VUHDO_finishSpellNameScan();
		end

		return;

	end
end
