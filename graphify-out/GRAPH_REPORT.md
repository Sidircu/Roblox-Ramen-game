# Graph Report - Roblox-Ramen-game  (2026-12-08)

## Corpus Check
- 214 files · ~334,721 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 1 file(s) not represented in the graph (top: (none) 1)

## Summary
- 2525 nodes · 6388 edges · 166 communities (107 shown, 59 thin omitted)
- Extraction: 78% EXTRACTED · 22% INFERRED · 0% AMBIGUOUS · INFERRED: 1377 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `a55ffc70`
- Run `git rev-parse HEAD` and compare to check if the graph is stale.
- Run `graphify update .` after code changes (no API cost).

## Community Hubs (Navigation)
- props
- Supply.luau
- sim/client.lua
- services.lua
- Appliance.luau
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
- Hands.luau
- 8. Progressione
- Sakura Ramen & Sushi Tycoon — Game Design Document
- Cards.card
- Hints.luau
- 5. Cucina
- Signal.luau
- 9. Costruzione e decorazione
- 10. Sistemi di gioco
- Formulas.luau
- Kit.new
- 4. Rifornimento: tablet, consegne, magazzino, mensole
- 2. Il mondo
- 3. Ciclo di gioco
- 6. Clienti
- shared_config_gameconfig
- Net/init.luau
- Sakura Ramen & Sushi Tycoon — istruzioni per Claude
- shared_locale
- Events.luau
- Ramen Shop – Piano di rilancio completo
- shared_util_color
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
- Services/Staff.luau
- Meta.luau
- Sakura Ramen & Sushi Tycoon (titolo provvisorio)
- ui_preview.py
- Controllers/Interaction.luau
- Controllers/Tutorial.luau
- boot.lua
- Controllers/Data.luau
- pdata
- Screens/Build.luau
- RamenYa.luau
- Furniture.luau
- Kit.cyl
- Neighbours.luau
- Cooking.luau
- Premium.luau
- 10. Interfaccia
- shared_config_franchise
- Placement.validate
- Day.luau
- methods.Destroy
- task.delay
- Seating.luau
- Mentor.luau
- Asset da procurare — modelli, icone e suoni
- Controllers/Data.luau
- 5. Catalogo oggetti piazzabili
- Services/Analytics.luau
- Guide.luau
- WorldUI.luau
- Logic/Missions.luau
- Color.hex
- Geometry.compute
- TimedEvents.luau
- Controllers/Lighting.luau
- runLocal
- Sim.click
- ShelfTags.luau
- Walls.luau
- TableUtil.deepCopy
- logic_spec.lua
- Sign.luau
- shared_logic_formulas
- camBasis
- Leaderboard.luau
- script_parent_parent_core
- Camera.luau
- monetization.lua
- floors.lua
- Daily.luau
- Sim.press
- fromClient
- Services/Interaction.luau
- shared_util_uid
- DayLight.luau
- ShelfGrid.luau

## God Nodes (most connected - your core abstractions)
1. `Kit.box()` - 115 edges
2. `Kit.cyl()` - 69 edges
3. `Color.hex()` - 59 edges
4. `Kit.new()` - 56 edges
5. `nc()` - 55 edges
6. `Kit.blob()` - 42 edges
7. `Scene.shell()` - 40 edges
8. `Kit.label()` - 37 edges
9. `Kit.part()` - 36 edges
10. `Kit.corner()` - 35 edges

