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

Only armour types applicable to the selected equipment slot and permitted by the existing transmogrification configuration should be available.

### Default Behaviour

- The dropdown should default to the armour type of the currently equipped item.
- For example, selecting a Plate chest piece should initially display Plate appearances.
- Players can select another armour type to browse alternative appearances.
- Selecting **All Armour Types** should display all permitted appearances, matching the existing behaviour.

## Acceptance Criteria

1. An Armour Type dropdown is available when browsing armour appearances through the Transmogrification NPC.
2. The dropdown includes All Armour Types and the applicable armour types permitted by the existing configuration.
3. The default selection matches the armour type of the currently equipped item.
4. Selecting an armour type filters the displayed appearances to that type only.
5. Selecting All Armour Types restores the existing unfiltered appearance list.
6. Changing the filter does not modify the equipped item or its current transmogrification.
7. Existing appearance collection, eligibility, and transmogrification rules remain unchanged.
8. The filter works consistently across all applicable equipment slots.
9. The dropdown integrates with the existing interface without unnecessarily altering its layout or functionality.

## Implementation Notes

- Extend the existing Transmogrification NPC interface rather than introducing a separate interface.
- Reuse existing item armour classifications to determine which appearances belong to each category.
- Apply filtering to the displayed appearance list only.
- Preserve existing appearance eligibility checks and transmogrification restrictions.
- Ensure pagination, if applicable, operates against the filtered results.
- Avoid changes to the underlying appearance collection or unlock mechanisms.

## Expected Outcome

Players can continue transmogrifying equipment using lower armour types while having a more manageable interface for browsing their collected appearances.

For example, a Paladin wearing Plate armour can quickly browse Plate appearances by default, switch to Mail to explore alternative appearances, or select All Armour Types to browse their entire eligible collection.