
# Feature 09 – Bygdok Raids

## Overview

Create a standalone module (`mod-bygdok-raids`) that allows players to organise and run raids with guild bots without manually assembling and managing a raid group.

## Requirements

### Raid Formation

- Recruit eligible guild bots to form a raid group.
- Support 10, 20, 25 and 40-player raids, where applicable.
- Restrict available raids based on Individual Progression.
- Automatically determine an appropriate composition of tanks, healers and DPS.
- Include the player's role in the raid composition.

### User Interface

Add a Raids interface to the existing Bygdok UI.

Before starting a session, the player can:

- Select a raid.
- Select a supported raid size.
- Review the proposed raid composition.
- Form the raid.

During an active session, the player can:

- View raid members and their roles.
- Summon raid members where permitted.
- Initiate a ready check.
- Instruct raid members to follow or hold position.
- Replace individual raid members.
- End the session.

### Session Management

- Maintain the raid group throughout the session.
- Prevent recruited bots from participating in unrelated activities.
- Disband the raid group when the session ends.
- Release recruited bots and restore their normal behaviour.

### Raid Behaviour

- Reuse existing PlayerBots combat and raid AI.
- Preserve existing encounter mechanics and difficulty.
- Respect existing raid requirements and progression restrictions.

## Configuration

| Setting | Default |
|---|---|
| Enable module | Yes |

## Implementation Notes

- Implement as a standalone AzerothCore module.
- Integrate with the existing Bygdok UI.
- Reuse existing PlayerBots functionality wherever possible.
- Keep session management separate from combat AI.
