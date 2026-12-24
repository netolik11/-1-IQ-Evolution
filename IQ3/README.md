# IQ Escape Simulator

[Training stations, level progress and access](TRAINING.md) · [Pass setup](ROBLOX-PASSES.md)

**Studio playtest build · Phase 7 verification in progress**

Open **IQ-Escape-Campus.rbxl** with Roblox Studio using **File → Open from File**, then press **Play** (F5). Use Play so Studio creates your avatar and runs LocalScripts. The school and road are already in Workspace. No plugin, package, paid model, external HTTP service, audio upload or API access is needed for this first test.

## First lap

1. Watch the classroom scene or press Skip. The player starts with 0 IQ, 0 Wins and no pets. IQ is fictional game currency.
2. Click anywhere outside menus while walking, or tap Study. **5 IQ** takes twenty accepted clicks on the plaza or ten on the Kids Magazine mat to the left. The left hand carries an open book. Unavailable zones pay the normal base rate. Automatic study earns IQ three times per second inside unlocked zones. Manual and automatic IQ both advance levels. Manual input accepts up to eight clicks per second with two tokens for bursts.
3. Walk down the center path to Board 1. Walk close to the board to open the exam preview automatically. Review the required hits and press Start exam. The entire board shares a single 15-second deadline. Select answers with 1–4 or the on-screen choices. Four correct answers at 5 IQ break it. A wrong answer shows the solution and costs time.
4. After a win, walk straight through your open gate to continue. To return to spawn with your earnings, stand on the gold platform on the right. Its +Wins total is personal. A timeout keeps the platform active. The final platform is at the school entrance. Bank before rebirthing.
5. Hold F at the School Nerd stand for 5 Wins. Hatch a School Egg for 16 Wins, then select Pets → Equip best 3. Reach level 5 (180 IQ) for the first rebirth. Each rebirth resets the level and raises the target by 10 levels. See TRAINING.md for costs. Bank at a gold pad first. Rebirth resets IQ and the road and keeps upgrades.
6. After clearing Board 15, select Try Honors on Board 1 for an optional harder run. Signs show normal values. Exam and preview panels use your personal difficulty.

Use F or L1 at a display. Hold to buy the next skin. For gamepad, use R2 to study, X for the contextual action and Y to focus the menu. Navigate with the directional pad, select with A and close dialogs with B or the close button. Touch players can use the HUD and the 2×2 answer grid. The Settings menu controls audio, effects, camera shake, other players' pets and intro replay.

## Saving and deployment

- Studio defaults to temporary memory. Each new Play session starts fresh. In a **private published test experience**, enable Game Settings → Security → Enable Studio Access to API Services and set ReplicatedStorage → Shared → Config → `studioMemory = false` to exercise the isolated `IQ_sandbox` store in Studio. Restore the default after testing. Published servers use `IQ_campus` in their own experience. Keep test and production experiences separate.
- The server uses UpdateAsync, a 180-second session lease, randomized 48–58 second autosaves, departure and shutdown saves, and retries. A refused load disconnects the player. A crash can lose progress since the last successful write. Unexpired sessions can temporarily block a rejoin. Pending Wins and the next board persist at save time. The current unsolved question is saved separately on the server. HP and the 15-second timer restart on a new attempt.
- Use Creator Dashboard to configure a maximum of 10 players for the place and select supported devices before distribution. Keep streaming disabled for this compact map. Complete the release checks in CHECKLIST.md first. No experience has been published.
- Eggs use gameplay Wins only. The server conservatively disables hatching when paid random items are restricted or policy lookup fails. The in-memory Studio sandbox permits hatching. A new player may need to wait for policy lookup to finish. The shop shows outcome odds. Review regional policy before introducing purchases.
- Built-in Roblox fonts and a pitch-sequenced engine sound provide graphics and audio. All models use primitives. No external asset IDs need configuration. Skin previews use a mannequin. Outfits fit the current avatar with welded accessories. Unusual avatar proportions may cause clipping.

## Explorer and dependencies

The files in src map exactly to the following hierarchy. The suffix .server.luau produces a Script, .client.luau produces a LocalScript and the other source files produce ModuleScripts. Remotes are ordinary RemoteEvent instances. Roblox supplies the services. Only the two bootstraps run directly.

