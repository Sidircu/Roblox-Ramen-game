# Graph Report - Roblox-Ramen-game  (2026-12-08)

## Corpus Check
- 208 files · ~314,959 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 1 file(s) not represented in the graph (top: (none) 1)

## Summary
- 2433 nodes · 6077 edges · 160 communities (103 shown, 57 thin omitted)
- Extraction: 79% EXTRACTED · 21% INFERRED · 0% AMBIGUOUS · INFERRED: 1280 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `01f8981e`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- props
- Supply.luau
- sim/client.lua
- services.lua
- run
- Kit.box
- Services/Placement.luau
- Kit.new
- sys
- mock.lua
- Services/Rewards.luau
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
- shared_config_recipes
- 5. Cucina
- Signal.luau
- 9. Costruzione e decorazione
- 10. Sistemi di gioco
- Formulas.luau
- HUD.create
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
- Locale/init.luau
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
- task.wait
- Appliance.luau
- Meta.luau
- Sakura Ramen & Sushi Tycoon (titolo provvisorio)
- ui_preview.py
- Controllers/Interaction.luau
- Controllers/Tutorial.luau
- boot.lua
- Controllers/Data.luau
- Progression.luau
- RamenYa.luau
- Furniture.luau
- Kit.popIn
- Neighbours.luau
- Cooking.luau
- Economy.luau
- 10. Interfaccia
- Net.luau
- Placement.validate
- Day.luau
- typeof
- task.delay
- Seating.luau
- check_roblox_api.py
- Asset da procurare — modelli, icone e suoni
- Locale.get
- 5. Catalogo oggetti piazzabili
- Services/Analytics.luau
- Guide.luau
- WorldUI.luau
- Logic/Missions.luau
- Color.hex
- Logic/Shop.luau
- TimedEvents.luau
- Gifts.luau
- runLocal
- Sim.click
- ShelfTags.luau
- Walls.luau
- TableUtil.deepCopy
- logic_spec.lua
- Services/Signs.luau
- shared_logic_formulas
- camBasis
- Leaderboard.luau
- script_parent_parent_core
- Camera.luau
- copyArgs
- floors.lua
- Ambience.compute
- Sim.press
- fromClient
- Services/Interaction.luau
- neighbours.lua

## God Nodes (most connected - your core abstractions)
1. `Kit.box()` - 110 edges
2. `Kit.cyl()` - 66 edges
3. `nc()` - 55 edges
4. `Color.hex()` - 54 edges
5. `Kit.new()` - 53 edges
6. `Kit.blob()` - 40 edges
7. `Scene.shell()` - 38 edges
8. `Kit.part()` - 36 edges
9. `add()` - 34 edges
10. `Kit.label()` - 33 edges

