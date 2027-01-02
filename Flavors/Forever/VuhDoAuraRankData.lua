-- SpellName DB2 branch wowf build 1.60.1.71619
-- SpellEffect DB2 branch wowf build 1.60.1.71619 (aura apply effects only)
-- SkillLineAbility DB2 branch wowf build 1.60.1.71619 (player skill spells)
-- SpellMisc DB2 branch wowf build 1.60.1.71619 (passive filter)

VUHDO_AURA_RANK_GROUPS = {
	{ 10, 6141, 8427, 10185, 10186, 10187 },
	{ 17, 592, 600, 3747, 6065, 6066, 10898, 10899, 10900, 10901 },
	{ 99, 1735, 9490, 9747, 9898 },
	{ 116, 205, 837, 7322, 8406, 8407, 8408, 10179, 10180, 10181, 25304 },
	{ 118, 12824, 12825, 12826, 28271, 28272 },
	{ 120, 8492, 10159, 10160, 10161 },
	{ 122, 865, 6131, 10230 },
	{ 132, 2970, 11743 },
	{ 133, 143, 145, 3140, 8400, 8401, 8402, 10148, 10149, 10150, 10151, 25306 },
	{ 136, 3111, 3661, 3662, 13542, 13543, 13544 },
	{ 139, 6074, 6075, 6076, 6077, 6078, 10927, 10928, 10929, 25315, 425268, 425269, 425270, 425271, 425272, 425273, 425274, 425275, 425276, 425277 },
	{ 168, 7300, 7301 },
	{ 172, 6222, 6223, 7648, 11671, 11672, 25311 },
	{ 324, 325, 905, 945, 8134, 10431, 10432 },
	{ 339, 1062, 5195, 5196, 9852, 9853, 19970, 19971, 19972, 19973, 19974, 19975 },
	{ 348, 707, 1094, 2941, 11665, 11667, 11668, 25309 },
	{ 408, 8643 },
	{ 453, 8192, 10953 },
	{ 465, 643, 1032, 10290, 10291, 10292, 10293 },
	{ 467, 782, 1075, 8914, 9756, 9910 },
	{ 468, 16083 },
	{ 471, 16082 },
	{ 498, 5573 },
	{ 543, 8457, 8458, 10223, 10225 },
	{ 579, 16080 },
	{ 586, 9578, 9579, 9592, 10941, 10942 },
	{ 588, 602, 1006, 7128, 10951, 10952 },
	{ 589, 594, 970, 992, 2767, 10892, 10893, 10894 },
	{ 604, 8450, 8451, 10173, 10174 },
	{ 605, 10911, 10912 },
	{ 642, 1020 },
	{ 687, 696 },
	{ 689, 699, 709, 7651, 11699, 11700, 403677, 403685, 403686, 403687, 403688, 403689 },
	{ 694, 7400, 7402, 20559, 20560 },
	{ 702, 1108, 6205, 7646, 11707, 11708 },
	{ 703, 8631, 8632, 8633, 11289, 11290 },
	{ 704, 7658, 7659, 11717 },
	{ 706, 1086, 11733, 11734, 11735 },
	{ 710, 18647 },
	{ 740, 8918, 9862, 9863 },
	{ 755, 3698, 3699, 3700, 11693, 11694, 11695 },
	{ 770, 778, 9749, 9907 },
	{ 772, 6546, 6547, 6548, 11572, 11573, 11574 },
	{ 774, 1058, 1430, 2090, 2091, 3627, 8910, 9839, 9840, 9841, 25299, 417057, 417058, 417059, 417060, 417061, 417062, 417063, 417064, 417065, 417066, 417068 },
	{ 853, 5588, 5589, 10308 },
	{ 976, 10957, 10958 },
	{ 980, 1014, 6217, 11711, 11712, 11713 },
	{ 1008, 8455, 10169, 10170 },
	{ 1022, 5599, 10278 },
	{ 1079, 9492, 9493, 9752, 9894, 9896 },
	{ 1098, 11725, 11726 },
	{ 1120, 8288, 8289, 11675 },
	{ 1126, 5232, 5234, 6756, 8907, 9884, 9885 },
	{ 1130, 14323, 14324, 14325 },
	{ 1160, 6190, 11554, 11555, 11556 },
	{ 1243, 1244, 1245, 2791, 10937, 10938 },
	{ 1459, 1460, 1461, 10156, 10157 },
	{ 1463, 8494, 8495, 10191, 10192, 10193 },
	{ 1510, 14294, 14295 },
	{ 1513, 14326, 14327 },
	{ 1714, 11719 },
	{ 1715, 7372, 7373 },
	{ 1776, 1777, 8629, 11285, 11286 },
	{ 1784, 1785, 1786, 1787 },
	{ 1822, 1823, 1824, 9904 },
	{ 1850, 9821, 23099, 23109, 23110 },
	{ 1943, 8639, 8640, 11273, 11274, 11275 },
	{ 1949, 11683, 11684 },
	{ 1978, 13549, 13550, 13551, 13552, 13553, 13554, 13555, 25295, 425728, 425729, 425730, 425732, 425733, 425734, 425735, 425736, 425737 },
	{ 2070, 6770, 11297 },
	{ 2096, 10909 },
	{ 2120, 2121, 8422, 8423, 10215, 10216 },
	{ 2383, 8387 },
	{ 2580, 8388 },
	{ 2637, 18657, 18658 },
	{ 2652, 2943, 19249, 19251, 19252, 19253, 19254, 19261, 19262, 19264, 19265, 19266 },
	{ 2878, 5627, 10326 },
	{ 2908, 8955, 9901 },
	{ 2944, 19276, 19277, 19278, 19279, 19280 },
	{ 2947, 8316, 8317, 11770, 11771 },
	{ 2974, 14267, 14268 },
	{ 2983, 8696, 11305 },
	{ 3034, 14279, 14280 },
	{ 3674, 14296 },
	{ 5138, 6226, 11703, 11704 },
	{ 5143, 5144, 5145, 8416, 8417, 10211, 10212, 25345 },
	{ 5171, 6774 },
	{ 5211, 6798, 8983 },
	{ 5215, 6783, 9913, 24450, 24452, 24453 },
	{ 5225, 19883 },
	{ 5242, 6192, 6673, 11549, 11550, 11551, 25289 },
	{ 5246, 20511 },
	{ 5484, 17928 },
	{ 5570, 24974, 24975, 24976, 24977 },
	{ 5740, 6219, 11677, 11678 },
	{ 5782, 6213, 6215 },
	{ 6117, 22782, 22783 },
	{ 6136, 7321, 12484 },
	{ 6143, 8461, 8462, 10177, 28609 },
	{ 6229, 11739, 11740, 28610 },
	{ 6307, 7804, 7805, 11766, 11767 },
	{ 6343, 8198, 8204, 8205, 11580, 11581 },
	{ 6789, 17925, 17926 },
	{ 6896, 17461 },
	{ 6940, 20729 },
	{ 7001, 27873, 27874 },
	{ 7294, 10298, 10299, 10300, 10301 },
	{ 7302, 7320, 10219, 10220 },
	{ 7371, 26177, 26178, 26179, 26201, 27685 },
	{ 7386, 7405, 8380, 11596, 11597 },
	{ 7812, 19438, 19440, 19441, 19442, 19443 },
	{ 8050, 8052, 8053, 10447, 10448, 29228 },
	{ 8056, 8058, 10472, 10473 },
	{ 8122, 8124, 10888, 10890 },
	{ 8647, 8649, 8650, 11197, 11198 },
	{ 8921, 8924, 8925, 8926, 8927, 8928, 8929, 9833, 9834, 9835 },
	{ 8936, 8938, 8939, 8940, 8941, 9750, 9856, 9857, 9858, 436937, 436938, 436939, 436940, 436942, 436943, 436944, 436945, 436946 },
	{ 9005, 9823, 9827 },
	{ 9007, 9824, 9826 },
	{ 9035, 19281, 19282, 19283, 19284, 19285 },
	{ 9484, 9485, 10955 },
	{ 10795, 17450, 436289 },
	{ 10797, 19296, 19299, 19302, 19303, 19304, 19305 },
	{ 11113, 13018, 13019, 13020, 13021 },
	{ 11129, 28682 },
	{ 11327, 11329 },
	{ 11366, 12505, 12522, 12523, 12524, 12525, 12526, 18809 },
	{ 11426, 13031, 13032, 13033 },
	{ 12294, 21551, 21552, 21553 },
	{ 12536, 16246, 16870 },
	{ 13161, 1299445, 1299446, 1299447 },
	{ 13165, 14318, 14319, 14320, 14321, 14322, 25296 },
	{ 13797, 14298, 14299, 14300, 14301 },
	{ 13819, 1279399 },
	{ 13896, 19271, 19273, 19274, 19275 },
	{ 14278, 1329326 },
	{ 14752, 14818, 14819, 27841 },
	{ 14914, 15261, 15262, 15263, 15264, 15265, 15266, 15267 },
	{ 15407, 17311, 17312, 17313, 17314, 18807 },
	{ 15780, 17453 },
	{ 16060, 436329, 463006 },
	{ 16188, 17116 },
	{ 16689, 16810, 16811, 16812, 16813, 17329 },
	{ 16914, 17401, 17402 },
	{ 17458, 463005 },
	{ 17767, 17850, 17851, 17852, 17853, 17854 },
	{ 17877, 18867, 18868, 18869, 18870, 18871 },
	{ 18137, 19308, 19309, 19310, 19311, 19312 },
	{ 18265, 18879, 18880, 18881 },
	{ 19306, 20909, 20910, 1242634 },
	{ 19478, 19655, 19656, 19660 },
	{ 19479, 19652, 19653, 19654 },
	{ 19506, 20905, 20906, 1299346, 1299348 },
	{ 19577, 24394 },
	{ 19740, 19834, 19835, 19836, 19837, 19838, 25291 },
	{ 19742, 19850, 19852, 19853, 19854, 25290 },
	{ 19876, 19895, 19896 },
	{ 19888, 19897, 19898 },
	{ 19891, 19899, 19900 },
	{ 20043, 20190 },
	{ 20050, 426195 },
	{ 20116, 20922, 20923, 20924, 26573 },
	{ 20154, 20287, 20288, 20289, 20290, 20291, 20292, 20293, 21084 },
	{ 20162, 20305, 20306, 20307, 20308, 21082 },
	{ 20163, 20419, 20421, 20422, 20423, 1311649, 1311656 },
	{ 20165, 20347, 20348, 20349 },
	{ 20166, 20356, 20357 },
	{ 20185, 20344, 20345, 20346 },
	{ 20186, 20354, 20355 },
	{ 20188, 20300, 20301, 20302, 20303 },
	{ 20253, 20614, 20615, 427746 },
	{ 20375, 20915, 20918, 20919, 20920 },
	{ 20707, 20762, 20763, 20764, 20765 },
	{ 20925, 20927, 20928, 1239570 },
	{ 21562, 21564 },
	{ 21849, 21850 },
	{ 22419, 405168, 405194, 405321, 405324, 408521, 1239242, 1239243 },
	{ 23145, 23147, 23148 },
	{ 23162, 23164, 23165 },
	{ 23759, 23760, 23761, 23762 },
	{ 23881, 23892, 23893, 23894 },
	{ 24118, 24119, 24120, 414644, 1235826, 1235827, 1299332, 1328616, 1328617 },
	{ 24423, 24577, 24578, 24579 },
	{ 24529, 1310725 },
	{ 24583, 24586, 24587, 24640 },
	{ 24597, 24603, 24604, 24605 },
	{ 25027, 25029 },
	{ 25675, 25858, 25859, 434508 },
	{ 25780, 407627 },
	{ 25782, 25916 },
	{ 25863, 26655 },
	{ 25894, 25918 },
	{ 370637, 381598 },
	{ 401502, 1237312, 1237313 },
	{ 401556, 401558 },
	{ 401877, 1240848, 1240849 },
	{ 408120, 1238214, 1238215 },
	{ 414684, 414687, 414689 },
	{ 426320, 426325 },
	{ 436288, 463007 },
	{ 440892, 1311676, 1311677, 1311680 },
	{ 444678, 444681 },
	{ 461607, 1237632 },
	{ 469144, 1299448 },
	{ 473848, 473853, 473855 },
	{ 473858, 473859, 473860 },
	{ 473869, 473870, 473871 },
	{ 473874, 473875, 473877 },
	{ 473882, 473886, 473887 },
	{ 1217142, 1217143, 1217144 },
	{ 1217146, 1217147, 1217148 },
	{ 1217150, 1217151, 1217152 },
	{ 1217154, 1217155, 1217156 },
	{ 1259812, 1259813, 1259817, 1259821, 1259823 },
	{ 1264478, 1264479, 1264480, 1264481, 1264482 },
	{ 1264735, 1264736, 1264739, 1264741, 1264742 },
	{ 1264758, 1264927, 1264929, 1264930, 1264933 },
	{ 1265038, 1265039, 1265040, 1265041, 1265042 },
	{ 1265054, 1265055, 1265056, 1265057, 1265058 },
	{ 1265065, 1265066, 1265067, 1265068, 1265069 },
	{ 1265843, 1265878, 1265880, 1265881, 1265883 },
	{ 1265899, 1265901, 1265902, 1265903, 1265904 },
	{ 1277324, 1277325, 1277326, 1277327, 1277328 },
	{ 1277331, 1277332, 1277333, 1277334, 1277335 },
	{ 1277462, 1277634, 1277638, 1277639, 1277640 },
	{ 1310687, 1310785, 1310786 },
	{ 1310909, 1311593, 1311597 },
	{ 1316709, 1325756, 1325757, 1325758 },
	{ 1323902, 1323903 },
	{ 1330741, 1330763 }
};



