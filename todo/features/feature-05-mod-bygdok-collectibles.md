# Feature 05 – Bygdok Collectibles

## Overview

Implement a standalone module, `mod-bygdok-collectibles`, that guarantees the drop of mounts and non-combat companion pets until their associated collection spells have been learned.

The purpose of this module is to eliminate repetitive farming without removing gameplay difficulty or progression requirements.

Players must still legitimately reach and defeat the boss, kill the creature or complete the content associated with obtaining the collectable.

The module guarantees the availability of a collectable through its legitimate loot sources, not its successful receipt by the player.

## Scope

The initial implementation is limited to:

- Mounts.
- Non-combat companion pets.
- Guaranteed drops for unlearned mounts and companion pets.
- Account-wide mount collections.
- Account-wide companion pet collections.

The following are outside the scope of this feature:

- Collectable toys.
- Legendary equipment.
- Rare and epic equipment.
- Profession recipes.
- Hunter and Warlock combat pets.
- Temporary summons, guardians and vehicles.
- Transmog appearances.

## Design Principles

**Eliminate repetitive farming, not gameplay difficulty.**

The module should reward legitimate completion of content rather than requiring players to repeat the same encounter potentially hundreds of times.

For example, a player must still reach and defeat Baron Rivendare to obtain his mount. However, the mount is guaranteed to drop on every eligible kill until the associated mount spell has been learned.

Once learned, the mount returns to its original drop probability.

Collection status is determined exclusively by whether the associated collection spell has been learned.

Previous drops, item receipt, inventory ownership and historical item acquisition must not determine collection status.

## Configuration

The module must support independently configurable guaranteed drops and account-wide collection sharing.

| Configuration | Default |
|---|---|
| Guaranteed mount drops | Enabled |
| Guaranteed companion pet drops | Enabled |
| Account-wide mounts | Enabled |
| Account-wide companion pets | Enabled |

The proposed configuration settings are:

```ini
BygdokCollectibles.Enable = 1
BygdokCollectibles.GuaranteedMountDrops = 1
BygdokCollectibles.GuaranteedPetDrops = 1
BygdokCollectibles.AccountWideMounts = 1
BygdokCollectibles.AccountWidePets = 1
```

All settings must be exposed through Android's existing module Configure interface.

Guaranteed drops and account-wide sharing must operate independently. Disabling one capability must not require disabling another.

Disabling account-wide sharing must not remove previously learned spells or delete persistent account collection records.

## Collection Status

A mount or companion pet is considered collected only when its associated permanent collection spell has been learned.

The module must resolve the actual collection spell taught by an item, including indirect teaching and triggered spell relationships.

The item entry itself must not be used as the authoritative identifier of collection status.

| Scenario | Collection Status |
|---|---|
| Mount or companion pet spell has been learned | Collected |
| Item has previously dropped | Not collected |
| Item is currently in the player's inventory | Not collected |
| Item is currently in the player's bank | Not collected |
| Item has been received through group loot | Not collected |
| Unlearned item has been sold | Not collected |
| Unlearned item has been destroyed | Not collected |
| Unlearned item has been traded | Not collected |
| Another character on the account has learned the spell and account-wide sharing is enabled | Collected account-wide |

In scenarios where the associated spell has already been learned, the learned collection status takes precedence.

The module must not maintain item-drop history or item-acquisition history for the purpose of determining guaranteed-drop eligibility.

Multiple items teaching the same collection spell must be treated as the same collectable.

## Guaranteed Drop Behaviour

Any mount or companion pet that has a percentage-based chance to drop from a legitimate loot source must have an effective 100% drop chance while an eligible human player has not learned its associated collection spell.

This applies to all legitimate loot sources, including:

- Dungeon bosses.
- Raid bosses.
- World bosses.
- Rare creatures.
- Ordinary creatures.
- Encounter reward chests.
- Lootable game objects.
- Lootable containers.
- Reference loot tables.
- Other supported loot sources containing eligible mounts or companion pets.

