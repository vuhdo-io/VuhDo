-- Harbinger layout of the Herram. (tools) sub-tabs.
--
--   Perfiles:    Perfiles across the window: the profile drop-down with its
--                four buttons on its right, the name under it with Perfil
--                predeterminado and Guardar on its right; Activate due to
--                group size with the nine sizes 3 x 3 across the window and,
--                under a grey line, the four specs in one row; Opciones and
--                Send Profile side by side (across the window they do not
--                fit); VuhDo's note last, larger.
--   Key Layouts: the same order as Perfiles (drop-down and four buttons, name
--                and Guardar como..., VuhDo's names above both fields; Update,
--                which VuhDo shows only when there is one, beside Guardar
--                como...), the specs, then Disposición
--                predeterminada (too long beside Guardar como...) with the
--                HoT options; Send Layout across the window.
--   Sync:        the source profile on top, the two trees side by side with
--                Añadir, Reemplazar and Fan out between them, each tree's
--                buttons under it.
--   Share:       Receive Data across the window.
--   Asistente de panel: both boxes across the window in VuhDo's reading
--                order; Aplicar on the footer left, as Aplicar a todo.
--   Reiniciar:   the boxes with many buttons across the window, the short
--                ones two a row (VuhDo's order, Todos before Skin), the reset
--                buttons red; restoring the default key layouts deletes
--                nothing, so its button is not red.
--
-- Two-line names on one line; Eliminar red. The Export / Import and Share...
-- windows look like the other dialogs. As everywhere else, VuhDo's
-- frames are only moved and resized; each one gets its original place back
-- when another skin is chosen.

local _, ns = ...;
local L = ns.L;
local K = ns.panelKit;

if not L or not K or not VuhDoNewOptionsToolsSkins then
	return;
end

local move, centreText, oneLineButton = L.move, L.centreText, L.oneLineButton;

local SKINS, KEYS, SYNC = "VuhDoNewOptionsToolsSkins", "VuhDoNewOptionsToolsKeyLayouts", "VuhDoNewOptionsToolsExport";
local SHARE, WIZARD, RESET = "VuhDoNewOptionsToolsShare", "VuhDoNewOptionsToolsWizard", "VuhDoNewOptionsToolsReset";

local LEFT_X, TOP, BOX_W, MAX_BOTTOM = K.LEFT_X, K.TOP, K.BOX_W, K.MAX_BOTTOM;
local CHECK_X, CHECK_H, FIRST_ROW, SEPARATOR, BOTTOM_PAD = K.CHECK_X, K.CHECK_H, K.FIRST_ROW, K.SEPARATOR, K.BOTTOM_PAD;
local FIELD_H, CAPTION_H = K.FIELD_H, K.CAPTION_H;
local columnWidth, cellX, cellW = L.columnWidth, L.cellX, L.cellW;

local BOX_GAP = 12;
local ROW = 28;             -- rows of check boxes
local BUTTON_GAP = 6;
local CHECK_BOX = 36;       -- a check box's picture and the gap to its name
local CHECK_BOX_H = FIRST_ROW + CHECK_H + BOTTOM_PAD - 4;  -- a box with one row of check boxes
local FIELD_BOX_H = FIRST_ROW + FIELD_H + BOTTOM_PAD;      -- a box with one row of buttons
local NOTE_SCALE = 1.15;
local ICON_TEXT_X = -14;    -- a name centred in the room left of a button's icon

local function F(aName)
	return _G[aName];
end



-- Controls ----------------------------------------------------------------------

local function button(aBox, anX, aY, aWidth, aButton, aStyle)
	if not aButton then
		return;
	end

	move(aButton, aBox, anX, -aY, aWidth, FIELD_H);
	oneLineButton(aButton);
	centreText(aButton);

	if aStyle and ns.buttons then
		ns.buttons.style(aButton, aStyle);
	end
end

-- Names too long for their red buttons (Reiniciar) are drawn smaller, all of
-- them by the same amount so they still look alike.
local function fitButtonNames(aButtons)
	local tScale = 1;
	local tLabels = { };

	for _, tButton in ipairs(aButtons) do
		local tDrawing = L.existingDecoration(tButton, "harbingerButton");
		local tLabel = tDrawing and tDrawing["label"];

		if tLabel and tLabel.SetTextScale and tLabel.GetUnboundedStringWidth then
			tLabel:SetTextScale(1);
			local tWidth = tLabel:GetUnboundedStringWidth() or 0;
			local tRoom = tButton:GetWidth() - 12;

			if tWidth > tRoom and tRoom > 0 then
				tScale = math.min(tScale, tRoom / tWidth);
			end

			tLabels[#tLabels + 1] = tLabel;
		end
	end

	for _, tLabel in ipairs(tLabels) do
		tLabel:SetTextScale(math.max(L.MIN_TEXT_SCALE, tScale));
	end
end

-- Buttons side by side in the room of aSpan columns.
local function buttonRow(aBox, aColumnW, aColumn, aSpan, aY, aButtons, aStyles)
	local tX = cellX(aColumnW, aColumn) + 4;
	local tRoom = cellW(aColumnW, aSpan) - 4;
	local tWidth = math.floor((tRoom - (#aButtons - 1) * BUTTON_GAP) / #aButtons);

	for tCnt, tButton in ipairs(aButtons) do
		button(aBox, tX + (tCnt - 1) * (tWidth + BUTTON_GAP), aY, tWidth, tButton, aStyles and aStyles[tCnt]);
	end

	return { ["x"] = tX, ["width"] = tWidth };
end

-- A check box whose name needs aSpan columns.
local function wideCheck(aBox, aColumnW, aColumn, aSpan, aY, aButton)
	if not aButton then
		return;
	end

	local tWidth = cellW(aColumnW, aSpan);
	move(aButton, aBox, cellX(aColumnW, aColumn), -aY, tWidth, CHECK_H);
	L.joinLabel(aButton);
	L.placeCheckText(aButton, tWidth - CHECK_BOX);
end

-- A box of buttons (Reiniciar), its buttons in the first of aColumns columns:
-- red ones (added to aReds), or plain ones when the suffix is in aPlain.
local function buttonBox(aSub, aPanel, anX, aTop, aWidth, aColumns, aSuffixes, aPlain, aReds)
	local tBox = F(aPanel);

	if not tBox then
		return;
	end

	local tColumnW = columnWidth(aWidth, aColumns);

	for tColumn, tSuffix in ipairs(aSuffixes) do
		local tButton = F(aPanel .. tSuffix);
		local tWidth = cellW(tColumnW, 1) - 4;
		local tIsPlain = aPlain and aPlain[tSuffix];
		button(tBox, cellX(tColumnW, tColumn) + 4, FIRST_ROW, tWidth, tButton, not tIsPlain and "danger" or nil);

		if tIsPlain then
			L.fitText(tButton and F(tButton:GetName() .. "Text"), tWidth - 12);
		else
			aReds[#aReds + 1] = tButton;
		end
	end

	K.placeBox(tBox, aSub, anX, aTop, aWidth, FIELD_BOX_H, aPanel .. "TitleLabelLabel");
end

-- Send Profile / Send Layout: VuhDo's Share... button (with its envelope) in
-- the first column.
local function shareBox(aSub, aPanel, anX, aTop, aWidth, aColumns)
	local tBox = F(aPanel);

	if not tBox then
		return aTop;
	end

	K.field(tBox, columnWidth(aWidth, aColumns or 4), 1, 1, FIRST_ROW, F(aPanel .. "ShareButton"));
	centreText(F(aPanel .. "ShareButton"), ICON_TEXT_X);
	K.placeBox(tBox, aSub, anX, aTop, aWidth, FIELD_BOX_H, aPanel .. "TitleLabelLabel");
	return aTop + FIELD_BOX_H;
end



-- Perfiles ----------------------------------------------------------------------

local PROFILES_H = FIRST_ROW + 2 * (CAPTION_H + 2 + FIELD_H) + 6 + BOTTOM_PAD;
local GROUP_H = FIRST_ROW + 3 * ROW + SEPARATOR + CHECK_H + BOTTOM_PAD - 4;
local NOTE_H = 18;

local function layoutSkins()
	local tSub = F(SKINS);
	local tLeft, tWidth, tTop = LEFT_X, BOX_W, TOP;

	-- Perfiles: the drop-down and its four buttons, the name, the default
	-- check box and Guardar.
	local P = SKINS .. "LoadSavePanel";
	local tColumnW = columnWidth(tWidth, 4);
	local tY = FIRST_ROW;
	K.caption(F(P .. "SelectProfileLabel"), F(P), tColumnW, 1, 2, tY);
	tY = tY + CAPTION_H + 2;
	K.combo(F(P), tColumnW, 1, 2, tY, F(P .. "ProfileComboBox"));
	local tFour = buttonRow(F(P), tColumnW, 3, 2, tY, { F(P .. "ProfileLoadButton"), F(P .. "ProfileDeleteButton"),
		F(P .. "ProfileExportButton"), F(P .. "ProfileImportButton") }, { nil, "danger" });
	tY = tY + FIELD_H + 6;
	K.caption(F(P .. "EnterProfileNameLabel"), F(P), tColumnW, 1, 2, tY);
	tY = tY + CAPTION_H + 2;
	K.field(F(P), tColumnW, 1, 2, tY, F(P .. "EnterProfileNameEditBox"));
	-- Guardar under Importar, as wide; Perfil predeterminado on one line in
	-- the room left of it.
	local tSaveX = tFour["x"] + 3 * (tFour["width"] + BUTTON_GAP);
	local tCheckX = cellX(tColumnW, 3);
	local tCheck = F(P .. "DefaultProfileCheckButton");

	if tCheck then
		local tCheckW = tSaveX - BUTTON_GAP - tCheckX;
		move(tCheck, F(P), tCheckX, -(tY + FIELD_H / 2 - CHECK_H / 2), tCheckW, CHECK_H);
		L.joinLabel(tCheck);
		L.placeCheckText(tCheck, tCheckW - CHECK_BOX);
	end

	button(F(P), tSaveX, tY, tFour["width"], F(P .. "ProfileSaveButton"));
	K.placeBox(F(P), tSub, tLeft, tTop, tWidth, PROFILES_H, P .. "TitleLabelLabel");
	tTop = tTop + PROFILES_H + BOX_GAP;

	-- The nine group sizes 3 x 3, a grey line, the four specs in one row.
	local A = SKINS .. "AutoEnablePanel";
	local tThirdW = columnWidth(tWidth, 3);

	for tCnt, tSize in ipairs({ "1", "3", "5", "10", "15", "20", "25", "30", "40" }) do
		K.check(F(A), tThirdW, (tCnt - 1) % 3 + 1, FIRST_ROW + math.floor((tCnt - 1) / 3) * ROW, F(A .. tSize .. "CheckButton"));
	end

	tY = FIRST_ROW + 2 * ROW + CHECK_H - 2;
	local tLine = tY + SEPARATOR / 2;
	tY = tY + SEPARATOR;

	for tSpec = 1, 4 do
		wideCheck(F(A), tColumnW, tSpec, 1, tY, F(A .. "Spec" .. tSpec .. "CheckButton"));
	end

	K.placeBox(F(A), tSub, tLeft, tTop, tWidth, GROUP_H, A .. "TitleLabelLabel", { tLine });
	tTop = tTop + GROUP_H + BOX_GAP;

	-- Opciones and Send Profile side by side, as high as each other.
	local O = SKINS .. "SettingsPanel";
	local tHalf = math.floor((tWidth - BOX_GAP) / 2);
	local tHalfColumnW = columnWidth(tHalf, 2);
	K.check(F(O), tHalfColumnW, 1, FIRST_ROW, F(O .. "AlwaysOverwriteCheckButton"));
	K.check(F(O), tHalfColumnW, 2, FIRST_ROW, F(O .. "LockCheckButton"));
	K.placeBox(F(O), tSub, tLeft, tTop, tHalf, CHECK_BOX_H, O .. "TitleLabelLabel");
	shareBox(tSub, SKINS .. "SharePanel", tLeft + tHalf + BOX_GAP, tTop, tWidth - tHalf - BOX_GAP, 2);
	local tShare = F(SKINS .. "SharePanel");

	if tShare then
		tShare:SetHeight(CHECK_BOX_H);
	end

	tTop = tTop + CHECK_BOX_H + 8;

	-- VuhDo's note last, across the window and a little larger.
	local tNote = F(SKINS .. "AdviceLabel");
	local tNoteText = F(SKINS .. "AdviceLabelLabel");

	if tNote and tNoteText then
		move(tNote, tSub, tLeft + 4, -tTop, tWidth - 8, NOTE_H);
		L.anchorLabel(tNote, tWidth - 8);
		L.scaleText(tNoteText, NOTE_SCALE);
	end
end



-- Key Layouts ------------------------------------------------------------------------

local function layoutKeyLayouts()
	local tSub = F(KEYS);
	local S = KEYS .. "StorePanel";
	local tColumnW = columnWidth(BOX_W, 4);

	-- The layout and its four buttons, the name and Guardar como..., VuhDo's
	-- names above both fields.
	local tY = FIRST_ROW;
	K.caption(F(S .. "LayoutComboLabel"), F(S), tColumnW, 1, 2, tY);
	tY = tY + CAPTION_H + 2;
	K.combo(F(S), tColumnW, 1, 2, tY, F(S .. "LayoutCombo"));
	buttonRow(F(S), tColumnW, 3, 2, tY, { F(S .. "ApplyButton"), F(S .. "DeleteButton"), F(S .. "ExportButton"), F(S .. "ImportButton") },
		{ nil, "danger" });
	tY = tY + FIELD_H + 6;
	K.caption(F(S .. "SaveAsLabel"), F(S), tColumnW, 1, 2, tY);
	tY = tY + CAPTION_H + 2;
	K.field(F(S), tColumnW, 1, 2, tY, F(S .. "SaveAsEditBox"));
	button(F(S), cellX(tColumnW, 3) + 4, tY, cellW(tColumnW, 1) - 4, F(S .. "SaveAsButton"));
	-- VuhDo shows Update only when the chosen default layout has a newer version.
	button(F(S), cellX(tColumnW, 4) + 4, tY, cellW(tColumnW, 1) - 4, F(S .. "UpdateButton"));
	tY = tY + FIELD_H;
	local tLines = { tY + SEPARATOR / 2 };
	tY = tY + SEPARATOR;

	-- The specs, a grey line, then Disposición predeterminada and the HoT options.
	for tSpec = 1, 4 do
		wideCheck(F(S), tColumnW, tSpec, 1, tY, F(S .. "Spec" .. tSpec .. "CheckButton"));
	end

	tY = tY + CHECK_H - 2;
	tLines[2] = tY + SEPARATOR / 2;
	tY = tY + SEPARATOR;
	wideCheck(F(S), tColumnW, 1, 2, tY, F(S .. "DefaultLayoutCheckButton"));
	K.check(F(S), tColumnW, 3, tY, F(S .. "LoadAurasCheckButton"));
	K.check(F(S), tColumnW, 4, tY, F(S .. "LoadAurasOnlyAnchorsCheckButton"));

	local tHeight = tY + CHECK_H + BOTTOM_PAD - 4;
	K.placeBox(F(S), tSub, LEFT_X, TOP, BOX_W, tHeight, S .. "TitleLabelLabel", tLines);
	shareBox(tSub, KEYS .. "SharePanel", LEFT_X, TOP + tHeight + BOX_GAP, BOX_W);
end



-- Sync ----------------------------------------------------------------------------------

local SYNC_MIDDLE_W = 140;  -- Añadir, Reemplazar, Fan out
local SYNC_GAP = 12;
local TREE_BAR = 14;        -- VuhDo's scroll bar sticks out of the tree on its right

local function layoutSync()
	local tSub = F(SYNC);
	local S = SYNC .. "SyncPanel";
	local tBox = F(S);

	if not tBox then
		return;
	end

	local tHeight = MAX_BOTTOM - TOP;
	local tColumnW = columnWidth(BOX_W, 4);

	-- The source profile.
	local tY = FIRST_ROW;
	K.caption(F(S .. "SourceLabel"), tBox, tColumnW, 1, 2, tY);
	tY = tY + CAPTION_H + 2;
	K.combo(tBox, tColumnW, 1, 2, tY, F(S .. "SourceComboBox"));
	tY = tY + FIELD_H + 8;

	-- The two trees with the middle column between them.
	local tLeftX = CHECK_X + 4;
	local tSideW = math.floor((BOX_W - 12 - tLeftX - SYNC_MIDDLE_W - 2 * SYNC_GAP) / 2);
	local tMiddleX = tLeftX + tSideW + SYNC_GAP;
	local tRightX = tMiddleX + SYNC_MIDDLE_W + SYNC_GAP;
	local tTreeTop = tY + CAPTION_H + 2;
	local tButtonsY = tHeight - BOTTOM_PAD - FIELD_H;
	local tTreeH = tButtonsY - 8 - tTreeTop;

	for _, tSide in ipairs({ { tLeftX, "SettingsLabel", "SettingsTree", { "SettingsAllButton", "SettingsNoneButton" } },
			{ tRightX, "DestLabel", "DestTree", { "DestAllButton", "DestMineButton", "DestNoneButton" } } }) do
		local tX = tSide[1];
		local tLabel = F(S .. tSide[2]);
		move(tLabel, tBox, tX, -tY, tSideW, CAPTION_H);
		L.anchorLabel(tLabel, tSideW);

		local tTree = F(S .. tSide[3]);
		move(tTree, tBox, tX, -tTreeTop, tSideW - TREE_BAR, tTreeH);

		if tTree and VUHDO_lnfCheckTreeRefresh then
			VUHDO_lnfCheckTreeRefresh(tTree);
		end

		local tButtons = tSide[4];
		local tWidth = math.floor((tSideW - (#tButtons - 1) * BUTTON_GAP) / #tButtons);

		for tCnt, tSuffix in ipairs(tButtons) do
			button(tBox, tX + (tCnt - 1) * (tWidth + BUTTON_GAP), tButtonsY, tWidth, F(S .. tSuffix));
		end
	end

	-- Añadir, Reemplazar and Fan out in the middle of the trees' height.
	local tMiddleY = tTreeTop + math.floor(tTreeH / 2) - 48;
	move(F(S .. "AddButton"), tBox, tMiddleX, -tMiddleY, SYNC_MIDDLE_W, FIELD_H + 4);
	move(F(S .. "ReplaceButton"), tBox, tMiddleX, -(tMiddleY + FIELD_H + 4 + 8), SYNC_MIDDLE_W, FIELD_H + 4);

	for _, tSuffix in ipairs({ "AddButton", "ReplaceButton" }) do
		centreText(F(S .. tSuffix), ICON_TEXT_X);
	end

	local tFanOut = F(S .. "FanOutCheckButton");

	if tFanOut then
		move(tFanOut, tBox, tMiddleX - 4, -(tMiddleY + 2 * (FIELD_H + 4 + 8)), SYNC_MIDDLE_W + 4, CHECK_H);
		L.joinLabel(tFanOut);
		L.placeCheckText(tFanOut, SYNC_MIDDLE_W + 4 - CHECK_BOX);
	end

	K.placeBox(tBox, tSub, LEFT_X, TOP, BOX_W, tHeight, S .. "TitleLabelLabel");
end



-- Share, Asistente de panel ------------------------------------------------------------

local function layoutShare()
	-- VuhDo's name, sic.
	local R = SHARE .. "ReveivePanel";

	if not F(R) then
		return;
	end

	K.check(F(R), columnWidth(BOX_W, 4), 1, FIRST_ROW, F(R .. "EnableCheckButton"));
	K.placeBox(F(R), F(SHARE), LEFT_X, TOP, BOX_W, CHECK_BOX_H, R .. "TitleLabelLabel");
end

local function layoutWizard()
	local tSub = F(WIZARD);
	local tColumnW = columnWidth(BOX_W, 4);

	-- VuhDo's reading order: row by row.
	local A = WIZARD .. "AdditionalPanel";

	for tCnt, tSuffix in ipairs({ "MainTanksCheckButton", "PetsCheckButton", "PlayerTargetsCheckButton", "VehiclesCheckButton", "BossesCheckButton" }) do
		K.check(F(A), tColumnW, (tCnt - 1) % 4 + 1, FIRST_ROW + math.floor((tCnt - 1) / 4) * ROW, F(A .. tSuffix));
	end

	local tHeight = CHECK_BOX_H + ROW;
	K.placeBox(F(A), tSub, LEFT_X, TOP, BOX_W, tHeight, A .. "AdditionalLabelLabel");

	local M = WIZARD .. "MainPanel";

	for tColumn, tSuffix in ipairs({ "GroupsRadioButton", "RolesRadioButton", "ClassesRadioButton", "UnsortRadioButton" }) do
		K.check(F(M), tColumnW, tColumn, FIRST_ROW, F(M .. tSuffix));
	end

	K.placeBox(F(M), tSub, LEFT_X, TOP + tHeight + BOX_GAP, BOX_W, CHECK_BOX_H, M .. "MainPanelLabelLabel");

	-- Aplicar on the left of the footer, like Aplicar a todo in Paneles.
	L.footerLeft(F(WIZARD .. "ApplyButton"), 140, ICON_TEXT_X);
end



-- Reiniciar ----------------------------------------------------------------------------

-- VuhDo's boxes of buttons above its drop-down of skins, one or two a row (two
-- share the row with two columns of buttons each).
local RESET_ROWS = {
	{ { "MiscPanel", { "LangueageButton", "PanelPositionsButton", "PerPanelButton", "SpellsButton" } } },
	{ { "ColorsPanel", { "ClassColorsButton", "DebuffColorsButton", "RaidIconColorsButton" } } },
	{ { "BuffsHotsPanel", { "BuffWatchButton", "CustomDebuffsButton" } }, { "BouquetsPanel", { "DefaultBouquetsButton", "IndicatorsButton" } } },
	{ { "DefaultKeyLayoutsPanel", { "ResetDefaultKeyLayoutsButton", "RestoreDefaultKeyLayoutsButton" } }, { "AllPanel", { "EverythingButton" } } },
};
local RESET_PLAIN = { ["RestoreDefaultKeyLayoutsButton"] = true };

local function layoutReset()
	local tSub = F(RESET);
	local R = RESET;
	local tTop = TOP;
	local tButtons = { };

	local tHalf = math.floor((BOX_W - BOX_GAP) / 2);

	for _, tRow in ipairs(RESET_ROWS) do
		for tCnt, tBox in ipairs(tRow) do
			buttonBox(tSub, R .. tBox[1], LEFT_X + (tCnt - 1) * (tHalf + BOX_GAP), tTop, #tRow == 1 and BOX_W or tHalf, #tRow == 1 and 4 or 2,
				tBox[2], RESET_PLAIN, tButtons);
		end

		tTop = tTop + FIELD_BOX_H + BOX_GAP;
	end

	fitButtonNames(tButtons);

	-- Skin: VuhDo's drop-down of skins, the last box.
	local S = R .. "SkinPanel";

	if F(S) then
		K.combo(F(S), columnWidth(BOX_W, 4), 1, 1, FIRST_ROW, F(S .. "ThemeCombo"));
		K.placeBox(F(S), tSub, LEFT_X, tTop, BOX_W, FIELD_BOX_H, S .. "TitleLabelLabel");
	end
end



-- Everything ------------------------------------------------------------------

local function layoutTools()
	if not L.isActive() or not L.isApplied() then
		return;
	end

	layoutSkins();
	layoutKeyLayouts();
	layoutSync();
	layoutShare();
	layoutWizard();
	layoutReset();
end

table.insert(ns.layouts, layoutTools);

-- "Esp. 1\n(Sagr)": VuhDo writes the spec name under the number whenever it
-- shows the check box; here on one line.
local function oneLineSpec(aButton)
	if not L.isActive() or not L.isApplied() or not aButton then
		return;
	end

	local tLabel = F(aButton:GetName() .. "Label");
	local tText = tLabel and tLabel:GetText();

	if tText and tText:find("\n") then
		L.setText(tLabel, (tText:gsub("%s*\n%s*", " ")));
	end
end

for _, tFunction in ipairs({ "VUHDO_skinsInitAutoCheckButton", "VUHDO_keyLayoutInitSpecCheckButton" }) do
	if _G[tFunction] then
		hooksecurefunc(tFunction, oneLineSpec);
	end
end

-- Share...: VuhDo's window to send a profile or key layout, in the Harbinger
-- look like the other dialogs: titles with the green mark, Aceptar green and
-- Cancelar red at the bottom right (Cancelar alone while sending), the options
-- window dimmed while it is open.
local SHARE_DIALOG = "VuhDoLnfShareDialog";
local DIALOG_BUTTON_W = 96;

local function layoutShareDialog()
	local tDialog = F(SHARE_DIALOG);
	local R, T = SHARE_DIALOG .. "RootPane", SHARE_DIALOG .. "TransmitPane";

	if not tDialog or not L.isActive() or not L.isApplied() or not ns.buttons then
		return;
	end

	if F(R) then
		L.decorateBox(F(R), R .. "TitleLabelLabel");
		local tOkay, tCancel = F(R .. "OkayButton"), F(R .. "CancelButton");
		move(tOkay, F(R), -12, 12, DIALOG_BUTTON_W, FIELD_H, "BOTTOMRIGHT", "BOTTOMRIGHT");
		move(tCancel, tOkay, -8, 0, DIALOG_BUTTON_W, FIELD_H, "RIGHT", "LEFT");
		ns.buttons.style(tOkay, "primary");
		ns.buttons.style(tCancel, "danger");
	end

	if F(T) then
		L.decorateBox(F(T), T .. "TitleLabelLabel");
		local tCancel = F(T .. "CancelButton");
		move(tCancel, F(T), 0, 12, DIALOG_BUTTON_W, FIELD_H, "BOTTOM", "BOTTOM");
		ns.buttons.style(tCancel, "danger");
	end

	if ns.dialogs then
		ns.dialogs.decorate(tDialog);
	end
end

if _G[SHARE_DIALOG] and ns.dialogs then
	_G[SHARE_DIALOG]:HookScript("OnShow", function(self)
		if L.isActive() and L.isApplied() then
			layoutShareDialog();
			ns.dialogs.showDim(self);
		end
	end);

	_G[SHARE_DIALOG]:HookScript("OnHide", ns.dialogs.hideDim);
end

-- "Exportar Pala Raid", "Share Pala Raid": the name of what is exported or
-- shared in green. VuhDo writes the title whenever it opens the window.
local function greenName(aDialog)
	local tTitle = aDialog and F(aDialog:GetName() .. "RootPaneTitleLabelLabel");
	local tText = tTitle and tTitle:GetText();

	if not tText or tText:find("|c", 1, true) or not L.isActive() or not L.isApplied() then
		return;
	end

	for _, tAction in ipairs({ VUHDO_I18N_EXPORT or "Export", VUHDO_I18N_SHARE or "Share" }) do
		if tText:sub(1, #tAction + 1) == tAction .. " " and #tText > #tAction + 1 then
			L.setText(tTitle, tAction .. " " .. ns.GREEN_CODE .. tText:sub(#tAction + 2) .. "|r");
			return;
		end
	end
end

for _, tName in ipairs({ SHARE_DIALOG, SKINS .. "ExportFrame", KEYS .. "ExportFrame", "VuhDoNewOptionsGeneralBouquetExportFrame" }) do
	if _G[tName] then
		_G[tName]:HookScript("OnShow", greenName);
	end
end

-- Export / Import of a profile or key layout: VuhDo's windows in the
-- Harbinger look (as in Auras), the options window dimmed while one is open.
for _, tName in ipairs({ SKINS .. "ExportFrame", SKINS .. "ImportFrame", KEYS .. "ExportFrame", KEYS .. "ImportFrame" }) do
	local tDialog = _G[tName];

	if tDialog and ns.dialogs then
		tDialog:HookScript("OnShow", function(self)
			if L.isActive() and L.isApplied() then
				ns.dialogs.layout(self);
				ns.dialogs.showDim(self);
			end
		end);

		tDialog:HookScript("OnHide", ns.dialogs.hideDim);
	end
end

for _, tName in ipairs({ SKINS, KEYS, SYNC, SHARE, WIZARD, RESET }) do
	if _G[tName] then
		_G[tName]:HookScript("OnShow", function()
			layoutTools();
			C_Timer.After(0, layoutTools);
		end);
	end
end
