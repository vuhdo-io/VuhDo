-- Harbinger layout of the Auras sub-tabs.
--
-- Grupos: VuhDo keeps everything of a group in one panel and shows other
-- controls for each kind of group. Here the panel becomes three boxes:
--
--   Grupos (across the window): the group drop-down, New, Copy, Delete; under
--           a thin line Enable, Name, Type and Show On.
--   Auras (left, the wider one): for a filter group Auras, Preset, Duration,
--           Exclude Dispel Type, the conditions and Ignore List, two per row;
--           for a list group the list of spells, bouquets and empty entries,
--           then the fields to add them, Strict Order and "Add Empty" under
--           them; this box goes down to the bottom of the window.
--   Tipo de color (right): colour type and custom colour, colour bar / text,
--           glow style and colour; under a thin line Priority and Sounds.
--
-- VuhDo's panel is the Grupos box; the other two boxes are drawn by Harbinger
-- behind VuhDo's controls. The layout is applied again every time VuhDo
-- refreshes the panel or the list (another group, another type...).
--
-- The spell settings of a list entry, the ignore list of a filter group and
-- the sounds of a group open over the panel as dialogs with a green border,
-- the window dimmed.
--
-- Ignore: the ignore list drop-down and its four buttons in one row, the
-- modifier key under a thin line, its name on one line.
--
-- As everywhere else, VuhDo's frames are only moved and resized; each one gets
-- its original place back when another skin is chosen.

local _, ns = ...;
local L = ns.L;

if not L or not VuhDoNewOptionsAuraGroups then
	return;
end

local P = ns.palette;
local move, anchorLabel, centreText = L.move, L.anchorLabel, L.centreText;
local columnWidth, cellX, cellW = L.columnWidth, L.cellX, L.cellW;

local GROUPS = "VuhDoNewOptionsAuraGroups";
local STORE = GROUPS .. "StorePanel";
local IGNORE = "VuhDoNewOptionsAuraIgnore";

-- Geometry in the units of the General sub-tabs: 648 x 455, boxes 12 from the edges.
local LEFT_X, TOP, BOX_W, BOX_GAP, MAX_BOTTOM = 12, 12, 624, 12, 443;
local CHECK_X, CHECK_W, CHECK_H = L.CHECK_X, 32, 32;
local FIRST_ROW, ROW_GAP, SEPARATOR, BOTTOM_PAD = 34, 6, 10, 10;
local FIELD_H, CAPTION_H, SWATCH_H, BUTTON_H = 24, 16, 24, 24;
local CAPTIONED_H = CAPTION_H + 2 + FIELD_H;
local SLIDER_ROW, SLIDER_H = 46, 32;
-- The colour box never gets narrower than COLOR_FLOOR_W, even for very long
-- spell names; above it, its check box names stay on one line.
local COLOR_FLOOR_W, COLOR_MAX_W = 200, 300;
local ENTRY_H, ENTRY_BUTTON_W = 24, 56;
-- What a list row has besides the name: icon, Spell / Bouquet, Down, Up, Remove.
local ENTRY_NAME_X, ENTRY_RIGHT_W = 28, 4 + 3 * 20 + 2 * 2 + 6 + 56 + 8;
local SCROLL_BAR_W = 14;
local EDIT_COMBO_UP = 17;  -- VuhDoEditComboBoxTemplate draws 17 above its frame

local function F(aName)
	return _G[aName];
end



-- Controls --------------------------------------------------------------------

-- VuhDo label frame used as the name above a field.
local function caption(aLabel, aBox, anX, aY, aWidth)
	if not aLabel then
		return;
	end

	move(aLabel, aBox, anX, -aY, aWidth, CAPTION_H);
	anchorLabel(aLabel, aWidth);
end

