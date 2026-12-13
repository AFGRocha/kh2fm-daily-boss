LUAGUI_NAME = "Daily Boss Mod"
LUAGUI_AUTH = "Daiki"
LUAGUI_DESC = "Based on mods made by SonicShadowSilver2 and TopazTK. Starts game on the Station of Calling to allow player to navigate menu before the boss and gather a few levels from the Bulky Vendors."

local gameVersion
local Now
local Save
local Slot
local BattleType
local BattleEnd
local CutsceneSkip
local maxHp
local maxMp
local maxDrive
local maxArmorSlots
local maxAccessorySlots
local autoLimitDisabled = false
local stationLocation
local isBossActive = false
local isReturnPending = false
local returnedToStation = false
local bossPhaseEnds = 0
local phaseEndsToSkip = {{phaseEndsToSkip}}
local bossName = {{bossName}}
local previousBattleEnd = 0
local EXPMultiplier = {{expMultiplier}}
local bossStartedAt
local informationRequestSent = false
local informationWriteFailureLogged = false
local seedParam = {{seedParam}}

local difficultyNames = {
	[0] = "Beginner",
	[1] = "Standard",
	[2] = "Proud",
	[3] = "Critical"
}

local function set_clipboard(text)
  local p = io.popen("clip.exe", "w")
  p:write(text)
  p:close()
end

