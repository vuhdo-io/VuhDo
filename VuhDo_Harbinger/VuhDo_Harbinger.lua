-- Harbinger skin for the VuhDo options window.
--
-- Registers a skin through VuhDo's public VUHDO_registerSkin(), the same call
-- VuhDo uses for its own Classic and Dark skins. No VuhDo file is changed and
-- the player's VuhDo settings are never read or written: the skin only sets
-- colours, the font and texture tints of the options window.
--
-- Version 1 starts from a copy of the Dark skin (its layout styles and
-- textures) and replaces its palette with the Harbinger Tech colours.

local ADDON_NAME, ns = ...;
local ADDON_PATH = "Interface\\AddOns\\" .. ADDON_NAME .. "\\";

if not VUHDO_registerSkin or not VUHDO_OPTIONS_SKINS or not VUHDO_OPTIONS_SKINS["Dark"] then
	print("|cffff4747" .. ADDON_NAME .. ":|r VuhDo Options with skin support not found.");
	return;
end



-- Harbinger Tech palette (r, g, b, a)
local RAIL = { 0.059, 0.059, 0.059, 1 };     -- #0f0f0f header
local BLACK = { 0.071, 0.071, 0.071, 1 };    -- #121212 window
local CARBON = { 0.118, 0.118, 0.118, 1 };   -- #1e1e1e boxes
local CARBON_2 = { 0.094, 0.094, 0.094, 1 }; -- #181818 inputs, lists
local LINE = { 0.165, 0.165, 0.165, 1 };     -- #2a2a2a box borders
local LINE_2 = { 0.227, 0.227, 0.227, 1 };   -- #3a3a3a window and control borders
local TRACK = { 0.173, 0.173, 0.173, 1 };    -- #2c2c2c slider track
local GREEN = { 0.224, 1, 0.078, 1 };        -- #39FF14 accent
local GREEN_DIM = { 0.09, 0.22, 0.06, 1 };   -- selected list entry
local TEXT = { 0.86, 0.86, 0.89, 1 };        -- #dcdce2 text
local SOFT = { 0.635, 0.639, 0.718, 1 };     -- #a2a3b7 secondary text
local MUTED = { 0.337, 0.337, 0.455, 1 };    -- #565674 inactive tabs, glyphs
local RED = { 1, 0.278, 0.278, 1 };          -- #ff4747
local INK = { 0.04, 0.04, 0.04, 1 };         -- text on green
local SKIN_NAME = "Harbinger";

local function fontColor(aColor)
	return { ["TR"] = aColor[1], ["TG"] = aColor[2], ["TB"] = aColor[3], ["TO"] = aColor[4] };
end

local function deepCopy(aTable)
	local tCopy = { };

	for tKey, tValue in pairs(aTable) do
		tCopy[tKey] = type(tValue) == "table" and deepCopy(tValue) or tValue;
	end

	return tCopy;
end



local sSkin = deepCopy(VUHDO_OPTIONS_SKINS["Dark"]);

-- A brand name, so it is the same in every language.
sSkin["displayName"] = SKIN_NAME;

-- Space Grotesk covers Latin scripts only. Russian keeps the game font;
-- Korean and Chinese are switched to their own font by VuhDo itself.
if GetLocale() ~= "ruRU" then
	sSkin["font"] = ADDON_PATH .. "Fonts\\SpaceGrotesk-Bold.ttf";
else
	sSkin["font"] = nil;
end

sSkin["backdropColors"] = {
	["frame"] = { ["bg"] = BLACK, ["border"] = LINE_2 },
	["panel"] = { ["bg"] = CARBON, ["border"] = LINE },
	["scroll"] = { ["bg"] = CARBON_2, ["border"] = LINE },
	["footer"] = { ["bg"] = BLACK, ["border"] = LINE_2 },
	["slider"] = { ["bg"] = TRACK, ["border"] = TRACK },
};

sSkin["fontColors"] = {
	["normal"] = fontColor(TEXT),
	["title"] = fontColor({ 1, 1, 1, 1 }),
	["active"] = fontColor({ 1, 1, 1, 1 }),
	["value"] = fontColor(GREEN),
};

sSkin["tabLabelColors"] = {
	["active"] = fontColor(GREEN),
	["inactive"] = fontColor(SOFT),
};

sSkin["comboItemColors"] = {
	["normal"] = CARBON_2,
	["hover"] = { 0.16, 0.16, 0.16, 1 },
};

-- Show / leave alone / hide
sSkin["triStateValueColors"] = { GREEN, SOFT, RED };

sSkin["accentColor"] = GREEN;
sSkin["entrySelectColor"] = GREEN_DIM;
sSkin["glyphColor"] = MUTED;
sSkin["sliderArrowColor"] = SOFT;
sSkin["swatchBorderColor"] = LINE_2;

