#import "../utils.typ": *

= Dataset e Storage

== Il Dataset
Il dataset di partenza è il file `moviesDB.csv`. Contiene informazioni grezze sui film.
Le colonne di interesse per la nostra elaborazione sono i titoli, i generi e le recensioni numeriche.

== Configurazione Azure Blob Storage
Per ospitare i dati, è stato configurato un Account di Archiviazione Azure (Azure Blob Storage) con la seguente struttura di container:

- *Input*: Contenitore per i file grezzi in arrivo.
- *Output*: Contenitore per i file processati e pronti all'uso.

Verifichiamo innanzitutto che il container di destinazione sia pronto e inizialmente vuoto, per garantire la pulizia della prima esecuzione.

#screenshot(
  "blob_container_output_empty.png",
  "Container Output vuoto prima dell'esecuzione della pipeline",
  "Azure Portal -> Storage Account -> Containers -> Output",
  "Dimostrare lo stato iniziale pre-pipeline"
)

== Procedura di Caricamento
Il file `moviesDB.csv` viene caricato nel container `input`. È fondamentale verificare che il caricamento sia avvenuto correttamente.

#screenshot(
  "blob_container_input.png",
  "Container Input con il file moviesDB.csv caricato",
  "Azure Portal -> Storage Account -> Containers -> Input",
  "Dimostrare il caricamento del dataset di partenza"
)

Inoltre, per la gestione dei metadati, verifichiamo le proprietà base del file appena caricato.

#screenshot(
  "blob_input_file_properties.png",
  "Proprietà del file moviesDB.csv (size, last modified, metadata)",
  "Azure Portal -> Input -> moviesDB.csv -> Properties",
  "Base di confronto per la preservazione dei metadata"
)

Questa separazione garantisce che i dati originali non vengano mai sovrascritti, mantenendo una "Gold Copy" nel folder di input.