## Surprising Connections (you probably didn't know these)
- `9. Modelli procedurali e grafica` --references--> `withShape()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/shared/Models/Kit.luau
- `8. Costruzione del mondo` --references--> `deliver()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/server/Services/Supply.luau
- `Preparazione a pressioni` --references--> `pay()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/server/Services/Customers.luau
- `14. Prestazioni` --references--> `quiet()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/server/Services/World.luau
- `Regole` --references--> `clearWindows()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/server/Services/Data.luau

## Import Cycles
- None detected.

## Communities (160 total, 57 thin omitted)

### Community 0 - "props"
Cohesion: 0.13
Nodes (22): cloneTree(), fireIf(), inGame(), kids(), methods.AddTag(), methods.ClearAllChildren(), methods.Clone(), methods.Destroy() (+14 more)

### Community 1 - "Supply.luau"
Cohesion: 0.10
Nodes (48): Service.availableMenu(), animateTruck(), autoRestockPlot(), boxModel(), cellFloor(), chooseSlot(), deliver(), deliveryLoop() (+40 more)

### Community 3 - "services.lua"
Cohesion: 0.02
Nodes (17): cm.AnalyticsService.LogCustomEvent(), cm.AnalyticsService.LogFunnelStepEvent(), cm.AnalyticsService.LogOnboardingFunnelStepEvent(), cm.AnalyticsService.LogProgressionEvent(), cm.DataStoreService.GetDataStore(), cm.DataStoreService.GetGlobalDataStore(), cm.DataStoreService.GetOrderedDataStore(), cm.Humanoid.GetAccessories() (+9 more)

### Community 4 - "run"
Cohesion: 0.17
Nodes (17): dishKind(), eat(), entrance(), floorPos(), leaveRestaurant(), patienceTick(), run(), setOrder() (+9 more)

### Community 5 - "Kit.box"
Cohesion: 0.12
Nodes (35): B.doorFrame(), B.eave(), B.entranceDetail(), B.entranceNoren(), B.facadeDetail(), B.floorSkin(), B.glazing(), B.ledSign() (+27 more)

### Community 6 - "Services/Placement.luau"
Cohesion: 0.18
Nodes (27): Net.fire(), Net.fxTo(), Net.notify(), buildPlot(), canAfford(), changed(), checkVetoes(), children() (+19 more)

### Community 7 - "Kit.new"
Cohesion: 0.24
Nodes (35): FirstPerson.Init(), Hints.Init(), Tutorial.Init(), UI.toast(), Cards.money(), hex(), Kit.badge(), Kit.button() (+27 more)

### Community 8 - "sys"
Cohesion: 0.21
Nodes (5): load_names(), lua_list(), main(), main(), read_module()

### Community 9 - "mock.lua"
Cohesion: 0.07
Nodes (19): CF.Inverse(), CF.Lerp(), children(), methods.ClearAllChildren(), methods.Destroy(), methods.FindFirstChild(), methods.FindFirstChildOfClass(), methods.FindFirstChildWhichIsA() (+11 more)

### Community 10 - "Services/Rewards.luau"
Cohesion: 0.15
Nodes (12): Net.invoke(), Net.on(), Progression.Init(), claimGift(), grant(), leaderstats(), onPlayer(), publishClaimed() (+4 more)

### Community 11 - "Controllers/Build.luau"
Cohesion: 0.11
Nodes (41): Build.cancel(), Build.cycleGrid(), Build.enter(), Build.exit(), Build.geometry(), Build.Init(), Build.place(), Build.removeSelected() (+33 more)

### Community 12 - "Street.luau"
Cohesion: 0.11
Nodes (59): makeScene(), bonsai(), chochin(), foliage(), frame(), lanternString(), maneki(), neon() (+51 more)

### Community 13 - "Food.luau"
Cohesion: 0.14
Nodes (65): baran(), blobAt(), box(), boxContents(), boxLabel(), c(), cabbage(), chashuSlice() (+57 more)

### Community 14 - "Services/Data.luau"
Cohesion: 0.18
Nodes (20): acquire(), Data.Init(), Data.isLoaded(), Data.newProfile(), Data.reset(), Data.save(), Data.saveNow(), Data.snapshot() (+12 more)

### Community 15 - "Piano tecnico — architettura e implementazione"
Cohesion: 0.11
Nodes (19): 11. Costruzione e griglia, 13. Rete e sicurezza, 14. Prestazioni, 15. Test e controlli, 16. Ordine di implementazione, 17. Rischi tecnici, 1. Strumenti e flusso di lavoro, 2. Struttura del progetto (+11 more)

### Community 16 - "Bilanciamento — numeri, prezzi e sblocchi"
Cohesion: 0.11
Nodes (19): 10. Ricompense e meta, 11. Monetizzazione (valori predefiniti, prezzi in Robux da decidere), 1. Formule principali, 2. Ingredienti (scatole del fornitore), 3. Ricette, 4. Licenze, 6. Miglioramenti, 7. Personale (+11 more)

### Community 17 - "UI.luau"
Cohesion: 0.18
Nodes (17): measure(), placeHolder(), UI.blockTouch(), UI.close(), UI.Init(), UI.isTouch(), UI.open(), UI.popup() (+9 more)

### Community 18 - "8. Progressione"
Cohesion: 0.14
Nodes (14): 8.10 Eventi stagionali, 8.1 Valute, 8.2 Livello del ristorante (XP), 8.3 Licenze, 8.4 Miglioramenti (upgrade), 8.5 bis Cartelli "in vendita", 8.5 Espansioni, 8.6 Personale (automazione) (+6 more)

### Community 19 - "Sakura Ramen & Sushi Tycoon — Game Design Document"
Cohesion: 0.20
Nodes (10): 0. Decisioni già prese, 11. Grafica e atmosfera, 12. Monetizzazione (predisposta), 13. Priorità di realizzazione, 14. Da decidere più avanti (non blocca lo sviluppo), 1. Visione, 7. Menu e prezzi, Durata prevista (+2 more)

### Community 20 - "Cards.card"
Cohesion: 0.21
Nodes (16): Cards.card(), Cards.effectText(), Cards.fill(), Cards.needText(), Cards.pips(), Cards.section(), Cards.size(), Cards.tabs() (+8 more)

### Community 21 - "shared_config_recipes"
Cohesion: 0.43
Nodes (4): cartForMenu(), lowForMenu(), stock(), unlocked()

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
Cohesion: 0.15
Nodes (19): chooseOrder(), Progression.addMastery(), Progression.addXp(), Progression.priceOf(), Formulas.addXp(), Formulas.demandFactor(), Formulas.dishPrice(), Formulas.incomeMultiplier() (+11 more)

### Community 28 - "HUD.create"
Cohesion: 0.35
Nodes (16): Kit.bar(), Kit.clear(), Kit.press(), Kit.sheen(), cornerButton(), fitting(), HUD.create(), HUD.refreshGift() (+8 more)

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
Cohesion: 0.15
Nodes (14): ambienceText(), clockText(), HUD.bumpWallet(), HUD.contentTopLeft(), HUD.day(), HUD.layout(), HUD.placeHands(), HUD.refreshHands() (+6 more)

### Community 34 - "Net/init.luau"
Cohesion: 0.83
Nodes (3): getFolder(), Net.event(), Net.func()

### Community 36 - "shared_locale"
Cohesion: 0.12
Nodes (9): screen.claimable(), screen.ready(), state(), today(), launch(), Phone.open(), go(), hex() (+1 more)

### Community 39 - "Ramen Shop – Piano di rilancio completo"
Cohesion: 0.11
Nodes (17): 10. Tutorial, 11. Monetizzazione, 12. Regole tecniche per Claude Code, 13. Fasi di lavoro (in ordine), 1. Obiettivo, 2. Problemi attuali (da risolvere), 3. Giochi di riferimento (prendere i principi, non copiare la grafica), 4. Stile visivo: COLORI ACCESI (+9 more)

### Community 48 - "Locale/init.luau"
Cohesion: 0.12
Nodes (10): titleOf(), Kit.T(), Pointer:step(), shown(), Locale.has(), Locale.name(), Locale.resolve(), Locale.t() (+2 more)

### Community 49 - "World.luau"
Cohesion: 0.16
Nodes (21): overflowSlots(), buildEmptyLot(), buildStreet(), folder(), quiet(), World.clear(), World.fixedRects(), World.floorY() (+13 more)

### Community 50 - "Services/Plots.luau"
Cohesion: 0.16
Nodes (26): claim(), dedupe(), friends(), Plots.at(), Plots.canBuild(), Plots.canWork(), Plots.data(), Plots.fire() (+18 more)

### Community 61 - "Windows.luau"
Cohesion: 0.16
Nodes (16): Regole, clearWindows(), World.ctx(), Geometry.compute(), Geometry.ctx(), Geometry.stairs(), point(), rectOnWall() (+8 more)

### Community 64 - "Scene.luau"
Cohesion: 0.10
Nodes (8): World.surfaceOf(), Footprint.subtractRect(), floorY(), holesFor(), indoorAt(), Scene.surfaceOf(), subtractAll(), zoneAt()

### Community 65 - "env.lua"
Cohesion: 0.05
Nodes (36): ancestors(), attrSignal(), bounds(), className(), eventOf(), methods.FindFirstAncestor(), methods.FindFirstAncestorOfClass(), methods.FindFirstAncestorWhichIsA() (+28 more)

### Community 66 - "People.luau"
Cohesion: 0.11
Nodes (49): apply(), Avatar.heightOf(), Avatar.normalize(), Avatar.Start(), describe(), loadAnims(), Npc.acquireCustomer(), Npc.create() (+41 more)

### Community 67 - "gui.lua"
Cohesion: 0.16
Nodes (41): isA(), alignOffset(), automatic(), baseSize(), charWidth(), cls(), colorStops(), constrain() (+33 more)

### Community 69 - "Celebrate.levelUp"
Cohesion: 0.38
Nodes (7): Celebrate.close(), Celebrate.confetti(), Celebrate.levelUp(), Celebrate.unlocksAt(), edgeGlow(), rays(), Kit.accent()

### Community 70 - "props"
Cohesion: 0.08
Nodes (32): defaultsFor(), newInstance(), task.delay(), join(), applyDescription(), cm.BindableFunction.Invoke(), cm.DataModel.GetService(), cm.Debris.AddItem() (+24 more)

### Community 71 - "preview.py"
Cohesion: 0.13
Nodes (11): clip_near(), list_dir(), luau_to_lua(), main(), part_faces(), read_module(), render(), render_eye() (+3 more)

### Community 72 - "Services/Customers.luau"
Cohesion: 0.10
Nodes (23): bumpCombo(), countOf(), dirtyNear(), leaveDirty(), pay(), pdata(), release(), review() (+15 more)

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

### Community 77 - "task.wait"
Cohesion: 0.05
Nodes (41): Sim.waitFor(), Sim.trigger(), task.wait(), use(), goTo(), cookAndServe(), goTo(), buy() (+33 more)

### Community 78 - "Appliance.luau"
Cohesion: 0.05
Nodes (93): Appliance.addDirtyToSink(), Appliance.hasBroth(), Appliance.hasRice(), Appliance.hold(), Appliance.Init(), Appliance.load(), Appliance.needsRefill(), Appliance.sinkPile() (+85 more)

### Community 79 - "Meta.luau"
Cohesion: 0.14
Nodes (19): chainOf(), checkAchievements(), claimAchievement(), claimDaily(), claimMission(), claimQuest(), computeOffline(), dayIndex() (+11 more)

### Community 80 - "Sakura Ramen & Sushi Tycoon (titolo provvisorio)"
Cohesion: 0.20
Nodes (10): Anteprima dei modelli (senza Studio), Anteprima dell'interfaccia (senza Studio), Aprire il gioco in Roblox Studio, Controlli, Documenti, Pubblicare il gioco su Roblox, Robux, suoni, modelli, Sakura Ramen & Sushi Tycoon (titolo provvisorio) (+2 more)

### Community 81 - "ui_preview.py"
Cohesion: 0.12
Nodes (21): backdrop(), Canvas, cmap(), draw_element(), draw_text(), emoji_image(), fill_image(), font() (+13 more)

### Community 82 - "Controllers/Interaction.luau"
Cohesion: 0.06
Nodes (46): active(), clearViews(), FirstPerson.cursorFree(), FirstPerson.Start(), setHeldLabels(), shortcut(), supplierKey(), syncViews() (+38 more)

### Community 83 - "Controllers/Tutorial.luau"
Cohesion: 0.06
Nodes (61): 12. Interfaccia e lingue, Data.role(), aim(), badgeOn(), close(), dockButton(), Hints.Start(), open() (+53 more)

### Community 84 - "boot.lua"
Cohesion: 0.20
Nodes (16): child(), joinArgs(), nodeAt(), print(), props(), relPath(), require(), runScript() (+8 more)

### Community 86 - "Controllers/Data.luau"
Cohesion: 0.09
Nodes (37): Data.applyLanguage(), Data.canBuild(), Data.Init(), Data.isMine(), Data.m(), Data.plotAttr(), Data.plotFolder(), Data.plotId() (+29 more)

### Community 91 - "Progression.luau"
Cohesion: 0.22
Nodes (11): buyUpgrade(), Progression.addReview(), Progression.applyWalkSpeed(), Progression.isRecipeUnlocked(), Progression.menuRecipes(), Progression.popularity(), Progression.rating(), Progression.Start() (+3 more)

### Community 92 - "RamenYa.luau"
Cohesion: 0.30
Nodes (9): banner(), bowlArt(), high(), label(), nc(), pendant(), pitcher(), point() (+1 more)

### Community 93 - "Furniture.luau"
Cohesion: 0.38
Nodes (13): chair(), condiments(), counter(), cushion(), ledgeProps(), nc(), placeSetting(), point() (+5 more)

### Community 94 - "Kit.popIn"
Cohesion: 0.32
Nodes (8): applyScale(), factorSet(), factorTo(), Kit.attention(), Kit.hop(), Kit.popIn(), scaler(), tween()

### Community 95 - "Neighbours.luau"
Cohesion: 0.33
Nodes (6): apply(), hereX(), Neighbours.step(), setNpc(), setPlot(), setting()

### Community 96 - "Cooking.luau"
Cohesion: 0.19
Nodes (19): broadcast(), Cooking.addTicket(), Cooking.clearTickets(), Cooking.isRecipeInProgress(), Cooking.markTicket(), Cooking.maxTickets(), Cooking.readyDishes(), Cooking.removeTicket() (+11 more)

### Community 97 - "Economy.luau"
Cohesion: 0.19
Nodes (16): Data.changed(), Data.get(), drawJars(), Economy.add(), Economy.boostActive(), Economy.charge(), Economy.collectTips(), Economy.ledgerOf() (+8 more)

### Community 98 - "10. Interfaccia"
Cohesion: 0.40
Nodes (5): 10. Interfaccia, Guida dell'ordine, Oggetti in mano, Telecamera e comandi, Tutorial

### Community 99 - "Net.luau"
Cohesion: 0.20
Nodes (8): open(), Service.check(), Net.fireAll(), Net.fx(), Net.notifyAll(), Net.num(), Net.str(), parseReq()

### Community 100 - "Placement.validate"
Cohesion: 0.16
Nodes (22): zoneHere(), Placement.near(), Footprint.axes(), Footprint.bounds(), Footprint.corners(), Footprint.insideRects(), Footprint.new(), Footprint.overlaps() (+14 more)

### Community 101 - "Day.luau"
Cohesion: 0.12
Nodes (20): color3(), LightingC.apply(), LightingC.Init(), LightingC.Start(), setAll(), track(), Day.broadcast(), Day.Init() (+12 more)

### Community 102 - "typeof"
Cohesion: 0.50
Nodes (4): typeof(), checkStorable(), cm.AnalyticsService.LogEconomyEvent(), encode()

### Community 103 - "task.delay"
Cohesion: 0.16
Nodes (15): Sim.runScenario(), toClient(), hpop(), hpush(), less(), pack(), resume(), schedule() (+7 more)

### Community 104 - "Seating.luau"
Cohesion: 0.19
Nodes (10): busy(), closestPoint(), free(), gap(), Seating.find(), Seating.freeCount(), Seating.Init(), Seating.list() (+2 more)

### Community 105 - "check_roblox_api.py"
Cohesion: 0.22
Nodes (6): defined(), main(), load(), main(), members(), table_keys()

### Community 106 - "Asset da procurare — modelli, icone e suoni"
Cohesion: 0.25
Nodes (7): Asset da procurare — modelli, icone e suoni, Come si sostituisce un modello, Icone dell'interfaccia, Piatti, Priorità, Stile, Suoni e musica

### Community 107 - "Locale.get"
Cohesion: 0.39
Nodes (7): paintSigns(), Icons.forItem(), itemCard(), renderItems(), rewardText(), Locale.get(), Format.yen()

### Community 109 - "5. Catalogo oggetti piazzabili"
Cohesion: 0.29
Nodes (7): 5.1 Sedute, tavoli e bancone, 5.2 Cucina e magazzino, 5.3 Decorazioni, 5.4 Pavimenti e pareti (per zona), 5.5 Livelli di ambiente, 5. Catalogo oggetti piazzabili, Pacchetto Ramen-ya (ispirato ai banconi dei ramen-ya veri)

### Community 110 - "Services/Analytics.luau"
Cohesion: 0.38
Nodes (9): Analytics.levelUp(), Analytics.sakura(), Analytics.sink(), Analytics.source(), Analytics.Start(), Analytics.step(), flush(), isPlayer() (+1 more)

### Community 115 - "Guide.luau"
Cohesion: 0.24
Nodes (14): clearMarks(), distance(), Guide.close(), Guide.hide(), Guide.open(), Guide.refresh(), Guide.show(), hands() (+6 more)

### Community 116 - "WorldUI.luau"
Cohesion: 0.21
Nodes (13): icons(), make(), makeCustomer(), outline(), paintRankings(), rankingGui(), rankLabel(), rankRow() (+5 more)

### Community 117 - "Logic/Missions.luau"
Cohesion: 0.25
Nodes (6): Missions.progress(), Missions.reward(), Missions.target(), Missions.text(), Missions.value(), tidy()

### Community 118 - "Color.hex"
Cohesion: 0.09
Nodes (42): 5. Controller del client, runTrain(), ambienceLoop(), applyGroups(), Audio.attachTrain(), Audio.play(), Audio.Start(), Audio.step() (+34 more)

### Community 119 - "Logic/Shop.luau"
Cohesion: 0.23
Nodes (15): counterSeats(), CounterSeats.count(), CounterSeats.free(), CounterSeats.places(), dist2(), finish(), level(), Shop.ad() (+7 more)

### Community 120 - "TimedEvents.luau"
Cohesion: 0.31
Nodes (5): newestOrder(), ready(), roll(), Service.urgent(), tick()

### Community 121 - "Gifts.luau"
Cohesion: 0.43
Nodes (5): claimedSet(), elapsed(), nextGift(), screen.tick(), Format.duration()

### Community 123 - "runLocal"
Cohesion: 0.53
Nodes (6): clientRequire(), envFor(), props(), relPath(), runLocal(), Sim.startClient()

### Community 125 - "Sim.click"
Cohesion: 0.50
Nodes (4): buttonOf(), guiOf(), Sim.click(), Sim.findText()

### Community 126 - "ShelfTags.luau"
Cohesion: 0.52
Nodes (6): makeTag(), place(), setText(), ShelfTags.Init(), ShelfTags.Start(), update()

### Community 127 - "Walls.luau"
Cohesion: 0.39
Nodes (8): Placement.wallSpot(), cut(), floorCells(), key(), merge(), Walls.along(), Walls.compute(), Walls.distance()

### Community 132 - "TableUtil.deepCopy"
Cohesion: 0.33
Nodes (6): pickType(), TableUtil.count(), TableUtil.deepCopy(), TableUtil.reconcile(), TableUtil.shuffle(), TableUtil.weightedPick()

### Community 133 - "logic_spec.lua"
Cohesion: 0.07
Nodes (13): itemLocked(), renderTabs(), Screen.open(), Screen.refresh(), selectedEntry(), visibleItem(), BUILD.book(), isUnlocked() (+5 more)

### Community 134 - "Services/Signs.luau"
Cohesion: 0.39
Nodes (5): refilter(), Service.clean(), Service.filter(), Service.Init(), Service.set()

### Community 138 - "shared_logic_formulas"
Cohesion: 0.23
Nodes (8): Data.storeAvailable(), applyProduct(), grantPass(), Monetization.has(), Monetization.Init(), Monetization.yenMultiplier(), passCfg(), processReceipt()

### Community 140 - "camBasis"
Cohesion: 0.40
Nodes (5): camBasis(), cm.Camera.ScreenPointToRay(), cm.Camera.ViewportPointToRay(), cm.Camera.WorldToScreenPoint(), cm.Camera.WorldToViewportPoint()

### Community 143 - "Leaderboard.luau"
Cohesion: 0.39
Nodes (7): 4. Servizi del server, fetch(), Leaderboard.Init(), Leaderboard.Start(), nameOf(), submit(), valueOf()

### Community 144 - "script_parent_parent_core"
Cohesion: 0.10
Nodes (16): Ambient.Start(), offset(), track(), source(), strip(), Thumbs.add(), Thumbs.enabled(), Thumbs.later() (+8 more)

### Community 145 - "Camera.luau"
Cohesion: 0.23
Nodes (20): Camera.apply(), Camera.applyRoofs(), Camera.currentFloor(), Camera.isFirstPerson(), Camera.isIndoors(), Camera.mode(), Camera.scaleTurn(), Camera.setBuildView() (+12 more)

### Community 147 - "copyArgs"
Cohesion: 0.40
Nodes (6): cm.RemoteEvent.FireAllClients(), cm.RemoteEvent.FireClient(), copyArgs(), record(), remote(), Sim.invoke()

### Community 148 - "floors.lua"
Cohesion: 0.60
Nodes (3): railAt(), steps(), tagged()

### Community 150 - "Sim.press"
Cohesion: 0.67
Nodes (3): casDispatch(), inputObject(), Sim.press()

### Community 151 - "fromClient"
Cohesion: 0.67
Nodes (3): cm.RunService.IsClient(), cm.RunService.IsServer(), fromClient()

### Community 156 - "Services/Interaction.luau"
Cohesion: 0.60
Nodes (3): Interaction.Init(), sizeMargin(), targetPosition()

## Knowledge Gaps
- **57 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Piano tecnico — architettura e implementazione` connect `Piano tecnico — architettura e implementazione` to `Leaderboard.luau`, `Controllers/Tutorial.luau`, `Color.hex`, `10. Sistemi di gioco`, `README.md`?**
  _High betweenness centrality (0.091) - this node is a cross-community bridge._
