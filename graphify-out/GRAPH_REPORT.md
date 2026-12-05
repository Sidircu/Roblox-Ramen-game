# Graph Report - Roblox-Ramen-game  (2026-12-05)

## Corpus Check
- 192 files · ~280,400 words
- Verdict: corpus is large enough that graph structure adds value.
- Unclassified: 1 file(s) not represented in the graph (top: (none) 1)

## Summary
- 2246 nodes · 5491 edges · 131 communities (82 shown, 49 thin omitted)
- Extraction: 80% EXTRACTED · 20% INFERRED · 0% AMBIGUOUS · INFERRED: 1114 edges (avg confidence: 0.85)
- Token cost: 0 input · 0 output

## Graph Freshness
- Built from commit: `a5861f81`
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
- Controllers/Tutorial.luau
- 8. Progressione
- Sakura Ramen & Sushi Tycoon — Game Design Document
- Screens/Shop.luau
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
- Npc.luau
- Net/init.luau
- Sakura Ramen & Sushi Tycoon — istruzioni per Claude
- shared_locale
- Events.luau
- Ramen Shop – Piano di rilancio completo
- UI.luau
- World.luau
- script_parent_parent_core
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
- shared_models_registry
- Meta.luau
- Progression.luau
- ui_preview.py
- Controllers/Interaction.luau
- Thumbs.luau
- boot.lua
- HUD.luau
- RamenYa.luau
- Furniture.luau
- Appliance.luau
- Cooking.luau
- Economy.luau
- 10. Interfaccia
- Day.luau
- typeof
- task.delay
- street.lua
- Guide.luau
- Color.hex
- Controllers/Audio.luau
- Logic/Shop.luau
- runLocal
- Sim.click
- Geometry.compute
- shared_logic_formulas
- camBasis
- floors.lua
- Ambience.compute
- Sim.press
- fromClient
- methods.GetTags

## God Nodes (most connected - your core abstractions)
1. `Kit.box()` - 108 edges
2. `Kit.cyl()` - 65 edges
3. `nc()` - 54 edges
4. `Color.hex()` - 48 edges
5. `Kit.new()` - 43 edges
6. `Kit.blob()` - 39 edges
7. `Scene.shell()` - 37 edges
8. `Kit.part()` - 35 edges
9. `add()` - 33 edges
10. `Kit.finish()` - 32 edges

## Surprising Connections (you probably didn't know these)
- `8. Costruzione del mondo` --references--> `deliver()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/server/Services/Supply.luau
- `9. Modelli procedurali e grafica` --references--> `withShape()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/shared/Models/Kit.luau
- `Regole` --references--> `clearWindows()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/server/Services/Data.luau
- `Giornata ed economia` --references--> `finish()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/server/Services/Day.luau
- `14. Prestazioni` --references--> `quiet()`  [INFERRED]
  docs/02-PIANO-TECNICO.md → src/server/Services/World.luau

## Import Cycles
- None detected.

## Communities (131 total, 49 thin omitted)

### Community 0 - "Screens/Build.luau"
Cohesion: 0.12
Nodes (19): actionText(), stepText(), paintSigns(), Icons.forItem(), Kit.clear(), itemCard(), itemLocked(), renderItems() (+11 more)

### Community 1 - "Registry.food"
Cohesion: 0.17
Nodes (21): cellFloor(), chooseSlot(), handPos(), productFit(), refreshSlot(), shelfState(), spot(), standProduct() (+13 more)

### Community 3 - "services.lua"
Cohesion: 0.03
Nodes (15): cm.AnalyticsService.LogCustomEvent(), cm.AnalyticsService.LogFunnelStepEvent(), cm.AnalyticsService.LogOnboardingFunnelStepEvent(), cm.AnalyticsService.LogProgressionEvent(), cm.DataStoreService.GetDataStore(), cm.DataStoreService.GetGlobalDataStore(), cm.DataStoreService.GetOrderedDataStore(), cm.MemoryStoreService.GetQueue() (+7 more)

### Community 4 - "Supply.luau"
Cohesion: 0.17
Nodes (26): animateTruck(), autoRestockPlot(), boxModel(), deliver(), deliveryLoop(), deliveryTime(), dropSpots(), freeDropSpot() (+18 more)

