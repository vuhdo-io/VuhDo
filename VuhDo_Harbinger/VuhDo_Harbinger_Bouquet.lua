-- Harbinger layout of General > Conjunto (the bouquet editor).
--
-- Same approach as the other General sub-tabs, but worked out while the
-- window is open: VuhDo shows different controls for each kind of item and
-- creates the rows of the item list as they are needed, so the layout is
-- applied again every time VuhDo rebuilds the list or the item editor.
--
--   left column:  bouquet selection, then the editor of the selected item;
--   right column: the item list ("Detalles del Conjunto").
--
-- Export and Import open as Harbinger dialogs over the dimmed window. They,
-- the colour picker and the yes/no question get a green border so they stand
-- out from the window behind them.
--
-- As everywhere else, VuhDo's frames are only moved and resized; each one gets
-- its original place back when another skin is chosen.

local _, ns = ...;
local L = ns.L;

if not L or not VuhDoNewOptionsGeneralBouquet then
	return;
end

local P = ns.palette;
local PANEL = "VuhDoNewOptionsGeneralBouquet";
local move, anchorLabel, centreText = L.move, L.anchorLabel, L.centreText;

-- Geometry, in the units of VuhDo_Harbinger_PanelData.lua: the sub-tab is
-- 648 x 455 and its boxes start 12 from the edges.
local LEFT_X, RIGHT_X, TOP, BOX_GAP = 12, 330, 12, 12;
local MAX_BOTTOM = 443;
local BOX_W = 306;
local IN_X = 20;               -- left edge of the fields in a box
local CW = BOX_W - IN_X - 12;  -- field width, up to 12 from the box's right edge
local CHECK_X = 13;            -- a check box's frame starts here; its box is drawn near IN_X
local CHECK_TEXT_X = 32;       -- its name starts this far from its frame's left edge
local FIRST_TOP, PLAIN_TOP, BOTTOM_PAD = 40, 12, 12;
local CAPTION_H, CAPTION_GAP = 18, 1;
-- Room between rows; the smaller one when the left column would not fit.
local ROW_GAPS = { 10, 6 };
local GROUP_EXTRA = 10;        -- extra room at a group break, where a thin line is drawn
local LIST_GAP = 6;
local ITEM_H = 28;             -- a row of the item list
local LIST_MIN_ROWS = 4;
local BUTTON_H, BUTTON_GAP = 22, 4;
local EDIT_H, SWATCH_H, ARROW_SIZE = 26, 24, 22;

-- What is seen of each kind of control, as { top, bottom } from the top of
-- its frame: VuhDo's frames are often larger than what they draw.
local SEEN = {
	["caption"] = { 3, CAPTION_H - 3 },    -- one line of text, centred in its frame
	["scrollCombo"] = { -17, 7 },          -- drawn 17 above its frame (VuhDoScrollComboBoxTemplate)
	["combo"] = { 0, 24 },
	["edit"] = { EDIT_H / 2 - 10, EDIT_H / 2 + 10 },  -- a 20-high field centred in its frame
	["swatch"] = { 0, SWATCH_H },
	["check"] = { 8, 24 },                 -- a 16 box centred in a 32-high button
	["slider"] = { -8, 22 },               -- name and value above the bar
	["button"] = { 0, BUTTON_H },
	["arrow"] = { 0, ARROW_SIZE },
};



local function F(aSuffix)
	return _G[PANEL .. aSuffix];
end

-- Shown inside its box, whatever the window around it does.
local function shownIn(aFrame, aBox)
	while aFrame and aFrame ~= aBox do
		if not aFrame:IsShown() then
			return false;
		end

		aFrame = aFrame:GetParent();
	end

	return aFrame ~= nil;
end



-- Rows ------------------------------------------------------------------------
-- A cell is { region, kind, x [, width] [, height] }. The cells of a row are
-- centred on each other, and what is seen of the row starts at the stack's y.

local function newStack(aBox, aTop, aGap)
	return { ["box"] = aBox, ["y"] = aTop, ["gap"] = aGap, ["empty"] = true, ["separators"] = { } };
end

local function seenOf(aCell)
	return SEEN[aCell[2]] or { 0, aCell[5] or 0 };
end

local function addRow(aStack, aCells, aGap)
	if #aCells == 0 then
		return;
	end

	if not aStack["empty"] then
		aStack["y"] = aStack["y"] + (aGap or aStack["gap"]);
	end

	local tHeight = 0;

	for _, tCell in ipairs(aCells) do
		local tSeen = seenOf(tCell);
		tHeight = math.max(tHeight, tSeen[2] - tSeen[1]);
	end

	for _, tCell in ipairs(aCells) do
		local tSeen = seenOf(tCell);
		local tTop = aStack["y"] + (tHeight - (tSeen[2] - tSeen[1])) / 2 - tSeen[1];
		move(tCell[1], aStack["box"], tCell[3], -math.floor(tTop + 0.5), tCell[4], tCell[5]);
	end

	aStack["y"] = aStack["y"] + tHeight;
	aStack["empty"] = false;
end

