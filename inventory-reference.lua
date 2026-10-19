-- KH2 Final Mix inventory reference. Data only: importing this file writes nothing.
-- IDs and offsets are DIFFERENT. Every saveOffset is relative to your version-specific Save.
-- Source: OpenKH inventory dictionary, vanilla ItemList.yml, OpenKH SaveCharacter.cs.
-- https://github.com/OpenKH/OpenKh/blob/master/docs/kh2/dictionary/inventory.md
-- https://github.com/1234567890num/Vanilla-Mod-Manager-Template/blob/main/ItemList.yml
-- https://github.com/OpenKH/OpenKh/blob/master/OpenKh.Kh2/SaveData/SaveCharacter.cs
-- Cross-check: https://github.com/aliosgaming/KH2-Lua-Library/blob/main/io_packages/KH2Emulator.lua
-- Names/slots are VANILLA, not GoA renamed/reassigned items. Includes dummy/debug entries.
-- Do not grant every entry. Ownership writes bypass normal reward/progression/UI handling.
-- Quantity value: total owned count, not an ID. Respect game limits; byte capacity is not a safe cap.
-- Magic value: 0 unavailable, 1 base, 2 -ra, 3 -ga.
-- Bitflags: WriteByte(Save + entry.saveOffset, ReadByte(Save + entry.saveOffset) | entry.bitMask).
-- Clearing a bit: preserve neighbors using ReadByte(...) & ~entry.bitMask.
-- Abilities: WriteShort(freeCharacterAbilitySlot, entry.id); OR 0x8000 to equip.
-- Never overwrite occupied ability slots or duplicate an existing ability.
-- Equipment ownership uses WriteByte; equipping its ID in a character slot uses WriteShort.
-- Synthesis entries describe held inventory, NOT deposited moogle quantities or unlock flags.
-- Unlocking a Form/summon/map flag is not a guarantee all related gameplay state is initialized.
-- This reference is source-checked, not tested entry-by-entry in game.
-- characters lists normal vanilla users, not arbitrary memory-write compatibility.
-- Shared armor/accessory lists cover the main trio; eligible guests may also equip them.
-- Ability users are collected from vanilla starting, level, bonus, form and equipment tables.
-- An empty characters list means ownership is unverified; characterStatus explains it.