The module must not introduce new loot sources or make collectables available through content that would not normally award them.

### Drop Processing

When loot is generated from a legitimate source:

1. Match the actual loot source, difficulty, loot mode and source-path restrictions against the reviewed collectable catalogue.
2. Check whether the module, applicable category and individual catalogue entry are enabled.
3. Identify eligible human players using existing loot and encounter eligibility rules.
4. Resolve the collection spell associated with the collectable.
5. Determine whether the collection spell has been learned, using character-specific or account-wide collection status as configured.
6. Allow the normal loot generation process to execute.
7. If the collectable has not dropped naturally and at least one eligible human has not learned its collection spell, supplement the generated loot with one guaranteed copy.
8. If the collectable has already dropped naturally, do not generate an additional copy.
9. If no eligible human requires the collectable, preserve the original loot behaviour.

The module must not modify shared loot templates or permanently alter the original drop probabilities.

### Expected Behaviour

| Scenario | Behaviour |
|---|---|
| Eligible human has not learned the mount | Guaranteed drop |
| Eligible human has not learned the companion pet | Guaranteed drop |
| Eligible human possesses an unlearned copy | Guaranteed drop |
| Eligible human previously received but destroyed an unlearned copy | Guaranteed drop |
| Collectable previously dropped but was not looted | Guaranteed drop |
| PlayerBot previously received the collectable | Guaranteed drop on subsequent eligible encounters while the human has not learned it |
| Collectable drops naturally during the current encounter | No additional copy |
| All eligible humans have learned the collectable | Original drop chance |
| Only a PlayerBot has not learned the collectable | Original drop chance |
| Human is not eligible for the loot | Original drop chance |
| Applicable guaranteed-drop setting is disabled | Original drop chance |
| Multiple eligible humans have not learned the collectable | Maximum one supplemental copy per loot-generation event |

### Duplicate Prevention

The module must prevent duplicate supplemental loot generation.

Opening or reopening a loot window, processing AOE loot or removing an existing loot item must not trigger another guaranteed copy within the same loot-generation event.

A subsequent legitimate loot-generation event must guarantee the collectable again if its associated collection spell remains unlearned.

The one-copy restriction applies only to module-generated supplemental drops. Naturally occurring loot quantities must remain unchanged.

### Loot Distribution

Naturally occurring drops must retain their existing loot distribution behaviour.

The module must not:

- Override the player's chosen loot method.
- Force a naturally occurring collectable into the player's inventory.
- Override natural need or greed rolls.
- Generate an additional copy because a PlayerBot receives a natural drop.
- Generate a replacement copy because the player passes on a drop.

Module-generated supplemental collectables must be restricted to eligible human players who have not learned the associated collection spell.

The module guarantees that the collectable drops, not that the player receives or learns it.

## Account-wide Mounts and Companion Pets

Mounts and non-combat companion pets must be shared across eligible human characters on the same account when the applicable account-wide collection setting is enabled.

Account-wide collections are independent of the guaranteed-drop catalogue.

All legitimately learned permanent mount and companion pet spells must contribute to the account collection, regardless of their acquisition method.

This includes collections obtained through:

- Loot drops.
- Vendors.
- Quests.
- Achievements.
- Professions.
- Reputation rewards.
- Other legitimate permanent spell-learning mechanisms.

Hunter and Warlock combat pets, temporary summons, guardians and vehicles must not contribute to the account collection.

### Persistent Account Collection

Maintain persistent account collection records in the characters database.

Records must be uniquely identified by:

- Account ID.
- Collection spell ID.

Additional metadata may be retained where necessary to support collection classification, progression requirements and human/bot provenance.

Only genuinely learned permanent collection spells may create account collection records.

Receiving, purchasing, looting or possessing an item that teaches a collection spell must not create an account collection record until the spell is learned.

