-- Harbinger layout for the VuhDo options window.
--
-- While the Harbinger skin is active:
--   * the main tabs become a list with icons in a sidebar on the left,
--   * the sub-tabs of the active tab are listed right below it, indented,
--   * the options tooltip gets the option name as a title and Harbinger colours.
--
-- Only positions and colours of existing VuhDo frames change, at runtime.
-- Every moved frame remembers its original position and gets it back when
-- another skin is chosen. No VuhDo file and no player setting is touched.
--
-- VuhDo records how each tab looked the first time it styles it, and uses
-- that record to restore the tab for other skins. A tab is therefore only
-- restyled here after VuhDo has styled it once (see "decorated").

local _, ns = ...;

if not ns.palette or not VuhDoNewOptionsTabbedFrame then
	return;
end

local P = ns.palette;

-- Each layout file adds its tab's layout here (in .toc order), and here what
-- must happen once VuhDo's frames have their places back for other skins.
ns.layouts = { };
ns.afterUnlayout = { };

-- Main tabs in their original left-to-right order.
local MAIN_TABS = { "General", "Spells", "Buffs", "Auras", "Panels", "Colors", "Tools", "Move" };

local RAIL_WIDTH = 160;
local RAIL_GAP = -6;      -- negative: the sidebar overlaps the window's left edge
local RAIL_BOTTOM = 47;   -- level with the bottom of the Okay/Cancel panel
local TAB_HEIGHT = 24;
local SUB_HEIGHT = 20;
local CAPTION_HEIGHT = 16;
local HEADER_HEIGHT = 36;
-- Everything in the header is centred on this line: the middle of the header
-- below its 2-pixel green top line.
local HEADER_MIDDLE = -1;
local HEADER_ROW_LEFT = 12 + 170 + 16;   -- right of the search box
local HEADER_ROW_RIGHT = 10 + 30 + 6 + 90 + 16;  -- left of the scale slider
local SUB_INDENT = 24;
local WHITE = "Interface\\Buttons\\WHITE8X8";
local ICON_PATH = ns.ADDON_PATH .. "Images\\tab_";

local sFrame = VuhDoNewOptionsTabbedFrame;
local sRail;
local sGuide;
local sApplied = false;
local sGuard = false;
local sSaved = { };
local sMoved = { };
local sLevels = { };
local resetTooltip;
local placeCheckText, decorateHint;
local decoration, existingDecoration;



local function isActive()
	return VUHDO_lnfSkinGetActive and VUHDO_lnfSkinGetActive() == ns.SKIN_NAME;
end

local function tabButton(anId)
	return _G["VuhDoNewOptionsTabbedFrameTabsPanel" .. anId .. "RadioButton"];
end

local function isMainTab(aButton)
	for _, tId in ipairs(MAIN_TABS) do
		if tabButton(tId) == aButton then
			return true;
		end
	end

	return false;
end

local function texture(aParent, aLayer, aColor)
	local tTexture = aParent:CreateTexture(nil, aLayer);
	tTexture:SetTexture(WHITE);

	if aColor then
		tTexture:SetVertexColor(unpack(aColor));
	end

	return tTexture;
end



-- Remembers where a frame or font string was, once, before it is moved.
-- Font strings keep their alignment; with aWithSize also their size.
local function save(aRegion, anIsText, aWithSize)
	if not aRegion or sSaved[aRegion] then
		return;
	end

	local tEntry = { ["points"] = { }, ["isText"] = anIsText };

	for tCnt = 1, aRegion:GetNumPoints() do
		tEntry["points"][tCnt] = { aRegion:GetPoint(tCnt) };
	end

	if anIsText then
		tEntry["justifyH"] = aRegion:GetJustifyH();
	end

	if not anIsText or aWithSize then
		tEntry["width"], tEntry["height"] = aRegion:GetWidth(), aRegion:GetHeight();
	end

	sSaved[aRegion] = tEntry;
end

local function restore(aRegion)
	local tEntry = aRegion and sSaved[aRegion];

	if not tEntry then
		return;
	end

	aRegion:ClearAllPoints();

	for _, tPoint in ipairs(tEntry["points"]) do
		aRegion:SetPoint(unpack(tPoint));
	end

	if tEntry["isText"] then
		aRegion:SetJustifyH(tEntry["justifyH"]);
	end

	if tEntry["width"] then
		aRegion:SetSize(tEntry["width"], tEntry["height"]);
	end
end

local function place(aRegion, anX, anY, aWidth, aHeight)
	save(aRegion);
	aRegion:ClearAllPoints();
	aRegion:SetPoint("TOPLEFT", sRail, "TOPLEFT", anX, anY);
	aRegion:SetSize(aWidth, aHeight);
	sMoved[aRegion] = true;
end

-- Moves one of VuhDo's regions (TOPLEFT to TOPLEFT unless points are given);
-- it is remembered and restored for other skins.
local function move(aRegion, aRelative, anX, anY, aWidth, aHeight, aPoint, aRelativePoint)
	if not aRegion then
		return;
	end

	save(aRegion);
	aRegion:ClearAllPoints();
	aRegion:SetPoint(aPoint or "TOPLEFT", aRelative, aRelativePoint or aPoint or "TOPLEFT", anX, anY);

	if aWidth then
		aRegion:SetWidth(aWidth);
	end

	if aHeight then
		aRegion:SetHeight(aHeight);
	end

	sMoved[aRegion] = true;
end

-- The text of a VuhDo label frame, anchored to the frame's left edge with an
-- explicit width: VuhDo fixes its width when the window is built, so a longer
-- name would be cut ("... Conju...").
local function anchorLabel(aFrame, aWidth)
	local tText = aFrame and _G[aFrame:GetName() .. "Label"];

	if not tText then
		return;
	end

	save(tText, true, true);
	tText:ClearAllPoints();
	tText:SetPoint("LEFT", aFrame, "LEFT", 0, 0);
	tText:SetWidth(aWidth);
	tText:SetJustifyH("LEFT");
	sMoved[tText] = true;
end

-- Puts one of VuhDo's frames above the Harbinger header or footer.
local function raise(aFrame, anOver)
	if not aFrame then
		return;
	end

	if not sLevels[aFrame] then
		sLevels[aFrame] = aFrame:GetFrameLevel();
	end

	aFrame:SetFrameLevel(anOver:GetFrameLevel() + 3);
end

-- VuhDo splits names written on two lines ("Amenaza\n/ Entrante") into
-- Label and Label2. In the list the whole name goes on one line in Label.
local sLabelTexts = { };

local function joinLabel(aButton)
	local tName = aButton:GetName();
	local tLabel, tLabel2 = _G[tName .. "Label"], _G[tName .. "Label2"];
	local tText = aButton:GetText();

	if not tLabel or not tLabel2 or not tText or not tText:find("\n") then
		return;
	end

	if not sLabelTexts[aButton] then
		sLabelTexts[aButton] = { tLabel:GetText(), tLabel2:GetText() };
	end

	tLabel:SetText((tText:gsub("%s*\n%s*", " ")));
	tLabel2:Hide();
end

local function splitLabel(aButton)
	local tTexts = sLabelTexts[aButton];

	if not tTexts then
		return;
	end

	_G[aButton:GetName() .. "Label"]:SetText(tTexts[1]);
	_G[aButton:GetName() .. "Label2"]:SetText(tTexts[2]);
	_G[aButton:GetName() .. "Label2"]:Show();
	sLabelTexts[aButton] = nil;
end

-- Group captions of the sub-tab lists ("Básico", "Avanzado") are drawn by
-- Harbinger in the muted heading colour of the brand guide, so they do not
-- read as options. VuhDo's own caption is hidden, never recoloured: VuhDo
-- records text colours the first time it styles them and would keep ours.
local sHidden = { };
local sCaptions = { };

local function hideVuhDo(aFrame)
	if aFrame and aFrame:IsShown() then
		aFrame:Hide();
		sHidden[aFrame] = true;
	end
end

local function captionText(aFrame)
	for _, tRegion in ipairs({ aFrame:GetRegions() }) do
		if tRegion:GetObjectType() == "FontString" then
			return tRegion:GetText();
		end
	end
end

local function placeLabel(aButton, anX)
	local tName = aButton:GetName();

	for _, tSuffix in ipairs({ "Label", "TextureCheckMarkLabel" }) do
		local tLabel = _G[tName .. tSuffix];

		if tLabel then
			save(tLabel, true);
			tLabel:ClearAllPoints();
			tLabel:SetPoint("LEFT", aButton, "LEFT", anX, 0);
			tLabel:SetPoint("RIGHT", aButton, "RIGHT", -4, 0);
			tLabel:SetJustifyH("LEFT");
			sMoved[tLabel] = true;
		end
	end
end



-- aKind: "bold" (default), "medium", "brand" (Orbitron) or "data" (JetBrains Mono).
local function setFont(aFontString, aSize, aKind)
	local tFont = ns.FONTS[aKind or "bold"] or STANDARD_TEXT_FONT;
	aFontString:SetFont(tFont, aSize, "");
end

local function backdrop(aFrame, aBg, aBorder)
	aFrame:SetBackdrop({ ["bgFile"] = WHITE, ["edgeFile"] = WHITE, ["edgeSize"] = 1 });
	aFrame:SetBackdropColor(unpack(aBg));
	aFrame:SetBackdropBorderColor(unpack(aBorder));
end



