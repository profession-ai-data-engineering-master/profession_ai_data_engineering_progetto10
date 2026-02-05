#import "../utils.typ": *

= Output e Verifica

Al termine della configurazione, ho lanciato l'esecuzione della pipeline `pl_movies_transform` per testarne il funzionamento.

== Esecuzione della Pipeline (Debug & Trigger)
1.  In Azure Data Factory Studio, dal menu laterale sinistro, ho cliccato su *Author*.
2.  Ho aperto la pipeline `pl_movies_transform`.
3.  Nel canvas, in alto, ho cliccato su *Add trigger*.
4.  Ho selezionato *Trigger now*.
5.  Nel pannello di conferma ho lasciato i default (nessun parametro richiesto) e ho cliccato su *OK*.
6.  Ho atteso l'avvio dell'esecuzione e ho osservato la tab *Output* in basso per vedere l'Activity Run dell'attività `copy_movies_filtered`.

Come verifica finale dell'esecuzione:
1.  Nel menu laterale sinistro ho cliccato su *Monitor*.
2.  In *Pipeline runs* ho individuato l'esecuzione più recente della pipeline `pl_movies_transform`.
3.  Ho cliccato sulla riga dell'esecuzione e ho verificato:
  -   *Status*: `Succeeded`
  -   presenza dell'Activity Run `copy_movies_filtered` in stato `Succeeded`

#screenshot(
  "adf_pipeline_run_succeeded.png",
  "Pipeline run in stato 'Succeeded'",
  "Azure Data Factory -> Monitor -> Pipeline runs",
  "Dimostrare esecuzione end-to-end corretta"
)

== Verifica del File di Output
Per confermare che i dati fossero stati effettivamente trasformati e scritti, sono tornato su Azure Portal.

1.  Nel Portale di Azure ho aperto lo Storage Account `stcinedataproject` (Resource Group `rg-cinedata-project`, Region `(Europe) Italy North`).
2.  Nel menu laterale ho cliccato su *Containers*.
3.  Ho cliccato sul container `output`.
4.  Ho verificato la presenza del file `movies_filtered.csv`.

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
4.  Ho controllato i Dati: scorrendo le righe, ho verificato che la colonna `Valutazione` contenesse solo valori superiori a 7.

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