-- Kinds of fields:
--   combo:     VuhDoComboBoxTemplate (stretches, its text right of centre)
--   resizable: VuhDo's resizeable scroll / edit combo boxes (stretch)
--   editCombo: VuhDoEditComboBoxTemplate (fixed middle, drawn 17 above)
--   edit, button, swatch
local function field(aFrame, aKind, aBox, anX, aY, aWidth)
	if not aFrame then
		return;
	end

	local tName = aFrame:GetName();

	if aKind == "editCombo" then
		move(aFrame, aBox, anX, -(aY + EDIT_COMBO_UP), aWidth, FIELD_H);

		local tMiddle = _G[tName .. "Middle"];

		if tMiddle then
			L.save(tMiddle);
			tMiddle:SetWidth(aWidth - 50);
			L.moved(tMiddle);
		end

		-- The typed text starts as far in as the other drop-downs' values.
		local tEdit = _G[tName .. "EditBox"];

		if tEdit then
			L.save(tEdit);
			tEdit:ClearAllPoints();
			tEdit:SetPoint("TOPLEFT", aFrame, "TOPLEFT", L.COMBO_TEXT_X, EDIT_COMBO_UP + 5);
			tEdit:SetWidth(aWidth - L.COMBO_TEXT_X - 32);
			L.moved(tEdit);
		end
	elseif aKind == "edit" then
		-- Edit boxes draw their left edge 4 left of their frame.
		move(aFrame, aBox, anX + 4, -(aY + 1), aWidth - 4, FIELD_H - 2);
	elseif aKind == "swatch" then
		move(aFrame, aBox, anX, -aY, aWidth, SWATCH_H);
	elseif aKind == "button" then
		move(aFrame, aBox, anX, -aY, aWidth, BUTTON_H);
		centreText(aFrame);
	else
		move(aFrame, aBox, anX, -aY, aWidth, FIELD_H);
		L.comboText(aFrame);
	end
end

-- A field in a cell, with its VuhDo name above it when it has one.
local function fieldCell(aBox, aColumnW, aColumn, aSpan, aY, aFrame, aKind, aLabel)
	local tX, tWidth = cellX(aColumnW, aColumn) + 4, cellW(aColumnW, aSpan) - 4;

	if aLabel then
		caption(aLabel, aBox, tX, aY, tWidth);
		field(aFrame, aKind, aBox, tX, aY + CAPTION_H + 2, tWidth);
	else
		field(aFrame, aKind, aBox, tX, aY, tWidth);
	end
end

-- A check box centred on a row of aHeight, its name on one line in its cell.
local function checkCell(aBox, aColumnW, aColumn, aSpan, aY, aButton, aHeight)
	if not aButton then
		return;
	end

	local tWidth = cellW(aColumnW, aSpan);
	move(aButton, aBox, cellX(aColumnW, aColumn), -(aY + ((aHeight or CHECK_H) - CHECK_H) / 2), tWidth, CHECK_H);
	L.joinLabel(aButton);
	L.placeCheckText(aButton, tWidth - CHECK_W - 4);
end

-- A slider: name and value above the bar, in a row of SLIDER_ROW.
local function sliderCell(aBox, aColumnW, aColumn, aSpan, aY, aFrame)
	if not aFrame then
		return;
	end

	move(aFrame, aBox, cellX(aColumnW, aColumn) + 4, -(aY + SLIDER_ROW - SLIDER_H), cellW(aColumnW, aSpan) - 4, SLIDER_H);
	L.decorateSlider(aFrame);
end

