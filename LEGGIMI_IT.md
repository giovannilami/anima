# Lavorare con anima

Anima fa suonare delle linee su un piano di 16 colonne per 7 righe. Ogni linea ha una testina che percorre i suoi step. La posizione di uno step decide la nota. Quando due testine arrivano insieme sulla stessa cella accesa c'è un **incontro**, e lì la linea può cambiare ottava, diventare un accordo, tacere, ripartire.

Si suona con la Grid, con il solo norns o con entrambi: le pagine del norns sono sempre le stesse.

## Primi minuti senza Grid

1. Avvia anima. Dopo l'intro trovi Canvas, ferma, con quattro linee già generate.
2. **K1 + K2**: parte. Lo stesso gesto ferma.
3. Gira **E1** fino a `V2`, poi muovi **E3**. Stai spostando una sola linea: cambiano le sue note e i punti in cui incontra le altre.
4. Tocca **K3**: anima cerca una nuova linea per quella voce. Con E1 su `all`, K3 rifà l'intera figura.
5. Se era meglio prima, **K1 + K3** annulla.
6. **K1 + E1** di uno scatto: sei in Material, dove si scolpiscono gli step.

## Primi minuti con la Grid

Anima si apre vuota e già in moto. Tieni un pad e premine un altro sulla stessa riga, colonna o diagonale: nasce una linea. Tocca le sue celle per accenderle. Oppure tocca K3 sul norns e parti da una figura generata, che poi correggi con le mani.

I comandi sui pad sono quelli di sempre. Tieni l'angolo **(16,8)** e premi 13 per Canvas, 14 per Lines, 15 per Intersections: cambia pagina anche il norns. Vale anche al contrario con K1+E1. Material e Memory non hanno una pagina sulla Grid: mentre sono aperte, sotto le mani resta Canvas.

## I gesti che valgono ovunque

| Gesto | Cosa fa |
| --- | --- |
| K1 + E1 | Cambia pagina: Canvas, Material, Lines, Intersections, Memory |
| E1 | Sceglie la voce (in Memory non serve) |
| K1 + K2 | Avvia o ferma, sul beat |
| K2, tocco | Riporta all'inizio la voce, o tutte se in Canvas è scelto `all`. In Material accende o spegne lo step |
| K1 + K3 | Annulla. In Memory salva lo snapshot |

K2 e K3 agiscono quando li rilasci dopo un tocco breve. Se li tieni e giri un encoder diventano modificatori e il tocco non scatta. K1 va tenuto un momento prima di girare o premere: un tocco breve apre il menu del norns.

## Le pagine

### Canvas: la figura intera

![Canvas](docs/images/pages/canvas.png)

| Controllo | Cosa fa |
| --- | --- |
| E1 | `all` oppure una voce |
| E2 / E3 | Sposta in verticale / in orizzontale |
| K3, tocco | Genera la figura (`all`) o la sola voce |
| K1 + E2 | Incontri per battuta da cercare, 0–5 |
| K1 + E3 | Numero di linee da generare, 1–4 |

Con `all` la figura si muove tutta insieme: cambiano le note, gli incontri no. Per cambiare gli incontri muovi una voce sola. Un riquadro lampeggia sulla cella dove avviene un incontro. In basso a destra leggi la media prevista di incontri per battuta, calcolata senza contare chance, mute e LFO.

### Material: scolpire una linea

![Material](docs/images/pages/material.png)

I blocchi sono gli step, più alti dove la nota è più alta. La staffa indica lo step scelto, il quadratino in alto la testina. Le crocette segnano le celle condivise con altre linee. La mappa piccola mostra dove sta la linea fra le altre.

| | Da solo | K1 tenuto | K2 tenuto | K3 tenuto |
| --- | --- | --- | --- | --- |
| **E2** | Step | Lunghezza | Rate | Chance |
| **E3** | Sposta di un grado | Sposta di una riga, tre gradi | Hits | Angolo |

Un tocco di K2 accende o spegne lo step, un tocco di K3 genera una nuova linea per la voce.

- La nota dipende dalla posizione, quindi E3 sposta l'intera linea e non il singolo step.
- Una cella condivisa si accende e si spegne per tutte le linee che ci passano.
- Hits vale per la prossima generazione. Non ritocca la linea attuale.
- Se accorci una linea e poi la riallunghi, ritrovi i suoi step.
- Con la Grid, toccare una cella porta Material su quella linea e su quello step.

### Lines: come suona ogni voce

![Lines](docs/images/pages/lines.png)

E2 sceglie la riga, E3 cambia il valore: rate, direzione, chance, ratchet, mute, solo, trasposizione, velocity, durata, uscita e, se serve, voce n.b. **K3** accende e spegne chance, ratchet, mute e solo, come i pad. `75% off` significa che il valore è pronto ma spento. `LFO` indica un valore che si muove, `HOLD` uno congelato.

### Intersections: cosa succede agli incontri

![Intersections](docs/images/pages/intersections.png)

Una scelta per l'armonia e una per il ritmo, che possono convivere. Seguono l'LFO della voce e `LFO hold`, che ne congela i valori: entrambi si commutano con K3. In basso restano visibili rate, chance e ratchet.

### Memory: tenere e ritrovare

![Memory](docs/images/pages/memory.png)

E2 sceglie la riga ed E3 lo snapshot, da 1 a 8. **K1 + K3 salva, K3 richiama.** Sono gli stessi otto snapshot dei pad 1–8. Undo e Redo ripercorrono le ultime 16 modifiche. Clear toglie le linee, conserva i suoni e si può annullare.

Gli snapshot restano dopo lo spegnimento solo se salvi il doodle in **PARAMETERS > EDIT > SAVE/LOAD**.

## Un modo di lavorare

1. In Canvas chiedi pochi incontri (K1+E2 su 1 o 2) e genera finché la figura ti interessa.
2. In Intersections dai a due voci risposte diverse, per esempio una triade e un retrigger.
3. Salva il primo snapshot.
4. Muovi una sola voce con E3 e ascolta dove gli incontri si spostano.
5. In Material togli step invece di aggiungerne, poi prova lunghezze diverse fra loro: a pari rate, 5 e 7 si rincorrono più a lungo di 4 e 8.
6. Salva la variante in un altro snapshot e passa dall'uno all'altro.

## Cosa trovi in EDIT

- **GENERATE:** linee, incontri, lunghezza minima e massima, rate (`keep`, `all x1`, `mixed`), azioni agli incroci (`keep`, `harmony`, `harmony + rhythm`) e hits di ogni voce. I comandi `generate figure` e `undo` si possono mappare via MIDI.
- **TRACK 1–8:** uscita, MIDI, n.b. e i valori di Lines e Intersections.
- **LFO:** gli LFO di ogni traccia e i due generali, che muovono tutta la figura.
- **COMPOSITION:** scala, trasposizione, numero massimo di note.

## Buono a sapersi

- Durante il play le nuove linee e il reset entrano sul beat. Un asterisco nel titolo indica che qualcosa sta per entrare.
- La generazione crea al massimo quattro linee. A mano, con la Grid, si arriva a otto.
- Il numero di incontri è un obiettivo: con poche linee o rate lenti i valori alti possono non essere raggiunti.
- Se colleghi la Grid a script avviato, i pad funzionano subito. La figura generata e l'avvio da fermo dipendono invece da ciò che è collegato all'avvio.

I dettagli su Grid, LFO, ratchet, uscite e importazione da Animator sono nella [guida completa](docs/GUIDA_IT.md).