-- Dragging the header, sidebar or footer moves the window, like VuhDo's own
-- window background does.
local function makeDragHandle(aFrame)
	aFrame:EnableMouse(true);
	aFrame:SetScript("OnMouseDown", function()
		VUHDO_tabbedFrameOnMouseDown(sFrame);
	end);
	aFrame:SetScript("OnMouseUp", function()
		VUHDO_tabbedFrameOnMouseUp(sFrame);
	end);
end

-- Looks of the buttons Harbinger draws: the red ones (Cancel, Delete...), the
-- primary green one (Okay) and the outlined green ones (Up / Down).
local function withAlpha(aColor, anAlpha)
	return { aColor[1], aColor[2], aColor[3], anAlpha };
end

local BUTTON_STYLES = {
	["danger"] = { ["bg"] = withAlpha(P["RED"], 0.06), ["hover"] = withAlpha(P["RED"], 0.16),
		["border"] = withAlpha(P["RED"], 0.55), ["text"] = { 1, 0.56, 0.56, 1 }, ["icon"] = P["RED"] },
	["primary"] = { ["bg"] = { P["GREEN"][1] * 0.9, P["GREEN"][2] * 0.9, P["GREEN"][3] * 0.9, 1 }, ["hover"] = P["GREEN"],
		["border"] = P["GREEN"], ["text"] = P["INK"] },
	["green"] = { ["bg"] = withAlpha(P["GREEN"], 0.06), ["hover"] = withAlpha(P["GREEN"], 0.16),
		["border"] = withAlpha(P["GREEN"], 0.45), ["text"] = P["GREEN"] },
};

-- Okay / Cancel in the Harbinger style. They run exactly what VuhDo's own
-- buttons run (their OnClick scripts); VuhDo's buttons are only hidden. They
-- have names: VuhDo puts its tooltip next to the frame of that name.
local function footerButton(aParent, aName, aVuhDoButton, aText, aStyle)
	local tStyle = BUTTON_STYLES[aStyle];
	local tButton = CreateFrame("Button", aName, aParent, "BackdropTemplate");
	tButton:SetSize(96, 24);

	local tLabel = tButton:CreateFontString(nil, "OVERLAY");
	setFont(tLabel, 10);
	tLabel:SetPoint("CENTER");
	tLabel:SetText(aText);
	tLabel:SetTextColor(unpack(tStyle["text"]));

	local function paint(anIsOver)
		backdrop(tButton, anIsOver and tStyle["hover"] or tStyle["bg"], tStyle["border"]);
	end

	paint(false);
	tButton:SetScript("OnEnter", function(self)
		paint(true);

		if aVuhDoButton and aVuhDoButton:GetAttribute("tooltip") then
			self:SetAttribute("tooltip", aVuhDoButton:GetAttribute("tooltip"));
			VUHDO_lnfShowTooltip(self);
		end
	end);
	tButton:SetScript("OnLeave", function(self)
		paint(false);
		VUHDO_lnfHideTooltip(self);
	end);
	tButton:SetScript("OnClick", function()
		local tScript = aVuhDoButton and aVuhDoButton:GetScript("OnClick");

		if tScript then
			tScript(aVuhDoButton, "LeftButton");
		end
	end);

	return tButton;
end

-- Footer: fills the strip below the window where the tabs used to be, from
-- the sidebar to the right edge, with Okay and Cancel on it.
local function createFooter()
	local tFooter = CreateFrame("Frame", "VuhDoHarbingerFooter", sFrame, "BackdropTemplate");
	-- Starts at the sidebar's right edge, which overlaps the window by RAIL_GAP.
	tFooter:SetPoint("TOPLEFT", sFrame, "BOTTOMLEFT", -RAIL_GAP, 1);
	tFooter:SetPoint("BOTTOMRIGHT", sFrame, "BOTTOMRIGHT", 0, -RAIL_BOTTOM);
	tFooter:SetFrameLevel(sFrame:GetFrameLevel() + 1);
	backdrop(tFooter, P["BLACK"], P["LINE_2"]);
	makeDragHandle(tFooter);

	local tPrefix = "VuhDoNewOptionsTabbedFrameOkayCancelPanel";
	local tOkay = footerButton(tFooter, "VuhDoHarbingerOkayButton", _G[tPrefix .. "OkayButton"], VUHDO_I18N_OKAY, "primary");
	local tCancel = footerButton(tFooter, "VuhDoHarbingerCancelButton", _G[tPrefix .. "CancelButton"], VUHDO_I18N_CANCEL, "danger");

	tOkay:SetPoint("RIGHT", tFooter, "RIGHT", -12, 0);
	tCancel:SetPoint("RIGHT", tOkay, "LEFT", -8, 0);

	return tFooter;
end



-- Scale of the options window: a horizontal slider in the header. It moves
-- VuhDo's own (vertical) scale slider, which stores the value as before.
local function createScaleSlider(aHeader)
	local tVuhDoSlider = VuhDoNewOptionsScaleSliderSlider;

	if not tVuhDoSlider then
		return;
	end

	local tValue = aHeader:CreateFontString(nil, "OVERLAY");
	setFont(tValue, 10, "data");
	tValue:SetTextColor(unpack(P["GREEN"]));
	tValue:SetPoint("RIGHT", aHeader, "RIGHT", -10, HEADER_MIDDLE);
	tValue:SetWidth(30);
	tValue:SetJustifyH("RIGHT");

	local tSlider = CreateFrame("Slider", "VuhDoHarbingerScaleSlider", aHeader, "BackdropTemplate");
	tSlider:SetOrientation("HORIZONTAL");
	tSlider:SetSize(90, 10);
	tSlider:SetPoint("RIGHT", tValue, "LEFT", -6, 0);
	-- The range and step VuhDo gives its own slider.
	tSlider:SetMinMaxValues(tVuhDoSlider:GetMinMaxValues());
	tSlider:SetValueStep(tVuhDoSlider:GetValueStep());
	tSlider:SetObeyStepOnDrag(true);
	tSlider:EnableMouse(true);
	backdrop(tSlider, P["TRACK"], P["TRACK"]);

	local tThumb = tSlider:CreateTexture(nil, "OVERLAY");
	tThumb:SetTexture(WHITE);
	tThumb:SetVertexColor(unpack(P["GREEN"]));
	tThumb:SetSize(6, 12);
	tSlider:SetThumbTexture(tThumb);

	tSlider:SetScript("OnValueChanged", function(self, aValue)
		tValue:SetText(string.format("%.2f", aValue));

		if not self["harbingerSyncing"] and math.abs(tVuhDoSlider:GetValue() - aValue) > 0.001 then
			tVuhDoSlider:SetValue(aValue);
		end
	end);

	-- Same as VuhDo's slider when the mouse is released.
	tSlider:SetScript("OnMouseUp", function()
		local tScript = tVuhDoSlider:GetScript("OnMouseUp");

		if tScript then
			tScript(tVuhDoSlider, "LeftButton");
		end
	end);

	tSlider:SetScript("OnEnter", function(self)
		local tTooltip = VuhDoNewOptionsScaleSlider:GetAttribute("tooltip");

		if tTooltip then
			self:SetAttribute("tooltip", tTooltip);
			VUHDO_lnfShowTooltip(self);
		end
	end);
	tSlider:SetScript("OnLeave", function(self)
		VUHDO_lnfHideTooltip(self);
	end);

	aHeader["scaleSlider"] = tSlider;
end

-- Header across the sidebar and the window: search on the left, the window
-- title, VuhDo's version and the panel number in the middle, scale on the right.
local function createHeader()
	local tHeader = CreateFrame("Frame", "VuhDoHarbingerHeader", sFrame, "BackdropTemplate");
	tHeader:SetPoint("BOTTOMLEFT", sRail, "TOPLEFT", 0, -1);
	tHeader:SetPoint("BOTTOMRIGHT", sFrame, "TOPRIGHT", 0, -1);
	tHeader:SetHeight(HEADER_HEIGHT);
	tHeader:SetFrameLevel(sFrame:GetFrameLevel() + 1);
	backdrop(tHeader, P["RAIL"], P["LINE_2"]);

	local tAccent = texture(tHeader, "ARTWORK", P["GREEN"]);
	tAccent:SetPoint("TOPLEFT", 1, -1);
	tAccent:SetPoint("TOPRIGHT", -1, -1);
	tAccent:SetHeight(2);

	makeDragHandle(tHeader);

	-- Window name, taken from VuhDo's localization.
	tHeader["title"] = tHeader:CreateFontString(nil, "OVERLAY");
	setFont(tHeader["title"], 16, "brand");
	tHeader["title"]:SetTextColor(unpack(P["GREEN"]));
	tHeader["title"]:SetPoint("CENTER", tHeader, "CENTER", -30, HEADER_MIDDLE);

	local tVersion = CreateFrame("Frame", nil, tHeader, "BackdropTemplate");
	backdrop(tVersion, { 0, 0, 0, 0 }, P["LINE"]);
	tVersion:SetHeight(16);
	tVersion["text"] = tVersion:CreateFontString(nil, "OVERLAY");
	setFont(tVersion["text"], 9, "data");
	tVersion["text"]:SetTextColor(unpack(P["MUTED"]));
	tVersion["text"]:SetPoint("CENTER");
	tHeader["version"] = tVersion;

	-- The skin's own name and version (X-Name and Version of its .toc).
	tHeader["skin"] = tHeader:CreateFontString(nil, "OVERLAY");
	setFont(tHeader["skin"], 12);
	tHeader["skin"]:SetTextColor(unpack(P["SOFT"]));

	local tSkinVersion = CreateFrame("Frame", nil, tHeader, "BackdropTemplate");
	backdrop(tSkinVersion, { 0, 0, 0, 0 }, P["LINE"]);
	tSkinVersion:SetHeight(16);
	tSkinVersion["text"] = tSkinVersion:CreateFontString(nil, "OVERLAY");
	setFont(tSkinVersion["text"], 9, "data");
	tSkinVersion["text"]:SetTextColor(unpack(P["MUTED"]));
	tSkinVersion["text"]:SetPoint("CENTER");
	tHeader["skinVersion"] = tSkinVersion;

	createScaleSlider(tHeader);

	return tHeader;
