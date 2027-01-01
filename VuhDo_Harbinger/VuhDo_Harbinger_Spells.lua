-- Harbinger layout of the Hechizos sub-tabs.
--
-- Ratón (mouse buttons, wheel, modifiers):
--   left column:  the modifier radios ("Ninguna" on top, then VuhDo's two
--                 columns downwards, each with its full name: "Alt+Ctrl"),
--                 and under them the mouse wheel fields;
--   right column: the key table, one row per mouse button with its name on
--                 the left and the spell field on the right; under it VuhDo's
--                 help text with the command words in green.
--
-- Hostil: the same as Ratón (VuhDo's five fixed buttons instead of the list),
-- and VuhDo's "[HOSTIL]" as a red banner with a pulsing glow, centred in the
-- room under the wheel box, so it is clear these keys act on enemies.
--
-- Varios: Auto Trigger, Activar qué..., Lanzamiento inteligente and Varios
-- one under the other, options side by side on a shared four-column grid.
--
-- Teclas globales: VuhDo's advice under the title and the 16 numbered fields
-- in two columns.
--
-- Teclas locales (VuhDo's own key bindings): one box across the window with
-- the column titles, the list of assignments (name field, "Edit..." for
-- custom macros, the key) and Add / Remove / Clear binding, VuhDo's message
-- under them. Its macro editor, which replaces the list, gets the same box.
--
-- As everywhere else, VuhDo's frames are only moved and resized, and the few
-- texts changed here get their original back when another skin is chosen.

local _, ns = ...;
local L = ns.L;

if not L then
	return;
end

local P = ns.palette;
local MOUSE, HOSTILE = "VuhDoNewOptionsSpellMouse", "VuhDoNewOptionsSpellHostile";
local M = MOUSE;  -- the sub-tab being laid out: Ratón and Hostil share the code
local RED = P["RED"];
local move, anchorLabel, placeField = L.move, L.anchorLabel, L.placeField;
local setText, textOf = L.setText, L.textOf;

-- Geometry in the units of the General sub-tabs: 648 x 455, boxes 12 from the edges.
local LEFT_X, TOP, BOX_GAP, RIGHT_EDGE, MAX_BOTTOM = 12, 12, 12, 636, 443;
local CHECK_X, CHECK_W, CHECK_H = 13, 32, 32;  -- a radio's frame, its name starts CHECK_W in
local FIRST_ROW, GROUP_ROW = 32, 78;           -- as in the General boxes (line at 71)
local SEPARATOR_Y = 71;
local COLUMN_GAP, MIN_LEFT_W = 12, 220;
local FIELD_H, WHEEL_ROW, WHEEL_TOP = 20, 26, 34;
local KEY_ROW, SCROLL_TOP, SCROLL_PAD = 22, 30, 1;
local ADVICE_LINE, ADVICE_GAP, BOTTOM_PAD = 12, 4, 6;

-- VuhDo's two columns of radios, top to bottom, and the label each sits under.
local NONE = "NoneRadioButton";
local COLUMNS = {
	{ { "AltRadioButton", "AltLabel" }, { "AltCtrlRadioButton", "AltLabel" },
	  { "AltShiftRadioButton", "AltLabel" }, { "AltStrgShiftRadioButton", "AltLabel" } },
	{ { "StrgRadioButton", "StrgLabel" }, { "StrgShiftRadioButton", "StrgLabel" },
	  { "ShiftRadioButton", "ShiftLabel" } },
};

local layoutLocalKeys, layoutMacroEditor, layoutGlobalKeys, layoutFire;



local function F(aSuffix)
	return _G[M .. aSuffix];
end

local function widestText(aFontStrings)
	local tWidth = 0;

	for _, tText in ipairs(aFontStrings) do
		tWidth = math.max(tWidth, tText:GetStringWidth() or 0);
	end

	return math.ceil(tWidth);
end



-- Modifiers ---------------------------------------------------------------------

local function radioLabel(aSuffix)
	return F("ModifierPanel" .. aSuffix .. "Label");
end

-- "Alt" + "+Ctrl": the label above the radio and the radio's own text.
local function fullName(aSuffix, aGroupSuffix)
	local tOwn = textOf(radioLabel(aSuffix));
	local tGroup = aGroupSuffix and textOf(F("ModifierPanel" .. aGroupSuffix .. "Label")) or "";

	return tGroup .. tOwn;
end

local function layoutModifiers()
	local tBox = F("ModifierPanel");

	if not tBox then
		return 0, 0;
	end

	-- Names first, so the columns can be measured.
	for _, tColumn in ipairs(COLUMNS) do
		for _, tEntry in ipairs(tColumn) do
			setText(radioLabel(tEntry[1]), fullName(tEntry[1], tEntry[2]));
		end
	end

	for _, tGroup in ipairs({ "AltLabel", "StrgLabel", "ShiftLabel" }) do
		L.hide(F("ModifierPanel" .. tGroup));
	end

	local tWidths = { };

	for tCnt, tColumn in ipairs(COLUMNS) do
		local tTexts = { };

		for _, tEntry in ipairs(tColumn) do
			tTexts[#tTexts + 1] = radioLabel(tEntry[1]);
		end

		tWidths[tCnt] = widestText(tTexts) + 8;
	end

	local tNoneText = radioLabel(NONE);
	local tColumnX = { CHECK_X, CHECK_X + CHECK_W + tWidths[1] + COLUMN_GAP };
	local tWidth = math.max(MIN_LEFT_W, tColumnX[2] + CHECK_W + tWidths[2] + 8,
		CHECK_X + CHECK_W + widestText({ tNoneText }) + 16);

	local tNone = F("ModifierPanel" .. NONE);
	move(tNone, tBox, CHECK_X, -FIRST_ROW, tWidth - CHECK_X - 8, CHECK_H);
	L.placeCheckText(tNone, tWidth - CHECK_X - CHECK_W - 12);

	local tRows = 0;

	for tCnt, tColumn in ipairs(COLUMNS) do
		for tRow, tEntry in ipairs(tColumn) do
			local tRadio = F("ModifierPanel" .. tEntry[1]);
			move(tRadio, tBox, tColumnX[tCnt], -(GROUP_ROW + (tRow - 1) * CHECK_H), CHECK_W + tWidths[tCnt], CHECK_H);
			L.placeCheckText(tRadio, tWidths[tCnt]);
		end

		tRows = math.max(tRows, #tColumn);
	end

	local tHeight = GROUP_ROW + tRows * CHECK_H + BOTTOM_PAD;
	move(tBox, F(""), LEFT_X, -TOP, tWidth, tHeight);
	L.decorateBox(tBox, M .. "ModifierPanelTitleLabelLabel", { SEPARATOR_Y });

	return tWidth, tHeight;
end

-- The modifier the key table edits, as a green tag at the right of its title.
local function updateModifierTag()
	local tTag = F("KeyPanel") and L.existingDecoration(F("KeyPanel"), "modifier");

	if not tTag or not L.isActive() then
		return;
	end

	local tName = "";
	local tSuffixes = { NONE };

	for _, tColumn in ipairs(COLUMNS) do
		for _, tEntry in ipairs(tColumn) do
			tSuffixes[#tSuffixes + 1] = tEntry[1];
		end
	end

	for _, tSuffix in ipairs(tSuffixes) do
		local tRadio = F("ModifierPanel" .. tSuffix);

		if tRadio and tRadio:GetChecked() and radioLabel(tSuffix) then
			tName = radioLabel(tSuffix):GetText() or "";
		end
	end

	tTag["text"]:SetText(tName);
	tTag:SetWidth((tTag["text"]:GetStringWidth() or 0) + 14);
	tTag:SetShown(tName ~= "");
end

local function decorateModifierTag(aBox)
	L.decoration(aBox, "modifier", function()
		local tTag = CreateFrame("Frame", nil, aBox, "BackdropTemplate");
		tTag:SetHeight(16);
		tTag:SetPoint("RIGHT", aBox, "TOPRIGHT", -10, -14);
		tTag:SetBackdrop({ ["bgFile"] = L.WHITE, ["edgeFile"] = L.WHITE, ["edgeSize"] = 1 });
		tTag:SetBackdropColor(P["GREEN"][1], P["GREEN"][2], P["GREEN"][3], 0.06);
		tTag:SetBackdropBorderColor(P["GREEN"][1], P["GREEN"][2], P["GREEN"][3], 0.4);

		tTag["text"] = tTag:CreateFontString(nil, "OVERLAY");
		L.setFont(tTag["text"], 10, "data");
		tTag["text"]:SetTextColor(unpack(P["GREEN"]));
		tTag["text"]:SetPoint("CENTER", tTag, "CENTER", 0, 0);

		return tTag;
	end);

	updateModifierTag();
end



-- Mouse wheel -----------------------------------------------------------------

local function layoutWheel(aTop, aWidth)
	local tBox = F("WheelPanel");

	if not tBox then
		return aTop;
	end

	local tRows = { { "UpLabel", "Up1EditBox" }, { "DownLabel", "Down2EditBox" } };
	local tTexts = { };

	for _, tRow in ipairs(tRows) do
		tTexts[#tTexts + 1] = F("WheelPanel" .. tRow[1] .. "Label");
	end

	local tLabelW = widestText(tTexts) + 12;

	for tCnt, tRow in ipairs(tRows) do
		local tY = -(WHEEL_TOP + (tCnt - 1) * WHEEL_ROW);
		local tLabel = F("WheelPanel" .. tRow[1]);
		move(tLabel, tBox, 14, tY, tLabelW, FIELD_H);
		anchorLabel(tLabel, tLabelW);
		placeField(F("WheelPanel" .. tRow[2]), tBox, 14 + tLabelW, tY, aWidth - 14 - tLabelW - 12);
	end

	move(tBox, F(""), LEFT_X, -aTop, aWidth, WHEEL_TOP + #tRows * WHEEL_ROW + BOTTOM_PAD);
	L.decorateBox(tBox, M .. "WheelPanelTitleLabelLabel");

	return aTop + WHEEL_TOP + #tRows * WHEEL_ROW + BOTTOM_PAD;
end



-- Key table and its help --------------------------------------------------------

-- Command words (VUHDO_SPELL_KEY_*, only in the list line: elsewhere "target"
-- can be an ordinary word) and the quoted macro word in green.
local GREEN_CODE = ns.GREEN_CODE;
local COMMANDS = { };

for _, tName in ipairs({ "ASSIST", "FOCUS", "MENU", "TELL", "TARGET", "DROPDOWN", "EXTRAACTIONBUTTON", "MOUSELOOK", "PING" }) do
	if _G["VUHDO_SPELL_KEY_" .. tName] then
		COMMANDS[_G["VUHDO_SPELL_KEY_" .. tName]] = true;
	end
end

local function highlightCommands(aText, anIsList)
	if anIsList then
		aText = aText:gsub("%a+", function(aWord)
			return COMMANDS[aWord] and (GREEN_CODE .. aWord .. "|r") or aWord;
		end);
	end

	-- "vuhdo", also between typographic quotes
	aText = aText:gsub("\"(%a+)\"", GREEN_CODE .. "%1|r");

	return (aText:gsub("\226\128[\156\157](%a+)\226\128[\156\157]", GREEN_CODE .. "%1|r"));
end

local function keyRows()
	local tRows = { };
	local tChild = F("KeyPanelScrollPanelChild");

	for tCnt = 1, VUHDO_NUM_MOUSE_BUTTONS or 16 do
		local tRow = tChild and _G[tChild:GetName() .. "E" .. tCnt];

		if not tRow then
			break;
		end

		tRows[tCnt] = tRow;
	end

	return tRows;
end

-- Hostil: VuhDo's five fixed buttons, each a name and a field in the box.
local HOSTILE_KEYS = { { "LeftLabel", "Left1EditBox" }, { "RightLabel", "Right2EditBox" }, { "MiddleLabel", "Middle3EditBox" },
	{ "Button4Label", "Button4EditBox" }, { "Button5Label", "Button5EditBox" } };
local HOSTILE_ADVICE = { "AdviceLabel1", "AdiceLabel2", "AdviceLabel3" };  -- VuhDo's own spelling

local function layoutFixedKeys(aBox, aWidth)
	local tTexts = { };

	for _, tRow in ipairs(HOSTILE_KEYS) do
		tTexts[#tTexts + 1] = F("KeyPanel" .. tRow[1] .. "Label");
	end

	local tLabelW = widestText(tTexts) + 12;

	for tCnt, tRow in ipairs(HOSTILE_KEYS) do
		local tY = -(WHEEL_TOP + (tCnt - 1) * WHEEL_ROW);
		local tLabel = F("KeyPanel" .. tRow[1]);
		move(tLabel, aBox, 14, tY, tLabelW, FIELD_H);
		anchorLabel(tLabel, tLabelW);
		placeField(F("KeyPanel" .. tRow[2]), aBox, 14 + tLabelW, tY, aWidth - 14 - tLabelW - 12);
	end

	return WHEEL_TOP + #HOSTILE_KEYS * WHEEL_ROW - (WHEEL_ROW - FIELD_H);
end

local function layoutKeys(aX)
	local tBox, tScroll, tChild = F("KeyPanel"), F("KeyPanelScrollPanel"), F("KeyPanelScrollPanelChild");
	local tWidth = RIGHT_EDGE - aX;

	if tBox and not tScroll then
		-- Hostil: five fixed rows, then the advice.
		local tY = layoutFixedKeys(tBox, tWidth) + ADVICE_GAP + 4;

		for tCnt, tSuffix in ipairs(HOSTILE_ADVICE) do
			local tAdvice = F("KeyPanel" .. tSuffix);

			if tAdvice then
				move(tAdvice, tBox, 14, -(tY + (tCnt - 1) * ADVICE_LINE), tWidth - 28, ADVICE_LINE);
				anchorLabel(tAdvice, tWidth - 28);

				local tText = _G[tAdvice:GetName() .. "Label"];
				setText(tText, highlightCommands(textOf(tText), tCnt == 1));
			end
		end

		local tHeight = tY + 3 * ADVICE_LINE + BOTTOM_PAD;
		move(tBox, F(""), aX, -TOP, tWidth, tHeight);
		L.decorateBox(tBox, M .. "KeyPanelTitleLabelLabel");
		decorateModifierTag(tBox);

		return TOP + tHeight;
	end

	if not tBox or not tScroll or not tChild then
		return;
	end

	local tRows = keyRows();
	local tAdviceH = 3 * ADVICE_LINE;
	local tContentH = #tRows * KEY_ROW + 2 * SCROLL_PAD;
	local tRoom = MAX_BOTTOM - TOP - SCROLL_TOP - ADVICE_GAP - tAdviceH - BOTTOM_PAD;
	local tScrollH = math.min(tContentH, tRoom);
	local tScrolls = tContentH > tRoom;

	move(tScroll, tBox, 6, -SCROLL_TOP, tWidth - 12, tScrollH);

	local tBar = F("KeyPanelScrollPanelScrollBar");

	if tBar and not tScrolls then
		L.hide(tBar);
	end

	local tRowW = tWidth - 12 - (tScrolls and 22 or 6) - 6;
	local tTexts = { };

	for _, tRow in ipairs(tRows) do
		tTexts[#tTexts + 1] = _G[tRow:GetName() .. "LabelLabel"];
	end

	local tLabelW = widestText(tTexts) + 12;
	move(tChild, tScroll, 0, 0, tRowW + 6, tContentH);

	for tCnt, tRow in ipairs(tRows) do
		move(tRow, tChild, 6, -(SCROLL_PAD + (tCnt - 1) * KEY_ROW), tRowW, KEY_ROW);

		local tLabel = _G[tRow:GetName() .. "Label"];
		move(tLabel, tRow, 2, 0, tLabelW, KEY_ROW, "LEFT");
		anchorLabel(tLabel, tLabelW);
		placeField(_G[tRow:GetName() .. "EditBox"], tRow, tLabelW, -(KEY_ROW - FIELD_H) / 2, tRowW - tLabelW);
	end

	local tY = SCROLL_TOP + tScrollH + ADVICE_GAP;

	for tCnt = 1, 3 do
		local tAdvice = F("KeyPanelAdviceLabel" .. tCnt);

		if tAdvice then
			move(tAdvice, tBox, 14, -(tY + (tCnt - 1) * ADVICE_LINE), tWidth - 28, ADVICE_LINE);
			anchorLabel(tAdvice, tWidth - 28);

			local tText = _G[tAdvice:GetName() .. "Label"];
			setText(tText, highlightCommands(textOf(tText), tCnt == 2));
		end
	end

	move(tBox, F(""), aX, -TOP, tWidth, tY + tAdviceH + BOTTOM_PAD);
	L.decorateBox(tBox, M .. "KeyPanelTitleLabelLabel");
	decorateModifierTag(tBox);

	return TOP + tY + tAdviceH + BOTTOM_PAD;
end

-- "[HOSTIL]": VuhDo's text, large and red in a red frame whose glow pulses
-- slowly, on its own: centred across the window, and between the bottom of the
-- wheel box and the bottom of the window. VuhDo's own label is hidden meanwhile.
local WINDOW_W, WINDOW_H = 648, 455;
local BANNER_H, BANNER_PAD = 60, 48;

local function layoutHostileBanner(aTop)
	local tSub, tVuhDo = F(""), F("HostileLabel");
	local tText = tVuhDo and _G[tVuhDo:GetName() .. "Label"];

	if not tSub or not tText then
		return;
	end

	L.hide(tVuhDo);

	local tBanner = L.decoration(tSub, "hostileBanner", function()
		local tFrame = CreateFrame("Frame", nil, tSub, "BackdropTemplate");
		tFrame:SetBackdrop({ ["bgFile"] = L.WHITE, ["edgeFile"] = L.WHITE, ["edgeSize"] = 1 });
		tFrame:SetBackdropColor(RED[1], RED[2], RED[3], 0.08);
		tFrame:SetBackdropBorderColor(RED[1], RED[2], RED[3], 0.7);

		tFrame["label"] = tFrame:CreateFontString(nil, "OVERLAY");
		L.setFont(tFrame["label"], 24, "brand");
		tFrame["label"]:SetTextColor(unpack(RED));
		tFrame["label"]:SetPoint("CENTER", tFrame, "CENTER", 0, 0);

		-- Only the edge pulses: a bright line on the border and a softer one
		-- outside it, in a frame of their own whose alpha rises and falls. The
		-- inside keeps its faint fill, so the text always reads.
		local tHalo = CreateFrame("Frame", nil, tFrame);
		tHalo:SetPoint("TOPLEFT", tFrame, "TOPLEFT", -4, 4);
		tHalo:SetPoint("BOTTOMRIGHT", tFrame, "BOTTOMRIGHT", 4, -4);
		tHalo:SetFrameLevel(tFrame:GetFrameLevel() + 1);

		for _, tEdge in ipairs({ { 4, 0, 2, 0.9 }, { 0, 0, 4, 0.3 } }) do
			local tInset, tColor = tEdge[1], { RED[1], RED[2], RED[3], tEdge[4] };
			local tTop, tBottom = L.texture(tHalo, "ARTWORK", tColor), L.texture(tHalo, "ARTWORK", tColor);
			local tLeft, tRight = L.texture(tHalo, "ARTWORK", tColor), L.texture(tHalo, "ARTWORK", tColor);
			tTop:SetPoint("TOPLEFT", tHalo, "TOPLEFT", tInset, -tInset);
			tTop:SetPoint("TOPRIGHT", tHalo, "TOPRIGHT", -tInset, -tInset);
			tTop:SetHeight(tEdge[3]);
			tBottom:SetPoint("BOTTOMLEFT", tHalo, "BOTTOMLEFT", tInset, tInset);
			tBottom:SetPoint("BOTTOMRIGHT", tHalo, "BOTTOMRIGHT", -tInset, tInset);
			tBottom:SetHeight(tEdge[3]);
			tLeft:SetPoint("TOPLEFT", tTop, "BOTTOMLEFT", 0, 0);
			tLeft:SetPoint("BOTTOMLEFT", tBottom, "TOPLEFT", 0, 0);
			tLeft:SetWidth(tEdge[3]);
			tRight:SetPoint("TOPRIGHT", tTop, "BOTTOMRIGHT", 0, 0);
			tRight:SetPoint("BOTTOMRIGHT", tBottom, "TOPRIGHT", 0, 0);
			tRight:SetWidth(tEdge[3]);
		end

		if tHalo.CreateAnimationGroup then
			local tPulse = tHalo:CreateAnimationGroup();
			tPulse:SetLooping("BOUNCE");

			local tFade = tPulse:CreateAnimation("Alpha");
			tFade:SetFromAlpha(1);
			tFade:SetToAlpha(0.1);
			tFade:SetDuration(0.9);
			tFade:SetSmoothing("IN_OUT");
			tFrame["pulse"] = tPulse;
		end

		return tFrame;
	end);

	tBanner["label"]:SetText(textOf(tText));
	tBanner:ClearAllPoints();
	tBanner:SetPoint("CENTER", tSub, "TOPLEFT", WINDOW_W / 2, -(aTop + WINDOW_H) / 2);
	tBanner:SetSize(math.ceil(tBanner["label"]:GetStringWidth() or 0) + 2 * BANNER_PAD, BANNER_H);

	if tBanner["pulse"] and not tBanner["pulse"]:IsPlaying() then
		tBanner["pulse"]:Play();
	end
end



-- Teclas locales ----------------------------------------------------------------

local LK = "VuhDoNewOptionsSpellKeysLocal";
local LK_ROW, LK_LIST_TOP, LK_MIN_ROWS = 36, 50, 4;
local LK_FIELD_X, LK_GAP, LK_EDIT_W, LK_KEY_W = 10, 8, 70, 180;
local LK_BUTTON_W, LK_BUTTON_H = 130, 24;
local BOX_W = RIGHT_EDGE - LEFT_X;

local function LKF(aSuffix)
	return _G[LK .. aSuffix];
end

-- Buttons of equal width, centred in a row of the box.
local function buttonRow(aBox, aButtons, aY)
	local tShown = { };

	for _, tButton in ipairs(aButtons) do
		if tButton and tButton:IsShown() then
			tShown[#tShown + 1] = tButton;
		end
	end

	local tX = math.floor((BOX_W - #tShown * LK_BUTTON_W - (#tShown - 1) * LK_GAP) / 2);

	for tCnt, tButton in ipairs(tShown) do
		move(tButton, aBox, tX + (tCnt - 1) * (LK_BUTTON_W + LK_GAP), -aY, LK_BUTTON_W, LK_BUTTON_H);
	end
end

-- A line of VuhDo's messages or help, centred in the box.
local function placeHint(aLabel, aBox, aY, aLines)
	if not aLabel then
		return;
	end

	move(aLabel, aBox, 14, -aY, BOX_W - 28, aLines * ADVICE_LINE);

	local tText = _G[aLabel:GetName() .. "Label"];

	if tText then
		L.save(tText, true, true);
		tText:ClearAllPoints();
		tText:SetPoint("TOP", aLabel, "TOP", 0, 0);
		tText:SetWidth(BOX_W - 28);
		tText:SetJustifyH("CENTER");
		L.moved(tText);
	end
end

local function localKeyRows()
	local tRows, tCnt = { }, 1;
	local tChild = LKF("PanelScrollPanelChild");

	while tChild and _G[tChild:GetName() .. "E" .. tCnt] do
		local tRow = _G[tChild:GetName() .. "E" .. tCnt];

		if tRow:IsShown() then
			tRows[#tRows + 1] = tRow;
		end

		tCnt = tCnt + 1;
	end

	return tRows;
end

layoutLocalKeys = function()
	local tBox, tScroll, tChild = LKF("Panel"), LKF("PanelScrollPanel"), LKF("PanelScrollPanelChild");

	if not tBox or not tScroll or not tChild or not ns.buttons then
		return;
	end

	-- The list grows with the rows (at least LK_MIN_ROWS high) until the box
	-- reaches the bottom of the window; then it scrolls.
	local tRows = localKeyRows();
	local tBelow = 10 + LK_BUTTON_H + 6 + ADVICE_LINE + BOTTOM_PAD;
	local tContentH = #tRows * (LK_ROW - 1) + 1;
	local tWanted = math.max(#tRows, LK_MIN_ROWS) * (LK_ROW - 1) + 1;
	local tListH = math.min(tWanted, MAX_BOTTOM - TOP - LK_LIST_TOP - tBelow);
	local tScrolls = tContentH > tListH;
	local tListW = BOX_W - 12;

	move(tScroll, tBox, 6, -LK_LIST_TOP, tListW, tListH);

	local tBar = LKF("PanelScrollPanelScrollBar");

	if tBar then
		if tScrolls then
			tBar:Show();
		else
			L.hide(tBar);
		end
	end

	-- Rows overlap by one, so their borders make single lines between them.
	local tRowW = tListW - (tScrolls and 22 or 0) - 10;
	local tKeyX = tRowW - LK_GAP - LK_KEY_W;
	local tEditX = tKeyX - LK_GAP - LK_EDIT_W;
	local tFieldW = tEditX - LK_GAP - LK_FIELD_X;
	move(tChild, tScroll, 0, 0, tRowW + 5, tContentH);

	for tCnt, tRow in ipairs(tRows) do
		local tName = tRow:GetName();
		move(tRow, tChild, 5, -((tCnt - 1) * (LK_ROW - 1)), tRowW, LK_ROW);
		placeField(_G[tName .. "EditBox"], tRow, LK_FIELD_X, -(LK_ROW - FIELD_H) / 2, tFieldW);

		-- "Edit..." keeps its place even while VuhDo hides it, so the keys line up.
		local tEdit = _G[tName .. "EditButton"];

		if tEdit then
			move(tEdit, tRow, tEditX, -(LK_ROW - LK_BUTTON_H) / 2, LK_EDIT_W, LK_BUTTON_H);
			L.centreText(tEdit);
		end

		local tKey = _G[tName .. "Assignment1Button"];

		if tKey then
			move(tKey, tRow, tKeyX, -(LK_ROW - LK_BUTTON_H) / 2, LK_KEY_W, LK_BUTTON_H);
			L.centreText(tKey);
		end

		L.listMark(tRow);
	end

	-- Column titles over the name field and over the keys.
	local tNameLabel, tAssignLabel = LKF("PanelNameLabel"), LKF("PanelAssignLabel");

	if tNameLabel then
		move(tNameLabel, tBox, 6 + 5 + LK_FIELD_X, -32, tFieldW, ADVICE_LINE + 4);
		anchorLabel(tNameLabel, tFieldW);

		local tText = _G[tNameLabel:GetName() .. "Label"];
		setText(tText, highlightCommands(textOf(tText), true));
	end

	if tAssignLabel then
		move(tAssignLabel, tBox, 6 + 5 + tKeyX, -32, LK_KEY_W, ADVICE_LINE + 4);
		anchorLabel(tAssignLabel, LK_KEY_W);

		local tText = _G[tAssignLabel:GetName() .. "Label"];

		if tText then
			tText:SetJustifyH("CENTER");
		end
	end

	local tY = LK_LIST_TOP + tListH + 10;
	local tAdd, tRemove, tClear = LKF("PanelAddButton"), LKF("PanelRemoveButton"), LKF("PanelClearBindingButton");

	if tClear then
		L.oneLineButton(tClear);
		L.centreText(tClear);
	end

	buttonRow(tBox, { tAdd, tRemove, tClear }, tY);

	for _, tButton in ipairs({ tAdd, tRemove }) do
		if tButton then
			ns.buttons.icon(tButton);
		end
	end

	ns.buttons.style(tRemove, "danger", "icon_cancel");

	placeHint(LKF("HintLabel"), tBox, tY + LK_BUTTON_H + 6, 1);
	move(tBox, LKF(""), LEFT_X, -TOP, BOX_W, tY + LK_BUTTON_H + 6 + ADVICE_LINE + BOTTOM_PAD);
	L.decorateBox(tBox, LK .. "PanelTitleLabelLabel");
end

-- The macro editor: file name, the macro text, Accept / Discard and VuhDo's
-- two lines of help (its template words, which VuhDo colours black, in green).
local MACRO_TOP, MACRO_H = 50, 270;

layoutMacroEditor = function()
	local tBox, tScroll = LKF("MacroPanel"), LKF("MacroPanelScrollFrame");

	if not tBox or not tScroll or not ns.buttons then
		return;
	end

	local tFile = LKF("MacroPanelFileLabel");
	move(tFile, tBox, 14, -32, BOX_W - 28, ADVICE_LINE + 4);
	anchorLabel(tFile, BOX_W - 28);

	move(tScroll, tBox, 8, -MACRO_TOP, BOX_W - 16, MACRO_H);
	move(LKF("MacroPanelScrollFrameEditBox"), tScroll, 0, 0, BOX_W - 16 - 26, MACRO_H);

	local tAccept, tDiscard = LKF("MacroPanelAcceptButton"), LKF("MacroPanelDiscardButton");
	local tY = MACRO_TOP + MACRO_H + 10;
	buttonRow(tBox, { tAccept, tDiscard }, tY);

	for _, tButton in ipairs({ tAccept, tDiscard }) do
		if tButton then
			ns.buttons.icon(tButton);
		end
	end

	ns.buttons.style(tDiscard, "danger", "icon_cancel");
	tY = tY + LK_BUTTON_H + 8;

	for tCnt = 1, 2 do
		local tHint = LKF("MacroEditHintLabel" .. tCnt);
		local tText = tHint and _G[tHint:GetName() .. "Label"];

		if tText then
			setText(tText, (textOf(tText):gsub("|c00000000", GREEN_CODE)));
		end

		placeHint(tHint, tBox, tY, 2);
		tY = tY + 2 * ADVICE_LINE + 2;
	end

	move(tBox, LKF("MacroEdit"), LEFT_X, -TOP, BOX_W, tY + BOTTOM_PAD);
	L.decorateBox(tBox, LK .. "MacroPanelTitleLabelLabel");
end



-- Teclas globales -----------------------------------------------------------------
-- Sixteen spell fields for WoW's own key bindings: VuhDo's advice under the
-- title, then the fields numbered 1-8 and 9-16 in two columns.

local KG = "VuhDoNewOptionsSpellKeys";
local KG_TOP, KG_ROW, KG_NUM_W, KG_COLUMN_GAP = 34, 26, 26, 24;

layoutGlobalKeys = function()
	local tBox = _G[KG .. "KeyBindingsPanel"];

	if not tBox then
		return;
	end

	local tAdvice = _G[KG .. "AdviceLabel"];
	local tAdviceH = 2 * ADVICE_LINE + 2;

	if tAdvice then
		move(tAdvice, tBox, 16, -KG_TOP, BOX_W - 32, tAdviceH);

		local tText = _G[tAdvice:GetName() .. "Label"];

		if tText then
			L.save(tText, true, true);
			tText:ClearAllPoints();
			tText:SetPoint("TOPLEFT", tAdvice, "TOPLEFT", 0, 0);
			tText:SetWidth(BOX_W - 32);
			tText:SetJustifyH("LEFT");
			L.moved(tText);
		end
	end

	local tColumnW = math.floor((BOX_W - 28 - KG_COLUMN_GAP) / 2);
	local tTop = KG_TOP + tAdviceH + 8;

	for tCnt = 1, 16 do
		local tColumn, tRow = math.floor((tCnt - 1) / 8), (tCnt - 1) % 8;
		local tX = 14 + tColumn * (tColumnW + KG_COLUMN_GAP);
		local tY = -(tTop + tRow * KG_ROW);
		local tNum = _G[KG .. "KeyBindingsPanelKeyNoLabel" .. tCnt];

		if tNum then
			move(tNum, tBox, tX, tY, KG_NUM_W, FIELD_H);
			anchorLabel(tNum, KG_NUM_W);
			_G[tNum:GetName() .. "Label"]:SetJustifyH("RIGHT");
		end

		placeField(_G[KG .. "KeyBindingsPanelSpellNameEditBox" .. tCnt], tBox, tX + KG_NUM_W + 8, tY, tColumnW - KG_NUM_W - 8);
	end

	move(tBox, _G[KG], LEFT_X, -TOP, BOX_W, tTop + 8 * KG_ROW + BOTTOM_PAD);
	L.decorateBox(tBox, KG .. "KeyBindingsPanelKeyBindingLabelLabel");
end



-- Varios -----------------------------------------------------------------------
-- In the order the player asked for: Auto Trigger, Activar qué..., Lanzamiento
-- inteligente, Varios. One box across the window each, the options side by
-- side on a grid of four columns shared by all the boxes.

local SF = "VuhDoNewOptionsSpellFire";
local SF_COLUMNS, SF_ROW, SF_SEPARATOR = 4, 34, 4;
local SF_COMBO_H = 24;

local function SFF(aSuffix)
	return _G[SF .. aSuffix];
end

-- Places a row of cells { suffix, kind, column, span } at aY in the box.
local function fireRow(aBox, aY, aCells, aColumnW)
	for _, tCell in ipairs(aCells) do
		local tFrame = SFF(tCell[1]);

		if tFrame then
			local tX = CHECK_X + (tCell[3] - 1) * aColumnW;
			local tWidth = (tCell[4] or 1) * aColumnW - 8;

			if tCell[2] == "check" then
				move(tFrame, aBox, tX, -aY, tWidth, CHECK_H);
				L.joinLabel(tFrame);
				L.placeCheckText(tFrame, tWidth - CHECK_W - 4);
			elseif tCell[2] == "edit" then
				placeField(tFrame, aBox, tX + 4, -(aY + (CHECK_H - FIELD_H) / 2), tWidth - 4);
			elseif tCell[2] == "combo" then
				move(tFrame, aBox, tX + 4, -(aY + (CHECK_H - SF_COMBO_H) / 2), tWidth - 4, SF_COMBO_H);
			elseif tCell[2] == "label" then
				move(tFrame, aBox, tX + 7, -aY, tWidth - 7, CHECK_H);
				anchorLabel(tFrame, tWidth - 7);
			end
		end
	end
end

-- A box made of rows; a row "-" is a thin line between groups of options.
local function fireBox(aBoxSuffix, aTitleSuffix, aTop, aRows, aColumnW)
	local tBox = SFF(aBoxSuffix);

	if not tBox then
		return aTop;
	end

	local tY, tSeparators = FIRST_ROW, { };

	for _, tRow in ipairs(aRows) do
		if tRow == "-" then
			tSeparators[#tSeparators + 1] = tY + SF_SEPARATOR - 6;
			tY = tY + SF_SEPARATOR;
		else
			fireRow(tBox, tY, tRow, aColumnW);
			tY = tY + SF_ROW;
		end
	end

	local tHeight = tY - SF_ROW + CHECK_H + BOTTOM_PAD;
	move(tBox, SFF(""), LEFT_X, -aTop, BOX_W, tHeight);
	L.decorateBox(tBox, SF .. aTitleSuffix, tSeparators);

	return aTop + tHeight + BOX_GAP;
end

layoutFire = function()
	if not SFF("AutoTriggerPanel") then
		return;
	end

	local tColumnW = math.floor((BOX_W - CHECK_X - 12) / SF_COLUMNS);
	local tTop = TOP;

	tTop = fireBox("AutoTriggerPanel", "AutoTriggerPanelTitleLabelLabel", tTop, {
		{ { "AutoTriggerPanelEnableCheckButton", "check", 1 }, { "AutoTriggerPanelAlsoOutFightCheckButton", "check", 2 },
		  { "AutoTriggerPanelAlsoHotsCheckButton", "check", 3 } },
	}, tColumnW);

	tTop = fireBox("TriggerWhatPanel", "TriggerWhatPanelTriggerWhatLabelLabel", tTop, {
		{ { "TriggerWhatPanelTrinket1CheckButton", "check", 1 }, { "TriggerWhatPanelTrinket2CheckButton", "check", 2 },
		  { "TriggerWhatPanelGlovesCheckButton", "check", 3 } },
		"-",
		{ { "TriggerWhatPanelCustom1CheckButton", "check", 1 }, { "TriggerWhatPanelCustom1EditBox", "edit", 2, 2 },
		  { "TriggerWhatPanelCustom1UnitComboBox", "combo", 4 } },
		{ { "TriggerWhatPanelCustom2CheckButton", "check", 1 }, { "TriggerWhatPanelCustom2EditBox", "edit", 2, 2 },
		  { "TriggerWhatPanelCustom2UnitComboBox", "combo", 4 } },
	}, tColumnW);

	tTop = fireBox("SmartCastPanel", "SmartCastPanelSmartCastLabelLabel", tTop, {
		{ { "SmartCastPanelResurrectCheckButton", "check", 1 }, { "SmartCastPanelBuffCheckButton", "check", 2 },
		  { "SmartCastPanelCleanseCheckButton", "check", 3 }, { "SmartCastPanelBattleRezCheckButton", "check", 4 } },
		"-",
		{ { "SmartCastPanelModifierLabel", "label", 1 }, { "SmartCastPanelModifierComboBox", "combo", 2 } },
	}, tColumnW);

	fireBox("MiscPanel", "MiscPanelTitleLabelLabel", tTop, {
		{ { "MiscPanelTargetCheckButton", "check", 1 }, { "MiscPanelCancelCurrentCheckButton", "check", 2 } },
	}, tColumnW);
end



-- Everything ------------------------------------------------------------------

local function layoutSpells()
	if not L.isActive() or not L.isApplied() then
		return;
	end

	for _, tPrefix in ipairs({ MOUSE, HOSTILE }) do
		M = tPrefix;
		local tLeftW, tModifierH = layoutModifiers();

		if tLeftW > 0 then
			local tLeftBottom = layoutWheel(TOP + tModifierH + BOX_GAP, tLeftW);
			layoutKeys(LEFT_X + tLeftW + BOX_GAP);

			if M == HOSTILE then
				layoutHostileBanner(tLeftBottom);
			end
		end
	end

	layoutLocalKeys();
	layoutMacroEditor();
	layoutGlobalKeys();
	layoutFire();
end

table.insert(ns.layouts, layoutSpells);

for _, tName in ipairs({ MOUSE, HOSTILE, "VuhDoNewOptionsSpellKeysLocal", "VuhDoNewOptionsSpellKeysLocalMacroEdit",
		"VuhDoNewOptionsSpellKeys", "VuhDoNewOptionsSpellFire" }) do
	if _G[tName] then
		_G[tName]:HookScript("OnShow", function()
			layoutSpells();
			C_Timer.After(0, layoutSpells);
		end);
	end
end

-- VuhDo places the rows of the local keys again whenever the list changes
-- (another row selected, a row added or removed).
if VUHDO_keyboardlocalSpellsScrollPanelOnShow then
	hooksecurefunc("VUHDO_keyboardlocalSpellsScrollPanelOnShow", layoutSpells);
end

-- The selected row gets the green mark VuhDo's skin cannot draw.
L.markListRows("^VuhDoNewOptionsSpellKeysLocalPanelScrollPanelChildE%d+$");

-- Choosing another modifier: the tag in the key table's title follows.
for tFunction, tPrefix in pairs({ ["VUHDO_newOptionsSpellSetModifier"] = MOUSE, ["VUHDO_newOptionsSpellSetModifierHostile"] = HOSTILE }) do
	if _G[tFunction] then
		hooksecurefunc(tFunction, function()
			M = tPrefix;
			updateModifierTag();
		end);
	end
end
