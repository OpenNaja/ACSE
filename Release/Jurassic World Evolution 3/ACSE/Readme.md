# ACSE for Jurassic World Evolution 3 (experimental)

Status: **experimental, community port**. Not an official OpenNaja release.

ACSE 0.729 runs on JWE3 **unchanged**: the same `Source\ACSE` Lua files are
packed with cobra-tools in "Jurassic World Evolution 3" mode. No game file is
modified; ACSE installs as its own content pack in `Win64\ovldata\ACSE`.

## What is confirmed

| Feature | Status | How it was checked |
|---|---|---|
| ACSE boots (`acse.default` OnInit from Init.ovl) | Works | "ACSE 0.729" appears under the game version on the main menu |
| `api.game` patch (version string) | Works | Same as above |
| Mods registering with ACSE (`Database.<Pack>LuaDatabase`) | Works | ACSETest line [1] |
| `AddLuaManagers` on the start screen | Works | ACSETest lines [2], [5] |
| `AddLuaManagers` in a park | Works | ACSETest line [7] |
| `AddLuaPrefabs` (collection) | Works | ACSETest line [3] |
| Prefab compilation in a park | Works | ACSETest line [8] |
| `AddLuaCommands` | Registers | ACSETest line [4]; no retail console to run it |
| `AddLuaHooks` (require hooks) | Works | ACSETest line [6] |
| Custom Lua components (`AddLuaComponents`) | Works | ACSETest lines [9], [10], [11] |
| Keyboard options hook | Works (after fix) | Unfixed ACSE hid the keyboard tab in Settings; with the `GetItems` fix below the tab is back and rebinding and resetting a key works |
| Saving and loading a park with ACSE | Works | Saved and reloaded a sandbox park with ACSE and ACSETest installed |

## Why it works on JWE3

Checked against the JWE3 game files (December 2026 build):

- JWE3 still loads content packs from `Win64\ovldata\<Pack>` with `Init.ovl`,
  `Main.ovl` and `Manifest.xml`, and accepts plain-text Lua inside OVLs.
- Content packs still register through `Database.<Pack>LuaDatabase` with
  `AddContentToCall`, as `Database.Content0LuaDatabase` does.
- The core modules ACSE needs (`Database.GameDatabase`, `Database.Main`,
  `Common.object`, `Common.tableplus`, `LuaComponentManagerBase`,
  `Environment.ModuleMutators`) keep their names. They live in `JWE3.exe`,
  not in OVLs.
- Environments still expose `EnvironmentPrototype.Managers`
  (`Environments.ParkEnvironment`, `Environments.StartScreenEnvironment`).
- `Windows.KeyboardOptionsMenu` still has `GetItems`, `HandleEvent`,
  `ApplyChanges` and `HandleRebind`.
- JWE3 Lua component specdefs use the same layout as ACSE's
  `standalonesceneryserialisation.specdef`.
- The game's own Lua is Lua 5.3 bytecode with a non-standard header
  (format byte `0x02`), so it cannot be decompiled with stock tools.

## Building

Requirements: Git, and Python **3.11** for cobra-tools.

```powershell
git clone https://github.com/OpenNaja/cobra-tools.git
py install 3.11
py -V:3.11 -m venv cobra-tools\venv
cobra-tools\venv\Scripts\python.exe -m pip install ".\cobra-tools[gui]"
.\Tools\JWE3\build.ps1 -CobraTools ..\cobra-tools
```

Output: `Release\Jurassic World Evolution 3\ACSE` and `...\ACSETest`.
Add `-Install "<game>\Win64\ovldata"` to copy them into the game.
The script extracts every OVL it builds and fails if any Lua file differs
from its source.

## Testing with ACSETest

`Examples\JWE3\ACSETest` is a smoke-test mod. JWE3 retail does not write a
Lua log, so each ACSE feature that works adds one line under the version
string on the main menu:

```
ACSETest [1] database OK
ACSETest [2] managers OK
ACSETest [3] prefabs OK
ACSETest [4] commands OK
ACSETest [5] start screen manager OK
```

Then load any park, open the pause menu, quit to the main menu (the pause
menu itself does not show the version string). Expect:

```
ACSETest [6] hook OK
ACSETest [7] park manager OK
ACSETest [8] prefab compiled OK
ACSETest [9] component init OK
ACSETest [10] component on entity OK
ACSETest [11] component advance OK
```

For [10] the park manager spawns one invisible entity carrying the
`ACSETestComponent` custom component; the component destroys it on its next
update, so nothing stays in the park. If spawning fails, a
`[10] FAILED: ...` line says why.

A missing line points at the feature that does not work yet. Remove
`ovldata\ACSETest` when done; it does nothing else.

## Writing a mod for ACSE on JWE3

Use ACSETest as the template:

1. `Manifest.xml` with your own `<Name>` and a new GUID `<ID>`.
2. `Main\database.<name>luadatabase.lua` where `<name>` is the lower-case
   pack name. Implement `AddContentToCall`, then any of `AddLuaManagers`,
   `AddLuaPrefabs`, `AddLuaComponents`, `AddLuaHooks`, `AddLuaCommands`.
3. Managers: `module(..., Mutators.Manager())` with
   `Mutators = require("Environment.ModuleMutators")`, then
   `Mutators.VerifyManagerModule(YourManager)`.
4. Pack with cobra-tools in JWE3 mode, or adapt `build.ps1`.

## Known differences from JWE2

- ACSE looks for an optional per-game database named after
  `api.game.GetGameName()` without spaces. No JWE3 one exists yet; ACSE only
  traces that it is missing.
- Code paths that branch on the game name treat JWE3 like JWE1/JWE2, which
  matches the JWE3 keyboard options module.
- Fix in `database.acseluadatabase.lua`: the controls-menu `GetItems` hook
  dropped the original function's return values. On JWE3 that emptied the
  keyboard settings menu, so the game hid the keyboard tab. It now passes
  them through, which restores the tab.

## Credits and licence

ACSE is by the Cobra Team / OpenNaja and is licensed under GPL-3.0 (see
`LICENSE`). The OVLs contain the Lua sources as plain text, so the source is
shipped with every build. Port, build script and ACSETest are under the same
licence.
