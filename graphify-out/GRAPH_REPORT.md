# Graph Report - Roblox-Ramen-game  (2026-12-07)

## Corpus Check
- 197 files · ~287,333 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 1 file(s) not represented in the graph (top: (none) 1)

## Summary
- 2294 nodes · 5705 edges · 161 communities (106 shown, 55 thin omitted)
- Extraction: 79% EXTRACTED · 21% INFERRED · 0% AMBIGUOUS · INFERRED: 1204 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `1781e794`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- Screens/Build.luau
- Registry.food
- sim/client.lua
- services.lua
- Supply.luau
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
- Locale/init.luau
- World.luau
- Services/Plots.luau
- Windows.luau
- Scene.luau
- env.lua
- People.luau
- gui.lua
- className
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
- Progression.luau
- ui_preview.py
- Controllers/Interaction.luau
- Controllers/Tutorial.luau
- boot.lua
- Controllers/Data.luau
- Hands.luau
- RamenYa.luau
- Furniture.luau
- UI/Kit.luau
- script_parent_parent_core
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
- Hints.luau
- street.lua
- step
- Services/Analytics.luau
- Guide.luau
- Color.hex
- Sakura Ramen & Sushi Tycoon (titolo provvisorio)
- Controllers/Audio.luau
- Logic/Shop.luau
- Sign.luau
- Grid.luau
- runLocal
- Footprint.luau
- Sim.click
- Geometry.compute
- Walls.luau
- Asset da procurare — modelli, icone e suoni
- Registry.luau
- Services/Signs.luau
- shared_logic_formulas
- 5. Catalogo oggetti piazzabili
- Supplier.luau
- TableUtil.deepCopy
- Gifts.luau
- camBasis
- Interaction.lockOf
- floors.lua
- Ambience.compute
- Sim.press
- fromClient
- 8. Espansioni (zone)
- open
- methods.GetTags
- ShelfGrid.luau
- Icons.forItem

## God Nodes (most connected - your core abstractions)
1. `Kit.box()` - 108 edges
2. `Kit.cyl()` - 65 edges
3. `nc()` - 54 edges
4. `Kit.new()` - 48 edges
5. `Color.hex()` - 45 edges
6. `Kit.blob()` - 39 edges
7. `Scene.shell()` - 37 edges
8. `Kit.part()` - 35 edges
9. `add()` - 33 edges
10. `Kit.label()` - 32 edges

