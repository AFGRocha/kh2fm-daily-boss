LUAGUI_NAME = "Daily Boss Mod"
LUAGUI_AUTH = "Daiki, based on GoA made by SonicShadowSilver2"
LUAGUI_DESC = "Starts game on the Station of Calling to allow player to navigate menu before the boss and gather a few levels from the Bulky Vendors."

local gameVersion
local Now
local Save
local Slot
local maxHp
local maxMp
local maxDrive
local maxArmorSlots
local maxAccessorySlots
local autoLimitDisabled = false
local EXPMultiplier = {{expMultiplier}}

function _OnInit()
	gameVersion = 0
	Now = nil
	Save = nil
	Slot = nil

	print("Station of Calling new-game setup initialized.")
end

local function getVersion()
	if (GAME_ID == 0xF266B00B or GAME_ID == 0xFAF99301) and ENGINE_TYPE == "ENGINE" then
		gameVersion = 1
		Now = 0x032BAE0
		Save = 0x032BB30
		Slot = 0x1C6C750
	elseif GAME_ID == 0x431219CC and ENGINE_TYPE == "BACKEND" then
		if ReadString(0x9A9330, 4) == "KH2J" then
			print('Epic Version')
			gameVersion = 2
			Now = 0x0716DF8
			Save = 0x09A9330
			Slot = 0x2A23018
		elseif ReadString(0x9A98B0, 4) == "KH2J" then
			print('Steam Global Version')
			gameVersion = 3
			Now = 0x0717008
			Save = 0x09A98B0
			Slot = 0x2A23598
		elseif ReadString(0x9A98B0,4) == 'KH2J' then
			gameVersion = 4
			print('Steam JP Version')
			Now = 0x0717008
			Sve = 0x2A0C540
			Save = 0x09A98B0
		else
			gameVersion = -1
			print("Unsupported PC game version")
		end
	else
		gameVersion = -1
		print("Unsupported game or Lua engine")
	end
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