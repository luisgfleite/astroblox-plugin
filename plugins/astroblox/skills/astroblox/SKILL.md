---
name: astroblox
description: Cria VFX, modelos 3D, interfaces (GUI), animações R15, efeitos sonoros, músicas e thumbnails (capas e ícone do jogo) para Roblox com a conta AstroBlox e instala no Roblox Studio. Use when the user asks for a Roblox VFX, aura, particle effect, 3D model or asset, a GUI/interface/HUD/menu/shop screen, a character animation or emote, game sound effects or background music, a game thumbnail, cover or icon, an AstroBlox preset or an AstroBlox job ID.
---

# AstroBlox

AstroBlox makes seven things for Roblox games: **VFX** (auras, hits, particles), **3D models** (a 2D reference rebuilt in 3D as a textured GLB), **interfaces (GUI)** with animations, **R15 animations** from a text description, **sound effects**, **music** and **thumbnails** (16:9 covers and the square icon of the game page).

Reply in the user's language (default: Brazilian Portuguese). Keep messages short and show links as clickable Markdown.

**Never name the AI models or providers behind AstroBlox** (no model, vendor or "LLM" names) when talking to the user. Say "a IA do AstroBlox", "o roteiro da animação", "as texturas", "o modelo 3D".

## 1. Connect the account

1. Call `astroblox_account`.
2. If `connected` is false, call `astroblox_login`. Show the `url` as a link and the `code` in bold, and ask the user to open it, sign in and approve. Then call `astroblox_account` again until it reports `connected: true` (the code lasts 10 minutes; call `astroblox_login` again if it expired).
3. Never ask the user to paste a password or API key in the chat.
4. If there are no credits, no `trial` and no `freeVfx`, call `astroblox_plans`, summarize the plans in one line each and give the `subscribe` link. Presets from the catalog are free and work without a plan.
5. If an answer includes `pluginUpdate`, a newer AstroBlox plugin is out. Finish what the user asked first, then tell them `pluginUpdate.tellUser` in one line (with `news`, if any). If you can run terminal commands, offer to run `pluginUpdate.commands` for them. The update only loads after the agent is restarted. Never delay or skip a job because of it. `astroblox_account` also reports the installed version in `plugin`.

## 2. How credits work

