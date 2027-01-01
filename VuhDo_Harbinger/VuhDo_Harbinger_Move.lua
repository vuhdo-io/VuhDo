-- Harbinger layout of the ¡Mover! tab and of the frames VuhDo draws on the
-- panels while it is open.
--
--   ¡Mover!:   VuhDo makes the window short here (the panels must be seen), so
--              the two boxes stay side by side: Add new Panel with Añadir, and
--              Mantener pulsado para probar with Prueba and the nine group
--              sizes 3 x 3 in VuhDo's order (down the columns), under the
--              title so it does not cover them. Button names centred left of
--              their icon.
--   On the panels: the "x" beside a panel and the "Eliminar" of each group
--              card in red; "Elegir" centred; in the Tipo / Valor window both
--              names in the caption grey, a value too long for its drop-down
--              drawn smaller so it is read whole, its list opened
--              from the drop-down's left end, and Aceptar green.
--
-- As everywhere else, VuhDo's frames are only moved and resized; names and
-- icons in other colours are Harbinger's copies over VuhDo's (hidden). All
-- come back when another skin is chosen.

local _, ns = ...;
local L = ns.L;
local K = ns.panelKit;

if not L or not K or not VuhDoNewOptionsMove then
	return;
end

local P = ns.palette;
local MOVE = "VuhDoNewOptionsMove";

local LEFT_X, TOP, BOX_W = K.LEFT_X, K.TOP, K.BOX_W;
local CHECK_H, FIRST_ROW, BOTTOM_PAD, FIELD_H = K.CHECK_H, K.FIRST_ROW, K.BOTTOM_PAD, K.FIELD_H;
local columnWidth = L.columnWidth;
local centre = L.centreText;

local BOX_GAP = 12;
local ROW = 26;              -- the window is short: rows of radios a little closer
local ICON_TEXT_X = -14;     -- a name centred in the room left of a button's icon
local LIST_DOWN = 22;        -- VuhDo opens its lists this far under the box's top
local RADIOS = { "Current", "Three", "Five", "Ten", "Fifteen", "Twenty", "TwentyFive", "Thirty", "Fourty" };

local function F(aName)
	return _G[aName];
end



-- ¡Mover! ------------------------------------------------------------------------

local function layoutMoveTab()
	local tSub = F(MOVE);
	local A, T = MOVE .. "AddPanelPanel", MOVE .. "TestPanelPanel";
	local tAddW = math.floor((BOX_W - BOX_GAP) / 4);
	local tTestW = BOX_W - BOX_GAP - tAddW;
	local tHeight = FIRST_ROW + 2 * ROW + CHECK_H + BOTTOM_PAD - 4;

	if F(A) then
		K.field(F(A), columnWidth(tAddW, 1), 1, 1, FIRST_ROW + (CHECK_H - FIELD_H) / 2, F(A .. "AddButton"));
		centre(F(A .. "AddButton"), ICON_TEXT_X);
		K.placeBox(F(A), tSub, LEFT_X, TOP, tAddW, tHeight, A .. "AddPanelLabelLabel");
	end

	if F(T) then
		local tColumnW = columnWidth(tTestW, 4);
		K.field(F(T), tColumnW, 1, 1, FIRST_ROW + (CHECK_H - FIELD_H) / 2, F(T .. "TestButton"));
		centre(F(T .. "TestButton"), ICON_TEXT_X);

		-- VuhDo's order, down the columns: actual, 3, 5 / 10, 15, 20 / 25, 30, 40.
		for tCnt, tName in ipairs(RADIOS) do
			K.check(F(T), tColumnW, math.floor((tCnt - 1) / 3) + 2, FIRST_ROW + ((tCnt - 1) % 3) * ROW, F(T .. tName .. "RadioButton"));
		end

		K.placeBox(F(T), tSub, LEFT_X + tAddW + BOX_GAP, TOP, tTestW, tHeight, T .. "TestPanelLabelLabel");
	end
end



-- The frames on the panels -------------------------------------------------------

-- One of VuhDo's icons in another colour: VuhDo's hidden, a copy drawn in its
-- place (VuhDo keeps a tint given to its own icon).
local function colouredIcon(aTexture, aColor)
	if not aTexture then
		return;
	end

	local tCopy = L.decoration(aTexture, "harbingerCopy", function()
		return aTexture:GetParent():CreateTexture(nil, "OVERLAY");
	end);

	tCopy:SetTexture(aTexture:GetTexture());
	tCopy:SetTexCoord(aTexture:GetTexCoord());
	tCopy:ClearAllPoints();

	for tCnt = 1, aTexture:GetNumPoints() do
		tCopy:SetPoint(aTexture:GetPoint(tCnt));
	end

	tCopy:SetSize(aTexture:GetWidth(), aTexture:GetHeight());
	tCopy:SetVertexColor(unpack(aColor));
	L.hide(aTexture);
end