- **Are the 105 inferred relationships involving `Kit.box()` (e.g. with `makeScene()` and `B.doorFrame()`) actually correct?**
  _`Kit.box()` has 105 INFERRED edges - model-reasoned connections that need verification._
- **Should `props` be split into smaller, more focused modules?**
  _Cohesion score 0.12554112554112554 - nodes in this community are weakly interconnected._
- **Why does `Sakura Ramen & Sushi Tycoon — Game Design Document` connect `Sakura Ramen & Sushi Tycoon — Game Design Document` to `6. Clienti`, `10. Interfaccia`, `8. Progressione`, `README.md`, `5. Cucina`, `9. Costruzione e decorazione`, `4. Rifornimento: tablet, consegne, magazzino, mensole`, `2. Il mondo`, `3. Ciclo di gioco`?**
  _High betweenness centrality (0.058) - this node is a cross-community bridge._
- **Are the 63 inferred relationships involving `Kit.cyl()` (e.g. with `makeScene()` and `B.entranceDetail()`) actually correct?**
  _`Kit.cyl()` has 63 INFERRED edges - model-reasoned connections that need verification._
- **Should `Supply.luau` be split into smaller, more focused modules?**
  _Cohesion score 0.10030165912518854 - nodes in this community are weakly interconnected._
- **Why does `Color.hex()` connect `Kit.box` to `People.luau`, `shared_locale`, `Kit.new`, `Controllers/Build.luau`, `Street.luau`, `Food.luau`, `Appliance.luau`, `Controllers/Interaction.luau`, `Guide.luau`, `WorldUI.luau`, `Cards.card`, `Color.hex`, `RamenYa.luau`?**
  _High betweenness centrality (0.041) - this node is a cross-community bridge._