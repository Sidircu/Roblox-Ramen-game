# Ramen Shop – Piano di rilancio completo

> **Per Claude Code:** questo file descrive tutto quello che vogliamo fare sul gioco Roblox "Ramen Shop". Leggilo tutto prima di toccare il codice. Lavora **una fase alla volta** (sezione 11), nell'ordine indicato, e fermati alla fine di ogni fase per farmi provare il gioco in Roblox Studio. Rispondimi sempre in italiano.

---

## 1. Obiettivo

Trasformare il Ramen Shop da gioco "bruttino" a gioco Roblox **curato, colorato e completo**, al livello dei tycoon/simulator di successo di oggi:

- si capisce cosa fare nei primi **30 secondi**;
- ogni azione dà soddisfazione (animazione + suono + numero che sale);
- c'è sempre un **prossimo obiettivo** visibile sullo schermo;
- funziona bene **da telefono** (la maggior parte dei giocatori Roblox gioca da mobile);
- può guadagnare Robux senza essere "pay to win".

Non si riparte da zero: si tiene quello che funziona e si rifà il resto.

---

## 2. Problemi attuali (da risolvere)

| Problema | Descrizione |
| --- | --- |
| Interfaccia incasinata | Pulsanti semplici graficamente ma uso complicato, non si capisce cosa fare |
| Aspetto piatto | Grafica molto base, pochi colori, niente decorazioni |
| Sensazione di stretto | Il personaggio sembra grande, il locale è grande ma sembra soffocante |
| Niente "vita" | Piatti senza animazioni, pochi suoni, pulsanti che non attirano il clic |
| Tutorial scarso | Il giocatore nuovo si perde |

---

## 3. Giochi di riferimento (prendere i principi, non copiare la grafica)

| Gioco | Cosa prendiamo |
| --- | --- |
| **Sell Lemons** | Interfaccia molto colorata con tanti pulsanti ma chiara; loop semplice produci → vendi → migliora → automatizza → rinasci; guadagni anche offline |
| **+1 DMG Per Revive** (incremental) | Pulsanti che "chiamano" il clic; numeri grandi e leggibili; progresso visibile a colpo d'occhio |
| **Supermarket Together** | Negozio vivo pieno di clienti, gestione del locale da dentro, gioco in gruppo |
| **Pet Shop Tycoon** | Il locale si ingrandisce comprando pezzi nuovi: ogni acquisto si vede |
| **[UPD] Internet Cafe** | Arredamento e personalizzazione del locale come obiettivo a sé |

**Regola d'oro:** ogni azione del giocatore produce una reazione visibile e sonora.

---

## 4. Stile visivo: COLORI ACCESI

Stile **cartoon giapponese, vivace e saturo**, tipo simulator Roblox moderni (non pastello, non realistico).

### Palette

| Uso | Colore | HEX |
| --- | --- | --- |
| Azione principale / acquisto | Verde brillante | `#3DDC84` |
| Negozio / soldi | Giallo oro | `#FFD23F` |
| Ricette / cucina | Arancione | `#FF9F1C` |
| Personale | Azzurro | `#3AB0FF` |
| Decora | Rosa fucsia | `#FF5DA2` |
| Rinascita / premium | Viola | `#9B5DE5` |
| Pericolo / chiudi | Rosso | `#FF4D4D` |
| Contorni e ombre UI | Blu notte | `#2B2D42` |
| Testo | Bianco con contorno scuro | `#FFFFFF` + UIStroke `#2B2D42` |

### Regole grafiche UI
- Font: `Enum.Font.FredokaOne` (o `GothamBlack` per i numeri).
- Ogni pulsante: `UICorner` (raggio 12–16), `UIStroke` spesso (3–4 px, `#2B2D42`), `UIGradient` leggero dall'alto (colore più chiaro) al basso (colore pieno), icona grande + parola corta.
- Testo sempre con contorno (`TextStrokeTransparency = 0` o `UIStroke` sul testo), così si legge su qualsiasi sfondo.
- Usare `UIScale` / `UIAspectRatioConstraint` e dimensioni in Scale (non Offset) per funzionare su telefono, tablet e PC.

---

## 5. Spazio e mappa (togliere la sensazione di stretto)

