#import "../utils.typ": *

= La Pipeline in Azure Data Factory

L'orchestrazione è gestita da una Pipeline ADF denominata `PL_Movies_ETL`.

== Configurazione delle Risorse
Per connettermi allo storage ho creato una connessione Linked Service e due Dataset.

=== Linked Service
Il *Linked Service* stabilisce il collegamento sicuro verso l'Azure Blob Storage che ho configurato in precedenza.

#screenshot(
  "adf_linked_service_blob.png",
  "Linked Service verso Azure Blob Storage configurato",
  "Azure Data Factory -> Manage -> Linked Services",
  "Dimostrare la connessione all'infrastruttura di storage"
)

=== Datasets
Ho definito due oggetti Dataset per rappresentare i dati in ingresso e in uscita:
1. *Input Dataset*: Punta a `input/moviesDB.csv`.
#screenshot(
  "adf_dataset_input_csv.png",
  "Dataset di input CSV con schema/preview",
  "ADF -> Author -> Datasets -> Input dataset",
  "Dimostrare la corretta lettura del file sorgente"
)

2. *Output Dataset*: Punta al folder `output/`.
#screenshot(
  "adf_dataset_output_csv.png",
  "Dataset di output configurato",
  "ADF -> Author -> Datasets -> Output dataset",
  "Dimostrare la destinazione dei dati trasformati"
)

== Logica di Trasformazione (Pipeline)
Ho configurato la Pipeline `PL_Movies_ETL` per gestire l'intero flusso di orchestrazione.

#screenshot(
  "adf_pipeline_overview.png",
  "Vista completa della pipeline nel canvas",
  "ADF -> Author -> Pipelines",
  "Mostrare l'orchestrazione complessiva del flusso"
)

Per applicare logiche di filtro e rinomina, ho utilizzato le capacità di trasformazione (es. Copy Activity o Data Flow).

=== 1. Rimappatura Colonne (Mapping)
Nella fase di copia, ho rinominato le colonne originali in inglese in italiano per rispettare lo standard richiesto:
- `Title` $->$ *Film*
- `Genre` $->$ *Genere*
- `Rating` $->$ *Valutazione*

#screenshot(
  "adf_copy_activity_mapping.png",
  "Mapping colonne EN -> IT (Film, Genere, Valutazione)",
  "Copy Activity -> Mapping",
  "Dimostrare la rimappatura richiesta"
)

=== 2. Filtro Qualità (Filter)
Ho applicato una condizione per escludere i film con valutazioni basse. Solo i record che soddisfano la condizione vengono processati.
Espressione logica: `Valutazione > 7`.

#screenshot(
  "adf_filter_rating_gt_7.png",
  "Filtro Valutazione > 7",
  "Copy Activity / Data Flow -> Filter settings",
  "Requisito funzionale centrale del progetto"
)

=== 3. Ottimizzazione (Parallel Copy)
Per garantire scalabilità, ho configurato le opzioni di copia parallela (Degree of Copy Parallelism) sul Sink.

#screenshot(
  "adf_copy_parallel_settings.png",
  "Impostazioni di parallel copy / DIU",
  "Copy Activity -> Settings",
  "Dimostrare esecuzione parallela del processo"
)
