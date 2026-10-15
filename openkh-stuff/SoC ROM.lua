LUAGUI_NAME = "Daily Boss Base Mod"
LUAGUI_AUTH = "Daiki, based on GoA made by SonicShadowSilver2"
LUAGUI_DESC = "Starts game on the Station of Calling, skipping the dream-weapon choice to allow player to navigate menu before the boss and gather a few levels from the Bulky Vendors."

local gameVersion
local Now
local Save
local Slot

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
			gameVersion = 2
			Now = 0x0716DF8
			Save = 0x09A9330
			Slot = 0x2A23018
		elseif ReadString(0x9A98B0, 4) == "KH2J" then
			gameVersion = 3
			Now = 0x0717008
			Save = 0x09A98B0
			Slot = 0x2A23598
		else
			gameVersion = -1
			print("Station of Calling: unsupported PC game version; starting stats will not be applied.")
		end
	else
		gameVersion = -1
		print("Station of Calling: unsupported game or Lua engine; starting stats will not be applied.")
	end
end

function _OnFrame()
	if gameVersion == 0 then
		getVersion()
		return
	elseif gameVersion < 0 then
		return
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
		-- Abilities
		seededAbilities()
	end
end


function seededAbilities()
WriteShort(Save + 0x2544, 0x808A)
WriteShort(Save + 0x2546, 0x822F)
WriteShort(Save + 0x2548, 0x810A)
WriteShort(Save + 0x2550, 0x8108)
WriteByte(Save + 0x35D0, 3)
end