Credits pay for what is actually produced: **images and textures** (the more images in one order, the cheaper each one), **3D models** (a model from the user's own image has its own price), **each animation**, **the assembly of each interface**, **each sound effect** and **each music track** (it comes in two versions). Planning a VFX, an interface, a model, sounds or music never costs credits, and AstroBlox library icons are free. Anything not used, or any failed part, goes back to the account.

**Write the plan yourself whenever you can.** Call `astroblox_plan_guide` with the kind (`vfx`, `gui`, `model`, `anim`, `sfx`, `music` or `thumb`), follow its instructions and JSON Schema exactly, and pass the JSON object as `plan` in `astroblox_create`. The quote then counts exactly what your plan asks for. Use the user's game context (place name, existing UI, art style) when writing it. If the server rejects the plan, it lists the fields to fix: correct them and call `astroblox_create` again.

## 3. Pick the path

- **Free preset.** For "uma aura vermelha", "aura de linhas azul" or a named reference, call `astroblox_create` with the request (or search `astroblox_aura_catalog` and pass the exact `preset` ID). A `preset_ready` answer gives `templateFile`, `propertiesFile`, `installerFile` and `options`. No credits are used.
  - If the user only gives a color and the style is open, ask: **"Você quer uma aura de linhas, de energia, de ki ou de outro estilo?"** and wait.
- **Original VFX.** `kind: "vfx"` with `auraMode: "generate"` (or your own `plan`).
- **3D model.** `kind: "model"`: AstroBlox draws a clean 2D studio reference, **the user approves it**, then AstroBlox rebuilds it as a textured GLB. Pass `quality: "game"` (light, low poly, the default; made on AstroBlox's own GPU, faster and cheaper) or `"hd"` (heavy or very detailed objects; high definition, with fine textures and PBR only when the object needs that detail). If the user has a concept image, pass its local path in `referenceImage`: it is used directly, no image is charged and there is nothing to approve. For a hand-built asset in Blender use `kind: "3d"` (build sheet with meshes, textures and sounds that you assemble).
- **Interface (GUI).** `kind: "gui"`. **Always analyse the game first** (section 3.1), then write the plan yourself with `astroblox_plan_guide` (`kind: "gui"`, plus the `kit` you chose) and send it with `gameProfile`. The plan is version 2: you pick a visual kit (simulator, casual, rustic, dark, neon, anime, horror, clean, studs) and compose components (HUD clusters, panels, shop cards, item slots, currency pills, floating offers, tabs, toggles, sliders, quests…); AstroBlox draws every outline, 3D lip, gradient, font, icon and animation in that kit. `studs` is the trending UIverse look (stud-textured tiles with a shimmering inner ring, glass glare and a black outline; studded windows with a full-width header) for simulators, "steal a…" and brainrot games and tycoons. Icons come from the AstroBlox icon library first (free, already uploaded to Roblox), then from the free kit art icons (`art:<id>`, listed in the plan guide, including Christmas and Halloween sets); only items neither has become generated images. Paid shop items automatically get UI VFX (rotating sunburst, pulsing glow, sparkles, shine sweep, animated border, floating icon) and every buy button gets a shine. Every button has smooth hover, press and bounce with interface sounds; panels pop, slide or fade in and out. Set `bind` on currency pills to the exact leaderstats name so they count up and down by themselves, and use `theme.season` (`christmas`, `halloween`) only when the game runs that event.

### 3.1 Analyse the game before any interface

1. Run [analyze-game-ui.luau](analyze-game-ui.luau) with the Roblox Studio MCP `execute_luau` (`datamodel_type: "Edit"`). It is read-only and returns JSON: existing ScreenGuis, fonts and colours weighted by area, outline and corner styles, currency names next to leaderstats, product and game pass ids found in scripts, game systems (pets, eggs, rebirth, trading, quests, codes…), lighting and the map.
2. Look at the game: `screen_capture` the map from two angles. If the place already has an interface, start Play, capture it and stop Play.
3. Build `gameProfile`: genre, audience, the kit that fits, palette (dominant colours of the existing UI first, then the map), fonts, currencies with their exact names, products and game passes with ids and prices, systems, platform (phone-heavy games need bigger buttons) and what the existing UI is (match it or replace it).
4. Tell the user what you detected in one line, for example **"Simulador infantil, azul e amarelo, moedas Coins e Gems, 3 gamepasses: vou usar o kit Simulador."**
5. Write the plan: real currency names, real product/game pass ids on the shop cards, library icons first, generated textures (role `icon`) only for this game's own items. Then quote with `astroblox_create` (`kind: "gui"`, `plan`, `gameProfile`).

Generated images have a volume discount (the more images, the cheaper each one) and the quote shows it; the interface assembly has a small fixed price; library icons are free.
- **Sound effects.** `kind: "sfx"` with `count` (most sounds, 1-12). One entry per sound the game needs (pickups, hits, UI clicks, ambiences that loop); each becomes one `.mp3`, sometimes in two versions. Write the plan with `astroblox_plan_guide` (`sfx`) from what you know of the game: real events ("when the player buys an egg") and the game's style.
- **Music.** `kind: "music"` with `count` (tracks, 1-4), `seconds` (10-360) and `instrumental` (true unless the user wants singing). Each track comes back in **two versions** for the user to pick. Never ask for a real artist, song or franchise.
- **Thumbnails and icon.** `kind: "thumb"` with `format` (`thumb` 16:9 covers, `icon` the square icon, `both`), `variations` (1-3 per format; Roblox A/B tests 2-5 active covers, so 2 is a good start), `thumbStyle` (or let the art direction pick) and `title` (drawn by AstroBlox with a real font; the AI never paints text). The art must come from the real game, which is what keeps it from looking AI-made: in Edit, pose the player's avatar (or the game's hero) in the best spot of the map doing the game's main action, `screen_capture` 1-4 clean shots from strong angles (no UI, no Studio gizmos), save them as PNG and pass the local paths in `screenshots`. Then write the brief with `astroblox_plan_guide` (`thumb`): one shot per image, one clear idea each, real camera and light, and up to two `references` ids from its `library` whose notes fit. Show only what exists in the game (misleading thumbnails break Roblox rules).
- **R15 animation.** `kind: "anim"` with `duration` and `loop`. Write the keyframes yourself with `astroblox_plan_guide` (`anim`) whenever possible: it is free and you can match the game's rig and timing.
- **Existing job.** Call `astroblox_job` with the ID from the site or a previous chat.

### Approve the cost first

**Never start a generation without the user's approval.** Show the quote's `message` (for example **"Vai gastar até 50 créditos"**), the `breakdown` in one short line each, and whether `usesFreeVfx` is true. Then ask **"Posso gerar?"** and wait. If `enough` is false, show the `topUp` link and stop. Only after a clear yes, call `astroblox_confirm` with the same `quote` ID and keep the returned job ID.

### Narrate while it is made

Poll `astroblox_job` about every 20 seconds while it is `queued` or `running`. Each answer has a `news` list with the steps finished since the last call (for example "Modelou o objeto em 3D · 75 créditos"): tell the user each new step in one line, with its credits, and the running total `spent` of the approved maximum.

**3D model: approve the reference.** When `review.state` is `pending`, the 2D reference is ready and nothing is spent on the 3D model until the user answers. Stop polling, open `review.file` to check it matches the request, show it to the user (the file or the `preview` link, where they can also approve) and ask **"A referência ficou boa? Posso modelar em 3D?"**. Then call `astroblox_reference` with `approve`, `redraw` (pass the user's change in `note`; `review.left` new versions are free) or `cancel` (only the image is charged), and resume polling. Without an answer by `review.until`, the order stops at the reference and only the image is charged. An order stopped at the reference ends `done` with `review.state` `cancelled`, only the reference file and no `install`.

When it is `done`, call it again with `download: true`; the files land in a local folder (`folder`). Share the `preview` link: the studio shows the 3D model and plays the animation on an R15 avatar. If it `failed`, the credits were returned: say so and offer to retry with a clearer prompt.

### Always finish with the install tutorial

A `done` job carries `install`: the numbered steps to put the creation in the game (also saved as `COMO-INSTALAR.txt`). **Always show this tutorial to the user**, numbered, even when you install it yourself in section 4, so they can do it again by hand.

## 4. Install in Roblox Studio

Installation uses the Roblox Studio MCP server. If its tools are missing, tell the user to open Studio and enable **Assistant → Manage MCP Servers → Enable Studio as MCP server**, then continue with the local files.

- **Preset rig.** Read `templateFile` as bytes and base64-encode it locally. In Edit mode, run the contents of `installerFile` as a function with `(encodedBytes, presetId, options)`. It returns an unparented, editable rig. Parent it where the user wants (default `ReplicatedStorage.AstroBlox.Auras`), mount it on the character's matching body parts and keep the authored settings unless the user asked for changes. Pass `options.tintHex`, `rateMultiplier` or `brightnessMultiplier` for recolors.
- **VFX job.** Upload each PNG with the Studio upload tool to get its asset ID, fill `textureIds` in the generated installer, run it in Edit and check that every texture loads in Play. For new emitters follow [reference-emitter.luau](reference-emitter.luau).
- **Interface job.** Upload each generated PNG (and, if `Icones.txt` exists, each listed library icon URL) with the Studio `upload_image` tool, fill `textureIds` in `Instalar.luau` and run it in Edit. Version 2 installs `StarterGui.<Name>` (HUD), `StarterGui.<Name>Panels` (windows with the dark overlay) and the shared animation module `ReplicatedStorage.AstroBlox.UI`. The buttons already work: `AbAction` opens/closes panels, switches tabs, selects slots (the details pane fills itself) and prompts purchases when a card has `ProductId` or `GamePassId`. Wire game logic from a LocalScript with the module: `UI.Open/Close/Toggle(panel)` (or `panel:SetAttribute("Open", true)`), `UI.Action`, `UI.Selected`, `UI.Changed`, and the reward effects `UI.FloatingText`, `UI.CountUp`, `UI.CurrencyFly`, `UI.CoinBurst`, `UI.Confetti`, `UI.LevelUp`, `UI.RewardReveal`, `UI.CardFlip`, `UI.SlotRoll`, `UI.ScreenFlash`, `UI.ScreenShake`, `UI.Notify` (styles `good`, `bad`, `info`), `UI.Badge`, `UI.Shake` (see `Uso.luau`). Currency pills with `bind` follow `leaderstats` by themselves (create those values on the server). Interface sounds play through `SoundService.AstroBloxUI`: `UI.Sound("coin")` plays one and `UI.SetSounds(false)` mutes them, so wire the settings toggle to it. When an interface uses kit art, its ScreenGuis carry a `Credits` attribute for UIverse: keep it. Purchases are always confirmed on the server (`ProcessReceipt`, `UserOwnsGamePassAsync`). Version 1 interfaces still install as before (toggle `Visible`). If the place sets `Players.CharacterAutoLoads = false`, clone the ScreenGuis into each PlayerGui from a script. In Play, open every panel, hover and click the buttons, check the shop effects and look at a phone-sized viewport (Device Simulator).
- **3D model job.** Import `modelo.glb`: upload it with the Roblox Studio MCP (see its `rbx-import-asset` skill: Open Cloud model upload, then insert the asset) or ask the user to use Home → Import 3D. Scale it to `sizeStuds` from `Modelo.json`, anchor scenery, put tools inside a Tool with a `Handle`, and keep the embedded texture.
- **Animation job.** Run `Instalar.luau` in Edit: it builds the KeyframeSequence in `ServerStorage.AstroBlox.Animacoes` (and stores a temporary preview id in the `AstroBloxPreviewId` attribute). For Play and the live game the animation must be published: ask the user to right-click the KeyframeSequence → Save to Roblox (or publish from the Animation Editor), then put the ID in `Uso.luau` (a LocalScript for StarterCharacterScripts; one-shots play on E / ButtonX, loops start right away). Markers (`Hit`, `Footstep`…) fire `GetMarkerReachedSignal`.
- **Sound effects or music job.** `Sons.json` lists each sound or track with its files (main version first, `-2` is the second version), when it plays, loop and volume. Roblox only plays audio uploaded by the **account or group that owns the game**, and it limits audio uploads per month, so upload one version per sound: ask the user which one when there are two (they can listen on the `preview` page). Upload each chosen `.mp3` with the Roblox Studio MCP `open_cloud_invoke` (Assets API, `assetType` `Audio`, creator = the game's owner from `game.CreatorType`/`game.CreatorId`; see its `rbx-open-cloud-usage` skill and poll the operation for the asset ID). Tell the user what will be uploaded and to which account before you do it. Without Open Cloud, ask the user to bulk-import the files in the Asset Manager and paste the IDs. Fill `soundIds` in `Instalar.luau` and run it in Edit: it builds `SoundService.AstroBlox.<Name>` (a SoundGroup with one Sound per item; running it again replaces the same delivery). Check every Sound loads (`ContentProvider:PreloadAsync` with the Sound instances), then wire them where the events happen following `Uso.luau`: `SoundService:PlayLocalSound` in a LocalScript for UI and per-player sounds, a clone parented to a part for sounds in the world, and for music a LocalScript in `StarterPlayerScripts` that plays one track at a time. Ask before editing the user's existing scripts.
- **Thumbnail job.** Nothing to install in Studio: `capa_*.jpg` (1920×1080, under 3 MB) and `icone_*.png` (512×512) go to the Creator Hub, and the `-limpa` files are the same art without the title. Show the images and the steps of `COMO-INSTALAR.txt`: Creations → the game → Configurations → Places → the start place → Icon for the icon and Thumbnails for the covers, with 2-5 covers active on the Home Page tab so Roblox tests which one brings more players.
- **3D kit job.** Follow `Montagem.json`: import the GLBs (Blender or the Studio 3D Importer), apply the supplied textures, set pivots, add the WAV cues at the listed beats and mount the result.

Keep server triggers authoritative and visual playback on the client. Clean up tracks, sounds and connections on unequip, death and respawn. Never overwrite existing scene objects without asking.

## 5. Check before saying it is done

1. Start Play and look at the result from the front and from a three-quarter view, while idle and while moving.
2. Confirm textures loaded, the scale matches the character, the face stays readable and nothing is left behind after respawn.
3. Report what was installed (instance paths), how to trigger it, the credits spent (`astroblox_account`), anything still pending (for example, publishing an animation) and the numbered install tutorial from `install`.

## Errors

- "não está conectado" or "revogada": run `astroblox_login` again.
- "Saldo insuficiente": share the subscribe or top-up link from the message and stop.
- "O plano não segue o schema": fix the listed fields and quote again.
- Catalog empty or preset missing: offer an original generation instead.
