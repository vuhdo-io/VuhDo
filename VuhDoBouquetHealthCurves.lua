local _;

local pairs = pairs;
local tinsert = table.insert;
local tsort = table.sort;
local twipe = table.wipe;
local floor = math.floor;

local CreateColorCurve = C_CurveUtil and C_CurveUtil.CreateColorCurve;
local CreateCurve = C_CurveUtil and C_CurveUtil.CreateCurve;
local CreateColor = CreateColor;

local VUHDO_initClassColors;

local VUHDO_USER_CLASS_COLORS;
local VUHDO_USER_CLASS_GRADIENT_COLORS;
local VUHDO_ID_CLASSES;
local VUHDO_ID_PETS;

local sThresholdItems = { };
local sBreakpoints = { };
local sBreakpointCnt = 0;



--
function VUHDO_bouquetHealthCurvesInitLocalOverrides()

	VUHDO_initClassColors = _G["VUHDO_initClassColors"];

	VUHDO_USER_CLASS_COLORS = _G["VUHDO_USER_CLASS_COLORS"];
	VUHDO_USER_CLASS_GRADIENT_COLORS = _G["VUHDO_USER_CLASS_GRADIENT_COLORS"];
	VUHDO_ID_CLASSES = _G["VUHDO_ID_CLASSES"];
	VUHDO_ID_PETS = _G["VUHDO_ID_PETS"];

	return;

end



--
function VUHDO_getBaseTextColorKey(aR, aG, aB)

	return floor(aR * 255) * 65536 + floor(aG * 255) * 256 + floor(aB * 255);

end



--
function VUHDO_getOpacityScaleKey(anOpacity)

	if anOpacity == nil then
		return 100;
	end

	return floor((anOpacity * 100) + 0.5);

end



--
local function VUHDO_getThresholdFraction(anItem)

	return anItem["custom"][1] / 100;

end



--
local function VUHDO_isThresholdActiveAt(anIsAbove, aThresholdFraction, aHealthFraction)

	if anIsAbove then
		return aHealthFraction >= aThresholdFraction;
	end

	return aHealthFraction < aThresholdFraction;

end



--
local function VUHDO_resetBreakpoints()

	sBreakpointCnt = 0;
	twipe(sBreakpoints);

	return;

end



--
local tClampedFraction;
local function VUHDO_addBreakpoint(aHealthFraction)

	if aHealthFraction < 0 then
		tClampedFraction = 0;
	elseif aHealthFraction > 1 then
		tClampedFraction = 1;
	else
		tClampedFraction = aHealthFraction;
	end

	sBreakpointCnt = sBreakpointCnt + 1;
	sBreakpoints[sBreakpointCnt] = tClampedFraction;

	return;

end



--
local tFraction;
local tUniqueCnt;
local tLastFraction;
local function VUHDO_sortUniqueBreakpoints()

	if sBreakpointCnt <= 1 then
		return;
	end

	tsort(sBreakpoints);

	tLastFraction = sBreakpoints[1];
	tUniqueCnt = 1;

	for tIdx = 2, sBreakpointCnt do
		tFraction = sBreakpoints[tIdx];

		if tFraction ~= tLastFraction then
			tUniqueCnt = tUniqueCnt + 1;

			sBreakpoints[tUniqueCnt] = tFraction;

			tLastFraction = tFraction;
		end
	end

	sBreakpointCnt = tUniqueCnt;

	return;

end



--
local function VUHDO_addThresholdBreakpoints(aThresholdFraction)

	if aThresholdFraction > 0 then
		VUHDO_addBreakpoint(aThresholdFraction - 0.005);
	end

	VUHDO_addBreakpoint(aThresholdFraction);

	return;

end



--
local tThresholdItem;
local tThresholdFraction;
local tThresholdColor;
local tChainOpacity;
local tHasChainOpacity;
local function VUHDO_getHealthChainOpacityAt(aHealthFraction, aThresholdItems, aBaseOpacity, anIsBaseOpacityUsed)

	tChainOpacity = aBaseOpacity or 1;
	tHasChainOpacity = anIsBaseOpacityUsed and true or false;

	for tIdx = #aThresholdItems, 1, -1 do
		tThresholdItem = aThresholdItems[tIdx];
		tThresholdFraction = VUHDO_getThresholdFraction(tThresholdItem);

		if VUHDO_isThresholdActiveAt(tThresholdItem["name"] == "HEALTH_ABOVE", tThresholdFraction, aHealthFraction) then
			tThresholdColor = tThresholdItem["color"];

			if tThresholdColor["useBackground"] and not tThresholdColor["useOpacity"] then
				tChainOpacity = tThresholdColor["O"] or tChainOpacity;
			end

			if tThresholdColor["useOpacity"] then
				tChainOpacity = tChainOpacity * (tThresholdColor["O"] or 1);
				tHasChainOpacity = true;
			end
		end
	end

	if not tHasChainOpacity then
		tChainOpacity = 1;
	end

	return tChainOpacity;