-- Buttons of equal width side by side, filling anX .. anX + aWidth.
local function buttonsIn(aBox, aButtons, anX, aY, aWidth)
	local tGap = 6;
	local tEach = math.floor((aWidth - (#aButtons - 1) * tGap) / #aButtons);

	for tCnt, tButton in ipairs(aButtons) do
		field(tButton, "button", aBox, anX + (tCnt - 1) * (tEach + tGap), aY, tEach);
	end
end

-- A VuhDo button drawn as red (Delete) or green; the drawing follows VuhDo's
-- disabled look (VuhDo greys out Delete for the groups that come with it).
local function styleButton(aButton, aStyle)
	if aButton and ns.buttons then
		ns.buttons.style(aButton, aStyle);
	end
end



-- Boxes -----------------------------------------------------------------------

-- A box of Harbinger's behind VuhDo's controls, at the level of VuhDo's panel
-- and with its title in the look of the panel's own title ("Grupos").
local function ownBox(aKey, aTitle)
	return L.ownBox(F(STORE), aKey, F(GROUPS), F(STORE), aTitle, F(STORE .. "SelectLabelLabel"), "VuhDoHarbingerAura" .. aKey);
end

local function placeBox(aBox, anX, aY, aWidth, aHeight, aRelative)
	L.save(aBox);
	aBox:ClearAllPoints();
	aBox:SetPoint("TOPLEFT", aRelative or F(GROUPS), "TOPLEFT", anX, -aY);
	aBox:SetSize(aWidth, aHeight);
	L.moved(aBox);
end



-- Grupos ------------------------------------------------------------------------

local function S(aSuffix)
	return _G[STORE .. aSuffix];
end

-- Returns the height of the box.
local function layoutGroupBox()
	local tBox = S("");
	local tColumnW = columnWidth(BOX_W, 4);
	local tY = FIRST_ROW;

	fieldCell(tBox, tColumnW, 1, 2, tY, S("GroupCombo"), "resizable");
	buttonsIn(tBox, { S("NewButton"), S("CloneButton"), S("DeleteButton") }, cellX(tColumnW, 3) + 4, tY, cellW(tColumnW, 2) - 4);
	styleButton(S("DeleteButton"), "danger");
	tY = tY + FIELD_H;

	local tSeparator = tY + SEPARATOR / 2;
	tY = tY + SEPARATOR;

	checkCell(tBox, tColumnW, 1, 1, tY + CAPTION_H + 2, S("EnabledCheckButton"), FIELD_H);
	fieldCell(tBox, tColumnW, 2, 1, tY, S("NameEditBox"), "edit", S("NameLabel"));
	fieldCell(tBox, tColumnW, 3, 1, tY, S("TypeCombo"), "combo", S("TypeLabel"));
	fieldCell(tBox, tColumnW, 4, 1, tY, S("ShowOnCombo"), "combo", S("ShowOnLabel"));
	tY = tY + CAPTIONED_H;

	local tHeight = tY + BOTTOM_PAD;
	placeBox(tBox, LEFT_X, TOP, BOX_W, tHeight);
	L.decorateBox(tBox, STORE .. "SelectLabelLabel", { tSeparator });

	return tHeight;
end

-- Room for the two colour check boxes side by side, their names on one line.
local function colorBoxWidth()
	local tWidest = 0;

	for _, tSuffix in ipairs({ "CanColorBarCheckButton", "CanColorTextCheckButton" }) do
		local tButton = S(tSuffix);
		local tLabel = tButton and _G[tButton:GetName() .. "Label"];

		if tLabel then
			L.joinLabel(tButton);
			tWidest = math.max(tWidest, tLabel:GetStringWidth() or 0);
		end
	end

	-- A cell leaves CHECK_W + 4 before the name and 8 after the cell.
	local tWidth = 2 * (CHECK_W + 4 + math.ceil(tWidest) + 2 + 8) + CHECK_X + 12;
	return math.min(COLOR_MAX_W, tWidth);
end

local function layoutColorBox(aBox, aWidth)
	local tColumnW = columnWidth(aWidth, 2);
	local tY = FIRST_ROW;

	fieldCell(aBox, tColumnW, 1, 1, tY, S("ColorTypeCombo"), "combo");
	fieldCell(aBox, tColumnW, 2, 1, tY, S("CustomColorTexture"), "swatch");
	tY = tY + FIELD_H + ROW_GAP;

	checkCell(aBox, tColumnW, 1, 1, tY, S("CanColorBarCheckButton"), 28);
	checkCell(aBox, tColumnW, 2, 1, tY, S("CanColorTextCheckButton"), 28);
	tY = tY + 28 + ROW_GAP;

	fieldCell(aBox, tColumnW, 1, 1, tY, S("GlowBarStyleCombo"), "combo");
	fieldCell(aBox, tColumnW, 2, 1, tY, S("GlowBarColorTexture"), "swatch");
	tY = tY + FIELD_H;

	local tSeparator = tY + SEPARATOR / 2;
	tY = tY + SEPARATOR;

	sliderCell(aBox, tColumnW, 1, 2, tY, S("PrioritySlider"));
	tY = tY + SLIDER_ROW + ROW_GAP;

	fieldCell(aBox, tColumnW, 1, 2, tY, S("SoundsButton"), "button");
	tY = tY + BUTTON_H;

	return tY + BOTTOM_PAD, { tSeparator };
end

-- Filter group: two per row; the hint about the "Match Any" conditions under
-- them when VuhDo writes one.
local function layoutFilter(aBox, aWidth)
	local tColumnW = columnWidth(aWidth, 2);
	local C = "ConditionsPanel";
	local tY = FIRST_ROW;

	fieldCell(aBox, tColumnW, 1, 1, tY, S("AurasCombo"), "combo", S("AurasLabel"));
	fieldCell(aBox, tColumnW, 2, 1, tY, S("PresetCombo"), "combo", S("PresetLabel"));
	tY = tY + CAPTIONED_H + ROW_GAP;

	fieldCell(aBox, tColumnW, 1, 1, tY, S(C .. "DurationCombo"), "combo", S(C .. "DurationLabel"));
	fieldCell(aBox, tColumnW, 2, 1, tY, S(C .. "ExcludeDispelCombo"), "combo", S(C .. "ExcludeDispelLabel"));
	tY = tY + CAPTIONED_H;

	local tSeparator = tY + SEPARATOR / 2;
	tY = tY + SEPARATOR;

	fieldCell(aBox, tColumnW, 1, 1, tY, S(C .. "ConditionsMatchAnyCombo"), "combo", S(C .. "ConditionsAnyLabel"));
	fieldCell(aBox, tColumnW, 2, 1, tY, S(C .. "ConditionsMatchAllCombo"), "combo", S(C .. "ConditionsAllLabel"));
	tY = tY + CAPTIONED_H + ROW_GAP;

	fieldCell(aBox, tColumnW, 1, 1, tY, S(C .. "ConditionsNeverShowCombo"), "combo", S(C .. "ConditionsNeverLabel"));
	-- Ignore List level with the drop-down beside it.
	fieldCell(aBox, tColumnW, 2, 1, tY + CAPTION_H + 2, S("IgnoreListButton"), "button");
	tY = tY + CAPTIONED_H;

	local tHint = S(C .. "ConditionsBranchHintLabel");
	local tHintText = tHint and _G[tHint:GetName() .. "Label"];

	if tHint then
		caption(tHint, aBox, cellX(tColumnW, 1) + 4, tY + 4, cellW(tColumnW, 2) - 4);

		if tHintText and (tHintText:GetText() or "") ~= "" then
			tY = tY + 4 + CAPTION_H;
		end
	end

	return tY + BOTTOM_PAD, { tSeparator };
end

-- A row of the entry list: icon, name, Spell / Bouquet (or "Empty"), then
-- Down, Up and Remove on the right.
local function layoutEntry(anEntry, anIndex, aChild, aWidth)
	local tName = anEntry:GetName();
	move(anEntry, aChild, 0, -(anIndex - 1) * ENTRY_H, aWidth, ENTRY_H);

	move(_G[tName .. "Icon"], anEntry, 4, 0, 18, 18, "LEFT", "LEFT");

	local tRemove, tUp, tDown = _G[tName .. "RemoveButton"], _G[tName .. "UpButton"], _G[tName .. "DownButton"];
	move(tRemove, anEntry, -4, 0, 20, 20, "RIGHT", "RIGHT");
	move(tUp, tRemove, -2, 0, 20, 20, "RIGHT", "LEFT");
	move(tDown, tUp, -2, 0, 20, 20, "RIGHT", "LEFT");

	for _, tSuffix in ipairs({ "SpellButton", "BouquetButton", "TypeLabel" }) do
		move(_G[tName .. tSuffix], tDown, -6, 0, ENTRY_BUTTON_W, 20, "RIGHT", "LEFT");
	end

	centreText(_G[tName .. "SpellButton"]);
	centreText(_G[tName .. "BouquetButton"]);

	local tTypeText = _G[tName .. "TypeLabelLabel"];

	if tTypeText then
		L.save(tTypeText, true, true);
		tTypeText:ClearAllPoints();
		tTypeText:SetPoint("CENTER", _G[tName .. "TypeLabel"], "CENTER", 0, 0);
		tTypeText:SetWidth(ENTRY_BUTTON_W);
		tTypeText:SetJustifyH("CENTER");
		L.moved(tTypeText);
	end

	-- The name gets the room up to the Spell / Bouquet button.
	local tValueWidth = aWidth - ENTRY_NAME_X - ENTRY_RIGHT_W;
	move(_G[tName .. "ValueLabel"], anEntry, ENTRY_NAME_X, 0, tValueWidth, 18, "LEFT", "LEFT");
	anchorLabel(_G[tName .. "ValueLabel"], tValueWidth);
end

-- List group: the entries fill the box down to the three rows that add entries.
local function layoutList(aBox, aWidth, aHeight)
	local tColumnW = columnWidth(aWidth, 2);
	local E = "ListEntriesPanel";
	local N = E .. "NewEntryPanel";
	local tListW = aWidth - CHECK_X - 12;
	local tAddY = aHeight - BOTTOM_PAD - 3 * FIELD_H - 2 * ROW_GAP;
	local tListH = tAddY - 8 - FIRST_ROW;

	local tScroll, tChild = S(E .. "EntryScroll"), S(E .. "EntryScrollEntryScrollChild");
	move(tScroll, aBox, CHECK_X, -FIRST_ROW, tListW, tListH);

	-- Room on the right for VuhDo's scroll bar.
	local tRowW = tListW - SCROLL_BAR_W;
	local tShown, tCnt = 0, 1;

	while _G["VuhDoAuraGroupEntry" .. tCnt] do
		local tEntry = _G["VuhDoAuraGroupEntry" .. tCnt];

		if tEntry:IsShown() and tEntry:GetParent() == tChild then
			tShown = tShown + 1;
			layoutEntry(tEntry, tShown, tChild, tRowW);
		end

		tCnt = tCnt + 1;
	end

	if tChild then
		L.save(tChild);
		tChild:SetSize(tRowW, math.max(1, tShown) * ENTRY_H);
		L.moved(tChild);
	end

	fieldCell(aBox, tColumnW, 1, 1, tAddY, S(N .. "NewSpellCombo"), "resizable");
	fieldCell(aBox, tColumnW, 2, 1, tAddY, S(N .. "AddSpellButton"), "button");
	fieldCell(aBox, tColumnW, 1, 1, tAddY + FIELD_H + ROW_GAP, S(N .. "NewBouquetCombo"), "resizable");
	fieldCell(aBox, tColumnW, 2, 1, tAddY + FIELD_H + ROW_GAP, S(N .. "AddBouquetButton"), "button");

	-- "Add Empty" under the other buttons, Strict Order on its left.
	checkCell(aBox, tColumnW, 1, 1, tAddY + 2 * (FIELD_H + ROW_GAP), S(E .. "StrictOrderCheckButton"), FIELD_H);
	fieldCell(aBox, tColumnW, 2, 1, tAddY + 2 * (FIELD_H + ROW_GAP), S(N .. "AddEmptyButton"), "button");
end

-- Width of the Auras box that keeps the longest name of the list on one line.
local function listBoxWidth()
	local tWidest, tCnt = 0, 1;

	while _G["VuhDoAuraGroupEntry" .. tCnt] do
		local tEntry = _G["VuhDoAuraGroupEntry" .. tCnt];
		local tText = _G[tEntry:GetName() .. "ValueLabelLabel"];

		if tEntry:IsShown() and tText then
			tWidest = math.max(tWidest, tText:GetStringWidth() or 0);
		end

		tCnt = tCnt + 1;
	end

	-- A little more, for the larger text Harbinger gives the window later.
	return math.ceil(tWidest) + 8 + ENTRY_NAME_X + ENTRY_RIGHT_W + SCROLL_BAR_W + CHECK_X + 12;
end

local function layoutGroups()
	if not L.isActive() or not L.isApplied() or not S("") then
		return;
	end

	-- Back (when Grupos was opened from another menu): on the left of the
	-- footer, like Back in the bouquet editor.
	L.footerLeft(F(GROUPS .. "BackButton"), 110, -11, true);

	local tTop = TOP + layoutGroupBox() + BOX_GAP;

	local tIsList = S("ListEntriesPanel") and S("ListEntriesPanel"):IsShown();
	local tColorW = colorBoxWidth();

	-- The colour box gives room to the list when its names need it.
	if tIsList then
		tColorW = math.max(COLOR_FLOOR_W, math.min(tColorW, BOX_W - BOX_GAP - listBoxWidth()));
	end

	local tAurasW = BOX_W - BOX_GAP - tColorW;
	local tAurasBox, tAurasTitle = ownBox("AurasBox", VUHDO_I18N_AURA_AURAS);
	local tColorBox, tColorTitle = ownBox("ColorBox", VUHDO_I18N_AURA_COLOR_TYPE);

	-- The colour type is the title of its box.
	L.hide(S("ColorTypeLabel"));

	local tColorH, tColorLines = layoutColorBox(tColorBox, tColorW);
	local tAurasH, tAurasLines = tColorH, { };

	if not tIsList then
		tAurasH, tAurasLines = layoutFilter(tAurasBox, tAurasW);
	end

	-- Both boxes as tall as the taller one, within the window; a list goes
	-- down to the bottom of the window, so more entries are seen.
	local tHeight = math.min(math.max(tColorH, tAurasH), MAX_BOTTOM - tTop);
	local tAurasHeight = tHeight;

	if tIsList then
		tAurasHeight = MAX_BOTTOM - tTop;
		layoutList(tAurasBox, tAurasW, tAurasHeight);
	end

	placeBox(tAurasBox, LEFT_X, tTop, tAurasW, tAurasHeight);
	placeBox(tColorBox, LEFT_X + tAurasW + BOX_GAP, tTop, tColorW, tHeight);
	L.decorateBox(tAurasBox, tAurasTitle, tAurasLines);
	L.decorateBox(tColorBox, tColorTitle, tColorLines);

	-- A line left over from the filter layout is hidden in the list layout.
	local tLeftOver = L.existingDecoration(tAurasBox, "separator1");

	if tLeftOver and #tAurasLines == 0 then
		tLeftOver:Hide();
	end
end



-- Dialogs -----------------------------------------------------------------------

-- Section heading in a dialog: a VuhDo label with a small green mark.
local function heading(aLabel, aRoot, aY)
	if not aLabel then
		return;
	end

	move(aLabel, aRoot, 20, -aY, 400, CAPTION_H);
	anchorLabel(aLabel, 400);

	local tMark = L.decoration(aLabel, "mark", function()
		return L.texture(aLabel, "ARTWORK", P["GREEN"]);
	end);
	tMark:ClearAllPoints();
	tMark:SetPoint("RIGHT", aLabel, "LEFT", -7, 0);
	tMark:SetSize(3, 10);
end

-- The dialogs cover the panels, like VuhDo's own (they sit on its panel).
local function placeDialog(aDialog)
	move(aDialog, F(GROUPS), LEFT_X, -TOP, BOX_W, MAX_BOTTOM - TOP);
end

local function okayButton(aButton, aRoot)
	move(aButton, aRoot, -12, 12, 96, BUTTON_H, "BOTTOMRIGHT", "BOTTOMRIGHT");
	centreText(aButton);
	styleButton(aButton, "primary");
end

-- Spell settings of a list entry: source, timer mode, colour / glow, the
-- display overrides and the sounds one under the other, VuhDo's preview of
-- the icon large on the right of the source.
local function layoutSpellSettings()
	local tDialog = F(GROUPS .. "SpellEntrySettingsFrame");
	local R = GROUPS .. "SpellEntrySettingsFrameRootPane";
	local tRoot = F(R);

	if not tDialog or not tRoot or not L.isActive() or not L.isApplied() then
		return;
	end

	local function RP(aSuffix) return _G[R .. aSuffix]; end

	placeDialog(tDialog);

	local tColumnW = columnWidth(BOX_W, 4);
	local tLines = { };
	local tY = FIRST_ROW + 2;

	heading(RP("SourceLabel"), tRoot, tY);
	move(RP("PreviewPanel"), tRoot, -20, -(FIRST_ROW + 2), 60, 60, "TOPRIGHT", "TOPRIGHT");
	tY = tY + CAPTION_H + 2;
	checkCell(tRoot, tColumnW, 1, 1, tY, RP("MineCheckButton"));
	checkCell(tRoot, tColumnW, 2, 1, tY, RP("OthersCheckButton"));
	checkCell(tRoot, tColumnW, 3, 1, tY, RP("NameMatchCheckButton"));
	tY = math.max(tY + CHECK_H, FIRST_ROW + 2 + 60);

	tLines[#tLines + 1] = tY + SEPARATOR / 2;
	tY = tY + SEPARATOR;

	heading(RP("DurationModeLabel"), tRoot, tY);
	tY = tY + CAPTION_H + 2;
	-- The bar level with the drop-down, its name and value in the heading's row.
	fieldCell(tRoot, tColumnW, 1, 2, tY + (CHECK_H - FIELD_H) / 2, RP("DurationModeCombo"), "combo");
	sliderCell(tRoot, tColumnW, 3, 2, tY - (SLIDER_ROW - SLIDER_H), RP("TimerThresholdSlider"));
	tY = tY + CHECK_H;

	tLines[#tLines + 1] = tY + SEPARATOR / 2;
	tY = tY + SEPARATOR;

	heading(RP("ColorLabel"), tRoot, tY);
	tY = tY + CAPTION_H + 4;
	checkCell(tRoot, tColumnW, 1, 1, tY, RP("ColorIconCheckButton"), FIELD_H);
	fieldCell(tRoot, tColumnW, 2, 1, tY, RP("ColorIconTexture"), "swatch");
	fieldCell(tRoot, tColumnW, 3, 1, tY, RP("GlowStyleCombo"), "combo");
	fieldCell(tRoot, tColumnW, 4, 1, tY, RP("GlowColorTexture"), "swatch");
	tY = tY + FIELD_H;

	tLines[#tLines + 1] = tY + SEPARATOR / 2;
	tY = tY + SEPARATOR;

	heading(RP("OverridesLabel"), tRoot, tY);
	L.decorateTriLegend(tRoot, { VUHDO_I18N_ON, VUHDO_I18N_DEFAULT, VUHDO_I18N_OFF }, 20, tY + CAPTION_H / 2);
	tY = tY + CAPTION_H + 2;

	for tRow, tSuffixes in ipairs({ { "ShowTimerTriState", "ShowStacksTriState", "ShowClockTriState" }, { "ColorOnPandemicTriState", "FlashOnPandemicTriState" } }) do
		for tColumn, tSuffix in ipairs(tSuffixes) do
			local tTri = RP(tSuffix);

			if tTri then
				move(tTri, tRoot, cellX(tColumnW, tColumn), -tY, cellW(tColumnW, 1), CHECK_H);
				L.decorateTriState(tTri);
			end
		end

		tY = tY + CHECK_H + (tRow == 1 and 2 or 0);
	end

	-- The pandemic colour beside the two pandemic options.
	fieldCell(tRoot, tColumnW, 3, 1, tY - CHECK_H + (CHECK_H - SWATCH_H) / 2, RP("PandemicColorTexture"), "swatch");

	tLines[#tLines + 1] = tY + SEPARATOR / 2;
	tY = tY + SEPARATOR;

	heading(RP("SoundsLabel"), tRoot, tY);
	tY = tY + CAPTION_H + 4;
	local tThirdW = columnWidth(BOX_W, 3);

	for tColumn, tSuffix in ipairs({ "SoundAdded", "SoundStacks", "SoundRemoved" }) do
		fieldCell(tRoot, tThirdW, tColumn, 1, tY, RP(tSuffix .. "Combo"), "resizable", RP(tSuffix .. "Label"));
	end

	okayButton(RP("OkayButton"), tRoot);
	L.decorateBox(tRoot, R .. "TitleLabelLabel", tLines);

	if ns.dialogs then
		ns.dialogs.decorate(tDialog);
	end
end

-- Sounds of a group: its three sounds and the channel two a row, the
-- throttle across under them; a small dialog in the middle of the tab.
local SOUNDS_W, SOUNDS_H = 440, 234;

local function layoutSounds()
	local tDialog = F(GROUPS .. "SoundSettingsFrame");
	local R = GROUPS .. "SoundSettingsFrameRootPane";
	local tRoot = F(R);

	if not tDialog or not tRoot or not L.isActive() or not L.isApplied() then
		return;
	end

	move(tDialog, F(GROUPS), 0, 0, SOUNDS_W, SOUNDS_H, "CENTER", "CENTER");

	local tColumnW = columnWidth(SOUNDS_W, 2);
	local tY = FIRST_ROW + 2;
	fieldCell(tRoot, tColumnW, 1, 1, tY, F(R .. "SoundAddedCombo"), "resizable", F(R .. "SoundAddedLabel"));
	fieldCell(tRoot, tColumnW, 2, 1, tY, F(R .. "SoundStacksCombo"), "resizable", F(R .. "SoundStacksLabel"));
	tY = tY + CAPTIONED_H + ROW_GAP;
	fieldCell(tRoot, tColumnW, 1, 1, tY, F(R .. "SoundRemovedCombo"), "resizable", F(R .. "SoundRemovedLabel"));
	fieldCell(tRoot, tColumnW, 2, 1, tY, F(R .. "ChannelCombo"), "combo", F(R .. "ChannelLabel"));
	tY = tY + CAPTIONED_H + ROW_GAP;
	sliderCell(tRoot, tColumnW, 1, 2, tY, F(R .. "ThrottleSlider"));

	okayButton(F(R .. "OkayButton"), tRoot);
	L.decorateBox(tRoot, R .. "TitleLabelLabel");

	if ns.dialogs then
		ns.dialogs.decorate(tDialog);
	end
end

-- Ignore list of a filter group: the spell drop-down, Save and Delete in a
-- row, Okay at the bottom right.
local function layoutGroupIgnoreList()
	local tDialog = F(GROUPS .. "IgnoreListSettingsFrame");
	local R = GROUPS .. "IgnoreListSettingsFrameRootPane";
	local tRoot = F(R);

	if not tDialog or not tRoot or not L.isActive() or not L.isApplied() then
		return;
	end

	placeDialog(tDialog);

	local tColumnW = columnWidth(BOX_W, 4);
	fieldCell(tRoot, tColumnW, 1, 2, FIRST_ROW + 6, F(R .. "IgnoreCombo"), "editCombo");
	fieldCell(tRoot, tColumnW, 3, 1, FIRST_ROW + 6, F(R .. "IgnoreAddButton"), "button");
	fieldCell(tRoot, tColumnW, 4, 1, FIRST_ROW + 6, F(R .. "IgnoreDeleteButton"), "button");
	styleButton(F(R .. "IgnoreDeleteButton"), "danger");

	okayButton(F(R .. "OkayButton"), tRoot);
	L.decorateBox(tRoot, R .. "IgnoreLabelLabel");

	if ns.dialogs then
		ns.dialogs.decorate(tDialog);
	end
end



-- Ignore --------------------------------------------------------------------------

local function layoutIgnore()
	local IP = IGNORE .. "IgnorePanel";
	local tBox = F(IP);

	if not tBox or not L.isActive() or not L.isApplied() then
		return;
	end

	local function I(aSuffix) return _G[IP .. aSuffix]; end

	local tColumnW = columnWidth(BOX_W, 4);
	local tY = FIRST_ROW + 2;

	fieldCell(tBox, tColumnW, 1, 1, tY, I("IgnoreComboBox"), "editCombo");
	buttonsIn(tBox, { I("SaveButton"), I("DeleteButton"), I("ExportButton"), I("ImportButton") },
		cellX(tColumnW, 2) + 4, tY, cellW(tColumnW, 3) - 4);
	styleButton(I("DeleteButton"), "danger");
	tY = tY + FIELD_H;

	local tSeparator = tY + SEPARATOR / 2;
	tY = tY + SEPARATOR;

	-- The modifier key's name on one line and a little larger: drawn by
	-- Harbinger with VuhDo's text, VuhDo's own label hidden.
	local tLabel = I("ModifierLabel");
	local tText = tLabel and _G[tLabel:GetName() .. "Label"];
	local tCaption = L.decoration(tBox, "modifierCaption", function()
		local tFontString = tBox:CreateFontString(nil, "OVERLAY");
		L.setFont(tFontString, 13);
		tFontString:SetTextColor(unpack(P["TEXT"]));
		tFontString:SetJustifyH("LEFT");
		return tFontString;
	end);

	tCaption:SetText(((tText and tText:GetText()) or VUHDO_I18N_BLACKLIST_KEY_MODIFIES or ""):gsub("%s*\n%s*", " "));
	tCaption:ClearAllPoints();
	tCaption:SetPoint("TOPLEFT", tBox, "TOPLEFT", cellX(tColumnW, 1) + 4, -tY);
	tCaption:SetWidth(cellW(tColumnW, 4) - 4);
	L.hide(tLabel);
	tY = tY + CAPTION_H + 4;

	fieldCell(tBox, tColumnW, 1, 2, tY, I("ModifierComboBox"), "combo");
	tY = tY + FIELD_H;

	placeBox(tBox, LEFT_X, TOP, BOX_W, tY + BOTTOM_PAD, F(IGNORE));
	L.decorateBox(tBox, IP .. "IgnoreLabelLabel", { tSeparator });

	if ns.dialogs then
		ns.dialogs.layout(F(IGNORE .. "ExportFrame"));
		ns.dialogs.layout(F(IGNORE .. "ImportFrame"));
	end
end



-- Everything ------------------------------------------------------------------

local function layoutAuras()
	if not L.isActive() or not L.isApplied() then
		return;
	end

	layoutGroups();
	layoutSpellSettings();
	layoutSounds();
	layoutGroupIgnoreList();
	layoutIgnore();
end

table.insert(ns.layouts, layoutAuras);

for _, tName in ipairs({ GROUPS, IGNORE }) do
	if _G[tName] then
		_G[tName]:HookScript("OnShow", function()
			layoutAuras();
			C_Timer.After(0, layoutAuras);
		end);
	end
end

-- VuhDo shows other controls (and places the colour type again) whenever the
-- panel or the entry list is refreshed, and writes the conditions hint.
for _, tFunction in ipairs({ "VUHDO_auraGroupsRefreshRightPanel", "VUHDO_auraGroupsRefreshListEntries",
		"VUHDO_auraGroupsUpdateBranchHintLabel" }) do
	if _G[tFunction] then
		hooksecurefunc(tFunction, layoutGroups);
	end
end

-- Dialogs: laid out and the window dimmed while they are open.
for tName, tLayout in pairs({ [GROUPS .. "SpellEntrySettingsFrame"] = layoutSpellSettings,
		[GROUPS .. "SoundSettingsFrame"] = layoutSounds,
		[GROUPS .. "IgnoreListSettingsFrame"] = layoutGroupIgnoreList,
		[IGNORE .. "ExportFrame"] = layoutIgnore, [IGNORE .. "ImportFrame"] = layoutIgnore }) do
	local tDialog = _G[tName];

	if tDialog then
		tDialog:HookScript("OnShow", function(self)
			tLayout();

			if ns.dialogs then
				ns.dialogs.showDim(self);
			end
		end);

		if ns.dialogs then
			tDialog:HookScript("OnHide", ns.dialogs.hideDim);
		end
	end
end