### Community 5 - "Kit.box"
Cohesion: 0.16
Nodes (31): B.doorFrame(), B.eave(), B.entranceDetail(), B.entranceNoren(), B.facadeDetail(), B.floorSkin(), B.glazing(), B.ledSign() (+23 more)

### Community 6 - "Services/Placement.luau"
Cohesion: 0.20
Nodes (23): Net.fxTo(), buildPlot(), canAfford(), changed(), checkVetoes(), children(), despawn(), findEntry() (+15 more)

### Community 7 - "Kit.new"
Cohesion: 0.18
Nodes (43): FirstPerson.Init(), Hints.Init(), Tutorial.Init(), UI.popup(), fitWindow(), Kit.badge(), Kit.bar(), Kit.bump() (+35 more)

### Community 8 - "sys"
Cohesion: 0.10
Nodes (7): load_names(), lua_list(), main(), defined(), main(), main(), read_module()

### Community 9 - "mock.lua"
Cohesion: 0.07
Nodes (19): CF.Inverse(), CF.Lerp(), children(), methods.ClearAllChildren(), methods.Destroy(), methods.FindFirstChild(), methods.FindFirstChildOfClass(), methods.FindFirstChildWhichIsA() (+11 more)

### Community 10 - "Kit.cyl"
Cohesion: 0.15
Nodes (29): bonsai(), chochin(), foliage(), frame(), lanternString(), maneki(), neon(), noren() (+21 more)

### Community 11 - "Controllers/Build.luau"
Cohesion: 0.11
Nodes (41): Build.cancel(), Build.cycleGrid(), Build.enter(), Build.exit(), Build.geometry(), Build.Init(), Build.place(), Build.removeSelected() (+33 more)

### Community 12 - "Street.luau"
Cohesion: 0.20
Nodes (29): dishCup(), acUnit(), aframe(), balcony(), lp(), NC(), rng(), S.bicycle() (+21 more)

### Community 13 - "Food.luau"
Cohesion: 0.14
Nodes (64): baran(), blobAt(), box(), boxContents(), boxLabel(), c(), cabbage(), chashuSlice() (+56 more)

### Community 14 - "Services/Data.luau"
Cohesion: 0.17
Nodes (24): acquire(), Data.changed(), Data.get(), Data.Init(), Data.isLoaded(), Data.newProfile(), Data.reset(), Data.save() (+16 more)

### Community 15 - "Piano tecnico — architettura e implementazione"
Cohesion: 0.12
Nodes (17): 11. Costruzione e griglia, 13. Rete e sicurezza, 15. Test e controlli, 16. Ordine di implementazione, 17. Rischi tecnici, 1. Strumenti e flusso di lavoro, 2. Struttura del progetto, 3. Configurazione (dati) (+9 more)

### Community 16 - "Bilanciamento — numeri, prezzi e sblocchi"
Cohesion: 0.05
Nodes (41): 10. Ricompense e meta, 11. Monetizzazione (valori predefiniti, prezzi in Robux da decidere), 1. Formule principali, 2. Ingredienti (scatole del fornitore), 3. Ricette, 4. Licenze, 5.1 Sedute, tavoli e bancone, 5.2 Cucina e magazzino (+33 more)

### Community 17 - "Controllers/Tutorial.luau"
Cohesion: 0.05
Nodes (47): 12. Interfaccia e lingue, Data.role(), active(), clearViews(), FirstPerson.cursorFree(), FirstPerson.Start(), setHeldLabels(), shortcut() (+39 more)

### Community 18 - "8. Progressione"
Cohesion: 0.15
Nodes (13): 8.10 Eventi stagionali, 8.1 Valute, 8.2 Livello del ristorante (XP), 8.3 Licenze, 8.4 Miglioramenti (upgrade), 8.5 bis Cartelli "in vendita", 8.5 Espansioni, 8.6 Personale (automazione) (+5 more)

### Community 19 - "Sakura Ramen & Sushi Tycoon — Game Design Document"
Cohesion: 0.20
Nodes (10): 0. Decisioni già prese, 11. Grafica e atmosfera, 12. Monetizzazione (predisposta), 13. Priorità di realizzazione, 14. Da decidere più avanti (non blocca lo sviluppo), 1. Visione, 7. Menu e prezzi, Durata prevista (+2 more)

### Community 20 - "Screens/Shop.luau"
Cohesion: 0.31
Nodes (15): BUILD.recipes(), BUILD.reno(), BUILD.rooms(), BUILD.staff(), BUILD.upgrades(), card(), cardSize(), effectText() (+7 more)

