#import "../utils.typ": *

= Dataset e Storage

== Il Dataset
Il dataset di partenza è il file `moviesDB.csv`, che contiene informazioni grezze sui film.
Le colonne di interesse per la nostra elaborazione sono i titoli, i generi e le recensioni numeriche.

== Creazione e Configurazione dello Storage
Per prima cosa, ho creato l'infrastruttura di storage necessaria su Azure Portal.

1.  Ho effettuato l'accesso al [Portale di Azure](https://portal.azure.com).
2.  Nella barra di ricerca in alto, ho digitato "Storage accounts" e ho selezionato il servizio corrispondente.
3.  Ho cliccato su *+ Create* per avviare la creazione di un nuovo account.
4.  Ho configurato i parametri di base:
    -   *Subscription*: Ho selezionato la mia sottoscrizione attiva.
    -   *Resource Group*: Ho creato un nuovo gruppo (o ne ho selezionato uno esistente).
    -   *Storage account name*: Ho inserito un nome univoco (es. `cinedatagroupXX`).
    -   *Region*: Ho scelto la regione più vicina (es. `West Europe`).
    -   *Redundancy*: Ho impostato `LRS` (Locally-redundant storage) per risparmiare sui costi in ambiente di test.
5.  Ho cliccato su *Review* e poi su *Create* per confermare.

Una volta completato il deployment, ho cliccato su *Go to resource*.

== Gestione dei Container
Dalla pagina panoramica del mio Storage account, ho configurato i container per separare i dati grezzi da quelli elaborati.

1.  Nel menu laterale sinistro, sotto la sezione "Data storage", ho cliccato su *Containers*.
2.  Ho cliccato sul pulsante *+ Container* in alto.
3.  Nel pannello laterale, ho inserito il nome `input` e ho impostato il livello di accesso pubblico su *Private* (no anonymous access).
4.  Ho cliccato su *Create*.
5.  Ho ripetuto l'operazione creando un secondo container denominato `output`.

Prima di procedere, ho verificato che il container `output` fosse vuoto.

#screenshot(
  "blob_container_output_empty.png",
  "Container Output vuoto prima dell'esecuzione della pipeline",
  "Azure Portal -> Storage Account -> Containers -> Output",
  "Dimostrare lo stato iniziale pre-pipeline"
)

== Caricamento del Dataset (Upload)
Successivamente, ho caricato il file sorgente nel sistema.

1.  Ho cliccato sul nome del container `input` appena creato.
2.  Nella barra degli strumenti in alto, ho selezionato *Upload*.
3.  Nel pannello di caricamento, ho cliccato sull'icona della cartella per sfogliare i miei file locali.
4.  Ho selezionato il file `moviesDB.csv` dal mio computer.
5.  Ho espanso la sezione *Advanced* per verificare le opzioni di default, ma non ho apportato modifiche.
6.  Ho cliccato sul pulsante *Upload* in basso.

Una volta completato il caricamento, ho visto il file comparire nella lista dei blob.

#screenshot(
  "blob_container_input.png",
  "Container Input con il file moviesDB.csv caricato",
  "Azure Portal -> Storage Account -> Containers -> Input",
  "Dimostrare il caricamento del dataset di partenza"
)

Per assicurarmi che il file fosse stato recepito correttamente dal sistema, ho cliccato sul nome del file `moviesDB.csv` per aprirne i dettagli. Nella scheda *Properties*, ho controllato la dimensione e i metadati di sistema standard (come il `Content-Type` e il `Last Modified`).

#screenshot(
  "blob_input_file_properties.png",
  "Proprietà del file moviesDB.csv (size, last modified, metadata)",
  "Azure Portal -> Input -> moviesDB.csv -> Properties",
  "Base di confronto per la preservazione dei metadata"
)
