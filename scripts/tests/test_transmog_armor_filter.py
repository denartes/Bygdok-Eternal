from pathlib import Path
import unittest


ROOT = Path(__file__).resolve().parents[2]
ADDON = ROOT / "modules" / "mod-transmog-plus" / "addon" / "Transmog"


class TransmogArmorFilterTest(unittest.TestCase):
    def test_load_order_and_metadata_handler(self):
        try:
            from lupa.lua51 import LuaRuntime
        except ImportError:
            self.skipTest("install lupa to execute Lua 5.1 addon tests")

        lua = LuaRuntime()
        lua.execute("""
function CreateFrame()
    return {
        RegisterEvent = function() end,
        SetScript = function(self, name, callback) self[name] = callback end
    }
end
function twfdebug() end
function UnitRace() return "Human", "Human" end
function UnitClass() return "Paladin", "PALADIN" end
""")
        entries = [
            line.strip() for line in (ADDON / "transmog.toc").read_text().splitlines()
            if line.strip() and not line.startswith("##")
        ]
        filter_entry = r"features\armor_type_filter.lua"
        handler_entry = r"core\event_handlers.lua"
        self.assertLess(entries.index(filter_entry), entries.index(handler_entry))
        for entry in entries:
            self.assertTrue(ADDON.joinpath(*entry.split("\\")).is_file(), entry)
        for entry in (
            r"core\bootstrap.lua", r"core\state.lua", r"core\constants.lua",
            r"core\helpers.lua",
            filter_entry, handler_entry
        ):
            lua.execute(ADDON.joinpath(*entry.split("\\")).read_text())
        lua.execute("""
event = "CHAT_MSG_ADDON"
arg1 = "transmog"
arg2 = "ArmorTypeOptions:9:3:14"
Transmog.OnEvent()
assert(type(Transmog.ReceiveArmorTypeOptions) == "function")
assert(Transmog.armorTypeOptions[10].highest == 3)
assert(Transmog.armorTypeOptions[10].mask == 14)

function control()
    return {
        Show = function(self) self.visible = true end,
        Hide = function(self) self.visible = false end
    }
end
TransmogFrameArmorType = control()
TransmogFrameArmorTypeLabel = control()
function UIDropDownMenu_SetText(frame, text) frame.text = text end
entries = {}
function UIDropDownMenu_AddButton(info) table.insert(entries, info) end
Transmog.currentTransmogSlot = 10
Transmog:SetArmorTypeSlot(10)
assert(Transmog.currentArmorType == 3)
ArmorTypeFilter_Initialize()
assert(#entries == 4)
assert(entries[1].text == "All Armour Types")
assert(entries[2].text == "Mail")
assert(entries[3].text == "Leather")
assert(entries[4].text == "Cloth")
Transmog.currentPage = 4
Transmog:SetArmorTypeFilter(1)
assert(Transmog.currentPage == 1)
assert(Transmog.currentArmorType == 1)
Transmog.armorTypeOptions[10].highest = 4
Transmog:SetArmorTypeSlot(10)
assert(Transmog.currentArmorType == 0)
Transmog:SetArmorTypeSlot(15)
assert(not TransmogFrameArmorType.visible)
""")


if __name__ == "__main__":
    unittest.main()