### Community 21 - "logic_spec.lua"
Cohesion: 0.09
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
Cohesion: 0.16
Nodes (18): Progression.addMastery(), Progression.addXp(), Progression.priceOf(), Formulas.addXp(), Formulas.dishPrice(), Formulas.levelReward(), Formulas.masteryLevel(), Formulas.offlineEarnings() (+10 more)

### Community 28 - "Camera.luau"
Cohesion: 0.05
Nodes (61): Camera.apply(), Camera.applyRoofs(), Camera.currentFloor(), Camera.isFirstPerson(), Camera.isIndoors(), Camera.mode(), Camera.scaleTurn(), Camera.setBuildView() (+53 more)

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

### Community 33 - "Npc.luau"
Cohesion: 0.15
Nodes (13): describe(), loadAnims(), moveTo(), Npc.acquireCustomer(), Npc.create(), Npc.emote(), Npc.release(), Npc.sit() (+5 more)

### Community 34 - "Net/init.luau"
Cohesion: 0.83
Nodes (3): getFolder(), Net.event(), Net.func()

### Community 36 - "shared_locale"
Cohesion: 0.10
Nodes (12): screen.ready(), state(), today(), claimedSet(), elapsed(), nextGift(), screen.tick(), need() (+4 more)

### Community 39 - "Ramen Shop – Piano di rilancio completo"
Cohesion: 0.11
Nodes (17): 10. Tutorial, 11. Monetizzazione, 12. Regole tecniche per Claude Code, 13. Fasi di lavoro (in ordine), 1. Obiettivo, 2. Problemi attuali (da risolvere), 3. Giochi di riferimento (prendere i principi, non copiare la grafica), 4. Stile visivo: COLORI ACCESI (+9 more)

### Community 48 - "UI.luau"
Cohesion: 0.22
Nodes (14): measure(), placeHolder(), UI.blockTouch(), UI.close(), UI.Init(), UI.isTouch(), UI.open(), UI.refreshAll() (+6 more)

### Community 49 - "World.luau"
Cohesion: 0.21
Nodes (16): 14. Prestazioni, buildEmptyLot(), buildStreet(), quiet(), World.clear(), World.fixedRects(), World.floorY(), World.folders() (+8 more)

### Community 50 - "script_parent_parent_core"
Cohesion: 0.06
Nodes (53): apply(), hereX(), Neighbours.step(), setNpc(), setPlot(), setting(), Analytics.levelUp(), Analytics.sakura() (+45 more)

### Community 61 - "Windows.luau"
Cohesion: 0.31
Nodes (10): point(), rectOnWall(), roomSide(), split(), subtract(), Windows.box(), Windows.compute(), Windows.covers() (+2 more)

### Community 64 - "Scene.luau"
Cohesion: 0.05
Nodes (13): Pointer:step(), shown(), World.surfaceOf(), Footprint.subtractRect(), override(), facadeColor(), floorY(), holesFor() (+5 more)

### Community 65 - "env.lua"
Cohesion: 0.05
Nodes (39): ancestors(), attrSignal(), cloneTree(), eventOf(), fireIf(), inGame(), kids(), methods.AddTag() (+31 more)

### Community 66 - "People.luau"
Cohesion: 0.18
Nodes (40): apply(), Avatar.heightOf(), Avatar.normalize(), Avatar.Start(), add(), apron(), backpack(), ball() (+32 more)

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
Cohesion: 0.09
Nodes (37): bumpCombo(), chooseOrder(), countOf(), dirtyNear(), dishKind(), eat(), entrance(), floorPos() (+29 more)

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
Cohesion: 0.08
Nodes (37): Sim.waitFor(), Sim.trigger(), task.wait(), use(), goTo(), hiddenShare(), inside(), join() (+29 more)

### Community 78 - "shared_models_registry"
Cohesion: 0.32
Nodes (6): Ambient.Start(), offset(), track(), folder(), World.Init(), Registry.load()

### Community 79 - "Meta.luau"
Cohesion: 0.21
Nodes (15): checkAchievements(), claimAchievement(), claimDaily(), claimQuest(), computeOffline(), dayIndex(), daySeconds(), ensureQuests() (+7 more)