local function writeInformationRequest()
	local message = ""
	if seedParam == nil then
		message = "Daily completed! Result copied to clipboard."
	else
		message = "Boss completed! Result copied to clipboard."
	end

	local specialCharacters = {
		[" "] = 0x01,
		["!"] = 0x48,
		["."] = 0x4F
	}	
	local bytes = {}

	for index = 1, #message do
		local character = message:sub(index, index)
		local characterCode = character:byte()
		local encodedCharacter

		if characterCode >= 0x61 and characterCode <= 0x7A then
			encodedCharacter = characterCode + 0x39
		elseif characterCode >= 0x41 and characterCode <= 0x5A then
			encodedCharacter = characterCode - 0x13
		elseif characterCode >= 0x30 and characterCode <= 0x39 then
			encodedCharacter = characterCode + 0x60
		else
			encodedCharacter = specialCharacters[character]
		end

		if encodedCharacter == nil then
			if not informationWriteFailureLogged then
				print("Information Bar message contains an unsupported character.")
				informationWriteFailureLogged = true
			end
			return false
		end

		bytes[#bytes + 1] = encodedCharacter
	end

	bytes[#bytes + 1] = 0
	if ReadByte(0x800000) ~= 0 then
		return false
	end

	for index, byte in ipairs(bytes) do
		local address = 0x800004 + index - 1
		WriteByte(address, byte)
		if ReadByte(address) ~= byte then
			if not informationWriteFailureLogged then
				print("Information Bar text buffer read-back failed.")
				informationWriteFailureLogged = true
			end
			return false
		end
	end

	WriteByte(0x800000, 1)
	if ReadByte(0x800000) ~= 1 then
		if not informationWriteFailureLogged then
			print("Information Bar request flag read-back failed.")
			informationWriteFailureLogged = true
		end
		return false
	end

	informationWriteFailureLogged = false
	print("Information Bar request queued.")
	return true
end

function _OnInit()
	gameVersion = 0
	Now = nil
	Save = nil
	Slot = nil
	BattleType = nil
	BattleEnd = nil
	CutsceneSkip = nil
	stationLocation = nil
	isBossActive = false
	isReturnPending = false
	returnedToStation = false
	bossPhaseEnds = 0
	previousBattleEnd = 0
	bossStartedAt = nil
	informationRequestSent = false
	informationWriteFailureLogged = false

	print("Station of Calling new-game setup initialized.")
end

local function getVersion()
	if (GAME_ID == 0xF266B00B or GAME_ID == 0xFAF99301) and ENGINE_TYPE == "ENGINE" then
		gameVersion = 1
		Now = 0x032BAE0
		Save = 0x032BB30
		Slot = 0x1C6C750
		BattleType = 0x1C61958
		BattleEnd = 0x1D490C0
		CutsceneSkip = 0x035DE08
	elseif GAME_ID == 0x431219CC and ENGINE_TYPE == "BACKEND" then
		if ReadString(0x9A9330, 4) == "KH2J" then
			print('Epic Version')
			gameVersion = 2
			Now = 0x0716DF8
			Save = 0x09A9330
			Slot = 0x2A23018
			BattleType = 0x2A10E84
			BattleEnd = 0x2A0F760
			CutsceneSkip = 0x0B64A1C
		elseif ReadString(0x9A98B0, 4) == "KH2J" then
			print('Steam Global Version')
			gameVersion = 3
			Now = 0x0717008
			Save = 0x09A98B0
			Slot = 0x2A23598
			BattleType = 0x2A11404
			BattleEnd = 0x2A0FCE0
			CutsceneSkip = 0x0B64F9C
		elseif ReadString(0x9A98B0,4) == 'KH2J' then
			gameVersion = 4
			print('Steam JP Version')
			Now = 0x0717008
			Sve = 0x2A0C540
			Save = 0x09A98B0
			BattleType = 0x2A11404
			BattleEnd = 0x2A0FCE0
			CutsceneSkip = 0x0B64F9C
		else
			gameVersion = -1
			print("Unsupported PC game version")
		end
	else
		gameVersion = -1
		print("Unsupported game or Lua engine")
	end
end

local function returnToStation()
	if stationLocation == nil then
		if ReadShort(Now) == 0x2002
			and ReadShort(Now + 4) == 1
			and ReadShort(Now + 8) == 1 then
			stationLocation = {
				world = ReadByte(Now),
				room = ReadByte(Now + 1),
				door = ReadShort(Now + 2),
				map = ReadShort(Now + 4),
				battle = ReadShort(Now + 6),
				event = ReadShort(Now + 8)
			}
		end
		return
	end
	if returnedToStation then return end

	local world, room = ReadByte(Now), ReadByte(Now + 1)
	local battleType, battleEnd = ReadByte(BattleType), ReadByte(BattleEnd)
	local isAtStation = world == stationLocation.world and room == stationLocation.room
	local inStationHub = world == 0x02 and (room == 0x20 or room == 0x21)

	if not isBossActive and not inStationHub and battleType == 2 then
		isBossActive = true
		bossStartedAt = os and os.time and os.time() or nil
	end
	if isBossActive and battleType == 2 and battleEnd == 4 and previousBattleEnd ~= 4 then
		if bossPhaseEnds < phaseEndsToSkip then
			bossPhaseEnds = bossPhaseEnds + 1
		else
			isReturnPending = true
			print("Boss victory detected.")
			local elapsedSeconds = bossStartedAt and os and os.time and math.max(0, os.time() - bossStartedAt)
			local duration = elapsedSeconds and string.format("%02d:%02d:%02d",
				math.floor(elapsedSeconds / 3600),
				math.floor(elapsedSeconds / 60) % 60,
				elapsedSeconds % 60) or "unavailable"
			local difficultyValue = ReadByte(Save + 0x2498)
			local difficulty = difficultyNames[difficultyValue] or ("Unknown (" .. tostring(difficultyValue) .. ")")

			if seedParam then
				set_clipboard("❤️ KH2FM Random Boss \n⚔️ Boss: " .. bossName ..
					"\n⚙️ Difficulty: " .. difficulty ..
					"\n⏱️ Time: " .. duration ..
					"\n\n https://www.daily-kh2fm.com/?seed=" .. seedParam)
			else
				set_clipboard("❤️ KH2FM Daily Boss \n⚔️ Boss: " .. bossName ..
					"\n⚙️ Difficulty: " .. difficulty ..
					"\n⏱️ Time: " .. duration ..
					"\n\n https://www.daily-kh2fm.com/")
			end

			print("Boss victory copied to clipboard.")
		end
	end

	if isReturnPending then
		if isAtStation and (battleType ~= 2 or battleEnd == 0) then
			isReturnPending = false
			returnedToStation = true
		else
			WriteByte(CutsceneSkip, 1)
			WriteByte(Now, stationLocation.world)
			WriteByte(Now + 1, stationLocation.room)
			WriteShort(Now + 2, stationLocation.door)
			WriteShort(Now + 4, stationLocation.map)
			WriteShort(Now + 6, stationLocation.battle)
			WriteShort(Now + 8, stationLocation.event)
			WriteByte(Save + 0x0C, stationLocation.world)
			WriteByte(Save + 0x0D, stationLocation.room)
			WriteShort(Save + 0x0E, stationLocation.door)
		end
	end

	previousBattleEnd = battleEnd
end

function _OnFrame()
	if gameVersion == 0 then
		getVersion()
		return
	elseif gameVersion < 0 then
		return
	end

	if gameVersion == 2 then
		WriteByte(0x2A2321B, EXPMultiplier)
		WriteByte(0x40FF2D, 0x74)
		WriteShort(0x40FEF2, 0x9090)
		WriteShort(0x40FEFF, 0x9090)
		WriteByte(0x4009B1, EXPMultiplier)
	end
	
	if gameVersion == 3 then
		WriteByte(0x2A2379B, EXPMultiplier)
		WriteByte(0x410C4D, 0x74)
		WriteShort(0x410C12, 0x9090)
		WriteShort(0x410C1F, 0x9090)
		WriteByte(0x4016D1, EXPMultiplier)
	end

	if gameVersion == 4 then
		WriteByte(0x2A2379B, EXPMultiplier)
		WriteByte(0x4109CD, 0x74)
		WriteShort(0x410992, 0x9090)
		WriteShort(0x41099F, 0x9090)
		WriteByte(0x401451, EXPMultiplier)
	end

	returnToStation()
	if returnedToStation and not informationRequestSent then
		informationRequestSent = writeInformationRequest()
	end

	if ReadShort(Now) == 0x2002
		and ReadShort(Now + 4) == 1
		and ReadShort(Now + 8) == 1 then
		WriteByte(Slot + 0x1B0, 100)
		WriteByte(Slot + 0x1B1, 5)
		WriteByte(Slot + 0x1B2, 5)
		WriteByte(Save + 0x41A5, ReadByte(Save + 0x41A5) & ~0x06)
		WriteByte(Save + 0x36E8, ReadByte(Save + 0x36E8) | 0x01)
		WriteShort(Save + 0x4270, 0x1FF)
		WriteShort(Save + 0x4274, 0x1FF)
		WriteByte(Save + 0x49F0, ReadByte(Save + 0x49F0) | 0x03)
		-- Level
		WriteInt(Save + 0x3724, {{level}})

		mulanAndTronFix()
		disableAutoLimit()
		-- Abilities
		seededAbilities()
	end
end

function soraMaxHp(hpRewards)
	if maxHp == nil then
		local hpPerReward = 5

		if ReadByte(Save + 0x2498) == 3 then
			hpPerReward = 2 -- Critical
		end

		maxHp = ReadByte(Save + 0x24F5) + hpPerReward * hpRewards
		WriteByte(Save + 0x24F5, maxHp)
		WriteByte(Save + 0x24F4, maxHp)
	end
end

function soraMaxMp(mpRewards)
	if maxMp == nil then
		local mpPerReward = 10

		if ReadByte(Save + 0x2498) == 3 then
			hpPerReward = 5 -- Critical
		end
		maxMp = ReadByte(Save + 0x24F7) + mpPerReward * mpRewards
		WriteByte(Save + 0x24F7, maxMp)
		WriteByte(Save + 0x24F6, maxMp)
	end
end

function soraMaxDrive(driveRewards)
	if maxDrive == nil then
		maxDrive = ReadByte(Save + 0x352A) + driveRewards
		WriteByte(Save + 0x352A, maxDrive)
		WriteByte(Save + 0x3529, maxDrive)
	end	
end

function soraMaxArmorSlots(armorSlotRewards)
	if maxArmorSlots == nil then
		maxArmorSlots = ReadByte(Save + 0x2500) + armorSlotRewards
		WriteByte(Save + 0x2500, maxArmorSlots)
	end
end

function soraMaxAccesorySlots(accessorySlotRewards)
	if maxAccessorySlots == nil then
		maxAccessorySlots = ReadByte(Save + 0x2501) + accessorySlotRewards
		WriteByte(Save + 0x2501, maxAccessorySlots)
	end
end

function soraMaxItemSlots(itemSlotRewards)
	if maxItemSlots == nil then
		maxItemSlots = ReadByte(Save + 0x2502) + itemSlotRewards
		WriteByte(Save + 0x2502, maxItemSlots)
	end
end


function mulanAndTronFix()
	-- Equip these abilities directly because boss warps skip their story unlock flags.
	WriteShort(Save + 0x2AA8, 0x80CF)
	WriteShort(Save + 0x2AAA, 0x81B2)
	WriteShort(Save + 0x2AAC, 0x81B3)
	WriteShort(Save + 0x3120, 0x80D3)
	WriteShort(Save + 0x3122, 0x81BC)
	WriteShort(Save + 0x3124, 0x80D7)
end

function disableAutoLimit()
	if autoLimitDisabled then
		return
	end

	for characterIndex = 4, 11 do
		local abilities = 0x24F0 + characterIndex * 0x114 + 0x54
		for slot = 0, 0x4F do
			local address = Save + abilities + slot * 2
			if (ReadShort(address) & 0x7FFF) == 0x01A1 then
				WriteShort(address, 0)
			end
		end
	end

	autoLimitDisabled = true
end


function seededAbilities()