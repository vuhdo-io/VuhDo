-- Harbinger layout of the Colores sub-tabs.
--
--   Estados:  Perjuicios on the right as one table (the seven types one under
--             the other, Fondo / Borde / Glow under VuhDo's names), a grey
--             line, the two glow colours, another line, the dispel overlay
--             and its type; Anomalías and Varios on its left (there is no
--             room under it).
--   Modos:    Modo normal across the window as a table (Fondo, Texto,
--             Opacidad, Color de clase, Suavizado, Girar eje); Colores de vida
--             and Modo de emergencia side by side under it.
--   Recursos: Tipos de recurso across the window, four colours a row.
--   Auras:    the six options in rows of four, the two colours (two columns
--             each) under a grey line; Opciones de aviso (a caption in VuhDo) as a box of its own:
--             the two pandemic warnings over their colour on the left, the
--             timer mode over its threshold on the right.
--   Clases:   the fourteen colours three a row (VuhDo's order), Import Blizz
--             and Mascota de clase under a grey line.
--   Degradados por clase: Activar, then each class's two colours side by
--             side, two classes a row.
--   Icono de banda: Colores (Activar, Filtrar solo) on the left, the eight
--             icons with Fondo / Texto on the right.
--   Objetivo: Texto, Objetivo and Fondo one under the other, their options
--             side by side.
--
-- Colour names on one line. Names drawn in about the swatch's own colour
-- cannot be read (blue on blue...): those swatches show their name white with
-- a shadow; VuhDo's colours come back for other skins.
--
-- As everywhere else, VuhDo's frames are only moved and resized; each one gets
-- its original place back when another skin is chosen.

local _, ns = ...;
local L = ns.L;
local K = ns.panelKit;

if not L or not K or not VuhDoNewOptionsColorsStates then
	return;
end

local move = L.move;

local STATES, MODES, POWERS = "VuhDoNewOptionsColorsStates", "VuhDoNewOptionsColorsModes", "VuhDoNewOptionsColorsPowers";
local AURAS, CLASSES = "VuhDoNewOptionsColorsAuras", "VuhDoNewOptionsColorsClasses";
local GRADIENTS, RAID_ICONS, TARGETS = "VuhDoNewOptionsColorsClassGradients", "VuhDoNewOptionsColorsRaidIcons", "VuhDoNewOptionsColorsTargets";
local GRADIENT_ORDER = { "Warriors", "Warlocks", "Rogues", "Shamans", "Hunters", "Druids", "Paladin", "Priests", "Mages",
	"DeathKnights", "Monks", "DemonHunters", "Evokers", "Pets" };
local CLASS_ORDER = { "Warriors", "Rogues", "Hunters", "Paladin", "Warlocks", "Shamans", "Druids", "Priests", "Mages",
	"DeathKnights", "Monks", "DemonHunters", "Evokers", "Pets" };
local POWER_ORDER = { "Mana", "Rage", "Energy", "Runic", "Focus", "LunarPower", "Maelstrom", "Insanity", "Fury", "Pain" };

local LEFT_X, TOP, BOX_W = K.LEFT_X, K.TOP, K.BOX_W;
local CHECK_X, CHECK_H, FIRST_ROW, SEPARATOR, BOTTOM_PAD = K.CHECK_X, K.CHECK_H, K.FIRST_ROW, K.SEPARATOR, K.BOTTOM_PAD;
local FIELD_H, CAPTION_H, SWATCH_H = K.FIELD_H, K.CAPTION_H, K.SWATCH_H;
local columnWidth, cellX, cellW = L.columnWidth, L.cellX, L.cellW;

local BOX_GAP = 12;
local ROW = 30;          -- a colour and its check boxes
local HEADER_UP = 4;     -- column names start this much above the first row
local HEADER_H = 28;     -- room for two lines (some translations need them)
local TABLE_TOP = FIRST_ROW - HEADER_UP + HEADER_H + 4;
local CHECK_BOX = 32;    -- VuhDoCheckBoxTemplate

local function F(aName)
	return _G[aName];
end



-- Names in white ---------------------------------------------------------------

-- The swatches whose name is drawn in about their own colour.
local WHITE_NAMES = { };

for _, tSuffix in ipairs({ "DebuffsPanelDiseaseTexture", "AnomaliesPanelDeadTexture", "AnomaliesPanelOfflineTexture",
		"DebuffsPanelBarGlowTexture", "DebuffsPanelIconGlowTexture" }) do
	WHITE_NAMES[STATES .. tSuffix] = true;
end

for _, tPower in ipairs(POWER_ORDER) do
	WHITE_NAMES[POWERS .. "PowerTypesPanel" .. tPower .. "Texture"] = true;
end

-- Clases, Degradados por clase, Icono de banda and Objetivo: all of them (the
-- player's choice).
for _, tClass in ipairs(CLASS_ORDER) do
	WHITE_NAMES[CLASSES .. "ClassColorsPanel" .. tClass .. "Texture"] = true;
	WHITE_NAMES[GRADIENTS .. "ClassColorsPanel" .. tClass .. "MinTexture"] = true;
	WHITE_NAMES[GRADIENTS .. "ClassColorsPanel" .. tClass .. "MaxTexture"] = true;
end

for tIcon = 1, 8 do
	WHITE_NAMES[RAID_ICONS .. "ColorPanel" .. tIcon .. "Texture"] = true;
end

for _, tSuffix in ipairs({ "FriendlyTexture", "NeutralTexture", "EnemyTexture", "SolidTexture", "TappedTexture" }) do
	WHITE_NAMES[TARGETS .. "ColorsPanel" .. tSuffix] = true;
end

local sShadows = { };  -- names made white -> { shadow x, shadow y, r, g, b, a } as VuhDo had them

local function whiteName(aSwatch)
	local tName = aSwatch and aSwatch:GetName();
	local tTitle = tName and WHITE_NAMES[tName] and F(tName .. "TitleString");

	if not tTitle then
		return;
	end

	if sShadows[tTitle] == nil then
		local tX, tY = tTitle:GetShadowOffset();
		local tR, tG, tB, tA = tTitle:GetShadowColor();
		sShadows[tTitle] = { tX or 0, tY or 0, tR or 0, tG or 0, tB or 0, tA or 0, aSwatch };
	end

	tTitle:SetTextColor(1, 1, 1);
	tTitle:SetShadowOffset(1, -1);
	tTitle:SetShadowColor(0, 0, 0, 1);
end



-- Controls ----------------------------------------------------------------------

-- A colour swatch: its name on one line, across the swatch (drawn smaller
-- when too long for it: "Caballeros de la Muerte" in a quarter of the window).
local function placeSwatch(aBox, anX, aY, aWidth, aSwatch)
	if not aSwatch then
		return;
	end

	move(aSwatch, aBox, anX, -aY, aWidth, SWATCH_H);

	local tTitle = F(aSwatch:GetName() .. "TitleString");

	if tTitle then
		L.oneLine(tTitle);
		L.save(tTitle, true, true);
		tTitle:SetWidth(aWidth - 8);
		L.moved(tTitle);
		L.fitText(tTitle, aWidth - 12);
	end

	whiteName(aSwatch);
end

-- A column name, centred over its column and resting on the table: on one
-- line when it fits, on two when the column is too narrow for it.
local function placeHeader(aLabel, aBox, anX, aY, aWidth)
	if not aLabel then
		return;
	end

	local tWide = aWidth + 4;
	move(aLabel, aBox, anX - 2, -aY, tWide, HEADER_H);

	local tText = F(aLabel:GetName() .. "Label");

	if tText then
		L.oneLine(tText);
		L.save(tText, true, true);
		tText:ClearAllPoints();
		tText:SetPoint("BOTTOM", aLabel, "BOTTOM", 0, 0);
		tText:SetWidth(tWide);
		tText:SetJustifyH("CENTER");
		L.moved(tText);
	end
end

-- One row of a colour table: the swatch, then a check box per column (nil
-- where VuhDo has none).
local function tableRow(aBox, aY, aSwatch, aChecks, aSwatchX, aSwatchW, aColumnX, aColumnW)
	placeSwatch(aBox, aSwatchX, aY, aSwatchW, aSwatch);

	for tColumn, tCheck in pairs(aChecks) do
		local tMiddle = aColumnX + (tColumn - 0.5) * aColumnW;
		move(tCheck, aBox, math.floor(tMiddle - CHECK_BOX / 2), -math.floor(aY + SWATCH_H / 2 - CHECK_BOX / 2), CHECK_BOX, CHECK_BOX);
	end
end

-- The check boxes of a row by VuhDo's names (aPrefixes: VuhDo writes some
-- names two ways, "Incoming" and "Icoming").
local function checksOf(aPanel, aPrefixes, aSuffixes)
	local tChecks = { };

	for tColumn, tSuffix in ipairs(aSuffixes) do
		for _, tPrefix in ipairs(aPrefixes) do
			local tCheck = F(aPanel .. tPrefix .. tSuffix .. "CheckBox");

			if tCheck then
				tChecks[tColumn] = tCheck;
				break;
			end
		end
	end

	return tChecks;
end



-- Estados ---------------------------------------------------------------------------

local function layoutStates()
	local tSub = F(STATES);

	if not tSub then
		return;
	end

	local tLeftW = math.floor((BOX_W - BOX_GAP) * 2 / 5);
	local tRightW = BOX_W - BOX_GAP - tLeftW;

	-- Anomalías and Varios on the left, one colour a row.
	local A = STATES .. "AnomaliesPanel";
	local tSwatchW = tLeftW - CHECK_X - 4 - 12;
	local tY = FIRST_ROW;

	for _, tName in ipairs({ "Dead", "Offline", "Charmed", "GcD" }) do
		placeSwatch(F(A), CHECK_X + 4, tY, tSwatchW, F(A .. tName .. "Texture"));
		tY = tY + ROW;
	end

	local tAnomaliesH = tY - ROW + SWATCH_H + BOTTOM_PAD;
	K.placeBox(F(A), tSub, LEFT_X, TOP, tLeftW, tAnomaliesH, A .. "AnomaliesLabelLabel");

	local M = STATES .. "MiscPanel";
	placeSwatch(F(M), CHECK_X + 4, FIRST_ROW, tSwatchW, F(M .. "DirectionTexture"));
	K.placeBox(F(M), tSub, LEFT_X, TOP + tAnomaliesH + BOX_GAP, tLeftW, FIRST_ROW + SWATCH_H + BOTTOM_PAD, M .. "TitleLabelLabel");

	-- Perjuicios on the right: one table, its three columns of check boxes.
	local D = STATES .. "DebuffsPanel";
	local tSwatchX, tTableSwatchW = CHECK_X + 4, 160;
	local tColumnX = tSwatchX + tTableSwatchW + 8;
	local tColumnW = math.floor((tRightW - 12 - tColumnX) / 3);

	for tColumn, tSuffix in ipairs({ "BackgroundLabel", "BorderLabel", "GlowLabel" }) do
		placeHeader(F(D .. tSuffix), F(D), tColumnX + (tColumn - 1) * tColumnW, FIRST_ROW - HEADER_UP, tColumnW);
	end

	-- VuhDo's names over its second table (there is one table now).
	for _, tSuffix in ipairs({ "BorderRightLabel", "BorderCol3Label", "GlowRightLabel" }) do
		L.hide(F(D .. tSuffix));
	end

	tY = TABLE_TOP;

	for _, tName in ipairs({ "Poison", "Disease", "Curse", "Custom", "Magic", "Bleed", "Enrage" }) do
		tableRow(F(D), tY, F(D .. tName .. "Texture"), checksOf(D, { tName }, { "Back", "Border", "Glow" }),
			tSwatchX, tTableSwatchW, tColumnX, tColumnW);
		tY = tY + ROW;
	end

	tY = tY - ROW + SWATCH_H;
	local tLines = { tY + SEPARATOR / 2 };
	tY = tY + SEPARATOR;

	local tHalfW = columnWidth(tRightW, 2);
	placeSwatch(F(D), cellX(tHalfW, 1) + 4, tY, cellW(tHalfW, 1) - 4, F(D .. "BarGlowTexture"));
	placeSwatch(F(D), cellX(tHalfW, 2) + 4, tY, cellW(tHalfW, 1) - 4, F(D .. "IconGlowTexture"));
	tY = tY + SWATCH_H;
	tLines[2] = tY + SEPARATOR / 2;
	tY = tY + SEPARATOR;

	-- The dispel overlay, then its type under it (across the box, its value on
	-- one line).
	K.check(F(D), tHalfW, 1, tY, F(D .. "ShowDispelOverlayCheckBox"));
	tY = tY + CHECK_H;
	K.caption(F(D .. "DispelIndicatorTypeLabel"), F(D), tHalfW, 1, 2, tY);
	K.scrollCombo(F(D), tHalfW, 1, 2, tY + CAPTION_H + 2, F(D .. "DispelIndicatorTypeCombo"));
	tY = tY + CAPTION_H + 2 + FIELD_H;

	K.placeBox(F(D), tSub, LEFT_X + tLeftW + BOX_GAP, TOP, tRightW, tY + BOTTOM_PAD, D .. "DebuffsLabelLabel", tLines);
end



-- Modos -------------------------------------------------------------------------------

local MODE_COLUMNS = { "Back", "Text", "Opac", "ClassColor", "Smooth", "TurnAxis" };
local MODE_HEADERS = { "BackgroundLabel", "TextLabel", "OpacityLabel", "ClassColorLabel", "SmoothLabel", "TurnAxisLabel" };
local MODE_ROWS = { { "Irrelevant" }, { "Icoming", "Incoming" }, { "Shield" }, { "Overshield" }, { "HealAbsorb" },
	{ "HealthLoss" }, { "Range" } };

local function layoutModes()
	local tSub = F(MODES);

	if not tSub then
		return;
	end

	-- Modo normal: the table across the window.
	local N = MODES .. "NormalModePanel";
	-- Room for the longest name ("Barra de absorción de sanación").
	local tSwatchX, tSwatchW = CHECK_X + 4, 240;
	local tColumnX = tSwatchX + tSwatchW + 8;
	local tColumnW = math.floor((BOX_W - 12 - tColumnX) / #MODE_COLUMNS);

	for tColumn, tSuffix in ipairs(MODE_HEADERS) do
		placeHeader(F(N .. tSuffix), F(N), tColumnX + (tColumn - 1) * tColumnW, FIRST_ROW - HEADER_UP, tColumnW);
	end

	local tY = TABLE_TOP;

	for _, tPrefixes in ipairs(MODE_ROWS) do
		local tSwatch;

		for _, tPrefix in ipairs(tPrefixes) do
			tSwatch = tSwatch or F(N .. tPrefix .. "Texture");
		end

		tableRow(F(N), tY, tSwatch, checksOf(N, tPrefixes, MODE_COLUMNS), tSwatchX, tSwatchW, tColumnX, tColumnW);
		tY = tY + ROW;
	end

	local tNormalH = tY - ROW + SWATCH_H + BOTTOM_PAD;
	K.placeBox(F(N), tSub, LEFT_X, TOP, BOX_W, tNormalH, N .. "NormalModeLabelLabel");
	local tTop = TOP + tNormalH + BOX_GAP;

	-- Colores de vida (three a row) and Modo de emergencia side by side.
	local tLifeW = math.floor((BOX_W - BOX_GAP) * 3 / 5);
	local tEmergencyW = BOX_W - BOX_GAP - tLifeW;
	local tHeight = FIRST_ROW + ROW + SWATCH_H + BOTTOM_PAD;

	local V = MODES .. "LifeLeftPanel";
	local tThirdW = columnWidth(tLifeW, 3);

	for tColumn, tName in ipairs({ "GoodTexture", "FairTexture", "LowTexture" }) do
		placeSwatch(F(V), cellX(tThirdW, tColumn) + 4, FIRST_ROW, cellW(tThirdW, 1) - 4, F(V .. tName));
	end

	placeSwatch(F(V), cellX(tThirdW, 1) + 4, FIRST_ROW + ROW, cellW(tThirdW, 1) - 4, F(V .. "SolidTexture"));
	K.check(F(V), tThirdW, 2, FIRST_ROW + ROW + SWATCH_H / 2 - CHECK_H / 2, F(V .. "SolidGradientCheckButton"));
	placeSwatch(F(V), cellX(tThirdW, 3) + 4, FIRST_ROW + ROW, cellW(tThirdW, 1) - 4, F(V .. "SolidMaxColorTexture"));
	K.placeBox(F(V), tSub, LEFT_X, tTop, tLifeW, tHeight, V .. "TitleLabelLabel");

	local E = MODES .. "EmergencyModePanel";
	local tSwatchW2 = tEmergencyW - CHECK_X - 4 - 12;
	placeSwatch(F(E), CHECK_X + 4, FIRST_ROW, tSwatchW2, F(E .. "EmergencyTexture"));
	placeSwatch(F(E), CHECK_X + 4, FIRST_ROW + ROW, tSwatchW2, F(E .. "NoEmergencyTexture"));
	K.placeBox(F(E), tSub, LEFT_X + tLifeW + BOX_GAP, tTop, tEmergencyW, tHeight, E .. "TitleLabelLabel");
end



-- Recursos ------------------------------------------------------------------------------

local function layoutPowers()
	local tSub = F(POWERS);
	local P = POWERS .. "PowerTypesPanel";

	if not tSub or not F(P) then
		return;
	end

	local tColumnW = columnWidth(BOX_W, 4);
	local tY = FIRST_ROW;

	for tCnt, tName in ipairs(POWER_ORDER) do
		local tColumn = (tCnt - 1) % 4 + 1;
		tY = FIRST_ROW + math.floor((tCnt - 1) / 4) * ROW;
		placeSwatch(F(P), cellX(tColumnW, tColumn) + 4, tY, cellW(tColumnW, 1) - 4, F(P .. tName .. "Texture"));
	end

	K.placeBox(F(P), tSub, LEFT_X, TOP, BOX_W, tY + SWATCH_H + BOTTOM_PAD, P .. "TitleLabelLabel");
end



-- Auras ---------------------------------------------------------------------------------

local function layoutAuras()
	local tSub = F(AURAS);
	local A = AURAS .. "MainPanel";
	local tMain = F(A);

	if not tSub or not tMain then
		return;
	end

	local tColumnW = columnWidth(BOX_W, 4);
	local tY = FIRST_ROW;

	for tCnt, tSuffix in ipairs({ "ShowTimerCheck", "ShowStacksCheck", "ShowClockCheck", "ShowTooltipCheck", "DispelBorderCheck", "RangeFadeCheck" }) do
		K.check(tMain, tColumnW, (tCnt - 1) % 4 + 1, FIRST_ROW + math.floor((tCnt - 1) / 4) * ROW, F(A .. tSuffix));
	end

	tY = FIRST_ROW + ROW + CHECK_H - 2;
	local tLine = tY + SEPARATOR / 2;
	tY = tY + SEPARATOR;
	-- Two columns each, so their names fit on one line.
	placeSwatch(tMain, cellX(tColumnW, 1) + 4, tY, cellW(tColumnW, 2) - 4, F(A .. "AuraBarDefaultTexture"));
	placeSwatch(tMain, cellX(tColumnW, 3) + 4, tY, cellW(tColumnW, 2) - 4, F(A .. "StackTriangleTexture"));
	local tMainH = tY + SWATCH_H + BOTTOM_PAD;
	K.placeBox(tMain, tSub, LEFT_X, TOP, BOX_W, tMainH, A .. "TitleLabelLabel", { tLine });

	-- Opciones de aviso: VuhDo's caption as the title of a box of Harbinger's.
	local tCaption = F(A .. "WarningLabel");
	local tCaptionText = F(A .. "WarningLabelLabel");
	local tWarning, tWarningTitle = L.ownBox(tMain, "warningBox", tSub, tMain,
		tCaptionText and tCaptionText:GetText() and (tCaptionText:GetText():gsub("%s*\n%s*", " ")), F(A .. "TitleLabelLabel"));
	L.hide(tCaption);

	-- On the right the timer mode under its name and the threshold under it.
	tY = FIRST_ROW;
	K.caption(F(A .. "DurationModeLabel"), tWarning, tColumnW, 3, 2, tY);
	tY = tY + CAPTION_H + 2;
	K.combo(tWarning, tColumnW, 3, 2, tY, F(A .. "DurationModeCombo"));
	-- On the left the two pandemic options level with the drop-down, their
	-- colour level with the threshold's bar.
	K.check(tWarning, tColumnW, 1, tY + (FIELD_H - CHECK_H) / 2, F(A .. "ColorOnPandemicCheck"));
	K.check(tWarning, tColumnW, 2, tY + (FIELD_H - CHECK_H) / 2, F(A .. "FlashOnPandemicCheck"));
	tY = tY + FIELD_H + 6;
	K.slider(tWarning, tColumnW, 3, 2, tY, F(A .. "TimerThresholdSlider"));
	placeSwatch(tWarning, cellX(tColumnW, 1) + 4, tY + K.SLIDER_ROW - K.SLIDER_H / 2 - SWATCH_H / 2, cellW(tColumnW, 2) - 4,
		F(A .. "PandemicColorTexture"));
	K.placeBox(tWarning, tSub, LEFT_X, TOP + tMainH + BOX_GAP, BOX_W, tY + K.SLIDER_ROW + BOTTOM_PAD);
	L.decorateBox(tWarning, tWarningTitle);
	tWarning:Show();
end



-- Clases --------------------------------------------------------------------------------

local function layoutClasses()
	local tSub = F(CLASSES);
	local C = CLASSES .. "ClassColorsPanel";

	if not tSub or not F(C) then
		return;
	end

	-- Three a row: the long names ("Caballeros de la Muerte") fit on one line.
	local tColumnW = columnWidth(BOX_W, 3);
	local tY = FIRST_ROW;

	for tCnt, tClass in ipairs(CLASS_ORDER) do
		tY = FIRST_ROW + math.floor((tCnt - 1) / 3) * ROW;
		placeSwatch(F(C), cellX(tColumnW, (tCnt - 1) % 3 + 1) + 4, tY, cellW(tColumnW, 1) - 4, F(C .. tClass .. "Texture"));
	end

	tY = tY + SWATCH_H;
	local tLine = tY + SEPARATOR / 2;
	tY = tY + SEPARATOR;
	K.field(F(C), tColumnW, 1, 1, tY + (CHECK_H - FIELD_H) / 2, F(C .. "ImportButton"));
	L.centreText(F(C .. "ImportButton"));
	K.check(F(C), tColumnW, 2, tY, F(C .. "PetClassCheckButton"));
	K.placeBox(F(C), tSub, LEFT_X, TOP, BOX_W, tY + CHECK_H + BOTTOM_PAD - 4, C .. "TitleLabelLabel", { tLine });
end



-- Degradados por clase -------------------------------------------------------------------

local function layoutGradients()
	local tSub = F(GRADIENTS);
	local G = GRADIENTS .. "ClassColorsPanel";

	if not tSub or not F(G) then
		return;
	end

	-- Activar first, then each class's two colours side by side, two classes a row.
	local tColumnW = columnWidth(BOX_W, 4);
	K.check(F(G), tColumnW, 1, FIRST_ROW, F(G .. "ClassGradientCheckButton"));
	local tY = FIRST_ROW + CHECK_H - 2;
	local tLine = tY + SEPARATOR / 2;
	tY = tY + SEPARATOR;
	local tTop = tY;

	for tCnt, tClass in ipairs(GRADIENT_ORDER) do
		local tColumn = ((tCnt - 1) % 2) * 2 + 1;
		tY = tTop + math.floor((tCnt - 1) / 2) * ROW;
		placeSwatch(F(G), cellX(tColumnW, tColumn) + 4, tY, cellW(tColumnW, 1) - 4, F(G .. tClass .. "MinTexture"));
		placeSwatch(F(G), cellX(tColumnW, tColumn + 1) + 4, tY, cellW(tColumnW, 1) - 4, F(G .. tClass .. "MaxTexture"));
	end

	K.placeBox(F(G), tSub, LEFT_X, TOP, BOX_W, tY + SWATCH_H + BOTTOM_PAD, G .. "GradientTitleLabelLabel", { tLine });
end



-- Icono de banda --------------------------------------------------------------------------

local function layoutRaidIcons()
	local tSub = F(RAID_ICONS);

	if not tSub then
		return;
	end

	local tLeftW = math.floor((BOX_W - BOX_GAP) * 2 / 5);
	local tRightW = BOX_W - BOX_GAP - tLeftW;

	-- Colores on the left: Activar, Filtrar solo.
	local E = RAID_ICONS .. "EnablePanel";
	local tLeftColumnW = columnWidth(tLeftW, 1);
	K.check(F(E), tLeftColumnW, 1, FIRST_ROW, F(E .. "EnableCheckButton"));
	K.check(F(E), tLeftColumnW, 1, FIRST_ROW + ROW, F(E .. "FilteredCheckButton"));
	K.placeBox(F(E), tSub, LEFT_X, TOP, tLeftW, FIRST_ROW + ROW + CHECK_H + BOTTOM_PAD - 4, E .. "TitleLabelLabel");

	-- The eight icons on the right, Fondo and Texto beside each.
	local C = RAID_ICONS .. "ColorPanel";
	local tSwatchX, tSwatchW = CHECK_X + 4, 160;
	local tColumnX = tSwatchX + tSwatchW + 8;
	local tColumnW = math.floor((tRightW - 12 - tColumnX) / 2);
	placeHeader(F(C .. "BackgroundLabel"), F(C), tColumnX, FIRST_ROW - HEADER_UP, tColumnW);
	placeHeader(F(C .. "TextLabel"), F(C), tColumnX + tColumnW, FIRST_ROW - HEADER_UP, tColumnW);

	-- VuhDo's names over its second column of icons (there is one column here).
	L.hide(F(C .. "BackgroundLabel2"));
	L.hide(F(C .. "TextLabel2"));

	local tY = TABLE_TOP;

	for tIcon = 1, 8 do
		tableRow(F(C), tY, F(C .. tIcon .. "Texture"), checksOf(C, { tostring(tIcon) }, { "Back", "Text" }),
			tSwatchX, tSwatchW, tColumnX, tColumnW);
		tY = tY + ROW;
	end

	K.placeBox(F(C), tSub, LEFT_X + tLeftW + BOX_GAP, TOP, tRightW, tY - ROW + SWATCH_H + BOTTOM_PAD, C .. "RaidIconsLabelLabel");
end



-- Objetivo ----------------------------------------------------------------------------------

local function layoutTargets()
	local tSub = F(TARGETS);

	if not tSub then
		return;
	end

	-- Texto, Objetivo and Fondo one under the other, their options side by side.
	local tColumnW = columnWidth(BOX_W, 4);
	local tTop = TOP;

	local X = TARGETS .. "TextPanel";

	for tColumn, tSuffix in ipairs({ "EnemyRadioButton", "ClassColorRadioButton", "SolidRadioButton" }) do
		K.check(F(X), tColumnW, tColumn, FIRST_ROW, F(X .. tSuffix));
	end

	local tHeight = FIRST_ROW + CHECK_H + BOTTOM_PAD - 4;
	K.placeBox(F(X), tSub, LEFT_X, tTop, BOX_W, tHeight, X .. "TitleLabelLabel");
	tTop = tTop + tHeight + BOX_GAP;

	local O = TARGETS .. "ColorsPanel";

	for tCnt, tSuffix in ipairs({ "FriendlyTexture", "NeutralTexture", "EnemyTexture", "SolidTexture", "TappedTexture" }) do
		placeSwatch(F(O), cellX(tColumnW, (tCnt - 1) % 4 + 1) + 4, FIRST_ROW + math.floor((tCnt - 1) / 4) * ROW, cellW(tColumnW, 1) - 4, F(O .. tSuffix));
	end

	tHeight = FIRST_ROW + ROW + SWATCH_H + BOTTOM_PAD;
	K.placeBox(F(O), tSub, LEFT_X, tTop, BOX_W, tHeight, O .. "TitleLabelLabel");
	tTop = tTop + tHeight + BOX_GAP;

	local B = TARGETS .. "BackgroundPanel";

	for tColumn, tSuffix in ipairs({ "EnemyRadioButton", "ClassColorRadioButton", "GradientRadioButton", "SolidRadioButton" }) do
		K.check(F(B), tColumnW, tColumn, FIRST_ROW, F(B .. tSuffix));
	end

	K.placeBox(F(B), tSub, LEFT_X, tTop, BOX_W, FIRST_ROW + CHECK_H + BOTTOM_PAD - 4, B .. "TitleLabelLabel");
end



-- Everything ------------------------------------------------------------------

local function layoutColors()
	if not L.isActive() or not L.isApplied() then
		return;
	end

	layoutStates();
	layoutModes();
	layoutPowers();
	layoutAuras();
	layoutClasses();
	layoutGradients();
	layoutRaidIcons();
	layoutTargets();
end

table.insert(ns.layouts, layoutColors);

-- For other skins: the shadows back, and VuhDo colours the names again.
table.insert(ns.afterUnlayout, function()
	for tTitle, tShadow in pairs(sShadows) do
		tTitle:SetShadowOffset(tShadow[1], tShadow[2]);
		tTitle:SetShadowColor(tShadow[3], tShadow[4], tShadow[5], tShadow[6]);

		if VUHDO_lnfColorSwatchInitFromModel then
			VUHDO_lnfColorSwatchInitFromModel(tShadow[7]);
		end
	end

	wipe(sShadows);
end);

for _, tName in ipairs({ STATES, MODES, POWERS, AURAS, CLASSES, GRADIENTS, RAID_ICONS, TARGETS }) do
	if _G[tName] then
		_G[tName]:HookScript("OnShow", function()
			layoutColors();
			C_Timer.After(0, layoutColors);
		end);
	end
end

-- VuhDo colours a swatch's name whenever it shows it or its colour changes.
if VUHDO_lnfColorSwatchInitFromModel then
	hooksecurefunc("VUHDO_lnfColorSwatchInitFromModel", function(aSwatch)
		if L.isActive() and L.isApplied() then
			whiteName(aSwatch);
		end
	end);
end
