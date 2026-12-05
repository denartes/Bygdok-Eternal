local Transmog = _G.Transmog

local ARMOR_TYPES = {
    { subclass = 4, name = "Plate" },
    { subclass = 3, name = "Mail" },
    { subclass = 2, name = "Leather" },
    { subclass = 1, name = "Cloth" }
}

local FILTER_SLOTS = {
    [1] = true,
    [3] = true,
    [5] = true,
    [6] = true,
    [7] = true,
    [8] = true,
    [9] = true,
    [10] = true
}

local function hasArmorType(mask, armorType)
    return math.floor(mask / (2 ^ armorType)) % 2 == 1
end

local function armorTypeName(armorType)
    for _, entry in ipairs(ARMOR_TYPES) do
        if entry.subclass == armorType then
            return entry.name
        end
    end
    return "All Armour Types"
end

function ArmorTypeFilter_Initialize()
    local options = Transmog.armorTypeOptions[Transmog.currentTransmogSlot]
    local info = {
        text = "All Armour Types",
        value = 0,
        arg1 = 0,
        checked = Transmog.currentArmorType == 0,
        func = ArmorTypeFilter_Select
    }
    UIDropDownMenu_AddButton(info)

    if not options then
        return
    end

    for _, entry in ipairs(ARMOR_TYPES) do
        if hasArmorType(options.mask, entry.subclass) then
            info = {
                text = entry.name,
                value = entry.subclass,
                arg1 = entry.subclass,
                checked = Transmog.currentArmorType == entry.subclass,
                func = ArmorTypeFilter_Select
            }
            UIDropDownMenu_AddButton(info)
        end
    end
end

function ArmorTypeFilter_Select(_, armorType)
    armorType = tonumber(armorType)
    if armorType then
        Transmog:SetArmorTypeFilter(armorType)
    end
end

function Transmog:SetArmorTypeSlot(slot)
    if not FILTER_SLOTS[slot] then
        TransmogFrameArmorType:Hide()
        TransmogFrameArmorTypeLabel:Hide()
        self.currentArmorType = 0
        return
    end

    TransmogFrameArmorType:Show()
    TransmogFrameArmorTypeLabel:Show()

    local options = self.armorTypeOptions[slot]
    local defaultType = 0
    if options and hasArmorType(options.mask, options.highest) then
        defaultType = options.highest
    end

    self.currentArmorType = defaultType
    UIDropDownMenu_SetText(TransmogFrameArmorType, armorTypeName(defaultType))
end

function Transmog:SetArmorTypeFilter(armorType)
    if armorType ~= 0 then
        local options = self.armorTypeOptions[self.currentTransmogSlot]
        if not options or not hasArmorType(options.mask, armorType) then
            return
        end
    end

    self.currentArmorType = armorType
    UIDropDownMenu_SetText(TransmogFrameArmorType, armorTypeName(armorType))
    self.currentPage = 1

    if self.currentTransmogSlot and self.currentTransmogItemClass then
        self:renderAvailableTransmogs(self.currentTransmogSlot, self.currentTransmogItemClass)
    end
end

function Transmog:ReceiveArmorTypeOptions(slot, highest, mask)
    self.armorTypeOptions[slot] = {
        highest = highest,
        mask = mask
    }

    if self.currentTransmogSlot == slot then
        self:SetArmorTypeSlot(slot)
        if self.currentTransmogItemClass then
            self:renderAvailableTransmogs(slot, self.currentTransmogItemClass)
        end
    end
end