## Surprising Connections (you probably didn't know these)
- `8. Costruzione del mondo` --references--> `deliver()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/server/Services/Supply.luau
- `9. Modelli procedurali e grafica` --references--> `withShape()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/shared/Models/Kit.luau
- `12. Interfaccia e lingue` --references--> `offerDaily()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/client/Controllers/Tutorial.luau
- `Regole` --references--> `clearWindows()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/server/Services/Data.luau
- `Giornata ed economia` --references--> `finish()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/server/Services/Day.luau

## Import Cycles
- None detected.

## Communities (161 total, 55 thin omitted)

### Community 0 - "Screens/Build.luau"
Cohesion: 0.16
Nodes (7): itemLocked(), renderTabs(), Screen.open(), Screen.refresh(), selectedEntry(), visibleItem(), zoneHere()

### Community 1 - "Registry.food"
Cohesion: 0.18
Nodes (24): animateTruck(), boxModel(), cellFloor(), chooseSlot(), handPos(), productFit(), refreshSlot(), shelfState() (+16 more)

### Community 3 - "services.lua"
Cohesion: 0.03
Nodes (15): cm.AnalyticsService.LogCustomEvent(), cm.AnalyticsService.LogFunnelStepEvent(), cm.AnalyticsService.LogOnboardingFunnelStepEvent(), cm.AnalyticsService.LogProgressionEvent(), cm.DataStoreService.GetDataStore(), cm.DataStoreService.GetGlobalDataStore(), cm.DataStoreService.GetOrderedDataStore(), cm.MemoryStoreService.GetQueue() (+7 more)

### Community 4 - "Supply.luau"
Cohesion: 0.16
Nodes (22): Service.availableMenu(), autoRestockPlot(), deliver(), deliveryLoop(), deliveryTime(), dropSpots(), freeDropSpot(), ingUnlocked() (+14 more)

### Community 5 - "Kit.box"
Cohesion: 0.18
Nodes (29): B.doorFrame(), B.eave(), B.entranceDetail(), B.entranceNoren(), B.facadeDetail(), B.floorSkin(), B.glazing(), B.ledSign() (+21 more)

### Community 6 - "Services/Placement.luau"
Cohesion: 0.19
Nodes (21): buildPlot(), canAfford(), changed(), checkVetoes(), children(), despawn(), findEntry(), itemUnlocked() (+13 more)

### Community 7 - "Kit.new"
Cohesion: 0.20
Nodes (38): FirstPerson.Init(), Hints.Init(), actionText(), Tutorial.Init(), placeHolder(), UI.popup(), UI.toast(), paintSigns() (+30 more)

### Community 8 - "sys"
Cohesion: 0.21
Nodes (5): load_names(), lua_list(), main(), main(), read_module()

### Community 9 - "mock.lua"
Cohesion: 0.07
Nodes (19): CF.Inverse(), CF.Lerp(), children(), methods.ClearAllChildren(), methods.Destroy(), methods.FindFirstChild(), methods.FindFirstChildOfClass(), methods.FindFirstChildWhichIsA() (+11 more)

### Community 10 - "Kit.cyl"
Cohesion: 0.25
Nodes (20): bonsai(), chochin(), foliage(), frame(), lanternString(), maneki(), neon(), noren() (+12 more)

### Community 11 - "Controllers/Build.luau"
Cohesion: 0.16
Nodes (20): Build.cancel(), Build.cycleGrid(), Build.enter(), Build.exit(), Build.place(), Build.removeSelected(), Build.select(), Build.Start() (+12 more)

### Community 12 - "Street.luau"
Cohesion: 0.13
Nodes (41): makeScene(), shisa(), cushion(), acUnit(), aframe(), balcony(), lp(), NC() (+33 more)

### Community 13 - "Food.luau"
Cohesion: 0.14
Nodes (64): baran(), blobAt(), box(), boxContents(), boxLabel(), c(), cabbage(), chashuSlice() (+56 more)

### Community 14 - "Services/Data.luau"
Cohesion: 0.14
Nodes (21): acquire(), Data.Init(), Data.isLoaded(), Data.newProfile(), Data.reset(), Data.save(), Data.saveNow(), Data.snapshot() (+13 more)

### Community 15 - "Piano tecnico — architettura e implementazione"
Cohesion: 0.11
Nodes (18): 11. Costruzione e griglia, 12. Interfaccia e lingue, 13. Rete e sicurezza, 15. Test e controlli, 16. Ordine di implementazione, 17. Rischi tecnici, 1. Strumenti e flusso di lavoro, 2. Struttura del progetto (+10 more)

### Community 16 - "Bilanciamento — numeri, prezzi e sblocchi"
Cohesion: 0.14
Nodes (14): 10. Ricompense e meta, 11. Monetizzazione (valori predefiniti, prezzi in Robux da decidere), 1. Formule principali, 2. Ingredienti (scatole del fornitore), 3. Ricette, 4. Licenze, 6. Miglioramenti, 7. Personale (+6 more)

### Community 17 - "UI.luau"
Cohesion: 0.07
Nodes (36): active(), clearViews(), FirstPerson.cursorFree(), FirstPerson.Start(), setHeldLabels(), shortcut(), supplierKey(), syncViews() (+28 more)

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
Cohesion: 0.12
Nodes (6): allowed(), Dev.Init(), Dev.Start(), run(), SelfTest.run(), waitFor()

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
Cohesion: 0.13
Nodes (21): chooseOrder(), Progression.addMastery(), Progression.addXp(), Progression.priceOf(), Formulas.addXp(), Formulas.customerInterval(), Formulas.demandFactor(), Formulas.dishPrice() (+13 more)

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
Nodes (28): Kit.bar(), Kit.clear(), Kit.press(), Kit.sheen(), clockText(), cornerButton(), fitting(), HUD.bumpWallet() (+20 more)

### Community 34 - "Net/init.luau"
Cohesion: 0.83
Nodes (3): getFolder(), Net.event(), Net.func()

### Community 36 - "shared_locale"
Cohesion: 0.16
Nodes (4): licenseOf(), launch(), Phone.open(), go()

### Community 39 - "Ramen Shop – Piano di rilancio completo"
Cohesion: 0.11
Nodes (17): 10. Tutorial, 11. Monetizzazione, 12. Regole tecniche per Claude Code, 13. Fasi di lavoro (in ordine), 1. Obiettivo, 2. Problemi attuali (da risolvere), 3. Giochi di riferimento (prendere i principi, non copiare la grafica), 4. Stile visivo: COLORI ACCESI (+9 more)

### Community 48 - "Locale/init.luau"
Cohesion: 0.09
Nodes (20): Data.applyLanguage(), Data.Init(), Data.Start(), makeTag(), place(), setText(), ShelfTags.Init(), ShelfTags.Start() (+12 more)

### Community 49 - "World.luau"
Cohesion: 0.15
Nodes (22): 14. Prestazioni, buildEmptyLot(), buildStreet(), folder(), quiet(), World.clear(), World.ctx(), World.fixedRects() (+14 more)

### Community 50 - "Services/Plots.luau"
Cohesion: 0.19
Nodes (23): claim(), dedupe(), friends(), Plots.at(), Plots.canBuild(), Plots.canWork(), Plots.data(), Plots.fire() (+15 more)

### Community 61 - "Windows.luau"
Cohesion: 0.31
Nodes (10): point(), rectOnWall(), roomSide(), split(), subtract(), Windows.box(), Windows.compute(), Windows.covers() (+2 more)

### Community 64 - "Scene.luau"
Cohesion: 0.10
Nodes (8): Footprint.subtractRect(), facadeColor(), floorY(), holesFor(), indoorAt(), style(), subtractAll(), zoneAt()

### Community 65 - "env.lua"
Cohesion: 0.05
Nodes (39): ancestors(), attrSignal(), cloneTree(), eventOf(), fireIf(), inGame(), kids(), methods.AddTag() (+31 more)

### Community 66 - "People.luau"
Cohesion: 0.11
Nodes (51): apply(), Avatar.heightOf(), Avatar.normalize(), Avatar.Start(), describe(), loadAnims(), moveTo(), Npc.acquireCustomer() (+43 more)

### Community 67 - "gui.lua"
Cohesion: 0.16
Nodes (40): alignOffset(), automatic(), baseSize(), charWidth(), cls(), colorStops(), constrain(), contentExtent() (+32 more)

### Community 69 - "className"
Cohesion: 0.20
Nodes (18): bounds(), className(), isA(), methods.FindFirstAncestorOfClass(), methods.FindFirstAncestorWhichIsA(), methods.FindFirstChildWhichIsA(), methods.GetBoundingBox(), methods.GetDescendants() (+10 more)

### Community 70 - "props"
Cohesion: 0.08
Nodes (31): applyDescription(), cm.BindableFunction.Invoke(), cm.Humanoid.AddAccessory(), cm.Humanoid.ChangeState(), cm.Humanoid.GetAccessories(), cm.Humanoid.GetAppliedDescription(), cm.Humanoid.GetState(), cm.Humanoid.GetStateEnabled() (+23 more)

### Community 71 - "preview.py"
Cohesion: 0.13
Nodes (11): clip_near(), list_dir(), luau_to_lua(), main(), part_faces(), read_module(), render(), render_eye() (+3 more)

### Community 72 - "Services/Customers.luau"
Cohesion: 0.10
Nodes (31): bumpCombo(), countOf(), dirtyNear(), dishKind(), eat(), entrance(), floorPos(), leaveDirty() (+23 more)

### Community 73 - "check_luau.py"
Cohesion: 0.13
Nodes (13): build_tree(), add_path(), walk(), check_blocks(), check_locale(), check_requires(), check_scopes(), load_locale() (+5 more)

### Community 74 - "build_place.py"
Cohesion: 0.32
Nodes (8): cdata(), from_fs(), from_node(), item(), main(), prop_xml(), ref(), script_class()

### Community 75 - "Kitchen.luau"
Cohesion: 0.31
Nodes (18): backsplash(), bowlStack(), brothPot(), cabinet(), fittedBase(), hood(), knobs(), nc() (+10 more)

### Community 76 - "sim.py"
Cohesion: 0.16
Nodes (12): luau_to_lua(), main(), make_runtime(), read(), project_entries(), run(), run_scenario(), main() (+4 more)

### Community 77 - "progression.lua"
Cohesion: 0.08
Nodes (37): Sim.waitFor(), Sim.trigger(), task.wait(), use(), goTo(), hiddenShare(), inside(), join() (+29 more)

### Community 78 - "Appliance.luau"
Cohesion: 0.14
Nodes (29): Appliance.addDirtyToSink(), Appliance.hasBroth(), Appliance.hasRice(), Appliance.hold(), Appliance.Init(), Appliance.needsRefill(), Appliance.sinkPile(), Appliance.Start() (+21 more)

### Community 79 - "Meta.luau"
Cohesion: 0.17
Nodes (13): checkAchievements(), claimAchievement(), claimDaily(), claimQuest(), computeOffline(), dayIndex(), daySeconds(), ensureQuests() (+5 more)

### Community 80 - "Progression.luau"
Cohesion: 0.22
Nodes (16): Net.fx(), Net.notify(), Placement.revalidate(), buyAd(), buyExpansion(), buyLicense(), buyUpgrade(), payer() (+8 more)

### Community 81 - "ui_preview.py"
Cohesion: 0.12
Nodes (21): backdrop(), Canvas, cmap(), draw_element(), draw_text(), emoji_image(), fill_image(), font() (+13 more)

### Community 82 - "Controllers/Interaction.luau"
Cohesion: 0.28
Nodes (12): aimingCenter(), castAt(), findTarget(), hrp(), inRange(), Interaction.Start(), paintUseButton(), promptFor() (+4 more)

### Community 83 - "Controllers/Tutorial.luau"
Cohesion: 0.14
Nodes (18): advance(), deviceKey(), finish(), hide(), hudHands(), offerDaily(), orderStation(), paintDots() (+10 more)

### Community 84 - "boot.lua"
Cohesion: 0.20
Nodes (16): child(), joinArgs(), nodeAt(), print(), props(), relPath(), require(), runScript() (+8 more)

### Community 86 - "Controllers/Data.luau"
Cohesion: 0.12
Nodes (29): Data.canBuild(), Data.isMine(), Data.m(), Data.plotAttr(), Data.plotFolder(), Data.plotId(), Data.restaurant(), Data.role() (+21 more)

### Community 91 - "Hands.luau"
Cohesion: 0.22
Nodes (21): Appliance.load(), Appliance.useDishwasher(), Service.use(), buildVisual(), character(), Hands.add(), Hands.capacity(), Hands.clear() (+13 more)

### Community 92 - "RamenYa.luau"
Cohesion: 0.26
Nodes (9): banner(), bowlArt(), high(), label(), nc(), pendant(), point(), posterRow() (+1 more)

### Community 93 - "Furniture.luau"
Cohesion: 0.44
Nodes (11): chair(), condiments(), counter(), ledgeProps(), nc(), placeSetting(), point(), rack() (+3 more)

### Community 94 - "UI/Kit.luau"
Cohesion: 0.21
Nodes (19): applyScale(), factorSet(), factorTo(), fitWindow(), Kit.accent(), Kit.attention(), Kit.badge(), Kit.fitWindows() (+11 more)

### Community 95 - "script_parent_parent_core"
Cohesion: 0.07
Nodes (55): apply(), hereX(), Neighbours.step(), setNpc(), setPlot(), setting(), Interaction.Init(), sizeMargin() (+47 more)

### Community 96 - "Cooking.luau"
Cohesion: 0.18
Nodes (19): broadcast(), Cooking.addTicket(), Cooking.clearTickets(), Cooking.Init(), Cooking.isRecipeInProgress(), Cooking.maxTickets(), Cooking.readyDishes(), Cooking.removeTicket() (+11 more)

### Community 97 - "Economy.luau"
Cohesion: 0.18
Nodes (17): Data.changed(), Data.get(), drawJars(), Economy.add(), Economy.boostActive(), Economy.charge(), Economy.collectTips(), Economy.ledgerOf() (+9 more)

### Community 98 - "10. Interfaccia"
Cohesion: 0.40
Nodes (5): 10. Interfaccia, Guida dell'ordine, Oggetti in mano, Telecamera e comandi, Tutorial

### Community 99 - "Net.luau"
Cohesion: 0.13
Nodes (12): Net.fire(), Net.fireAll(), Net.fxTo(), Net.invoke(), Net.notifyAll(), Net.num(), Net.on(), Net.str() (+4 more)

### Community 100 - "Placement.validate"
Cohesion: 0.22
Nodes (13): Placement.near(), Footprint.bounds(), Footprint.new(), Pathgrid.check(), boxesOverlap(), contains(), Placement.box(), Placement.floorY() (+5 more)

### Community 101 - "Day.luau"
Cohesion: 0.12
Nodes (20): color3(), LightingC.apply(), LightingC.Init(), LightingC.Start(), setAll(), track(), Day.broadcast(), Day.Init() (+12 more)

### Community 102 - "typeof"
Cohesion: 0.50
Nodes (4): typeof(), checkStorable(), cm.AnalyticsService.LogEconomyEvent(), encode()

### Community 103 - "task.delay"
Cohesion: 0.13
Nodes (19): Sim.runScenario(), toClient(), hpop(), hpush(), less(), pack(), resume(), schedule() (+11 more)

### Community 104 - "Seating.luau"
Cohesion: 0.18
Nodes (11): busy(), closestPoint(), free(), gap(), Seating.find(), Seating.freeCount(), Seating.Init(), Seating.list() (+3 more)

### Community 105 - "check_roblox_api.py"
Cohesion: 0.22
Nodes (6): defined(), main(), load(), main(), members(), table_keys()

### Community 106 - "Hints.luau"
Cohesion: 0.23
Nodes (8): aim(), badgeOn(), close(), dockButton(), Hints.Start(), open(), seen(), shopBadge()

### Community 107 - "street.lua"
Cohesion: 0.22
Nodes (8): defaultsFor(), newInstance(), goTo(), heard(), join(), cm.DataModel.GetService(), Sim.addPlayer(), Sim.noticesFor()

### Community 109 - "step"
Cohesion: 0.26
Nodes (13): Build.geometry(), buildRequest(), ctx(), floorY(), geometry(), itemsFolder(), onFloor(), ownerModel() (+5 more)

### Community 110 - "Services/Analytics.luau"
Cohesion: 0.38
Nodes (9): Analytics.levelUp(), Analytics.sakura(), Analytics.sink(), Analytics.source(), Analytics.Start(), Analytics.step(), flush(), isPlayer() (+1 more)

### Community 115 - "Guide.luau"
Cohesion: 0.24
Nodes (14): clearMarks(), distance(), Guide.close(), Guide.hide(), Guide.open(), Guide.refresh(), Guide.show(), hands() (+6 more)

### Community 116 - "Color.hex"
Cohesion: 0.12
Nodes (21): Build.Init(), Interaction.highlightRecipe(), Interaction.Init(), icons(), make(), makeCustomer(), outline(), paintRankings() (+13 more)

### Community 117 - "Sakura Ramen & Sushi Tycoon (titolo provvisorio)"
Cohesion: 0.20
Nodes (10): Anteprima dei modelli (senza Studio), Anteprima dell'interfaccia (senza Studio), Aprire il gioco in Roblox Studio, Controlli, Documenti, Pubblicare il gioco su Roblox, Robux, suoni, modelli, Sakura Ramen & Sushi Tycoon (titolo provvisorio) (+2 more)

### Community 118 - "Controllers/Audio.luau"
Cohesion: 0.06
Nodes (45): Ambient.Start(), offset(), runTrain(), track(), ambienceLoop(), Audio.attachTrain(), Audio.play(), Audio.Start() (+37 more)

### Community 119 - "Logic/Shop.luau"
Cohesion: 0.47
Nodes (9): finish(), level(), Shop.ad(), Shop.buyable(), Shop.expansion(), Shop.hire(), Shop.license(), Shop.staffSlots() (+1 more)

### Community 120 - "Sign.luau"
Cohesion: 0.27
Nodes (4): screen.claimable(), screen.ready(), state(), today()

### Community 121 - "Grid.luau"
Cohesion: 0.29
Nodes (9): Build.rotate(), drawGrid(), gridLine(), Grid.aabb(), Grid.nextRotation(), Grid.normRot(), Grid.snapFloor(), Grid.snapValue() (+1 more)

### Community 123 - "runLocal"
Cohesion: 0.53
Nodes (6): clientRequire(), envFor(), props(), relPath(), runLocal(), Sim.startClient()

### Community 124 - "Footprint.luau"
Cohesion: 0.36
Nodes (9): Footprint.axes(), Footprint.corners(), Footprint.insideRects(), Footprint.overlaps(), Footprint.pointIn(), Footprint.pointInRect(), Footprint.rectToFp(), Footprint.wallFp() (+1 more)

### Community 125 - "Sim.click"
Cohesion: 0.50
Nodes (4): buttonOf(), guiOf(), Sim.click(), Sim.findText()

### Community 126 - "Geometry.compute"
Cohesion: 0.25
Nodes (7): 7. Salvataggi, Regole, Replica al client, Schema (versione 1), clearWindows(), Geometry.compute(), Geometry.stairs()

### Community 127 - "Walls.luau"
Cohesion: 0.39
Nodes (8): Placement.wallSpot(), cut(), floorCells(), key(), merge(), Walls.along(), Walls.compute(), Walls.distance()

### Community 132 - "Asset da procurare — modelli, icone e suoni"
Cohesion: 0.25
Nodes (7): Asset da procurare — modelli, icone e suoni, Come si sostituisce un modello, Icone dell'interfaccia, Piatti, Priorità, Stile, Suoni e musica

### Community 133 - "Registry.luau"
Cohesion: 0.32
Nodes (3): fitOverride(), override(), Registry.build()

### Community 134 - "Services/Signs.luau"
Cohesion: 0.39
Nodes (5): refilter(), Service.clean(), Service.filter(), Service.Init(), Service.set()

### Community 138 - "shared_logic_formulas"
Cohesion: 0.25
Nodes (8): Data.storeAvailable(), applyProduct(), grantPass(), Monetization.has(), Monetization.Init(), Monetization.yenMultiplier(), passCfg(), processReceipt()

### Community 140 - "5. Catalogo oggetti piazzabili"
Cohesion: 0.29
Nodes (7): 5.1 Sedute, tavoli e bancone, 5.2 Cucina e magazzino, 5.3 Decorazioni, 5.4 Pavimenti e pareti (per zona), 5.5 Livelli di ambiente, 5. Catalogo oggetti piazzabili, Pacchetto Ramen-ya (ispirato ai banconi dei ramen-ya veri)

### Community 143 - "Supplier.luau"
Cohesion: 0.43
Nodes (4): cartForMenu(), lowForMenu(), stock(), unlocked()

### Community 144 - "TableUtil.deepCopy"
Cohesion: 0.33
Nodes (6): pickType(), TableUtil.count(), TableUtil.deepCopy(), TableUtil.reconcile(), TableUtil.shuffle(), TableUtil.weightedPick()

### Community 145 - "Gifts.luau"
Cohesion: 0.53
Nodes (5): claimedSet(), elapsed(), nextGift(), screen.tick(), Format.duration()

### Community 146 - "camBasis"
Cohesion: 0.40
Nodes (5): camBasis(), cm.Camera.ScreenPointToRay(), cm.Camera.ViewportPointToRay(), cm.Camera.WorldToScreenPoint(), cm.Camera.WorldToViewportPoint()

### Community 147 - "Interaction.lockOf"
Cohesion: 0.70
Nodes (4): Interaction.lockOf(), firstLicense(), Locks.rice(), Locks.station()

### Community 148 - "floors.lua"
Cohesion: 0.60
Nodes (3): railAt(), steps(), tagged()

### Community 150 - "Sim.press"
Cohesion: 0.67
Nodes (3): casDispatch(), inputObject(), Sim.press()

### Community 151 - "fromClient"
Cohesion: 0.67
Nodes (3): cm.RunService.IsClient(), cm.RunService.IsServer(), fromClient()

### Community 154 - "8. Espansioni (zone)"
Cohesion: 0.50
Nodes (4): 8.1 Ristrutturazioni (estetiche, `reno` in `Config/Expansions.luau`), 8.2 Proporzioni, vetrate, telecamera e luce (Fase 1 del rilancio), 8.3 Interfaccia (Fase 2 del rilancio, `Config/UiTheme.luau`), 8. Espansioni (zone)

### Community 158 - "ShelfGrid.luau"
Cohesion: 0.67
Nodes (3): ShelfGrid.cell(), ShelfGrid.dims(), ShelfGrid.forIngredient()

## Knowledge Gaps
- **55 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Piano tecnico — architettura e implementazione` connect `Piano tecnico — architettura e implementazione` to `README.md`, `10. Sistemi di gioco`, `Geometry.compute`, `World.luau`?**
  _High betweenness centrality (0.086) - this node is a cross-community bridge._