end

local function getRail()
	if sRail then
		return sRail;
	end

	sRail = CreateFrame("Frame", "VuhDoHarbingerRail", sFrame, "BackdropTemplate");
	sRail:SetPoint("TOPRIGHT", sFrame, "TOPLEFT", -RAIL_GAP, 0);
	sRail:SetPoint("BOTTOMRIGHT", sFrame, "BOTTOMLEFT", -RAIL_GAP, -RAIL_BOTTOM);
	sRail:SetWidth(RAIL_WIDTH);
	-- Above the window's own border, below the tab buttons.
	sRail:SetFrameLevel(sFrame:GetFrameLevel() + 1);
	sRail:SetBackdrop({ ["bgFile"] = WHITE, ["edgeFile"] = WHITE, ["edgeSize"] = 1 });
	sRail:SetBackdropColor(unpack(P["BLACK"]));
	sRail:SetBackdropBorderColor(unpack(P["LINE_2"]));
	makeDragHandle(sRail);

	local tAccent = texture(sRail, "ARTWORK", P["GREEN"]);
	tAccent:SetPoint("TOPLEFT", 1, -1);
	tAccent:SetPoint("TOPRIGHT", -1, -1);
	tAccent:SetHeight(2);

	-- Thin vertical line along the sub-tab list.
	sGuide = texture(sRail, "ARTWORK", P["LINE"]);
	sGuide:SetWidth(1);

	sRail["footer"] = createFooter();
	sRail["header"] = createHeader();

	return sRail;
end



-- Hides VuhDo's own tab drawing; VuhDo puts it back when it restyles the
-- tab for another skin, from the record it made before this ever ran.
local function hideNative(aButton)
	local tName = aButton:GetName();

	local tRegions = { aButton:GetNormalTexture(), aButton:GetPushedTexture(),
		_G[tName .. "TextureSwatch"], _G[tName .. "TextureActiveSwatch"], _G[tName .. "TextureCheckMarkTexture"] };

	-- Some of these do not exist on every button, so the list may have holes.
	for tCnt = 1, 5 do
		if tRegions[tCnt] then
			tRegions[tCnt]:SetAlpha(0);
		end
	end

	hideVuhDo(_G[tName .. "Glyph"]);
end

local function ensureMarks(aButton)
	if aButton["harbingerBg"] then
		return;
	end

	aButton["harbingerBg"] = texture(aButton, "BACKGROUND");
	aButton["harbingerBg"]:SetAllPoints(aButton);

	aButton["harbingerMark"] = texture(aButton, "ARTWORK", P["GREEN"]);
end

-- Main tab: icon + name; the selected one gets a green bar and tint.
local function styleTab(aButton, anId)
	if not aButton["harbingerDecorated"] then
		return;
	end

	ensureMarks(aButton);
	hideNative(aButton);

	if not aButton["harbingerIcon"] then
		aButton["harbingerIcon"] = aButton:CreateTexture(nil, "ARTWORK");
		aButton["harbingerIcon"]:SetTexture(ICON_PATH .. string.lower(anId));
		aButton["harbingerIcon"]:SetSize(14, 14);
		aButton["harbingerIcon"]:SetPoint("LEFT", aButton, "LEFT", 10, 0);
	end

	local tChecked = aButton:GetChecked();
	local tGreen = P["GREEN"];

	aButton["harbingerBg"]:SetVertexColor(tGreen[1], tGreen[2], tGreen[3], tChecked and 0.10 or 0);
	aButton["harbingerMark"]:ClearAllPoints();
	aButton["harbingerMark"]:SetPoint("TOPLEFT");
	aButton["harbingerMark"]:SetPoint("BOTTOMLEFT");
	aButton["harbingerMark"]:SetWidth(3);
	aButton["harbingerIcon"]:SetVertexColor(unpack(tChecked and P["GREEN"] or P["MUTED"]));

	for _, tRegion in ipairs({ aButton["harbingerBg"], aButton["harbingerIcon"] }) do
		tRegion:Show();
	end

	aButton["harbingerMark"]:SetShown(tChecked);
	placeLabel(aButton, 32);
end

-- Sub-tab: plain row; the selected one gets a carbon background and a green
-- dot on the guide line.
-- A sub-tab name too long for the sidebar ("Descripción emergente") is drawn
-- by Harbinger on one line, a little smaller; VuhDo's text is made invisible
-- (it keeps its font, size and colour) and comes back for other skins.
local SUB_TEXT_X = 8;
local sFitAlpha = { };
local styleSub;

local function fitSubLabel(aButton)
	local tLabel = _G[aButton:GetName() .. "Label"];

	if not tLabel then
		return;
	end

	-- The name's width on one line (GetStringWidth stops at the label's width).
	local tRoom = aButton:GetWidth() - SUB_TEXT_X - 4;
	local tWidth = (tLabel.GetUnboundedStringWidth and tLabel:GetUnboundedStringWidth()) or tLabel:GetStringWidth() or 0;
	local tFit = existingDecoration(aButton, "fitLabel");

	if tWidth <= tRoom then
		if tFit then
			tFit:Hide();
		end

		if sFitAlpha[tLabel] then
			tLabel:SetAlpha(sFitAlpha[tLabel]);
			sFitAlpha[tLabel] = nil;
		end

		return;
	end

	tFit = decoration(aButton, "fitLabel", function()
		local tFontString = aButton:CreateFontString(nil, "OVERLAY");
		tFontString:SetJustifyH("LEFT");
		tFontString:SetWordWrap(false);
		tFontString:SetPoint("LEFT", aButton, "LEFT", SUB_TEXT_X, 0);

		-- VuhDo colours and places the name again when the mouse is over it;
		-- the whole sub-tab is styled again after it.
		local function follow()
			if isActive() and sMoved[aButton] then
				styleSub(aButton);
			end
		end

		-- Also when the button is shown again (another tab or sub-tab chosen),
		-- and once more right after, when VuhDo has finished styling it.
		aButton:HookScript("OnEnter", follow);
		aButton:HookScript("OnLeave", follow);
		aButton:HookScript("OnShow", function()
			follow();
			C_Timer.After(0, follow);
		end);

		return tFontString;
	end);

	local tFont, tSize, tFlags = tLabel:GetFont();
	tFit:SetFont(tFont or ns.FONTS["bold"] or STANDARD_TEXT_FONT, math.max(9, math.floor((tSize or 12) * tRoom / tWidth)), tFlags or "");

	local tR, tG, tB = tLabel:GetTextColor();
	tFit:SetTextColor(tR, tG, tB, 1);
	tFit:SetText(tLabel:GetText());

	if sFitAlpha[tLabel] == nil then
		sFitAlpha[tLabel] = tLabel:GetAlpha();
	end

	tLabel:SetAlpha(0);
end

styleSub = function(aButton)
	if not aButton["harbingerDecorated"] then
		return;
	end

	ensureMarks(aButton);
	hideNative(aButton);

	local tChecked = aButton:GetChecked();

	aButton["harbingerBg"]:SetVertexColor(P["CARBON"][1], P["CARBON"][2], P["CARBON"][3], tChecked and 1 or 0);
	aButton["harbingerBg"]:Show();
	aButton["harbingerMark"]:ClearAllPoints();
	aButton["harbingerMark"]:SetPoint("CENTER", aButton, "LEFT", -8, 0);
	aButton["harbingerMark"]:SetSize(5, 5);
	aButton["harbingerMark"]:SetShown(tChecked);
	joinLabel(aButton);
	placeLabel(aButton, SUB_TEXT_X);
	fitSubLabel(aButton);
end

local function unstyle(aButton)
	for _, tKey in ipairs({ "harbingerBg", "harbingerMark", "harbingerIcon" }) do
		if aButton[tKey] then
			aButton[tKey]:Hide();
		end
	end
end