Account collection records must persist across:

- Character logout.
- Server restart.
- Character deletion.
- Changes to account-wide collection configuration.

Deleting a character must not remove legitimately learned account-wide collections.

### Collection Synchronisation

When an eligible human character learns a permanent mount or companion pet spell, the associated account collection must be updated.

Other eligible characters on the same account must receive the collection spell when they next log in or become eligible to learn it.

Newly created characters must receive eligible account collections.

Online eligible characters should synchronise account collection changes and re-evaluate learning requirements within ten seconds.

Synchronisation must not:

- Grant riding skills.
- Grant profession skills.
- Grant reputation.
- Complete quests.
- Complete achievements.
- Advance Individual Progression stages.
- Unlock restricted encounters.
- Bypass existing spell-learning requirements.

### Collection Eligibility

Account-wide sharing must respect applicable:

- Character level requirements.
- Riding requirements.
- Class restrictions.
- Race restrictions.
- Faction restrictions.
- Profession requirements.
- Reputation requirements.
- Prerequisite spells.
- Individual Progression requirements.
- Existing module learning restrictions.

A character that does not currently satisfy the requirements for a collection spell must receive it when those requirements are subsequently satisfied.

### Account-aware Guaranteed Drops

When account-wide sharing is enabled for a category, the module must consult the account's learned collection records when determining guaranteed-drop eligibility.

A mount or companion pet learned by another eligible human character on the same account must not receive a guaranteed drop simply because the current character has not yet synchronised or does not currently meet its learning requirements.

When account-wide sharing is disabled, guaranteed-drop eligibility must be determined using the current character's learned collection spells.

Account collection records must continue to be maintained while account-wide sharing is disabled.

## Existing Characters and Migration

Existing characters must contribute their legitimately learned permanent mount and companion pet spells to the account collection.

Migration must occur when an existing character first logs in through a genuine human-controlled client.

Do not bulk-import every offline character on an account, as this may incorrectly import collections learned by autonomous PlayerBots.

Existing inventory and bank items must not contribute to account collections unless their associated collection spells have already been learned.

The module must not attempt to reconstruct historical item drops or item ownership.

### PlayerBot Migration Safety

Historical human/bot provenance may not be available for spells learned before installation.

The first genuine human login must therefore act as the migration trust boundary for existing learned collection spells.

After installation, the module must distinguish between collection spells learned by genuine human players and those learned by autonomous PlayerBots.

Bot-earned spells must not contribute to account-wide collections.

The implementation must document any limitations associated with unavailable historical provenance.

### Individual Progression Migration

Where historical acquisition stages are unavailable, existing learned collection spells must be imported using the character's current Individual Progression stage.

The module must not assume that a collection was legitimately obtained at an earlier progression stage.

For newly learned collections, retain the lowest genuine acquisition stage observed for the associated collection spell.

Account-wide synchronisation must not lower this recorded progression requirement.

## Generated Collectable Catalogue

Develop an offline catalogue generation script that analyses the applicable world database, DBC spell metadata and legitimate loot sources.

The catalogue must identify all eligible mounts and non-combat companion pets with percentage-based drop chances.

The generator must not restrict discovery to bosses or creature loot.

### Collectable Classification

| Category | Candidate Identification |
|---|---|
| Mounts | Items teaching permanent mount spells |
| Companion pets | Items teaching permanent non-combat companion-summoning spells |

Classification must use spell metadata matching the pinned server data.

The generator must resolve indirect teaching and triggered spell relationships to identify the actual collection spell.

Do not classify every summon spell as a companion pet or every vehicle-related spell as a mount.

Exclude combat pets, guardians, temporary summons and other spells that do not represent permanent mount or companion pet collections.

### Loot Source Discovery

The generator must inspect all applicable loot-template types capable of awarding eligible collectables.

It must:

- Resolve reference loot recursively.
- Detect reference cycles.
- Retain complete source paths.
- Account for shared loot IDs.
- Account for difficulty-specific loot sources.
- Preserve loot-mode masks.
- Preserve quest requirements.
- Preserve loot conditions.
- Preserve encounter restrictions.
- Account for grouped loot entries.
- Identify unsupported or ambiguous source paths for review.

Unsupported source paths must not be silently ignored or enabled in a way that bypasses existing restrictions.

### Catalogue Structure

The catalogue must retain sufficient information to identify each collectable and its legitimate loot sources.

At minimum, it must represent:

| Field | Purpose |
|---|---|
| `item_entry` | Item that teaches the collection spell |
| `spell_id` | Permanent collection spell |
| `category` | Mount or companion pet |
| `source_type` | Type of legitimate loot source |
| `source_entry` | Identifier of the legitimate loot source |
| `loot_mode` | Applicable loot-mode restrictions |
| `enabled` | Individual source/item override |

Additional difficulty, condition and reference-path metadata must be retained where necessary.

An item entry alone must not be used as the primary key, as an item may have multiple legitimate loot sources.

Catalogue overrides must never bypass existing encounter or progression restrictions.

### Catalogue Generation and Review

The generator must produce deterministic, reviewable SQL and a discovery report.

The report must identify:

- Discovered mount items.
- Discovered companion pet items.
- Associated collection spells.
- Identified loot sources.
- Approved catalogue entries.
- Excluded candidates and exclusion reasons.
- Unsupported or ambiguous loot paths.

The complete reviewed catalogue must be committed within the standalone module.

A small manually selected seed catalogue is insufficient to satisfy the feature requirements.

At runtime, the module must load and validate the catalogue without repeatedly scanning the entire world database.

Invalid or stale catalogue entries must be logged and must not alter normal loot behaviour.

## PlayerBot Compatibility

The module must integrate with `mod-playerbots` and distinguish genuine human players from autonomous PlayerBots.

A player-session object alone must not be treated as proof that a character is human-controlled.

| Character Type | Triggers Guaranteed Drops | Contributes to Account Collections | Receives Account Collections |
|---|---|---|---|
| Human-controlled character | Yes | Yes | Yes |
| Human character using selfbot assistance | Yes | Yes | Yes |
| Autonomous party PlayerBot | No | No | No |
| Autonomous alternate character | No | No | No |
| Random PlayerBot | No | No | No |

PlayerBots must retain their existing access to naturally occurring loot.

PlayerBots must not independently trigger guaranteed drops or receive module-generated supplemental collectables.

## Individual Progression Compatibility

The module must preserve all restrictions imposed by `mod-individual-progression`.

Guaranteed drops must not:

- Make unavailable encounters accessible.
- Introduce loot from later progression stages.
- Bypass difficulty restrictions.
- Bypass existing item or loot conditions.
- Grant access to otherwise unavailable collection spells.

Account-wide collection synchronisation must respect the recorded legitimate acquisition stage and the receiving character's progression eligibility.

A shared collection spell must not be treated as evidence of genuine acquisition at an earlier progression stage.

## AOE Loot and Loot Method Compatibility

The module must support existing loot distribution mechanisms, including:

- Solo looting.
- Group loot.
- Need-before-greed.
- Master loot.
- Free-for-all.
- Round-robin.
- AOE loot.
- Full-inventory handling.

Item-specific eligibility restrictions for supplemental collectables must be preserved throughout the applicable loot distribution paths.

AOE loot processing must not duplicate supplemental collectables or discard their eligibility restrictions.

Where client loot-window capacity prevents a supplemental collectable from being displayed or delivered, the implementation must preserve existing natural loot and report the limitation.

A capacity failure must not mark a collectable as learned or suppress its guarantee on subsequent eligible loot-generation events.

## Technical Architecture and Core Boundary

Implement the feature within the standalone `mod-bygdok-collectibles` module wherever possible.

