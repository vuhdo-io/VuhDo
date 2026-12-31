-- Harbinger layout of the Benef. (buffs) sub-tabs.
--
-- The player's order: General first in the list, and Benef. opens on it.
-- Every box goes across the window with its options side by side:
--
--   General:  the check boxes in rows of three, the refresh rate under them;
--             Formato with its two sliders side by side.
--   Config:   VuhDo's card of each class buff becomes a row across the window,
--             in VuhDo's order (the order used in the game): enable, icon,
--             name and "missing" colour, target, Up / Down in green. When the
--             rows do not fit, they are scaled down together, as VuhDo does.
--   Colores:  Estados, Panel and Color de barra one under the other.
--   Reaplicar beneficios: the two sliders one under the other with "... or
--             ..." between them; the mouse wheel box beside.
--
-- As everywhere else, VuhDo's frames are only moved and resized; each one
-- gets its original place back when another skin is chosen.

local _, ns = ...;
local L = ns.L;

if not L or not VuhDoNewOptionsBuffs then
	return;
end

local move, anchorLabel, placeField = L.move, L.anchorLabel, L.placeField;
local columnWidth, cellX, cellW = L.columnWidth, L.cellX, L.cellW;

-- Geometry in the units of the General sub-tabs: 648 x 455, boxes 12 from the edges.
local LEFT_X, TOP, BOX_W, BOX_GAP, MAX_BOTTOM = 12, 12, 624, 12, 443;
local CHECK_W, CHECK_H = 32, 32;
local FIRST_ROW, BOTTOM_PAD, SEPARATOR = 32, 6, 4;
local ROW_H = { ["check"] = 34, ["slider"] = 46, ["swatch"] = 34, ["label"] = 18 };
local SWATCH_H, SLIDER_H = 26, 32;

local BUFFS = "VuhDoNewOptionsBuffs";
local GENERAL_SUB = BUFFS .. "RadioPanelOptionsGeneralRadioButton";

local function F(aName)
	return _G[aName];
end



-- Boxes of rows ------------------------------------------------------------------
-- A row is a list of cells { frame name, kind, column [, span] }; "-" is a thin
-- line between groups of options. Columns divide the box width evenly.

local function placeCell(aBox, aY, aCell, aColumnW)
	local tFrame = F(aCell[1]);

	if not tFrame then
		return;
	end

	local tX = cellX(aColumnW, aCell[3]);
	local tWidth = cellW(aColumnW, aCell[4]);
	local tKind = aCell[2];

	if tKind == "check" then
		move(tFrame, aBox, tX, -aY, tWidth, CHECK_H);
		L.joinLabel(tFrame);
		L.placeCheckText(tFrame, tWidth - CHECK_W - 4);
	elseif tKind == "slider" then
		-- Name and value go above the bar, in the room the row leaves.
		move(tFrame, aBox, tX + 4, -(aY + ROW_H["slider"] - SLIDER_H), tWidth - 4, SLIDER_H);
		L.decorateSlider(tFrame);
	elseif tKind == "swatch" then
		move(tFrame, aBox, tX + 4, -(aY + (ROW_H["swatch"] - SWATCH_H) / 2), tWidth - 4, SWATCH_H);
	elseif tKind == "label" then
		move(tFrame, aBox, tX, -aY, tWidth, ROW_H["label"]);
		anchorLabel(tFrame, tWidth);

		local tText = _G[tFrame:GetName() .. "Label"];

		if tText then
			tText:SetJustifyH("CENTER");
		end
	end
end