- **Proporzioni**: riportare personaggio, porte e mobili alla scala standard di Roblox. Porte alte circa 1,5 volte il personaggio, corridoi larghi almeno 3 personaggi. Se il personaggio è stato ingrandito, riportarlo alla dimensione normale.
- **Soffitto più alto** e **finestre/vetrate grandi**.
- **Telecamera**: zoom di default un po' più lontano (`Player.CameraMinZoomDistance` / `CameraMaxZoomDistance` adeguati), così si vede gran parte del locale.
- **Esterno curato**: strada giapponese con lanterne, alberi di ciliegio, insegne, visibile dalle vetrate. Il locale non deve sembrare una scatola chiusa.
- **Zone distinte** separate da colori e pavimenti diversi, non da muri: cucina, bancone, sala, terrazza (da sbloccare).
- **Luce**: `Lighting` con ora del tramonto/sera, `Atmosphere`, `Bloom` leggero, `ColorCorrection` con saturazione un po' alta; lanterne con `PointLight` calde.

---

## 6. Grafica e decorazioni

- **Locale**: noren all'ingresso, lanterne di carta colorate, bancone in legno, sgabelli, insegna luminosa, piante di bambù, gatto portafortuna (maneki-neko) che muove la zampa.
- **Piatti**: ogni ramen ha la sua ciotola con **ingredienti visibili sopra** (uovo, naruto, nori, chashu, cipollotto) e **vapore** (ParticleEmitter) che sale.
- **Ricette rare**: ciotole dorate o arcobaleno con brillantini.
- **Clienti NPC**: aspetti diversi, fumetto sopra la testa (BillboardGui) con l'icona del piatto che vogliono e una barra di pazienza.
- **Decorazioni acquistabili**: il giocatore compra arredi per abbellire il locale; ogni arredo dà un piccolo bonus (più clienti o più mance).
- Modelli: usare il Creator Store gratuito dove serve, il resto costruito in Studio. Tu (Claude Code) scrivi gli script e mi dici quali modelli inserire e dove, se non puoi crearli via codice.

---

## 7. Interfaccia (HUD)

Regola base: **pochi pulsanti fissi, grandi e colorati**. Tutto il resto si apre da lì.