- **Are the 103 inferred relationships involving `Kit.box()` (e.g. with `makeScene()` and `B.doorFrame()`) actually correct?**
  _`Kit.box()` has 103 INFERRED edges - model-reasoned connections that need verification._
- **Should `sim/client.lua` be split into smaller, more focused modules?**
  _Cohesion score 0.0392156862745098 - nodes in this community are weakly interconnected._
- **Why does `Sakura Ramen & Sushi Tycoon — Game Design Document` connect `Sakura Ramen & Sushi Tycoon — Game Design Document` to `6. Clienti`, `10. Interfaccia`, `8. Progressione`, `5. Cucina`, `9. Costruzione e decorazione`, `README.md`, `4. Rifornimento: tablet, consegne, magazzino, mensole`, `2. Il mondo`, `3. Ciclo di gioco`?**
  _High betweenness centrality (0.050) - this node is a cross-community bridge._
- **Are the 62 inferred relationships involving `Kit.cyl()` (e.g. with `makeScene()` and `B.entranceDetail()`) actually correct?**
  _`Kit.cyl()` has 62 INFERRED edges - model-reasoned connections that need verification._
- **Should `services.lua` be split into smaller, more focused modules?**
  _Cohesion score 0.025280898876404494 - nodes in this community are weakly interconnected._
- **Why does `Color.hex()` connect `Color.hex` to `Scene.luau`, `People.luau`, `Kit.box`, `Kit.new`, `Street.luau`, `step`, `Appliance.luau`, `Food.luau`, `Controllers/Interaction.luau`, `Guide.luau`, `Cards.card`, `Controllers/Audio.luau`, `Grid.luau`, `RamenYa.luau`?**
  _High betweenness centrality (0.045) - this node is a cross-community bridge._