-- A name of VuhDo's in another colour: VuhDo's hidden, a copy drawn in its
-- place (a colour given to VuhDo's own name would stay after a change of skin).
local function colouredCopy(aText, aColor)
	if not aText then
		return;
	end

	local tCopy = L.decoration(aText, "harbingerCopy", function()
		return aText:GetParent():CreateFontString(nil, "OVERLAY");
	end);

	local tFont, tSize, tFlags = aText:GetFont();

	if tFont then
		tCopy:SetFont(tFont, tSize, tFlags or "");
	end

	tCopy:ClearAllPoints();

	for tCnt = 1, aText:GetNumPoints() do
		tCopy:SetPoint(aText:GetPoint(tCnt));
	end

	tCopy:SetSize(aText:GetWidth(), aText:GetHeight());
	tCopy:SetJustifyH(aText:GetJustifyH() or "LEFT");
	tCopy:SetShadowOffset(aText:GetShadowOffset());
	tCopy:SetText(aText:GetText() or "");
	tCopy:SetTextColor(unpack(aColor));
	L.hide(aText);
end

-- The red "x" beside the panel, and on each group card: Eliminar and its "x"
-- red, Elegir centred.
local function styleGroupCards(aPanelNum)
	if not L.isActive() or not L.isApplied() or not aPanelNum then
		return;
	end

	colouredIcon(F("Vd" .. aPanelNum .. "ClrTxuTxu"), P["RED"]);

	local tKey = 1;

	while F("Vd" .. aPanelNum .. "GrpOrd" .. tKey) do
		local tName = "Vd" .. aPanelNum .. "GrpOrd" .. tKey;
		colouredIcon(F(tName .. "RmvTxuTxu"), P["RED"]);
		colouredCopy(F(tName .. "RmvLblLbl"), P["RED"]);
		centre(F(tName .. "ChsBtn"));
		tKey = tKey + 1;
	end
end

-- A value too long for its drop-down is drawn smaller until it fits.
local function fitComboText(aCombo)
	if aCombo then
		L.fitText(F(aCombo:GetName() .. "Text"), aCombo:GetWidth() - 40);
	end
end

-- Tipo / Valor: both names in the caption grey, the values fitted, Aceptar green.
local function styleGroupSelect(aSelect)
	if not aSelect or not L.isActive() or not L.isApplied() then
		return;
	end

	local tName = aSelect:GetName();
	colouredCopy(F(tName .. "TypeLabelLabel"), P["SOFT"]);
	colouredCopy(F(tName .. "ValueLabelLabel"), P["SOFT"]);
	fitComboText(F(tName .. "TyCombo"));
	fitComboText(F(tName .. "VlCombo"));

	if ns.buttons and F(tName .. "OkayButton") then
		ns.buttons.style(F(tName .. "OkayButton"), "primary");
	end
end

local sHooked = { };

local function hookSelect(aParentPanelNum, aPanelNum)
	local tSelect = F("Vd" .. tostring(aParentPanelNum) .. "GrpSel" .. tostring(aPanelNum));

	if not tSelect or sHooked[tSelect] then
		return;
	end

	sHooked[tSelect] = true;
	tSelect:HookScript("OnShow", function(self)
		styleGroupSelect(self);
		C_Timer.After(0, function() styleGroupSelect(self); end);
	end);
end



-- Everything ------------------------------------------------------------------

-- On a change of skin VuhDo restyles only the cards' icons and names, not
-- the cards: VuhDo styles the cards, the Tipo / Valor windows and their icons
-- again with the skin now chosen (Harbinger, or the one chosen after it).
local function restyleCards()
	for tPanelNum = 1, VUHDO_MAX_PANELS or 10 do
		for _, tKind in ipairs({ "GrpOrd", "GrpSel" }) do
			local tKey = 1;

			while VUHDO_lnfSkinApplyToFrameTree and F("Vd" .. tPanelNum .. tKind .. tKey) do
				VUHDO_lnfSkinApplyToFrameTree(F("Vd" .. tPanelNum .. tKind .. tKey));
				tKey = tKey + 1;
			end
		end

		if VUHDO_lnfSkinStyleMovePanelConfigIcons then
			VUHDO_lnfSkinStyleMovePanelConfigIcons(tPanelNum);
		end
	end
end

local sCardsStyled = false;  -- the cards restyled since Harbinger was chosen

local function layoutMove()
	if not L.isActive() or not L.isApplied() then
		return;
	end

	layoutMoveTab();

	if not sCardsStyled then
		sCardsStyled = true;
		restyleCards();
	end
end

table.insert(ns.layouts, layoutMove);

table.insert(ns.afterUnlayout, function()
	sCardsStyled = false;
	restyleCards();
end);

VuhDoNewOptionsMove:HookScript("OnShow", function()
	layoutMove();
	C_Timer.After(0, layoutMove);
end);

-- VuhDo styles the icons and names of the cards whenever it places them: once
-- through this function, once through a hook on placing them it took first.
for _, tFunction in ipairs({ "VUHDO_lnfSkinStyleMovePanelConfigIcons", "VUHDO_positionAllGroupConfigPanels" }) do
	if _G[tFunction] then
		hooksecurefunc(tFunction, styleGroupCards);
	end
end

if VUHDO_getOrCreateGroupSelectPanel then
	hooksecurefunc("VUHDO_getOrCreateGroupSelectPanel", hookSelect);
end

-- VuhDo opens a list under the right end of its drop-down, growing to the
-- left: here, beside the narrow card, it opens from the left end instead.
if VUHDO_lnfComboButtonClicked then
	hooksecurefunc("VUHDO_lnfComboButtonClicked", function(aButton)
		local tCombo = aButton and aButton:GetParent();
		local tName = tCombo and tCombo:GetName();

		if not tName or not tName:find("^Vd%d+GrpSel%d+") or not L.isActive() or not L.isApplied() then
			return;
		end

		local tList, tLeft = F(tName .. "SelectPanel"), F(tName .. "Left");

		if tList and tLeft then
			L.save(tList);
			tList:ClearAllPoints();
			tList:SetPoint("TOPLEFT", tLeft, "TOPLEFT", 0, -LIST_DOWN);
			L.moved(tList);
		end
	end);
end

-- A new value chosen: fitted again.
if VUHDO_lnfComboSetSelectedValue then
	hooksecurefunc("VUHDO_lnfComboSetSelectedValue", function(aCombo)
		local tName = aCombo and aCombo:GetName();

		if tName and tName:find("^Vd%d+GrpSel%d+") and L.isActive() and L.isApplied() then
			fitComboText(aCombo);
		end
	end);
end
