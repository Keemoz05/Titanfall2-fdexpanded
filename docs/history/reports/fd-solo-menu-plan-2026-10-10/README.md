> Historical record. Use the root README and docs/design/FD-Roguelike-Plan.md for current decisions.

> Historical verification summary. Raw logs, test profiles and backups remain in the local evidence archive. File references in this report are evidence names, not bundled downloads.

# Solo menu planning and TitanFramework command audit

2026-10-10 (Asia/Kuala_Lumpur). Source/log audit only. No new game fixture ran and no mod, launch setting or process was changed. [Selected menu plan](../../design/FD-Solo-Menu-Plan.md).

## Finding

The warnings do not establish that TitanFramework is absent or that listen hosting is incompatible. Both framework command names are registered by `frameworkIOPersistInit`, configured as a SERVER initialization callback. The installed dispatcher returns each callback's boolean result. A registered command can therefore return false even after buffering useful data.

The existing label/Aegis listen fixture recorded **10** `FrameworkNewPilotLoadout` warnings and **2** `titanFrameworkNewLoadout` warnings. It also recorded successful native UI/CLIENT checks. It did not assert that the final custom kit was accepted/stored on that listen server. Do not present UI success as proof of Titanfall using the intended kit.

## Pilot messages: concrete rejected payload

The CLIENT setup sends all ten pilot override slots. The log shows `FrameworkNewPilotLoadout pilot 0` through `pilot 9`, with no override fields. The registered receiver immediately returns false when `args.len() <= 2`. These messages therefore match an explicit rejection path in source; they are not evidence that the command name was never registered.

An empty override table can be a normal default. This is primarily avoidable log noise for those empty defaults. It also needs a defined clearing rule: skipping empty sends alone could leave old server overrides after a slot is cleared within the same match. Proposed repair: validate slot/format, accept an empty table as clearing that slot, retain normal validation for nonempty properties and report malformed messages clearly. Not installed.

## Titan messages: useful batches return false

The sender divides loadouts into batches and sends from both CLIENT and UI. The source comment explicitly acknowledges duplicates. The receiver:

- Buffers an incomplete valid batch, sends `#PENDING #BATCHES_INCOMPLETE`, then returns false.
- Returns false for a batch already in `seenBatches`.
- Validates and stores a complete kit, sends `#ACCEPTED`, then returns true.
- Also returns false for genuine format/kit validation errors.

The observed log contains both CLIENT and UI sends for Brute4. It has no framework-specific "was not added via AddClientCommandCallback" diagnostic, while that missing-callback diagnostic is present for the unrelated native messages below. This supports callback rejection/false-return handling as the explanation rather than missing framework registration. The engine's final warning branch is not supplied by the installed script source, so this attribution remains a source/log inference until a traced native fixture pairs each command with its callback result.

The fixture log ends soon after the Titan sends; no `FrameworkInformLoadoutResponse` receipt is recorded. Successful completion of the actual batched transfer is unproven. Duplicate/final-batch order and buffer deletion must be checked, not only warning counts.

Proposed repair: treat validated pending/duplicate messages as handled, preserve actual validation failures and rejection reasons, and make completed transfers idempotent without accidentally ignoring a later edit of the same kit. A bounded completed-transfer marker or one canonical sender needs actual protocol tests. Do not simply return true everywhere or suppress engine warnings. Not installed.

## Other warnings: separate issue

`ClientStatus` and `AllDialogueFinished` are emitted by native client map setup. Their missing-callback diagnostic is explicitly recorded in the listen log. No registration was found in the active CustomServers scripts. These are distinct from TitanFramework's registered handlers; their original native/server role must be checked before adding compatibility handling. `VModEnable` also has a missing-script-callback diagnostic, but that alone does not prove an engine-handled command is broken.

## Verification required before menu installation

- Trace registration/receipt/return value in an isolated profile; pair known empty pilot payloads, nonempty valid overrides and malformed messages with server state.
- Accept an empty pilot table as a defined clear operation; prove no stale overrides and no cross-player data.
- Feed Titan partial, duplicate, out-of-order and complete batches through actual handlers. Check accepted kit fields and selected reference in server storage, receipt of status responses and one correct player Titan spawn for Archon/Brute4.
- Repeat a later edit of the same kit, native/custom switching, reconnect and match restart. Check a second human's kit is separate.
- Compare listen and dedicated command outcomes. Move to the helper only for a demonstrated hosting blocker; ordinary callback/protocol bugs should be fixed in either arrangement.

No runtime fix is claimed by this audit. Solo play must bypass Northstar masterserver authentication, and its return path needs checking too: the staged launcher source contains `ns_start_reauth_and_leave_to_lobby`, so normal lobby return is not assumed to be an offline path. That staged launcher source is not a verified source/binary match.

## Evidence

- Command registration (local evidence archive), Titan batching (local evidence archive), pilot rejection (local evidence archive).
- Titan dual-VM sender (local evidence archive), pilot sender (local evidence archive).
- Installed callback dispatcher (local evidence archive).
- Pilot sends/warnings (local evidence archive), Titan sends/warnings (local evidence archive), missing native callbacks (local evidence archive).
- Direct local-host fixture (local evidence archive). The report from 2026-10-09 confirms native SERVER/UI/CLIENT checks, not a complete listen-server run.
- [Northstar command callback contract](https://docs.northstar.tf/Modding/squirrel/networking/) specifies true for accepted commands and false for invalid commands. [Listen hosting documentation](https://docs.northstar.tf/Wiki/hosting-a-server-with-northstar/basic-listen-server/) describes the ordinary Private Match path.