-- Visible rows of a sub-tab panel, top to bottom as VuhDo placed them.
local function subRows(aRadioPanel)
	local tRows = { };

	for _, tChild in ipairs({ aRadioPanel:GetChildren() }) do
		if tChild:IsShown() or sHidden[tChild] then
			save(tChild);
			tRows[#tRows + 1] = tChild;
		end
	end

	-- Top to bottom as VuhDo places them, unless Harbinger gives a sub-tab
	-- another place ("harbingerOrder", in the same units: higher is first).
	local function orderOf(aRow)
		return aRow["harbingerOrder"] or sSaved[aRow]["points"][1][5];
	end

	table.sort(tRows, function(aRow, anotherRow)
		return orderOf(aRow) > orderOf(anotherRow);
	end);

	return tRows;
end

-- The search box's hint ("Opciones de búsqueda") is hidden while something
-- is typed in it; VuhDo always shows it, so other skins keep it as it is.
local sSearchHooked = false;

local function updateSearchHint()
	local tSearch = VuhDoNewOptionsTabbedFrameSearchEditBox;
	local tHint = tSearch and _G[tSearch:GetName() .. "Hint"];

	if not tHint then
		return;
	end

	if isActive() and sApplied then
		tHint:SetShown((tSearch:GetText() or "") == "");
	else
		tHint:Show();
	end
end

-- Moves VuhDo's search box and panel number into the Harbinger header.
local function layoutHeader(aHeader)
	aHeader:Show();

	local tSearch = VuhDoNewOptionsTabbedFrameSearchEditBox;

	if tSearch then
		save(tSearch);
		tSearch:ClearAllPoints();
		tSearch:SetPoint("LEFT", aHeader, "LEFT", 12, HEADER_MIDDLE);
		tSearch:SetSize(170, 22);
		raise(tSearch, aHeader);
		sMoved[tSearch] = true;

		if not sSearchHooked then
			tSearch:HookScript("OnTextChanged", updateSearchHint);
			tSearch:HookScript("OnShow", updateSearchHint);
			sSearchHooked = true;
		end
	end

	-- VuhDo's title ("name version") is replaced by the name alone; the
	-- version gets its own box.
	hideVuhDo(VuhDoNewOptionsTabbedFrameTitleLabel);
	aHeader["title"]:SetText(VUHDO_I18N_VUHDO_OPTIONS);

	local tVersion = aHeader["version"];
	tVersion["text"]:SetText(VUHDO_VERSION or "");
	tVersion:SetWidth(tVersion["text"]:GetStringWidth() + 12);
	tVersion:ClearAllPoints();
	tVersion:SetPoint("LEFT", aHeader["title"], "RIGHT", 8, 0);

	-- Then the skin's name and version, read from its .toc.
	local tMeta = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata;
	local tSkin, tSkinVersion = aHeader["skin"], aHeader["skinVersion"];
	tSkin:SetText(tMeta and tMeta(ns.ADDON_NAME, "X-Name") or "");
	tSkin:ClearAllPoints();
	tSkin:SetPoint("LEFT", tVersion, "RIGHT", 14, 0);
	tSkinVersion["text"]:SetText(tMeta and tMeta(ns.ADDON_NAME, "Version") or "");
	tSkinVersion:SetWidth(tSkinVersion["text"]:GetStringWidth() + 12);
	tSkinVersion:ClearAllPoints();
	tSkinVersion:SetPoint("LEFT", tSkin, "RIGHT", 6, 0);

	local tPanelNum = VuhDoNewOptionsTabbedFramePanelNumLabelLabel;

	if tPanelNum then
		raise(VuhDoNewOptionsTabbedFramePanelNumLabel, aHeader);
		save(tPanelNum, true);
		tPanelNum:ClearAllPoints();
		tPanelNum:SetPoint("LEFT", tSkinVersion, "RIGHT", 10, 0);
		sMoved[tPanelNum] = true;
	end

	-- The row (name, versions, panel number) centred between the search box
	-- and the scale slider.
	local tTitle = aHeader["title"];
	local tRowW = tTitle:GetStringWidth() + 8 + tVersion:GetWidth() + 14 + tSkin:GetStringWidth() + 6 + tSkinVersion:GetWidth()
		+ (tPanelNum and (10 + tPanelNum:GetStringWidth()) or 0);
	local tLeft, tRight = HEADER_ROW_LEFT, aHeader:GetWidth() - HEADER_ROW_RIGHT;
	tTitle:ClearAllPoints();

	if tRight > tLeft then
		tTitle:SetPoint("LEFT", aHeader, "LEFT", tLeft + math.max(0, math.floor((tRight - tLeft - tRowW) / 2)), HEADER_MIDDLE);
	else
		tTitle:SetPoint("CENTER", aHeader, "CENTER", -30, HEADER_MIDDLE);
	end

	if VuhDoNewOptionsScaleSlider then
		VuhDoNewOptionsScaleSlider:Hide();
	end

	if aHeader["scaleSlider"] then
		aHeader["scaleSlider"]["harbingerSyncing"] = true;
		aHeader["scaleSlider"]:SetValue((VUHDO_OPTIONS_SETTINGS and VUHDO_OPTIONS_SETTINGS["scale"]) or 1);
		aHeader["scaleSlider"]["harbingerSyncing"] = false;
	end
end

local function unlayoutHeader()
	if VuhDoNewOptionsScaleSlider and sFrame:IsShown() then
		VuhDoNewOptionsScaleSlider:Show();
	end
end

-- Things Harbinger adds to VuhDo's frames (box title marks, slider fills,
-- tri-state boxes); shown while Harbinger is active, hidden otherwise.
local sDecorations = { };

decoration = function(anOwner, aKey, aMaker)
	sDecorations[anOwner] = sDecorations[anOwner] or { };

	if not sDecorations[anOwner][aKey] then
		sDecorations[anOwner][aKey] = aMaker();
	end

	sDecorations[anOwner][aKey]:Show();
	return sDecorations[anOwner][aKey];
end

-- An existing decoration, or nil; it is not shown.
existingDecoration = function(anOwner, aKey)
	return sDecorations[anOwner] and sDecorations[anOwner][aKey];
end

local function hideDecorations()
	for _, tParts in pairs(sDecorations) do
		for _, tPart in pairs(tParts) do
			tPart:Hide();
		end
	end
end

-- VuhDo texts Harbinger writes differently (on one line, words in green...):
-- each remembers VuhDo's text and Harbinger's. When VuhDo writes the text
-- again, its new text is the one remembered. For other skins VuhDo's text
-- comes back, unless VuhDo has written it again since.
local sTexts = { };  -- font string -> { ["original"] = VuhDo's text, ["applied"] = Harbinger's }

-- VuhDo's text of a font string, also while Harbinger's is shown.
local function textOf(aFontString)
	local tRecord = aFontString and sTexts[aFontString];
	local tText = aFontString and aFontString:GetText();

	if tRecord and tText == tRecord["applied"] then
		return tRecord["original"] or "";
	end

	return tText or "";
end

local function setText(aFontString, aText)
	if not aFontString or aText == nil then
		return;
	end

	local tRecord = sTexts[aFontString];
	local tText = aFontString:GetText();

	if not tRecord then
		sTexts[aFontString] = { ["original"] = tText, ["applied"] = aText };
	else
		if tText ~= tRecord["applied"] then
			tRecord["original"] = tText;
		end

		tRecord["applied"] = aText;
	end

	aFontString:SetText(aText);
end

local function restoreTexts()
	for tFontString, tRecord in pairs(sTexts) do
		if tFontString:GetText() == tRecord["applied"] then
			tFontString:SetText(tRecord["original"]);
		end
	end

	wipe(sTexts);
end

