# Graph Report - Roblox-Ramen-game  (2026-12-07)

## Corpus Check
- 201 files · ~292,893 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 1 file(s) not represented in the graph (top: (none) 1)

## Summary
- 2326 nodes · 5821 edges · 156 communities (102 shown, 54 thin omitted)
- Extraction: 79% EXTRACTED · 21% INFERRED · 0% AMBIGUOUS · INFERRED: 1243 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `a22dd1a4`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- Screens/Build.luau
- Registry.food
- sim/client.lua
- services.lua
- Npc.luau
- Kit.box
- Services/Placement.luau
- Kit.new
- sys
- mock.lua
- Kit.cyl
- Controllers/Build.luau
- Street.luau
- Food.luau
- Services/Data.luau
- Piano tecnico — architettura e implementazione
- Bilanciamento — numeri, prezzi e sblocchi
- UI.luau
- 8. Progressione
- Sakura Ramen & Sushi Tycoon — Game Design Document
- Cards.card
- logic_spec.lua
- 5. Cucina
- Signal.luau
- 9. Costruzione e decorazione
- 10. Sistemi di gioco
- Formulas.luau
- Camera.luau
- 4. Rifornimento: tablet, consegne, magazzino, mensole
- 2. Il mondo
- 3. Ciclo di gioco
- 6. Clienti
- HUD.luau
- Net/init.luau
- Sakura Ramen & Sushi Tycoon — istruzioni per Claude
- shared_locale
- Events.luau
- Ramen Shop – Piano di rilancio completo
- script_parent_parent_core
- World.luau
- Services/Plots.luau
- Windows.luau
- Scene.luau
- env.lua
- People.luau
- gui.lua
- Celebrate.levelUp
- props
- preview.py
- Services/Customers.luau
- check_luau.py
- build_place.py
- Kitchen.luau
- sim.py
- progression.lua
- Appliance.luau
- Meta.luau
- Neighbours.luau
- ui_preview.py
- Controllers/Interaction.luau
- Controllers/Tutorial.luau
- boot.lua
- Controllers/Data.luau
- Progression.luau
- RamenYa.luau
- Furniture.luau
- UI/Kit.luau
- Hints.luau
- Cooking.luau
- Economy.luau
- 10. Interfaccia
- Net.notify
- Placement.validate
- Day.luau
- typeof
- task.delay
- Seating.luau
- check_roblox_api.py
- Locale/init.luau
- Sim.waitFor
- Screens/Franchise.luau
- Services/Analytics.luau
- Guide.luau
- WorldUI.luau
- Sakura Ramen & Sushi Tycoon (titolo provvisorio)
- Color.hex
- Logic/Shop.luau
- RateLimit.luau
- sign.lua
- runLocal
- task.wait
- Geometry.compute
- Walls.luau
- Asset da procurare — modelli, icone e suoni
- shared_config_ingredients
- Services/Signs.luau
- shared_logic_formulas
- 5. Catalogo oggetti piazzabili
- Leaderboard.luau
- Services/Interaction.luau
- FirstPerson.luau
- TableUtil.deepCopy
- 7. Salvataggi
- floors.lua
- Ambience.compute
- 3. Ricette
- methods.RemoveTag
- methods.GetTags

## God Nodes (most connected - your core abstractions)
1. `Kit.box()` - 109 edges
2. `Kit.cyl()` - 65 edges
3. `nc()` - 55 edges
4. `Color.hex()` - 53 edges
5. `Kit.new()` - 52 edges
6. `Kit.blob()` - 39 edges
7. `Scene.shell()` - 37 edges
8. `Kit.part()` - 35 edges
9. `add()` - 33 edges
10. `Kit.label()` - 33 edges

