
# Feature 09 – Bygdok Raids

## Overview

Create a standalone module (`mod-bygdok-raids`) that allows players to manage persistent guild raid rosters, assemble raids and resume existing raid progression.

The module is an orchestration layer over existing functionality, not a replacement for PlayerBots or the core raid systems.

The player is the only human player; guild bots only raid when the player does.

## Requirements

### Raid Rosters

- Allow the player to create, edit and delete saved raid rosters at any time outside an active raid.
- Support multiple saved rosters.
- Support 10, 20, 25 and 40-player rosters.
- Allow the player to select guild bots for each roster.
- Allow the player to assign each member a role (Tank, Healer or DPS) and raid subgroup.
- Include the player's own role and subgroup in the roster.
- Persist rosters across server restarts.
- Keep rosters independent of specific raid instances.

### Raid Formation

- Use existing instance data and Individual Progression restrictions to determine available raids and sizes wherever possible.
- Validate roster members against raid requirements and availability.
- Prevent formation if roster members are unavailable or ineligible, providing a clear reason.
- When starting or resuming a raid:
  - Create the raid group with the player as raid leader.
  - Invite all members of the selected roster.
  - Apply their assigned roles using existing PlayerBots strategies.
  - Move members into their assigned raid subgroups.
- Do not impose additional class, specialisation or gear requirements.


### Raid Progression

The guiding principle is that the player must always be able to complete a raid in their own time with their guild.

- Persist raid instance progression across sessions and server restarts.
- Preserve defeated bosses and existing encounter progression.
- Allow the player to end an unfinished raid and resume the same saved instance at any time.
- Ending a raid session must not reset the instance or its progression.
- Weekly raid resets must not affect unfinished Bygdok raids, regardless of whether a session is active.
- Unfinished raids must never expire automatically.
- Once the last boss is defeated, the raid becomes eligible for the normal raid reset process.
- Allow the player to explicitly reset a raid, with confirmation that existing progression will be lost.
- Reuse existing AzerothCore instance save functionality wherever possible, overriding automatic reset and lockout expiry behaviour where necessary.

### User Interface

Add a Raids interface to the existing Bygdok client addon.

The player can:

- Create and manage raid rosters.
- Assign member roles and subgroups.
- View roster composition.
- Select a raid and compatible roster.
- View saved raid progression, including defeated and remaining bosses.
- Start a new raid or resume an existing raid.

During an active session, the player can:

- View raid members, roles and subgroups.
- Summon raid members where permitted.
- Initiate a ready check.
- Instruct raid members to follow or hold position.
- Replace individual raid members.
- End the session.

Provide clear success and failure messages for player actions.

### Session Management

- Maintain the raid group throughout the session.
- The player is the raid leader.
- Keep active sessions in memory only.
- End the session when the player logs out or disconnects.
- Player death does not affect the session.
- Use existing PlayerBots group management to prevent recruited bots from participating in unrelated activities wherever possible.
- Disband the raid group when the session ends.
- Release recruited bots and restore their normal behaviour.
- Ending a session must not modify the saved roster or raid progression.
- Replacing members during a session must not modify the saved roster.

### Raid Behaviour

- Reuse existing PlayerBots combat and raid AI.
- Existing PlayerBots encounter strategy deficiencies are outside this feature's scope.
- Preserve existing encounter mechanics and difficulty.
- Respect existing raid requirements and progression restrictions.
- Use existing loot mechanics and settings.

## Configuration

| Setting | Default |
|---|---|
| Enable module | Yes |

## Implementation Notes

- Implement as a standalone AzerothCore module.
- Integrate with the existing Bygdok client addon.
- Reuse existing PlayerBots and AzerothCore functionality wherever possible.
- Keep roster management, session management and instance progression separate.
- Use existing group membership as the primary bot reservation mechanism. Only introduce additional reservation logic if necessary.
- Verify that saved instances can be resumed with roster members without conflicting with existing instance lockouts.
- Verify how assigned roster roles translate into PlayerBots strategies.
- Ensure weekly reset processing does not invalidate saved Bygdok raid instances or their associated member lockouts.
- Scope changes to Bygdok-managed raids wherever possible.
