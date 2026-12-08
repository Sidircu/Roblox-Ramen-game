# Graph Report - Roblox-Ramen-game  (2026-12-08)

## Corpus Check
- 215 files · ~343,873 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 1 file(s) not represented in the graph (top: (none) 1)

## Summary
- 2549 nodes · 6413 edges · 180 communities (120 shown, 60 thin omitted)
- Extraction: 79% EXTRACTED · 21% INFERRED · 0% AMBIGUOUS · INFERRED: 1377 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `3df7b402`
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
- Kit.popIn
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
- HUD.luau
- render.js
- shared_net
- RamenYa.luau
- Net.luau
- Kit.cyl
- Footprint.luau
- Cooking.luau
- Premium.luau
- 10. Interfaccia
- Progression.luau
- Placement.validate
- Day.luau
- methods.Destroy
- schedule
- Seating.luau
- Sink.luau
- Asset da procurare — modelli, icone e suoni
- Controllers/Data.luau
- 5. Catalogo oggetti piazzabili
- Services/Analytics.luau
- Logic/Shop.luau
- Guide.luau
- Logic/Missions.luau
- Color.hex
- Geometry.compute
- TimedEvents.luau
- Controllers/Lighting.luau
- runLocal
- Sim.click
- FirstPerson.luau
- Walls.luau
- TableUtil.deepCopy
- logic_spec.lua
- SignColors.luau
- shared_logic_formulas
- Services/Signs.luau
- Leaderboard.luau
- Registry.luau
- Camera.luau
- monetization.lua
- floors.lua
- Services/Cosmetics.luau
- Sign.luau
- 11. Monetizzazione (Fase 7 del rilancio; prezzi in Robux da decidere)
- Services/Interaction.luau
- shared_config_ingredients
- DayLight.luau
- Registry.food
- shared_config_gameconfig
- Thumbs.luau
- Neighbours.luau
- Interaction.lockOf
- 8. Espansioni (zone)
- Ambience.compute
- Timing.luau
- script_parent_parent_core
- Placement.buyCounterSeat
- overflowSlots
- Gifts.luau
- camBasis
- Sim.press
- fromClient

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
- `8. Costruzione del mondo` --references--> `deliver()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/server/Services/Supply.luau
- `Regole` --references--> `clearWindows()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/server/Services/Data.luau
- `Preparazione a pressioni` --references--> `pay()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/server/Services/Customers.luau
- `9. Modelli procedurali e grafica` --references--> `withShape()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/shared/Models/Kit.luau
- `Giornata ed economia` --references--> `finish()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/server/Services/Day.luau

## Import Cycles
- None detected.

## Communities (180 total, 60 thin omitted)

### Community 0 - "props"
Cohesion: 0.20
Nodes (18): bounds(), className(), isA(), methods.FindFirstAncestorOfClass(), methods.FindFirstAncestorWhichIsA(), methods.FindFirstChildWhichIsA(), methods.GetBoundingBox(), methods.GetDescendants() (+10 more)

### Community 1 - "Supply.luau"
Cohesion: 0.15
Nodes (29): Appliance.willHave(), Service.availableMenu(), animateTruck(), autoRestockPlot(), boxModel(), deliver(), deliveryLoop(), deliveryTime() (+21 more)

### Community 3 - "services.lua"
Cohesion: 0.02
Nodes (21): cm.AnalyticsService.LogCustomEvent(), cm.AnalyticsService.LogFunnelStepEvent(), cm.AnalyticsService.LogOnboardingFunnelStepEvent(), cm.AnalyticsService.LogProgressionEvent(), cm.DataStoreService.GetDataStore(), cm.DataStoreService.GetGlobalDataStore(), cm.DataStoreService.GetOrderedDataStore(), cm.Humanoid.GetAccessories() (+13 more)

### Community 4 - "Appliance.luau"
Cohesion: 0.16
Nodes (27): Appliance.addDirtyToSink(), Appliance.hasBroth(), Appliance.hasRice(), Appliance.hold(), Appliance.Init(), Appliance.needsRefill(), Appliance.sinkPile(), Appliance.Start() (+19 more)

### Community 5 - "Kit.box"
Cohesion: 0.13
Nodes (40): B.doorFrame(), B.eave(), B.entranceDetail(), B.entranceNoren(), B.facadeDetail(), B.floorSkin(), B.glazing(), B.ledSign() (+32 more)

### Community 6 - "Services/Placement.luau"
Cohesion: 0.20
Nodes (22): buildPlot(), canAfford(), changed(), checkVetoes(), children(), despawn(), findEntry(), itemUnlocked() (+14 more)

### Community 7 - "Kit.new"
Cohesion: 0.19
Nodes (49): FirstPerson.Init(), Hints.Init(), Tutorial.Init(), UI.popup(), Celebrate.confetti(), Celebrate.levelUp(), edgeGlow(), rays() (+41 more)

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
Nodes (40): Build.cancel(), Build.cycleGrid(), Build.enter(), Build.exit(), Build.geometry(), Build.Init(), Build.place(), Build.removeSelected() (+32 more)

### Community 12 - "Street.luau"
Cohesion: 0.13
Nodes (41): makeScene(), shisa(), acUnit(), aframe(), balcony(), lp(), NC(), rng() (+33 more)

### Community 13 - "Food.luau"
Cohesion: 0.13
Nodes (65): baran(), blobAt(), box(), boxContents(), boxLabel(), c(), cabbage(), chashuSlice() (+57 more)

### Community 14 - "Services/Data.luau"
Cohesion: 0.17
Nodes (24): acquire(), Data.changed(), Data.get(), Data.Init(), Data.isLoaded(), Data.newProfile(), Data.reset(), Data.save() (+16 more)

### Community 15 - "Piano tecnico — architettura e implementazione"
Cohesion: 0.11
Nodes (19): 11. Costruzione e griglia, 13. Rete e sicurezza, 15. Test e controlli, 16. Ordine di implementazione, 17. Rischi tecnici, 1. Strumenti e flusso di lavoro, 2. Struttura del progetto, 3. Configurazione (dati) (+11 more)

### Community 16 - "Bilanciamento — numeri, prezzi e sblocchi"
Cohesion: 0.14
Nodes (14): 10. Ricompense e meta, 1. Formule principali, 2. Ingredienti (scatole del fornitore), 3. Ricette, 4. Licenze, 6. Miglioramenti, 7. Personale, 9. Clienti (+6 more)

### Community 17 - "Hands.luau"
Cohesion: 0.20
Nodes (22): Appliance.load(), Appliance.useDishwasher(), Service.collectDirty(), Service.use(), buildVisual(), character(), Hands.add(), Hands.capacity() (+14 more)

### Community 18 - "8. Progressione"
Cohesion: 0.14
Nodes (14): 8.10 Eventi stagionali, 8.1 Valute, 8.2 Livello del ristorante (XP), 8.3 Licenze, 8.4 Miglioramenti (upgrade), 8.5 bis Cartelli "in vendita", 8.5 Espansioni, 8.6 Personale (automazione) (+6 more)

### Community 19 - "Sakura Ramen & Sushi Tycoon — Game Design Document"
Cohesion: 0.20
Nodes (10): 0. Decisioni già prese, 11. Grafica e atmosfera, 12. Monetizzazione, 13. Priorità di realizzazione, 14. Da decidere più avanti (non blocca lo sviluppo), 1. Visione, 7. Menu e prezzi, Durata prevista (+2 more)

### Community 20 - "Cards.card"
Cohesion: 0.29
Nodes (9): Cards.card(), Cards.effectText(), Cards.needText(), Cards.pips(), Cards.size(), Cards.tabs(), Cards.wiggle(), pct() (+1 more)

### Community 21 - "Scene.luau"
Cohesion: 0.10
Nodes (6): Footprint.subtractRect(), floorY(), holesFor(), indoorAt(), subtractAll(), zoneAt()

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
Cohesion: 0.19
Nodes (17): measure(), placeHolder(), UI.blockTouch(), UI.close(), UI.Init(), UI.isTouch(), UI.open(), UI.refreshAll() (+9 more)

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
Cohesion: 0.16
Nodes (18): dirtyNear(), review(), drawJars(), Economy.add(), Economy.addSakura(), Economy.boostActive(), Economy.charge(), Economy.collectTips() (+10 more)

### Community 34 - "Net/init.luau"
Cohesion: 0.83
Nodes (3): getFolder(), Net.event(), Net.func()

### Community 36 - "shared_locale"
Cohesion: 0.12
Nodes (11): Data.restaurant(), titleOf(), nextCityOf(), requirements(), screen.ready(), BUILD.book(), isUnlocked(), licenseOf() (+3 more)

### Community 39 - "Ramen Shop – Piano di rilancio completo"
Cohesion: 0.11
Nodes (17): 10. Tutorial, 11. Monetizzazione, 12. Regole tecniche per Claude Code, 13. Fasi di lavoro (in ordine), 1. Obiettivo, 2. Problemi attuali (da risolvere), 3. Giochi di riferimento (prendere i principi, non copiare la grafica), 4. Stile visivo: COLORI ACCESI (+9 more)

### Community 48 - "Daily.luau"
Cohesion: 0.48
Nodes (6): screen.claimable(), screen.ready(), screen.streak(), state(), today(), Formulas.nextStreak()

### Community 49 - "World.luau"
Cohesion: 0.13
Nodes (20): 14. Prestazioni, buildEmptyLot(), buildStreet(), folder(), quiet(), themeFronts(), themeKeep(), World.clear() (+12 more)

### Community 50 - "Services/Plots.luau"
Cohesion: 0.20
Nodes (21): claim(), dedupe(), friends(), Plots.at(), Plots.canBuild(), Plots.canWork(), Plots.fire(), Plots.info() (+13 more)

### Community 61 - "Windows.luau"
Cohesion: 0.31
Nodes (10): point(), rectOnWall(), roomSide(), split(), subtract(), Windows.box(), Windows.compute(), Windows.covers() (+2 more)

### Community 64 - "Furniture.luau"
Cohesion: 0.38
Nodes (14): chair(), condiments(), counter(), cushion(), goldTable(), ledgeProps(), nc(), placeSetting() (+6 more)

### Community 65 - "env.lua"
Cohesion: 0.05
Nodes (40): ancestors(), attrSignal(), cloneTree(), defaultsFor(), eventOf(), fireIf(), inGame(), kids() (+32 more)

### Community 66 - "People.luau"
Cohesion: 0.10
Nodes (53): apply(), Avatar.heightOf(), Avatar.normalize(), Avatar.Start(), describe(), loadAnims(), moveTo(), Npc.acquireCustomer() (+45 more)

### Community 67 - "gui.lua"
Cohesion: 0.16
Nodes (40): alignOffset(), automatic(), baseSize(), charWidth(), cls(), colorStops(), constrain(), contentExtent() (+32 more)

### Community 69 - "Kit.popIn"
Cohesion: 0.32
Nodes (8): applyScale(), factorSet(), factorTo(), Kit.attention(), Kit.hop(), Kit.popIn(), scaler(), tween()

### Community 70 - "props"
Cohesion: 0.07
Nodes (37): methods.FindFirstChild(), methods.FindFirstDescendant(), methods.WaitForChild(), task.delay(), applyDescription(), cm.BindableFunction.Invoke(), cm.Debris.AddItem(), cm.Humanoid.AddAccessory() (+29 more)

### Community 71 - "preview.py"
Cohesion: 0.13
Nodes (11): clip_near(), list_dir(), luau_to_lua(), main(), part_faces(), read_module(), render(), render_eye() (+3 more)

### Community 72 - "Services/Customers.luau"
Cohesion: 0.08
Nodes (36): bumpCombo(), chooseOrder(), countOf(), dishKind(), eat(), entrance(), floorPos(), leaveDirty() (+28 more)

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
Cohesion: 0.05
Nodes (44): Sim.waitFor(), Sim.trigger(), task.wait(), use(), goTo(), hiddenShare(), inside(), join() (+36 more)

### Community 78 - "Services/Staff.luau"
Cohesion: 0.12
Nodes (45): carryBoxTo(), customerEntity(), deliverDish(), despawnActor(), despawnPlot(), doCollect(), doCook(), doOrder() (+37 more)

### Community 79 - "Meta.luau"
Cohesion: 0.19
Nodes (20): chainOf(), checkAchievements(), claimAchievement(), claimDaily(), claimMission(), claimQuest(), computeOffline(), dayIndex() (+12 more)

### Community 80 - "Sakura Ramen & Sushi Tycoon (titolo provvisorio)"
Cohesion: 0.18
Nodes (11): Anteprima dei modelli (senza Studio), Anteprima dell'interfaccia (senza Studio), Aprire il gioco in Roblox Studio, Controlli, Documenti, Icona e miniature, Pubblicare il gioco su Roblox, Robux, suoni, modelli (+3 more)

### Community 81 - "ui_preview.py"
Cohesion: 0.12
Nodes (21): backdrop(), Canvas, cmap(), draw_element(), draw_text(), emoji_image(), fill_image(), font() (+13 more)

### Community 82 - "Controllers/Interaction.luau"
Cohesion: 0.18
Nodes (17): Camera.isFirstPerson(), actionText(), aimingCenter(), castAt(), findTarget(), handsKind(), hrp(), inRange() (+9 more)

### Community 83 - "Controllers/Tutorial.luau"
Cohesion: 0.05
Nodes (62): 12. Interfaccia e lingue, Data.role(), aim(), badgeOn(), close(), dockButton(), Hints.Start(), open() (+54 more)

### Community 84 - "boot.lua"
Cohesion: 0.20
Nodes (16): child(), joinArgs(), nodeAt(), print(), props(), relPath(), require(), runScript() (+8 more)

### Community 86 - "HUD.luau"
Cohesion: 0.10
Nodes (43): Data.canBuild(), Data.m(), Data.plotAttr(), Data.plotFolder(), Data.w(), Data.wallet(), Kit.bump(), ambienceText() (+35 more)

### Community 89 - "render.js"
Cohesion: 0.12
Nodes (11): { chromium }, ensureFont(), { execSync }, FONT, fs, JOBS, main(), os (+3 more)

### Community 91 - "shared_net"
Cohesion: 0.14
Nodes (19): paintSigns(), Cards.money(), Icons.forItem(), Kit.clear(), Kit.padding(), itemCard(), itemLocked(), renderItems() (+11 more)

### Community 92 - "RamenYa.luau"
Cohesion: 0.26
Nodes (9): banner(), bowlArt(), high(), label(), nc(), pendant(), point(), posterRow() (+1 more)

### Community 93 - "Net.luau"
Cohesion: 0.13
Nodes (12): Net.fire(), Net.fireAll(), Net.fxTo(), Net.invoke(), Net.notifyAll(), Net.num(), Net.on(), Net.str() (+4 more)

### Community 94 - "Kit.cyl"
Cohesion: 0.25
Nodes (20): bonsai(), chochin(), foliage(), frame(), lanternString(), maneki(), neon(), noren() (+12 more)

### Community 95 - "Footprint.luau"
Cohesion: 0.22
Nodes (16): Placement.near(), closestPoint(), gap(), Seating.refresh(), topY(), Footprint.axes(), Footprint.bounds(), Footprint.corners() (+8 more)

### Community 96 - "Cooking.luau"
Cohesion: 0.16
Nodes (21): broadcast(), Cooking.addTicket(), Cooking.clearTickets(), Cooking.Init(), Cooking.isRecipeInProgress(), Cooking.markTicket(), Cooking.maxTickets(), Cooking.readyDishes() (+13 more)

### Community 97 - "Premium.luau"
Cohesion: 0.27
Nodes (19): Cards.section(), boostLeft(), BUILD.boost(), BUILD.coins(), BUILD.free(), BUILD.pass(), BUILD.style(), card() (+11 more)

### Community 98 - "10. Interfaccia"
Cohesion: 0.40
Nodes (5): 10. Interfaccia, Guida dell'ordine, Oggetti in mano, Telecamera e comandi, Tutorial

### Community 99 - "Progression.luau"
Cohesion: 0.24
Nodes (15): Net.fx(), Net.notify(), buyAd(), buyExpansion(), buyLicense(), buyUpgrade(), payer(), Progression.addReview() (+7 more)

### Community 100 - "Placement.validate"
Cohesion: 0.27
Nodes (10): Pathgrid.check(), boxesOverlap(), contains(), Placement.box(), Placement.floorY(), Placement.footprint(), Placement.pathOk(), Placement.pathTargets() (+2 more)

### Community 101 - "Day.luau"
Cohesion: 0.29
Nodes (8): Day.broadcast(), Day.Init(), Day.isNight(), Day.setClock(), Day.Start(), finish(), moveSun(), payload()

### Community 102 - "methods.Destroy"
Cohesion: 0.50
Nodes (4): typeof(), checkStorable(), cm.AnalyticsService.LogEconomyEvent(), encode()

### Community 103 - "schedule"
Cohesion: 0.16
Nodes (15): Sim.runScenario(), toClient(), hpop(), hpush(), less(), pack(), resume(), schedule() (+7 more)

### Community 104 - "Seating.luau"
Cohesion: 0.26
Nodes (6): busy(), free(), Seating.find(), Seating.freeCount(), Seating.Init(), Seating.list()

### Community 105 - "Sink.luau"
Cohesion: 0.23
Nodes (9): washHold(), noQuery(), plateCf(), progressOf(), Sink.beginHold(), Sink.endHold(), Sink.toggle(), Sink.washed() (+1 more)

### Community 106 - "Asset da procurare — modelli, icone e suoni"
Cohesion: 0.25
Nodes (7): Asset da procurare — modelli, icone e suoni, Come si sostituisce un modello, Icone dell'interfaccia, Piatti, Priorità, Stile, Suoni e musica

### Community 107 - "Controllers/Data.luau"
Cohesion: 0.10
Nodes (15): Data.applyLanguage(), Data.Init(), Data.isMine(), Data.plotId(), Data.Start(), Locale.name(), Locale.resolve(), Locale.set() (+7 more)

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
Cohesion: 0.08
Nodes (29): icons(), make(), makeCustomer(), outline(), paintRankings(), rankingGui(), rankLabel(), rankRow() (+21 more)

### Community 117 - "Logic/Missions.luau"
Cohesion: 0.25
Nodes (6): Missions.progress(), Missions.reward(), Missions.target(), Missions.text(), Missions.value(), tidy()

### Community 118 - "Color.hex"
Cohesion: 0.09
Nodes (45): 5. Controller del client, runTrain(), ambienceLoop(), applyGroups(), Audio.attachTrain(), Audio.play(), Audio.Start(), Audio.step() (+37 more)

### Community 119 - "Geometry.compute"
Cohesion: 0.38
Nodes (5): clearWindows(), World.ctx(), Geometry.compute(), Geometry.ctx(), Geometry.stairs()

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

### Community 126 - "FirstPerson.luau"
Cohesion: 0.33
Nodes (12): active(), clearViews(), FirstPerson.cursorFree(), FirstPerson.Start(), setHeldLabels(), shortcut(), supplierKey(), syncViews() (+4 more)

### Community 127 - "Walls.luau"
Cohesion: 0.39
Nodes (8): Placement.wallSpot(), cut(), floorCells(), key(), merge(), Walls.along(), Walls.compute(), Walls.distance()

### Community 132 - "TableUtil.deepCopy"
Cohesion: 0.50
Nodes (4): TableUtil.count(), TableUtil.deepCopy(), TableUtil.reconcile(), TableUtil.shuffle()

### Community 134 - "SignColors.luau"
Cohesion: 0.47
Nodes (9): linear(), SignColors.contrast(), SignColors.face(), SignColors.luminance(), SignColors.pick(), SignColors.readable(), SignColors.readableOn(), SignColors.rgb() (+1 more)

### Community 138 - "shared_logic_formulas"
Cohesion: 0.24
Nodes (14): Data.isOpen(), applyProduct(), celebrate(), checkPasses(), giveOnce(), grantPass(), Monetization.devGrant(), Monetization.has() (+6 more)

### Community 140 - "Services/Signs.luau"
Cohesion: 0.39
Nodes (5): refilter(), Service.clean(), Service.filter(), Service.Init(), Service.set()

### Community 143 - "Leaderboard.luau"
Cohesion: 0.39
Nodes (7): 4. Servizi del server, fetch(), Leaderboard.Init(), Leaderboard.Start(), nameOf(), submit(), valueOf()

### Community 144 - "Registry.luau"
Cohesion: 0.32
Nodes (3): fitOverride(), override(), Registry.build()

### Community 145 - "Camera.luau"
Cohesion: 0.25
Nodes (19): Camera.apply(), Camera.applyRoofs(), Camera.currentFloor(), Camera.isIndoors(), Camera.mode(), Camera.scaleTurn(), Camera.setBuildView(), Camera.setTop() (+11 more)

### Community 147 - "monetization.lua"
Cohesion: 0.22
Nodes (5): celebrated(), lastNotice(), heard(), Sim.eventsFor(), Sim.noticesFor()

### Community 148 - "floors.lua"
Cohesion: 0.60
Nodes (3): railAt(), steps(), tagged()

### Community 149 - "Services/Cosmetics.luau"
Cohesion: 0.57
Nodes (7): Cosmetics.bowlOf(), Cosmetics.buy(), Cosmetics.Init(), Cosmetics.owns(), Cosmetics.themeOf(), Cosmetics.use(), state()

### Community 150 - "Sign.luau"
Cohesion: 0.24
Nodes (4): hex(), keepReadable(), paintPreview(), priceOf()

### Community 151 - "11. Monetizzazione (Fase 7 del rilancio; prezzi in Robux da decidere)"
Cohesion: 0.29
Nodes (7): 11. Monetizzazione (Fase 7 del rilancio; prezzi in Robux da decidere), Estetici (gettoni 🌸, `Config/Cosmetics.luau`), Game pass (si comprano una volta), Icona e miniature (`assets/marketing`), Pagamenti sicuri (`Services/Monetization`, ProcessReceipt), Premi gratis (scheda Gratis), Prodotti (si ricomprano)

### Community 156 - "Services/Interaction.luau"
Cohesion: 0.60
Nodes (3): Interaction.Init(), sizeMargin(), targetPosition()

### Community 158 - "shared_config_ingredients"
Cohesion: 0.12
Nodes (15): Ambient.Start(), offset(), track(), makeTag(), place(), setText(), ShelfTags.Init(), ShelfTags.Start() (+7 more)

### Community 159 - "DayLight.luau"
Cohesion: 0.53
Nodes (5): DayLight.keys(), DayLight.look(), DayLight.rgb(), DayLight.sunClock(), interp()

### Community 161 - "Registry.food"
Cohesion: 0.18
Nodes (20): cellFloor(), chooseSlot(), handPos(), productFit(), refreshSlot(), shelfState(), spot(), standProduct() (+12 more)

### Community 162 - "shared_config_gameconfig"
Cohesion: 0.15
Nodes (12): Cards.fill(), BUILD.unlock(), BUILD.reno(), BUILD.rooms(), BUILD.upgrades(), expansionEntry(), cartForMenu(), lowForMenu() (+4 more)

### Community 166 - "Thumbs.luau"
Cohesion: 0.67
Nodes (5): source(), strip(), Thumbs.add(), Thumbs.enabled(), Thumbs.later()

### Community 167 - "Neighbours.luau"
Cohesion: 0.33
Nodes (6): apply(), hereX(), Neighbours.step(), setNpc(), setPlot(), setting()

### Community 168 - "Interaction.lockOf"
Cohesion: 0.70
Nodes (4): Interaction.lockOf(), firstLicense(), Locks.rice(), Locks.station()

### Community 169 - "8. Espansioni (zone)"
Cohesion: 0.50
Nodes (4): 8.1 Ristrutturazioni (estetiche, `reno` in `Config/Expansions.luau`), 8.2 Proporzioni, vetrate, telecamera e luce (Fase 1 del rilancio), 8.3 Interfaccia (Fase 2 del rilancio, `Config/UiTheme.luau`), 8. Espansioni (zone)

### Community 171 - "Timing.luau"
Cohesion: 0.32
Nodes (5): hide(), Timing.active(), Timing.hit(), Timing.result(), Timing.start()

### Community 172 - "script_parent_parent_core"
Cohesion: 0.38
Nodes (4): open(), Service.check(), Plots.data(), Plots.rebuild()

### Community 173 - "Placement.buyCounterSeat"
Cohesion: 0.48
Nodes (6): counterSeats(), Placement.buyCounterSeat(), CounterSeats.count(), CounterSeats.free(), CounterSeats.places(), dist2()

### Community 174 - "overflowSlots"
Cohesion: 0.33
Nodes (7): overflowSlots(), World.fixedRects(), World.geo(), World.hasExpansion(), World.zoneAt(), World.zoneAtWorld(), Footprint.rectToFp()

### Community 175 - "Gifts.luau"
Cohesion: 0.53
Nodes (4): claimedSet(), elapsed(), nextGift(), screen.tick()

### Community 176 - "camBasis"
Cohesion: 0.40
Nodes (5): camBasis(), cm.Camera.ScreenPointToRay(), cm.Camera.ViewportPointToRay(), cm.Camera.WorldToScreenPoint(), cm.Camera.WorldToViewportPoint()

### Community 178 - "Sim.press"
Cohesion: 0.67
Nodes (3): casDispatch(), inputObject(), Sim.press()

### Community 179 - "fromClient"
Cohesion: 0.67
Nodes (3): cm.RunService.IsClient(), cm.RunService.IsServer(), fromClient()

## Knowledge Gaps
- **60 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Piano tecnico — architettura e implementazione` connect `Piano tecnico — architettura e implementazione` to `Leaderboard.luau`, `World.luau`, `Controllers/Tutorial.luau`, `Color.hex`, `10. Sistemi di gioco`, `README.md`?**
  _High betweenness centrality (0.067) - this node is a cross-community bridge._
