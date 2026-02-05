#import "../utils.typ": *

= Output e Verifica

Al termine dell'esecuzione della pipeline `PL_Movies_ETL`, ho verificato il successo dell'operazione e la correttezza dei risultati.

== Esecuzione della Pipeline
Innanzitutto, dal monitoraggio di Azure Data Factory, ho confermato che la pipeline fosse terminata con stato *Succeeded*.

#screenshot(
  "adf_pipeline_run_succeeded.png",
  "Pipeline run in stato 'Succeeded'",
  "Azure Data Factory -> Monitor -> Pipeline runs",
  "Dimostrare esecuzione end-to-end corretta"
)

== Verifica dell'Output
Accedendo al container `output` via Azure Portal, ho verificato la presenza del file elaborato.

#screenshot(
  "blob_container_output_filled.png",
  "Container Output con file risultante",
  "Azure Portal -> Containers -> Output",
  "Dimostrare il risultato finale della pipeline"
)

== Controllo Qualità e Contenuto
Aprendo l'anteprima del file (o scaricandolo), ho confermato che la trasformazione è avvenuta secondo i requisiti:
1. *Header*: Le colonne sono state rinominate correttamente in *Film*, *Genere*, *Valutazione*.
2. *Filtro*: Tutte le righe visibili presentano una *Valutazione* superiore a 7.

#screenshot(
  "output_csv_preview.png",
  "Preview del file CSV di output con sole colonne Film, Genere, Valutazione",
  "Azure Portal -> Output -> file -> Edit/Preview",
  "Verifica rimappatura e filtraggio"
)

== Verifica Metadata
Infine, ho controllato le proprietà del blob generato per assicurare che i metadati di sistema fossero coerenti e preservati.

#screenshot(
  "output_file_properties_metadata.png",
  "Proprietà del file di output con metadata preservati",
  "Azure Portal -> Output -> file -> Properties",
  "Dimostrare la preservazione dei metadata"
)

#note_box[
  *Esito Test*: Il test ha confermato che la pipeline filtra correttamente i film con voto <= 7 e produce un output schema-compliant.
]

== Conclusioni
Con questa pipeline ho dimostrato di poter automatizzare il flusso di pulizia e traduzione, riducendo l'intervento manuale e garantendo la qualità del dato per i processi a valle.
