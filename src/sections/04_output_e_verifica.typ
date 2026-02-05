#import "../utils.typ": *

= Output e Verifica

Al termine della configurazione, ho lanciato l'esecuzione della pipeline `PL_Movies_ETL` per testarne il funzionamento.

== Esecuzione della Pipeline (Debug & Trigger)
1.  All'interno del canvas della pipeline, ho cliccato sul pulsante *Add trigger* in alto e poi (opzionalmente) su *Trigger now* per un'esecuzione immediata, oppure ho utilizzato la modalità *Debug* per un test rapido.
2.  Ho atteso che il processo iniziasse e spostato l'attenzione sulla scheda *Output* in basso.
3.  Ho monitorato lo stato di avanzamento fino al completamento.

Come verifica finale dell'esecuzione:
1.  Nel menu laterale sinistro ho cliccato sull'icona del monitor (*Monitor*).
2.  Sotto *Pipeline runs*, ho individuato la mia esecuzione più recente.
3.  Ho constatato che lo stato fosse *Succeeded* (spunta verde).

#screenshot(
  "adf_pipeline_run_succeeded.png",
  "Pipeline run in stato 'Succeeded'",
  "Azure Data Factory -> Monitor -> Pipeline runs",
  "Dimostrare esecuzione end-to-end corretta"
)

== Verifica del File di Output
Per confermare che i dati fossero stati effettivamente trasformati e scritti, sono tornato su Azure Portal.

1.  Ho navigato nuovamente nel mio Storage Account `cinedata...`.
2.  Ho aperto la sezione *Containers*.
3.  Ho cliccato sul container `output`.
4.  Ho verificato la presenza di un nuovo file CSV (spesso nominato con un GUID o `part-0000...` a meno di configurazioni specifiche nel Sink).

#screenshot(
  "blob_container_output_filled.png",
  "Container Output con file risultante",
  "Azure Portal -> Containers -> Output",
  "Dimostrare il risultato finale della pipeline"
)

== Controllo Qualità Contenuto
Per essere certo che la logica ETL (Rinomina + Filtro) fosse corretta:

1.  Ho cliccato sul file generato.
2.  Ho selezionato la tab *Edit* (o *Preview*) per visualizzare le prime righe del file.
3.  Ho controllato l'Header: le colonne ora si chiamano `Film`, `Genere`, `Valutazione`.
4.  Ho controllato i Dati: scorrendo le righe, ho notato che la colonna `Valutazione` contiene solo valori superiori a 7 (es. 8, 9, 10). I film con voti 1-7 sono spariti.

#screenshot(
  "output_csv_preview.png",
  "Preview del file CSV di output con sole colonne Film, Genere, Valutazione",
  "Azure Portal -> Output -> file -> Edit/Preview",
  "Verifica rimappatura e filtraggio"
)

== Controllo Metadata
Infine, ho voluto verificare che i metadati di sistema fossero stati preservati o correttamente rigenerati.

1.  Sempre nella vista di dettaglio del blob di output, ho cliccato sulla tab *Properties*.
2.  Ho esaminato i campi standard.

#screenshot(
  "output_file_properties_metadata.png",
  "Proprietà del file di output con metadata preservati",
  "Azure Portal -> Output -> file -> Properties",
  "Dimostrare la preservazione dei metadata"
)

#note_box[
  *Esito Test*: Il test ha avuto successo completo. La pipeline filtra correttamente i dati e produce un output conforme alle specifiche di CineData Solutions.
]

== Conclusioni
Con questo progetto ho dimostrato la capacità di orchestrare un flusso di dati completo su Azure, partendo dall'ingestione raw fino alla produzione di un dataset pulito e pronto per il business, utilizzando strumenti serverless e scalabili come Data Factory e Blob Storage.