The module must own all collectable-specific functionality, including:

- Collectable classification.
- Catalogue loading and validation.
- Learned-spell detection.
- Guaranteed-drop eligibility.
- Human/PlayerBot distinctions.
- Account collection persistence.
- Account collection synchronisation.
- Configuration.
- Individual Progression integration.

Use existing AzerothCore script hooks wherever they are sufficient.

The approved generic core extension is:

`patches/azerothcore-android/0034-item-loot-eligibility.patch`

Target pinned AzerothCore revision:

`32fd3472aa74961c91cb9bc942ee3e0a44b36779`

The generic extension may provide item/player/source eligibility checks and copy-preserving loot-row metadata.

Investigate `MiscScript::OnAfterLootTemplateProcess` as the mechanism for supplementing loot after normal loot generation and before loot access lists are populated.

Confirm that the selected hooks cover all applicable loot-source types.

Do not use corpse-wide eligibility restrictions or `allowedGUIDs` as substitutes for item-specific loot eligibility.

Any required core modifications must:

- Remain generic and reusable.
- Preserve default AzerothCore behaviour when the module is disabled.
- Avoid embedding collectable-specific logic within the core.
- Be maintained through the repository's existing patch mechanism.
- Receive explicit approval where they extend beyond the approved generic patch.

The implementation must not mutate shared loot templates or displace unrelated grouped loot selections.

## Database and Error Handling

Provide all required database schema and migration scripts within the module.

Database migrations must support both new installations and existing Bygdok realms.

Persistent account collection records must use unique keys to prevent duplicate entries.

Collection synchronisation must include appropriate recursion protection to prevent shared spell-learning events from being repeatedly processed as new genuine acquisitions.

Database errors must be logged.

An unavailable or failed collection lookup must not be interpreted as proof that a collectable has not been learned.

Where collection status cannot be reliably determined, preserve normal loot behaviour.

## Development Validation

Development validation is the responsibility of the implementing developer or development agent.

The implementation must include automated tests, source-code compatibility checks and applicable compilation checks.

Automated validation must cover:

- Learned and unlearned mount spells.
- Learned and unlearned companion pet spells.
- Previously dropped but unlearned collectables.
- Unlearned items in inventory and bank storage.
- Destroyed, sold and traded unlearned items.
- Natural-drop preservation.
- Duplicate supplemental-drop prevention.
- Multiple eligible human players.
- Human-plus-PlayerBot groups.
- All-PlayerBot groups.
- Disabled module and category settings.
- Account-wide collection persistence.
- Account-wide collection synchronisation.
- Existing character migration.
- Character deletion.
- Server restart and persistent collection reload.
- Human/bot collection provenance.
- Individual Progression restrictions.
- Loot-source conditions and reference paths.
- Database error handling.
- AOE loot compatibility.
- Applicable loot distribution paths.
- Loot-window capacity handling.

Compilation alone must not be treated as proof of functional correctness.

Where compatibility cannot be established through automated validation, document the limitation and provide an appropriate gameplay validation scenario.

## Deployment and Gameplay Validation

Deployment and live gameplay validation are the responsibility of the Bygdok Eternal owner.

These activities are not prerequisites for marking development complete.

The developer must provide the completed implementation, required migrations, configuration documentation and any relevant gameplay validation scenarios.

Defects identified during live gameplay testing may be raised as separate bug work items.

## Acceptance Criteria

### Module and Configuration

- [ ] A standalone `mod-bygdok-collectibles` module is implemented.
- [ ] The feature is limited to mounts and non-combat companion pets.
- [ ] Guaranteed mount drops and guaranteed companion pet drops can be enabled or disabled independently.
- [ ] Account-wide mounts and account-wide companion pets can be enabled or disabled independently.
- [ ] All configuration settings are exposed through Android's existing module Configure interface.
- [ ] Default configuration matches the specification.