## Surprising Connections (you probably didn't know these)
- `Preparazione a pressioni` --references--> `pay()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/server/Services/Customers.luau
- `9. Modelli procedurali e grafica` --references--> `withShape()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/shared/Models/Kit.luau
- `8. Costruzione del mondo` --references--> `deliver()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/server/Services/Supply.luau
- `Regole` --references--> `clearWindows()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/server/Services/Data.luau
- `14. Prestazioni` --references--> `quiet()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/server/Services/World.luau

## Import Cycles
- None detected.

## Communities (166 total, 59 thin omitted)

### Community 0 - "props"
Cohesion: 0.11
Nodes (32): ancestors(), bounds(), className(), cloneTree(), inGame(), isA(), kids(), methods.AddTag() (+24 more)

### Community 1 - "Supply.luau"
Cohesion: 0.18
Nodes (24): animateTruck(), boxModel(), cellFloor(), chooseSlot(), handPos(), productFit(), refreshSlot(), shelfState() (+16 more)

### Community 3 - "services.lua"
Cohesion: 0.02
Nodes (21): cm.AnalyticsService.LogCustomEvent(), cm.AnalyticsService.LogFunnelStepEvent(), cm.AnalyticsService.LogOnboardingFunnelStepEvent(), cm.AnalyticsService.LogProgressionEvent(), cm.DataStoreService.GetDataStore(), cm.DataStoreService.GetGlobalDataStore(), cm.DataStoreService.GetOrderedDataStore(), cm.Humanoid.GetAccessories() (+13 more)

### Community 4 - "Appliance.luau"
Cohesion: 0.15
Nodes (29): Appliance.addDirtyToSink(), Appliance.hasBroth(), Appliance.hasRice(), Appliance.hold(), Appliance.Init(), Appliance.load(), Appliance.needsRefill(), Appliance.sinkPile() (+21 more)

### Community 5 - "Kit.box"
Cohesion: 0.13
Nodes (40): B.doorFrame(), B.eave(), B.entranceDetail(), B.entranceNoren(), B.facadeDetail(), B.floorSkin(), B.glazing(), B.ledSign() (+32 more)

### Community 6 - "Services/Placement.luau"
Cohesion: 0.05
Nodes (67): counterSeats(), Net.fire(), Net.fireAll(), Net.fx(), Net.fxTo(), Net.invoke(), Net.notify(), Net.notifyAll() (+59 more)

### Community 7 - "Kit.new"
Cohesion: 0.15
Nodes (31): Hints.Init(), placeHolder(), UI.toast(), applyScale(), factorSet(), factorTo(), fitWindow(), hex() (+23 more)

### Community 8 - "sys"
Cohesion: 0.16
Nodes (7): load_names(), lua_list(), main(), defined(), main(), main(), read_module()

### Community 9 - "mock.lua"
Cohesion: 0.07
Nodes (19): CF.Inverse(), CF.Lerp(), children(), methods.ClearAllChildren(), methods.Destroy(), methods.FindFirstChild(), methods.FindFirstChildOfClass(), methods.FindFirstChildWhichIsA() (+11 more)

### Community 10 - "Services/Rewards.luau"
Cohesion: 0.30
Nodes (10): checkGroup(), claimGift(), claimGroup(), grant(), inGroup(), leaderstats(), onPlayer(), publishClaimed() (+2 more)

### Community 11 - "Controllers/Build.luau"
Cohesion: 0.11
Nodes (41): Build.cancel(), Build.cycleGrid(), Build.enter(), Build.exit(), Build.geometry(), Build.Init(), Build.place(), Build.removeSelected() (+33 more)

### Community 12 - "Street.luau"
Cohesion: 0.13
Nodes (41): makeScene(), shisa(), acUnit(), aframe(), balcony(), lp(), NC(), rng() (+33 more)

### Community 13 - "Food.luau"
Cohesion: 0.13
Nodes (65): baran(), blobAt(), box(), boxContents(), boxLabel(), c(), cabbage(), chashuSlice() (+57 more)

### Community 14 - "Services/Data.luau"
Cohesion: 0.14
Nodes (26): acquire(), Data.changed(), Data.get(), Data.Init(), Data.isLoaded(), Data.isOpen(), Data.newProfile(), Data.reset() (+18 more)

### Community 15 - "Piano tecnico — architettura e implementazione"
Cohesion: 0.13
Nodes (15): 11. Costruzione e griglia, 13. Rete e sicurezza, 15. Test e controlli, 16. Ordine di implementazione, 17. Rischi tecnici, 1. Strumenti e flusso di lavoro, 2. Struttura del progetto, 3. Configurazione (dati) (+7 more)

### Community 16 - "Bilanciamento — numeri, prezzi e sblocchi"
Cohesion: 0.11
Nodes (19): 10. Ricompense e meta, 11. Monetizzazione (valori predefiniti, prezzi in Robux da decidere), 1. Formule principali, 2. Ingredienti (scatole del fornitore), 3. Ricette, 4. Licenze, 6. Miglioramenti, 7. Personale (+11 more)

### Community 17 - "Hands.luau"
Cohesion: 0.21
Nodes (21): Appliance.useDishwasher(), Service.collectDirty(), Service.use(), buildVisual(), character(), Hands.add(), Hands.capacity(), Hands.clear() (+13 more)

### Community 18 - "8. Progressione"
Cohesion: 0.14
Nodes (14): 8.10 Eventi stagionali, 8.1 Valute, 8.2 Livello del ristorante (XP), 8.3 Licenze, 8.4 Miglioramenti (upgrade), 8.5 bis Cartelli "in vendita", 8.5 Espansioni, 8.6 Personale (automazione) (+6 more)

### Community 19 - "Sakura Ramen & Sushi Tycoon — Game Design Document"
Cohesion: 0.20
Nodes (10): 0. Decisioni già prese, 11. Grafica e atmosfera, 12. Monetizzazione (predisposta), 13. Priorità di realizzazione, 14. Da decidere più avanti (non blocca lo sviluppo), 1. Visione, 7. Menu e prezzi, Durata prevista (+2 more)

### Community 20 - "Cards.card"
Cohesion: 0.16
Nodes (19): paintSigns(), Cards.card(), Cards.effectText(), Cards.money(), Cards.needText(), Cards.pips(), Cards.size(), Cards.tabs() (+11 more)

### Community 21 - "Hints.luau"
Cohesion: 0.19
Nodes (9): Data.role(), aim(), badgeOn(), close(), dockButton(), Hints.Start(), open(), seen() (+1 more)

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
Nodes (22): claimDaily(), Progression.addMastery(), Progression.addXp(), Progression.priceOf(), Formulas.addXp(), Formulas.dishPrice(), Formulas.incomeMultiplier(), Formulas.levelReward() (+14 more)

### Community 28 - "Kit.new"
Cohesion: 0.25
Nodes (32): FirstPerson.Init(), Tutorial.Init(), UI.popup(), Icons.forItem(), Kit.badge(), Kit.bar(), Kit.clear(), Kit.corner() (+24 more)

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

### Community 33 - "shared_config_gameconfig"
Cohesion: 0.15
Nodes (10): Cards.fill(), BUILD.book(), BUILD.unlock(), isUnlocked(), licenseOf(), BUILD.reno(), BUILD.rooms(), expansionEntry() (+2 more)

### Community 34 - "Net/init.luau"
Cohesion: 0.83
Nodes (3): getFolder(), Net.event(), Net.func()

### Community 36 - "shared_locale"
Cohesion: 0.14
Nodes (11): Data.restaurant(), nextCityOf(), requirements(), screen.ready(), claimedSet(), elapsed(), nextGift(), screen.tick() (+3 more)

### Community 39 - "Ramen Shop – Piano di rilancio completo"
Cohesion: 0.11
Nodes (17): 10. Tutorial, 11. Monetizzazione, 12. Regole tecniche per Claude Code, 13. Fasi di lavoro (in ordine), 1. Obiettivo, 2. Problemi attuali (da risolvere), 3. Giochi di riferimento (prendere i principi, non copiare la grafica), 4. Stile visivo: COLORI ACCESI (+9 more)

### Community 48 - "shared_util_color"
Cohesion: 0.20
Nodes (3): titleOf(), Pointer:step(), shown()

### Community 49 - "World.luau"
Cohesion: 0.12
Nodes (26): 14. Prestazioni, overflowSlots(), buildEmptyLot(), buildStreet(), folder(), quiet(), themeFronts(), themeKeep() (+18 more)

### Community 50 - "Services/Plots.luau"
Cohesion: 0.18
Nodes (24): open(), claim(), dedupe(), friends(), Plots.at(), Plots.canBuild(), Plots.canWork(), Plots.data() (+16 more)

### Community 61 - "Windows.luau"
Cohesion: 0.31
Nodes (10): point(), rectOnWall(), roomSide(), split(), subtract(), Windows.box(), Windows.compute(), Windows.covers() (+2 more)

### Community 64 - "Scene.luau"
Cohesion: 0.10
Nodes (6): Footprint.subtractRect(), floorY(), holesFor(), indoorAt(), subtractAll(), zoneAt()

### Community 65 - "env.lua"
Cohesion: 0.05
Nodes (20): attrSignal(), eventOf(), hpop(), methods.GetAttributeChangedSignal(), methods.GetPropertyChangedSignal(), methods.GetTags(), methods.HasTag(), methods.IsAncestorOf() (+12 more)

### Community 66 - "People.luau"
Cohesion: 0.10
Nodes (54): pick(), apply(), Avatar.heightOf(), Avatar.normalize(), Avatar.Start(), describe(), loadAnims(), moveTo() (+46 more)

### Community 67 - "gui.lua"
Cohesion: 0.16
Nodes (40): alignOffset(), automatic(), baseSize(), charWidth(), cls(), colorStops(), constrain(), contentExtent() (+32 more)

### Community 69 - "Celebrate.levelUp"
Cohesion: 0.31
Nodes (6): Celebrate.close(), Celebrate.confetti(), Celebrate.levelUp(), Celebrate.unlocksAt(), edgeGlow(), rays()

### Community 70 - "props"
Cohesion: 0.07
Nodes (36): defaultsFor(), newInstance(), hiddenShare(), inside(), join(), applyDescription(), cm.BindableFunction.Invoke(), cm.DataModel.GetService() (+28 more)

### Community 71 - "preview.py"
Cohesion: 0.13
Nodes (11): clip_near(), list_dir(), luau_to_lua(), main(), part_faces(), read_module(), render(), render_eye() (+3 more)

### Community 72 - "Services/Customers.luau"
Cohesion: 0.06
Nodes (52): bumpCombo(), chooseOrder(), countOf(), dirtyNear(), dishKind(), eat(), entrance(), floorPos() (+44 more)

### Community 73 - "check_luau.py"
Cohesion: 0.13
Nodes (13): build_tree(), add_path(), walk(), check_blocks(), check_locale(), check_requires(), check_scopes(), load_locale() (+5 more)

### Community 74 - "build_place.py"
Cohesion: 0.17
Nodes (12): cdata(), from_fs(), from_node(), item(), main(), prop_xml(), ref(), script_class() (+4 more)

### Community 75 - "Kitchen.luau"
Cohesion: 0.32
Nodes (17): backsplash(), bowlStack(), brothPot(), cabinet(), fittedBase(), hood(), knobs(), nc() (+9 more)

### Community 76 - "sim.py"
Cohesion: 0.16
Nodes (12): luau_to_lua(), main(), make_runtime(), read(), project_entries(), run(), run_scenario(), main() (+4 more)

### Community 77 - "task.wait"
Cohesion: 0.06
Nodes (40): Sim.waitFor(), Sim.trigger(), task.wait(), use(), goTo(), cookAndServe(), goTo(), buy() (+32 more)

### Community 78 - "Services/Staff.luau"
Cohesion: 0.12
Nodes (45): carryBoxTo(), customerEntity(), deliverDish(), despawnActor(), despawnPlot(), doCollect(), doCook(), doOrder() (+37 more)

### Community 79 - "Meta.luau"
Cohesion: 0.14
Nodes (18): chainOf(), checkAchievements(), claimAchievement(), claimMission(), claimQuest(), computeOffline(), dayIndex(), daySeconds() (+10 more)

### Community 80 - "Sakura Ramen & Sushi Tycoon (titolo provvisorio)"
Cohesion: 0.20
Nodes (10): Anteprima dei modelli (senza Studio), Anteprima dell'interfaccia (senza Studio), Aprire il gioco in Roblox Studio, Controlli, Documenti, Pubblicare il gioco su Roblox, Robux, suoni, modelli, Sakura Ramen & Sushi Tycoon (titolo provvisorio) (+2 more)

### Community 81 - "ui_preview.py"
Cohesion: 0.12
Nodes (21): backdrop(), Canvas, cmap(), draw_element(), draw_text(), emoji_image(), fill_image(), font() (+13 more)

### Community 82 - "Controllers/Interaction.luau"
Cohesion: 0.10
Nodes (29): actionText(), aimingCenter(), castAt(), findTarget(), handsKind(), hrp(), inRange(), Interaction.highlightRecipe() (+21 more)

### Community 83 - "Controllers/Tutorial.luau"
Cohesion: 0.10
Nodes (41): 12. Interfaccia e lingue, advance(), clearPortrait(), deviceKey(), dockButton(), finish(), goalText(), greenCard() (+33 more)

### Community 84 - "boot.lua"
Cohesion: 0.19
Nodes (17): child(), joinArgs(), nodeAt(), print(), props(), relPath(), require(), runScript() (+9 more)

### Community 86 - "Controllers/Data.luau"
Cohesion: 0.09
Nodes (44): Data.canBuild(), Data.m(), Data.plotAttr(), Data.plotFolder(), Data.w(), Data.wallet(), Kit.bump(), ambienceText() (+36 more)

### Community 89 - "pdata"
Cohesion: 0.15
Nodes (22): Appliance.willHave(), Service.availableMenu(), autoRestockPlot(), deliver(), deliveryLoop(), deliveryTime(), dropSpots(), freeDropSpot() (+14 more)

### Community 91 - "Screens/Build.luau"
Cohesion: 0.16
Nodes (7): itemLocked(), renderTabs(), Screen.open(), Screen.refresh(), selectedEntry(), visibleItem(), zoneHere()

### Community 92 - "RamenYa.luau"
Cohesion: 0.26
Nodes (9): banner(), bowlArt(), high(), label(), nc(), pendant(), point(), posterRow() (+1 more)

### Community 93 - "Furniture.luau"
Cohesion: 0.38
Nodes (14): chair(), condiments(), counter(), cushion(), goldTable(), ledgeProps(), nc(), placeSetting() (+6 more)

### Community 94 - "Kit.cyl"
Cohesion: 0.25
Nodes (20): bonsai(), chochin(), foliage(), frame(), lanternString(), maneki(), neon(), noren() (+12 more)

### Community 95 - "Neighbours.luau"
Cohesion: 0.33
Nodes (6): apply(), hereX(), Neighbours.step(), setNpc(), setPlot(), setting()

### Community 96 - "Cooking.luau"
Cohesion: 0.17
Nodes (20): broadcast(), Cooking.addTicket(), Cooking.clearTickets(), Cooking.Init(), Cooking.isRecipeInProgress(), Cooking.markTicket(), Cooking.maxTickets(), Cooking.readyDishes() (+12 more)

### Community 97 - "Premium.luau"
Cohesion: 0.27
Nodes (19): Cards.section(), boostLeft(), BUILD.boost(), BUILD.coins(), BUILD.free(), BUILD.pass(), BUILD.style(), card() (+11 more)

### Community 98 - "10. Interfaccia"
Cohesion: 0.40
Nodes (5): 10. Interfaccia, Guida dell'ordine, Oggetti in mano, Telecamera e comandi, Tutorial

### Community 100 - "Placement.validate"
Cohesion: 0.17
Nodes (21): Placement.near(), Footprint.axes(), Footprint.bounds(), Footprint.corners(), Footprint.insideRects(), Footprint.new(), Footprint.overlaps(), Footprint.pointIn() (+13 more)

### Community 101 - "Day.luau"
Cohesion: 0.29
Nodes (8): Day.broadcast(), Day.Init(), Day.isNight(), Day.setClock(), Day.Start(), finish(), moveSun(), payload()

### Community 102 - "methods.Destroy"
Cohesion: 0.22
Nodes (10): fireIf(), methods.ClearAllChildren(), methods.Destroy(), methods.GetChildren(), methods.SetAttribute(), typeof(), checkStorable(), cm.AnalyticsService.LogEconomyEvent() (+2 more)

### Community 103 - "task.delay"
Cohesion: 0.12
Nodes (19): toClient(), hpush(), less(), methods.FindFirstChild(), methods.FindFirstDescendant(), methods.WaitForChild(), pack(), schedule() (+11 more)

### Community 104 - "Seating.luau"
Cohesion: 0.18
Nodes (11): busy(), closestPoint(), free(), gap(), Seating.find(), Seating.freeCount(), Seating.Init(), Seating.list() (+3 more)

### Community 105 - "Mentor.luau"
Cohesion: 0.31
Nodes (11): apply(), leave(), loop(), Mentor.Init(), Mentor.step(), ownerRoot(), postKey(), postOf() (+3 more)

### Community 106 - "Asset da procurare — modelli, icone e suoni"
Cohesion: 0.25
Nodes (7): Asset da procurare — modelli, icone e suoni, Come si sostituisce un modello, Icone dell'interfaccia, Piatti, Priorità, Stile, Suoni e musica

### Community 107 - "Controllers/Data.luau"
Cohesion: 0.21
Nodes (6): Data.applyLanguage(), Data.Init(), Data.isMine(), Data.plotId(), Data.Start(), Locale.set()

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
Cohesion: 0.07
Nodes (50): 5. Controller del client, runTrain(), ambienceLoop(), applyGroups(), Audio.attachTrain(), Audio.play(), Audio.Start(), Audio.step() (+42 more)

### Community 119 - "Geometry.compute"
Cohesion: 0.22
Nodes (9): 7. Salvataggi, Regole, Replica al client, Schema (versione 1), clearWindows(), World.ctx(), Geometry.compute(), Geometry.ctx() (+1 more)

### Community 120 - "TimedEvents.luau"
Cohesion: 0.31
Nodes (5): newestOrder(), ready(), roll(), Service.urgent(), tick()

### Community 121 - "Controllers/Lighting.luau"
Cohesion: 0.29
Nodes (7): color3(), LightingC.apply(), LightingC.Init(), LightingC.Start(), setAll(), track(), DayLight.lightsOn()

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
Cohesion: 0.50
Nodes (4): TableUtil.count(), TableUtil.deepCopy(), TableUtil.reconcile(), TableUtil.shuffle()

### Community 133 - "logic_spec.lua"
Cohesion: 0.09
Nodes (6): cartForMenu(), lowForMenu(), stock(), unlocked(), SelfTest.run(), waitFor()

### Community 134 - "Sign.luau"
Cohesion: 0.10
Nodes (25): hex(), keepReadable(), paintPreview(), priceOf(), Cosmetics.bowlOf(), Cosmetics.buy(), Cosmetics.Init(), Cosmetics.owns() (+17 more)

### Community 138 - "shared_logic_formulas"
Cohesion: 0.27
Nodes (13): applyProduct(), celebrate(), checkPasses(), giveOnce(), grantPass(), Monetization.devGrant(), Monetization.has(), Monetization.Init() (+5 more)

### Community 140 - "camBasis"
Cohesion: 0.40
Nodes (5): camBasis(), cm.Camera.ScreenPointToRay(), cm.Camera.ViewportPointToRay(), cm.Camera.WorldToScreenPoint(), cm.Camera.WorldToViewportPoint()

### Community 143 - "Leaderboard.luau"
Cohesion: 0.39
Nodes (7): 4. Servizi del server, fetch(), Leaderboard.Init(), Leaderboard.Start(), nameOf(), submit(), valueOf()

### Community 144 - "script_parent_parent_core"
Cohesion: 0.15
Nodes (12): Ambient.Start(), offset(), track(), source(), strip(), Thumbs.add(), Thumbs.enabled(), Thumbs.later() (+4 more)

### Community 145 - "Camera.luau"
Cohesion: 0.07
Nodes (49): Camera.apply(), Camera.applyRoofs(), Camera.currentFloor(), Camera.isFirstPerson(), Camera.isIndoors(), Camera.mode(), Camera.scaleTurn(), Camera.setBuildView() (+41 more)

### Community 147 - "monetization.lua"
Cohesion: 0.22
Nodes (5): celebrated(), lastNotice(), heard(), Sim.eventsFor(), Sim.noticesFor()

### Community 148 - "floors.lua"
Cohesion: 0.60
Nodes (3): railAt(), steps(), tagged()

### Community 149 - "Daily.luau"
Cohesion: 0.48
Nodes (5): screen.claimable(), screen.ready(), screen.streak(), state(), today()

### Community 150 - "Sim.press"
Cohesion: 0.67
Nodes (3): casDispatch(), inputObject(), Sim.press()

### Community 151 - "fromClient"
Cohesion: 0.67
Nodes (3): cm.RunService.IsClient(), cm.RunService.IsServer(), fromClient()

### Community 156 - "Services/Interaction.luau"
Cohesion: 0.47
Nodes (3): Interaction.Init(), sizeMargin(), targetPosition()

### Community 158 - "shared_util_uid"
Cohesion: 0.47
Nodes (4): allowed(), Dev.Init(), Dev.Start(), run()

### Community 159 - "DayLight.luau"
Cohesion: 0.53
Nodes (5): DayLight.keys(), DayLight.look(), DayLight.rgb(), DayLight.sunClock(), interp()

### Community 161 - "ShelfGrid.luau"
Cohesion: 0.67
Nodes (3): ShelfGrid.cell(), ShelfGrid.dims(), ShelfGrid.forIngredient()

## Knowledge Gaps
- **59 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Piano tecnico — architettura e implementazione` connect `Piano tecnico — architettura e implementazione` to `Leaderboard.luau`, `World.luau`, `Controllers/Tutorial.luau`, `Color.hex`, `Geometry.compute`, `10. Sistemi di gioco`, `README.md`?**
  _High betweenness centrality (0.065) - this node is a cross-community bridge._