end



--
local tThresholdItem;
local function VUHDO_collectHealthBreakpoints(anIsGradientMode)

	VUHDO_resetBreakpoints();

	VUHDO_addBreakpoint(0);
	VUHDO_addBreakpoint(1);

	if anIsGradientMode then
		VUHDO_addBreakpoint(0.25);
		VUHDO_addBreakpoint(0.50);
		VUHDO_addBreakpoint(0.70);
		VUHDO_addBreakpoint(0.85);
	end

	for tIdx = 1, #sThresholdItems do
		tThresholdItem = sThresholdItems[tIdx];

		VUHDO_addThresholdBreakpoints(VUHDO_getThresholdFraction(tThresholdItem));
	end

	VUHDO_sortUniqueBreakpoints();

	return;

end



do
	--
	local tModi;
	local tInvModi;
	local tR;
	local tG;
	local tB;
	local function VUHDO_getHealthGradientColorAt(aHealthFraction, aLowColor, aMedColor, aHighColor)

		tModi = (aHealthFraction ^ 1.7) * 2;

		if tModi > 1 then
			tModi = tModi - 1;

			if tModi > 1 then
				tModi = 1;
			end

			tInvModi = 1 - tModi;

			tR = aMedColor["R"] * tInvModi + aHighColor["R"] * tModi;
			tG = aMedColor["G"] * tInvModi + aHighColor["G"] * tModi;
			tB = aMedColor["B"] * tInvModi + aHighColor["B"] * tModi;
		else
			tInvModi = 1 - tModi;

			tR = aLowColor["R"] * tInvModi + aMedColor["R"] * tModi;
			tG = aLowColor["G"] * tInvModi + aMedColor["G"] * tModi;
			tB = aLowColor["B"] * tInvModi + aMedColor["B"] * tModi;
		end

		return tR, tG, tB;

	end



	--
	local sRadio;
	local sBaseColor;
	local sLowColor;
	local sMedColor;
	local sHighColor;
	local sHealthBright;
	local sIsGradientMode;
	local function VUHDO_getBaseHealthColorAt(aHealthFraction)

		if sIsGradientMode then
			return VUHDO_getHealthGradientColorAt(aHealthFraction, sLowColor, sMedColor, sHighColor);
		end

		if sBaseColor then
			if 2 == sRadio then
				return sBaseColor["R"] * sHealthBright, sBaseColor["G"] * sHealthBright, sBaseColor["B"] * sHealthBright;
			end

			return sBaseColor["R"], sBaseColor["G"], sBaseColor["B"];
		end

		return 1, 1, 1;

	end



	--
	local function VUHDO_mergeThresholdBackgroundColor(aR, aG, aB, aColor)

		if aColor["useBackground"] then
			aR = aColor["R"] or aR;
			aG = aColor["G"] or aG;
			aB = aColor["B"] or aB;
		end

		return aR, aG, aB;

	end



	--
	local tCurve;
	local tItem;
	local tName;
	local tClassBaseColor;
	local tA;
	local tThresholdColor;
	local tThresholdFraction;
	local tHealthFraction;
	local tStatusHealthOpacity;
	local tIsStatusHealthOpacityUsed;
	local tR;
	local tG;
	local tB;
	local tThresholdItem;
	function VUHDO_buildCompositeHealthCurve(aBouquet, anInfo)

		twipe(sThresholdItems);

		sRadio = 3;
		sBaseColor, sLowColor, sMedColor, sHighColor = nil, nil, nil, nil;
		sHealthBright = 1;
		sIsGradientMode = false;
		tStatusHealthOpacity = 1;
		tIsStatusHealthOpacityUsed = false;

		if not VUHDO_USER_CLASS_COLORS or not VUHDO_USER_CLASS_GRADIENT_COLORS then
			VUHDO_initClassColors();

			VUHDO_USER_CLASS_COLORS = _G["VUHDO_USER_CLASS_COLORS"];
			VUHDO_USER_CLASS_GRADIENT_COLORS = _G["VUHDO_USER_CLASS_GRADIENT_COLORS"];
		end

		for tCnt = 1, #aBouquet do
			tItem = aBouquet[tCnt];
			tName = tItem["name"];

			if tName == "STATUS_HEALTH" then
				sRadio = tItem["custom"]["radio"] or 3;
				sHealthBright = tItem["custom"]["bright"] or 1;

				if tItem["color"] then
					tStatusHealthOpacity = tItem["color"]["O"] or 1;
					tIsStatusHealthOpacityUsed = tItem["color"]["useOpacity"] and true or false;
				end

				if sRadio == 1 then
					sBaseColor = tItem["color"];
				elseif sRadio == 2 then
					if tItem["custom"]["isClassGradient"] and VUHDO_USER_CLASS_GRADIENT_COLORS and VUHDO_USER_CLASS_GRADIENT_COLORS[anInfo["classId"]] then
						tClassBaseColor = VUHDO_USER_CLASS_GRADIENT_COLORS[anInfo["classId"]]["min"];
						sBaseColor = tClassBaseColor or tItem["color"];
					else
						tClassBaseColor = VUHDO_USER_CLASS_COLORS and VUHDO_USER_CLASS_COLORS[anInfo["classId"]];
						sBaseColor = tClassBaseColor or tItem["color"];
					end
				else
					sHighColor = tItem["custom"]["grad_high"] or tItem["color"];
					sMedColor = tItem["custom"]["grad_med"];
					sLowColor = tItem["custom"]["grad_low"];
				end
			elseif tName == "HEALTH_BELOW" or tName == "HEALTH_ABOVE" then
				tinsert(sThresholdItems, tItem);
			end
		end

		sIsGradientMode = sRadio == 3 and sLowColor ~= nil and sMedColor ~= nil and sHighColor ~= nil;

		tCurve = CreateColorCurve();
		tCurve:SetType(Enum.LuaCurveType.Linear);

		if #sThresholdItems == 0 then
			if sIsGradientMode then
				VUHDO_collectHealthBreakpoints(true);

				for tBreakpointIdx = 1, sBreakpointCnt do
					tHealthFraction = sBreakpoints[tBreakpointIdx];
					tR, tG, tB = VUHDO_getBaseHealthColorAt(tHealthFraction);
					tA = VUHDO_getHealthChainOpacityAt(tHealthFraction, sThresholdItems, tStatusHealthOpacity, tIsStatusHealthOpacityUsed);

					tCurve:AddPoint(tHealthFraction, CreateColor(tR, tG, tB, tA));
				end
			elseif sBaseColor then
				tA = VUHDO_getHealthChainOpacityAt(0, sThresholdItems, tStatusHealthOpacity, tIsStatusHealthOpacityUsed);

				if 2 == sRadio then
					tCurve:AddPoint(0.00, CreateColor(sBaseColor["R"] * sHealthBright, sBaseColor["G"] * sHealthBright, sBaseColor["B"] * sHealthBright, tA));
					tCurve:AddPoint(1.00, CreateColor(sBaseColor["R"] * sHealthBright, sBaseColor["G"] * sHealthBright, sBaseColor["B"] * sHealthBright, tA));
				else
					tCurve:AddPoint(0.00, CreateColor(sBaseColor["R"], sBaseColor["G"], sBaseColor["B"], tA));
					tCurve:AddPoint(1.00, CreateColor(sBaseColor["R"], sBaseColor["G"], sBaseColor["B"], tA));
				end
			else
				tA = VUHDO_getHealthChainOpacityAt(0, sThresholdItems, tStatusHealthOpacity, tIsStatusHealthOpacityUsed);

				tCurve:AddPoint(0.00, CreateColor(1, 1, 1, tA));
				tCurve:AddPoint(1.00, CreateColor(1, 1, 1, tA));
			end

			twipe(sThresholdItems);

			return tCurve;
		end

		VUHDO_collectHealthBreakpoints(sIsGradientMode);

		for tBreakpointIdx = 1, sBreakpointCnt do
			tHealthFraction = sBreakpoints[tBreakpointIdx];
			tR, tG, tB = VUHDO_getBaseHealthColorAt(tHealthFraction);

			for tIdx = #sThresholdItems, 1, -1 do
				tThresholdItem = sThresholdItems[tIdx];
				tThresholdFraction = VUHDO_getThresholdFraction(tThresholdItem);

				if VUHDO_isThresholdActiveAt(tThresholdItem["name"] == "HEALTH_ABOVE", tThresholdFraction, tHealthFraction) then
					tThresholdColor = tThresholdItem["color"];
					tR, tG, tB = VUHDO_mergeThresholdBackgroundColor(tR, tG, tB, tThresholdColor);
				end
			end

			tA = VUHDO_getHealthChainOpacityAt(tHealthFraction, sThresholdItems, tStatusHealthOpacity, tIsStatusHealthOpacityUsed);
			tCurve:AddPoint(tHealthFraction, CreateColor(tR, tG, tB, tA));
		end

		twipe(sThresholdItems);

		return tCurve;

	end
