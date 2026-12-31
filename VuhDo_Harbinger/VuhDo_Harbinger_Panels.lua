-- Harbinger layout of the Paneles sub-tabs General, Tamaño, Barras,
-- Encabezados, Objetivos, Descripción emergente, Texto, Auras and Private
-- Auras, and of VuhDo's text dialog (Opciones de texto).
--
-- Every box goes across the window with its options side by side, on a grid
-- of four columns:
--
--   General:  Ordenación with VuhDo's columns (Agrupación / Perdido, their
--             slider, the two options and the alignment); Panel (colours,
--             border, its size and insets); Ordenar por, Posición (X and Y
--             with their - and +) and Ancla side by side under them, Ancla
--             with its eight points around the panel.
--   Tamaño:   each width with its height, each X with its Y. VuhDo draws the
--             heights and the Y values as vertical sliders; Harbinger shows a
--             horizontal slider of its own beside the matching width, which
--             moves VuhDo's (hidden) slider, so VuhDo stores the value.
--   Barras:   Opciones personalizadas (three sliders in three columns),
--             Textura de Barra, Varios and Color de barra.
--   Encabezados: show, texture and its number; width, spacing and size
--             (the last two vertical in VuhDo: stand-ins as in Tamaño); then
--             Texto de cabecera with its colour, the two class colours under
--             VuhDo's "Texto" / "Fondo", text size and font.
--   Objetivos: Objetivos and Objetivo del objetivo (show, width, spacing in
--             a row) and Ordenación (left / right).
--   Descripción emergente: the four options in a row; scale, and VuhDo's
--             Color box (background, border) shown inside this box; then
--             Posición with the three ways on the left and the twelve
--             points around the panel on the right.
--
-- "Aplicar a todo" goes to the left of the footer, where it does not cover
-- the boxes.
--
-- As everywhere else, VuhDo's frames are only moved and resized; each one gets
-- its original place back when another skin is chosen.

local _, ns = ...;
local L = ns.L;

if not L or not VuhDoNewOptionsPanelBasic then
	return;
end

local P = ns.palette;
local move, anchorLabel, centreText = L.move, L.anchorLabel, L.centreText;
local setText, ownBox = L.setText, L.ownBox;
local columnWidth, cellX, cellW = L.columnWidth, L.cellX, L.cellW;

local BASIC, SIZE, BARS = "VuhDoNewOptionsPanelBasic", "VuhDoNewOptionsPanelSize", "VuhDoNewOptionsPanelBars";
local HEADER, TARGET, TOOLTIP = "VuhDoNewOptionsPanelHeader", "VuhDoNewOptionsPanelTarget", "VuhDoNewOptionsPanelTooltip";

-- Geometry in the units of the General sub-tabs: 648 x 455, boxes 12 from the edges.
local LEFT_X, TOP, BOX_W, BOX_GAP, MAX_BOTTOM = 12, 12, 624, 12, 443;
local CHECK_X, CHECK_W, CHECK_H = L.CHECK_X, 32, 32;
local FIRST_ROW, ROW_GAP, SEPARATOR, BOTTOM_PAD = 34, 6, 10, 8;
local FIELD_H, CAPTION_H, SWATCH_H = 24, 16, 24;
local SLIDER_ROW, SLIDER_H = 46, 32;
-- In a row with a slider, a check box or field is centred on the bar.
local BAR_MIDDLE = SLIDER_ROW - SLIDER_H / 2;
-- A first row with sliders starts higher: their names are above the bar,
-- level with where a check box would start.
local SLIDER_FIRST_ROW = FIRST_ROW - 10;
local SCROLL_COMBO_UP = 17;  -- VuhDoScrollComboBoxTemplate draws 17 above its frame
local ICON_TEXT_X = -14;     -- a name centred in the room left of a button's icon

local function F(aName)
	return _G[aName];
end



-- Controls --------------------------------------------------------------------

local function check(aBox, aColumnW, aColumn, aY, aButton)
	if not aButton then
		return;
	end

	local tWidth = cellW(aColumnW, 1);
	move(aButton, aBox, cellX(aColumnW, aColumn), -aY, tWidth, CHECK_H);
	L.joinLabel(aButton);
	L.placeCheckText(aButton, tWidth - CHECK_W - 4);
end

-- Fields start 4 into their cell, as in the other tabs.
local function field(aBox, aColumnW, aColumn, aSpan, aY, aFrame, aHeight)
	if not aFrame then
		return;
	end

	move(aFrame, aBox, cellX(aColumnW, aColumn) + 4, -aY, cellW(aColumnW, aSpan) - 4, aHeight or FIELD_H);
end

-- VuhDoComboBoxTemplate: its text on the left, in the room the box has.
local function combo(aBox, aColumnW, aColumn, aSpan, aY, aCombo)
	if not aCombo then
		return;
	end

	field(aBox, aColumnW, aColumn, aSpan, aY, aCombo);
	L.comboText(aCombo);
end

-- VuhDoScrollComboBoxTemplate: drawn 17 above its frame, with a fixed-width
-- middle that is stretched to the cell; its text on the left.
local function scrollCombo(aBox, aColumnW, aColumn, aSpan, aY, aCombo)
	if not aCombo then
		return;
	end

	local tWidth = cellW(aColumnW, aSpan) - 4;
	move(aCombo, aBox, cellX(aColumnW, aColumn) + 4, -(aY + SCROLL_COMBO_UP), tWidth, FIELD_H);

	local tMiddle = _G[aCombo:GetName() .. "Middle"];

	if tMiddle then
		L.save(tMiddle);
		tMiddle:SetWidth(tWidth - 50);
		L.moved(tMiddle);
	end

	L.comboText(aCombo);
end

-- A colour swatch: its name on one line, across the swatch.
local function swatch(aBox, aColumnW, aColumn, aY, aSwatch)
	if not aSwatch then
		return;
	end

	field(aBox, aColumnW, aColumn, 1, aY, aSwatch, SWATCH_H);

	local tTitle = _G[aSwatch:GetName() .. "TitleString"];

	if tTitle then
		L.oneLine(tTitle);
		L.save(tTitle, true, true);
		tTitle:SetWidth(cellW(aColumnW, 1) - 8);
		L.moved(tTitle);
	end
end

-- A slider in a row of SLIDER_ROW: name and value above the bar.
local function slider(aBox, aColumnW, aColumn, aSpan, aY, aFrame)
	if not aFrame then
		return;
	end

	move(aFrame, aBox, cellX(aColumnW, aColumn) + 4, -(aY + SLIDER_ROW - SLIDER_H), cellW(aColumnW, aSpan) - 4, SLIDER_H);
	L.decorateSlider(aFrame);
end

local function placeBox(aBox, aParent, anX, aY, aWidth, aHeight, aTitleName, aSeparators)
	if not aBox then
		return;
	end

	move(aBox, aParent, anX, -aY, aWidth, aHeight);
	L.decorateBox(aBox, aTitleName, aSeparators);
end