-- The next row starts a new group: more room, with a thin line in its middle.
local function addGroupBreak(aStack)
	if aStack["empty"] then
		return;
	end

	local tGap = aStack["gap"] + GROUP_EXTRA;
	table.insert(aStack["separators"], math.floor(aStack["y"] + tGap / 2 + 0.5));
	aStack["y"] = aStack["y"] + tGap;
	aStack["empty"] = true;
end

-- A caption (VuhDo label frame) over its field.
local function addCaptioned(aStack, aCaptionFrame, aFieldCell)
	if aCaptionFrame then
		addRow(aStack, { { aCaptionFrame, "caption", IN_X, CW, CAPTION_H } });
		anchorLabel(aCaptionFrame, CW);
		addRow(aStack, { aFieldCell }, CAPTION_GAP);
	else
		addRow(aStack, { aFieldCell });
	end
end

-- Thin lines between groups; lines left over from a longer layout are hidden.
local function decorateSeparators(aBox, aTitleName, aSeparators)
	L.decorateBox(aBox, aTitleName, aSeparators);

	local tCnt = #aSeparators + 1;

	while L.existingDecoration(aBox, "separator" .. tCnt) do
		L.existingDecoration(aBox, "separator" .. tCnt):Hide();
		tCnt = tCnt + 1;
	end
end



-- Controls --------------------------------------------------------------------

-- VuhDo's scroll combo boxes have a fixed-width middle; it is stretched so
-- the box reaches the field width, with its text on the left.
local function scrollComboCell(aCombo)
	if not aCombo then
		return nil;
	end

	local tName = aCombo:GetName();
	local tMiddle = _G[tName .. "Middle"];

	if tMiddle then
		L.save(tMiddle);
		tMiddle:SetWidth(CW - 50);
		L.moved(tMiddle);
	end

	L.comboText(aCombo);

	return { aCombo, "scrollCombo", IN_X };
end

-- Edit boxes draw their left edge 4 left of their frame.
local function editCell(anEditBox)
	return anEditBox and { anEditBox, "edit", IN_X + 4, CW - 4, EDIT_H };
end

local function swatchCell(aSwatch, anX, aWidth)
	return aSwatch and { aSwatch, "swatch", anX or IN_X, aWidth or CW, SWATCH_H };
end

-- Check buttons and radio buttons with their own name (VuhDoCheckButtonTemplate):
-- the name on one line in the given room.
local function checkCell(aButton, anX, aTextWidth)
	L.placeCheckText(aButton, aTextWidth);
	return { aButton, "check", anX, CHECK_TEXT_X + aTextWidth + 4 };
end

local function textWidthOf(aButton)
	L.joinLabel(aButton);
	local tLabel = _G[aButton:GetName() .. "Label"];
	return math.ceil(tLabel and tLabel:GetStringWidth() or 60);
end

