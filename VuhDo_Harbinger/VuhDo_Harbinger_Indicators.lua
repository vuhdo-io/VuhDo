-- Harbinger layout of the Paneles sub-tabs Indicadores and Varios.
--
--   Indicadores: one box with VuhDo's twelve slots as cards in its two
--             columns of six (VuhDo's order, down the first column first).
--             Each card: the picture (Harbinger's own, in Images/: the part
--             the indicator shows in green), the name on one line, the
--             bouquet drop-down, Edit and More. VuhDo's "More..." window is a
--             Harbinger dialog outside the options window, on its right
--             (green border; the options window dimmed and taking no clicks),
--             its options one under the other in three groups: the look
--             (sliders, drop-downs and the texture sample), the check boxes,
--             the text (source, format, text options).
--   Varios:   Texto de sobrecuración and Icono de banda side by side, each
--             with VuhDo's bar and its points and the X / Y offsets beside it
--             (Y, vertical in VuhDo, as a horizontal stand-in); Nivel de marco
--             across the window under them.
--
-- VuhDo builds the indicator slots when the sub-tab is first shown and each
-- "More..." window the first time it is opened; both are laid out then.
-- As everywhere else, VuhDo's frames are only moved and resized; each one gets
-- its original place back when another skin is chosen.

local _, ns = ...;
local L = ns.L;
local K = ns.panelKit;

if not L or not K or not VuhDoNewOptionsPanelIndicators then
	return;
end

local P = ns.palette;
local move = L.move;

local IND, MISC = "VuhDoNewOptionsPanelIndicators", "VuhDoNewOptionsPanelMisc";
local SLOT, SLOTS = "VuhDoBouqetSlotItem", 12;  -- VuhDo's names (sic) and its number of slots

local LEFT_X, TOP, BOX_W, MAX_BOTTOM = K.LEFT_X, K.TOP, K.BOX_W, K.MAX_BOTTOM;
local CHECK_X, CHECK_H, FIRST_ROW, SEPARATOR, BOTTOM_PAD = K.CHECK_X, K.CHECK_H, K.FIRST_ROW, K.SEPARATOR, K.BOTTOM_PAD;
local FIELD_H, CAPTION_H, SWATCH_H = K.FIELD_H, K.CAPTION_H, K.SWATCH_H;
local SLIDER_ROW, SLIDER_H = K.SLIDER_ROW, K.SLIDER_H;
local columnWidth, cellX, cellW = L.columnWidth, L.cellX, L.cellW;

local function F(aName)
	return _G[aName];
end

-- A text of Harbinger's in the font and colour of a VuhDo box title.
local function titleText(anOwner, aKey, aParent, aText)
	local tName = "VuhDoHarbinger" .. aParent:GetName() .. aKey;
	local tTitle = L.decoration(anOwner, aKey, function()
		return aParent:CreateFontString(tName, "OVERLAY");
	end);

	L.titleFont(tTitle, F("VuhDoNewOptionsPanelPrivateAurasMainPanelTitleLabelLabel"));
	tTitle:SetText(aText or "");
	tTitle:Show();

	return tName;
end

-- VuhDoScrollComboBoxTemplate at any place: drawn 17 above its frame, its
-- fixed-width middle stretched to the width, its text on the left.
local function scrollComboAt(aCombo, aParent, anX, aY, aWidth)
	if not aCombo then
		return;
	end

	move(aCombo, aParent, anX, -(aY + K.SCROLL_COMBO_UP), aWidth, FIELD_H);

	local tMiddle = _G[aCombo:GetName() .. "Middle"];

	if tMiddle then
		L.save(tMiddle);
		tMiddle:SetWidth(aWidth - 50);
		L.moved(tMiddle);
	end

	L.comboText(aCombo);
end



-- Indicadores: the cards ---------------------------------------------------------

local CARD_H, CARD_GAP, CARD_PAD = 60, 4, 8;
local PIC_W, PIC_H = 58, 21;          -- VuhDo's 90 x 32 picture, smaller
local BUTTON_W, BUTTON_H = 62, 22;

local function cardBackground(aSlot)
	local tCard = L.decoration(aSlot, "card", function()
		local tFrame = CreateFrame("Frame", nil, aSlot, "BackdropTemplate");
		tFrame:SetAllPoints(aSlot);
		tFrame:SetBackdrop({ ["bgFile"] = L.WHITE, ["edgeFile"] = L.WHITE, ["edgeSize"] = 1 });
		tFrame:SetBackdropColor(unpack(P["CARBON_2"]));
		tFrame:SetBackdropBorderColor(unpack(P["LINE"]));
		tFrame:EnableMouse(false);
		return tFrame;
	end);

	tCard:SetFrameLevel(aSlot:GetFrameLevel());
	tCard:Show();
end

local function layoutCard(aSlot, aCardW)
	local S = aSlot:GetName();
	cardBackground(aSlot);

	move(F(S .. "Schema"), aSlot, CARD_PAD, -math.floor((CARD_H - PIC_H) / 2), PIC_W, PIC_H);

	local tTextX = CARD_PAD + PIC_W + 10;
	local tButtonX = aCardW - CARD_PAD - BUTTON_W;
	local tTextW = tButtonX - 8 - tTextX;

	-- The name on one line above the drop-down.
	local tLabel = F(S .. "SelectLabel");
	move(tLabel, aSlot, tTextX, -8, tTextW, CAPTION_H);
	L.anchorLabel(tLabel, tTextW);
	L.oneLine(F(S .. "SelectLabelLabel"));

	scrollComboAt(F(S .. "SelectComboBox"), aSlot, tTextX, CARD_H - 8 - FIELD_H, tTextW);

	-- Edit on top, More under it; Edit alone in the middle when there is no More.
	local tEdit, tMore = F(S .. "EditButton"), F(S .. "MoreButton");
	local tHasMore = tMore and tMore:IsShown();
	local tTop = math.floor((CARD_H - 2 * BUTTON_H - 4) / 2);
	move(tEdit, aSlot, tButtonX, -(tHasMore and tTop or math.floor((CARD_H - BUTTON_H) / 2)), BUTTON_W, BUTTON_H);

	if tHasMore then
		move(tMore, aSlot, tButtonX, -(tTop + BUTTON_H + 4), BUTTON_W, BUTTON_H);
	end

	L.centreText(tEdit);
	L.centreText(tMore);
end



-- Indicadores: the "More..." windows -------------------------------------------------
-- Outside the options window, on its right, its options one under the other
-- (like the sidebar's list); the whole options window is dimmed and takes no
-- clicks while it is open (ns.dialogs.showDim also gives the window, which
-- takes no mouse in VuhDo, the mouse and a layer above the shade).

local POP_W, POP_GAP = 260, 8;
local DIM = { ["whole"] = true };
local ROOM_MARGIN = 4;  -- from the screen's right edge

-- No room on the right of the options window: the window moves left just
-- enough while the "More..." window is open, and goes back when it closes
-- (its saved place is not changed; it cannot be dragged meanwhile, the shade
-- takes the clicks).
local sWindowPoints;

local function giveBackRoom()
	local tWindow = VuhDoNewOptionsTabbedFrame;

	if not sWindowPoints or not tWindow then
		return;
	end

	tWindow:ClearAllPoints();

	for _, tPoint in ipairs(sWindowPoints) do
		tWindow:SetPoint(unpack(tPoint));
	end

	sWindowPoints = nil;
end

local function makeRoom(aPanel)
	local tWindow = VuhDoNewOptionsTabbedFrame;
	giveBackRoom();

	if not tWindow or not tWindow:GetRight() or not UIParent:GetRight() then
		return;
	end

	local tScale = tWindow:GetEffectiveScale();
	local tScreenRight = UIParent:GetRight() * UIParent:GetEffectiveScale() / tScale;
	local tPopW = POP_W * aPanel:GetEffectiveScale() / tScale;
	local tOver = tWindow:GetRight() + POP_GAP + tPopW + ROOM_MARGIN - tScreenRight;

	if tOver <= 0 then
		return;
	end

	tOver = math.min(tOver, math.max(0, tWindow:GetLeft() or 0));
	sWindowPoints = { };

	for tCnt = 1, tWindow:GetNumPoints() do
		sWindowPoints[tCnt] = { tWindow:GetPoint(tCnt) };
	end

	tWindow:ClearAllPoints();

	for _, tPoint in ipairs(sWindowPoints) do
		local tAnchor, tRelative, tRelativePoint, tX, tY = unpack(tPoint);
		tWindow:SetPoint(tAnchor, tRelative, tRelativePoint, (tX or 0) - tOver, tY or 0);
	end
end

local MAX_OPTIONS = 10;  -- more than any slot has

-- VuhDo's controls of a "More..." window in its order, by the names VuhDo
-- gives them (VuhDoNewOptionsPanelIndicators.lua).
local function moreControls(aMoreName)
	local tControls = { };

	for tCnt = 1, MAX_OPTIONS do
		local tSlider = F("VuhDoIndicatorOptionsSlider" .. aMoreName .. tCnt);
		local tComboPanel = F("VuhDoIndicatorOptionsComboPanel" .. aMoreName .. tCnt);
		local tCheck = F("VuhDoIndicatorOptions" .. aMoreName .. tCnt .. "CheckButton");
		local tText = F("VuhDoIndicatorOptions" .. aMoreName .. tCnt .. "TextOptionsButton");
		local tAnchor = F("VuhDoIndicatorOptions" .. aMoreName .. tCnt .. "AnchorTexture");

		if tSlider then
			tControls[#tControls + 1] = { ["kind"] = "slider", ["frame"] = tSlider };
		elseif tComboPanel then
			local tCombo = F(tComboPanel:GetName() .. "Combo");
			local tModel = tCombo and tCombo:GetAttribute("model") or "";
			local tSample = F(tComboPanel:GetName() .. "Texture");
			tControls[#tControls + 1] = { ["kind"] = tModel:find("TEXT_PROVIDER", 1, true) and "textCombo" or "combo",
				["frame"] = tComboPanel, ["combo"] = tCombo, ["label"] = F(tComboPanel:GetName() .. "TitleLabel"),
				["sample"] = tSample and tSample:IsShown() and tSample or nil };
		elseif tCheck then
			tControls[#tControls + 1] = { ["kind"] = "check", ["frame"] = tCheck };
		elseif tText then
			tControls[#tControls + 1] = { ["kind"] = "text", ["frame"] = tText };
		elseif tAnchor then
			tControls[#tControls + 1] = { ["kind"] = "anchor", ["frame"] = tAnchor };
		end
	end

	return tControls;
end

local function ofKinds(aControls, aKinds)
	local tList = { };

	for _, tControl in ipairs(aControls) do
		if aKinds[tControl["kind"]] then
			tList[#tList + 1] = tControl;
		end
	end

	return tList;
end

local PICKER_H = 73;  -- VuhDo's bar with its eight points at 0.75, from the top points to the bottom ones

local function layoutMore(aSlot)
	local tPanel = aSlot and F(aSlot:GetName() .. "MorePanel");
	local tWindow = VuhDoNewOptionsTabbedFrame;

	if not tPanel or not tWindow then
		return;
	end

	local tMoreName = tPanel:GetName();
	local tControls = moreControls(tMoreName);

	if #tControls == 0 then
		return;
	end

	local tColumnW = columnWidth(POP_W, 1);
	local tLines = { };
	local tY = FIRST_ROW;
	local tEmpty = true;  -- nothing placed yet (no line before the first group)

	local function group()
		if not tEmpty then
			tLines[#tLines + 1] = tY + SEPARATOR / 2 - 2;
			tY = tY + SEPARATOR;
		end

		tEmpty = false;
	end

	-- A slider's name sits above its bar, as high as a check box would start.
	local function sliders(aList)
		for _, tControl in ipairs(aList) do
			K.slider(tPanel, tColumnW, 1, 1, tY - 10, tControl["frame"]);
			tY = tY + SLIDER_ROW;
		end
	end

	local function combo(aControl)
		K.caption(aControl["label"], tPanel, tColumnW, 1, 1, tY);
		scrollComboAt(aControl["combo"], tPanel, CHECK_X + 4, tY + CAPTION_H + 2, cellW(tColumnW, 1) - 4);
		tY = tY + CAPTION_H + 2 + FIELD_H + 6;

		-- The texture sample under it; VuhDo writes the option's name on it,
		-- already above the drop-down.
		if aControl["sample"] then
			K.field(tPanel, tColumnW, 1, 1, tY, aControl["sample"]);
			L.hide(F(aControl["sample"]:GetName() .. "TitleString"));
			tY = tY + FIELD_H + 6;
		end
	end

	local tChecks = ofKinds(tControls, { ["check"] = true });
	local tSliders = ofKinds(tControls, { ["slider"] = true });
	local tAnchors = ofKinds(tControls, { ["anchor"] = true });

	local function checks()
		if #tChecks == 0 then
			return;
		end

		group();

		for _, tControl in ipairs(tChecks) do
			K.check(tPanel, tColumnW, 1, tY, tControl["frame"]);
			tY = tY + CHECK_H - 2;
		end
	end

	local tCombos = ofKinds(tControls, { ["combo"] = true });

	if #tAnchors > 0 then
		-- Punto especial: its glow (a drop-down), VuhDo's bar with the eight points, the sliders.
		checks();

		if #tCombos > 0 then
			group();

			for _, tControl in ipairs(tCombos) do
				combo(tControl);
			end
		end

		group();
		K.picker(tAnchors[1]["frame"], tPanel, math.floor((POP_W - 80) / 2), tY + 8, 0.75);
		tY = tY + PICKER_H + 4;
		group();
		sliders(tSliders);
	else
		-- The look (sliders, drop-downs with their sample), the check boxes, the text.
		if #tSliders + #tCombos > 0 then
			group();
			sliders(tSliders);

			for _, tControl in ipairs(tCombos) do
				combo(tControl);
			end
		end

		checks();

		local tTexts = ofKinds(tControls, { ["textCombo"] = true });
		local tButtons = ofKinds(tControls, { ["text"] = true });

		if #tTexts + #tButtons > 0 then
			group();

			for _, tControl in ipairs(tTexts) do
				combo(tControl);
			end

			for _, tControl in ipairs(tButtons) do
				K.field(tPanel, tColumnW, 1, 1, tY, tControl["frame"]);
				tY = tY + FIELD_H + 6;
			end
		end
	end

	-- Done at the bottom right, as Okay in the other dialogs.
	local tDone = F(tMoreName .. "DoneButton");
	move(tDone, tPanel, -12, 12, 96, FIELD_H, "BOTTOMRIGHT", "BOTTOMRIGHT");
	L.centreText(tDone);

	if ns.buttons and tDone then
		ns.buttons.style(tDone, "primary");
	end

	local tHeight = tY + 6 + FIELD_H + 12;
	move(tPanel, tWindow, POP_GAP, 0, POP_W, tHeight, "TOPLEFT", "TOPRIGHT");

	local tLabel = F(aSlot:GetName() .. "SelectLabelLabel");
	local tTitle = titleText(tPanel, "dialogTitle", tPanel, tLabel and tLabel:GetText() and (tLabel:GetText():gsub("%s*\n%s*", " ")));
	L.decorateBox(tPanel, tTitle, tLines);

	if ns.dialogs then
		ns.dialogs.decorate(tPanel);

		if tPanel:IsShown() then
			makeRoom(tPanel);
			ns.dialogs.showDim(tPanel, DIM);
		end
	end

	-- The options window dimmed while it is open (hooked once per window).
	if not tPanel["harbingerHooked"] and ns.dialogs then
		tPanel["harbingerHooked"] = true;
		tPanel:HookScript("OnShow", function(self)
			if L.isActive() and L.isApplied() then
				makeRoom(self);
				ns.dialogs.showDim(self, DIM);
			end
		end);
		tPanel:HookScript("OnHide", function(self)
			ns.dialogs.hideDim(self);
			giveBackRoom();
		end);
	end
end



-- Indicadores ---------------------------------------------------------------------

local function layoutIndicators()
	local tSub = F(IND);
	local tSlots = F(IND .. "SlotsPanel");

	if not tSub or not tSlots or not F(SLOT .. "1") then
		return;
	end

	local tRows = math.ceil(SLOTS / 2);
	local tHeight = FIRST_ROW + tRows * (CARD_H + CARD_GAP) - CARD_GAP + BOTTOM_PAD;
	K.placeBox(tSlots, tSub, LEFT_X, TOP, BOX_W, math.min(tHeight, MAX_BOTTOM - TOP));
	L.decorateBox(tSlots, titleText(tSlots, "title", tSlots, VUHDO_I18N_INDICATORS));

	local tCardW = math.floor((BOX_W - 2 * 10 - 8) / 2);

	for tCnt = 1, SLOTS do
		local tSlot = F(SLOT .. tCnt);

		if tSlot then
			local tColumn, tRow = math.floor((tCnt - 1) / tRows), (tCnt - 1) % tRows;
			move(tSlot, tSlots, 10 + tColumn * (tCardW + 8), -(FIRST_ROW + tRow * (CARD_H + CARD_GAP)), tCardW, CARD_H);
			layoutCard(tSlot, tCardW);

			local tMore = F(tSlot:GetName() .. "MorePanel");

			if tMore and tMore:IsShown() then
				layoutMore(tSlot);
			end
		end
	end
end



-- Varios ------------------------------------------------------------------------------

local PICKER_SCALE = 0.75;
local PICKER_MIDDLE = 25;  -- VuhDo's bar with its points, scaled: its middle from its top

-- VuhDo's bar with its points on the left, X and Y one under the other beside it.
local function position(aBox, aColumnW, aY, aPrefix)
	local tBlockH = 2 * SLIDER_ROW;
	K.picker(F(aPrefix .. "Texture"), aBox, CHECK_X + 10, aY + tBlockH / 2 - PICKER_MIDDLE, PICKER_SCALE);

	local tX = F(aPrefix .. "XAdjustSlider");
	local tSideX, tSideW = cellX(aColumnW, 2) + 4, cellW(aColumnW, 1) - 4;
	move(tX, aBox, tSideX, -(aY + SLIDER_ROW - SLIDER_H), tSideW, SLIDER_H);
	L.decorateSlider(tX);
	K.standIn(F(aPrefix .. "YAdjustSlider"), tX, aBox, tSideX, aY + 2 * SLIDER_ROW - SLIDER_H, tSideW);

	return aY + tBlockH;
end

-- A VuhDo text drawn smaller (the swatch's name touched its top edge).
local SMALLER = 0.85;

local function layoutMisc()
	local tSub = F(MISC);

	if not tSub then
		return;
	end

	local tGap = 8;
	local tHalf = math.floor((BOX_W - tGap) / 2);
	local tColumnW = columnWidth(tHalf, 2);

	-- Texto de sobrecuración: its colour (across the box, so its name fits on
	-- one line) and size, the position, the text source and format one under
	-- the other (across the box, their values on one line).
	local O = MISC .. "OverhealTextPanel";
	local tY = FIRST_ROW;
	local tSwatch = F(O .. "TextColorTexture");
	K.swatch(F(O), tColumnW, 1, tY + (CHECK_H - SWATCH_H) / 2, tSwatch);
	K.field(F(O), tColumnW, 1, 2, tY + (CHECK_H - SWATCH_H) / 2, tSwatch, SWATCH_H);
	local tSwatchTitle = tSwatch and F(tSwatch:GetName() .. "TitleString");

	if tSwatchTitle then
		tSwatchTitle:SetWidth(cellW(tColumnW, 2) - 12);
		L.scaleText(tSwatchTitle, SMALLER);
	end

	tY = tY + CHECK_H - 4;
	K.slider(F(O), tColumnW, 1, 2, tY, F(O .. "ScaleSlider"));
	tY = tY + SLIDER_ROW;
	local tLines = { tY + SEPARATOR / 2 };
	tY = position(F(O), tColumnW, tY + SEPARATOR, O);
	tLines[2] = tY + SEPARATOR / 2;
	tY = tY + SEPARATOR;
	K.caption(F(O .. "TextIndicatorSourceLabel"), F(O), tColumnW, 1, 2, tY);
	K.combo(F(O), tColumnW, 1, 2, tY + CAPTION_H + 2, F(O .. "TextIndicatorSourceCombo"));
	tY = tY + CAPTION_H + 2 + FIELD_H + 6;
	K.caption(F(O .. "TextIndicatorFormatLabel"), F(O), tColumnW, 1, 2, tY);
	K.combo(F(O), tColumnW, 1, 2, tY + CAPTION_H + 2, F(O .. "TextIndicatorFormatCombo"));
	local tHeight = tY + CAPTION_H + 2 + FIELD_H + BOTTOM_PAD;

	-- Icono de banda: show and the icons, the scale, the position.
	local R = MISC .. "RaidIconPanel";
	tY = FIRST_ROW;
	K.check(F(R), tColumnW, 1, tY, F(R .. "EnableCheckButton"));
	K.combo(F(R), tColumnW, 2, 1, tY + (CHECK_H - FIELD_H) / 2, F(R .. "IconCombo"));
	tY = tY + CHECK_H - 4;
	K.slider(F(R), tColumnW, 1, 2, tY, F(R .. "ScaleSlider"));
	tY = tY + SLIDER_ROW;
	local tRaidLines = { tY + SEPARATOR / 2 };
	tY = position(F(R), tColumnW, tY + SEPARATOR, R);
	tHeight = math.max(tHeight, tY + BOTTOM_PAD);

	K.placeBox(F(O), tSub, LEFT_X, TOP, tHalf, tHeight, O .. "TitleLabelLabel", tLines);
	K.placeBox(F(R), tSub, LEFT_X + tHalf + tGap, TOP, BOX_W - tHalf - tGap, tHeight, R .. "TitleLabelLabel", tRaidLines);

	-- Nivel de marco across the window under them.
	local S = MISC .. "FrameStrataPanel";
	local tFullW = columnWidth(BOX_W, 4);
	K.combo(F(S), tFullW, 1, 1, FIRST_ROW, F(S .. "ModeComboBox"));
	K.placeBox(F(S), tSub, LEFT_X, TOP + tHeight + tGap, BOX_W, FIRST_ROW + FIELD_H + BOTTOM_PAD, S .. "TitleLabelLabel");
end



-- Everything ------------------------------------------------------------------

local function layoutIndicatorTabs()
	if not L.isActive() or not L.isApplied() then
		return;
	end

	layoutIndicators();
	layoutMisc();
end

ns.layoutIndicatorTabs = layoutIndicatorTabs;

table.insert(ns.afterUnlayout, function()
	giveBackRoom();

	for tCnt = 1, SLOTS do
		local tMore = F(SLOT .. tCnt .. "MorePanel");

		if tMore and ns.dialogs then
			ns.dialogs.hideDim(tMore);
		end
	end
end);

for _, tName in ipairs({ IND, MISC }) do
	if _G[tName] then
		_G[tName]:HookScript("OnShow", function()
			layoutIndicatorTabs();
			C_Timer.After(0, layoutIndicatorTabs);
		end);
	end
end

-- VuhDo builds the slots when the sub-tab is shown (some of them a frame
-- later), and a "More..." window the first time it is opened.
if VUHDO_newOptionsIndicatorsOnShow then
	hooksecurefunc("VUHDO_newOptionsIndicatorsOnShow", function()
		layoutIndicatorTabs();
		C_Timer.After(0, layoutIndicatorTabs);
	end);
end

if VUHDO_newOptionsIndicatorsShowMore then
	hooksecurefunc("VUHDO_newOptionsIndicatorsShowMore", function(aMoreButton)
		local tSlot = aMoreButton and aMoreButton:GetParent();

		if tSlot and L.isActive() and L.isApplied() then
			layoutMore(tSlot);
			C_Timer.After(0, function()
				if L.isActive() and L.isApplied() then
					layoutMore(tSlot);
				end
			end);
		end
	end);
end