-- Lays out a box at (anX, aTop) and returns its bottom.
local function gridBox(aBoxName, aTitleName, anX, aTop, aWidth, aColumns, aRows)
	local tBox = F(aBoxName);

	if not tBox then
		return aTop;
	end

	local tColumnW = columnWidth(aWidth, aColumns);
	local tY, tSeparators, tLastH = FIRST_ROW, { }, 0;

	for _, tRow in ipairs(aRows) do
		if tRow == "-" then
			tSeparators[#tSeparators + 1] = tY + SEPARATOR - 6;
			tY = tY + SEPARATOR;
		else
			local tHeight = 0;

			for _, tCell in ipairs(tRow) do
				tHeight = math.max(tHeight, ROW_H[tCell[2]] or ROW_H["check"]);
				placeCell(tBox, tY, tCell, tColumnW);
			end

			tY = tY + tHeight;
			tLastH = tHeight;
		end
	end

	local tHeight = tY + BOTTOM_PAD + (tLastH == ROW_H["check"] and -2 or 0);
	move(tBox, tBox:GetParent(), anX, -aTop, aWidth, tHeight);
	L.decorateBox(tBox, aTitleName, tSeparators);

	return aTop + tHeight;
end



-- General, Colores, Reaplicar beneficios -----------------------------------------

local function layoutAppearance()
	local P = BUFFS .. "AppearanceGeneralPanel";
	local tBottom = gridBox(P, P .. "GeneralLabelLabel", LEFT_X, TOP, BOX_W, 3, {
		{ { P .. "ShowCheckButton", "check", 1 }, { P .. "CompactCheckButton", "check", 2 }, { P .. "BuffNamesCheckButton", "check", 3 } },
		{ { P .. "HideChargesCheckButton", "check", 1 }, { P .. "HideOutOfCombatCheckButton", "check", 2 } },
		"-",
		{ { P .. "RefreshSlider", "slider", 1, 3 } },
	});

	local FP = BUFFS .. "AppearanceFormatPanel";
	gridBox(FP, FP .. "TitleLabelLabel", LEFT_X, tBottom + BOX_GAP, BOX_W, 2, {
		{ { FP .. "ScaleSlider", "slider", 1 }, { FP .. "BuffsPerColumnSlider", "slider", 2 } },
	});
end

local function layoutColors()
	local C = BUFFS .. "Colors";
	local tBottom = gridBox(C .. "StatesPanel", C .. "StatesPanelStatesLabelLabel", LEFT_X, TOP, BOX_W, 4, {
		{ { C .. "StatesPanelOkayTexture", "swatch", 1 }, { C .. "StatesPanelLowTexture", "swatch", 2 },
		  { C .. "StatesPanelMissingTexture", "swatch", 3 }, { C .. "StatesPanelCooldownTexture", "swatch", 4 } },
	});

	tBottom = gridBox(C .. "PanelPanel", C .. "PanelPanelPanelLabelLabel", LEFT_X, tBottom + BOX_GAP, BOX_W, 4, {
		{ { C .. "PanelPanelBackgroundTexture", "swatch", 1 }, { C .. "PanelPanelBorderTexture", "swatch", 2 },
		  { C .. "PanelPanelSwatchBorderTexture", "swatch", 3 } },
	});

	gridBox(C .. "BarsPanel", C .. "BarsPanelPanelLabelLabel", LEFT_X, tBottom + BOX_GAP, BOX_W, 4, {
		{ { C .. "BarsPanelInFightCheckButton", "check", 1 }, { C .. "BarsPanelTextCheckButton", "check", 2 },
		  { C .. "BarsPanelBarCheckButton", "check", 3 } },
	});
end

local function layoutRebuff()
	local R = BUFFS .. "Rebuff";
	local tHalf = math.floor((BOX_W - BOX_GAP) / 2);

	gridBox(R .. "TimersPanel", R .. "TimersPanelTimersLabelLabel", LEFT_X, TOP, tHalf, 1, {
		{ { R .. "TimersPanelPercentSlider", "slider", 1 } },
		{ { R .. "TimersPanelOrLabel", "label", 1 } },
		{ { R .. "TimersPanelMinutesSlider", "slider", 1 } },
		"-",
		{ { R .. "TimersPanelFlashCdCheckButton", "check", 1 } },
	});

	gridBox(R .. "WheelPanel", R .. "WheelPanelTitleLabelLabel", LEFT_X + tHalf + BOX_GAP, TOP, BOX_W - tHalf - BOX_GAP, 1, {
		{ { R .. "WheelPanelWheelBuffCheckButton", "check", 1 } },
	});
end



-- Config: one row per class buff ------------------------------------------------

local CARD_H, CARD_GAP = 52, 6;
local CARD_NAME_X, CARD_NAME_W = 76, 150;
local CARD_TARGET_X, CARD_FIELD_GAP = 214, 10;
local CARD_ARROW_W, CARD_ARROW_H = 84, 20;
local CARD_PREFIX = "VuhDoBuffSetupPanel";
local sVuhDoScale;

local function shownCards()
	local tCards = { };

	for _, tChild in ipairs({ VuhDoNewOptionsBuffsGeneric:GetChildren() }) do
		local tName = tChild:GetName();

		if tName and tName:find("^" .. CARD_PREFIX) and tChild:IsShown() then
			tCards[#tCards + 1] = tChild;
		end
	end

	-- VuhDo's order of the buffs, the one the game uses.
	local tOrder = VUHDO_BUFF_ORDER or { };

	table.sort(tCards, function(aCard, anotherCard)
		local tA = tOrder[aCard:GetName():sub(#CARD_PREFIX + 1)] or 999;
		local tB = tOrder[anotherCard:GetName():sub(#CARD_PREFIX + 1)] or 999;

		if tA ~= tB then
			return tA < tB;
		end

		return aCard:GetName() < anotherCard:GetName();
	end);

	return tCards;
end

-- The target controls of a card (one of VuhDo's three kinds of panel), in
-- the room between "Missing" and the Up / Down buttons: the target drop-down
-- gets the larger share, so names like "Tanque Cuerpo a Cuerpo" fit.
local function layoutTarget(aCard, aWidth)
	local tComboW = math.floor(aWidth * 0.56);
	local tEditW = aWidth - tComboW - CARD_FIELD_GAP;
	local tName = aCard:GetName() .. "GenericPanel";
	local tPanel = _G[tName];

	if not tPanel then
		return;
	end

	move(tPanel, aCard, CARD_TARGET_X, 0, aWidth, CARD_H);

	local tModeLabel, tCombo = _G[tName .. "TargetModeLabel"], _G[tName .. "TargetModeComboBox"];

	if tCombo then
		-- Name of the field above it: "Objetivo de" / "En jugador:".
		move(tModeLabel, tPanel, 0, -6, tComboW, 14);
		anchorLabel(tModeLabel, tComboW);
		move(tCombo, tPanel, 0, -22, tComboW, 24);

		local tPlayerLabel = _G[tName .. "PlayerNameLabel"];
		move(tPlayerLabel, tPanel, tComboW + CARD_FIELD_GAP, -6, tEditW, 14);
		anchorLabel(tPlayerLabel, tEditW);
		placeField(_G[tName .. "PlayerNameEditBox"], tPanel, tComboW + CARD_FIELD_GAP, -24, tEditW);
		return;
	end

	-- A single drop-down (dedicated buff or filter), centred in the row.
	for _, tSuffix in ipairs({ "DedicatedComboBox", "ComboBox" }) do
		move(_G[tName .. tSuffix], tPanel, 0, -(CARD_H - 24) / 2, aWidth, 24);
	end
end

local function layoutCard(aCard, anX, anY, aWidth)
	local tName = aCard:GetName();
	move(aCard, VuhDoNewOptionsBuffsGeneric, anX, -anY, aWidth, CARD_H);

	move(_G[tName .. "EnableCheckButton"], aCard, 2, -(CARD_H - CHECK_H) / 2, CHECK_W, CHECK_H);
	move(_G[tName .. "BuffTexture"], aCard, 36, -(CARD_H - 32) / 2, 32, 32);

	local tLabel = _G[tName .. "BuffNameLabel"];
	move(tLabel, aCard, CARD_NAME_X, -6, CARD_NAME_W, 16);
	anchorLabel(tLabel, CARD_NAME_W);

	-- "Missing": its check box and colour under the name.
	move(_G[tName .. "MissingCheckButton"], aCard, CARD_NAME_X - 6, -24, 24, 24);
	move(_G[tName .. "MissingTexture"], aCard, CARD_NAME_X + 22, -25, CARD_TARGET_X - CARD_NAME_X - 22 - 14, 22);

	-- Up to the Up / Down buttons, with the same gap as on the left.
	layoutTarget(aCard, aWidth - CARD_TARGET_X - CARD_ARROW_W - 8 - 14);

	-- Up / Down on the right, one above the other, in green.
	local tUp, tDown = _G[tName .. "UpButton"], _G[tName .. "DownButton"];
	move(tUp, aCard, aWidth - CARD_ARROW_W - 8, -4, CARD_ARROW_W, CARD_ARROW_H);
	move(tDown, aCard, aWidth - CARD_ARROW_W - 8, -(CARD_H - 4 - CARD_ARROW_H), CARD_ARROW_W, CARD_ARROW_H);

	if ns.buttons then
		ns.buttons.style(tUp, "green");
		ns.buttons.style(tDown, "green");
	end
end

local function layoutConfig()
	local tGeneric = VuhDoNewOptionsBuffsGeneric;

	if not tGeneric or not L.isActive() or not L.isApplied() then
		return;
	end

	local tCards = shownCards();

	if #tCards == 0 then
		return;
	end

	-- VuhDo scales its cards to fit; the rows get their own scale, only below
	-- 1 when they do not fit the window.
	if not sVuhDoScale then
		sVuhDoScale = tGeneric:GetScale();
	end

	local tTotal = #tCards * (CARD_H + CARD_GAP) - CARD_GAP;
	local tScale = math.min(1, (MAX_BOTTOM - TOP) / tTotal);
	tGeneric:SetScale(tScale);

	-- In the scaled frame's own units, so the rows still span the window.
	local tY = TOP / tScale;

	for _, tCard in ipairs(tCards) do
		layoutCard(tCard, LEFT_X / tScale, tY, BOX_W / tScale);
		tY = tY + CARD_H + CARD_GAP;
	end
end



-- Everything ------------------------------------------------------------------

local function layoutBuffs()
	if not L.isActive() or not L.isApplied() then
		return;
	end

	layoutAppearance();
	layoutColors();
	layoutRebuff();
	layoutConfig();
end

table.insert(ns.layouts, layoutBuffs);

-- General before Config in the sidebar (VuhDo gives Config the top place);
-- only Harbinger's sidebar reads this.
if _G[GENERAL_SUB] then
	_G[GENERAL_SUB]["harbingerOrder"] = 0;
end

table.insert(ns.afterUnlayout, function()
	-- VuhDo places and scales its cards itself; let it do so again.
	if sVuhDoScale and VuhDoNewOptionsBuffsGeneric then
		VuhDoNewOptionsBuffsGeneric:SetScale(sVuhDoScale);
		sVuhDoScale = nil;

		if VuhDoNewOptionsBuffsGeneric:IsShown() and VUHDO_buildAllBuffSetupGenerericPanel then
			VUHDO_buildAllBuffSetupGenerericPanel();
		end
	end
end);

for _, tName in ipairs({ "VuhDoNewOptionsBuffsAppearance", "VuhDoNewOptionsBuffsColors", "VuhDoNewOptionsBuffsRebuff", "VuhDoNewOptionsBuffsGeneric" }) do
	if _G[tName] then
		_G[tName]:HookScript("OnShow", function()
			layoutBuffs();
			C_Timer.After(0, layoutBuffs);
		end);
	end
end

-- VuhDo builds the cards again on every show and after Up / Down.
if VUHDO_buildAllBuffSetupGenerericPanel then
	hooksecurefunc("VUHDO_buildAllBuffSetupGenerericPanel", function()
		if L.isActive() and L.isApplied() then
			sVuhDoScale = VuhDoNewOptionsBuffsGeneric:GetScale();
			layoutConfig();
		end
	end);
end

-- Benef. opens on General (VuhDo opens it on Config).
if VUHDO_newOptionsTabbedClickedClicked then
	hooksecurefunc("VUHDO_newOptionsTabbedClickedClicked", function(aButton)
		local tGeneral = _G[GENERAL_SUB];

		if L.isActive() and aButton == VuhDoNewOptionsTabbedFrameTabsPanelBuffsRadioButton and tGeneral
				and not tGeneral:GetChecked() and VUHDO_lnfTabRadioButtonClicked then
			VUHDO_lnfTabRadioButtonClicked(tGeneral);
		end
	end);
end