VUHDO_AURA_PLAYER_SPELL_IDS = {
	[67] = true, -- Vindication
	[71] = true, -- Defensive Stance
	[126] = true, -- Eye of Kilrogg
	[130] = true, -- Slow Fall
	[131] = true, -- Water Breathing
	[355] = true, -- Taunt
	[458] = true, -- Brown Horse
	[459] = true, -- Gray Wolf
	[470] = true, -- Black Stallion
	[472] = true, -- Pinto Horse
	[546] = true, -- Water Walking
	[552] = true, -- Abolish Disease
	[578] = true, -- Black Wolf
	[580] = true, -- Large Timber Wolf
	[581] = true, -- Winter Wolf
	[603] = true, -- Bane of Doom
	[676] = true, -- Disarm
	[768] = true, -- Cat Form
	[783] = true, -- Travel Form
	[871] = true, -- Shield Wall
	[1002] = true, -- Eyes of the Beast
	[1010] = true, -- Curse of Idiocy
	[1044] = true, -- Blessing of Freedom
	[1066] = true, -- Aquatic Form
	[1161] = true, -- Challenging Shout
	[1462] = true, -- Beast Lore
	[1494] = true, -- Track Beasts
	[1515] = true, -- Tame Beast
	[1539] = true, -- Feed Pet Effect
	[1706] = true, -- Levitate
	[1719] = true, -- Recklessness
	[1725] = true, -- Distract
	[1833] = true, -- Cheap Shot
	[1953] = true, -- Blink
	[2094] = true, -- Blind
	[2457] = true, -- Battle Stance
	[2458] = true, -- Berserker Stance
	[2481] = true, -- Find Treasure
	[2565] = true, -- Shield Block
	[2645] = true, -- Ghost Wolf
	[2651] = true, -- Elune's Grace
	[2893] = true, -- Abolish Poison
	[3043] = true, -- Scorpid Sting
	[3045] = true, -- Rapid Fire
	[3169] = true, -- Invulnerability
	[4504] = true, -- Jeff Dummy 1
	[4511] = true, -- Phase Shift
	[5116] = true, -- Concussive Shot
	[5118] = true, -- Aspect of the Cheetah
	[5209] = true, -- Challenging Roar
	[5217] = true, -- Tiger's Fury
	[5229] = true, -- Enrage
	[5277] = true, -- Evasion
	[5302] = true, -- Defensive State
	[5384] = true, -- Feign Death
	[5487] = true, -- Bear Form
	[5500] = true, -- Sense Demons
	[5502] = true, -- Sense Undead
	[5697] = true, -- Unending Breath
	[5784] = true, -- Summon Felsteed
	[6150] = true, -- Quick Shots
	[6196] = true, -- Far Sight
	[6197] = true, -- Eagle Eye
	[6346] = true, -- Fear Ward
	[6358] = true, -- Seduction
	[6495] = true, -- Sentry Totem
	[6648] = true, -- Chestnut Mare
	[6653] = true, -- Dire Wolf
	[6654] = true, -- Brown Wolf
	[6777] = true, -- Gray Ram
	[6788] = true, -- Weakened Soul
	[6795] = true, -- Growl
	[6897] = true, -- Blue Ram
	[6898] = true, -- White Ram
	[6899] = true, -- Brown Ram
	[7267] = true, -- Grovel
	[7744] = true, -- Will of the Forsaken
	[7870] = true, -- Lesser Invisibility
	[7922] = true, -- Charge Stun
	[8394] = true, -- Striped Frostsaber
	[8395] = true, -- Emerald Raptor
	[8980] = true, -- Skeletal Horse
	[9634] = true, -- Dire Bear Form
	[10060] = true, -- Power Infusion
	[10787] = true, -- Panther
	[10788] = true, -- Leopard
	[10789] = true, -- Spotted Frostsaber
	[10790] = true, -- Tiger
	[10792] = true, -- Spotted Panther
	[10793] = true, -- Striped Nightsaber
	[10796] = true, -- Turquoise Raptor
	[10798] = true, -- Obsidian Raptor
	[10799] = true, -- Violet Raptor
	[10873] = true, -- Red Mechanostrider
	[10969] = true, -- Blue Mechanostrider
	[11958] = true, -- Ice Block
	[12042] = true, -- Arcane Power
	[12043] = true, -- Presence of Mind
	[12051] = true, -- Evocation
	[12292] = true, -- Sweeping Strikes
	[12323] = true, -- Piercing Howl
	[12328] = true, -- Death Wish
	[12355] = true, -- Impact
	[12494] = true, -- Frostbite
	[12579] = true, -- Winter's Chill
	[12705] = true, -- Long Daze
	[12809] = true, -- Concussion Blow
	[12966] = true, -- Flurry
	[12976] = true, -- Last Stand
	[13159] = true, -- Aspect of the Pack
	[13163] = true, -- Aspect of the Monkey
	[13750] = true, -- Adrenaline Rush
	[13877] = true, -- Blade Flurry
	[14177] = true, -- Cold Blood
	[14183] = true, -- Premeditation
	[14251] = true, -- Riposte
	[14751] = true, -- Inner Focus
	[14893] = true, -- Inspiration
	[15258] = true, -- Shadow Weaving
	[15269] = true, -- Blackout
	[15271] = true, -- Spirit Tap
	[15286] = true, -- Vampiric Embrace
	[15473] = true, -- Shadowform
	[15487] = true, -- Silence
	[15571] = true, -- Dazed
	[15779] = true, -- White Mechanostrider
	[15781] = true, -- Steel Mechanostrider
	[16055] = true, -- Nightsaber
	[16056] = true, -- Frostsaber
	[16058] = true, -- Primal Leopard
	[16059] = true, -- Tawny Sabercat
	[16081] = true, -- Arctic Wolf
	[16084] = true, -- Mottled Red Raptor
	[16166] = true, -- Lightning Mastery
	[16177] = true, -- Ancestral Fortitude
	[16488] = true, -- Blood Craze
	[16511] = true, -- Hemorrhage
	[16886] = true, -- Nature's Grace
	[16922] = true, -- Starfire Stun
	[17229] = true, -- Winterspring Frostsaber
	[17364] = true, -- Stormstrike
	[17454] = true, -- Unpainted Mechanostrider
	[17455] = true, -- Purple Mechanostrider
	[17456] = true, -- Red & Blue Mechanostrider
	[17459] = true, -- Icy Blue Mechanostrider
	[17460] = true, -- Frost Ram
	[17462] = true, -- Red Skeletal Horse
	[17463] = true, -- Blue Skeletal Horse
	[17464] = true, -- Brown Skeletal Horse
	[17465] = true, -- Green Skeletal Warhorse
	[17481] = true, -- Rivendare's Deathcharger
	[18093] = true, -- Pyroclasm
	[18118] = true, -- Aftermath
	[18223] = true, -- Curse of Exhaustion
	[18288] = true, -- Amplify Curse
	[18363] = true, -- Riding Kodo
	[18425] = true, -- Silenced - Kick
	[18461] = true, -- Vanish Purge
	[18498] = true, -- Silenced
	[18499] = true, -- Berserker Rage
	[18708] = true, -- Fel Domination
	[18989] = true, -- Gray Kodo
	[18990] = true, -- Brown Kodo
	[18991] = true, -- Green Kodo
	[18992] = true, -- Teal Kodo
	[19185] = true, -- Entrapment
	[19229] = true, -- Improved Wing Clip
	[19263] = true, -- Deterrence
	[19410] = true, -- Improved Concussive Shot
	[19480] = true, -- Paranoia
	[19503] = true, -- Scatter Shot
	[19574] = true, -- Bestial Wrath
	[19615] = true, -- Frenzy
	[19675] = true, -- Feral Charge
	[19746] = true, -- Concentration Aura
	[19753] = true, -- Divine Intervention
	[19878] = true, -- Track Demons
	[19879] = true, -- Track Dragonkin
	[19880] = true, -- Track Elementals
	[19882] = true, -- Track Giants
	[19884] = true, -- Track Undead
	[19885] = true, -- Track Hidden
	[20066] = true, -- Repentance
	[20164] = true, -- Seal of Justice
	[20170] = true, -- Stun
	[20184] = true, -- Judgement of Justice
	[20216] = true, -- Divine Favor
	[20217] = true, -- Blessing of Kings
	[20230] = true, -- Retaliation
	[20549] = true, -- War Stomp
	[20554] = true, -- Berserking
	[20572] = true, -- Blood Fury
	[20580] = true, -- Shadowmeld
	[20589] = true, -- Escape Artist
	[20594] = true, -- Stoneform
	[20600] = true, -- Perception
	[22717] = true, -- Black War Steed
	[22718] = true, -- Black War Kodo
	[22719] = true, -- Black Battlestrider
	[22720] = true, -- Black War Ram
	[22721] = true, -- Black War Raptor
	[22722] = true, -- Red Skeletal Warhorse
	[22723] = true, -- Black War Tiger
	[22724] = true, -- Black War Wolf
	[22812] = true, -- Barkskin
	[22842] = true, -- Frenzied Regeneration
	[22959] = true, -- Fire Vulnerability
	[23028] = true, -- Arcane Brilliance
	[23161] = true, -- Summon Dreadsteed
	[23214] = true, -- Summon Charger
	[23219] = true, -- Swift Mistsaber
	[23220] = true, -- Swift Dawnsaber
	[23221] = true, -- Swift Frostsaber
	[23222] = true, -- Swift Yellow Mechanostrider
	[23223] = true, -- Swift White Mechanostrider
	[23225] = true, -- Swift Green Mechanostrider
	[23227] = true, -- Swift Palomino
	[23228] = true, -- Swift White Steed
	[23229] = true, -- Swift Brown Steed
	[23238] = true, -- Swift Brown Ram
	[23239] = true, -- Swift Gray Ram
	[23240] = true, -- Swift White Ram
	[23241] = true, -- Swift Blue Raptor
	[23242] = true, -- Swift Olive Raptor
	[23243] = true, -- Swift Orange Raptor
	[23246] = true, -- Purple Skeletal Warhorse
	[23247] = true, -- Great White Kodo
	[23248] = true, -- Great Gray Kodo
	[23249] = true, -- Great Brown Kodo
	[23250] = true, -- Swift Brown Wolf
	[23251] = true, -- Swift Timber Wolf
	[23252] = true, -- Swift Gray Wolf
	[23338] = true, -- Swift Stormsaber
	[23509] = true, -- Frostwolf Howler
	[23510] = true, -- Stormpike Battle Charger
	[23694] = true, -- Improved Hamstring
	[24242] = true, -- Swift Razzashi Raptor
	[24252] = true, -- Swift Zulian Tiger
	[24259] = true, -- Spell Lock
	[24576] = true, -- Chromatic Mount
	[24858] = true, -- Moonkin Form
	[24907] = true, -- Moonkin Aura
	[24948] = true, -- Defensive State 2
	[25026] = true, -- Activate MG Turret
	[25771] = true, -- Forbearance
	[25898] = true, -- Greater Blessing of Kings
	[25953] = true, -- Summon Blue Qiraji Battle Tank
	[25999] = true, -- Boar Charge
	[26054] = true, -- Summon Red Qiraji Battle Tank
	[26055] = true, -- Summon Yellow Qiraji Battle Tank
	[26056] = true, -- Summon Green Qiraji Battle Tank
	[26064] = true, -- Shell Shield
	[26332] = true, -- Summon Mouth Tentacle
	[26651] = true, -- Execute
	[27681] = true, -- Prayer of Spirit
	[27683] = true, -- Prayer of Shadow Protection
	[27813] = true, -- Blessed Recovery
	[27828] = true, -- Focused Casting
	[28270] = true, -- Polymorph: Cow
	[29059] = true, -- Skeletal Steed
	[29131] = true, -- Bloodrage
	[29166] = true, -- Innervate
	[30165] = true, -- Elemental Devastation
	[30174] = true, -- Riding Turtle
	[30918] = true, -- Improved Sprint
	[43308] = true, -- Find Fish
	[64659] = true, -- Venomhide Ravasaur
	[398196] = true, -- Quick Draw
	[400009] = true, -- Between the Eyes
	[400012] = true, -- Blade Dance
	[400613] = true, -- Living Bomb
	[401417] = true, -- Regeneration
	[402004] = true, -- Pain Suppression
	[402668] = true, -- Vampiric Touch
	[402913] = true, -- Enraged Regeneration
	[402975] = true, -- Victorious
	[403215] = true, -- Commanding Shout
	[403619] = true, -- Fel Armor
	[403789] = true, -- Metamorphosis
	[403828] = true, -- Menace
	[406634] = true, -- Animated Lobster Molt
	[407788] = true, -- Avenging Wrath
	[407798] = true, -- Seal of Martyrdom
	[407804] = true, -- Divine Sacrifice
	[407880] = true, -- Inspiration Exemplar
	[408024] = true, -- Survival Instincts
	[408124] = true, -- Lifebloom
	[408510] = true, -- Water Shield
	[408514] = true, -- Earth Shield
	[408696] = true, -- Spirit of the Alpha
	[409324] = true, -- Ancestral Guidance
	[409379] = true, -- Kill Command
	[409495] = true, -- Chimera Shot - Scorpid
	[409580] = true, -- Heart of the Lion
	[412019] = true, -- Sacred Shield
	[412020] = true, -- Flash of Light
	[412510] = true, -- Mass Regeneration
	[412532] = true, -- Spellfrost Bolt
	[412789] = true, -- Demonic Howl
	[413259] = true, -- Mind Sear
	[415236] = true, -- Healing Rain
	[415320] = true, -- Flanking Strike
	[415423] = true, -- Aspect of the Viper
	[417141] = true, -- Berserk
	[417157] = true, -- Starsurge
	[424785] = true, -- Saber Slash
	[424919] = true, -- Main Gauche
	[425121] = true, -- Icy Veins
	[425124] = true, -- Arcane Surge
	[425204] = true, -- Void Plague
	[425294] = true, -- Dispersion
	[425336] = true, -- Rage of the Farseer
	[425463] = true, -- Demonic Grace
	[425600] = true, -- Horn of Lordaeron
	[426301] = true, -- Grimoire of Synergy
	[426490] = true, -- Rallying Cry
	[427743] = true, -- Avoidance
	[428878] = true, -- Balefire Bolt
	[429856] = true, -- Summon Sentinel Nightsaber
	[429857] = true, -- Summon Outrider Wolf
	[431655] = true, -- Mind Spike
	[436327] = true, -- Bengal Tiger
	[438040] = true, -- Redirect
	[439748] = true, -- Starfall
	[440488] = true, -- Shockwave
	[440809] = true, -- Frozen Orb
	[446685] = true, -- Blood-crazed Spirit
	[459611] = true, -- Astral Victory
	[461475] = true, -- Valor of Azeroth
	[469145] = true, -- Aspect of the Falcon
	[473900] = true, -- Summon Tamed Silithid Tank
	[1214283] = true, -- Swift Spectral Tiger
	[1215378] = true, -- Blood-Caked Tiger
	[1215380] = true, -- Blood-Caked Raptor
	[1220565] = true, -- War
	[1220566] = true, -- Conquest
	[1220567] = true, -- Death
	[1220568] = true, -- Famine
	[1221416] = true, -- Enchanted Flare
	[1225228] = true, -- Bane of Havoc
	[1229305] = true, -- Climhazzard
	[1229308] = true, -- Scarlet Steed
	[1259416] = true, -- Walk on Air
	[1259688] = true, -- Elemental Blessing
	[1259799] = true, -- Elune's Light
	[1260270] = true, -- Rapid Regeneration
	[1270842] = true, -- Energized
	[1277329] = true, -- Green Skeletal Horse
	[1277330] = true, -- Dark Skeletal Horse
	[1277336] = true, -- Purple Skeletal Horse
	[1277455] = true, -- Confounding Flash
	[1282733] = true, -- Overpower
	[1284536] = true, -- Holy Purpose
	[1286011] = true, -- Swift Empyrean Galestrider
	[1286021] = true, -- Swift Regal Galestrider
	[1286022] = true, -- Swift Stormy Galestrider
	[1286024] = true, -- Empyrean Galestrider
	[1286025] = true, -- Regal Galestrider
	[1286026] = true, -- Stormy Galestrider
	[1294897] = true, -- Striped Dawnsaber
	[1295387] = true, -- Ochre Skeletal Warhorse
	[1295678] = true, -- Umber Galestrider
	[1295683] = true, -- Swift Umber Galestrider
	[1296534] = true, -- Summon Forsaken Charger
	[1298450] = true, -- White Kodo
	[1298496] = true, -- Black Skeletal Horse
	[1299026] = true, -- Shatter Curse
	[1301636] = true, -- Pack Kodo
	[1302661] = true, -- Spectral Bear
	[1303075] = true, -- Lavender Kodo
	[1303215] = true, -- Caravan Kodo
	[1309208] = true, -- Cerulean Prideclaw
	[1309268] = true, -- Black Warden Saber Mount
	[1309270] = true, -- Brown Warden Saber Mount
	[1309271] = true, -- Shadowsong Prowler
	[1309272] = true, -- White Warden Saber Mount
	[1309346] = true, -- Black Devilsaur Mount
	[1309347] = true, -- Blue Devilsaur Mount
	[1309348] = true, -- Green Devilsaur Mount
	[1309349] = true, -- Purple Devilsaur Mount
	[1309350] = true, -- White Devilsaur Mount
	[1309377] = true, -- Black Druid Moose Mount
	[1309379] = true, -- White Druid Moose Mount
	[1309380] = true, -- Green Druid Moose Mount
	[1309381] = true, -- Mossmane Groverunner
	[1309405] = true, -- Veteran Adventurer's Loyal Companion
	[1310612] = true, -- Trickster's Dance
	[1310703] = true, -- Venom
	[1310897] = true, -- Voice of Truth
	[1311015] = true, -- Templar's Bulwark
	[1316697] = true, -- Wrack
	[1317257] = true, -- Strider Kick
	[1321200] = true, -- Verdant Sea Turtle
	[1321221] = true, -- Crimson Rooster
	[1321233] = true, -- Spectral Wolf Pack
	[1328548] = true, -- Oath of Light
	[1329555] = true, -- Reckless Swings
};
