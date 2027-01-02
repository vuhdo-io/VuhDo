local _;

local tonumber = tonumber;
local tostring = tostring;
local hooksecurefunc = hooksecurefunc;

local VUHDO_PANEL_ANCHOR_FACTORS = {
	["TOPLEFT"] = { 0, 1 },
	["TOP"] = { 0.5, 1 },
	["TOPRIGHT"] = { 1, 1 },
	["LEFT"] = { 0, 0.5 },
	["RIGHT"] = { 1, 0.5 },
	["BOTTOMLEFT"] = { 0, 0 },
	["BOTTOM"] = { 0.5, 0 },
	["BOTTOMRIGHT"] = { 1, 0 },
};

local sPositionPanel;
local sOffsetXEditBox;
local sOffsetYEditBox;



do
	--
	local tPanel;
	local tGrowth;
	local tFactors;
	local tAnchorX;
	local tAnchorY;
	local function VUHDO_panelBasicGetPositionOffsets(aPanelNum)

		if not aPanelNum then
			return;
		end

		tPanel = VUHDO_getActionPanel(aPanelNum);

		if not tPanel then
			return;
		end

		tGrowth = VUHDO_PANEL_SETUP[aPanelNum]["POSITION"]["growth"];
		tFactors = VUHDO_PANEL_ANCHOR_FACTORS[tGrowth];

		tAnchorX, tAnchorY = VUHDO_getAnchorCoords(tPanel, tGrowth, 1 / tPanel:GetScale());

		if not tAnchorX then
			return;
		end

		return tAnchorX - UIParent:GetWidth() * tFactors[1], tAnchorY - UIParent:GetHeight() * tFactors[2];

	end



	--
	local tPanel;
	local tGrowth;
	local tScale;
	local function VUHDO_panelBasicSetPositionOffsets(aPanelNum, anOffsetX, anOffsetY)

		tPanel = VUHDO_getActionPanel(aPanelNum);
		tGrowth = VUHDO_PANEL_SETUP[aPanelNum]["POSITION"]["growth"];
		tScale = tPanel:GetScale();

		VUHDO_PixelUtil.ClearAllPoints(tPanel);
		VUHDO_PixelUtil.SetPoint(tPanel, tGrowth, "UIParent", tGrowth, anOffsetX / tScale, anOffsetY / tScale);

		VUHDO_savePanelCoords(tPanel);
		VUHDO_saveCurrentProfilePanelPosition(aPanelNum);

		return;

	end



	--
	local tOffsetX;
	local tOffsetY;
	local function VUHDO_panelBasicUpdatePositionEditBoxes()

		tOffsetX, tOffsetY = VUHDO_panelBasicGetPositionOffsets(DESIGN_MISC_PANEL_NUM);

		sOffsetXEditBox:SetText(tOffsetX and tostring(VUHDO_round(tOffsetX, 1)) or "");
		sOffsetYEditBox:SetText(tOffsetY and tostring(VUHDO_round(tOffsetY, 1)) or "");

		return;

	end



	--
	local function VUHDO_panelBasicOnPanelPositionChanged(aPanel)

		if not sPositionPanel or not sPositionPanel:IsVisible() then
			return;
		end

		if VUHDO_getPanelNum(aPanel) ~= DESIGN_MISC_PANEL_NUM then
			return;
		end

		if sOffsetXEditBox:HasFocus() or sOffsetYEditBox:HasFocus() then
			return;
		end

		VUHDO_panelBasicUpdatePositionEditBoxes();

		return;

	end



	--
	function VUHDO_panelBasicPositionPanelOnLoad(aPositionPanel)

		sPositionPanel = aPositionPanel;
		sOffsetXEditBox = _G[aPositionPanel:GetName() .. "OffsetXEditBox"];
		sOffsetYEditBox = _G[aPositionPanel:GetName() .. "OffsetYEditBox"];

		hooksecurefunc("VUHDO_stopMoving", VUHDO_panelBasicOnPanelPositionChanged);
		hooksecurefunc("VUHDO_initPanel", VUHDO_panelBasicOnPanelPositionChanged);

		return;

	end



	--
	function VUHDO_panelBasicPositionPanelOnShow()

		VUHDO_panelBasicUpdatePositionEditBoxes();

		return;

	end



	--
	function VUHDO_panelBasicPositionEditBoxOnEscapePressed(anEditBox)

		VUHDO_panelBasicUpdatePositionEditBoxes();
		anEditBox:ClearFocus();

		return;

	end



	--
	local tNewOffset;
	local tOffsetX;
	local tOffsetY;
	function VUHDO_panelBasicPositionEditBoxOnEditFocusLost(anEditBox, anIsVertical)

		tNewOffset = tonumber(anEditBox:GetText());
		tOffsetX, tOffsetY = VUHDO_panelBasicGetPositionOffsets(DESIGN_MISC_PANEL_NUM);

		if tNewOffset and tOffsetX and VUHDO_mayMoveHealPanels()
			and VUHDO_round(tNewOffset, 1) ~= VUHDO_round(anIsVertical and tOffsetY or tOffsetX, 1) then

			VUHDO_panelBasicSetPositionOffsets(DESIGN_MISC_PANEL_NUM, anIsVertical and tOffsetX or tNewOffset, anIsVertical and tNewOffset or tOffsetY);
		end

		VUHDO_panelBasicUpdatePositionEditBoxes();

		return;

	end



	--
	local tOffsetX;
	local tOffsetY;
	local tPixelSize;
	function VUHDO_panelBasicPositionMoveButtonOnClick(anIsVertical, aDelta)

		tOffsetX, tOffsetY = VUHDO_panelBasicGetPositionOffsets(DESIGN_MISC_PANEL_NUM);

		if tOffsetX and VUHDO_mayMoveHealPanels() then
			tPixelSize = VUHDO_getPixelToUIUnitFactor() / VUHDO_getPixelScale();

			VUHDO_panelBasicSetPositionOffsets(DESIGN_MISC_PANEL_NUM, tOffsetX + (anIsVertical and 0 or aDelta * tPixelSize), tOffsetY + (anIsVertical and aDelta * tPixelSize or 0));
		end

		VUHDO_panelBasicUpdatePositionEditBoxes();

		return;

	end
end