local inventory = {
    quantities = {
        { name = "Mage's Staff", id = 0x004B, category = "Staff", characters = { "Donald" }, saveOffset = 0x35C3, writeFunction = "WriteByte" },
        { name = "Hammer Staff", id = 0x0094, category = "Staff", characters = { "Donald" }, saveOffset = 0x35EF, writeFunction = "WriteByte" },
        { name = "Victory Bell", id = 0x0095, category = "Staff", characters = { "Donald" }, saveOffset = 0x35F0, writeFunction = "WriteByte" },
        { name = "Comet Staff", id = 0x0097, category = "Staff", characters = { "Donald" }, saveOffset = 0x35F2, writeFunction = "WriteByte" },
        { name = "Lord's Broom", id = 0x0098, category = "Staff", characters = { "Donald" }, saveOffset = 0x35F3, writeFunction = "WriteByte" },
        { name = "Wisdom Wand", id = 0x0099, category = "Staff", characters = { "Donald" }, saveOffset = 0x35F4, writeFunction = "WriteByte" },
        { name = "Meteor Staff", id = 0x0096, category = "Staff", characters = { "Donald" }, saveOffset = 0x35F1, writeFunction = "WriteByte" },
        { name = "Rising Dragon", id = 0x009A, category = "Staff", characters = { "Donald" }, saveOffset = 0x35F5, writeFunction = "WriteByte" },
        { name = "Shaman's Relic", id = 0x009C, category = "Staff", characters = { "Donald" }, saveOffset = 0x35F7, writeFunction = "WriteByte" },
        { name = "Shaman's Relic+", id = 0x0258, category = "Staff", characters = { "Donald" }, saveOffset = 0x36B6, writeFunction = "WriteByte" },
        { name = "Nobody Lance", id = 0x009B, category = "Staff", characters = { "Donald" }, saveOffset = 0x35F6, writeFunction = "WriteByte" },
        { name = "Centurion", id = 0x0221, category = "Staff", characters = { "Donald" }, saveOffset = 0x369A, writeFunction = "WriteByte" },
        { name = "Centurion+", id = 0x0222, category = "Staff", characters = { "Donald" }, saveOffset = 0x369B, writeFunction = "WriteByte" },
        { name = "Save the Queen", id = 0x01E2, category = "Staff", characters = { "Donald" }, saveOffset = 0x367D, writeFunction = "WriteByte" },
        { name = "Save the Queen+", id = 0x01F7, category = "Staff", characters = { "Donald" }, saveOffset = 0x3692, writeFunction = "WriteByte" },
        { name = "Plain Mushroom", id = 0x0223, category = "Staff", characters = { "Donald" }, saveOffset = 0x369C, writeFunction = "WriteByte" },
        { name = "Plain Mushroom+", id = 0x0224, category = "Staff", characters = { "Donald" }, saveOffset = 0x369D, writeFunction = "WriteByte" },
        { name = "Precious Mushroom", id = 0x0225, category = "Staff", characters = { "Donald" }, saveOffset = 0x369E, writeFunction = "WriteByte" },
        { name = "Precious Mushroom+", id = 0x0226, category = "Staff", characters = { "Donald" }, saveOffset = 0x369F, writeFunction = "WriteByte" },
        { name = "Premium Mushroom", id = 0x0227, category = "Staff", characters = { "Donald" }, saveOffset = 0x36A0, writeFunction = "WriteByte" },
        { name = "Staff of Detection (Detects Movement?)", id = 0x00A1, category = "Staff", characters = { "Donald" }, saveOffset = 0x35FA, writeFunction = "WriteByte" },
        { name = "Knight's Shield", id = 0x0031, category = "Shield", characters = { "Goofy" }, saveOffset = 0x35A9, writeFunction = "WriteByte" },
        { name = "Adamant Shield", id = 0x008B, category = "Shield", characters = { "Goofy" }, saveOffset = 0x35E6, writeFunction = "WriteByte" },
        { name = "Chain Shield", id = 0x008C, category = "Shield", characters = { "Goofy" }, saveOffset = 0x35E7, writeFunction = "WriteByte" },
        { name = "Falling Star", id = 0x008E, category = "Shield", characters = { "Goofy" }, saveOffset = 0x35E9, writeFunction = "WriteByte" },
        { name = "Dream Cloud", id = 0x008F, category = "Shield", characters = { "Goofy" }, saveOffset = 0x35EA, writeFunction = "WriteByte" },
        { name = "Knight Defender", id = 0x0090, category = "Shield", characters = { "Goofy" }, saveOffset = 0x35EB, writeFunction = "WriteByte" },
        { name = "Ogre Shield", id = 0x008D, category = "Shield", characters = { "Goofy" }, saveOffset = 0x35E8, writeFunction = "WriteByte" },
        { name = "Genji Shield", id = 0x0091, category = "Shield", characters = { "Goofy" }, saveOffset = 0x35EC, writeFunction = "WriteByte" },
        { name = "Akashic Record", id = 0x0092, category = "Shield", characters = { "Goofy" }, saveOffset = 0x35ED, writeFunction = "WriteByte" },
        { name = "Akashic Record+", id = 0x0259, category = "Shield", characters = { "Goofy" }, saveOffset = 0x36B7, writeFunction = "WriteByte" },
        { name = "Nobody Guard", id = 0x0093, category = "Shield", characters = { "Goofy" }, saveOffset = 0x35EE, writeFunction = "WriteByte" },
        { name = "Frozen Pride", id = 0x0228, category = "Shield", characters = { "Goofy" }, saveOffset = 0x36A1, writeFunction = "WriteByte" },
        { name = "Frozen Pride+", id = 0x0229, category = "Shield", characters = { "Goofy" }, saveOffset = 0x36A2, writeFunction = "WriteByte" },
        { name = "Save The King", id = 0x01E3, category = "Shield", characters = { "Goofy" }, saveOffset = 0x367E, writeFunction = "WriteByte" },
        { name = "Save the King+", id = 0x01F8, category = "Shield", characters = { "Goofy" }, saveOffset = 0x3693, writeFunction = "WriteByte" },
        { name = "Joyous Mushroom", id = 0x022A, category = "Shield", characters = { "Goofy" }, saveOffset = 0x36A3, writeFunction = "WriteByte" },
        { name = "Joyous Mushroom+", id = 0x022B, category = "Shield", characters = { "Goofy" }, saveOffset = 0x36A4, writeFunction = "WriteByte" },
        { name = "Majestic Mushroom", id = 0x022C, category = "Shield", characters = { "Goofy" }, saveOffset = 0x36A5, writeFunction = "WriteByte" },
        { name = "Majestic Mushroom+", id = 0x022D, category = "Shield", characters = { "Goofy" }, saveOffset = 0x36A6, writeFunction = "WriteByte" },
        { name = "Ultimate Mushroom", id = 0x022E, category = "Shield", characters = { "Goofy" }, saveOffset = 0x36A7, writeFunction = "WriteByte" },
        { name = "Detection Shield", id = 0x0032, category = "Shield", characters = { "Goofy" }, saveOffset = 0x35AA, writeFunction = "WriteByte" }
    },
    flags = {
        { name = "Baseball Charm (Summon Chicken Little)", id = 0x017F, category = "Summon", saveOffset = 0x36C0, bitMask = 0x0008, writeFunction = "WriteByte" },
        { name = "Lamp Charm (Summon Genie)", id = 0x009F, category = "Summon", saveOffset = 0x36C4, bitMask = 0x0010, writeFunction = "WriteByte" },
        { name = "Ukulele Charm (Summon Stitch)", id = 0x0019, category = "Summon", saveOffset = 0x36C0, bitMask = 0x0001, writeFunction = "WriteByte" },
        { name = "Feather Charm (Summon Peter Pan)", id = 0x00A0, category = "Summon", saveOffset = 0x36C4, bitMask = 0x0020, writeFunction = "WriteByte" },
        { name = "Valor Form", id = 0x001A, category = "Form", saveOffset = 0x36C0, bitMask = 0x0002, writeFunction = "WriteByte" },
        { name = "Wisdom Form", id = 0x001B, category = "Form", saveOffset = 0x36C0, bitMask = 0x0004, writeFunction = "WriteByte" },
        { name = "Limit Form", id = 0x0233, category = "Form", saveOffset = 0x36CA, bitMask = 0x0008, writeFunction = "WriteByte" },
        { name = "Master Form", id = 0x001F, category = "Form", saveOffset = 0x36C0, bitMask = 0x0040, writeFunction = "WriteByte" },
        { name = "Final Form", id = 0x001D, category = "Form", saveOffset = 0x36C0, bitMask = 0x0010, writeFunction = "WriteByte" },
    }
}

return inventory