end



do
	--
	local sStatusHealthOpacity;
	local sIsStatusHealthOpacityUsed;
	local tItem;
	local tName;
	local function VUHDO_collectHealthThresholdItems(aBouquet)

		twipe(sThresholdItems);

		sStatusHealthOpacity = 1;
		sIsStatusHealthOpacityUsed = false;

		for tCnt = 1, #aBouquet do
			tItem = aBouquet[tCnt];
			tName = tItem["name"];

			if tName == "STATUS_HEALTH" and tItem["color"] then
				sStatusHealthOpacity = tItem["color"]["O"] or 1;
				sIsStatusHealthOpacityUsed = tItem["color"]["useOpacity"] and true or false;
			elseif tName == "HEALTH_BELOW" or tName == "HEALTH_ABOVE" then
				tinsert(sThresholdItems, tItem);
			end
		end

		return;

	end



	--
	local tCurve;
	local tHealthFraction;
	local tOpacity;
	function VUHDO_buildHealthThresholdOpacityFactorCurve(aBouquet)

		VUHDO_collectHealthThresholdItems(aBouquet);

		if #sThresholdItems == 0 then
			return nil;
		end

		tCurve = CreateCurve();
		tCurve:SetType(Enum.LuaCurveType.Linear);

		VUHDO_collectHealthBreakpoints(false);

		for tBreakpointIdx = 1, sBreakpointCnt do
			tHealthFraction = sBreakpoints[tBreakpointIdx];
			tOpacity = VUHDO_getHealthChainOpacityAt(tHealthFraction, sThresholdItems, 1, true);

			tCurve:AddPoint(tHealthFraction, tOpacity);
		end

		twipe(sThresholdItems);

		return tCurve;

	end



	--
	local tCurve;
	local tHealthFraction;
	local tOpacity;
	local function VUHDO_buildScaledHealthThresholdOpacityCurve(aBouquet, aScale)

		VUHDO_collectHealthThresholdItems(aBouquet);

		tCurve = CreateCurve();
		tCurve:SetType(Enum.LuaCurveType.Linear);

		VUHDO_collectHealthBreakpoints(false);

		for tBreakpointIdx = 1, sBreakpointCnt do
			tHealthFraction = sBreakpoints[tBreakpointIdx];
			tOpacity = VUHDO_getHealthChainOpacityAt(tHealthFraction, sThresholdItems, sStatusHealthOpacity, sIsStatusHealthOpacityUsed);

			if aScale then
				tOpacity = tOpacity * aScale;
			end

			tCurve:AddPoint(tHealthFraction, tOpacity);
		end

		twipe(sThresholdItems);

		return tCurve;

	end



	--
	local tCurvesByScale;
	local tColor;
	local tOpacityScaleKey;
	local tItem;
	function VUHDO_prebuildHealthThresholdOpacityCurves(aTemplate, aBouquet)

		tCurvesByScale = { };

		for tCnt = 1, #aBouquet do
			tItem = aBouquet[tCnt];
			tColor = tItem["color"];

			if tColor and tColor["useBackground"] and tColor["useOpacity"] and tColor["O"] ~= nil then
				tOpacityScaleKey = VUHDO_getOpacityScaleKey(tColor["O"]);

				if not tCurvesByScale[tOpacityScaleKey] then
					tCurvesByScale[tOpacityScaleKey] = VUHDO_buildScaledHealthThresholdOpacityCurve(aBouquet, tColor["O"]);
				end
			end
		end

		aTemplate["thresholdOpacityCurvesByScale"] = tCurvesByScale;

		return;

	end