- **In alto al centro**: soldi (moneta) e gemme in grande, con animazione quando salgono (il numero "pulsa" e si ingrandisce un attimo). Numeri abbreviati: 1.2K, 3.4M, 5.6B.
- **Colonna fissa a sinistra** (dall'alto): Negozio (giallo), Ricette (arancione), Personale (azzurro), Decora (fucsia), Rinascita (viola).
- **Pallino rosso con numero** sul pulsante quando c'è qualcosa da comprare o da ritirare.
- **A destra**: Premio giornaliero, Game pass/Shop Robux, Impostazioni (piccolo).
- **In basso al centro**: barra dell'obiettivo attuale, es. "Servi 10 ramen al miso: 4/10", con ricompensa visibile.
- **Finestre**: tutte con lo stesso stile (sfondo colorato, angoli arrotondati, bordo spesso), bottone **X rosso sempre in alto a destra**, apertura con animazione "pop".
- Niente schermate piene di testo: icone + numeri + parole corte.

---

## 8. Animazioni e suoni (game feel)

Ogni azione = **movimento + particelle + suono**.

| Momento | Animazione | Suono |
| --- | --- | --- |
| Passaggio su pulsante | Si ingrandisce del 5–8% | — |
| Clic pulsante | Rimbalzo (scala 0.9 → 1.05 → 1) | Clic morbido |
| Cucina | Ingredienti che cadono nella ciotola uno a uno, brodo che bolle, vapore, fiamma | Sfrigolio, bollore |
| Servizio | Ciotola che vola verso il cliente, cliente felice con cuoricini | "Ding" |
| Guadagno | Monete che saltano dal cliente al contatore in alto | Tintinnio monete |
| Acquisto | Oggetto nuovo appare con "pop" e scintille | Pop + scintillio |
| Livello su / obiettivo | Schermo che brilla, coriandoli | Fanfara breve |
| Sottofondo | — | Musica lo-fi giapponese allegra + rumori del locale |

Strumenti: `TweenService`, `ParticleEmitter`, `SoundService` (con gruppi musica/effetti e volume regolabile nelle impostazioni). Suoni dalla libreria audio gratuita di Roblox.

---

## 9. Progressione e loop di gioco

**Loop:** Prepari il ramen → Servi i clienti → Guadagni monete → Migliori il locale → (ripeti). A fine percorso: **Rinascita**.

Sbloccabili:
- **Ricette**: shoyu → miso → tonkotsu → piccante → ricette rare ed evento. Ogni ricetta vale di più.
- **Personale**: cuoco automatico, cameriere automatico, cassiere; migliorabili in velocità.
- **Espansioni**: più tavoli, terrazza, secondo piano, food truck esterno.
- **Rinascita**: azzera soldi e upgrade base, dà un **moltiplicatore permanente** ai guadagni.
- **Guadagni offline**: quando il giocatore rientra riceve una parte di quanto avrebbe guadagnato (finestra "Bentornato! Hai guadagnato X").
- **Eventi a tempo**: clienti VIP e ordini urgenti che pagano il doppio.
- **Obiettivi**: catena di missioni sempre visibile in basso.
- **Classifica**: soldi totali e rinascite (OrderedDataStore).

---

## 10. Tutorial

Si impara giocando, dura circa **2 minuti**, porta fino al primo acquisto.

1. Lo chef anziano del locale dà il benvenuto (una frase in un fumetto).
2. Freccia luminosa sulla pentola: prepari il primo ramen.
3. Freccia sul cliente: lo servi e vedi le monete volare.
4. Si accende il pallino sul Negozio: compri il primo sgabello.
5. Lo chef dà il primo obiettivo e sparisce.

Un solo pulsante evidenziato alla volta, il resto oscurato. Chi ha già fatto il tutorial lo salta (flag salvato nel DataStore).

---

## 11. Monetizzazione

Chi non paga deve poter fare tutto; chi paga va solo più veloce o più bello.

| Tipo | Esempi |
| --- | --- |
| Game pass (una volta) | Soldi x2 per sempre, cuoco automatico, VIP (tavolo dorato + tag in chat), cucina più veloce |
| Prodotti sviluppatore (ripetibili) | Boost x2 per 15 minuti, pacchetti monete, ingredienti rari |
| Estetici | Ciotole speciali, insegne, temi del locale (inverno, festival, notte) |
| Gratis ma utili | Premio giornaliero con serie di giorni, bonus per chi entra nel gruppo Roblox, codici |

Usare `MarketplaceService` con `ProcessReceipt` gestito correttamente (mai dare l'oggetto due volte, mai perderlo). Prezzi da decidere dopo.

---

## 12. Regole tecniche per Claude Code

- **Prima di tutto leggi il codice esistente** e fammi un riassunto di com'è organizzato e cosa non va.
- **Non rompere i salvataggi**: se cambi la struttura dei dati nel DataStore, aggiungi una migrazione dai vecchi dati.
- **Logica sul server, grafica sul client**: soldi, acquisti e ricompense si decidono solo sul server; il client chiede tramite RemoteEvent/RemoteFunction e il server controlla sempre (anti-exploit).
- Codice organizzato in **ModuleScript** riutilizzabili: configurazione (prezzi, ricette, upgrade) in un unico modulo `Config` facile da modificare.
- Salvataggio con `pcall`, salvataggio automatico ogni qualche minuto e alla chiusura (`BindToClose`).
- Commenti brevi in italiano nel codice.
- **Non cancellare** script o modelli senza chiedermelo.
- Alla fine di ogni fase dimmi esattamente **cosa provare in Studio** e cosa devo fare a mano (es. inserire un modello).

---

## 13. Fasi di lavoro (in ordine)

Ogni fase si chiude solo quando l'ho provata in Studio e mi va bene.

1. **Base e spazio**: analisi del codice, riordino, `Config` centrale, scala del personaggio e dei mobili, telecamera, luci. *Fatto quando:* il locale non sembra più stretto.
2. **Interfaccia**: nuova HUD con palette accesa, colonna pulsanti, contatori animati, finestre con stile unico, pallini rossi, layout mobile. *Fatto quando:* un amico capisce cosa fare senza spiegazioni.
3. **Game feel**: animazioni di cucina e servizio, monete che volano, pulsanti che rimbalzano, suoni e musica. *Fatto quando:* servire un ramen dà soddisfazione.
4. **Decorazioni**: arredi, ciotole con ingredienti, esterno, decorazioni acquistabili con bonus.
5. **Progressione**: ricette, personale automatico, espansioni, rinascita, guadagni offline, obiettivi, classifica.
6. **Tutorial**: guida dello chef.
7. **Monetizzazione e lancio**: game pass, prodotti, premio giornaliero, codici; poi icona e miniatura accattivanti e test con amici.

**Prossimo passo:** inizia dalla Fase 1. Leggi il progetto e mandami prima il riassunto e il piano della fase, poi procedi.

---

## Stato delle fasi (aggiornato dal codice)

- **Fase 1 – Base e spazio**: fatta, da provare in Studio.
  - Vetrate vere sul muro della strada delle sale (`Config/Building`, `Logic/Windows`).
  - Soffitto chiaro, piastrelle in cucina e cemento in magazzino.
  - Avatar troppo alti riportati alla misura standard (`GameConfig.Avatar`, `Services/Avatar`).
  - Telecamera più ampia (`GameConfig.Camera`).
  - Luce con ora d'oro lunga e colori più vivi (`Config/Lighting`, `Logic/DayLight`).
  - Salvataggi: migrazione alla versione 13 dei dati.
  - Commenti nel codice: in inglese, come chiede `CLAUDE.md`.
- **Fase 2 – Interfaccia**: fatta, da provare in Studio (l'utente ha chiesto di fare tutte le fasi e provare alla fine).
  - Palette accesa e regole grafiche in `Config/UiTheme` (colori, angoli, bordi, rimbalzi).
  - `UI/Kit` rifatto: pulsanti colorati con contorno blu notte e Fredoka, finestre con barra colorata e X rossa, schede, pallini rossi che fanno saltellare il pulsante, rimbalzo al clic.
  - HUD nuova: soldi in alto al centro con numeri corti, colonna a sinistra (Ingredienti, Negozio, Ricette, Personale, Decora, Rinascita), pulsanti tondi a destra (Regali, Giornaliero, Premium, Amici, Opzioni), barra dell'obiettivo in basso con il premio, layout per telefono.
  - Il vecchio negozio a cinque schede diviso in Negozio, Ricette e Personale; la rinascita ha una finestra sua.
  - Opzioni con i pulsanti di tutto ciò che prima stava solo nel telefono; tasti M (ricette) e K (personale).
- **Fase 3 – Game feel**: fatta, da provare in Studio.
  - Cucina: ingredienti che cadono nella ciotola, brodo a gocce, vapore e bolle, fiammate con luce, pezzetti dal tagliere (`Controllers/Effects`, ricetta nel `Fx("step")`).
  - Servizio: la ciotola vola dalle mani al tavolo, 😋, tre cuori e «ding»; monete al portafoglio solo del ristorante giusto, con tintinnio; spesa in rosso sotto il portafoglio.
  - Livello: schermata di festa con bagliore, raggi, coriandoli, fanfara e cosa si sblocca (`UI/Celebrate`).
  - Audio in tre gruppi (musica, effetti, ambiente) legati ai cursori delle Opzioni.
- **Fase 4 – Decorazioni**: fatta, da provare in Studio.
  - Già presenti dal lavoro precedente: noren, lanterne colorate che oscillano, maneki-neko che muove la zampa (+1% di mance ciascuno, fino a tre; quello d'oro +3%), bambù, insegna luminosa e insegna personalizzabile, ciotole con ingredienti visibili e vapore, clienti con fumetto (icona del piatto e barra di pazienza), catalogo di decorazioni con punti ambiente (più clienti, pazienza e mance), strada esterna con palazzi, ciliegi, distributori luminosi e treno serale.
  - Nuovo: **ciotole rare** dorate (5%, ×1,5 il prezzo, ×2 l'esperienza) e arcobaleno (1%, ×3 e ×3) con brillantini, bagliore, annuncio e stelline; la ciotola stessa diventa d'oro o a strisce colorate, in mano, sul tavolo e in volo (`GameConfig.RareBowls`, `Logic/Rarity`, scenario `rare`).
  - Nuovo: mentre decori, la pillola in alto mostra ambiente, prossimo traguardo, livello e bonus; le schede del catalogo mostrano punti ambiente e bonus mance.
- **Fase 5 – Progressione**: fatta, da provare in Studio.
  - Già presenti dal lavoro precedente: catena di ricette (licenze dal ramen shoyu ai piatti regionali), personale automatico migliorabile, espansioni (tavoli, terrazza, secondo piano…), rinascita (franchise: +25% yen e +10% XP per stella), guadagni offline, classifiche.
  - Nuovo: **catena di missioni** sempre visibile in basso (55 missioni in ordine con premio, una alla volta; `Config/Missions`, `Logic/Missions`, `Services/Meta`); dati alla versione 14, con la migrazione che fa partire i salvataggi vecchi dalla prima missione del loro livello.
  - Nuovo: **cassiere** (livello 6) che svuota il barattolo delle mance e sparecchia.
  - Nuovo: **food truck** (livello 14, ¥60.000) parcheggiato davanti alla Sala Ovest, che vende da solo un piatto ogni 15 s a metà prezzo (`Services/FoodTruck`).
  - Nuovo: **eventi a tempo** che pagano ×2: ordini urgenti con conto alla rovescia (dal livello 3) e ospiti VIP con la corona (dal livello 5) (`Services/TimedEvents`).
  - Nuovo: classifica delle **stelle franchise** (rinascite) accanto a yen, piatti e Mi piace, sulle bacheche della strada (ora a quattro pannelli) e in Obiettivi.
  - Finestra «Bentornato!» rifatta: si apre dopo il caricamento, cifra grande in oro, monete che volano nel portafoglio.
- **Fase 6 – Tutorial**: fatta, da provare in Studio.
  - Il **Maestro Hiro**, il vecchio chef del locale, ti aspetta alla porta e ti saluta con la mano, poi ti accompagna in cucina e guarda quello che fai dalla postazione del ramen, sempre girato verso di te (`Services/Mentor`, numeri in `Config/Tutorial.Mentor`). Lo vede tutta la strada.
  - Parla con un **fumetto** sopra la testa (una battuta per passo) e con la sua **scheda** in basso: il suo ritratto, il nome, cosa fare (testi per computer, telefono e controller), i pallini dei passi, ▶ e Salta.
  - **Freccia luminosa** e contorno che brilla sulla postazione, poi sul cliente e sul piatto; le monete volano quando servi e il maestro ti regala ¥1.000.
  - **Pallino rosso sul Negozio**: il negozio si apre sulla nuova carta «Sgabello del bancone» e compri il primo sgabello (il bancone ora parte con 6 sgabelli su 12; `GameConfig.CounterSeats`, `Logic/CounterSeats`).
  - Poi raccogli e lavi la prima ciotola, il maestro ti regala 🌸10, ti mostra **la prima missione** della catena e se ne va salutando in una nuvola di fumo.
  - **Una cosa alla volta**: nei passi nel mondo i pulsanti della HUD sono scuriti; nei passi su un pulsante tutto lo schermo è scuro tranne quel pulsante (e la scheda).
  - Chi l'ha già fatto non lo rivede (`meta.tutorial` = −1, già salvato); chi era a metà riprende dal suo passo (i passi nuovi sono in fondo, nessuna migrazione dei dati).
- **Fase 7 – Monetizzazione e lancio**: fatta, da provare in Studio. Numeri in `03-BILANCIAMENTO.md` §11.
  - **Finestra 💎** a cinque schede (Pass, Boost, Monete, Stile, Gratis) con carte grandi, immagine 3D o icona, una riga di spiegazione e il pulsante col prezzo in Robux; dopo ogni acquisto una scheda con il grazie, coriandoli e fanfara. In Studio, finché gli ID sono 0, il pulsante «Prova gratis» dà la cosa senza pagare (`Screens/Premium`, `Services/Monetization.devGrant`).
  - **Game pass**: 2× yen, **cuoco automatico** (Kuma, uno chef tutto tuo che cucina ogni ordine, senza stipendio), **VIP** (+25% yen, [VIP] in chat, set d'oro con il tavolo VIP e quattro sedie d'oro), **cucina veloce** (−30% a ogni passaggio); restano vassoio extra, carrello grande, personale extra e pacchetto iniziale.
  - **Prodotti**: **boost ×2** di 15 minuti (il tempo si somma, chip ⚡ accanto all'orologio; come gli altri boost a tempo si ferma quando esci e riparte quando rientri), **ingredienti rari** (25 piatti rari in ordine fisso: 20 d'oro e 5 arcobaleno, chip ✨), ora di punta, insegna d'oro, pacchetti di yen (crescono col livello) e di gettoni 🌸.
  - **ProcessReceipt corretto**: ogni acquisto si segna nel profilo e si conferma a Roblox solo dopo il salvataggio; acquisti ripetuti, giocatori assenti, prodotti sconosciuti, chiamate doppie e salvataggi falliti provati nello scenario `monetization`.
  - **Estetici** con i gettoni 🌸 (`Config/Cosmetics`, `Services/Cosmetics`): 5 ciotole per tutti i piatti del ristorante, 3 stili premium dell'insegna (foglia d'oro, fiori di ciliegio, arcobaleno) e 3 temi del locale sulla strada (inverno, festa, notte).
  - **Insegna sempre leggibile**: le lettere troppo simili al fondo sono barrate nell'editor e il server le sostituisce (`Logic/SignColors`); gli stili stanno su due righe.
  - **Gratis**: serie giornaliera con bonus settimanale (+25% a settimana, fino al doppio), **gruppo Roblox** (regalo una volta e +5% di yen; `Config/Rewards.Group.Id`), nuovi codici del lancio (LAUNCH, KAMPAI, GOCHISOSAMA).
  - **Icona e miniature** disegnate (`assets/marketing`, in inglese e italiano; si rifanno con `node tools/marketing/render.js`).
  - Salvataggi: nessuna nuova versione dei dati (resta la 14); i campi nuovi (`cosmetics`, `rareLeft`, `boosts.x2`, `meta.groupGift`, `meta.daily.weeks`) si aggiungono da soli ai profili vecchi.