```text
ReplicatedStorage
  Action                         RemoteEvent, client requests
  Feed                           RemoteEvent, server replies and celebrations
  Library                        Folder from assets/Library.rbxm
  Shared                         Folder ← src/Shared
    Config                       ModuleScript, tuning, formatting and formulas
    Assets/Art                          ModuleScript, models, signs, pets and outfits
ServerScriptService
  Campus                         Folder ← src/Server
    Bootstrap                    Script, players, movement, remotes and scoreboards
    Engine                       ModuleScript, synchronous gameplay decisions
    Gameplay/Questions                    ModuleScript, procedural prompts and answer keys
    Economy/Profile                      ModuleScript, schema v2 and migration
    Economy/Store                        ModuleScript, session leases and DataStore writes
    World/World                        ModuleScript, lighting and map lookup
StarterPlayer
  StarterPlayerScripts
    Campus                       Folder ← src/Client
      Bootstrap                  LocalScript, HUD, tutorial, input and board dialogs
      UI/UI                         ModuleScript, components, audio and feedback
      UI/Menus                      ModuleScript, economy, settings and rewards
      Effects/Effects                    ModuleScript, local animation and companions
      Effects/Intro                      ModuleScript, local classroom and camera
Workspace
  Map                            Model, from assets/Map.rbxm
    Gate1 … Gate15               Part, per-stage collisions
    Cash1 … Cash15               Part, server-checked payout pads
    SideWall-1 / SideWall1       Part, road boundaries
    MsGreen                      Model, teacher at the school
    SpawnLocation
    Zone1 … Zone8                Part, training pads
    Target1 … Target8            Model, training objects
    Board1 … Board15             Model, each contains Face and signs
    Look1…15 / Egg1…3 / Rewards / Rebirth   Part, local prompt anchors
    peak / lifetime / r / correct / best   Part, current-server rankings
```

Bootstrap on the server loads Config, Art, Store, Engine, World and Questions, applying lighting to the baked campus. Store uses Profile and Config. Engine receives Config and Questions, while Profile receives Config. Art clones models from Library. The client bootstrap loads all client modules, Art and Config. Menus and Effects use UI, Config and Art. Intro uses UI, Config and Art. UI creates PlayerGui → HonorRoll at runtime. ServerStorage and StarterGui require no manual inserts.

## Rebuild from source

From the extracted source directory use Rojo 7.5.1 and Lune 0.11.2. The test suite also uses the standalone Luau CLI 0.751.

```sh
rojo build -o base.rbxlx
lune run bake
luau tests/spec.luau
luau tests/Gameplay/questions.luau
lune run tests/Economy/save
lune run tests/World/models
luau tests/Economy/economy.luau
```

The second command writes IQ-Escape-Campus.rbxl **one directory above** the source directory. It reloads the place and checks the model layout and embedded scripts. Both .rbxm assets are included. No Blender installation is needed to build from those assets.

## Blender 4.3 integration

Keep IQ-Campus.blend alongside the IQ3 directory. Run these commands from IQ3. Use Blender's Object Mode to edit the tagged pieces. The bridge handles local translation, rotation, positive scale, diffuse color, and exported primitive properties. Each stud equals one Blender unit. Library collection parent offsets are for editing the model shelves only. Use the roblox custom property to edit part names, paths, labels and metadata. Change corresponding Config coordinates when moving gameplay zones. The bridge exports native blocks, spheres and cylinders. It does not upload meshes or transfer arbitrary vertex edits, textures, modifiers or rig animations.

```sh
blender -b ../IQ-Campus.blend --python-exit-code 1 -P blender/export.py
lune run blender/import
rojo build -o base.rbxlx
lune run bake
```

Equivalently run bash blender/build.sh. To recreate the complete scene from the original road, classroom and character definitions and the Blender modeling script, use bash blender/build.sh --regenerate. This overwrites the .blend file. Back up manual edits first. Normal builds preserve the .blend source.

The main balance tables are in Config. Board rows contain HP, Wins and difficulty. Training rows contain name, minimum Rebirths, multiplier, X and Z. This standalone place uses 15 gate groups, 16 player groups and Default. Leave the collision group budget available. Redesign the grouping before increasing the board count or combining this with another place. Questions and answer keys remain server-side. Server checks include position, gear ownership, currency, timing, input type, rate, board sequence and a monotonically increasing question ID within the session. No client supplies reward amounts.