### Guaranteed Drops

- [ ] Eligible mounts have an effective 100% drop chance until their associated collection spell has been learned.
- [ ] Eligible companion pets have an effective 100% drop chance until their associated collection spell has been learned.
- [ ] Collection status is determined by learned collection spells, not previous drops, item receipt or item ownership.
- [ ] Unlearned collectables remain eligible for guaranteed drops even when the associated item is in inventory or bank storage.
- [ ] Selling, destroying or trading an unlearned collectable does not suppress future guaranteed drops.
- [ ] Learned collectables retain their original drop probabilities.
- [ ] Naturally occurring drops suppress supplemental copies for the current loot-generation event.
- [ ] Naturally occurring drops retain their original loot distribution behaviour.
- [ ] At most one supplemental copy of each collectable is generated per loot-generation event.
- [ ] Repeated loot-window opens and AOE loot processing do not generate duplicate supplemental copies.
- [ ] Existing natural loot quantities and unrelated loot probabilities remain unchanged.

### Account-wide Collections

- [ ] Legitimately learned permanent mount spells contribute to the account mount collection.
- [ ] Legitimately learned permanent companion pet spells contribute to the account companion pet collection.
- [ ] Unlearned items do not create account collection records.
- [ ] Collections obtained through non-loot sources contribute to account-wide collections.
- [ ] Account collections persist across server restarts and character deletion.
- [ ] Existing characters contribute eligible learned collection spells through human-login migration.
- [ ] Newly created characters receive eligible account collections.
- [ ] Existing characters receive eligible account collections through synchronisation.
- [ ] Collection synchronisation respects existing learning and progression requirements.
- [ ] Account-wide collection status determines guaranteed-drop eligibility when sharing is enabled.
- [ ] Character-specific learned collection status determines guaranteed-drop eligibility when sharing is disabled.
- [ ] Disabling account-wide sharing does not remove learned spells or persistent account collection records.
- [ ] Combat pets, temporary summons, guardians and vehicles are excluded.

### Collectable Catalogue

- [ ] An offline generator produces deterministic, reviewable catalogue SQL.
- [ ] The generator identifies permanent mount and companion pet collection spells.
- [ ] The generator covers all applicable legitimate percentage-based loot sources, not just bosses.
- [ ] Reference loot paths, difficulties, loot modes and applicable conditions are preserved.
- [ ] Unsupported and ambiguous loot paths are identified and reported.
- [ ] A complete reviewed catalogue is committed within the module.
- [ ] Catalogue validation preserves normal loot behaviour when entries are invalid or stale.

### Compatibility

- [ ] Existing encounter, loot eligibility and Individual Progression restrictions remain unchanged.
- [ ] Autonomous PlayerBots do not trigger guaranteed drops.
- [ ] Autonomous PlayerBots cannot receive module-generated supplemental collectables.
- [ ] Autonomous PlayerBots do not contribute to or receive account-wide collections.
- [ ] Human-controlled characters using selfbot assistance remain eligible.
- [ ] Natural loot distribution remains unchanged for PlayerBots.
- [ ] AOE loot processing preserves supplemental collectable eligibility and prevents duplication.
- [ ] Applicable existing loot methods are supported.
- [ ] No shared loot-template mutation or global probability changes occur.
- [ ] Required core extensions remain generic and within approved boundaries.

### Development Completion

- [ ] Required database schema and migration scripts are provided.
- [ ] Automated tests cover the specified functional requirements and relevant edge cases.
- [ ] Applicable native compilation and Android configuration checks pass.
- [ ] Source-code compatibility with affected modules and loot distribution paths has been assessed.
- [ ] Module and repository documentation describe configuration, catalogue generation, collection synchronisation and known limitations.
- [ ] Any remaining technical limitations or unsupported loot paths are explicitly documented.
- [ ] Gameplay validation scenarios are provided for the Bygdok Eternal owner.
