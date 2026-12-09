# Graph Report - Roblox-Ramen-game  (2026-12-09)

## Corpus Check
- 215 files · ~344,590 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 1 file(s) not represented in the graph (top: (none) 1)

## Summary
- 2551 nodes · 6415 edges · 184 communities (122 shown, 62 thin omitted)
- Extraction: 79% EXTRACTED · 21% INFERRED · 0% AMBIGUOUS · INFERRED: 1377 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `d6f62a3e`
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
- Scene.luau
- 5. Cucina
- Signal.luau
- 9. Costruzione e decorazione
- 10. Sistemi di gioco
- Formulas.luau
- UI.luau
- 4. Rifornimento: tablet, consegne, magazzino, mensole
- 2. Il mondo
- 3. Ciclo di gioco
- 6. Clienti
- Economy.luau
- Net/init.luau
- Sakura Ramen & Sushi Tycoon — istruzioni per Claude
- shared_locale
- Events.luau
- Ramen Shop – Piano di rilancio completo
- Daily.luau
- World.luau
- Services/Plots.luau
- Windows.luau
- Furniture.luau
- env.lua
- People.luau
- gui.lua
- UI/Kit.luau
- props
- preview.py
- Services/Customers.luau
- check_luau.py
- build_place.py
- Kitchen.luau
- sim.py
- progression.lua
- Services/Staff.luau
- Meta.luau
- Sakura Ramen & Sushi Tycoon (titolo provvisorio)
- ui_preview.py
- Controllers/Interaction.luau
- Controllers/Tutorial.luau
- boot.lua
- HUD.luau
- render.js
- shared_net
- RamenYa.luau
- Net.luau
- Kit.cyl
- task.wait
- Cooking.luau
- Premium.luau
- 10. Interfaccia
- Progression.luau
- Placement.validate
- Day.luau
- typeof
- schedule
- Seating.luau
- Celebrate.levelUp
- Asset da procurare — modelli, icone e suoni
- Controllers/Data.luau
- 5. Catalogo oggetti piazzabili
- Services/Analytics.luau
- Logic/Shop.luau
- Guide.luau
- Logic/Missions.luau
- Color.hex
- props
- shelfState
- Controllers/Lighting.luau
- runLocal
- Sim.click
- pdata
- Walls.luau
- Economy.spend
- SignColors.luau
- shared_logic_formulas
- Services/Signs.luau
- Leaderboard.luau
- Registry.luau
- Sim.addPlayer
- monetization.lua
- floors.lua
- WorldUI.luau
- Sign.luau
- 11. Monetizzazione (Fase 7 del rilancio; prezzi in Robux da decidere)
- scenarios/tutorial.lua
- shared_config_ingredients
- DayLight.luau
- Registry.food
- Menu.luau
- Thumbs.luau
- Service.serve
- methods.Destroy
- 8. Espansioni (zone)
- Ambience.compute
- cloneTree
- script_parent_parent_core
- Placement.buyCounterSeat
- Screens/Franchise.luau
- Gifts.luau
- camBasis
- copyArgs
- Sim.press
- fromClient
- 7. Salvataggi
- methods.GetTags
- review
- methods.RemoveTag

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
- `Regole` --references--> `clearWindows()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/server/Services/Data.luau
- `8. Costruzione del mondo` --references--> `deliver()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/server/Services/Supply.luau
- `9. Modelli procedurali e grafica` --references--> `withShape()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/shared/Models/Kit.luau
- `Preparazione a pressioni` --references--> `pay()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/server/Services/Customers.luau
- `Giornata ed economia` --references--> `finish()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/server/Services/Day.luau

## Import Cycles
- None detected.

## Communities (184 total, 62 thin omitted)

### Community 0 - "props"
Cohesion: 0.20
Nodes (18): bounds(), className(), isA(), methods.FindFirstAncestorOfClass(), methods.FindFirstAncestorWhichIsA(), methods.FindFirstChildWhichIsA(), methods.GetBoundingBox(), methods.GetDescendants() (+10 more)

### Community 1 - "Supply.luau"
Cohesion: 0.16
Nodes (26): animateTruck(), autoRestockPlot(), boxModel(), deliver(), deliveryLoop(), deliveryTime(), dropSpots(), freeDropSpot() (+18 more)

### Community 3 - "services.lua"
Cohesion: 0.03
Nodes (13): cm.DataStoreService.GetDataStore(), cm.DataStoreService.GetGlobalDataStore(), cm.DataStoreService.GetOrderedDataStore(), cm.MemoryStoreService.GetQueue(), cm.MemoryStoreService.GetSortedMap(), cm.Player.Kick(), cm.Players.GetPlayerByUserId(), cm.Players.GetPlayerFromCharacter() (+5 more)

### Community 4 - "Appliance.luau"
Cohesion: 0.16
Nodes (27): Appliance.addDirtyToSink(), Appliance.hasBroth(), Appliance.hasRice(), Appliance.hold(), Appliance.Init(), Appliance.needsRefill(), Appliance.sinkPile(), Appliance.Start() (+19 more)

### Community 5 - "Kit.box"
Cohesion: 0.11
Nodes (48): B.doorFrame(), B.eave(), B.entranceDetail(), B.entranceNoren(), B.facadeDetail(), B.floorSkin(), B.glazing(), B.ledSign() (+40 more)

### Community 6 - "Services/Placement.luau"
Cohesion: 0.22
Nodes (21): buildPlot(), canAfford(), changed(), checkVetoes(), children(), despawn(), findEntry(), itemUnlocked() (+13 more)

### Community 7 - "Kit.new"
Cohesion: 0.24
Nodes (33): FirstPerson.Init(), Hints.Init(), Tutorial.Init(), placeHolder(), UI.popup(), UI.toast(), Cards.money(), Kit.button() (+25 more)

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
Cohesion: 0.10
Nodes (40): Build.cancel(), Build.cycleGrid(), Build.enter(), Build.exit(), Build.geometry(), Build.Init(), Build.place(), Build.removeSelected() (+32 more)

### Community 12 - "Street.luau"
Cohesion: 0.18
Nodes (32): dishCup(), acUnit(), aframe(), balcony(), lp(), NC(), rng(), S.bicycle() (+24 more)

### Community 13 - "Food.luau"
Cohesion: 0.13
Nodes (65): baran(), blobAt(), box(), boxContents(), boxLabel(), c(), cabbage(), chashuSlice() (+57 more)

### Community 14 - "Services/Data.luau"
Cohesion: 0.14
Nodes (17): acquire(), Data.isOpen(), Data.newProfile(), Data.reset(), Data.save(), Data.saveNow(), Data.Start(), Data.storeAvailable() (+9 more)

### Community 15 - "Piano tecnico — architettura e implementazione"
Cohesion: 0.13
Nodes (15): 11. Costruzione e griglia, 13. Rete e sicurezza, 15. Test e controlli, 16. Ordine di implementazione, 17. Rischi tecnici, 1. Strumenti e flusso di lavoro, 2. Struttura del progetto, 3. Configurazione (dati) (+7 more)

### Community 16 - "Bilanciamento — numeri, prezzi e sblocchi"
Cohesion: 0.14
Nodes (14): 10. Ricompense e meta, 1. Formule principali, 2. Ingredienti (scatole del fornitore), 3. Ricette, 4. Licenze, 6. Miglioramenti, 7. Personale, 9. Clienti (+6 more)

### Community 17 - "Hands.luau"
Cohesion: 0.20
Nodes (23): Appliance.load(), Appliance.useDishwasher(), Service.collectDirty(), Service.use(), buildVisual(), character(), Hands.add(), Hands.capacity() (+15 more)

### Community 18 - "8. Progressione"
Cohesion: 0.14
Nodes (14): 8.10 Eventi stagionali, 8.1 Valute, 8.2 Livello del ristorante (XP), 8.3 Licenze, 8.4 Miglioramenti (upgrade), 8.5 bis Cartelli "in vendita", 8.5 Espansioni, 8.6 Personale (automazione) (+6 more)

### Community 19 - "Sakura Ramen & Sushi Tycoon — Game Design Document"
Cohesion: 0.20
Nodes (10): 0. Decisioni già prese, 11. Grafica e atmosfera, 12. Monetizzazione, 13. Priorità di realizzazione, 14. Da decidere più avanti (non blocca lo sviluppo), 1. Visione, 7. Menu e prezzi, Durata prevista (+2 more)

### Community 20 - "Cards.card"
Cohesion: 0.15
Nodes (26): Cards.card(), Cards.effectText(), Cards.fill(), Cards.needText(), Cards.pips(), Cards.section(), Cards.size(), Cards.tabs() (+18 more)

### Community 21 - "Scene.luau"
Cohesion: 0.08
Nodes (10): World.surfaceOf(), Footprint.subtractRect(), facadeColor(), floorY(), holesFor(), indoorAt(), Scene.surfaceOf(), style() (+2 more)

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
Cohesion: 0.16
Nodes (18): Progression.addMastery(), Progression.addXp(), Progression.priceOf(), Formulas.addXp(), Formulas.dishPrice(), Formulas.levelReward(), Formulas.masteryLevel(), Formulas.offlineEarnings() (+10 more)

### Community 28 - "UI.luau"
Cohesion: 0.10
Nodes (30): active(), clearViews(), FirstPerson.cursorFree(), FirstPerson.Start(), setHeldLabels(), shortcut(), supplierKey(), syncViews() (+22 more)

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

### Community 33 - "Economy.luau"
Cohesion: 0.21
Nodes (13): drawJars(), Economy.add(), Economy.boostActive(), Economy.collectTips(), Economy.ledgerOf(), Economy.multiplier(), Economy.redrawJars(), Economy.resetLedger() (+5 more)

### Community 34 - "Net/init.luau"
Cohesion: 0.83
Nodes (3): getFolder(), Net.event(), Net.func()

### Community 36 - "shared_locale"
Cohesion: 0.15
Nodes (7): launch(), Phone.open(), go(), cartForMenu(), lowForMenu(), stock(), unlocked()

### Community 39 - "Ramen Shop – Piano di rilancio completo"
Cohesion: 0.11
Nodes (17): 10. Tutorial, 11. Monetizzazione, 12. Regole tecniche per Claude Code, 13. Fasi di lavoro (in ordine), 1. Obiettivo, 2. Problemi attuali (da risolvere), 3. Giochi di riferimento (prendere i principi, non copiare la grafica), 4. Stile visivo: COLORI ACCESI (+9 more)

### Community 48 - "Daily.luau"
Cohesion: 0.60
Nodes (5): screen.claimable(), screen.ready(), screen.streak(), state(), today()

### Community 49 - "World.luau"
Cohesion: 0.14
Nodes (25): 14. Prestazioni, overflowSlots(), buildEmptyLot(), buildStreet(), folder(), quiet(), themeFronts(), themeKeep() (+17 more)

### Community 50 - "Services/Plots.luau"
Cohesion: 0.18
Nodes (24): claim(), dedupe(), friends(), Plots.at(), Plots.canBuild(), Plots.canWork(), Plots.data(), Plots.fire() (+16 more)

### Community 61 - "Windows.luau"
Cohesion: 0.18
Nodes (15): clearWindows(), World.ctx(), Geometry.compute(), Geometry.ctx(), Geometry.stairs(), point(), rectOnWall(), roomSide() (+7 more)

### Community 64 - "Furniture.luau"
Cohesion: 0.38
Nodes (14): chair(), condiments(), counter(), cushion(), goldTable(), ledgeProps(), nc(), placeSetting() (+6 more)

### Community 65 - "env.lua"
Cohesion: 0.06
Nodes (9): attrSignal(), eventOf(), methods.GetAttributeChangedSignal(), methods.GetPropertyChangedSignal(), newSignal(), propSignal(), SignalMT:Connect(), SignalMT:ConnectParallel() (+1 more)

### Community 66 - "People.luau"
Cohesion: 0.10
Nodes (53): apply(), Avatar.heightOf(), Avatar.normalize(), Avatar.Start(), describe(), loadAnims(), moveTo(), Npc.acquireCustomer() (+45 more)

### Community 67 - "gui.lua"
Cohesion: 0.16
Nodes (40): alignOffset(), automatic(), baseSize(), charWidth(), cls(), colorStops(), constrain(), contentExtent() (+32 more)

### Community 69 - "UI/Kit.luau"
Cohesion: 0.22
Nodes (19): applyScale(), factorSet(), factorTo(), fitWindow(), Kit.attention(), Kit.badge(), Kit.bar(), Kit.bump() (+11 more)

### Community 70 - "props"
Cohesion: 0.08
Nodes (28): task.delay(), applyDescription(), cm.BindableFunction.Invoke(), cm.Debris.AddItem(), cm.Humanoid.AddAccessory(), cm.Humanoid.ChangeState(), cm.Humanoid.GetAccessories(), cm.Humanoid.GetAppliedDescription() (+20 more)

### Community 71 - "preview.py"
Cohesion: 0.13
Nodes (11): clip_near(), list_dir(), luau_to_lua(), main(), part_faces(), read_module(), render(), render_eye() (+3 more)

### Community 72 - "Services/Customers.luau"
Cohesion: 0.14
Nodes (17): dishKind(), eat(), entrance(), floorPos(), leaveRestaurant(), patienceTick(), release(), run() (+9 more)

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

### Community 77 - "progression.lua"
Cohesion: 0.20
Nodes (22): Sim.waitFor(), buy(), claim(), clearDirty(), cook(), free(), furnish(), goTo() (+14 more)

### Community 78 - "Services/Staff.luau"
Cohesion: 0.06
Nodes (67): apply(), hereX(), Neighbours.step(), setNpc(), setPlot(), setting(), Cosmetics.bowlOf(), Cosmetics.buy() (+59 more)

### Community 79 - "Meta.luau"
Cohesion: 0.17
Nodes (21): chainOf(), checkAchievements(), claimAchievement(), claimDaily(), claimMission(), claimQuest(), computeOffline(), dayIndex() (+13 more)

### Community 80 - "Sakura Ramen & Sushi Tycoon (titolo provvisorio)"
Cohesion: 0.18
Nodes (11): Anteprima dei modelli (senza Studio), Anteprima dell'interfaccia (senza Studio), Aprire il gioco in Roblox Studio, Controlli, Documenti, Icona e miniature, Pubblicare il gioco su Roblox, Robux, suoni, modelli (+3 more)

### Community 81 - "ui_preview.py"
Cohesion: 0.12
Nodes (21): backdrop(), Canvas, cmap(), draw_element(), draw_text(), emoji_image(), fill_image(), font() (+13 more)

### Community 82 - "Controllers/Interaction.luau"
Cohesion: 0.07
Nodes (50): Camera.apply(), Camera.applyRoofs(), Camera.currentFloor(), Camera.isFirstPerson(), Camera.isIndoors(), Camera.mode(), Camera.scaleTurn(), Camera.setBuildView() (+42 more)

### Community 83 - "Controllers/Tutorial.luau"
Cohesion: 0.05
Nodes (62): 12. Interfaccia e lingue, Data.role(), aim(), badgeOn(), close(), dockButton(), Hints.Start(), open() (+54 more)

### Community 84 - "boot.lua"
Cohesion: 0.20
Nodes (16): child(), joinArgs(), nodeAt(), print(), props(), relPath(), require(), runScript() (+8 more)

### Community 86 - "HUD.luau"
Cohesion: 0.10
Nodes (49): Data.canBuild(), Data.m(), Data.plotAttr(), Data.plotFolder(), Data.w(), Data.wallet(), Kit.press(), ambienceText() (+41 more)

### Community 89 - "render.js"
Cohesion: 0.12
Nodes (11): { chromium }, ensureFont(), { execSync }, FONT, fs, JOBS, main(), os (+3 more)

### Community 91 - "shared_net"
Cohesion: 0.11
Nodes (23): paintSigns(), Icons.forItem(), Kit.clear(), itemCard(), itemLocked(), renderItems(), renderTabs(), Screen.open() (+15 more)

### Community 92 - "RamenYa.luau"
Cohesion: 0.27
Nodes (9): banner(), bowlArt(), high(), label(), nc(), pendant(), pitcher(), point() (+1 more)

### Community 93 - "Net.luau"
Cohesion: 0.13
Nodes (13): Net.fire(), Net.fireAll(), Net.fx(), Net.fxTo(), Net.invoke(), Net.notifyAll(), Net.num(), Net.on() (+5 more)

### Community 94 - "Kit.cyl"
Cohesion: 0.28
Nodes (16): bonsai(), chochin(), foliage(), frame(), lanternString(), maneki(), neon(), noren() (+8 more)

### Community 95 - "task.wait"
Cohesion: 0.08
Nodes (16): Sim.trigger(), task.wait(), use(), goTo(), cookAndServe(), goTo(), goTo(), use() (+8 more)

### Community 96 - "Cooking.luau"
Cohesion: 0.17
Nodes (19): broadcast(), Cooking.addTicket(), Cooking.clearTickets(), Cooking.isRecipeInProgress(), Cooking.markTicket(), Cooking.maxTickets(), Cooking.readyDishes(), Cooking.removeTicket() (+11 more)

### Community 97 - "Premium.luau"
Cohesion: 0.31
Nodes (7): boostLeft(), dailyReady(), freeCount(), groupState(), ownsPass(), robux(), screen.giftReady()

### Community 98 - "10. Interfaccia"
Cohesion: 0.40
Nodes (5): 10. Interfaccia, Guida dell'ordine, Oggetti in mano, Telecamera e comandi, Tutorial

### Community 99 - "Progression.luau"
Cohesion: 0.24
Nodes (15): Net.notify(), Placement.revalidate(), buyAd(), buyExpansion(), buyLicense(), buyUpgrade(), payer(), Progression.addReview() (+7 more)

### Community 100 - "Placement.validate"
Cohesion: 0.17
Nodes (21): Placement.near(), Footprint.axes(), Footprint.bounds(), Footprint.corners(), Footprint.insideRects(), Footprint.new(), Footprint.overlaps(), Footprint.pointIn() (+13 more)

### Community 101 - "Day.luau"
Cohesion: 0.26
Nodes (9): Day.broadcast(), Day.Init(), Day.isNight(), Day.isPeak(), Day.setClock(), Day.Start(), finish(), moveSun() (+1 more)

### Community 102 - "typeof"
Cohesion: 0.22
Nodes (9): typeof(), checkStorable(), cm.AnalyticsService.LogCustomEvent(), cm.AnalyticsService.LogEconomyEvent(), cm.AnalyticsService.LogFunnelStepEvent(), cm.AnalyticsService.LogOnboardingFunnelStepEvent(), cm.AnalyticsService.LogProgressionEvent(), encode() (+1 more)

### Community 103 - "schedule"
Cohesion: 0.20
Nodes (12): Sim.runScenario(), toClient(), hpop(), hpush(), less(), pack(), resume(), schedule() (+4 more)

### Community 104 - "Seating.luau"
Cohesion: 0.16
Nodes (11): busy(), closestPoint(), free(), gap(), Seating.find(), Seating.freeCount(), Seating.Init(), Seating.list() (+3 more)

### Community 105 - "Celebrate.levelUp"
Cohesion: 0.18
Nodes (9): Celebrate.close(), Celebrate.confetti(), Celebrate.levelUp(), Celebrate.unlocksAt(), edgeGlow(), rays(), Kit.accent(), Pointer:step() (+1 more)

### Community 106 - "Asset da procurare — modelli, icone e suoni"
Cohesion: 0.25
Nodes (7): Asset da procurare — modelli, icone e suoni, Come si sostituisce un modello, Icone dell'interfaccia, Piatti, Priorità, Stile, Suoni e musica

### Community 107 - "Controllers/Data.luau"
Cohesion: 0.13
Nodes (10): Data.applyLanguage(), Data.Init(), Data.isMine(), Data.plotId(), Data.Start(), kick(), Locale.name(), Locale.resolve() (+2 more)

### Community 109 - "5. Catalogo oggetti piazzabili"
Cohesion: 0.29
Nodes (7): 5.1 Sedute, tavoli e bancone, 5.2 Cucina e magazzino, 5.3 Decorazioni, 5.4 Pavimenti e pareti (per zona), 5.5 Livelli di ambiente, 5. Catalogo oggetti piazzabili, Pacchetto Ramen-ya (ispirato ai banconi dei ramen-ya veri)

### Community 110 - "Services/Analytics.luau"
Cohesion: 0.38
Nodes (9): Analytics.levelUp(), Analytics.sakura(), Analytics.sink(), Analytics.source(), Analytics.Start(), Analytics.step(), flush(), isPlayer() (+1 more)

### Community 115 - "Logic/Shop.luau"
Cohesion: 0.38
Nodes (10): finish(), level(), Shop.ad(), Shop.buyable(), Shop.counterSeat(), Shop.expansion(), Shop.hire(), Shop.license() (+2 more)

### Community 116 - "Guide.luau"
Cohesion: 0.24
Nodes (14): clearMarks(), distance(), Guide.close(), Guide.hide(), Guide.open(), Guide.refresh(), Guide.show(), hands() (+6 more)

### Community 117 - "Logic/Missions.luau"
Cohesion: 0.25
Nodes (6): Missions.progress(), Missions.reward(), Missions.target(), Missions.text(), Missions.value(), tidy()

### Community 118 - "Color.hex"
Cohesion: 0.05
Nodes (60): 5. Controller del client, runTrain(), ambienceLoop(), applyGroups(), Audio.attachTrain(), Audio.play(), Audio.Start(), Audio.step() (+52 more)

### Community 119 - "props"
Cohesion: 0.19
Nodes (14): ancestors(), inGame(), methods.FindFirstAncestor(), methods.FindFirstChild(), methods.FindFirstDescendant(), methods.GetFullName(), methods.GetScale(), methods.IsAncestorOf() (+6 more)

### Community 120 - "shelfState"
Cohesion: 0.23
Nodes (12): Appliance.willHave(), Cooking.Init(), Service.availableMenu(), Placement.addVeto(), chooseSlot(), shelfState(), Supply.canShelve(), Supply.findShelfWith() (+4 more)

### Community 121 - "Controllers/Lighting.luau"
Cohesion: 0.29
Nodes (7): color3(), LightingC.apply(), LightingC.Init(), LightingC.Start(), setAll(), track(), DayLight.lightsOn()

### Community 123 - "runLocal"
Cohesion: 0.53
Nodes (6): clientRequire(), envFor(), props(), relPath(), runLocal(), Sim.startClient()

### Community 125 - "Sim.click"
Cohesion: 0.50
Nodes (4): buttonOf(), guiOf(), Sim.click(), Sim.findText()

### Community 126 - "pdata"
Cohesion: 0.20
Nodes (12): chooseOrder(), countOf(), leaveDirty(), pdata(), pickType(), serveQueue(), Service.trySpawn(), spawnLoop() (+4 more)

### Community 127 - "Walls.luau"
Cohesion: 0.39
Nodes (8): Placement.wallSpot(), cut(), floorCells(), key(), merge(), Walls.along(), Walls.compute(), Walls.distance()

### Community 132 - "Economy.spend"
Cohesion: 0.20
Nodes (14): Data.changed(), Data.get(), Data.Init(), Data.isLoaded(), Data.snapshot(), Data.waitFor(), Data.worldOf(), payload() (+6 more)

### Community 134 - "SignColors.luau"
Cohesion: 0.47
Nodes (9): linear(), SignColors.contrast(), SignColors.face(), SignColors.luminance(), SignColors.pick(), SignColors.readable(), SignColors.readableOn(), SignColors.rgb() (+1 more)

### Community 138 - "shared_logic_formulas"
Cohesion: 0.24
Nodes (13): applyProduct(), celebrate(), checkPasses(), giveOnce(), grantPass(), Monetization.devGrant(), Monetization.has(), Monetization.Init() (+5 more)

### Community 140 - "Services/Signs.luau"
Cohesion: 0.48
Nodes (5): refilter(), Service.clean(), Service.filter(), Service.Init(), Service.set()

### Community 143 - "Leaderboard.luau"
Cohesion: 0.39
Nodes (7): 4. Servizi del server, fetch(), Leaderboard.Init(), Leaderboard.Start(), nameOf(), submit(), valueOf()

### Community 144 - "Registry.luau"
Cohesion: 0.19
Nodes (5): SelfTest.run(), waitFor(), fitOverride(), override(), Registry.build()

### Community 145 - "Sim.addPlayer"
Cohesion: 0.22
Nodes (7): hiddenShare(), inside(), join(), join(), letters(), sign(), Sim.addPlayer()

### Community 147 - "monetization.lua"
Cohesion: 0.17
Nodes (7): celebrated(), lastNotice(), goTo(), heard(), join(), Sim.eventsFor(), Sim.noticesFor()

### Community 148 - "floors.lua"
Cohesion: 0.60
Nodes (3): railAt(), steps(), tagged()

### Community 149 - "WorldUI.luau"
Cohesion: 0.33
Nodes (8): icons(), make(), makeCustomer(), outline(), setBar(), updateEntity(), updateStaff(), WorldUI.Start()

### Community 150 - "Sign.luau"
Cohesion: 0.28
Nodes (4): hex(), keepReadable(), paintPreview(), priceOf()

### Community 151 - "11. Monetizzazione (Fase 7 del rilancio; prezzi in Robux da decidere)"
Cohesion: 0.29
Nodes (7): 11. Monetizzazione (Fase 7 del rilancio; prezzi in Robux da decidere), Estetici (gettoni 🌸, `Config/Cosmetics.luau`), Game pass (si comprano una volta), Icona e miniature (`assets/marketing`), Pagamenti sicuri (`Services/Monetization`, ProcessReceipt), Premi gratis (scheda Gratis), Prodotti (si ricomprano)

### Community 158 - "shared_config_ingredients"
Cohesion: 0.38
Nodes (4): allowed(), Dev.Init(), Dev.Start(), run()

### Community 159 - "DayLight.luau"
Cohesion: 0.53
Nodes (5): DayLight.keys(), DayLight.look(), DayLight.rgb(), DayLight.sunClock(), interp()

### Community 161 - "Registry.food"
Cohesion: 0.23
Nodes (12): cellFloor(), productFit(), refreshSlot(), spot(), standProduct(), Supply.cellTarget(), Supply.slotCap(), Supply.slotGrid() (+4 more)

### Community 162 - "Menu.luau"
Cohesion: 0.16
Nodes (3): BUILD.book(), isUnlocked(), licenseOf()

### Community 166 - "Thumbs.luau"
Cohesion: 0.31
Nodes (8): Ambient.Start(), offset(), track(), source(), strip(), Thumbs.add(), Thumbs.enabled(), Thumbs.later()

### Community 167 - "Service.serve"
Cohesion: 0.32
Nodes (5): bumpCombo(), pay(), Service.eventPay(), Service.serve(), Rarity.of()

### Community 168 - "methods.Destroy"
Cohesion: 0.29
Nodes (8): fireIf(), kids(), methods.ClearAllChildren(), methods.Destroy(), methods.FindFirstChildOfClass(), methods.GetChildren(), methods.SetAttribute(), cm.Player.SetAttribute()

### Community 169 - "8. Espansioni (zone)"
Cohesion: 0.50
Nodes (4): 8.1 Ristrutturazioni (estetiche, `reno` in `Config/Expansions.luau`), 8.2 Proporzioni, vetrate, telecamera e luce (Fase 1 del rilancio), 8.3 Interfaccia (Fase 2 del rilancio, `Config/UiTheme.luau`), 8. Espansioni (zone)

### Community 171 - "cloneTree"
Cohesion: 0.29
Nodes (7): cloneTree(), defaultsFor(), methods.AddTag(), methods.Clone(), newInstance(), cm.CollectionService.AddTag(), cm.DataModel.GetService()

### Community 173 - "Placement.buyCounterSeat"
Cohesion: 0.48
Nodes (6): counterSeats(), Placement.buyCounterSeat(), CounterSeats.count(), CounterSeats.free(), CounterSeats.places(), dist2()

### Community 174 - "Screens/Franchise.luau"
Cohesion: 0.47
Nodes (4): Data.restaurant(), nextCityOf(), requirements(), screen.ready()

### Community 175 - "Gifts.luau"
Cohesion: 0.53
Nodes (4): claimedSet(), elapsed(), nextGift(), screen.tick()

### Community 176 - "camBasis"
Cohesion: 0.40
Nodes (5): camBasis(), cm.Camera.ScreenPointToRay(), cm.Camera.ViewportPointToRay(), cm.Camera.WorldToScreenPoint(), cm.Camera.WorldToViewportPoint()

### Community 177 - "copyArgs"
Cohesion: 0.40
Nodes (6): cm.RemoteEvent.FireAllClients(), cm.RemoteEvent.FireClient(), copyArgs(), record(), remote(), Sim.invoke()

### Community 178 - "Sim.press"
Cohesion: 0.67
Nodes (3): casDispatch(), inputObject(), Sim.press()

### Community 179 - "fromClient"
Cohesion: 0.67
Nodes (3): cm.RunService.IsClient(), cm.RunService.IsServer(), fromClient()

### Community 180 - "7. Salvataggi"
Cohesion: 0.50
Nodes (4): 7. Salvataggi, Regole, Replica al client, Schema (versione 1)

### Community 181 - "methods.GetTags"
Cohesion: 0.33
Nodes (4): methods.GetTags(), methods.HasTag(), cm.CollectionService.GetTags(), cm.CollectionService.HasTag()

### Community 182 - "review"
Cohesion: 0.67
Nodes (3): dirtyNear(), review(), Economy.addSakura()

## Knowledge Gaps
- **62 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Piano tecnico — architettura e implementazione` connect `Piano tecnico — architettura e implementazione` to `Leaderboard.luau`, `World.luau`, `Controllers/Tutorial.luau`, `7. Salvataggi`, `Color.hex`, `10. Sistemi di gioco`, `README.md`?**
  _High betweenness centrality (0.068) - this node is a cross-community bridge._