### Community 80 - "Progression.luau"
Cohesion: 0.10
Nodes (26): Net.fire(), Net.fireAll(), Net.fx(), Net.invoke(), Net.notify(), Net.notifyAll(), Net.num(), Net.on() (+18 more)

### Community 81 - "ui_preview.py"
Cohesion: 0.12
Nodes (21): backdrop(), Canvas, cmap(), draw_element(), draw_text(), emoji_image(), fill_image(), font() (+13 more)

### Community 82 - "Controllers/Interaction.luau"
Cohesion: 0.09
Nodes (29): aimingCenter(), castAt(), findTarget(), handsKind(), hrp(), inRange(), Interaction.highlightRecipe(), Interaction.Init() (+21 more)

### Community 83 - "Thumbs.luau"
Cohesion: 0.67
Nodes (5): source(), strip(), Thumbs.add(), Thumbs.enabled(), Thumbs.later()

### Community 84 - "boot.lua"
Cohesion: 0.20
Nodes (16): child(), joinArgs(), nodeAt(), print(), props(), relPath(), require(), runScript() (+8 more)

### Community 86 - "HUD.luau"
Cohesion: 0.08
Nodes (33): Data.applyLanguage(), Data.canBuild(), Data.Init(), Data.isMine(), Data.m(), Data.plotAttr(), Data.plotFolder(), Data.plotId() (+25 more)

### Community 92 - "RamenYa.luau"
Cohesion: 0.24
Nodes (10): banner(), bowlArt(), high(), label(), nc(), pendant(), pitcher(), point() (+2 more)

### Community 93 - "Furniture.luau"
Cohesion: 0.38
Nodes (13): chair(), condiments(), counter(), cushion(), ledgeProps(), nc(), placeSetting(), point() (+5 more)

### Community 95 - "Appliance.luau"
Cohesion: 0.06
Nodes (90): Appliance.addDirtyToSink(), Appliance.hasBroth(), Appliance.hasRice(), Appliance.hold(), Appliance.Init(), Appliance.load(), Appliance.needsRefill(), Appliance.sinkPile() (+82 more)

### Community 96 - "Cooking.luau"
Cohesion: 0.16
Nodes (20): broadcast(), Cooking.addTicket(), Cooking.clearTickets(), Cooking.Init(), Cooking.isRecipeInProgress(), Cooking.maxTickets(), Cooking.readyDishes(), Cooking.removeTicket() (+12 more)

### Community 97 - "Economy.luau"
Cohesion: 0.19
Nodes (15): drawJars(), Economy.add(), Economy.boostActive(), Economy.charge(), Economy.collectTips(), Economy.ledgerOf(), Economy.multiplier(), Economy.redrawJars() (+7 more)

### Community 98 - "10. Interfaccia"
Cohesion: 0.40
Nodes (5): 10. Interfaccia, Guida dell'ordine, Oggetti in mano, Telecamera e comandi, Tutorial

### Community 101 - "Day.luau"
Cohesion: 0.12
Nodes (20): color3(), LightingC.apply(), LightingC.Init(), LightingC.Start(), setAll(), track(), Day.broadcast(), Day.Init() (+12 more)

### Community 102 - "typeof"
Cohesion: 0.50
Nodes (4): typeof(), checkStorable(), cm.AnalyticsService.LogEconomyEvent(), encode()

### Community 103 - "task.delay"
Cohesion: 0.13
Nodes (19): Sim.runScenario(), toClient(), hpop(), hpush(), less(), pack(), resume(), schedule() (+11 more)

### Community 107 - "street.lua"
Cohesion: 0.22
Nodes (8): defaultsFor(), newInstance(), goTo(), heard(), join(), cm.DataModel.GetService(), Sim.addPlayer(), Sim.noticesFor()

### Community 115 - "Guide.luau"
Cohesion: 0.24
Nodes (15): clearMarks(), distance(), Guide.close(), Guide.create(), Guide.hide(), Guide.open(), Guide.refresh(), Guide.show() (+7 more)

### Community 116 - "Color.hex"
Cohesion: 0.16
Nodes (17): icons(), make(), makeCustomer(), outline(), paintRankings(), rankingGui(), rankLabel(), rankRow() (+9 more)

### Community 118 - "Controllers/Audio.luau"
Cohesion: 0.07
Nodes (43): runTrain(), ambienceLoop(), Audio.attachTrain(), Audio.play(), Audio.Start(), Audio.step(), Audio.trainVolume(), customersInside() (+35 more)