## Surprising Connections (you probably didn't know these)
- `Preparazione a pressioni` --references--> `pay()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/server/Services/Customers.luau
- `Regole` --references--> `clearWindows()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/server/Services/Data.luau
- `8. Costruzione del mondo` --references--> `deliver()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/server/Services/Supply.luau
- `9. Modelli procedurali e grafica` --references--> `withShape()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/shared/Models/Kit.luau
- `Giornata ed economia` --references--> `finish()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/server/Services/Day.luau

## Import Cycles
- None detected.

## Communities (156 total, 54 thin omitted)

### Community 0 - "Screens/Build.luau"
Cohesion: 0.20
Nodes (6): itemLocked(), renderTabs(), Screen.open(), Screen.refresh(), selectedEntry(), visibleItem()

### Community 1 - "Registry.food"
Cohesion: 0.07
Nodes (55): source(), strip(), Thumbs.add(), Thumbs.enabled(), Thumbs.later(), animateTruck(), autoRestockPlot(), boxModel() (+47 more)

### Community 2 - "sim/client.lua"
Cohesion: 0.04
Nodes (15): camBasis(), casDispatch(), cm.Camera.ScreenPointToRay(), cm.Camera.ViewportPointToRay(), cm.Camera.WorldToScreenPoint(), cm.Camera.WorldToViewportPoint(), cm.RunService.IsClient(), cm.RunService.IsServer() (+7 more)

### Community 3 - "services.lua"
Cohesion: 0.02
Nodes (17): methods.HasTag(), cm.AnalyticsService.LogCustomEvent(), cm.AnalyticsService.LogFunnelStepEvent(), cm.AnalyticsService.LogOnboardingFunnelStepEvent(), cm.AnalyticsService.LogProgressionEvent(), cm.CollectionService.HasTag(), cm.DataStoreService.GetDataStore(), cm.DataStoreService.GetGlobalDataStore() (+9 more)

### Community 4 - "Npc.luau"
Cohesion: 0.16
Nodes (12): describe(), loadAnims(), moveTo(), Npc.acquireCustomer(), Npc.create(), Npc.release(), Npc.sit(), Npc.spawn() (+4 more)

### Community 5 - "Kit.box"
Cohesion: 0.13
Nodes (34): hex(), B.doorFrame(), B.eave(), B.entranceDetail(), B.entranceNoren(), B.facadeDetail(), B.floorSkin(), B.glazing() (+26 more)

### Community 6 - "Services/Placement.luau"
Cohesion: 0.18
Nodes (22): Net.fxTo(), buildPlot(), canAfford(), changed(), checkVetoes(), children(), despawn(), findEntry() (+14 more)

### Community 7 - "Kit.new"
Cohesion: 0.19
Nodes (39): FirstPerson.Init(), Hints.Init(), stepText(), Tutorial.Init(), placeHolder(), UI.popup(), UI.toast(), paintSigns() (+31 more)

### Community 8 - "sys"
Cohesion: 0.21
Nodes (5): load_names(), lua_list(), main(), main(), read_module()

### Community 9 - "mock.lua"
Cohesion: 0.07
Nodes (19): CF.Inverse(), CF.Lerp(), children(), methods.ClearAllChildren(), methods.Destroy(), methods.FindFirstChild(), methods.FindFirstChildOfClass(), methods.FindFirstChildWhichIsA() (+11 more)

### Community 10 - "Kit.cyl"
Cohesion: 0.27
Nodes (19): bonsai(), chochin(), foliage(), frame(), lanternString(), maneki(), neon(), noren() (+11 more)

### Community 11 - "Controllers/Build.luau"
Cohesion: 0.10
Nodes (41): Build.cancel(), Build.cycleGrid(), Build.enter(), Build.exit(), Build.geometry(), Build.Init(), Build.place(), Build.removeSelected() (+33 more)

### Community 12 - "Street.luau"
Cohesion: 0.14
Nodes (37): acUnit(), aframe(), balcony(), lp(), NC(), rng(), S.bicycle(), S.bins() (+29 more)

### Community 13 - "Food.luau"
Cohesion: 0.13
Nodes (68): shisa(), baran(), blobAt(), box(), boxContents(), boxLabel(), c(), cabbage() (+60 more)

### Community 14 - "Services/Data.luau"
Cohesion: 0.14
Nodes (23): acquire(), Data.Init(), Data.isLoaded(), Data.newProfile(), Data.reset(), Data.save(), Data.saveNow(), Data.snapshot() (+15 more)

### Community 15 - "Piano tecnico — architettura e implementazione"
Cohesion: 0.12
Nodes (16): 11. Costruzione e griglia, 13. Rete e sicurezza, 15. Test e controlli, 16. Ordine di implementazione, 17. Rischi tecnici, 1. Strumenti e flusso di lavoro, 2. Struttura del progetto, 3. Configurazione (dati) (+8 more)

### Community 16 - "Bilanciamento — numeri, prezzi e sblocchi"
Cohesion: 0.12
Nodes (16): 10. Ricompense e meta, 11. Monetizzazione (valori predefiniti, prezzi in Robux da decidere), 1. Formule principali, 2. Ingredienti (scatole del fornitore), 4. Licenze, 6. Miglioramenti, 7. Personale, 8.1 Ristrutturazioni (estetiche, `reno` in `Config/Expansions.luau`) (+8 more)

### Community 17 - "UI.luau"
Cohesion: 0.25
Nodes (13): measure(), UI.blockTouch(), UI.close(), UI.Init(), UI.isTouch(), UI.open(), UI.refreshAll(), UI.register() (+5 more)

### Community 18 - "8. Progressione"
Cohesion: 0.15
Nodes (13): 8.10 Eventi stagionali, 8.1 Valute, 8.2 Livello del ristorante (XP), 8.3 Licenze, 8.4 Miglioramenti (upgrade), 8.5 bis Cartelli "in vendita", 8.5 Espansioni, 8.6 Personale (automazione) (+5 more)

### Community 19 - "Sakura Ramen & Sushi Tycoon — Game Design Document"
Cohesion: 0.20
Nodes (10): 0. Decisioni già prese, 11. Grafica e atmosfera, 12. Monetizzazione (predisposta), 13. Priorità di realizzazione, 14. Da decidere più avanti (non blocca lo sviluppo), 1. Visione, 7. Menu e prezzi, Durata prevista (+2 more)

### Community 20 - "Cards.card"
Cohesion: 0.21
Nodes (16): Cards.card(), Cards.effectText(), Cards.fill(), Cards.needText(), Cards.pips(), Cards.section(), Cards.size(), Cards.tabs() (+8 more)

### Community 21 - "logic_spec.lua"
Cohesion: 0.13
Nodes (7): BUILD.book(), isUnlocked(), licenseOf(), cartForMenu(), lowForMenu(), stock(), unlocked()

### Community 22 - "5. Cucina"
Cohesion: 0.22
Nodes (9): 5.1 bis La postazione fa da sola, 5.1 Ordini, 5.1 ter Noodles perfetti (facoltativo), 5.2 Preparare il sushi (postazione sushi / tagliere), 5.3 Preparare il ramen (postazione ramen), 5.4 Altre postazioni (sbloccate con licenze), 5.5 Velocità e freschezza, 5.6 Servire, pagare, pulire (+1 more)

### Community 24 - "Signal.luau"
Cohesion: 0.38
Nodes (3): Signal:Connect(), Signal:Once(), Signal:Wait()

### Community 25 - "9. Costruzione e decorazione"
Cohesion: 0.29
Nodes (7): 9.1 Modalità costruzione, 9.2 Tipi di piazzamento, 9.3 Regole di validità, 9.4 Pavimenti e pareti, 9.5 Ambiente, 9.6 L'insegna del ristorante, 9. Costruzione e decorazione

### Community 26 - "10. Sistemi di gioco"
Cohesion: 0.33
Nodes (6): 10. Sistemi di gioco, Clienti (macchina a stati), Giornata ed economia, Interazione, Personale (bacheca dei compiti), Preparazione a pressioni

### Community 27 - "Formulas.luau"
Cohesion: 0.11
Nodes (23): bumpCombo(), pay(), Service.serve(), applyProduct(), Progression.addXp(), Progression.priceOf(), train(), Formulas.addXp() (+15 more)

### Community 28 - "Camera.luau"
Cohesion: 0.23
Nodes (20): Camera.apply(), Camera.applyRoofs(), Camera.currentFloor(), Camera.isFirstPerson(), Camera.isIndoors(), Camera.mode(), Camera.scaleTurn(), Camera.setBuildView() (+12 more)

### Community 29 - "4. Rifornimento: tablet, consegne, magazzino, mensole"
Cohesion: 0.40
Nodes (5): 4.1 Tablet ordini (Fornitore), 4.2 Consegna, 4.3 Dal magazzino alle mensole, 4.4 Preparazioni di base, 4. Rifornimento: tablet, consegne, magazzino, mensole

### Community 30 - "2. Il mondo"
Cohesion: 0.50
Nodes (4): 2.1 Struttura delle sessioni (una strada, quattro ristoranti), 2.2 La strada (yokochō), 2.3 Il ristorante iniziale, 2. Il mondo

### Community 31 - "3. Ciclo di gioco"
Cohesion: 0.50
Nodes (4): 3.1 Il ciclo principale (loop), 3.2 La giornata, 3.3 Interazione: un'azione = un pulsante, 3. Ciclo di gioco

### Community 32 - "6. Clienti"
Cohesion: 0.50
Nodes (4): 6.1 Comportamento, 6.2 Tipi di cliente, 6.3 Valutazione del ristorante, 6. Clienti

### Community 33 - "HUD.luau"
Cohesion: 0.14
Nodes (29): Kit.bar(), Kit.clear(), Kit.press(), Kit.sheen(), ambienceText(), clockText(), cornerButton(), fitting() (+21 more)

### Community 34 - "Net/init.luau"
Cohesion: 0.83
Nodes (3): getFolder(), Net.event(), Net.func()

### Community 36 - "shared_locale"
Cohesion: 0.11
Nodes (9): screen.claimable(), screen.ready(), state(), today(), launch(), Phone.open(), go(), hex() (+1 more)

### Community 39 - "Ramen Shop – Piano di rilancio completo"
Cohesion: 0.11
Nodes (17): 10. Tutorial, 11. Monetizzazione, 12. Regole tecniche per Claude Code, 13. Fasi di lavoro (in ordine), 1. Obiettivo, 2. Problemi attuali (da risolvere), 3. Giochi di riferimento (prendere i principi, non copiare la grafica), 4. Stile visivo: COLORI ACCESI (+9 more)

### Community 48 - "script_parent_parent_core"
Cohesion: 0.22
Nodes (3): titleOf(), Pointer:step(), shown()

### Community 49 - "World.luau"
Cohesion: 0.13
Nodes (23): 14. Prestazioni, overflowSlots(), buildEmptyLot(), buildStreet(), folder(), quiet(), World.clear(), World.ctx() (+15 more)

### Community 50 - "Services/Plots.luau"
Cohesion: 0.18
Nodes (24): claim(), dedupe(), friends(), Plots.at(), Plots.canBuild(), Plots.canWork(), Plots.data(), Plots.fire() (+16 more)

### Community 61 - "Windows.luau"
Cohesion: 0.27
Nodes (11): clearWindows(), point(), rectOnWall(), roomSide(), split(), subtract(), Windows.box(), Windows.compute() (+3 more)

### Community 64 - "Scene.luau"
Cohesion: 0.08
Nodes (8): World.surfaceOf(), Footprint.subtractRect(), floorY(), holesFor(), indoorAt(), Scene.surfaceOf(), subtractAll(), zoneAt()

### Community 65 - "env.lua"
Cohesion: 0.05
Nodes (45): ancestors(), attrSignal(), bounds(), className(), cloneTree(), eventOf(), inGame(), kids() (+37 more)

### Community 66 - "People.luau"
Cohesion: 0.18
Nodes (40): apply(), Avatar.heightOf(), Avatar.normalize(), Avatar.Start(), add(), apron(), backpack(), ball() (+32 more)

### Community 67 - "gui.lua"
Cohesion: 0.16
Nodes (41): isA(), alignOffset(), automatic(), baseSize(), charWidth(), cls(), colorStops(), constrain() (+33 more)

### Community 69 - "Celebrate.levelUp"
Cohesion: 0.44
Nodes (7): Celebrate.close(), Celebrate.confetti(), Celebrate.levelUp(), Celebrate.unlocksAt(), edgeGlow(), rays(), Kit.accent()

### Community 70 - "props"
Cohesion: 0.07
Nodes (33): defaultsFor(), newInstance(), applyDescription(), cm.BindableFunction.Invoke(), cm.DataModel.GetService(), cm.Humanoid.AddAccessory(), cm.Humanoid.ChangeState(), cm.Humanoid.GetAccessories() (+25 more)

### Community 71 - "preview.py"
Cohesion: 0.13
Nodes (11): clip_near(), list_dir(), luau_to_lua(), main(), part_faces(), read_module(), render(), render_eye() (+3 more)

### Community 72 - "Services/Customers.luau"
Cohesion: 0.11
Nodes (30): chooseOrder(), countOf(), dirtyNear(), dishKind(), eat(), entrance(), floorPos(), leaveDirty() (+22 more)

### Community 73 - "check_luau.py"
Cohesion: 0.13
Nodes (13): build_tree(), add_path(), walk(), check_blocks(), check_locale(), check_requires(), check_scopes(), load_locale() (+5 more)

### Community 74 - "build_place.py"
Cohesion: 0.32
Nodes (8): cdata(), from_fs(), from_node(), item(), main(), prop_xml(), ref(), script_class()

### Community 75 - "Kitchen.luau"
Cohesion: 0.32
Nodes (17): backsplash(), bowlStack(), brothPot(), cabinet(), fittedBase(), hood(), knobs(), nc() (+9 more)

### Community 76 - "sim.py"
Cohesion: 0.16
Nodes (12): luau_to_lua(), main(), make_runtime(), read(), project_entries(), run(), run_scenario(), main() (+4 more)

### Community 77 - "progression.lua"
Cohesion: 0.21
Nodes (21): buy(), claim(), clearDirty(), cook(), free(), furnish(), goTo(), hands() (+13 more)

### Community 78 - "Appliance.luau"
Cohesion: 0.05
Nodes (93): Ambient.Start(), offset(), track(), Appliance.addDirtyToSink(), Appliance.hasBroth(), Appliance.hasRice(), Appliance.hold(), Appliance.Init() (+85 more)

### Community 79 - "Meta.luau"
Cohesion: 0.26
Nodes (13): checkAchievements(), claimAchievement(), claimDaily(), claimQuest(), computeOffline(), dayIndex(), daySeconds(), ensureQuests() (+5 more)

### Community 80 - "Neighbours.luau"
Cohesion: 0.33
Nodes (6): apply(), hereX(), Neighbours.step(), setNpc(), setPlot(), setting()

### Community 81 - "ui_preview.py"
Cohesion: 0.12
Nodes (21): backdrop(), Canvas, cmap(), draw_element(), draw_text(), emoji_image(), fill_image(), font() (+13 more)

### Community 82 - "Controllers/Interaction.luau"
Cohesion: 0.09
Nodes (30): actionText(), aimingCenter(), castAt(), findTarget(), handsKind(), hrp(), inRange(), Interaction.highlightRecipe() (+22 more)

### Community 83 - "Controllers/Tutorial.luau"
Cohesion: 0.14
Nodes (17): 12. Interfaccia e lingue, advance(), finish(), hide(), hudHands(), offerDaily(), orderStation(), paintDots() (+9 more)

### Community 84 - "boot.lua"
Cohesion: 0.20
Nodes (16): child(), joinArgs(), nodeAt(), print(), props(), relPath(), require(), runScript() (+8 more)

### Community 86 - "Controllers/Data.luau"
Cohesion: 0.11
Nodes (29): Data.applyLanguage(), Data.canBuild(), Data.Init(), Data.isMine(), Data.m(), Data.plotAttr(), Data.plotFolder(), Data.plotId() (+21 more)

### Community 91 - "Progression.luau"
Cohesion: 0.22
Nodes (16): Net.notify(), Placement.revalidate(), buyAd(), buyExpansion(), buyLicense(), buyUpgrade(), payer(), Progression.addMastery() (+8 more)

### Community 92 - "RamenYa.luau"
Cohesion: 0.26
Nodes (9): banner(), bowlArt(), high(), label(), nc(), pendant(), point(), posterRow() (+1 more)

### Community 93 - "Furniture.luau"
Cohesion: 0.38
Nodes (13): chair(), condiments(), counter(), cushion(), ledgeProps(), nc(), placeSetting(), point() (+5 more)

### Community 94 - "UI/Kit.luau"
Cohesion: 0.27
Nodes (15): applyScale(), factorSet(), factorTo(), fitWindow(), Kit.attention(), Kit.badge(), Kit.fitWindows(), Kit.hop() (+7 more)

### Community 95 - "Hints.luau"
Cohesion: 0.21
Nodes (9): Data.role(), aim(), badgeOn(), close(), dockButton(), Hints.Start(), open(), seen() (+1 more)

### Community 96 - "Cooking.luau"
Cohesion: 0.16
Nodes (20): broadcast(), Cooking.addTicket(), Cooking.clearTickets(), Cooking.Init(), Cooking.isRecipeInProgress(), Cooking.maxTickets(), Cooking.readyDishes(), Cooking.removeTicket() (+12 more)

### Community 97 - "Economy.luau"
Cohesion: 0.18
Nodes (17): Data.changed(), Data.get(), drawJars(), Economy.add(), Economy.boostActive(), Economy.charge(), Economy.collectTips(), Economy.ledgerOf() (+9 more)

### Community 98 - "10. Interfaccia"
Cohesion: 0.40
Nodes (5): 10. Interfaccia, Guida dell'ordine, Oggetti in mano, Telecamera e comandi, Tutorial

### Community 99 - "Net.notify"
Cohesion: 0.17
Nodes (9): open(), Service.check(), Net.fire(), Net.fireAll(), Net.fx(), Net.notifyAll(), Net.num(), Net.str() (+1 more)

### Community 100 - "Placement.validate"
Cohesion: 0.19
Nodes (21): zoneHere(), Placement.near(), Footprint.axes(), Footprint.bounds(), Footprint.corners(), Footprint.insideRects(), Footprint.new(), Footprint.overlaps() (+13 more)

### Community 101 - "Day.luau"
Cohesion: 0.12
Nodes (20): color3(), LightingC.apply(), LightingC.Init(), LightingC.Start(), setAll(), track(), Day.broadcast(), Day.Init() (+12 more)

### Community 102 - "typeof"
Cohesion: 0.29
Nodes (7): fireIf(), methods.SetAttribute(), typeof(), checkStorable(), cm.AnalyticsService.LogEconomyEvent(), cm.Player.SetAttribute(), encode()

### Community 103 - "task.delay"
Cohesion: 0.10
Nodes (23): Sim.runScenario(), toClient(), hpop(), hpush(), less(), methods.FindFirstChild(), methods.FindFirstDescendant(), methods.WaitForChild() (+15 more)

### Community 104 - "Seating.luau"
Cohesion: 0.14
Nodes (13): busy(), closestPoint(), free(), gap(), Seating.benchSpot(), Seating.find(), Seating.freeBench(), Seating.freeCount() (+5 more)

### Community 105 - "check_roblox_api.py"
Cohesion: 0.22
Nodes (6): defined(), main(), load(), main(), members(), table_keys()

### Community 106 - "Locale/init.luau"
Cohesion: 0.24
Nodes (7): deviceKey(), Locale.has(), Locale.name(), Locale.resolve(), Locale.tFor(), translate(), Format.decimal()

### Community 107 - "Sim.waitFor"
Cohesion: 0.16
Nodes (12): Sim.waitFor(), hiddenShare(), inside(), join(), join(), goTo(), heard(), join() (+4 more)

### Community 109 - "Screens/Franchise.luau"
Cohesion: 0.47
Nodes (4): Data.restaurant(), nextCityOf(), requirements(), screen.ready()

### Community 110 - "Services/Analytics.luau"
Cohesion: 0.38
Nodes (9): Analytics.levelUp(), Analytics.sakura(), Analytics.sink(), Analytics.source(), Analytics.Start(), Analytics.step(), flush(), isPlayer() (+1 more)

### Community 115 - "Guide.luau"
Cohesion: 0.24
Nodes (14): clearMarks(), distance(), Guide.close(), Guide.hide(), Guide.open(), Guide.refresh(), Guide.show(), hands() (+6 more)

### Community 116 - "WorldUI.luau"
Cohesion: 0.21
Nodes (13): icons(), make(), makeCustomer(), outline(), paintRankings(), rankingGui(), rankLabel(), rankRow() (+5 more)

### Community 117 - "Sakura Ramen & Sushi Tycoon (titolo provvisorio)"
Cohesion: 0.20
Nodes (10): Anteprima dei modelli (senza Studio), Anteprima dell'interfaccia (senza Studio), Aprire il gioco in Roblox Studio, Controlli, Documenti, Pubblicare il gioco su Roblox, Robux, suoni, modelli, Sakura Ramen & Sushi Tycoon (titolo provvisorio) (+2 more)

### Community 118 - "Color.hex"
Cohesion: 0.08
Nodes (48): 5. Controller del client, runTrain(), ambienceLoop(), applyGroups(), Audio.attachTrain(), Audio.play(), Audio.Start(), Audio.step() (+40 more)

### Community 119 - "Logic/Shop.luau"
Cohesion: 0.47
Nodes (9): finish(), level(), Shop.ad(), Shop.buyable(), Shop.expansion(), Shop.hire(), Shop.license(), Shop.staffSlots() (+1 more)

### Community 120 - "RateLimit.luau"
Cohesion: 0.25
Nodes (5): Net.invoke(), Net.on(), Progression.Init(), Rewards.Init(), RateLimit.new()

### Community 123 - "runLocal"
Cohesion: 0.53
Nodes (6): clientRequire(), envFor(), props(), relPath(), runLocal(), Sim.startClient()

### Community 125 - "task.wait"
Cohesion: 0.14
Nodes (11): buttonOf(), Sim.click(), Sim.trigger(), task.wait(), use(), goTo(), goTo(), use() (+3 more)

### Community 126 - "Geometry.compute"
Cohesion: 0.29
Nodes (3): Geometry.compute(), Geometry.stairs(), Pathgrid.check()

### Community 127 - "Walls.luau"
Cohesion: 0.39
Nodes (8): Placement.wallSpot(), cut(), floorCells(), key(), merge(), Walls.along(), Walls.compute(), Walls.distance()

### Community 132 - "Asset da procurare — modelli, icone e suoni"
Cohesion: 0.25
Nodes (7): Asset da procurare — modelli, icone e suoni, Come si sostituisce un modello, Icone dell'interfaccia, Piatti, Priorità, Stile, Suoni e musica

### Community 133 - "shared_config_ingredients"
Cohesion: 0.15
Nodes (11): claimedSet(), elapsed(), nextGift(), screen.tick(), allowed(), Dev.Init(), Dev.Start(), run() (+3 more)

### Community 134 - "Services/Signs.luau"
Cohesion: 0.39
Nodes (5): refilter(), Service.clean(), Service.filter(), Service.Init(), Service.set()

### Community 138 - "shared_logic_formulas"
Cohesion: 0.36
Nodes (5): grantPass(), Monetization.has(), Monetization.Init(), Monetization.yenMultiplier(), passCfg()

### Community 140 - "5. Catalogo oggetti piazzabili"
Cohesion: 0.29
Nodes (7): 5.1 Sedute, tavoli e bancone, 5.2 Cucina e magazzino, 5.3 Decorazioni, 5.4 Pavimenti e pareti (per zona), 5.5 Livelli di ambiente, 5. Catalogo oggetti piazzabili, Pacchetto Ramen-ya (ispirato ai banconi dei ramen-ya veri)

### Community 143 - "Leaderboard.luau"
Cohesion: 0.53
Nodes (5): fetch(), Leaderboard.Init(), Leaderboard.Start(), nameOf(), submit()

### Community 144 - "Services/Interaction.luau"
Cohesion: 0.60
Nodes (3): Interaction.Init(), sizeMargin(), targetPosition()

### Community 145 - "FirstPerson.luau"
Cohesion: 0.11
Nodes (24): active(), clearViews(), FirstPerson.cursorFree(), FirstPerson.Start(), setHeldLabels(), shortcut(), supplierKey(), syncViews() (+16 more)

### Community 146 - "TableUtil.deepCopy"
Cohesion: 0.50
Nodes (4): TableUtil.count(), TableUtil.deepCopy(), TableUtil.reconcile(), TableUtil.shuffle()

### Community 147 - "7. Salvataggi"
Cohesion: 0.50
Nodes (4): 7. Salvataggi, Regole, Replica al client, Schema (versione 1)

### Community 148 - "floors.lua"
Cohesion: 0.60
Nodes (3): railAt(), steps(), tagged()

### Community 150 - "3. Ricette"
Cohesion: 0.67
Nodes (3): 3. Ricette, Ciotole rare (`GameConfig.RareBowls`, Fase 4 del rilancio), Maestria (per ricetta)

## Knowledge Gaps
- **54 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Piano tecnico — architettura e implementazione` connect `Piano tecnico — architettura e implementazione` to `World.luau`, `Controllers/Tutorial.luau`, `7. Salvataggi`, `Color.hex`, `README.md`, `10. Sistemi di gioco`?**
  _High betweenness centrality (0.070) - this node is a cross-community bridge._