- **Are the 110 inferred relationships involving `Kit.box()` (e.g. with `makeScene()` and `B.doorFrame()`) actually correct?**
  _`Kit.box()` has 110 INFERRED edges - model-reasoned connections that need verification._
- **Should `sim/client.lua` be split into smaller, more focused modules?**
  _Cohesion score 0.0392156862745098 - nodes in this community are weakly interconnected._
- **Why does `Color.hex()` connect `Color.hex` to `People.luau`, `Appliance.luau`, `Kit.box`, `Kit.new`, `Controllers/Build.luau`, `Street.luau`, `Food.luau`, `Controllers/Interaction.luau`, `Cards.card`, `WorldUI.luau`, `Guide.luau`, `Sign.luau`, `Scene.luau`, `RamenYa.luau`?**
  _High betweenness centrality (0.035) - this node is a cross-community bridge._
- **Are the 66 inferred relationships involving `Kit.cyl()` (e.g. with `makeScene()` and `B.entranceDetail()`) actually correct?**
  _`Kit.cyl()` has 66 INFERRED edges - model-reasoned connections that need verification._
- **Should `services.lua` be split into smaller, more focused modules?**
  _Cohesion score 0.026050420168067228 - nodes in this community are weakly interconnected._
- **Why does `Sakura Ramen & Sushi Tycoon — Game Design Document` connect `Sakura Ramen & Sushi Tycoon — Game Design Document` to `6. Clienti`, `10. Interfaccia`, `8. Progressione`, `README.md`, `5. Cucina`, `9. Costruzione e decorazione`, `4. Rifornimento: tablet, consegne, magazzino, mensole`, `2. Il mondo`, `3. Ciclo di gioco`?**
  _High betweenness centrality (0.029) - this node is a cross-community bridge._