-- Horizontal stand-ins for VuhDo's vertical sliders ----------------------------
-- Built like the horizontal slider next to it (its track, knob, arrows and
-- texts as VuhDo's skin left them), so both look the same. Moving it sets
-- VuhDo's slider, which stores the value; VuhDo's slider, parked out of sight,
-- tells the stand-in whenever its value changes (another panel, a reset...).

local sAlphas = { };  -- VuhDo frames made invisible -> their alpha

local function copyPoints(aFrom, aTo, aMap)
	aTo:ClearAllPoints();

	for tCnt = 1, aFrom:GetNumPoints() do
		local tPoint, tRelative, tRelativePoint, tX, tY = aFrom:GetPoint(tCnt);
		aTo:SetPoint(tPoint, aMap[tRelative] or tRelative, tRelativePoint, tX, tY);
	end
end

local function copyText(aFrom, aTo)
	if not aFrom or not aTo then
		return;
	end

	local tFont, tSize, tFlags = aFrom:GetFont();

	if tFont then
		aTo:SetFont(tFont, tSize or 12, tFlags or "");
	end

	aTo:SetTextColor(aFrom:GetTextColor());
	aTo:SetText(aFrom:GetText() or "");
end

local function syncStandIn(aVuhDo)
	local tStandIn = L.existingDecoration(aVuhDo, "standIn");
	local tVuhDoSlider = _G[aVuhDo:GetName() .. "Slider"];

	if not tStandIn or not tVuhDoSlider then
		return;
	end

	local tSlider = tStandIn["slider"];
	tSlider["harbingerSyncing"] = true;
	tSlider:SetMinMaxValues(tVuhDoSlider:GetMinMaxValues());
	tSlider:SetValueStep(tVuhDoSlider:GetValueStep());
	tSlider:SetValue(tVuhDoSlider:GetValue());
	tSlider["harbingerSyncing"] = false;
	copyText(_G[aVuhDo:GetName() .. "SliderValue"], tStandIn["value"]);
end

-- The arrow's picture is a texture of its own, not the button's normal
-- texture (which VuhDo's skin may paint over); invisible until it has the
-- picture of the arrow it copies.
local function arrow(aStandIn, aDirection)
	local tButton = CreateFrame("Button", nil, aStandIn);
	tButton["picture"] = tButton:CreateTexture(nil, "ARTWORK");
	tButton["picture"]:SetAllPoints(tButton);
	tButton["picture"]:SetAlpha(0);
	tButton:SetScript("OnClick", function()
		local tVuhDoSlider = aStandIn["vuhdoSlider"];
		tVuhDoSlider:SetValue(tVuhDoSlider:GetValue() + aDirection * tVuhDoSlider:GetValueStep());
	end);

	return tButton;
end

-- Gives the stand-in the look of aModel (VuhDo's horizontal slider beside it)
-- and the texts of aVuhDo (the vertical slider it stands for).
local function styleStandIn(aStandIn, aModel, aVuhDo)
	local tModelName = aModel:GetName();
	local tModelSlider = _G[tModelName .. "Slider"];
	local tSlider = aStandIn["slider"];

	if not tModelSlider then
		return;
	end

	-- Regions of the model and their counterparts, for anchors between them.
	local tMap = { [aModel] = aStandIn, [tModelSlider] = tSlider };

	for tSuffix, tButton in pairs({ ["DecLeft"] = aStandIn["left"], ["DecRight"] = aStandIn["right"] }) do
		if _G[tModelName .. tSuffix] then
			tMap[_G[tModelName .. tSuffix]] = tButton;
		end
	end

	copyPoints(tModelSlider, tSlider, tMap);
	tSlider:SetHeight(tModelSlider:GetHeight());

	if tModelSlider.GetBackdrop and tModelSlider:GetBackdrop() then
		tSlider:SetBackdrop(tModelSlider:GetBackdrop());
		tSlider:SetBackdropColor(tModelSlider:GetBackdropColor());
		tSlider:SetBackdropBorderColor(tModelSlider:GetBackdropBorderColor());
	end

	local tModelThumb, tThumb = tModelSlider:GetThumbTexture(), tSlider:GetThumbTexture();

	if tModelThumb and tThumb then
		tThumb:SetTexture(tModelThumb:GetTexture());
		tThumb:SetSize(tModelThumb:GetSize());
		tThumb:SetVertexColor(tModelThumb:GetVertexColor());
	end

	for tSuffix, tButton in pairs({ ["DecLeft"] = aStandIn["left"], ["DecRight"] = aStandIn["right"] }) do
		local tModelArrow = _G[tModelName .. tSuffix];
		local tModelTexture = tModelArrow and tModelArrow:GetNormalTexture();

		if tModelArrow and tModelTexture then
			copyPoints(tModelArrow, tButton, tMap);
			tButton:SetSize(tModelArrow:GetSize());
			tButton:SetShown(tModelArrow:IsShown());

			local tTexture = tButton["picture"];
			local tFile = tModelTexture:GetTexture();
			tTexture:SetTexture(tFile);
			tTexture:SetTexCoord(tModelTexture:GetTexCoord());
			tTexture:SetVertexColor(tModelTexture:GetVertexColor());
			tTexture:SetAlpha(tFile and 1 or 0);
		else
			tButton:Hide();
		end
	end

	copyText(_G[tModelName .. "SliderTitle"], aStandIn["title"]);
	copyText(_G[tModelName .. "SliderValue"], aStandIn["value"]);

	local tTitle = _G[aVuhDo:GetName() .. "SliderTitle"];
	aStandIn["title"]:SetText(tTitle and tTitle:GetText() or "");
end

-- VuhDo sets its sliders' alpha again when options enable or disable them
-- (VUHDO_lnfUpdateComponentsByConstraints): the parked slider is made
-- invisible again, and its stand-in takes the alpha VuhDo wanted.
local function hideParked()
	for tFrame in pairs(sAlphas) do
		local tAlpha = tFrame:GetAlpha();

		if tAlpha > 0 then
			sAlphas[tFrame] = tAlpha;
			tFrame:SetAlpha(0);
		end

		local tStandIn = L.existingDecoration(tFrame, "standIn");

		if tStandIn then
			tStandIn:SetAlpha(sAlphas[tFrame] or 1);
		end
	end
end

local function standIn(aVuhDo, aModel, aBox, anX, aY, aWidth, aTitle)
	if not aVuhDo or not aModel then
		return;
	end

	local tName = "VuhDoHarbinger" .. aVuhDo:GetName();
	local tVuhDoSlider = _G[aVuhDo:GetName() .. "Slider"];

	local tStandIn = L.decoration(aVuhDo, "standIn", function()
		local tFrame = CreateFrame("Frame", tName, aBox);
		tFrame["vuhdoSlider"] = tVuhDoSlider;

		local tSlider = CreateFrame("Slider", tName .. "Slider", tFrame, "BackdropTemplate");
		tSlider:SetOrientation("HORIZONTAL");
		tSlider:SetObeyStepOnDrag(true);
		tSlider:EnableMouse(true);
		tSlider:SetThumbTexture(tSlider:CreateTexture(tName .. "SliderThumb", "OVERLAY"));
		tFrame["slider"] = tSlider;
		tFrame["title"] = tSlider:CreateFontString(tName .. "SliderTitle", "OVERLAY");
		tFrame["value"] = tSlider:CreateFontString(tName .. "SliderValue", "OVERLAY");
		tFrame["left"] = arrow(tFrame, -1);
		tFrame["right"] = arrow(tFrame, 1);

		tSlider:SetScript("OnValueChanged", function(self, aValue)
			if not self["harbingerSyncing"] and tVuhDoSlider and math.abs(tVuhDoSlider:GetValue() - aValue) > 0.0001 then
				tVuhDoSlider:SetValue(aValue);
			end
		end);

		-- VuhDo's tooltip for the option.
		tSlider:SetScript("OnEnter", function(self)
			if VUHDO_lnfShowTooltip then
				VUHDO_lnfShowTooltip(aVuhDo);
			end

			-- VuhDo puts it next to its own slider, parked in the box's corner.
			if VuhDoOptionsTooltip and VuhDoOptionsTooltip:IsShown() then
				VuhDoOptionsTooltip:ClearAllPoints();
				VuhDoOptionsTooltip:SetPoint("LEFT", tFrame["right"]:IsShown() and tFrame["right"] or self, "RIGHT", 3, 0);
			end
		end);
		tSlider:SetScript("OnLeave", function()
			if VUHDO_lnfHideTooltip then
				VUHDO_lnfHideTooltip(aVuhDo);
			end
		end);

		if tVuhDoSlider then
			tVuhDoSlider:HookScript("OnValueChanged", function()
				syncStandIn(aVuhDo);
			end);
		end

		return tFrame;
	end);

	tStandIn:ClearAllPoints();
	tStandIn:SetPoint("TOPLEFT", aBox, "TOPLEFT", anX, -aY);
	tStandIn:SetSize(aWidth, SLIDER_H);
	styleStandIn(tStandIn, aModel, aVuhDo);

	-- A name for sliders VuhDo leaves without one (from VuhDo's texts).
	if aTitle then
		tStandIn["title"]:SetText(aTitle);
	end
	L.decorateSlider(tStandIn);
	syncStandIn(aVuhDo);

	-- VuhDo's own slider stays shown (so VuhDo keeps it up to date), tiny and
	-- invisible in the box's corner, away from anything that is clicked.
	move(aVuhDo, aBox, 1, -1, 1, 1);

	if sAlphas[aVuhDo] == nil then
		sAlphas[aVuhDo] = aVuhDo:GetAlpha();
	end

	hideParked();
end



-- General ---------------------------------------------------------------------------

local function B(aSuffix)
	return _G[BASIC .. aSuffix];
end

-- Ancla: the eight points around a picture of the panel, as VuhDo draws them.
local ANCHOR_POINTS = { ["NW"] = { -1, -1 }, ["N"] = { 0, -1 }, ["NE"] = { 1, -1 }, ["W"] = { -1, 0 },
	["E"] = { 1, 0 }, ["SW"] = { -1, 1 }, ["S"] = { 0, 1 }, ["SE"] = { 1, 1 } };
local RADIO_BOX_X = 17;  -- the middle of a radio box's picture from its frame's left edge

local function layoutAnchor(aBox, aWidth, aHeight)
	local A = "AnchorPanel";
	local tMiddleX = math.floor(aWidth / 2);
	local tTopY, tBottomY = FIRST_ROW + 14, aHeight - BOTTOM_PAD - 14;
	local tMiddleY = math.floor((tTopY + tBottomY) / 2);
	local tDemoW = math.min(130, aWidth - 2 * (12 + 40));
	local tDemoH = tBottomY - tTopY - 28;
	local tSideX = math.floor(tDemoW / 2) + 20;

	for tPoint, tAt in pairs(ANCHOR_POINTS) do
		local tRadio = B(A .. tPoint .. "RadioButton");
		local tX = tMiddleX + tAt[1] * tSideX;
		local tY = ({ [-1] = tTopY, [0] = tMiddleY, [1] = tBottomY })[tAt[2]];

		if tRadio then
			move(tRadio, aBox, tX - RADIO_BOX_X, -(tY - CHECK_H / 2), CHECK_H, CHECK_H);
		end
	end

	local tDemo = B(A .. "DemoPanel");
	move(tDemo, aBox, tMiddleX - math.floor(tDemoW / 2), -(tMiddleY - math.floor(tDemoH / 2)), tDemoW, tDemoH);

	local tAround = B(A .. "DemoPanelAroundPanelLabel");
	local tText = tAround and _G[tAround:GetName() .. "Label"];

	if tAround and tDemo then
		move(tAround, tDemo, 0, 0, tDemoW, tDemoH);

		if tText then
			L.save(tText, true, true);
			tText:ClearAllPoints();
			tText:SetPoint("CENTER", tAround, "CENTER", 0, 0);
			tText:SetWidth(tDemoW - 8);
			tText:SetJustifyH("CENTER");
			L.moved(tText);
		end
	end
end

-- Posición: X and Y, each with its field, - and +, one under the other.
local POSITION_W = 180;

local function layoutPosition(aBox)
	local O = "PositionPanel";

	for tRow, tAxis in ipairs({ "X", "Y" }) do
		local tY = FIRST_ROW + (tRow - 1) * (FIELD_H + ROW_GAP + 4);
		local tPrefix = O .. "Offset" .. tAxis;
		move(B(tPrefix .. "Label"), aBox, CHECK_X + 4, -(tY + (FIELD_H - CAPTION_H) / 2), 14, CAPTION_H);
		anchorLabel(B(tPrefix .. "Label"), 14);
		-- Edit boxes draw their left edge 4 left of their frame.
		move(B(tPrefix .. "EditBox"), aBox, 38, -(tY + 1), 66, FIELD_H - 2);

		for tCnt, tSuffix in ipairs({ "MinusButton", "PlusButton" }) do
			move(B(tPrefix .. tSuffix), aBox, 110 + (tCnt - 1) * 30, -tY, 26, FIELD_H);
			centreText(B(tPrefix .. tSuffix));
		end
	end
end

local function layoutBasic()
	local tSub = F(BASIC);
	local tColumnW = columnWidth(BOX_W, 4);

	-- Ordenación: two rows, each a radio, its slider and two options.
	local O = "ColumsPanel";
	local tY = SLIDER_FIRST_ROW;
	local tAlignment = B(O .. "AlignmentLabel");

	if tAlignment then
		move(tAlignment, B(O), cellX(tColumnW, 4) + 4, -(tY + BAR_MIDDLE - CHECK_H / 2 - CAPTION_H + 6), cellW(tColumnW, 1) - 4, CAPTION_H);
		anchorLabel(tAlignment, cellW(tColumnW, 1) - 4);
	end

	for _, tRow in ipairs({ { "StrictRadioButton", "MaxColsSlider", "HideEmptyCheckButton", "AlignmentCheckButton" },
			{ "LooseRadioButton", "MaxRowsSlider", "PlayerOnTopCheckButton", "SwapAlignCheckButton" } }) do
		check(B(O), tColumnW, 1, tY + BAR_MIDDLE - CHECK_H / 2, B(O .. tRow[1]));
		slider(B(O), tColumnW, 2, 1, tY, B(O .. tRow[2]));
		check(B(O), tColumnW, 3, tY + BAR_MIDDLE - CHECK_H / 2, B(O .. tRow[3]));
		check(B(O), tColumnW, 4, tY + BAR_MIDDLE - CHECK_H / 2, B(O .. tRow[4]));
		tY = tY + SLIDER_ROW;
	end

	local tTop = TOP;
	local tHeight = tY + BOTTOM_PAD;
	placeBox(B(O), tSub, LEFT_X, tTop, BOX_W, tHeight, BASIC .. O .. "OrderingLabelLabel");

	-- A grey line between the options and the alignment.
	local tLine = L.decoration(B(O), "alignmentLine", function()
		return L.texture(B(O), "ARTWORK", P["LINE"]);
	end);
	tLine:ClearAllPoints();
	tLine:SetPoint("TOPLEFT", B(O), "TOPLEFT", cellX(tColumnW, 4) - 4, -(FIRST_ROW - 4));
	tLine:SetPoint("BOTTOMLEFT", B(O), "BOTTOMLEFT", cellX(tColumnW, 4) - 4, BOTTOM_PAD + 2);
	tLine:SetWidth(1);
	tTop = tTop + tHeight + BOX_GAP;

	-- Panel: background, border and the border's file; its size and insets.
	local G = "BackgroundPanel";
	tY = FIRST_ROW;
	swatch(B(G), tColumnW, 1, tY, B(G .. "BackgroundTexture"));
	swatch(B(G), tColumnW, 2, tY, B(G .. "BorderTexture"));
	combo(B(G), tColumnW, 3, 2, tY, B(G .. "TextureCombo"));
	tY = tY + FIELD_H;
	local tSeparator = tY + SEPARATOR / 2;
	tY = tY + SEPARATOR;
	slider(B(G), tColumnW, 1, 2, tY, B(G .. "EdgeSizeSlider"));
	slider(B(G), tColumnW, 3, 2, tY, B(G .. "InsetsSlider"));
	tY = tY + SLIDER_ROW;

	tHeight = tY + BOTTOM_PAD;
	placeBox(B(G), tSub, LEFT_X, tTop, BOX_W, tHeight, BASIC .. G .. "BackgroundLabelLabel", { tSeparator });
	tTop = tTop + tHeight + BOX_GAP;

	-- Ordenar por, Posición and Ancla side by side, down to the bottom of the window.
	local tLeftW = math.floor((BOX_W - 2 * BOX_GAP - POSITION_W) / 2);
	local tRightW = BOX_W - 2 * BOX_GAP - POSITION_W - tLeftW;
	local tBottomH = MAX_BOTTOM - tTop;
	local S = "SortByPanel";
	local tSortColumnW = columnWidth(tLeftW, 1);
	combo(B(S), tSortColumnW, 1, 1, FIRST_ROW, B(S .. "SortCombo"));
	check(B(S), tSortColumnW, 1, FIRST_ROW + FIELD_H + ROW_GAP, B(S .. "PetsLastCheckButton"));
	check(B(S), tSortColumnW, 1, FIRST_ROW + FIELD_H + ROW_GAP + CHECK_H, B(S .. "ReverseCheckButton"));
	placeBox(B(S), tSub, LEFT_X, tTop, tLeftW, tBottomH, BASIC .. S .. "TitleLabelLabel");

	if B("PositionPanel") then
		layoutPosition(B("PositionPanel"));
		placeBox(B("PositionPanel"), tSub, LEFT_X + tLeftW + BOX_GAP, tTop, POSITION_W, tBottomH, BASIC .. "PositionPanelTitleLabelLabel");
	end

	layoutAnchor(B("AnchorPanel"), tRightW, tBottomH);
	placeBox(B("AnchorPanel"), tSub, LEFT_X + tLeftW + POSITION_W + 2 * BOX_GAP, tTop, tRightW, tBottomH, BASIC .. "AnchorPanelAnchorLabelLabel");
end



-- Tamaño ------------------------------------------------------------------------------

local function layoutSize()
	local Z = SIZE .. "SizePanel";
	local tBox = F(Z);

	if not tBox then
		return;
	end

	local tColumnW = columnWidth(BOX_W, 2);
	local tY = SLIDER_FIRST_ROW;

	-- Width with height, X with Y: VuhDo's horizontal slider on the left,
	-- the stand-in for its vertical one on the right.
	for _, tPair in ipairs({ { "ButtonWidthSlider", "ButtonHeightSlider" }, { "BorderGapXSlider", "BorderGapYSlider" },
			{ "SpacingXSlider", "SpacingYSlider" } }) do
		local tModel = F(Z .. tPair[1]);
		slider(tBox, tColumnW, 1, 1, tY, tModel);
		standIn(F(Z .. tPair[2]), tModel, tBox, cellX(tColumnW, 2) + 4, tY + SLIDER_ROW - SLIDER_H, cellW(tColumnW, 1) - 4);
		tY = tY + SLIDER_ROW;
	end

	local tSeparator = tY + SEPARATOR / 2;
	tY = tY + SEPARATOR;
	slider(tBox, tColumnW, 1, 2, tY, F(Z .. "ScaleSlider"));
	tY = tY + SLIDER_ROW;

	placeBox(tBox, F(SIZE), LEFT_X, TOP, BOX_W, tY + BOTTOM_PAD, Z .. "SizeLabelLabel", { tSeparator });
end



-- Barras ------------------------------------------------------------------------------

local function layoutBars()
	local tSub = F(BARS);
	local tTop = TOP;

	local function box(aSuffix, aTitleSuffix, aHeight)
		placeBox(F(BARS .. aSuffix), tSub, LEFT_X, tTop, BOX_W, aHeight, BARS .. aSuffix .. aTitleSuffix);
		tTop = tTop + aHeight + BOX_GAP;
	end

	-- Opciones personalizadas: its three sliders in three columns.
	local C = BARS .. "CustomPanel";
	local tThirdW = columnWidth(BOX_W, 3);

	for tColumn, tSuffix in ipairs({ "ManaBarHeightSlider", "SideLeftWidthSlider", "SideRightWidthSlider" }) do
		slider(F(C), tThirdW, tColumn, 1, SLIDER_FIRST_ROW, F(C .. tSuffix));
	end

	box("CustomPanel", "TitleLabelLabel", SLIDER_FIRST_ROW + SLIDER_ROW + BOTTOM_PAD);

	-- Textura de Barra: the texture list, VuhDo's sample of it, the number.
	local T = BARS .. "TexturePanel";
	local tColumnW = columnWidth(BOX_W, 4);
	scrollCombo(F(T), tColumnW, 1, 1, SLIDER_FIRST_ROW + BAR_MIDDLE - FIELD_H / 2, F(T .. "TextureCombo"));

	field(F(T), tColumnW, 2, 1, SLIDER_FIRST_ROW + BAR_MIDDLE - SWATCH_H / 2, F(T .. "ExampleTexture"), SWATCH_H);
	slider(F(T), tColumnW, 3, 2, SLIDER_FIRST_ROW, F(T .. "TextureSlider"));
	box("TexturePanel", "TextureLabelLabel", SLIDER_FIRST_ROW + SLIDER_ROW + BOTTOM_PAD);

	-- Varios: damage flash and its sensitivity.
	local M = BARS .. "MiscPanel";
	check(F(M), tColumnW, 1, SLIDER_FIRST_ROW + BAR_MIDDLE - CHECK_H / 2, F(M .. "DamageFlashCheckButton"));
	slider(F(M), tColumnW, 2, 2, SLIDER_FIRST_ROW, F(M .. "FlashSensivitySlider"));
	box("MiscPanel", "TitleLabelLabel", SLIDER_FIRST_ROW + SLIDER_ROW + BOTTOM_PAD);

	-- Color de barra: the three ways, in a row.
	local K = BARS .. "ColorPanel";

	for tColumn, tSuffix in ipairs({ "GradientRadioButton", "ClassColRadioButton", "SolidRadioButton" }) do
		check(F(K), tColumnW, tColumn, FIRST_ROW, F(K .. tSuffix));
	end

	box("ColorPanel", "TitleLabelLabel", FIRST_ROW + CHECK_H + BOTTOM_PAD);
end



-- Encabezados ----------------------------------------------------------------------

local function layoutHeader()
	local E = HEADER .. "HeaderBgPanel";
	local tColumnW = columnWidth(BOX_W, 4);
	local tY = SLIDER_FIRST_ROW;

	check(F(E), tColumnW, 1, tY + BAR_MIDDLE - CHECK_H / 2, F(E .. "ShowCheckButton"));
	scrollCombo(F(E), tColumnW, 2, 1, tY + BAR_MIDDLE - FIELD_H / 2, F(E .. "TextureCombo"));
	field(F(E), tColumnW, 3, 1, tY + BAR_MIDDLE - SWATCH_H / 2, F(E .. "ExampleTexture"), SWATCH_H);
	slider(F(E), tColumnW, 4, 1, tY, F(E .. "TextureSlider"));
	tY = tY + SLIDER_ROW;

	local tSeparator = tY + SEPARATOR / 2;
	tY = tY + SEPARATOR;

	local tWidth = F(E .. "WidthSlider");
	slider(F(E), tColumnW, 1, 2, tY, tWidth);
	standIn(F(E .. "SpacingSlider"), tWidth, F(E), cellX(tColumnW, 3) + 4, tY + SLIDER_ROW - SLIDER_H, cellW(tColumnW, 1) - 4);
	standIn(F(E .. "HeightSlider"), tWidth, F(E), cellX(tColumnW, 4) + 4, tY + SLIDER_ROW - SLIDER_H, cellW(tColumnW, 1) - 4);
	tY = tY + SLIDER_ROW;

	local tTop = TOP;
	local tHeight = tY + BOTTOM_PAD;
	placeBox(F(E), F(HEADER), LEFT_X, tTop, BOX_W, tHeight, E .. "HeadersLabelLabel", { tSeparator });
	tTop = tTop + tHeight + BOX_GAP;

	-- Texto de cabecera: VuhDo's "Texto" and "Fondo" over their class colour.
	local X = HEADER .. "TextPanel";
	tY = FIRST_ROW;

	for tColumn, tSuffix in pairs({ [2] = "ClassColorsTextLabel", [3] = "ClassColorsBackLabel" }) do
		local tLabel = F(X .. tSuffix);

		if tLabel then
			move(tLabel, F(X), cellX(tColumnW, tColumn) + 4, -tY, cellW(tColumnW, 1) - 4, CAPTION_H);
			anchorLabel(tLabel, cellW(tColumnW, 1) - 4);
		end
	end

	tY = tY + CAPTION_H - 4;
	swatch(F(X), tColumnW, 1, tY + (CHECK_H - SWATCH_H) / 2, F(X .. "TextColorTexture"));
	check(F(X), tColumnW, 2, tY, F(X .. "ClassColorsCheckButton"));
	check(F(X), tColumnW, 3, tY, F(X .. "ClassColorsBackCheckButton"));
	-- "Vertical" (proposed to VuhDo, not in every version): the fourth column.
	check(F(X), tColumnW, 4, tY, F(X .. "VerticalCheckButton"));
	tY = tY + CHECK_H;

	tSeparator = tY + SEPARATOR / 2;
	tY = tY + SEPARATOR;
	slider(F(X), tColumnW, 1, 2, tY, F(X .. "TextSizeSlider"));
	combo(F(X), tColumnW, 3, 2, tY + BAR_MIDDLE - FIELD_H / 2, F(X .. "FontCombo"));
	tY = tY + SLIDER_ROW;

	placeBox(F(X), F(HEADER), LEFT_X, tTop, BOX_W, tY + BOTTOM_PAD, X .. "HeaderTextLabelLabel", { tSeparator });
end



-- Objetivos ---------------------------------------------------------------------------

local function layoutTarget()
	local tColumnW = columnWidth(BOX_W, 4);
	local tTop = TOP;

	for _, tSuffix in ipairs({ "TargetPanel", "TotPanel" }) do
		local T = TARGET .. tSuffix;
		check(F(T), tColumnW, 1, SLIDER_FIRST_ROW + BAR_MIDDLE - CHECK_H / 2, F(T .. "ShowCheckButton"));
		slider(F(T), tColumnW, 2, 1, SLIDER_FIRST_ROW, F(T .. "WidthSlider"));
		slider(F(T), tColumnW, 3, 1, SLIDER_FIRST_ROW, F(T .. "SpacingSlider"));

		local tHeight = SLIDER_FIRST_ROW + SLIDER_ROW + BOTTOM_PAD;
		placeBox(F(T), F(TARGET), LEFT_X, tTop, BOX_W, tHeight, T .. "TargetsLabelLabel");
		tTop = tTop + tHeight + BOX_GAP;
	end

	local O = TARGET .. "OrientationPanel";
	check(F(O), tColumnW, 1, FIRST_ROW, F(O .. "LeftRadioButton"));
	check(F(O), tColumnW, 2, FIRST_ROW, F(O .. "RightRadioButton"));
	placeBox(F(O), F(TARGET), LEFT_X, tTop, BOX_W, FIRST_ROW + CHECK_H + BOTTOM_PAD, O .. "SortByLabelLabel");
end



-- Descripción emergente ---------------------------------------------------------------

-- VuhDo's twelve tooltip points: value -> { side, place along the side }.
local TOOLTIP_POINTS = {
	[71] = { "TOP", 1 }, [70] = { "TOP", 2 }, [72] = { "TOP", 3 },
	[51] = { "LEFT", 1 }, [50] = { "LEFT", 2 }, [52] = { "LEFT", 3 },
	[61] = { "RIGHT", 1 }, [60] = { "RIGHT", 2 }, [62] = { "RIGHT", 3 },
	[81] = { "BOTTOM", 1 }, [80] = { "BOTTOM", 2 }, [82] = { "BOTTOM", 3 },
};
local DEMO_W, DEMO_H, RADIO_GAP = 150, 84, 16;

local function layoutTooltip()
	local C = TOOLTIP .. "TooltipConfig";
	local T, K, P2 = C .. "TooltipPanel", C .. "ColorPanel", C .. "PositionPanel";
	local tColumnW = columnWidth(BOX_W, 4);
	local tY = FIRST_ROW;

	for tColumn, tSuffix in ipairs({ "EnableCheckButton", "StandardCheckButton", "InFightCheckButton", "SpellInfoCheckButton" }) do
		check(F(T), tColumnW, tColumn, tY, F(T .. tSuffix));
	end

	tY = tY + CHECK_H;
	local tSeparator = tY + SEPARATOR / 2;
	tY = tY + SEPARATOR;
	slider(F(T), tColumnW, 1, 2, tY, F(T .. "ScaleSlider"));

	-- VuhDo's Color box: its swatches and title shown in this box; the box
	-- itself shrinks to one point in this box's corner, where it is not seen.
	local tSwatchY = tY + BAR_MIDDLE - SWATCH_H / 2;
	swatch(F(T), tColumnW, 3, tSwatchY, F(K .. "BackColorTexture"));
	swatch(F(T), tColumnW, 4, tSwatchY, F(K .. "BorderColorTexture"));
	local tColorLabel = F(K .. "ColorLabel");

	if tColorLabel then
		move(tColorLabel, F(T), cellX(tColumnW, 3) + 4, -(tSwatchY - CAPTION_H - 2), cellW(tColumnW, 2) - 4, CAPTION_H);
		anchorLabel(tColorLabel, cellW(tColumnW, 2) - 4);
	end

	move(F(K), F(T), 0, 0, 1, 1);
	tY = tY + SLIDER_ROW;

	local tHeight = tY + BOTTOM_PAD;
	placeBox(F(T), F(TOOLTIP), LEFT_X, TOP, BOX_W, tHeight, T .. "TooltipLabelLabel", { tSeparator });

	-- Posición: the three ways on the left, the points around the panel.
	local tPos = F(P2);
	local tTop = TOP + tHeight + BOX_GAP;

	for tRow, tSuffix in ipairs({ "PosRadioButton2", "PosRadioButton1", "PosRadioButton3" }) do
		check(tPos, tColumnW, 1, FIRST_ROW + (tRow - 1) * CHECK_H, F(P2 .. tSuffix));
	end

	local tDemoX = math.floor(cellX(tColumnW, 2) + (BOX_W - cellX(tColumnW, 2) - DEMO_W) / 2);
	local tDemoY = FIRST_ROW + RADIO_GAP + 4;
	local tDemo = F(P2 .. "HealPanel");
	move(tDemo, tPos, tDemoX, -tDemoY, DEMO_W, DEMO_H);

	for tValue, tAt in pairs(TOOLTIP_POINTS) do
		local tRadio = F(P2 .. "PosRadioBox" .. tValue);
		local tSide, tPlace = tAt[1], tAt[2];
		local tX, tY2;

		if tSide == "TOP" or tSide == "BOTTOM" then
			tX = tDemoX + math.floor(DEMO_W * (2 * tPlace - 1) / 6);
			tY2 = tSide == "TOP" and tDemoY - RADIO_GAP or tDemoY + DEMO_H + RADIO_GAP;
		else
			tX = tSide == "LEFT" and tDemoX - RADIO_GAP or tDemoX + DEMO_W + RADIO_GAP;
			tY2 = tDemoY + math.floor(DEMO_H * (2 * tPlace - 1) / 6);
		end

		if tRadio then
			move(tRadio, tPos, tX - 17, -(tY2 - CHECK_H / 2), CHECK_H, CHECK_H);
		end
	end

	local tPosHeight = tDemoY + DEMO_H + RADIO_GAP + 12 + BOTTOM_PAD;
	placeBox(tPos, F(TOOLTIP), LEFT_X, tTop, BOX_W, tPosHeight, P2 .. "PositionLabelLabel");
end



-- Shared: captions, pictures --------------------------------------------------------

-- A VuhDo label frame used as the name above a field.
local function caption(aLabel, aBox, aColumnW, aColumn, aSpan, aY)
	if not aLabel then
		return;
	end

	local tWidth = cellW(aColumnW, aSpan) - 4;
	move(aLabel, aBox, cellX(aColumnW, aColumn) + 4, -aY, tWidth, CAPTION_H);
	anchorLabel(aLabel, tWidth);
end

-- VuhDo's own picture of a bar with its points (radio buttons anchored to
-- it): moved as one piece; shrunk when the room asks for it.
local sScales = { };

local function picker(aTexture, aBox, anX, aY, aScale)
	if not aTexture then
		return;
	end

	if sScales[aTexture] == nil then
		sScales[aTexture] = aTexture:GetScale();
	end

	aTexture:SetScale(aScale or 1);
	move(aTexture, aBox, anX / (aScale or 1), -aY / (aScale or 1));
end



-- Texto ----------------------------------------------------------------------------

local TEXT = "VuhDoNewOptionsPanelText";

local function layoutText()
	local tSub = F(TEXT);

	if not tSub then
		return;
	end

	local tGap = 8;  -- less room between the boxes, so the last one fits
	local tHalf = math.floor((BOX_W - tGap) / 2);
	local tPickerScale = 0.6;

	-- Posición del texto: VuhDo's 20 points around its bar on the left, the
	-- offsets on the right (the vertical one as a horizontal stand-in).
	local O = TEXT .. "TextposPanel";
	local tTexture = F(O .. "ExampleTexture");
	local tPickerW = 74 + 2 * 34;
	picker(tTexture, F(O), CHECK_X + 34 * tPickerScale + 4, FIRST_ROW + 30 * tPickerScale, tPickerScale);

	local tSideX = CHECK_X + tPickerW * tPickerScale + 16;
	local tSideW = tHalf - tSideX - 12;
	local tX = F(O .. "XAdjustSlider");
	setText(tX and _G[tX:GetName() .. "SliderTitle"], VUHDO_I18N_OFFSET_X);
	move(tX, F(O), tSideX, -(SLIDER_FIRST_ROW + SLIDER_ROW - SLIDER_H), tSideW, SLIDER_H);
	L.decorateSlider(tX);
	standIn(F(O .. "YAdjustSlider"), tX, F(O), tSideX, SLIDER_FIRST_ROW + 2 * SLIDER_ROW - SLIDER_H, tSideW, VUHDO_I18N_OFFSET_Y);

	local tRowH = 134;  -- the picture, and four rows in Mostrar texto
	placeBox(F(O), tSub, LEFT_X, TOP, tHalf, tRowH, O .. "TitleLabelLabel");

	-- Mostrar texto: name and nickname, the realm (or surname) and when to
	-- show it, class and tags, pet owners.
	local S = TEXT .. "ShowWhatPanel";
	local tColumnW = columnWidth(tHalf, 2);

	for tCnt, tSuffix in ipairs({ "NameCheckButton", "NicknameCheckButton", "NameSuffixCheckButton", "NameSuffixOnlyDuplicatesCheckButton",
			"ClassCheckButton", "TagsCheckButton", "PetOwnersCheckButton" }) do
		check(F(S), tColumnW, (tCnt - 1) % 2 + 1, FIRST_ROW - 4 + math.floor((tCnt - 1) / 2) * 24, F(S .. tSuffix));
	end

	placeBox(F(S), tSub, LEFT_X + tHalf + tGap, TOP, BOX_W - tHalf - tGap, tRowH, S .. "TitleLabelLabel");
	local tTop = TOP + tRowH + tGap;

	-- Under them, side by side down to the bottom of the window: Texto de
	-- barra (the wider one, its sliders across it so their names fit) and
	-- Puntos de salud (its options one under the other).
	local tBottomH = MAX_BOTTOM - tTop;
	local tBarW = math.floor((BOX_W - tGap) * 0.58);
	local tHpW = BOX_W - tGap - tBarW;
	local SLIDER_TIGHT = 40;

	local B2 = TEXT .. "BarTextPanel";
	tColumnW = columnWidth(tBarW, 2);
	local tThirdW = columnWidth(tBarW, 3);
	local tY = FIRST_ROW;
	combo(F(B2), tColumnW, 1, 2, tY, F(B2 .. "FontCombo"));
	tY = tY + FIELD_H + 4;
	check(F(B2), tThirdW, 1, tY, F(B2 .. "OutlineCheckButton"));
	check(F(B2), tThirdW, 2, tY, F(B2 .. "MonoCheckButton"));
	check(F(B2), tThirdW, 3, tY, F(B2 .. "ShadowCheckButton"));
	tY = tY + CHECK_H - 2;

	local tLines = { tY + 2 };
	tY = tY + 4;

	-- The name: its colour, class colour, size and length.
	swatch(F(B2), tColumnW, 1, tY + (CHECK_H - SWATCH_H) / 2, F(B2 .. "TextColorTexture"));
	check(F(B2), tColumnW, 2, tY, F(B2 .. "ClassColorsCheckButton"));
	tY = tY + CHECK_H - 4;
	slider(F(B2), tColumnW, 1, 2, tY - (SLIDER_ROW - SLIDER_TIGHT), F(B2 .. "NameTextSizeSlider"));
	tY = tY + SLIDER_TIGHT;
	slider(F(B2), tColumnW, 1, 2, tY - (SLIDER_ROW - SLIDER_TIGHT), F(B2 .. "MaxCharsSlider"));
	tY = tY + SLIDER_TIGHT;

	tLines[#tLines + 1] = tY + 2;
	tY = tY + 4;

	-- The health: health colour and its colour, size.
	check(F(B2), tColumnW, 1, tY, F(B2 .. "HealthColorCheckButton"));
	swatch(F(B2), tColumnW, 2, tY + (CHECK_H - SWATCH_H) / 2, F(B2 .. "HealthColorTexture"));
	tY = tY + CHECK_H - 4;
	slider(F(B2), tColumnW, 1, 2, tY - (SLIDER_ROW - SLIDER_TIGHT), F(B2 .. "LifeTextSizeSlider"));

	placeBox(F(B2), tSub, LEFT_X, tTop, tBarW, tBottomH, B2 .. "BarTextLabelLabel", tLines);

	-- Puntos de salud: show and VuhDo's bar with its four points side by
	-- side; the three ways of writing it; its options.
	local H2 = TEXT .. "HitpointsPanel";
	local T2 = H2 .. "TextOrientPanel";
	local tLineH = 26;
	local tHpColumnW = columnWidth(tHpW, 1);
	local tHalfW = columnWidth(tHpW, 2);
	tY = FIRST_ROW;
	check(F(H2), tHalfW, 1, tY + 10, F(H2 .. "ShowCheckButton"));
	picker(F(H2 .. "ExampleTexture"), F(H2), cellX(tHalfW, 2) + 10, tY + 14, 0.75);
	tY = tY + 52;

	local tHpLines = { tY - 2 };

	for tRowNo, tSuffix in ipairs({ "PercentRadioButton", "MissingRadioButton", "LifeLeftRadioButton" }) do
		check(F(H2), tHpColumnW, 1, tY + (tRowNo - 1) * tLineH, F(T2 .. tSuffix));
	end

	tY = tY + 3 * tLineH + 6;
	tHpLines[#tHpLines + 1] = tY - 2;

	for tRowNo, tSuffix in ipairs({ "VerboseCheckButton", "HideIrrelevantCheckButton", "ShowTotalCheckButton", "ShowEffectiveCheckButton" }) do
		check(F(H2), tHpColumnW, 1, tY + (tRowNo - 1) * tLineH, F(T2 .. tSuffix));
	end

	placeBox(F(H2), tSub, LEFT_X + tBarW + tGap, tTop, tHpW, tBottomH, H2 .. "HitpointsLabelLabel", tHpLines);
end



-- Private Auras -------------------------------------------------------------------

local PRIVATE = "VuhDoNewOptionsPanelPrivateAuras";

local function layoutPrivateAuras()
	local M2 = PRIVATE .. "MainPanel";
	local tMain = F(M2);

	if not tMain then
		return;
	end

	local tSub = F(PRIVATE);
	local tColumnW = columnWidth(BOX_W, 4);
	local tY = SLIDER_FIRST_ROW;

	check(tMain, tColumnW, 1, tY + BAR_MIDDLE - CHECK_H / 2, F(M2 .. "EnableCheckButton"));
	slider(tMain, tColumnW, 2, 1, tY, F(M2 .. "SizeSlider"));
	slider(tMain, tColumnW, 3, 1, tY, F(M2 .. "NumAurasSlider"));
	slider(tMain, tColumnW, 4, 1, tY, F(M2 .. "TextScaleSlider"));
	tY = tY + SLIDER_ROW;

	for tColumn, tSuffix in ipairs({ "MaxColumnsSlider", "MaxRowsSlider", "SpacingSlider", "FrameLevelSlider" }) do
		slider(tMain, tColumnW, tColumn, 1, tY, F(M2 .. tSuffix));
	end

	tY = tY + SLIDER_ROW;
	local tLine = tY + SEPARATOR / 2;
	tY = tY + SEPARATOR;

	for tColumn, tPair in ipairs({ { "GrowthDirLabel", "GrowthDirCombo" }, { "WrapDirLabel", "WrapDirCombo" },
			{ "DurationPositionLabel", "DurationPositionCombo" } }) do
		caption(F(M2 .. tPair[1]), tMain, tColumnW, tColumn, 1, tY);
		scrollCombo(tMain, tColumnW, tColumn, 1, tY + CAPTION_H + 2, F(M2 .. tPair[2]));
	end

	tY = tY + CAPTION_H + 2 + FIELD_H;
	local tGap = 8;  -- less room between the boxes, so the last one fits
	local tTop = TOP;
	local tHeight = tY + BOTTOM_PAD;
	placeBox(tMain, tSub, LEFT_X, tTop, BOX_W, tHeight, M2 .. "TitleLabelLabel", { tLine });
	tTop = tTop + tHeight + tGap;

	-- Posición: Harbinger's box behind VuhDo's bar, its eight points and the offsets.
	local tModelTitle = F(M2 .. "TitleLabelLabel");
	local tPos, tPosTitle = ownBox(tMain, "positionBox", tSub, tMain, VUHDO_I18N_POSITION, tModelTitle);
	-- VuhDo's bar (100 x 64) a little smaller; the box only as tall as the offsets.
	local tPosH = SLIDER_FIRST_ROW + 2 * SLIDER_ROW + BOTTOM_PAD - 2;
	picker(F(M2 .. "Texture"), tPos, cellX(tColumnW, 1) + 34, FIRST_ROW + 10, 0.75);

	local tX = F(M2 .. "XAdjustSlider");
	slider(tPos, tColumnW, 3, 2, SLIDER_FIRST_ROW, tX);
	standIn(F(M2 .. "YAdjustSlider"), tX, tPos, cellX(tColumnW, 3) + 4, SLIDER_FIRST_ROW + 2 * SLIDER_ROW - SLIDER_H, cellW(tColumnW, 2) - 4);
	placeBox(tPos, tSub, LEFT_X, tTop, BOX_W, tPosH);
	L.decorateBox(tPos, tPosTitle);
	tTop = tTop + tPosH + tGap;

	-- Mostrar: the six options in two rows.
	local tShow, tShowTitle = ownBox(tMain, "showBox", tSub, tMain, VUHDO_I18N_SHOW, tModelTitle);

	for tCnt, tSuffix in ipairs({ "ShowCooldownCheck", "ShowCooldownNumbersCheck", "ShowDurationCheck", "ShowBorderCheck",
			"DispelOverlayCheck", "ShowTooltipCheck" }) do
		check(tShow, tColumnW, (tCnt - 1) % 4 + 1, FIRST_ROW + math.floor((tCnt - 1) / 4) * 30, F(M2 .. tSuffix));
	end

	placeBox(tShow, tSub, LEFT_X, tTop, BOX_W, MAX_BOTTOM - tTop);
	L.decorateBox(tShow, tShowTitle);
end



-- Auras (anchors) --------------------------------------------------------------------
-- The anchor's settings in three pages (Posición, Estilo, Mostrar) under the
-- anchor selection; Harbinger hides the controls of the other pages and shows
-- them again for other skins. VuhDo shows some of them again when another
-- anchor is chosen, so the page is applied again afterwards.

local AURAS = "VuhDoNewOptionsPanelAuras";
local A_MAIN = AURAS .. "MainPanel";
local A_CONTENT = A_MAIN .. "AnchorContentPanel";
local PAGES = { "POSITION", "STYLE", "SHOW" };
local PAGE_CONTROLS = {
	["POSITION"] = { "PositionTexture", "GrowthLabel", "GrowthDirCombo", "WrapLabel", "WrapDirCombo", "SortLabel", "SortRuleCombo",
		"OrderLabel", "SortDirCombo", "OffsetXSlider", "OffsetYSlider", "MaxDisplaySlider", "MaxColumnsSlider", "MaxRowsSlider",
		"TriStateRow4FixedSlotsCheck", "PositionTextureStraightRadioButton", "PositionTextureDiagonalRadioButton",
		"FixedStraightTexture", "FixedDiagonalTexture" },
	["STYLE"] = { "StyleLabel", "StyleCombo", "ColorLabel", "ColorModeCombo", "IconTypeLabel", "IconTypeCombo", "StackTypeLabel",
		"StackTypeCombo", "SizeSlider", "SpacingSlider", "BarWidthSlider", "BarHeightSlider", "TriStateRow1BarVerticalCheck",
		"TriStateRow2BarTurnAxisCheck", "TriStateRow3BarInvertCheck" },
	["SHOW"] = { "TriStateRow1ShowTimerTriState", "TriStateRow1ShowStacksTriState", "TriStateRow2ShowClockTriState",
		"TriStateRow2DispelBorderTriState", "TriStateRow3ColorOnPandemicTriState", "TriStateRow3FlashOnPandemicTriState",
		"TriStateRow4ShowTooltipTriState", "TriStateRow4RangeFadeTriState", "TimerTextButton", "StacksTextButton", "TimerSettingsButton" },
};
local sPage = "POSITION";
local sPageHidden = { };  -- controls Harbinger hid for the page -> true
local updatePageTabs;

local function C2(aSuffix)
	return _G[A_CONTENT .. aSuffix];
end

local function applyPage()
	if not L.isActive() or not L.isApplied() then
		return;
	end

	for _, tPage in ipairs(PAGES) do
		for _, tSuffix in ipairs(PAGE_CONTROLS[tPage]) do
			local tControl = C2(tSuffix);

			if tControl then
				if tPage == sPage then
					if sPageHidden[tControl] then
						tControl:Show();
						sPageHidden[tControl] = nil;
					end
				elseif tControl:IsShown() then
					tControl:Hide();
					sPageHidden[tControl] = true;
				end
			end
		end
	end

	if updatePageTabs then
		updatePageTabs();
	end

	local tPageBox = L.existingDecoration(F(A_MAIN), "pageBox");
	local tLegend = tPageBox and L.existingDecoration(tPageBox, "legend");
	local tLine = tPageBox and L.existingDecoration(tPageBox, "separator1");

	if tLegend then
		tLegend:SetShown(sPage == "SHOW");
	end

	if tLine then
		tLine:SetShown(sPage == "POSITION");
	end
end

local PAGE_TAB_H = 24;

local function pageTabs(aBox, anX, aY, aWidth)
	local tTabs = L.decoration(aBox, "pageTabs", function()
		local tFrame = CreateFrame("Frame", "VuhDoHarbingerAurasPageTabs", aBox);
		tFrame["tabs"] = { };

		for tCnt, tPage in ipairs(PAGES) do
			local tTab = CreateFrame("Button", nil, tFrame, "BackdropTemplate");
			tTab:SetBackdrop({ ["bgFile"] = L.WHITE, ["edgeFile"] = L.WHITE, ["edgeSize"] = 1 });
			tTab["text"] = tTab:CreateFontString(nil, "OVERLAY");
			L.setFont(tTab["text"], 11);
			tTab["text"]:SetPoint("CENTER", tTab, "CENTER", 0, 0);
			tTab["page"] = tPage;
			tTab:SetScript("OnClick", function()
				sPage = tPage;
				applyPage();
			end);
			tFrame["tabs"][tCnt] = tTab;
		end

		return tFrame;
	end);

	tTabs:SetFrameLevel(aBox:GetFrameLevel() + 5);
	tTabs:ClearAllPoints();
	tTabs:SetPoint("TOPLEFT", aBox, "TOPLEFT", anX, -aY);
	tTabs:SetSize(aWidth, PAGE_TAB_H);

	local tGap = 6;
	local tEach = math.floor((aWidth - 2 * tGap) / #PAGES);
	local tTexts = { ["POSITION"] = VUHDO_I18N_POSITION, ["STYLE"] = VUHDO_I18N_STYLE, ["SHOW"] = VUHDO_I18N_SHOW };

	for tCnt, tTab in ipairs(tTabs["tabs"]) do
		tTab:ClearAllPoints();
		tTab:SetPoint("TOPLEFT", tTabs, "TOPLEFT", (tCnt - 1) * (tEach + tGap), 0);
		tTab:SetSize(tEach, PAGE_TAB_H);
		tTab["text"]:SetText(tTexts[tTab["page"]] or tTab["page"]);
	end

	updatePageTabs = function()
		for _, tTab in ipairs(tTabs["tabs"]) do
			local tOn = tTab["page"] == sPage;
			tTab:SetBackdropColor(unpack(tOn and P["GREEN"] or P["CARBON_2"]));
			tTab:SetBackdropBorderColor(unpack(tOn and P["GREEN"] or P["LINE_2"]));
			tTab["text"]:SetTextColor(unpack(tOn and P["INK"] or P["SOFT"]));
		end
	end;

	updatePageTabs();
end

local function captionedCombo(aBox, aColumnW, aColumn, aY, aLabelSuffix, aComboSuffix)
	caption(C2(aLabelSuffix), aBox, aColumnW, aColumn, 1, aY);
	combo(aBox, aColumnW, aColumn, 1, aY + CAPTION_H + 2, C2(aComboSuffix));
end

-- Timer mode: VuhDo's small window (mode and threshold) as a dialog in the
-- middle of the page.
local TIMER_W, TIMER_H = 320, 182;

local function layoutTimerSettings(aPage)
	local tDialog = C2("TimerSettingsFrame");
	local tRoot = C2("TimerSettingsFrameRootPane");

	if not tDialog or not tRoot then
		return;
	end

	move(tDialog, aPage, 0, 0, TIMER_W, TIMER_H, "CENTER", "CENTER");

	local tColumnW = columnWidth(TIMER_W, 1);
	local tY = FIRST_ROW;
	caption(C2("TimerSettingsFrameRootPaneDurationModeLabel"), tRoot, tColumnW, 1, 1, tY);
	tY = tY + CAPTION_H + 2;
	combo(tRoot, tColumnW, 1, 1, tY, C2("TimerSettingsFrameRootPaneDurationModeCombo"));
	tY = tY + FIELD_H + ROW_GAP;
	slider(tRoot, tColumnW, 1, 1, tY, C2("TimerSettingsFrameRootPaneTimerThresholdSlider"));

	local tOkay = C2("TimerSettingsFrameRootPaneOkayButton");
	move(tOkay, tRoot, -12, 12, 96, FIELD_H, "BOTTOMRIGHT", "BOTTOMRIGHT");
	centreText(tOkay);

	if ns.buttons and tOkay then
		ns.buttons.style(tOkay, "primary");
	end

	L.decorateBox(tRoot, A_CONTENT .. "TimerSettingsFrameRootPaneTitleLabelLabel");

	if ns.dialogs then
		ns.dialogs.decorate(tDialog);
	end
end

local function layoutPanelAuras()
	local tMain = F(A_MAIN);
	local tContent = F(A_CONTENT);

	if not tMain or not tContent then
		return;
	end

	local tSub = F(AURAS);
	local tColumnW = columnWidth(BOX_W, 4);

	-- Anclajes de auras: the anchor and its buttons; enable and its aura
	-- group; the page tabs.
	local tY = FIRST_ROW;
	combo(tMain, tColumnW, 1, 2, tY, F(A_MAIN .. "AnchorCombo"));

	local tButtonsX, tButtonsW = cellX(tColumnW, 3) + 4, cellW(tColumnW, 2) - 4;
	local tEach = math.floor((tButtonsW - 12) / 3);

	for tCnt, tSuffix in ipairs({ "NewButton", "CopyButton", "DeleteButton" }) do
		local tButton = F(A_MAIN .. tSuffix);
		move(tButton, tMain, tButtonsX + (tCnt - 1) * (tEach + 6), -tY, tEach, FIELD_H);
		centreText(tButton);
	end

	-- Delete red, dimmed while VuhDo greys it out.
	local tDelete = F(A_MAIN .. "DeleteButton");

	if ns.buttons and tDelete then
		ns.buttons.style(tDelete, "danger");
	end

	tY = tY + FIELD_H;
	local tLine = tY + SEPARATOR / 2;
	tY = tY + SEPARATOR;
	check(tMain, tColumnW, 1, tY - (CHECK_H - FIELD_H) / 2, C2("EnabledCheckButton"));
	field(tMain, tColumnW, 2, 1, tY, C2("EditGroupButton"));
	L.oneLineButton(C2("EditGroupButton"));
	centreText(C2("EditGroupButton"));

	field(tMain, tColumnW, 3, 2, tY, C2("GroupCombo"));
	L.comboText(C2("GroupCombo"));
	tY = tY + FIELD_H + 10;

	pageTabs(tContent, cellX(tColumnW, 1) + 4, 0, cellW(tColumnW, 4) - 4);
	move(tContent, tMain, 0, -tY, BOX_W, PAGE_TAB_H);
	tY = tY + PAGE_TAB_H + BOTTOM_PAD;

	placeBox(tMain, tSub, LEFT_X, TOP, BOX_W, tY, A_MAIN .. "TitleLabelLabel", { tLine });

	-- The page: a box of Harbinger's under the header, its controls on it.
	local tPage = ownBox(tMain, "pageBox", tContent, tContent);
	local tPageTop = TOP + tY + BOX_GAP;
	placeBox(tPage, tSub, LEFT_X, tPageTop, BOX_W, MAX_BOTTOM - tPageTop);
	tPage:SetShown(tContent:IsShown());

	-- Posición: VuhDo's bar with its points on the left (its outer points
	-- reach about 30 beyond it); growth, wrap and order, and the fixed slots
	-- (in a line or across the corners, VuhDo's radio and picture) on the
	-- right; the five sliders across the page, two and three in a row.
	local tPickY = 14;
	picker(C2("PositionTexture"), tPage, cellX(tColumnW, 1) + 60, tPickY + 30, 1);
	captionedCombo(tPage, tColumnW, 3, tPickY, "GrowthLabel", "GrowthDirCombo");
	captionedCombo(tPage, tColumnW, 4, tPickY, "WrapLabel", "WrapDirCombo");
	captionedCombo(tPage, tColumnW, 3, tPickY + CAPTION_H + FIELD_H + 6, "SortLabel", "SortRuleCombo");
	captionedCombo(tPage, tColumnW, 4, tPickY + CAPTION_H + FIELD_H + 6, "OrderLabel", "SortDirCombo");

	tY = tPickY + 2 * (CAPTION_H + FIELD_H + 6);
	check(tPage, tColumnW, 3, tY, C2("TriStateRow4FixedSlotsCheck"));
	tY = tY + CHECK_H;

	for _, tPair in ipairs({ { 3, "PositionTextureStraightRadioButton", "FixedStraightTexture" },
			{ 4, "PositionTextureDiagonalRadioButton", "FixedDiagonalTexture" } }) do
		local tColumn, tRadio, tDemo = tPair[1], C2(tPair[2]), C2(tPair[3]);
		move(tRadio, tPage, cellX(tColumnW, tColumn), -tY, CHECK_H, CHECK_H);

		if tDemo then
			local tDemoW = math.min(100, cellW(tColumnW, 1) - CHECK_H - 6);
			move(tDemo, tPage, cellX(tColumnW, tColumn) + CHECK_H + 2, -(tY + 2), tDemoW, 28);
		end
	end

	-- VuhDo's names on these pictures sit under the points: hidden.
	for _, tSuffix in ipairs({ "PositionTextureTitleString", "FixedStraightTextureTitleString", "FixedDiagonalTextureTitleString" }) do
		L.hide(C2(tSuffix));
	end

	tY = math.max(tY + CHECK_H, tPickY + 30 + 64 + 30) + 4;
	local tPosLine = tY + 2;
	tY = tY + 6;
	slider(tPage, tColumnW, 1, 2, tY, C2("OffsetXSlider"));
	slider(tPage, tColumnW, 3, 2, tY, C2("OffsetYSlider"));
	tY = tY + SLIDER_ROW;

	local tThirdW = columnWidth(BOX_W, 3);

	for tColumn, tSuffix in ipairs({ "MaxDisplaySlider", "MaxColumnsSlider", "MaxRowsSlider" }) do
		slider(tPage, tThirdW, tColumn, 1, tY, C2(tSuffix));
	end

	-- Estilo
	tY = FIRST_ROW - 20;

	for tColumn, tPair in ipairs({ { "StyleLabel", "StyleCombo" }, { "ColorLabel", "ColorModeCombo" }, { "IconTypeLabel", "IconTypeCombo" },
			{ "StackTypeLabel", "StackTypeCombo" } }) do
		captionedCombo(tPage, tColumnW, tColumn, tY, tPair[1], tPair[2]);
	end

	tY = tY + CAPTION_H + 2 + FIELD_H + 6;

	for tCnt, tSuffix in ipairs({ "SizeSlider", "SpacingSlider", "BarWidthSlider", "BarHeightSlider" }) do
		slider(tPage, tColumnW, tCnt % 2 == 1 and 1 or 3, 2, tY + math.floor((tCnt - 1) / 2) * SLIDER_ROW, C2(tSuffix));
	end

	tY = tY + 2 * SLIDER_ROW + 4;

	for tColumn, tSuffix in ipairs({ "TriStateRow1BarVerticalCheck", "TriStateRow2BarTurnAxisCheck", "TriStateRow3BarInvertCheck" }) do
		check(tPage, tColumnW, tColumn, tY, C2(tSuffix));
	end

	-- Mostrar: the eight three-state options with VuhDo's names of the states
	-- (on / general / off) over them; the text
	-- settings of timer and stacks, and the timer mode.
	tY = FIRST_ROW - 8;

	for tCnt, tSuffix in ipairs(PAGE_CONTROLS["SHOW"]) do
		local tTri = C2(tSuffix);

		if tTri and tCnt <= 8 then
			move(tTri, tPage, cellX(tColumnW, (tCnt - 1) % 4 + 1), -(tY + math.floor((tCnt - 1) / 4) * (CHECK_H + 2)), cellW(tColumnW, 1), CHECK_H);
			L.decorateTriState(tTri);
		end
	end

	L.decorateTriLegend(tPage, { VUHDO_I18N_ON, VUHDO_I18N_GLOBAL, VUHDO_I18N_OFF }, 14, 14);
	tY = tY + 2 * (CHECK_H + 2) + 8;

	for tColumn, tSuffix in ipairs({ "TimerTextButton", "StacksTextButton", "TimerSettingsButton" }) do
		field(tPage, tColumnW, tColumn, 1, tY, C2(tSuffix), 30);
		L.oneLineButton(C2(tSuffix));
		centreText(C2(tSuffix));
	end

	layoutTimerSettings(tPage);

	-- The legend belongs to Mostrar; the lines to the other pages.
	local tLegend = L.existingDecoration(tPage, "legend");

	if tLegend then
		tLegend:SetShown(sPage == "SHOW");
	end

	L.decorateBox(tPage, nil, sPage == "POSITION" and { tPosLine } or { });
	applyPage();
end



-- Opciones de texto (the text dialog of several menus) --------------------------------

local TEXT_DIALOG = "VuhDoLnfIconTextDialog";
local TEXT_DIALOG_W, TEXT_DIALOG_H = 460, 300;

local function layoutTextDialog()
	local tDialog = F(TEXT_DIALOG);
	local R = TEXT_DIALOG .. "RootPane";
	local tRoot = F(R);

	if not tDialog or not tRoot or not L.isActive() or not L.isApplied() then
		return;
	end

	-- VuhDo puts it beside the button that opens it, for its own smaller size;
	-- larger, it would stick out of the window: it goes in the middle of it.
	L.save(tDialog);
	tDialog:SetSize(TEXT_DIALOG_W, TEXT_DIALOG_H);

	if VuhDoNewOptionsTabbedFrame and VuhDoNewOptionsTabbedFrame:IsShown() then
		tDialog:ClearAllPoints();
		tDialog:SetPoint("CENTER", VuhDoNewOptionsTabbedFrame, "CENTER", 0, 0);
	end

	L.moved(tDialog);

	local tColumnW = columnWidth(TEXT_DIALOG_W, 4);

	-- The anchor: VuhDo's 32 x 32 sample with its nine points (32 apart,
	-- the right one 62 to the side), on the left.
	move(F(R .. "AnchorTexture"), tRoot, CHECK_X + 44, -(FIRST_ROW + 40));

	-- X, then Y and Scale (vertical in VuhDo) as horizontal stand-ins.
	local tX = F(R .. "XAdjustSlider");
	local tSideX, tSideW = cellX(tColumnW, 3) + 4, cellW(tColumnW, 2) - 4;
	slider(tRoot, tColumnW, 3, 2, SLIDER_FIRST_ROW, tX);
	standIn(F(R .. "YAdjustSlider"), tX, tRoot, tSideX, SLIDER_FIRST_ROW + 2 * SLIDER_ROW - SLIDER_H, tSideW);
	standIn(F(R .. "ScaleSlider"), tX, tRoot, tSideX, SLIDER_FIRST_ROW + 3 * SLIDER_ROW - SLIDER_H, tSideW);

	local tY = SLIDER_FIRST_ROW + 3 * SLIDER_ROW;
	local tLine = tY + SEPARATOR / 2;
	tY = tY + SEPARATOR;
	swatch(tRoot, tColumnW, 1, tY + (CHECK_H - SWATCH_H) / 2, F(R .. "ColorTexture"));
	check(tRoot, tColumnW, 2, tY, F(R .. "ShadowCheckButton"));
	check(tRoot, tColumnW, 3, tY, F(R .. "OutlineCheckButton"));
	check(tRoot, tColumnW, 4, tY, F(R .. "MonoCheckButton"));
	tY = tY + CHECK_H + 6;
	combo(tRoot, tColumnW, 1, 2, tY, F(R .. "FontCombo"));

	-- Okay at the bottom right, as in the other dialogs.
	local tOkay = F(R .. "OkayButton");
	move(tOkay, tRoot, -12, 12, 96, FIELD_H, "BOTTOMRIGHT", "BOTTOMRIGHT");
	centreText(tOkay);

	if ns.buttons and tOkay then
		ns.buttons.style(tOkay, "primary");
	end

	L.decorateBox(tRoot, R .. "TitleLabelLabel", { tLine });

	local tTitle = F(R .. "TitleLabelLabel");
	local tTitleText = tTitle and tTitle:GetText();

	-- VuhDo writes the title again every time it opens the dialog, so it is
	-- only recoloured, not kept for other skins.
	if tTitleText and tTitleText:find("|c00000099", 1, true) then
		tTitle:SetText((tTitleText:gsub("|c00000099", ns.GREEN_CODE)));
	end

	if ns.dialogs then
		ns.dialogs.decorate(tDialog);
	end
end


-- Everything ------------------------------------------------------------------

local function layoutPanelTabs()
	if not L.isActive() or not L.isApplied() then
		return;
	end

	layoutBasic();
	layoutSize();
	layoutBars();
	layoutHeader();
	layoutTarget();
	layoutTooltip();
	layoutText();
	layoutPrivateAuras();
	layoutPanelAuras();
	layoutTextDialog();

	-- "Aplicar a todo" on the left of the footer, like Back in the bouquet editor.
	L.footerLeft(F("VuhDoNewOptionsPanelPanelApplyToAllButton"), 140, ICON_TEXT_X);

	if ns.layoutIndicatorTabs then
		ns.layoutIndicatorTabs();
	end
end

table.insert(ns.layouts, layoutPanelTabs);

-- Shared with the layout files of Indicadores, Colores, Herram. and ¡Mover!:
-- the same rows, controls and boxes.
ns.panelKit = {
	["LEFT_X"] = LEFT_X, ["TOP"] = TOP, ["BOX_W"] = BOX_W, ["MAX_BOTTOM"] = MAX_BOTTOM,
	["CHECK_X"] = CHECK_X, ["CHECK_H"] = CHECK_H, ["FIRST_ROW"] = FIRST_ROW, ["SEPARATOR"] = SEPARATOR,
	["BOTTOM_PAD"] = BOTTOM_PAD, ["FIELD_H"] = FIELD_H, ["CAPTION_H"] = CAPTION_H, ["SWATCH_H"] = SWATCH_H,
	["SLIDER_ROW"] = SLIDER_ROW, ["SLIDER_H"] = SLIDER_H, ["SCROLL_COMBO_UP"] = SCROLL_COMBO_UP,
	["check"] = check, ["field"] = field, ["combo"] = combo, ["scrollCombo"] = scrollCombo, ["swatch"] = swatch,
	["slider"] = slider, ["placeBox"] = placeBox, ["standIn"] = standIn, ["caption"] = caption,
	["picker"] = picker,
};

table.insert(ns.afterUnlayout, function()
	for tFrame, tAlpha in pairs(sAlphas) do
		tFrame:SetAlpha(tAlpha);
	end

	wipe(sAlphas);

	for tFrame, tScale in pairs(sScales) do
		tFrame:SetScale(tScale);
	end

	wipe(sScales);

	-- The controls of the other Auras pages are VuhDo's to show or hide again.
	for tControl in pairs(sPageHidden) do
		tControl:Show();
	end

	wipe(sPageHidden);
end);

for _, tName in ipairs({ BASIC, SIZE, BARS, HEADER, TARGET, TOOLTIP, TEXT, PRIVATE, AURAS }) do
	if _G[tName] then
		_G[tName]:HookScript("OnShow", function()
			layoutPanelTabs();
			C_Timer.After(0, layoutPanelTabs);
		end);
	end
end

-- VuhDo shows the content of another anchor (and some of its sliders) again.
for _, tFunction in ipairs({ "VUHDO_panelAurasRebindContentPanel", "VUHDO_panelAurasRefreshUI" }) do
	if _G[tFunction] then
		hooksecurefunc(tFunction, function()
			if L.isActive() and L.isApplied() then
				layoutPanelAuras();
			end
		end);
	end
end

-- The text dialog: laid out and the window dimmed while it is open.
-- VuhDo fills the dialog (title, models) and styles it after showing it.
if VUHDO_lnfStandardFontInitFromModel then
	hooksecurefunc("VUHDO_lnfStandardFontInitFromModel", function()
		layoutTextDialog();
		C_Timer.After(0, layoutTextDialog);
	end);
end

if _G[TEXT_DIALOG] then
	_G[TEXT_DIALOG]:HookScript("OnShow", function(self)
		layoutTextDialog();

		if ns.dialogs and L.isActive() then
			ns.dialogs.showDim(self);
		end
	end);

	if ns.dialogs then
		_G[TEXT_DIALOG]:HookScript("OnHide", ns.dialogs.hideDim);
	end
end

-- The timer mode window: the options window dimmed while it is open.
if C2("TimerSettingsFrame") and ns.dialogs then
	C2("TimerSettingsFrame"):HookScript("OnShow", function(self)
		if L.isActive() and L.isApplied() then
			layoutPanelAuras();
			ns.dialogs.showDim(self);
		end
	end);
	C2("TimerSettingsFrame"):HookScript("OnHide", ns.dialogs.hideDim);
end

if VUHDO_lnfUpdateComponentsByConstraints then
	hooksecurefunc("VUHDO_lnfUpdateComponentsByConstraints", function()
		if L.isActive() and L.isApplied() then
			hideParked();
		end
	end);
end