- **Are the 110 inferred relationships involving `Kit.box()` (e.g. with `makeScene()` and `B.doorFrame()`) actually correct?**
  _`Kit.box()` has 110 INFERRED edges - model-reasoned connections that need verification._
- **Should `props` be split into smaller, more focused modules?**
  _Cohesion score 0.11491935483870967 - nodes in this community are weakly interconnected._
- **Why does `Color.hex()` connect `Kit.box` to `Premium.luau`, `People.luau`, `Color.luau`, `Appliance.luau`, `Sign.luau`, `Kit.new`, `Controllers/Build.luau`, `Street.luau`, `Food.luau`, `RamenYa.luau`, `Controllers/Interaction.luau`, `Guide.luau`, `WorldUI.luau`, `Cards.card`, `Color.hex`, `Kit.new`?**
  _High betweenness centrality (0.035) - this node is a cross-community bridge._
- **Are the 66 inferred relationships involving `Kit.cyl()` (e.g. with `makeScene()` and `B.entranceDetail()`) actually correct?**
  _`Kit.cyl()` has 66 INFERRED edges - model-reasoned connections that need verification._
- **Should `sim/client.lua` be split into smaller, more focused modules?**
  _Cohesion score 0.0392156862745098 - nodes in this community are weakly interconnected._
- **Why does `Sakura Ramen & Sushi Tycoon — Game Design Document` connect `Sakura Ramen & Sushi Tycoon — Game Design Document` to `6. Clienti`, `10. Interfaccia`, `8. Progressione`, `README.md`, `5. Cucina`, `9. Costruzione e decorazione`, `4. Rifornimento: tablet, consegne, magazzino, mensole`, `2. Il mondo`, `3. Ciclo di gioco`?**
  _High betweenness centrality (0.024) - this node is a cross-community bridge._