-- Check buttons side by side, each as wide as its name; in equal columns
-- (names wrapping) when they do not fit in one row.
local function flowChecks(aButtons)
	local tCells, tX = { }, CHECK_X;
	local tWidths = { };

	for tCnt, tButton in ipairs(aButtons) do
		tWidths[tCnt] = textWidthOf(tButton);
		tX = tX + CHECK_TEXT_X + tWidths[tCnt] + 18;
	end

	if tX - 18 <= IN_X + CW then
		tX = CHECK_X;

		-- Each name may use the room up to the next box (the last one up to the
		-- box edge), so it still fits when VuhDo enlarges the text later.
		local tStarts = { };

		for tCnt = 1, #aButtons do
			tStarts[tCnt] = tX;
			tX = tX + CHECK_TEXT_X + tWidths[tCnt] + 18;
		end

		for tCnt, tButton in ipairs(aButtons) do
			local tEnd = tStarts[tCnt + 1] and (tStarts[tCnt + 1] - 6) or (IN_X + CW);
			tCells[tCnt] = checkCell(tButton, tStarts[tCnt], tEnd - tStarts[tCnt] - CHECK_TEXT_X);
		end
	else
		local tColumn = math.floor((IN_X + CW - CHECK_X) / #aButtons);

		for tCnt, tButton in ipairs(aButtons) do
			tCells[tCnt] = checkCell(tButton, CHECK_X + (tCnt - 1) * tColumn, tColumn - CHECK_TEXT_X - 6);
		end
	end

	return tCells;
end

-- Plain check boxes (VuhDoCheckBoxTemplate) whose name is a separate label
-- frame above them: in columns, the name moved to the right of the box.
local function labelledChecks(aPairs)
	local tCells = { };
	local tColumn = math.floor((IN_X + CW - CHECK_X) / #aPairs);

	for tCnt, tPair in ipairs(aPairs) do
		local tCheck, tLabelFrame = tPair[1], tPair[2];
		local tX = CHECK_X + (tCnt - 1) * tColumn;

		if tCheck then
			tCells[#tCells + 1] = { tCheck, "check", tX };

			if tLabelFrame then
				move(tLabelFrame, tCheck, CHECK_TEXT_X - 2, 0, tColumn - CHECK_TEXT_X - 4, CAPTION_H, "LEFT");
				anchorLabel(tLabelFrame, tColumn - CHECK_TEXT_X - 4);
			end
		end
	end

	return tCells;
end

-- Equal buttons filling the field width, in as many rows as their names
-- need. A button VuhDo sometimes hides (Delete) goes alone in the last row,
-- centred, so the other buttons never move.
local function buttonRows(aStack, aButtons, aLast)
	local tAll = { unpack(aButtons) };

	if aLast and aLast:IsShown() then
		tAll[#tAll + 1] = aLast;
	end

	if #tAll == 0 then
		return;
	end

	local tNeed = 0;

	for _, tButton in ipairs(tAll) do
		local tText = centreText(tButton);
		tNeed = math.max(tNeed, (tText and tText:GetStringWidth() or 40) + 8);
	end

	local tPerRow = math.max(1, math.min(math.max(#aButtons, 1), math.floor((CW + BUTTON_GAP) / (tNeed + BUTTON_GAP))));
	local tWidth = math.floor((CW - (tPerRow - 1) * BUTTON_GAP) / tPerRow);
	local tFirstRow = true;

	for tFirst = 1, #aButtons, tPerRow do
		local tCells = { };

		for tCnt = tFirst, math.min(#aButtons, tFirst + tPerRow - 1) do
			tCells[#tCells + 1] = { aButtons[tCnt], "button", IN_X + (tCnt - tFirst) * (tWidth + BUTTON_GAP), tWidth, BUTTON_H };
		end

		addRow(aStack, tCells, not tFirstRow and BUTTON_GAP or nil);
		tFirstRow = false;
	end

	if aLast and aLast:IsShown() then
		addRow(aStack, { { aLast, "button", IN_X + math.floor((CW - tWidth) / 2), tWidth, BUTTON_H } }, not tFirstRow and BUTTON_GAP or nil);
	end
end

-- VuhDo buttons drawn in a Harbinger style (the red Delete / Remove, the
-- dialogs' Okay / Cancel). VuhDo's button stays where it is, invisible, and
-- still gets the clicks and shows its tooltip; the drawing on top of it
-- follows its visibility, the mouse, and VuhDo greying it out (Delete of the
-- aura groups that come with VuhDo).
local BUTTON_STYLES = L.BUTTON_STYLES;
local sButtonAlpha = { };

local function paintButton(aDrawing, anIsOver)
	local tStyle = BUTTON_STYLES[aDrawing["style"]];
	aDrawing:SetBackdropColor(unpack(anIsOver and tStyle["hover"] or tStyle["bg"]));
	aDrawing:SetBackdropBorderColor(unpack(tStyle["border"]));
end

local function syncButton(aButton)
	local tDrawing = L.existingDecoration(aButton, "harbingerButton");

	if tDrawing then
		tDrawing:SetShown(L.isActive() and L.isApplied() and aButton:IsShown());
		tDrawing:SetAlpha(aButton:IsEnabled() and 1 or 0.4);
	end
end

local function styleButton(aButton, aStyle, anIconKey)
	if not aButton then
		return;
	end

	local tDrawing = L.decoration(aButton, "harbingerButton", function()
		local tFrame = CreateFrame("Frame", nil, aButton:GetParent(), "BackdropTemplate");
		tFrame:SetAllPoints(aButton);
		tFrame:SetFrameLevel(aButton:GetFrameLevel() + 2);
		tFrame:SetBackdrop({ ["bgFile"] = L.WHITE, ["edgeFile"] = L.WHITE, ["edgeSize"] = 1 });
		tFrame["style"] = aStyle;

		local tStyle = BUTTON_STYLES[aStyle];
		tFrame["label"] = tFrame:CreateFontString(nil, "OVERLAY");
		L.setFont(tFrame["label"], 10);
		tFrame["label"]:SetTextColor(unpack(tStyle["text"]));

		local tPath = anIconKey and VUHDO_lnfSkinResolveTexture and VUHDO_lnfSkinResolveTexture(anIconKey);

		if tPath then
			tFrame["icon"] = tFrame:CreateTexture(nil, "OVERLAY");
			tFrame["icon"]:SetTexture(tPath);
			tFrame["icon"]:SetVertexColor(unpack(tStyle["icon"] or tStyle["text"]));
			tFrame["icon"]:SetSize(12, 12);
			tFrame["label"]:SetPoint("CENTER", tFrame, "CENTER", 8, 0);
			tFrame["icon"]:SetPoint("RIGHT", tFrame["label"], "LEFT", -5, 0);
		else
			tFrame["label"]:SetPoint("CENTER", tFrame, "CENTER", 0, 0);
		end

		aButton:HookScript("OnEnter", function() paintButton(tFrame, true); end);
		aButton:HookScript("OnLeave", function() paintButton(tFrame, false); end);
		aButton:HookScript("OnShow", syncButton);
		aButton:HookScript("OnHide", syncButton);
		aButton:HookScript("OnEnable", syncButton);
		aButton:HookScript("OnDisable", syncButton);

		return tFrame;
	end);

	tDrawing["label"]:SetText(aButton:GetText() or "");
	paintButton(tDrawing, false);

	if not sButtonAlpha[aButton] then
		sButtonAlpha[aButton] = aButton:GetAlpha();
	end

	aButton:SetAlpha(0);
	syncButton(aButton);
end

-- Add / Remove: the icon in front of the centred name.
local function iconButton(aButton)
	local tText = centreText(aButton, 9);
	local tIcon = _G[aButton:GetName() .. "Icon"];

	if tIcon and tText then
		move(tIcon, tText, -5, 0, 14, 14, "RIGHT", "LEFT");
	end
end

-- Up / down arrows next to "Highest / Lowest priority".
local function arrowButton(aButton)
	local tTexture = _G[aButton:GetName() .. "NormalTexture"];

	if tTexture then
		move(tTexture, aButton, 0, 0, ARROW_SIZE, ARROW_SIZE, "CENTER");
	end

	return { aButton, "arrow", IN_X + CW - ARROW_SIZE, ARROW_SIZE, ARROW_SIZE };
end



-- Boxes -----------------------------------------------------------------------

local function shownList(aList)
	local tShown = { };

	for _, tFrame in ipairs(aList) do
		if tFrame and tFrame:IsShown() then
			tShown[#tShown + 1] = tFrame;
		end
	end

	return tShown;
end

-- Bouquet selection: name, new name, and the bouquet buttons.
local function layoutMain(aGap)
	local tBox = F("MainPanel");
	local tStack = newStack(tBox, PLAIN_TOP, aGap);
	local tPrefix = "MainPanel";

	addCaptioned(tStack, F(tPrefix .. "SelectLabel"), scrollComboCell(F(tPrefix .. "BouquetsComboBox")));
	addCaptioned(tStack, F(tPrefix .. "NewLabel"), editCell(F(tPrefix .. "BouquetNameEditBox")));
	buttonRows(tStack, shownList({ F(tPrefix .. "NewButton"), F(tPrefix .. "CopyButton"),
		F(tPrefix .. "ExportButton"), F(tPrefix .. "ImportButton") }), F(tPrefix .. "DeleteButton"));
	styleButton(F(tPrefix .. "DeleteButton"), "danger");

	return tBox, tStack;
end

-- Editor of the selected item. Which controls VuhDo shows depends on the item.
local function layoutEditor(aGap)
	local tBox = F("BuffPanel");
	local tStack = newStack(tBox, PLAIN_TOP, aGap);
	local tItem = "BuffPanelBuffOrIndicatorFrame";
	local tBar = "BuffPanelStatusbarFrame";

	addCaptioned(tStack, F("BuffPanelSelectLabel"), scrollComboCell(F("BuffPanelNameComboBox")));
	addCaptioned(tStack, F("BuffPanelBuffLabel"), editCell(F("BuffPanelNameEditBox")));

	if shownIn(F(tBar), tBox) then
		-- Status bars: solid / class colour / health gradient, one per row,
		-- then the colours of the chosen one.
		addGroupBreak(tStack);

		for _, tSuffix in ipairs({ "SolidRadioButton", "ClassColorRadioButton", "GradientRadioButton" }) do
			if F(tBar .. tSuffix) then
				addRow(tStack, { checkCell(F(tBar .. tSuffix), CHECK_X, CW - CHECK_TEXT_X) });
			end
		end

		if shownIn(F(tBar .. "ColorTexture"), tBox) then
			addRow(tStack, { swatchCell(F(tBar .. "ColorTexture")) });
		end

		local tSlider = F(tBar .. "ClassColorBrightnessSlider");

		if shownIn(tSlider, tBox) then
			addRow(tStack, { { tSlider, "slider", IN_X, CW } });
			L.decorateSlider(tSlider);
		end

		local tThird = math.floor(CW / 3);

		for _, tSuffix in ipairs({ "SolidGradientCheckButton", "ClassGradientCheckButton" }) do
			local tCheck = F(tBar .. tSuffix);

			if shownIn(tCheck, tBox) then
				local tMax = tSuffix == "SolidGradientCheckButton" and F(tBar .. "MaxColorTexture");

				if tMax and shownIn(tMax, tBox) then
					addRow(tStack, { checkCell(tCheck, CHECK_X, tThird - CHECK_TEXT_X - 2), swatchCell(tMax, IN_X + tThird, CW - tThird) });
				else
					addRow(tStack, { checkCell(tCheck, CHECK_X, CW - CHECK_TEXT_X) });
				end
			end
		end

		if shownIn(F(tBar .. "LowColorTexture"), tBox) then
			local tWidth = math.floor((CW - 12) / 3);
			addRow(tStack, {
				swatchCell(F(tBar .. "LowColorTexture"), IN_X, tWidth),
				swatchCell(F(tBar .. "FairColorTexture"), IN_X + tWidth + 6, tWidth),
				swatchCell(F(tBar .. "GoodColorTexture"), IN_X + 2 * (tWidth + 6), tWidth),
			});
		end
	elseif shownIn(F(tItem), tBox) then
		if shownIn(F(tItem .. "ColorTexture"), tBox) then
			addRow(tStack, { swatchCell(F(tItem .. "ColorTexture")) });
		end

		addRow(tStack, labelledChecks({
			{ F(tItem .. "TextCheckBox"), F(tItem .. "TextLabel") },
			{ F(tItem .. "BackgroundCheckBox"), F(tItem .. "BackgroundLabel") },
			{ F(tItem .. "OpacityCheckBox"), F(tItem .. "OpacityLabel") },
		}));

		local tIconCombo = F(tItem .. "IconComboBox");
		L.comboText(tIconCombo);
		addCaptioned(tStack, F(tItem .. "IconLabel"), tIconCombo and { tIconCombo, "combo", IN_X, CW });

		-- What only some items have, as its own group.
		local tSource = F(tItem .. "MineOthersFrame");

		if shownIn(tSource, tBox) then
			local tPrefix = tItem .. "MineOthersFrame";
			addGroupBreak(tStack);
			addRow(tStack, { { F(tPrefix .. "SelectLabel"), "caption", IN_X, CW, CAPTION_H } });
			anchorLabel(F(tPrefix .. "SelectLabel"), CW);
			addRow(tStack, flowChecks({ F(tPrefix .. "MineCheckButton"), F(tPrefix .. "OthersCheckButton"), F(tPrefix .. "AliveTimeCheckButton") }), CAPTION_GAP);
		end

		local tSlider = F(tItem .. "PercentFrameSlider");

		if shownIn(tSlider, tBox) then
			addGroupBreak(tStack);
			addRow(tStack, { { tSlider, "slider", IN_X, CW } });
			L.decorateSlider(tSlider);
		end

		if shownIn(F(tItem .. "CustomFlagEditBox"), tBox) then
			addGroupBreak(tStack);
			addRow(tStack, { editCell(F(tItem .. "CustomFlagEditBox")) });
		end

		if shownIn(F(tItem .. "SpellTraceEditBox"), tBox) then
			addGroupBreak(tStack);
			addCaptioned(tStack, F(tItem .. "SpellTraceEditLabel"), editCell(F(tItem .. "SpellTraceEditBox")));
		end

		local tGroupCombo = F(tItem .. "AuraGroupComboBox");
		L.comboText(tGroupCombo);

		if shownIn(tGroupCombo, tBox) then
			addGroupBreak(tStack);
			addCaptioned(tStack, F(tItem .. "AuraGroupLabel"), { tGroupCombo, "combo", IN_X, CW });
		end
	end

	return tBox, tStack;
end

-- The rows of the item list, created by VuhDo as they are needed
-- (VuhDoBouquetItem1, 2...): number, name, and the preview on the right.
local function shownItems()
	local tItems, tCnt = { }, 1;

	while _G["VuhDoBouquetItem" .. tCnt] do
		if _G["VuhDoBouquetItem" .. tCnt]:IsShown() then
			tItems[#tItems + 1] = _G["VuhDoBouquetItem" .. tCnt];
		end

		tCnt = tCnt + 1;
	end

	return tItems;
end

local function layoutItem(anItem, anIndex, aChild, aWidth)
	-- Same place VuhDo gives it (5 from the left, one row height apart), so
	-- VuhDo's own repositioning after a colour change keeps it there.
	move(anItem, aChild, 5, -(anIndex - 1) * ITEM_H, aWidth, ITEM_H);

	local tName = anItem:GetName();
	local tDemo = _G[tName .. "DemoTexture"];

	move(tDemo, anItem, -6, 0, ITEM_H - 6, ITEM_H - 6, "RIGHT");
	move(_G[tName .. "TitleLabel"], anItem, 8, 0, 22, CAPTION_H, "LEFT");

	local tNameLabel = _G[tName .. "NameLabel"];

	if tNameLabel and tDemo then
		L.save(tNameLabel);
		tNameLabel:ClearAllPoints();
		tNameLabel:SetPoint("LEFT", anItem, "LEFT", 34, 0);
		tNameLabel:SetPoint("RIGHT", tDemo, "LEFT", -8, 0);
		tNameLabel:SetHeight(CAPTION_H + 4);
		L.moved(tNameLabel);
	end

	L.listMark(anItem);
end

-- "Detalles del Conjunto": highest priority + up, the list, lowest priority
-- + down, then Add / Remove. The list grows with the bouquet until the box
-- reaches the bottom of the window; then it scrolls.
local function layoutList()
	local tBox = F("DetailsPanel");
	local tScroll = F("DetailsPanelScrollPanel");
	local tChild = F("DetailsPanelScrollPanelChild");

	if not tBox or not tScroll then
		return;
	end

	local tItems = shownItems();
	local tListWidth = CW + IN_X - CHECK_X;
	local tItemWidth = tListWidth - 5 - 20;  -- room for the scroll bar
	local tWanted = math.max(#tItems, LIST_MIN_ROWS) * ITEM_H + 2;
	local tStack;

	local function stackWith(aListHeight)
		tStack = newStack(tBox, FIRST_TOP, LIST_GAP);
		local tUp, tDown = F("DetailsPanelUpButton"), F("DetailsPanelDownButton");


		local tRow = { { F("DetailsPanelHighPrioLabel"), "caption", IN_X, CW - ARROW_SIZE - 4, CAPTION_H } };

		if tUp and tUp:IsShown() then
			tRow[2] = arrowButton(tUp);
		end

		addRow(tStack, tRow);
		anchorLabel(F("DetailsPanelHighPrioLabel"), CW - ARROW_SIZE - 4);
		addRow(tStack, { { tScroll, "list", CHECK_X, tListWidth, aListHeight } });

		tRow = { { F("DetailsPanelLowPrioLabel"), "caption", IN_X, CW - ARROW_SIZE - 4, CAPTION_H } };

		if tDown and tDown:IsShown() then
			tRow[2] = arrowButton(tDown);
		end

		addRow(tStack, tRow);
		anchorLabel(F("DetailsPanelLowPrioLabel"), CW - ARROW_SIZE - 4);

		local tButtons = shownList({ F("DetailsPanelAddButton"), F("DetailsPanelRemoveButton") });

		for _, tButton in ipairs(tButtons) do
			iconButton(tButton);
		end

		styleButton(F("DetailsPanelRemoveButton"), "danger", "icon_cancel");

		if #tButtons > 0 then
			local tWidth = math.floor((CW - 6) / 2);
			local tCells = { };

			for tCnt, tButton in ipairs(tButtons) do
				tCells[tCnt] = { tButton, "button", IN_X + (tCnt - 1) * (tWidth + 6), tWidth, BUTTON_H };
			end

			addRow(tStack, tCells, LIST_GAP + 4);
		end
	end

	stackWith(tWanted);
	local tOver = TOP + tStack["y"] + BOTTOM_PAD - MAX_BOTTOM;

	if tOver > 0 then
		stackWith(tWanted - tOver);
	end

	move(tBox, F(""), RIGHT_X, -TOP, BOX_W, tStack["y"] + BOTTOM_PAD);
	decorateSeparators(tBox, PANEL .. "DetailsPanelTitleLabelLabel", { });

	if tChild then
		L.save(tChild);
		tChild:SetSize(tListWidth, #tItems * ITEM_H);
		L.moved(tChild);
	end

	for tCnt, tItem in ipairs(tItems) do
		layoutItem(tItem, tCnt, tChild or tScroll, tItemWidth);
	end
end



-- Dialogs ---------------------------------------------------------------------

-- Green border and top line, drawn above the dialog's own frame.
local function decorateDialog(aFrame)
	if not aFrame then
		return;
	end

	local tBorder = L.decoration(aFrame, "border", function()
		local tOverlay = CreateFrame("Frame", nil, aFrame);
		tOverlay:SetAllPoints(aFrame);
		tOverlay:SetFrameLevel(aFrame:GetFrameLevel() + 20);

		local tGreen = P["GREEN"];
		local tEdge = { tGreen[1], tGreen[2], tGreen[3], 0.6 };
		local tTop = L.texture(tOverlay, "OVERLAY", tGreen);
		tTop:SetPoint("TOPLEFT", 0, 0);
		tTop:SetPoint("TOPRIGHT", 0, 0);
		tTop:SetHeight(2);

		local tBottom = L.texture(tOverlay, "OVERLAY", tEdge);
		tBottom:SetPoint("BOTTOMLEFT", 0, 0);
		tBottom:SetPoint("BOTTOMRIGHT", 0, 0);
		tBottom:SetHeight(1);

		local tLeft = L.texture(tOverlay, "OVERLAY", tEdge);
		tLeft:SetPoint("TOPLEFT", 0, 0);
		tLeft:SetPoint("BOTTOMLEFT", 0, 0);
		tLeft:SetWidth(1);

		local tRight = L.texture(tOverlay, "OVERLAY", tEdge);
		tRight:SetPoint("TOPRIGHT", 0, 0);
		tRight:SetPoint("BOTTOMRIGHT", 0, 0);
		tRight:SetWidth(1);

		return tOverlay;
	end);

	tBorder:SetShown(L.isActive());
end

-- The window behind Export / Import is dimmed while they are open. The
-- shade is four bands around the dialog, so it never covers the dialog,
-- whatever layer VuhDo puts the dialog on:
--   top:    window top left    -> dialog top right
--   right:  window top right   -> dialog bottom right
--   bottom: window bottom right -> dialog bottom left
--   left:   window bottom left -> dialog top left
local DIM_BANDS = {
	{ "TOPLEFT", "BOTTOMRIGHT", "TOPRIGHT" },
	{ "TOPRIGHT", "BOTTOMLEFT", "BOTTOMRIGHT" },
	{ "BOTTOMRIGHT", "TOPLEFT", "BOTTOMLEFT" },
	{ "BOTTOMLEFT", "TOPRIGHT", "TOPLEFT" },
};

-- Layers: VuhDo's XML asks high layers for its dialogs and for the lists of
-- its drop-downs, but the game draws them on the options window's layer (a
-- frame follows its parent's layer). While a dialog is open Harbinger puts it
-- on a fixed layer above the shade, and every drop-down list opened in it on
-- the top one; the shade sits between them and the options window and takes
-- the mouse, so nothing behind the dialog shows a tooltip or gets a click.
-- VuhDo's dialogs that take no mouse themselves get it (clicks went through
-- them). All of this comes back for other skins.
local SHADE_STRATA, DIALOG_STRATA, LIST_STRATA = "FULLSCREEN", "FULLSCREEN_DIALOG", "TOOLTIP";
local sLayers = { };  -- frame -> { strata, fixed, mouse } as VuhDo had them
local sDialogs = { }; -- dialogs on Harbinger's layer

local function setLayer(aFrame, aStrata, anIsDialog)
	if sLayers[aFrame] == nil then
		local tMouse;

		if anIsDialog then
			tMouse = aFrame:IsMouseEnabled();
		end

		sLayers[aFrame] = { aFrame:GetFrameStrata(), aFrame.IsFixedFrameStrata and aFrame:IsFixedFrameStrata() or false, tMouse };
	end

	if aFrame.SetFixedFrameStrata then
		aFrame:SetFixedFrameStrata(false);
	end

	aFrame:SetFrameStrata(aStrata);

	if aFrame.SetFixedFrameStrata then
		aFrame:SetFixedFrameStrata(true);
	end

	if anIsDialog then
		aFrame:EnableMouse(true);
		sDialogs[aFrame] = true;
	end
end

local function inDialog(aFrame)
	local tFrame = aFrame;

	while tFrame do
		if sDialogs[tFrame] then
			return true;
		end

		tFrame = tFrame:GetParent();
	end

	return false;
end

local function restoreLayers()
	for tFrame, tLayer in pairs(sLayers) do
		if tFrame.SetFixedFrameStrata then
			tFrame:SetFixedFrameStrata(false);
		end

		tFrame:SetFrameStrata(tLayer[1]);

		if tFrame.SetFixedFrameStrata then
			tFrame:SetFixedFrameStrata(tLayer[2]);
		end

		if tLayer[3] ~= nil then
			tFrame:EnableMouse(tLayer[3]);
		end
	end

	wipe(sLayers);
	wipe(sDialogs);
end

if VUHDO_lnfComboButtonClicked then
	hooksecurefunc("VUHDO_lnfComboButtonClicked", function(aButton)
		local tCombo = aButton and aButton:GetParent();
		local tName = tCombo and tCombo:GetName();
		local tList = tName and (_G[tName .. "ScrollPanel"] or _G[tName .. "SelectPanel"]);

		if tList and tList:IsShown() and L.isActive() and L.isApplied() and inDialog(tCombo) then
			setLayer(tList, LIST_STRATA);
		end
	end);
end

-- anOptions (optional): whole = the whole window is shaded (for a dialog
-- outside the window).
local function showDim(aDialog, anOptions)
	local tRail = L.rail();

	if not L.isActive() or not tRail or not tRail["header"] then
		return;
	end

	local tDim = L.decoration(aDialog, "dim", function()
		local tFrame = CreateFrame("Frame", nil, UIParent);
		tFrame:SetFrameStrata(SHADE_STRATA);
		tFrame["bands"] = { };

		-- Each band a frame of its own, so only the bands take the mouse,
		-- never the dialog in the middle.
		for tCnt = 1, #DIM_BANDS do
			local tBand = CreateFrame("Frame", nil, tFrame);
			L.texture(tBand, "BACKGROUND", { 0, 0, 0, 0.6 }):SetAllPoints(tBand);
			tFrame["bands"][tCnt] = tBand;
		end

		return tFrame;
	end);

	setLayer(aDialog, DIALOG_STRATA, true);
	tDim:SetFrameStrata(SHADE_STRATA);
	tDim:EnableMouse(false);
	tDim:Show();

	for _, tBand in ipairs(tDim["bands"]) do
		tBand:EnableMouse(true);
	end

	tDim:ClearAllPoints();
	tDim:SetPoint("TOPLEFT", tRail["header"], "TOPLEFT", 0, 0);
	tDim:SetPoint("BOTTOMRIGHT", tRail["footer"], "BOTTOMRIGHT", 0, 0);

	for tCnt, tBand in ipairs(tDim["bands"]) do
		local tCorner, tDialogPoint, tDialogCorner = unpack(DIM_BANDS[tCnt]);
		tBand:ClearAllPoints();

		if anOptions and anOptions["whole"] then
			tBand:SetAllPoints(tDim);
			tBand:SetShown(tCnt == 1);
		else
			tBand:SetPoint(tCorner, tDim, tCorner, 0, 0);
			tBand:SetPoint(tDialogPoint, aDialog, tDialogCorner, 0, 0);
			tBand:Show();
		end
	end
end

local function hideDim(aDialog)
	local tDim = L.existingDecoration(aDialog, "dim");

	if tDim then
		tDim:Hide();
	end
end

-- Export / Import: title with the green mark, the text filling the dialog,
-- Cancel and Okay at the bottom right as in the footer.
local function layoutDialog(aDialog)
	if not aDialog then
		return;
	end

	local tName = aDialog:GetName();
	local tRoot = _G[tName .. "RootPane"];
	local tScroll = _G[tName .. "RootPaneStringScrollFrame"];
	local tOkay, tCancel = _G[tName .. "RootPaneOkayButton"], _G[tName .. "RootPaneCancelButton"];

	if not tRoot then
		return;
	end

	local tWidth, tHeight = aDialog:GetWidth(), aDialog:GetHeight();
	L.decorateBox(tRoot, tName .. "RootPaneTitleLabelLabel");
	move(tScroll, tRoot, 12, -38, tWidth - 24, tHeight - 38 - 50);
	move(_G[tName .. "RootPaneStringScrollFrameStringEditBox"], tScroll, 0, 0, tWidth - 24 - 26);
	-- Same size and look as Okay / Cancel in the footer.
	move(tOkay, tRoot, -12, 12, 96, 24, "BOTTOMRIGHT");
	move(tCancel, tOkay, -8, 0, 96, 24, "RIGHT", "LEFT");
	styleButton(tOkay, "primary");
	styleButton(tCancel, "danger");
	decorateDialog(aDialog);
end



-- Everything ------------------------------------------------------------------

local function layoutBouquet()
	if not L.isActive() or not L.isApplied() then
		return;
	end

	-- The left column uses less room between rows when it would not fit.
	for _, tGap in ipairs(ROW_GAPS) do
		local tMain, tMainStack = layoutMain(tGap);
		local tEditor, tEditorStack = layoutEditor(tGap);
		local tMainHeight = tMainStack["y"] + BOTTOM_PAD;
		local tEditorHeight = tEditorStack["y"] + BOTTOM_PAD;

		move(tMain, F(""), LEFT_X, -TOP, BOX_W, tMainHeight);
		move(tEditor, F(""), LEFT_X, -(TOP + tMainHeight + BOX_GAP), BOX_W, tEditorHeight);
		decorateSeparators(tMain, nil, tMainStack["separators"]);
		decorateSeparators(tEditor, nil, tEditorStack["separators"]);

		if TOP + tMainHeight + BOX_GAP + tEditorHeight <= MAX_BOTTOM then
			break;
		end
	end

	layoutList();

	-- Back (when Conjunto was opened from another menu): on the left of the footer.
	L.footerLeft(F("BackButton"), 110, -11, true);

	for _, tSuffix in ipairs({ "ExportFrame", "ImportFrame" }) do
		layoutDialog(F(tSuffix));
	end
end

table.insert(ns.layouts, layoutBouquet);

-- Button helpers shared with the other layout files.
ns.buttons = { ["style"] = styleButton, ["icon"] = iconButton };

-- Dialog helpers shared with the other layout files (their Export / Import
-- are built like the bouquet ones).
ns.dialogs = { ["layout"] = layoutDialog, ["decorate"] = decorateDialog, ["showDim"] = showDim, ["hideDim"] = hideDim };

-- For other skins VuhDo's buttons are visible again (the Harbinger drawings
-- on top of them are hidden with the other decorations), on VuhDo's layers.
table.insert(ns.afterUnlayout, function()
	for tButton, tAlpha in pairs(sButtonAlpha) do
		tButton:SetAlpha(tAlpha);
	end

	wipe(sButtonAlpha);
	restoreLayers();
end);

-- VuhDo rebuilds the list and the editor whenever something changes: another
-- bouquet, item, item type or colour mode.
for _, tFunction in ipairs({ "VUHDO_rebuildAllBouquetItems", "VUHDO_rebuildBouquetContextEditors" }) do
	if _G[tFunction] then
		hooksecurefunc(tFunction, layoutBouquet);
	end
end

-- Generic bouquets hide Delete, the arrows and Add / Remove; that happens
-- after the list is rebuilt, so the layout follows those buttons too.
for _, tSuffix in ipairs({ "MainPanelDeleteButton", "DetailsPanelUpButton", "DetailsPanelDownButton",
		"DetailsPanelAddButton", "DetailsPanelRemoveButton" }) do
	if F(tSuffix) then
		F(tSuffix):HookScript("OnShow", layoutBouquet);
		F(tSuffix):HookScript("OnHide", layoutBouquet);
	end
end

VuhDoNewOptionsGeneralBouquet:HookScript("OnShow", function()
	layoutBouquet();
	C_Timer.After(0, layoutBouquet);
end);

-- The selected row gets the green mark VuhDo's skin cannot draw.
L.markListRows("^VuhDoBouquetItem");

for _, tSuffix in ipairs({ "ExportFrame", "ImportFrame" }) do
	local tDialog = F(tSuffix);

	if tDialog then
		tDialog:HookScript("OnShow", function(self)
			layoutBouquet();
			showDim(self);
		end);
		tDialog:HookScript("OnHide", hideDim);
	end
end

local DIALOG_BUTTONS = {
	["VuhDoNewColorPicker"] = { ["OkayButton"] = -14, ["CancelButton"] = -14, ["CopyButton"] = 0, ["PasteButton"] = 0 },
	["VuhDoYesNoFrame"] = { ["YesButton"] = -14, ["NoButton"] = -14 },
};

for tName, tButtons in pairs(DIALOG_BUTTONS) do
	if _G[tName] then
		_G[tName]:HookScript("OnShow", decorateDialog);
		_G[tName]:HookScript("OnShow", function()
			if not L.isActive() or not L.isApplied() then
				return;
			end

			for tSuffix, tOffset in pairs(tButtons) do
				local tButton = _G[tName .. tSuffix];

				if tButton then
					centreText(tButton, tOffset);
				end
			end
		end);
	end
end