- **Are the 104 inferred relationships involving `Kit.box()` (e.g. with `makeScene()` and `B.doorFrame()`) actually correct?**
  _`Kit.box()` has 104 INFERRED edges - model-reasoned connections that need verification._
- **Should `Registry.food` be split into smaller, more focused modules?**
  _Cohesion score 0.07307692307692308 - nodes in this community are weakly interconnected._
- **Why does `Sakura Ramen & Sushi Tycoon — Game Design Document` connect `Sakura Ramen & Sushi Tycoon — Game Design Document` to `6. Clienti`, `10. Interfaccia`, `8. Progressione`, `5. Cucina`, `9. Costruzione e decorazione`, `README.md`, `4. Rifornimento: tablet, consegne, magazzino, mensole`, `2. Il mondo`, `3. Ciclo di gioco`?**
  _High betweenness centrality (0.034) - this node is a cross-community bridge._
- **Are the 62 inferred relationships involving `Kit.cyl()` (e.g. with `makeScene()` and `B.entranceDetail()`) actually correct?**
  _`Kit.cyl()` has 62 INFERRED edges - model-reasoned connections that need verification._
- **Should `sim/client.lua` be split into smaller, more focused modules?**
  _Cohesion score 0.03571428571428571 - nodes in this community are weakly interconnected._
- **Why does `12. Interfaccia e lingue` connect `Controllers/Tutorial.luau` to `Appliance.luau`, `Piano tecnico — architettura e implementazione`?**
  _High betweenness centrality (0.022) - this node is a cross-community bridge._