- **Are the 110 inferred relationships involving `Kit.box()` (e.g. with `makeScene()` and `B.doorFrame()`) actually correct?**
  _`Kit.box()` has 110 INFERRED edges - model-reasoned connections that need verification._
- **Should `Supply.luau` be split into smaller, more focused modules?**
  _Cohesion score 0.14516129032258066 - nodes in this community are weakly interconnected._
- **Why does `Sakura Ramen & Sushi Tycoon — Game Design Document` connect `Sakura Ramen & Sushi Tycoon — Game Design Document` to `6. Clienti`, `10. Interfaccia`, `8. Progressione`, `README.md`, `5. Cucina`, `9. Costruzione e decorazione`, `4. Rifornimento: tablet, consegne, magazzino, mensole`, `2. Il mondo`, `3. Ciclo di gioco`?**
  _High betweenness centrality (0.043) - this node is a cross-community bridge._
- **Are the 66 inferred relationships involving `Kit.cyl()` (e.g. with `makeScene()` and `B.entranceDetail()`) actually correct?**
  _`Kit.cyl()` has 66 INFERRED edges - model-reasoned connections that need verification._
- **Should `sim/client.lua` be split into smaller, more focused modules?**
  _Cohesion score 0.0392156862745098 - nodes in this community are weakly interconnected._
- **Why does `Color.hex()` connect `Kit.box` to `Premium.luau`, `People.luau`, `Appliance.luau`, `Kit.new`, `Controllers/Build.luau`, `Street.luau`, `Food.luau`, `Color.luau`, `Controllers/Interaction.luau`, `Guide.luau`, `Cards.card`, `Color.hex`, `Sign.luau`, `RamenYa.luau`?**
  _High betweenness centrality (0.040) - this node is a cross-community bridge._