end



do
	--
	local tRedCurve;
	local tGreenCurve;
	local tBlueCurve;
	local tTextCurves;
	local tTextR;
	local tTextG;
	local tTextB;
	local tHealthFraction;
	local tThresholdFraction;
	local tTextThreshold;
	function VUHDO_buildHealthThresholdTextCurves(aTextThresholds, aBaseR, aBaseG, aBaseB)

		if not aTextThresholds or #aTextThresholds == 0 then
			return nil;
		end

		tRedCurve = CreateCurve();
		tRedCurve:SetType(Enum.LuaCurveType.Linear);

		tGreenCurve = CreateCurve();
		tGreenCurve:SetType(Enum.LuaCurveType.Linear);

		tBlueCurve = CreateCurve();
		tBlueCurve:SetType(Enum.LuaCurveType.Linear);

		VUHDO_resetBreakpoints();

		VUHDO_addBreakpoint(0);
		VUHDO_addBreakpoint(1);

		for tIdx = 1, #aTextThresholds do
			tTextThreshold = aTextThresholds[tIdx];
			VUHDO_addThresholdBreakpoints(tTextThreshold["fraction"]);
		end

		VUHDO_sortUniqueBreakpoints();

		for tBreakpointIdx = 1, sBreakpointCnt do
			tHealthFraction = sBreakpoints[tBreakpointIdx];
			tTextR = aBaseR or 1;
			tTextG = aBaseG or 1;
			tTextB = aBaseB or 1;

			for tThresholdIdx = 1, #aTextThresholds do
				tTextThreshold = aTextThresholds[tThresholdIdx];
				tThresholdFraction = tTextThreshold["fraction"];

				if VUHDO_isThresholdActiveAt(tTextThreshold["isAbove"], tThresholdFraction, tHealthFraction) then
					tTextR = tTextThreshold["TR"] or tTextR;
					tTextG = tTextThreshold["TG"] or tTextG;
					tTextB = tTextThreshold["TB"] or tTextB;
				end
			end

			tRedCurve:AddPoint(tHealthFraction, tTextR);
			tGreenCurve:AddPoint(tHealthFraction, tTextG);
			tBlueCurve:AddPoint(tHealthFraction, tTextB);
		end

		tTextCurves = {
			["R"] = tRedCurve,
			["G"] = tGreenCurve,
			["B"] = tBlueCurve,
		};

		return tTextCurves;

	end