### Community 119 - "Logic/Shop.luau"
Cohesion: 0.47
Nodes (9): finish(), level(), Shop.ad(), Shop.buyable(), Shop.expansion(), Shop.hire(), Shop.license(), Shop.staffSlots() (+1 more)

### Community 123 - "runLocal"
Cohesion: 0.53
Nodes (6): clientRequire(), envFor(), props(), relPath(), runLocal(), Sim.startClient()

### Community 125 - "Sim.click"
Cohesion: 0.50
Nodes (4): buttonOf(), guiOf(), Sim.click(), Sim.findText()

### Community 126 - "Geometry.compute"
Cohesion: 0.20
Nodes (10): 7. Salvataggi, Regole, Replica al client, Schema (versione 1), clearWindows(), World.ctx(), World.recompute(), Geometry.compute() (+2 more)

### Community 138 - "shared_logic_formulas"
Cohesion: 0.23
Nodes (8): Data.storeAvailable(), applyProduct(), grantPass(), Monetization.has(), Monetization.Init(), Monetization.yenMultiplier(), passCfg(), processReceipt()

### Community 146 - "camBasis"
Cohesion: 0.40
Nodes (5): camBasis(), cm.Camera.ScreenPointToRay(), cm.Camera.ViewportPointToRay(), cm.Camera.WorldToScreenPoint(), cm.Camera.WorldToViewportPoint()

### Community 148 - "floors.lua"
Cohesion: 0.60
Nodes (3): railAt(), steps(), tagged()

### Community 150 - "Sim.press"
Cohesion: 0.67
Nodes (3): casDispatch(), inputObject(), Sim.press()

### Community 151 - "fromClient"
Cohesion: 0.67
Nodes (3): cm.RunService.IsClient(), cm.RunService.IsServer(), fromClient()

## Knowledge Gaps
- **49 thin communities (<3 nodes) omitted from report** — run `graphify query` to explore isolated nodes.

## Suggested Questions
_Questions this graph is uniquely positioned to answer:_

- **Why does `Piano tecnico — architettura e implementazione` connect `Piano tecnico — architettura e implementazione` to `Bilanciamento — numeri, prezzi e sblocchi`, `Controllers/Tutorial.luau`, `World.luau`, `10. Sistemi di gioco`, `Geometry.compute`?**
  _High betweenness centrality (0.066) - this node is a cross-community bridge._
- **Are the 103 inferred relationships involving `Kit.box()` (e.g. with `makeScene()` and `B.doorFrame()`) actually correct?**
  _`Kit.box()` has 103 INFERRED edges - model-reasoned connections that need verification._
- **Should `Screens/Build.luau` be split into smaller, more focused modules?**
  _Cohesion score 0.1168091168091168 - nodes in this community are weakly interconnected._
- **Why does `Color.hex()` connect `Color.hex` to `Scene.luau`, `Npc.luau`, `People.luau`, `Kit.box`, `Kit.new`, `Controllers/Build.luau`, `Street.luau`, `Food.luau`, `Controllers/Interaction.luau`, `Guide.luau`, `Screens/Shop.luau`, `Controllers/Audio.luau`, `RamenYa.luau`, `Appliance.luau`?**
  _High betweenness centrality (0.037) - this node is a cross-community bridge._
- **Are the 62 inferred relationships involving `Kit.cyl()` (e.g. with `makeScene()` and `B.entranceDetail()`) actually correct?**
  _`Kit.cyl()` has 62 INFERRED edges - model-reasoned connections that need verification._
- **Should `sim/client.lua` be split into smaller, more focused modules?**
  _Cohesion score 0.0392156862745098 - nodes in this community are weakly interconnected._
- **Why does `Sakura Ramen & Sushi Tycoon — Game Design Document` connect `Sakura Ramen & Sushi Tycoon — Game Design Document` to `6. Clienti`, `10. Interfaccia`, `Bilanciamento — numeri, prezzi e sblocchi`, `8. Progressione`, `5. Cucina`, `9. Costruzione e decorazione`, `4. Rifornimento: tablet, consegne, magazzino, mensole`, `2. Il mondo`, `3. Ciclo di gioco`?**
  _High betweenness centrality (0.031) - this node is a cross-community bridge._