-- Texts the translation splits in two lines ("Color\nde barra", "Tanques\n
-- Principales"): shown on one line while Harbinger is active.
local function oneLine(aFontString)
	local tText = aFontString and aFontString.GetText and aFontString:GetText();

	if tText and tText:find("\n") then
		setText(aFontString, (tText:gsub("%s*\n%s*", " ")));
	end
end

-- VuhDo texts drawn smaller or larger; their own size comes back for other skins.
local MIN_TEXT_SCALE = 0.7;
local sTextScales = { };  -- font string -> VuhDo's text scale

-- aFactor times the text's own size (1: its own size).
local function scaleText(aFontString, aFactor)
	if not aFontString or not aFontString.SetTextScale then
		return;
	end

	if sTextScales[aFontString] == nil then
		sTextScales[aFontString] = aFontString:GetTextScale();
	end

	aFontString:SetTextScale(sTextScales[aFontString] * aFactor);
end

-- A text too long for aRoom is drawn smaller until it fits on one line.
local function fitText(aFontString, aRoom)
	if not aFontString or not aFontString.GetUnboundedStringWidth then
		return;
	end

	scaleText(aFontString, 1);
	local tWidth = aFontString:GetUnboundedStringWidth() or 0;

	if tWidth > aRoom and aRoom > 0 then
		scaleText(aFontString, math.max(MIN_TEXT_SCALE, aRoom / tWidth));
	end
end

local function restoreTextScales()
	for tFontString, tScale in pairs(sTextScales) do
		tFontString:SetTextScale(tScale);
	end

	wipe(sTextScales);
end

-- Box title: green mark in front, grey line under the title row; thin grey
-- lines between groups of options where the layout asks for them.
local function decorateBox(aBox, aTitleName, aSeparators)
	for tCnt, tY in ipairs(aSeparators or { }) do
		local tLine = decoration(aBox, "separator" .. tCnt, function()
			return texture(aBox, "ARTWORK", P["LINE"]);
		end);
		tLine:ClearAllPoints();
		tLine:SetPoint("TOPLEFT", aBox, "TOPLEFT", 12, -tY);
		tLine:SetPoint("TOPRIGHT", aBox, "TOPRIGHT", -12, -tY);
		tLine:SetHeight(1);
	end

	local tTitle = aTitleName and _G[aTitleName];

	if not tTitle then
		return;
	end

	save(tTitle, true);
	oneLine(tTitle);
	tTitle:ClearAllPoints();
	tTitle:SetPoint("LEFT", aBox, "TOPLEFT", 20, -14);
	tTitle:SetJustifyH("LEFT");
	sMoved[tTitle] = true;

	local tMark = decoration(aBox, "mark", function()
		return texture(aBox, "ARTWORK", P["GREEN"]);
	end);
	tMark:ClearAllPoints();
	tMark:SetPoint("LEFT", aBox, "TOPLEFT", 10, -14);
	tMark:SetSize(3, 12);

	local tLine = decoration(aBox, "line", function()
		return texture(aBox, "ARTWORK", P["LINE"]);
	end);
	tLine:ClearAllPoints();
	tLine:SetPoint("TOPLEFT", aBox, "TOPLEFT", 1, -26);
	tLine:SetPoint("TOPRIGHT", aBox, "TOPRIGHT", -1, -26);
	tLine:SetHeight(1);
end

-- Slider: name on the left and value on the right above the bar, and a green
-- fill from the start of the bar to the knob.
local function decorateSlider(aFrame)
	local tName = aFrame:GetName();
	local tSlider = tName and _G[tName .. "Slider"];

	if not tSlider or not tSlider.GetThumbTexture then
		return;
	end

	local tTitle, tValue = _G[tName .. "SliderTitle"], _G[tName .. "SliderValue"];

	if tTitle then
		save(tTitle, true);
		tTitle:ClearAllPoints();
		tTitle:SetPoint("BOTTOMLEFT", tSlider, "TOPLEFT", 0, 3);
		tTitle:SetJustifyH("LEFT");
		sMoved[tTitle] = true;
	end

	if tValue then
		save(tValue, true);
		tValue:ClearAllPoints();
		tValue:SetPoint("BOTTOMRIGHT", tSlider, "TOPRIGHT", 0, 3);
		tValue:SetJustifyH("RIGHT");
		sMoved[tValue] = true;
	end

	local tThumb = tSlider:GetThumbTexture();

	if tThumb then
		local tFill = decoration(tSlider, "fill", function()
			return texture(tSlider, "BORDER", P["GREEN"]);
		end);
		tFill:ClearAllPoints();
		tFill:SetPoint("LEFT", tSlider, "LEFT", 1, 0);
		tFill:SetPoint("RIGHT", tThumb, "CENTER", 0, 0);
		tFill:SetHeight(3);
	end
end

-- Tri-state options ("Ocultar estándar"): VuhDo's three dots are covered by a
-- single box showing the state, as in the mockup; clicks still reach VuhDo.
local TRI_TEXTURES = { "tri_show", "tri_leave", "tri_hide" };
local LEGEND_GAP = 16;

local function updateTriState(aButton)
	local tParts = sDecorations[aButton];

	if not tParts or not tParts["overlay"] or not isActive() then
		return;
	end

	-- Same font, size and colour as VuhDo's own name on this button, so it
	-- matches the other check boxes.
	local tVuhDoLabel = _G[aButton:GetName() .. "Label"];
	local tFont, tSize, tFlags;

	if tVuhDoLabel then
		tFont, tSize, tFlags = tVuhDoLabel:GetFont();
	end

	if tFont and tSize then
		tParts["overlay"]["label"]:SetFont(tFont, tSize, tFlags or "");
		tParts["overlay"]["label"]:SetTextColor(tVuhDoLabel:GetTextColor());
	end

	local tValue = VUHDO_lnfGetValueFromModel and VUHDO_lnfGetValueFromModel(aButton) or 2;
	tParts["overlay"]["box"]:SetTexture(ns.ADDON_PATH .. "Images\\" .. (TRI_TEXTURES[tValue] or TRI_TEXTURES[2]));
	tParts["overlay"]:SetAlpha(aButton:IsEnabled() and 1 or 0.4);
end

local function decorateTriState(aButton)
	local tOverlay = decoration(aButton, "overlay", function()
		local tFrame = CreateFrame("Frame", nil, aButton);
		tFrame:SetAllPoints(aButton);
		tFrame:SetFrameLevel(aButton:GetFrameLevel() + 5);
		tFrame:EnableMouse(false);

		local tFill = texture(tFrame, "BACKGROUND", P["CARBON"]);
		tFill:SetAllPoints(tFrame);

		tFrame["box"] = tFrame:CreateTexture(nil, "ARTWORK");
		tFrame["box"]:SetSize(16, 16);
		tFrame["box"]:SetPoint("LEFT", tFrame, "LEFT", 8, 0);

		tFrame["label"] = tFrame:CreateFontString(nil, "OVERLAY");
		setFont(tFrame["label"], 12);
		tFrame["label"]:SetTextColor(unpack(P["TEXT"]));
		tFrame["label"]:SetPoint("LEFT", tFrame, "LEFT", 32, 0);
		tFrame["label"]:SetPoint("RIGHT", tFrame, "RIGHT", -2, 0);
		tFrame["label"]:SetJustifyH("LEFT");

		aButton:HookScript("OnClick", updateTriState);
		aButton:HookScript("OnShow", updateTriState);

		return tFrame;
	end);

	local tText = aButton:GetText() or (_G[aButton:GetName() .. "Label"] and _G[aButton:GetName() .. "Label"]:GetText()) or "";
	tOverlay["label"]:SetText((tText:gsub("%s*\n%s*", " ")));
	updateTriState(aButton);
end

-- Legend of the three states in the box title row. aTexts replaces the names
-- of the states (VuhDo names them differently in some windows); with aRight
-- the legend ends that far from the box's right edge, aY below its top.
local function decorateTriLegend(aBox, aTexts, aRight, aY)
	local tLegend = decoration(aBox, "legend", function()
		local tFrame = CreateFrame("Frame", nil, aBox);
		tFrame:SetHeight(14);
		tFrame:SetFrameLevel(aBox:GetFrameLevel() + 3);
		tFrame["texts"] = { };
		local tPrevious;

		-- [box] Show   [box] Leave alone   [box] Hide
		for tCnt = 1, 3 do
			local tIcon = tFrame:CreateTexture(nil, "ARTWORK");
			tIcon:SetSize(11, 11);
			tIcon:SetTexture(ns.ADDON_PATH .. "Images\\" .. TRI_TEXTURES[tCnt]);

			if tPrevious then
				tIcon:SetPoint("LEFT", tPrevious, "RIGHT", LEGEND_GAP, 0);
			else
				tIcon:SetPoint("LEFT", tFrame, "LEFT", 0, 0);
			end

			local tText = tFrame:CreateFontString(nil, "OVERLAY");
			setFont(tText, 10, "medium");
			tText:SetTextColor(unpack(P["SOFT"]));
			tText:SetText(({ VUHDO_I18N_SHOW, VUHDO_I18N_LEAVE_ALONE, VUHDO_I18N_HIDE })[tCnt] or "");
			tText:SetPoint("LEFT", tIcon, "RIGHT", 4, 0);
			tFrame["texts"][tCnt] = tText;
			tPrevious = tText;
		end

		return tFrame;
	end);

	local tWidth = 2 * LEGEND_GAP;

	for tCnt, tText in ipairs(tLegend["texts"]) do
		tText:SetText((aTexts or { VUHDO_I18N_SHOW, VUHDO_I18N_LEAVE_ALONE, VUHDO_I18N_HIDE })[tCnt] or "");
		tWidth = tWidth + 11 + 4 + tText:GetStringWidth();
	end

	tLegend:SetWidth(tWidth);
	tLegend:ClearAllPoints();

	if aRight then
		tLegend:SetPoint("RIGHT", aBox, "TOPRIGHT", -aRight, -aY);
	else
		-- Centred in the box, in the row between the title line and the options.
		tLegend:SetPoint("CENTER", aBox, "TOP", 0, -37);
	end

	tLegend:Show();
end

-- Check boxes: the name on one line (VuhDo splits some names in two with a
-- line break), in the room the layout leaves before the next option. A name
-- too long for that room is drawn a little smaller until it fits.
local sCheckTextWidth = { };
local sWidened = { };
local CHECK_TEXT_X = 32;

placeCheckText = function(aButton)
	local tLabel = _G[aButton:GetName() .. "Label"];

	if not tLabel then
		return;
	end

	joinLabel(aButton);
	save(tLabel, true);
	tLabel:ClearAllPoints();
	tLabel:SetPoint("LEFT", aButton, "LEFT", CHECK_TEXT_X, 0);
	tLabel:SetJustifyH("LEFT");
	tLabel:SetWidth(sCheckTextWidth[aButton]);
	fitText(tLabel, sCheckTextWidth[aButton]);
	sMoved[tLabel] = true;
	sWidened[tLabel] = true;
end

-- Type tag VuhDo writes inside spell fields ("Hechizo", "Comando", "Macro",
-- "Objeto"...): shown as a pill in the tag's own colour, which VuhDo picks.
local function isTypeTag(aRegion)
	local tName = aRegion.GetName and aRegion:GetName();
	return tName ~= nil and tName:sub(-4) == "Hint";
end

-- A few textures shown and hidden together, usable as a decoration.
local function textureGroup(aParent, aLayer, aCount)
	local tGroup = { ["parts"] = { } };

	for tCnt = 1, aCount do
		tGroup["parts"][tCnt] = aParent:CreateTexture(nil, aLayer, nil, 7);
		tGroup["parts"][tCnt]:SetTexture(WHITE);
	end

	function tGroup:Show() for _, tPart in ipairs(self["parts"]) do tPart:Show(); end end
	function tGroup:Hide() for _, tPart in ipairs(self["parts"]) do tPart:Hide(); end end

	return tGroup;
end

local function updateHint(aHint)
	local tPill = sDecorations[aHint] and sDecorations[aHint]["pill"];

	if not tPill then
		return;
	end

	local tText = aHint:GetText();

	if not isActive() or not tText or tText == "" or not aHint:IsShown() then
		tPill:Hide();
		return;
	end

	local tR, tG, tB = aHint:GetTextColor();
	local tParts = tPill["parts"];
	tParts[1]:SetVertexColor(tR, tG, tB, 0.14);

	for tCnt = 2, 5 do
		tParts[tCnt]:SetVertexColor(tR, tG, tB, 0.55);
	end

	tPill:Show();
end

decorateHint = function(anEditBox)
	local tHint = anEditBox:GetName() and _G[anEditBox:GetName() .. "Hint"];

	if not tHint or not tHint.GetTextColor then
		return;
	end

	decoration(tHint, "pill", function()
		-- Textures of the field itself, under the tag text.
		local tGroup = textureGroup(anEditBox, "BORDER", 5);
		local tBg, tTop, tBottom, tLeft, tRight = unpack(tGroup["parts"]);

		tBg:SetPoint("TOPLEFT", tHint, "TOPLEFT", -5, 3);
		tBg:SetPoint("BOTTOMRIGHT", tHint, "BOTTOMRIGHT", 5, -3);
		tTop:SetPoint("TOPLEFT", tBg, "TOPLEFT");
		tTop:SetPoint("TOPRIGHT", tBg, "TOPRIGHT");
		tTop:SetHeight(1);
		tBottom:SetPoint("BOTTOMLEFT", tBg, "BOTTOMLEFT");
		tBottom:SetPoint("BOTTOMRIGHT", tBg, "BOTTOMRIGHT");
		tBottom:SetHeight(1);
		tLeft:SetPoint("TOPLEFT", tBg, "TOPLEFT");
		tLeft:SetPoint("BOTTOMLEFT", tBg, "BOTTOMLEFT");
		tLeft:SetWidth(1);
		tRight:SetPoint("TOPRIGHT", tBg, "TOPRIGHT");
		tRight:SetPoint("BOTTOMRIGHT", tBg, "BOTTOMRIGHT");
		tRight:SetWidth(1);

		-- VuhDo sets the tag's text and colour whenever the field changes.
		hooksecurefunc(tHint, "SetText", updateHint);
		hooksecurefunc(tHint, "SetTextColor", updateHint);

		return tGroup;
	end);

	updateHint(tHint);
end

-- A spell field (Hechizos, Benef.): its type tag centred on the right, with its pill.
local SPELL_FIELD_H = 20;

local function placeField(anEditBox, aRelative, anX, anY, aWidth)
	if not anEditBox then
		return;
	end

	move(anEditBox, aRelative, anX, anY, aWidth, SPELL_FIELD_H);

	local tHint = _G[anEditBox:GetName() .. "Hint"];

	if tHint then
		save(tHint, true);
		tHint:ClearAllPoints();
		tHint:SetPoint("RIGHT", anEditBox, "RIGHT", -6, 0);
		sMoved[tHint] = true;
	end

	decorateHint(anEditBox);
end

-- General sub-tabs: boxes sized to their content in two columns, options
-- packed closer inside them. Positions come from VuhDo_Harbinger_PanelData.lua,
-- generated from VuhDo's XML; frames that do not exist are left alone.
local function layoutPanels()
	for tSubName, tBoxes in pairs(ns.PANEL_LAYOUT or { }) do
		local tSub = _G[tSubName];

		if tSub then
			for _, tEntry in ipairs(tBoxes) do
				local tBox = _G[tEntry["box"]];
				local tRect = tEntry["rect"];

				if tBox then
					save(tBox);
					tBox:ClearAllPoints();
					tBox:SetPoint("TOPLEFT", tSub, "TOPLEFT", tRect[1], -tRect[2]);
					tBox:SetSize(tRect[3], tRect[4]);
					sMoved[tBox] = true;
					decorateBox(tBox, tEntry["title"], tEntry["separators"]);

					local tHasTriState = false;

					for tName, tPos in pairs(tEntry["options"]) do
						local tOption = _G[tName];

						if tOption then
							save(tOption);
							tOption:ClearAllPoints();
							tOption:SetPoint("TOPLEFT", tBox, "TOPLEFT", tPos[1], -tPos[2]);

							if tPos[3] then
								tOption:SetWidth(tPos[3]);
							end

							if tPos[4] then
								sCheckTextWidth[tOption] = tPos[4];
								placeCheckText(tOption);
							end

							decorateHint(tOption);

							sMoved[tOption] = true;

							if _G[tName .. "Slider"] then
								decorateSlider(tOption);
							elseif _G[tName .. "TextureSwatch1"] then
								decorateTriState(tOption);
								tHasTriState = true;
							end
						end
					end

					if tHasTriState then
						decorateTriLegend(tBox);
					end
				end
			end
		end
	end
end



-- Larger text in the window and the sidebar (the tooltip keeps its size).
-- Only text VuhDo has just styled with the skin font is enlarged: VuhDo has
-- already recorded its original size, and puts it back for other skins.
local FONT_BOOST = 2;
local sBoosted = { };

local function normalizePath(aPath)
	return aPath and aPath:lower():gsub("/", "\\") or "";
end

local function isInTooltip(aRegion)
	local tParent = aRegion;

	for _ = 1, 12 do
		tParent = tParent and tParent.GetParent and tParent:GetParent();

		if tParent == VuhDoOptionsTooltip then
			return true;
		end
	end

	return false;
end

local function boostFonts(aComponent)
	local tSkinFont = normalizePath(ns.FONTS["bold"]);

	if tSkinFont == "" or not aComponent or isInTooltip(aComponent) then
		return;
	end

	local tRegions = { aComponent:GetRegions() };

	for tCnt = 1, #tRegions do
		local tRegion = tRegions[tCnt];

		if tRegion:GetObjectType() == "FontString" and not isTypeTag(tRegion) then
			local tPath, tSize, tFlags = tRegion:GetFont();

			if tPath and normalizePath(tPath) == tSkinFont and sBoosted[tRegion] ~= tSize then
				tRegion:SetFont(tPath, tSize + FONT_BOOST, tFlags or "");
				sBoosted[tRegion] = tSize + FONT_BOOST;
			end
		end
	end
end

local function unboostFonts()
	for tRegion, tSize in pairs(sBoosted) do
		local tPath, tCurrent, tFlags = tRegion:GetFont();

		if tPath and tCurrent == tSize then
			tRegion:SetFont(tPath, tSize - FONT_BOOST, tFlags or "");
		end
	end

	wipe(sBoosted);
end

local SHORT_WINDOW = 300;  -- below this height (¡Mover!) the tabs move closer

local function layout()
	local tRail = getRail();
	local tY = -8;
	local tWidth = RAIL_WIDTH - 8;
	local tTabHeight = TAB_HEIGHT;

	-- VuhDo makes the window short on ¡Mover! so the panels can be seen.
	local tWindowH = VuhDoNewOptionsTabbedFrame and VuhDoNewOptionsTabbedFrame:GetHeight();

	if tWindowH and tWindowH > 0 and tWindowH < SHORT_WINDOW then
		tY = -4;
		tTabHeight = math.min(TAB_HEIGHT, math.floor((tWindowH + RAIL_BOTTOM - 10) / #MAIN_TABS) - 1);
	end

	tRail:Show();
	tRail["footer"]:Show();
	sGuide:Hide();
	layoutHeader(tRail["header"]);

	for _, tCaption in pairs(sCaptions) do
		tCaption:Hide();
	end

	if VuhDoNewOptionsTabbedFrameOkayCancelPanel then
		VuhDoNewOptionsTabbedFrameOkayCancelPanel:Hide();
	end

	for _, tId in ipairs(MAIN_TABS) do
		local tButton = tabButton(tId);

		if tButton then
			place(tButton, 4, tY, tWidth, tTabHeight);
			styleTab(tButton, tId);
			tY = tY - tTabHeight - 1;

			-- The Panels tab calls its frame "VuhDoNewOptionsPanel" but the
			-- frame is "VuhDoNewOptionsPanelPanel"; both names are tried.
			local tPanel = tButton["tabPanel"];
			local tRadioPanel = tButton:GetChecked() and tPanel
				and (_G[tPanel .. "RadioPanel"] or _G[tPanel .. "PanelRadioPanel"]);

			if tRadioPanel then
				local tTop = tY - 2;
				tY = tTop;

				for _, tRow in ipairs(subRows(tRadioPanel)) do
					if tRow:GetObjectType() == "CheckButton" then
						place(tRow, 4 + SUB_INDENT, tY, tWidth - SUB_INDENT, SUB_HEIGHT);
						styleSub(tRow);
						tY = tY - SUB_HEIGHT - 1;
					else
						place(tRow, 4 + SUB_INDENT + 8, tY - 2, tWidth - SUB_INDENT - 8, CAPTION_HEIGHT);

						if not sCaptions[tRow] then
							sCaptions[tRow] = tRail:CreateFontString(nil, "OVERLAY");
							setFont(sCaptions[tRow], 9, "medium");
							sCaptions[tRow]:SetTextColor(unpack(P["MUTED"]));
							sCaptions[tRow]:SetJustifyH("LEFT");
						end

						sCaptions[tRow]:SetText(captionText(tRow));
						sCaptions[tRow]:ClearAllPoints();
						sCaptions[tRow]:SetPoint("LEFT", tRow, "LEFT", 0, 0);
						sCaptions[tRow]:Show();
						hideVuhDo(tRow);
						tY = tY - CAPTION_HEIGHT - 2;
					end
				end

				sGuide:ClearAllPoints();
				sGuide:SetPoint("TOPLEFT", tRail, "TOPLEFT", 4 + SUB_INDENT - 8, tTop);
				sGuide:SetPoint("BOTTOMLEFT", tRail, "TOPLEFT", 4 + SUB_INDENT - 8, tY + 1);
				sGuide:Show();
				tY = tY - 6;
			end
		end
	end

	layoutPanels();
	sApplied = true;

	updateSearchHint();

	for _, tLayout in ipairs(ns.layouts) do
		tLayout();
	end
end

local function unlayout()
	if sRail then
		sRail:Hide();
		sRail["footer"]:Hide();
		sRail["header"]:Hide();
	end

	unlayoutHeader();

	for tFrame, tLevel in pairs(sLevels) do
		tFrame:SetFrameLevel(tLevel);
	end

	wipe(sLevels);

	if VuhDoNewOptionsTabbedFrameOkayCancelPanel then
		VuhDoNewOptionsTabbedFrameOkayCancelPanel:Show();
	end

	for tRegion in pairs(sMoved) do
		restore(tRegion);

		if tRegion.GetObjectType and tRegion:GetObjectType() == "CheckButton" then
			unstyle(tRegion);
		end
	end

	wipe(sMoved);

	for tFrame in pairs(sHidden) do
		tFrame:Show();
	end

	wipe(sHidden);
	updateSearchHint();
	resetTooltip();
	hideDecorations();
	unboostFonts();

	for tLabel in pairs(sWidened) do
		tLabel:SetWidth(0);
	end

	wipe(sWidened);

	for tButton in pairs(sLabelTexts) do
		splitLabel(tButton);
	end

	for tLabel, tAlpha in pairs(sFitAlpha) do
		tLabel:SetAlpha(tAlpha);
	end

	wipe(sFitAlpha);
	restoreTexts();
	restoreTextScales();

	sApplied = false;

	-- Things that must happen once every frame has its place back (VuhDo
	-- placing again what it places itself).
	for _, tFunction in ipairs(ns.afterUnlayout) do
		tFunction();
	end

	-- Let VuhDo redraw its own tab style on the restored positions.
	if VUHDO_lnfSkinApplyAll then
		sGuard = true;
		VUHDO_lnfSkinApplyAll();
		sGuard = false;
	end
end



-- Tooltip: option name as a title, then VuhDo's text in a softer colour.
local sTitle;
local sTooltipAccent;

-- Back to VuhDo's own tooltip layout. VuhDo sets the text and the height
-- again every time it shows the tooltip.
resetTooltip = function()
	if sTitle then
		sTitle:Hide();
		sTooltipAccent:Hide();
		restore(VuhDoOptionsTooltipText);
	end
end

local function styleTooltip(aComponent)
	local tTooltip = VuhDoOptionsTooltip;
	local tBody = VuhDoOptionsTooltipText;
	local tBodyText = VuhDoOptionsTooltipTextText;

	if not tTooltip or not tBody or not tBodyText then
		return;
	end

	if not sTitle then
		save(tBody);

		sTitle = tTooltip:CreateFontString(nil, "OVERLAY");
		sTitle:SetJustifyH("LEFT");

		sTooltipAccent = texture(tTooltip, "OVERLAY", P["GREEN"]);
		sTooltipAccent:SetPoint("TOPLEFT", 1, -1);
		sTooltipAccent:SetPoint("TOPRIGHT", -1, -1);
		sTooltipAccent:SetHeight(2);
	end

	if not isActive() then
		resetTooltip();

		return;
	end

	local tLabel = aComponent and aComponent:GetName() and _G[aComponent:GetName() .. "Label"];
	local tTitleText = tLabel and tLabel.GetText and tLabel:GetText();

	if tTitleText then
		tTitleText = tTitleText:gsub("%s*\n%s*", " ");
	end

	local tFont, tSize, tFlags = tBodyText:GetFont();

	if tFont then
		sTitle:SetFont(tFont, (tSize or 12) + 1, tFlags or "");
	end

	sTitle:SetTextColor(1, 1, 1, 1);
	sTitle:SetWidth(tBodyText:GetWidth());

	local tTitleHeight = 0;

	if tTitleText and tTitleText ~= "" and tTitleText ~= tBodyText:GetText() then
		sTitle:ClearAllPoints();
		sTitle:SetPoint("TOPLEFT", tTooltip, "TOPLEFT", 6, -8);
		sTitle:SetText(tTitleText);
		sTitle:Show();
		tTitleHeight = sTitle:GetStringHeight() + 4;
	else
		sTitle:Hide();
	end

	tBody:ClearAllPoints();
	tBody:SetPoint("TOPLEFT", tTooltip, "TOPLEFT", 5, -8 - tTitleHeight);
	tTooltip:SetHeight(tBodyText:GetHeight() + tTitleHeight + 16);

	if tTooltip.SetBackdropColor then
		tTooltip:SetBackdropColor(0.043, 0.043, 0.043, 0.97);
		tTooltip:SetBackdropBorderColor(unpack(P["LINE_2"]));
	end

	sTooltipAccent:Show();

	-- Drop-downs: VuhDo puts the tooltip right of the frame, which is narrower
	-- than the box it draws (scroll combos draw above a 1-high frame), so the
	-- tooltip covered the box under the cursor. Right of the visible box
	-- instead, with VuhDo's gap, like every other tooltip.
	local tName = aComponent and aComponent:GetName();
	local tRight = tName and _G[tName .. "Right"];

	if tRight and _G[tName .. "Left"] and _G[tName .. "Button"] and tRight:IsShown() then
		tTooltip:ClearAllPoints();
		tTooltip:SetPoint("LEFT", tRight, "RIGHT", 3, 0);
	end
end



local function apply()
	if sGuard then
		return;
	end

	if isActive() then
		layout();
	elseif sApplied then
		unlayout();
	end
end

-- VuhDo restyles its frames over several frames after showing the window,
-- so the layout is applied now, on the next frame and a little later. A click
-- on a tab reaches here through two of VuhDo's functions: the passes still
-- waiting are not repeated, only the last one asked for of each kind is run.
local sNextFrame, sLater = 0, 0;

local function schedule()
	apply();

	sNextFrame, sLater = sNextFrame + 1, sLater + 1;
	local tNextFrame, tLater = sNextFrame, sLater;

	C_Timer.After(0, function()
		if tNextFrame == sNextFrame then
			apply();
		end
	end);

	C_Timer.After(0.2, function()
		if tLater == sLater then
			apply();
		end
	end);
end



-- Drop-down boxes whose value is shown on the left: the text starts the same
-- distance from the left edge in every kind of VuhDo drop-down (they all draw
-- a Left and a Right piece, which is where the box is seen).
local COMBO_TEXT_X, COMBO_BUTTON_W = 10, 30;

local function comboText(aCombo)
	local tName = aCombo and aCombo:GetName();
	local tText = tName and _G[tName .. "Text"];
	local tLeft, tRight = tName and _G[tName .. "Left"], tName and _G[tName .. "Right"];

	if not tText or not tLeft or not tRight then
		return;
	end

	save(tText, true, true);
	tText:ClearAllPoints();
	tText:SetPoint("LEFT", tLeft, "LEFT", COMBO_TEXT_X, 0);
	tText:SetPoint("RIGHT", tRight, "RIGHT", -COMBO_BUTTON_W, 0);
	tText:SetJustifyH("LEFT");
	sMoved[tText] = true;
end

-- The grid of the boxes: columns of equal width from a check box's frame
-- (CHECK_X into the box) to 12 from the box's right edge; a cell leaves 8 to
-- the next one.
local CHECK_X = 13;

local function columnWidth(aBoxWidth, aColumns)
	return math.floor((aBoxWidth - CHECK_X - 12) / aColumns);
end

local function cellX(aColumnW, aColumn)
	return CHECK_X + (aColumn - 1) * aColumnW;
end

local function cellW(aColumnW, aSpan)
	return (aSpan or 1) * aColumnW - 8;
end

-- A text of Harbinger's in the font and colour of a VuhDo box title (aModel).
local function titleFont(aFontString, aModel)
	local tFont, tSize, tFlags;

	if aModel then
		tFont, tSize, tFlags = aModel:GetFont();
		aFontString:SetTextColor(aModel:GetTextColor());
	end

	if tFont then
		aFontString:SetFont(tFont, tSize or 13, tFlags or "");
	else
		setFont(aFontString, 13);
	end
end

-- A box of Harbinger's behind VuhDo's controls, looking like VuhDo's panels,
-- its title a text of VuhDo's in the panels' title font (aModelTitle).
-- aLevelOf is the frame whose level the box takes, so that frame's controls
-- are drawn over it. Returns the box and the name of its title, if it has one.
local function ownBox(anOwner, aKey, aParent, aLevelOf, aTitle, aModelTitle, aName)
	local tName = aName or ("VuhDoHarbinger" .. aParent:GetName() .. aKey);

	local tBox = decoration(anOwner, aKey, function()
		local tFrame = CreateFrame("Frame", tName, aParent, "BackdropTemplate");
		backdrop(tFrame, P["CARBON"], P["LINE"]);
		tFrame:EnableMouse(false);
		tFrame:CreateFontString(tName .. "Title", "OVERLAY");
		return tFrame;
	end);

	tBox:SetFrameLevel(aLevelOf:GetFrameLevel());

	local tTitle = _G[tName .. "Title"];
	titleFont(tTitle, aModelTitle);
	tTitle:SetText(aTitle or "");

	return tBox, (aTitle and tName .. "Title") or nil;
end

-- The selected row of a VuhDo list (bouquet items, local keys) gets a green
-- mark VuhDo's skin cannot draw. Lists are named by a pattern of their rows.
local sListRows = { };

local function listMark(aRow)
	if not isActive() or not sApplied then
		return;
	end

	local tMark = decoration(aRow, "mark", function()
		local tTexture = texture(aRow, "OVERLAY", P["GREEN"]);
		tTexture:SetPoint("TOPLEFT", aRow, "TOPLEFT", 0, 0);
		tTexture:SetPoint("BOTTOMLEFT", aRow, "BOTTOMLEFT", 0, 0);
		tTexture:SetWidth(3);
		return tTexture;
	end);

	tMark:SetShown(aRow["skinListEntrySelected"] == true);
end

-- VuhDo buttons: the name centred instead of in the top left corner (with
-- anOffsetX, in the room left of an icon).
local function centreText(aButton, anOffsetX)
	local tText = aButton and _G[aButton:GetName() .. "Text"];

	if tText then
		save(tText, true);
		tText:ClearAllPoints();
		tText:SetPoint("CENTER", aButton, "CENTER", anOffsetX or 0, 0);
		tText:SetJustifyH("CENTER");
		sMoved[tText] = true;
	end

	return tText;
end

-- A VuhDo button's name on one line ("Guardar\ncomo...").
local function oneLineButton(aButton)
	local tText = aButton and _G[aButton:GetName() .. "Text"];

	if tText and textOf(tText):find("\n") then
		setText(tText, (textOf(tText):gsub("%s*\n%s*", " ")));
	end
end

-- A VuhDo button on the left of the footer (Back, Aplicar a todo, the
-- wizard's Aplicar): its name on one line, centred left of its icon. With
-- anIconRight its icon goes to its right end.
local function footerLeft(aButton, aWidth, aTextX, anIconRight)
	local tFooter = sRail and sRail["footer"];

	if not aButton or not tFooter then
		return;
	end

	move(aButton, tFooter, 12, 0, aWidth, 26, "LEFT", "LEFT");
	raise(aButton, tFooter);

	if anIconRight then
		move(_G[aButton:GetName() .. "Icon"], aButton, -6, 0, 16, 16, "RIGHT", "RIGHT");
	end

	oneLineButton(aButton);
	centreText(aButton, aTextX);
end

-- Shared with the layout files of every tab.
ns.L = {
	["isActive"] = isActive,
	["isApplied"] = function() return sApplied; end,
	["WHITE"] = WHITE,
	["texture"] = texture,
	["setFont"] = setFont,
	["save"] = save,
	-- Registers a region moved by the caller, so it is restored for other skins.
	["moved"] = function(aRegion) sMoved[aRegion] = true; end,
	["move"] = move,
	["anchorLabel"] = anchorLabel,
	["placeField"] = placeField,
	["decoration"] = decoration,
	["existingDecoration"] = existingDecoration,
	["decorateBox"] = decorateBox,
	["decorateSlider"] = decorateSlider,
	["joinLabel"] = joinLabel,
	["placeCheckText"] = function(aButton, aWidth)
		sCheckTextWidth[aButton] = aWidth;
		placeCheckText(aButton);
	end,
	["raise"] = raise,
	["rail"] = function() return sRail; end,
	-- Hides one of VuhDo's frames; it is shown again for other skins.
	["hide"] = hideVuhDo,
	["setText"] = setText,
	["textOf"] = textOf,
	["oneLine"] = oneLine,
	["oneLineButton"] = oneLineButton,
	["scaleText"] = scaleText,
	["fitText"] = fitText,
	["MIN_TEXT_SCALE"] = MIN_TEXT_SCALE,
	["decorateHint"] = function(anEditBox) decorateHint(anEditBox); end,
	["decorateTriState"] = decorateTriState,
	["decorateTriLegend"] = decorateTriLegend,
	["comboText"] = comboText,
	["COMBO_TEXT_X"] = COMBO_TEXT_X,
	["CHECK_X"] = CHECK_X,
	["columnWidth"] = columnWidth,
	["cellX"] = cellX,
	["cellW"] = cellW,
	["titleFont"] = titleFont,
	["ownBox"] = ownBox,
	["listMark"] = listMark,
	-- Rows whose name matches aPattern are marked when VuhDo selects one.
	["markListRows"] = function(aPattern) table.insert(sListRows, aPattern); end,
	["centreText"] = centreText,
	["footerLeft"] = footerLeft,
	["BUTTON_STYLES"] = BUTTON_STYLES,
};



sFrame:HookScript("OnShow", schedule);

for _, tFunction in ipairs({ "VUHDO_newOptionsTabbedClickedClicked", "VUHDO_lnfTabRadioButtonClicked", "VUHDO_lnfSkinSetActive" }) do
	if _G[tFunction] then
		hooksecurefunc(tFunction, schedule);
	end
end

if VUHDO_lnfRadioButtonClicked then
	hooksecurefunc("VUHDO_lnfRadioButtonClicked", function(aButton)
		if isMainTab(aButton) then
			schedule();
		end
	end);
end

-- VuhDo (re)draws tabs and sub-tabs here: after its first pass the look can
-- safely be replaced, and it is replaced again after every redraw.
if VUHDO_lnfSkinDecorateTab then
	hooksecurefunc("VUHDO_lnfSkinDecorateTab", function(aButton)
		if not aButton then
			return;
		end

		aButton["harbingerDecorated"] = true;

		if sGuard or not isActive() or not sMoved[aButton] then
			return;
		end

		for _, tId in ipairs(MAIN_TABS) do
			if tabButton(tId) == aButton then
				styleTab(aButton, tId);
				return;
			end
		end

		styleSub(aButton);
	end);
end

if VUHDO_lnfShowTooltip then
	hooksecurefunc("VUHDO_lnfShowTooltip", styleTooltip);
end

-- VuhDo styles a list row whenever it is selected or not any more.
if VUHDO_lnfSkinStyleListEntry then
	hooksecurefunc("VUHDO_lnfSkinStyleListEntry", function(aRow)
		local tName = aRow and aRow:GetName();

		if not tName then
			return;
		end

		for _, tPattern in ipairs(sListRows) do
			if tName:find(tPattern) then
				listMark(aRow);
				return;
			end
		end
	end);
end

-- Drop-downs: the chosen value and the entries of the list on one line.
if VUHDO_lnfComboSetSelectedValue then
	hooksecurefunc("VUHDO_lnfComboSetSelectedValue", function(aComboBox)
		if isActive() and aComboBox and aComboBox:GetName() then
			oneLine(_G[aComboBox:GetName() .. "Text"]);
		end
	end);
end

if VUHDO_lnfComboInitItems then
	hooksecurefunc("VUHDO_lnfComboInitItems", function(aComboBox)
		local tName = isActive() and aComboBox and aComboBox:GetName();

		if not tName then
			return;
		end

		for tCnt = 1, 200 do
			local tItem = _G[tName .. "SelectPanelItem" .. tCnt] or _G[tName .. "ScrollPanelSelectPanelItem" .. tCnt];

			if not tItem then
				break;
			end

			oneLine(_G[tItem:GetName() .. "LabelLabel"]);
		end
	end);
end

-- VuhDo styles every component through this function (when the window opens,
-- when the skin changes, on hover...). Afterwards Harbinger enlarges the text
-- and puts slider labels back where it wants them.
--
-- VuhDo also styles a component every time it is shown (VUHDO_lnfPatchFont),
-- through a reference to its styling function taken before Harbinger loaded,
-- and puts check box names back where its skin wants them
-- (VUHDO_lnfSkinApplyCheckLabelAnchors); Harbinger follows all three.
local function afterSkin(aComponent)
	if sGuard or not aComponent or not isActive() then
		return;
	end

	boostFonts(aComponent);

	if sDecorations[aComponent] and sDecorations[aComponent]["overlay"] then
		updateTriState(aComponent);
	end

	local tFrame = aComponent;

	if aComponent:GetObjectType() == "Slider" then
		tFrame = aComponent:GetParent();
	end

	if tFrame and sMoved[tFrame] and tFrame:GetName() and _G[tFrame:GetName() .. "Slider"] then
		decorateSlider(tFrame);
	end

	if sCheckTextWidth[aComponent] and sMoved[aComponent] then
		placeCheckText(aComponent);
	end

	if existingDecoration(aComponent, "fitLabel") and sMoved[aComponent] then
		styleSub(aComponent);
	end
end

for _, tFunction in ipairs({ "VUHDO_lnfSkinApplyToComponent", "VUHDO_lnfSkinApplyCheckLabelAnchors", "VUHDO_lnfPatchFont" }) do
	if _G[tFunction] then
		hooksecurefunc(tFunction, afterSkin);
	end
end