-- Tints are keyed by the original texture name.
sSkin["textureTints"] = sSkin["textureTints"] or { };
sSkin["textureTints"]["icon_check_2"] = GREEN;
sSkin["textureTints"]["slider_thumb_h"] = GREEN;

-- Check boxes and radio buttons drawn as in the Harbinger mockups. These are
-- VuhDo's own texture slots, so VuhDo swaps them back for other skins.
--   icon_blue_square: empty check box          icon_check: ticked check box
--   icon_black: empty radio button             icon_white: selected radio button
local WHITE_TINT = { 1, 1, 1, 1 };
sSkin["textures"] = sSkin["textures"] or { };
sSkin["textures"]["icon_blue_square"] = ADDON_PATH .. "Images\\ctl_box";
sSkin["textures"]["icon_check"] = ADDON_PATH .. "Images\\ctl_check";
sSkin["textures"]["icon_black"] = ADDON_PATH .. "Images\\ctl_radio";
sSkin["textures"]["icon_white"] = ADDON_PATH .. "Images\\ctl_radio_on";
sSkin["textureTints"]["icon_check"] = WHITE_TINT;
sSkin["textureTints"]["icon_white"] = WHITE_TINT;
sSkin["textureTints"]["icon_blue_square"] = WHITE_TINT;
sSkin["textureTints"]["icon_black"] = WHITE_TINT;
sSkin["textureTints"]["combo_check_mark"] = GREEN;
sSkin["textureTints"]["icon_tree_expand"] = GREEN;
sSkin["textureTints"]["icon_red"] = RED;
sSkin["textureTints"]["status_dot"] = SOFT;
sSkin["textureTints"]["combo_select_dot"] = SOFT;
sSkin["textureTints"]["icon_white_square"] = SOFT;
sSkin["textureTints"]["bar_example"] = TRACK;
-- Arrows moving list entries and the "+" of Add buttons, green as in the mockups.
sSkin["textureTints"]["icon_arrow_up"] = GREEN;
sSkin["textureTints"]["icon_arrow_down"] = GREEN;
sSkin["textureTints"]["icon_plus"] = GREEN;

-- Paneles > Indicadores: Harbinger's pictures of the indicators
-- (Images/Indicator_*.tga, from tools/indicator-images.js: the part the indicator
-- shows in green). VuhDo reads only these pictures from imagesPath. Their
-- plate a little darker than the card, no plate behind the names.
sSkin["imagesPath"] = ADDON_PATH .. "Images\\";
sSkin["indicatorPlate"] = BLACK;
sSkin["indicatorLabelPlate"] = { 0, 0, 0, 0 };

VUHDO_registerSkin(SKIN_NAME, sSkin);

-- Shared with the layout files.
ns.SKIN_NAME = SKIN_NAME;
ns.ADDON_NAME = ADDON_NAME;
ns.ADDON_PATH = ADDON_PATH;
-- Fonts for the texts Harbinger draws itself. Orbitron and Space Grotesk
-- cover Latin scripts only, so Russian, Korean and Chinese use the game font
-- for words. JetBrains Mono is only used for numbers, which every font has.
local sIsLatin = GetLocale() ~= "ruRU" and GetLocale() ~= "koKR" and GetLocale() ~= "zhCN" and GetLocale() ~= "zhTW";
ns.FONTS = {
	["bold"] = sIsLatin and (ADDON_PATH .. "Fonts\\SpaceGrotesk-Bold.ttf") or nil,
	["medium"] = sIsLatin and (ADDON_PATH .. "Fonts\\SpaceGrotesk-Medium.ttf") or nil,
	["brand"] = sIsLatin and (ADDON_PATH .. "Fonts\\Orbitron-Black.ttf") or nil,
	["data"] = ADDON_PATH .. "Fonts\\JetBrainsMono-Medium.ttf",
};
ns.palette = {
	["RAIL"] = RAIL, ["BLACK"] = BLACK, ["CARBON"] = CARBON, ["CARBON_2"] = CARBON_2, ["LINE"] = LINE, ["LINE_2"] = LINE_2,
	["TRACK"] = TRACK, ["GREEN"] = GREEN, ["TEXT"] = TEXT, ["SOFT"] = SOFT, ["MUTED"] = MUTED, ["RED"] = RED, ["INK"] = INK,
};

-- The green as a colour code inside a text ("|cff39ff14").
local function byte255(aValue) return math.floor(aValue * 255 + 0.5); end
ns.GREEN_CODE = string.format("|cff%02x%02x%02x", byte255(GREEN[1]), byte255(GREEN[2]), byte255(GREEN[3]));
