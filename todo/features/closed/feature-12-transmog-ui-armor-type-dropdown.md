# Feature 12 – Transmog UI Armour Type Dropdown

## Overview

Add an armour type filter dropdown to the Transmogrification NPC interface, allowing players to filter available appearances by armour type.

## Current Behaviour

The transmogrification module has been configured to allow players to use appearances from lower armour types.

For example, a Paladin wearing Plate armour can transmogrify their equipment using Mail, Leather, or Cloth appearances.

While this functionality works as intended, it introduces a usability issue within the Transmogrification NPC interface.

When selecting an equipment slot, such as Chest, the interface displays all available appearances across every permitted armour type in a single list.

This makes browsing appearances unnecessarily cumbersome, particularly as the player's appearance collection grows.

## Desired Behaviour

Introduce an **Armour Type** dropdown within the Transmogrification NPC interface.

The dropdown should allow players to filter the displayed appearances by armour type without changing the underlying transmogrification functionality.

### Dropdown Options

- All Armour Types
- Plate
- Mail
- Leather
- Cloth

Only armour types applicable to the selected equipment slot and permitted by the existing transmogrification configuration should be available. The options must not depend on whether the player has collected an appearance of that type. If necessary, the addon protocol may be extended minimally and backwards-compatibly to communicate permitted types.

### Default Behaviour

- The dropdown should default to the highest armour type the character can currently wear, based on the character's armour proficiencies.
- Determine the default from the character's current armour proficiencies, not from hardcoded class or level mappings or the currently equipped item.
- If the character's highest armour type is not an available dropdown option for the selected slot, default to **All Armour Types**.
- Players can select another armour type to browse alternative appearances.
- Selecting **All Armour Types** should display all permitted appearances, matching the existing behaviour.
- If a selected armour type has no eligible collected appearances, display an empty-result message.

## Applicable Equipment Slots

Display the Armour Type dropdown only for these equipment slots:

- Head
- Shoulders
- Chest
- Wrists
- Hands
- Waist
- Legs
- Feet

All other equipment slots should retain their existing behaviour.

## Acceptance Criteria

1. An Armour Type dropdown is available when browsing armour appearances through the Transmogrification NPC.
2. The dropdown includes All Armour Types and the applicable armour types permitted by the existing configuration.
3. For an occupied applicable slot, the default selection matches the character's highest currently wearable armour type based on armour proficiencies, regardless of the equipped item's armour type; if unavailable for the slot, it defaults to All Armour Types.
4. Selecting an armour type filters the displayed appearances to that type only.
5. Selecting All Armour Types restores the existing unfiltered appearance list.
6. Changing the filter does not modify the equipped item or its current transmogrification.
7. Existing appearance collection, eligibility, and transmogrification rules remain unchanged.
8. The filter works consistently across Head, Shoulders, Chest, Wrists, Hands, Waist, Legs, and Feet slots only.
9. The dropdown integrates with the existing interface without unnecessarily altering its layout or functionality.
10. Changing the armour type filter resets pagination to the first page of the filtered results.
11. Slots outside the applicable list retain their existing behaviour.
12. Empty equipment slots retain their existing behaviour; browsing appearances for an empty slot is out of scope.
13. The existing collection progress display is unaffected by the selected filter.
14. The standard gossip interface remains unchanged; the filter applies to the optional addon UI only.

## Implementation Notes

- Extend the existing Transmogrification NPC interface rather than introducing a separate interface.
- Reuse existing item armour classifications to determine which appearances belong to each category.
- Apply filtering to the displayed appearance list only.
- Preserve the original server-provided appearance list and apply the armour type filter locally within the addon.
- Do not derive dropdown options solely from collected appearance results. If required, use a minimal backwards-compatible addon protocol extension to communicate the permitted armour types and current proficiency-based default.
- Preserve existing appearance eligibility checks and transmogrification restrictions.
- Ensure pagination, if applicable, operates against the filtered results and resets to the first page whenever the armour type filter changes.
- Keep the existing collection progress display based on the unfiltered server-provided list.
- Avoid changes to the underlying appearance collection or unlock mechanisms.
- Do not add configuration settings or make database changes.
- Do not change existing transmogrification eligibility rules.
- Leave empty-slot behaviour and the standard gossip interface unchanged.

## Expected Outcome

Players can continue transmogrifying equipment using lower armour types while having a more manageable interface for browsing their collected appearances.

For example, a Paladin wearing Plate armour can quickly browse Plate appearances by default, switch to Mail to explore alternative appearances, or select All Armour Types to browse their entire eligible collection.

## User Acceptance Testing

Filter is working as expected