end



do
	--
	local tTextCurvesByBaseColor;
	local tBaseTextColorKey;
	local function VUHDO_prebuildTextCurvesForBaseColor(aTemplate, aBaseR, aBaseG, aBaseB)

		tTextCurvesByBaseColor = aTemplate["textCurvesByBaseColor"];
		tBaseTextColorKey = VUHDO_getBaseTextColorKey(aBaseR, aBaseG, aBaseB);

		if not tTextCurvesByBaseColor[tBaseTextColorKey] then
			tTextCurvesByBaseColor[tBaseTextColorKey] = VUHDO_buildHealthThresholdTextCurves(aTemplate["textThresholds"], aBaseR, aBaseG, aBaseB);
		end

		return;

	end



	--
	local tClassColor;
	local function VUHDO_prebuildTextCurvesForClass(aTemplate, aClassId)

		tClassColor = VUHDO_USER_CLASS_COLORS and VUHDO_USER_CLASS_COLORS[aClassId];

		if not tClassColor then
			return;
		end

		VUHDO_prebuildTextCurvesForBaseColor(aTemplate, tClassColor["TR"] or 1, tClassColor["TG"] or 1, tClassColor["TB"] or 1);

		return;

	end



	--
	local tItem;
	local tColor;
	function VUHDO_prebuildHealthThresholdTextCurves(aTemplate, aBouquet)

		if not aTemplate["textThresholds"] or #aTemplate["textThresholds"] == 0 then
			return;
		end

		if not VUHDO_USER_CLASS_COLORS then
			VUHDO_initClassColors();

			VUHDO_USER_CLASS_COLORS = _G["VUHDO_USER_CLASS_COLORS"];
		end

		VUHDO_prebuildTextCurvesForBaseColor(aTemplate, 1, 1, 1);

		for tCnt = 1, #aBouquet do
			tItem = aBouquet[tCnt];

			if tItem["color"] and tItem["color"]["useText"] then
				tColor = tItem["color"];
				VUHDO_prebuildTextCurvesForBaseColor(aTemplate, tColor["TR"] or 1, tColor["TG"] or 1, tColor["TB"] or 1);
			end
		end

		for tClassId in pairs(VUHDO_ID_CLASSES) do
			VUHDO_prebuildTextCurvesForClass(aTemplate, tClassId);
		end

		VUHDO_prebuildTextCurvesForClass(aTemplate, VUHDO_ID_PETS);

		return;

	end
end