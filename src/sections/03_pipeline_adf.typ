#import "../utils.typ": *

= La Pipeline in Azure Data Factory

Dopo aver preparato lo storage, ho configurato l'ambiente di orchestrazione utilizzando Azure Data Factory (ADF).

== Resource Group (rg-cinedata-project)
Per prima cosa ho creato il Resource Group `rg-cinedata-project`, selezionando la regione `(Europe) Italy North`, in modo da raggruppare tutte le risorse del progetto in un unico contenitore logico.

Quando ho creato le risorse di questo capitolo, ho sempre selezionato:

- *Resource group*: `rg-cinedata-project`
- *Region*: `(Europe) Italy North`

== Creazione della Data Factory
1.  Nel Portale di Azure, nella barra di ricerca in alto, ho digitato `Data factories` e ho selezionato il servizio *Data factories*.
2.  Ho cliccato su *+ Create*.
3.  Nella scheda *Basics* ho compilato i campi:
  -   *Subscription*: ho selezionato la mia sottoscrizione attiva.
  -   *Resource group*: ho selezionato `rg-cinedata-project`.
  -   *Name*: ho inserito `adf-cinedata-project`.
  -   *Region*: ho selezionato `(Europe) Italy North`.
4.  Ho cliccato su *Review + create*.
5.  Ho cliccato su *Create*.
6.  Al termine del deployment ho cliccato su *Go to resource*.

== Apertura di Azure Data Factory Studio
1.  Nella pagina della risorsa `adf-cinedata-project` ho cliccato su *Open Azure Data Factory Studio* (o *Launch Studio*).
2.  Ho atteso il caricamento dell'interfaccia web di ADF Studio.

== Configurazione del Linked Service (ls_blob_cinedata)
Una volta aperto ADF Studio, il primo passo operativo è stato creare la connessione verso il mio Blob Storage `stcinedataproject`.

1.  Nel menu laterale sinistro ho cliccato su *Manage*.
2.  Nella sezione *Connections* ho cliccato su *Linked services*.
3.  Ho cliccato su *+ New*.
4.  Ho selezionato *Azure Blob Storage* e ho cliccato su *Continue*.
5.  Nel pannello di configurazione ho compilato:
  -   *Name*: `ls_blob_cinedata`
  -   *Authentication type*: *Account key*
  -   *Azure subscription*: ho selezionato la mia sottoscrizione
  -   *Storage account name*: ho selezionato `stcinedataproject`
6.  Ho cliccato su *Test connection* e ho verificato l'esito di successo.
7.  Ho cliccato su *Create*.

#figure(
  image("../assets/adf_linked_service_blob.png", width: 90%),
  caption: "Linked Service verso Azure Blob Storage configurato",
)

== Creazione dei Datasets
Ho definito due oggetti Dataset per istruire ADF su come leggere e scrivere i dati.

=== Dataset di Input
1.  Nel menu laterale sinistro ho cliccato su *Author*.
2.  Accanto a *Datasets* ho cliccato su *+* e ho selezionato *Dataset*.
3.  Ho selezionato *Azure Blob Storage* e ho cliccato su *Continue*.
4.  Ho selezionato *DelimitedText* e ho cliccato su *Continue*.
5.  Nel campo *Name* ho inserito `ds_movies_input`.
6.  Nel campo *Linked service* ho selezionato `ls_blob_cinedata`.
7.  In *File path* ho selezionato `input/moviesDB.csv`.
8.  Ho selezionato *First row as header*.
9.  Ho verificato:
  -   *Column delimiter*: `Comma (,)`
  -   *Encoding*: `UTF-8`
10. Ho cliccato su *OK*.

#figure(
  image("../assets/adf_dataset_input_csv.png", width: 90%),
  caption: "Dataset di input CSV con schema/preview",
)

=== Dataset di Output
1.  Ho creato un secondo dataset: *+* → *Dataset* → *Azure Blob Storage* → *DelimitedText* → *Continue*.
2.  Nel campo *Name* ho inserito `ds_movies_output`.
3.  Nel campo *Linked service* ho selezionato `ls_blob_cinedata`.
4.  In *File path* ho selezionato `output/movies_filtered.csv`.
5.  Ho selezionato *First row as header*.
6.  Ho verificato:
  -   *Column delimiter*: `Comma (,)`
  -   *Encoding*: `UTF-8`
7.  Ho cliccato su *OK*.

*Nota*: per il dataset di output non ho importato lo schema da file esistente, perché `output/movies_filtered.csv` viene creato al primo run della pipeline (quindi in fase di configurazione il blob potrebbe non esistere ancora).

Alla fine della creazione dei dataset ho cliccato su *Publish all* per salvare.

== Creazione del Data Flow
Ho creato (e poi ho rifinito) il Mapping Data Flow `df_movies_transform` per fare una pulizia *ripetibile* del CSV `input/moviesDB.csv` (header anomali, titoli con virgole/virgolette, rating non sempre numerico), filtrare solo le righe con Valutazione > 7 e produrre l'output `output/movies_filtered.csv` con le sole colonne finali `Film`, `Genere`, `Valutazione`.

=== SOURCE (lettura CSV)
1.  In ADF Studio ho cliccato nel menu laterale sinistro su *Author*.
2.  Nel pannello di sinistra ho cliccato su *Data flows* per vedere l'elenco dei Data Flow.
3.  Ho cliccato su *+* e ho scelto *Mapping data flow*, poi ho scritto `df_movies_transform` nel campo *Name*.
4.  Nel canvas ho cliccato sul box *Source* (a sinistra) per aprire le sue proprietà nel pannello inferiore.
5.  Nella tab *Source settings* ho cliccato sul menu a tendina *Source dataset*.
6.  Ho selezionato `ds_movies_input`.
7.  Come *Nome flusso di output* ho scelto `srcMovies`.
8.  Ho controllato che il dataset `ds_movies_input` puntasse al percorso `input/moviesDB.csv` (lo verifico dal nome dataset e dal file path configurato nel dataset).
9.  Nella tab *Projection* della *Source* ho cliccato su *Import projection* per leggere lo schema dal file.
10. Ho verificato che il separatore fosse la virgola e che la prima riga fosse interpretata come intestazione (queste impostazioni sono quelle definite nel dataset DelimitedText, quindi controllo che la proiezione mostri le colonne con nomi coerenti e non tutte come `column1`, `column2`, ...).
11. Ho attivato il toggle *Data flow debug* nella barra in alto (se era spento), ho atteso che lo stato passasse a *Running* e poi sono tornato sul canvas del Data Flow.
12. Sono tornato sulla *Source* e ho aperto la tab *Data preview*.
13. Ho cliccato su *Refresh* per caricare un'anteprima.
14. Ho controllato nell'anteprima che i titoli con virgole e virgolette fossero letti nella colonna del titolo e non “spezzassero” la riga (se vedo colonne spostate, significa che le virgolette non sono state interpretate correttamente nel parsing del CSV).

=== DERIVED COLUMN (pulizia Rating)
Questo passaggio è necessario perché la colonna `Rating` nel CSV è una stringa e può contenere valori non numerici: se io provo a convertirla direttamente e poi la confronto con `> 7`, rischio errori logici (valori sporchi) e risultati incoerenti (righe scartate o incluse in modo errato).

1.  Nel canvas ho cliccato sul simbolo *+* accanto alla *Source*.
2.  Nel menu delle trasformazioni ho cliccato su *Derived Column*.
3.  Nel pannello delle proprietà ho cliccato sul nome della trasformazione e ho scritto `dcRatingCleanup`.
4.  Nella griglia delle colonne derivate ho cliccato su *+ Add* per aggiungere una nuova regola.
5.  Nel campo *Column* ho inserito `Rating_clean`.
6.  Nel campo dell'espressione ho cliccato su *Open expression builder* e ho inserito `trim(toString(Rating))`, poi ho cliccato su *Save*.
7.  Ho cliccato di nuovo su *+ Add* per aggiungere la seconda regola.
8.  Nel campo *Column* ho inserito `Rating_num`.
9.  Nel campo dell'espressione ho aperto l'expression builder e ho inserito:
  - `iif(regexMatch(trim(toString(Rating)), '^[0-9]+(\\.[0-9]+)?$'), toInteger(toDouble(trim(toString(Rating)))), toInteger(null()))`
10. Ho cliccato su *Save*.
11. Ho verificato che `Rating_num` fosse un numero (Integer) e che, quando il valore di `Rating` era sporco o vuoto, `Rating_num` risultasse `null`.

#figure(
  image("../assets/adf_derived_column_rating_clean.png", width: 90%),
  caption: "Derived Column: pulizia e conversione sicura del Rating",
)

=== FILTER
1.  Nel canvas ho cliccato sul simbolo *+* dopo `dcRatingCleanup`.
2.  Ho cliccato su *Filter*.
3.  Nel pannello delle proprietà ho rinominato la trasformazione in `flRatingGt7`.
4.  Nel campo dell'espressione del filtro ho cliccato su *Open expression builder*.
5.  Ho inserito l'espressione `!isNull(Rating_num) && Rating_num > 7`.
6.  Ho cliccato su *Save*.
7.  Ho scelto questo ordine (prima `!isNull(Rating_num)` e poi `Rating_num > 7`) perché la comparazione `> 7` ha senso solo quando il valore è davvero numerico, quindi io escludo prima le righe “sporche” che diventano `null`.

=== DERIVED COLUMN (pulizia Titolo)
In questo passaggio normalizzo i titoli in formato catalogo, spostando l'articolo dalla coda all'inizio e mantenendo eventuali parentesi finali (titolo alternativo) in coda, senza tradurre e senza rimuovere le parentesi.

*Obiettivo*: creare/aggiornare la colonna `Film_clean` nella Derived Column dedicata ai titoli (`dcTitleCleanup`).

1.  Nel canvas ho cliccato sul simbolo *+* dopo `flRatingGt7`.
2.  Nel menu delle trasformazioni ho cliccato su *Derived Column*.
3.  Nel pannello delle proprietà ho rinominato la trasformazione in `dcTitleCleanup`.
4.  Nella griglia delle colonne derivate ho cliccato su *+ Add* per aggiungere una regola.
5.  Nel campo *Column* ho selezionato/creato la colonna `Film_clean`.
6.  Nel campo dell'espressione ho cliccato su *Open expression builder*.
7.  Nell'Expression Builder ho incollato questa logica (uso `regexMatch` per verificare e `regexExtract` per i gruppi):
```text
iif(
  endsWith(Title, ", L'"),
  concat("L'", trim(substring(Title, 1, length(Title) - 4))),
  iif(
    regexMatch(Title, '^(.+),\\s(The|A|An)(\\s*\\(.*\\))?$'),
    concat(
      regexExtract(Title, '^(.+),\\s(The|A|An)(\\s*\\(.*\\))?$', 2),
      ' ',
      regexExtract(Title, '^(.+),\\s(The|A|An)(\\s*\\(.*\\))?$', 1),
      coalesce(regexExtract(Title, '^(.+),\\s(The|A|An)(\\s*\\(.*\\))?$', 3), '')
    ),
    Title
  )
)
```
8.  Ho cliccato su *Save* per applicare l'espressione.

*Nota pratica sull'apostrofo*: nell'Expression Builder la stringa `L'` la rappresento come `L''` (doppio apice singolo) sia nel pattern sia nel confronto, perché l'apostrofo va escapato nella stringa.

*Test con Data preview* (con esempi reali):
1.  Con il debug *Running*, ho selezionato `dcTitleCleanup`.
2.  Ho aperto la tab *Data preview*.
3.  Ho cliccato su *Refresh*.
4.  Nell'anteprima ho filtrato/cercato la colonna `Title` per verificare questi casi e il valore atteso in `Film_clean`:
  - `Kid, The` → `The Kid`
  - `Farewell to Arms, A` → `A Farewell to Arms`
  - `Atalante, L'` → `L'Atalante`
  - `Last Laugh, The (Letzte Mann, Der)` → `The Last Laugh (Letzte Mann, Der)`

=== SELECT (pulizia schema)
In questa fase ho ripulito lo schema, ho identificato la vera colonna dei generi anche se l'header nel CSV era anomalo (es. `genresgenregenre`) e ho rinominato in modo esplicito le tre colonne finali richieste.

1.  Nel canvas ho cliccato sul simbolo *+* dopo `dcTitleCleanup`.
2.  Ho cliccato su *Select*.
3.  Nel pannello delle proprietà ho rinominato la trasformazione in `slColumnsFinal`.
4.  Nella tab del *Select* ho guardato l'elenco delle colonne in ingresso.
5.  Per capire qual era la colonna dei generi, ho cercato la colonna che conteneva la parola `genres` nel nome (anche se ripetuta) e ho verificato dall'anteprima che i valori fossero coerenti (liste di generi, non numeri e non date).
6.  Nella lista colonne ho lasciato selezionate solo queste quattro:
    - la colonna dell'identificativo (`Movies`)
    - la colonna del titolo normalizzato (`Film_clean`)
    - la colonna dei generi (es. `genresgenregenre` oppure `genres` in base al CSV)
    - la colonna numerica ripulita (`Rating_num`)
7.  Per tutte le altre colonne ho cliccato sull'icona di rimozione (cestino) per eliminarle dallo schema in uscita.
8.  Nella stessa tab ho rinominato in modo esplicito le colonne di output:
    - sulla riga di `Movies` ho cliccato nel campo del nome di output e ho scritto `Id`
    - sulla riga di `Film_clean` ho cliccato nel campo del nome di output e ho scritto `Film`
    - sulla riga della colonna generi ho scritto `Genere`
    - sulla riga di `Rating_num` ho scritto `Valutazione`
9.  Ho verificato che in uscita rimanessero *solo* `Id`, `Film`, `Genere`, `Valutazione` e che i tipi fossero coerenti (in particolare `Valutazione` numerica).

#figure(
  image("../assets/adf_select_columns_cleanup.png", width: 90%),
  caption: "Select: uso di Film_clean al posto di Title + rinomina finale (Film, Genere, Valutazione)",
)


=== SINK (output)
1.  Nel canvas ho cliccato sul simbolo *+* dopo `slColumnsFinal`.
2.  Ho cliccato su *Sink*.
3.  Come *Nome flusso di output* ho scelto `snkMoviesFiltered`.
4.  Nel pannello delle proprietà ho cliccato sulla tab *Sink settings*.
5.  Nel campo *Sink dataset* ho aperto il menu a tendina e ho selezionato `ds_movies_output`.
6.  Ho scelto di *non* importare lo schema direttamente dal blob di destinazione perché il file `output/movies_filtered.csv` non esiste ancora.
7.  Nella tab *Optimize* del *Sink*, in *Partition option*, ho selezionato *Single partition* per ottenere un singolo file CSV (invece di più file partizionati con nomi generati).
8.  Ho verificato che l'output mantenesse l'intestazione (prima riga con i nomi colonna), così nel file finale compaiono `Id,Film,Genere,Valutazione`.

=== VALIDAZIONE
1.  Nella barra in alto di ADF Studio ho cliccato su *Validate*.
2.  Ho controllato nel pannello dei messaggi che non ci fossero errori (in particolare errori di espressione nel *Derived Column* o di colonne mancanti nel *Select*).
3.  Ho cliccato su *Publish all* e ho atteso la conferma di pubblicazione completata.

#figure(
  image("../assets/adf_data_flow_complete.png", width: 90%),
  caption: "Mapping Data Flow completo (Source → Derived Column (Rating) → Filter → Derived Column (Title) → Select → Sink)",
)

== Creazione della Pipeline ETL
Con gli oggetti pronti, ho costruito la pipeline di orchestrazione.

1.  In *Author*, accanto a *Pipelines*, ho cliccato su *+* e ho selezionato *Pipeline*.
2.  Nel pannello delle proprietà, nel campo *Name*, ho inserito `pl_movies_transform`.

=== Aggiunta dell'Activity (copy_movies_filtered)
1.  Nel pannello *Activities* ho espanso *Move & transform*.
2.  Ho trascinato nel canvas l'attività *Data flow*.
3.  Ho selezionato l'attività e, nel campo *Name*, ho inserito `copy_movies_filtered`.
4.  *Chiarimento*: nonostante il nome `copy_movies_filtered`, questa è una *Data Flow activity* (non una Copy Activity). La trasformazione (pulizia + filtro + rinomina) avviene interamente dentro `df_movies_transform`.
5.  Nella tab *Settings* dell'attività ho selezionato il Data Flow `df_movies_transform`.

=== Impostazioni principali (Parallelismo e Performance)
1.  Con l'attività `copy_movies_filtered` selezionata, nella tab *Settings* ho configurato il compute del Data Flow per dare risorse sufficienti all'esecuzione (in base ai default suggeriti da ADF e alla dimensione del CSV).
2.  Ho lasciato il runtime su *AutoResolveIntegrationRuntime*.
3.  Non ho configurato opzioni di *Copy parallelism* o *DIU* perché non sto usando una Copy Activity: qui l'ottimizzazione passa dal compute del Data Flow e dalle sue opzioni (es. *Single partition* nel sink per avere un solo file).

#figure(
  image("../assets/adf_pipeline_activity_settings.png", width: 90%),
  caption: "Pipeline: impostazioni della Data Flow activity (copy_movies_filtered) con Data Flow selezionato (df_movies_transform)",
)

#figure(
  image("../assets/adf_pipeline_overview.png", width: 90%),
  caption: "Mostrare l'orchestrazione complessiva del flusso",
)

=== Snippet json

==== pl_movies_transform

```json
{
    "name": "pl_movies_transform",
    "properties": {
        "activities": [
            {
                "name": "copy_movies_filtered",
                "type": "ExecuteDataFlow",
                "dependsOn": [],
                "policy": {
                    "timeout": "0.12:00:00",
                    "retry": 0,
                    "retryIntervalInSeconds": 30,
                    "secureOutput": false,
                    "secureInput": false
                },
                "userProperties": [],
                "typeProperties": {
                    "dataflow": {
                        "referenceName": "df_movies_transform",
                        "type": "DataFlowReference"
                    },
                    "compute": {
                        "coreCount": 8,
                        "computeType": "General"
                    },
                    "traceLevel": "Fine"
                }
            }
        ],
        "annotations": [],
        "lastPublishTime": "2026-02-06T12:13:16Z"
    },
    "type": "Microsoft.DataFactory/factories/pipelines"
}
```
==== df_movies_transform

```json
{
    "name": "df_movies_transform",
    "properties": {
        "type": "MappingDataFlow",
        "typeProperties": {
            "sources": [
                {
                    "dataset": {
                        "referenceName": "ds_movies_input",
                        "type": "DatasetReference"
                    },
                    "name": "srcMovies"
                }
            ],
            "sinks": [
                {
                    "dataset": {
                        "referenceName": "ds_movies_output",
                        "type": "DatasetReference"
                    },
                    "name": "snkMoviesFiltered"
                }
            ],
            "transformations": [
                {
                    "name": "dcRatingCleanup"
                },
                {
                    "name": "flRatingGt7"
                },
                {
                    "name": "slColumnsFinal"
                },
                {
                    "name": "dcTitleCleanup"
                }
            ],
            "scriptLines": [
                "source(output(",
                "          movies as string,",
                "          Title as string,",
                "          genresgenregenre as string,",
                "          YEAR as string,",
                "          Rating as string",
                "     ),",
                "     allowSchemaDrift: true,",
                "     validateSchema: false,",
                "     ignoreNoFilesFound: false) ~> srcMovies",
                "srcMovies derive(Rating_clean = trim(toString(Rating)),",
                "          Rating_num = iif(regexMatch(trim(toString(Rating)), '^[0-9]+(\\\\.[0-9]+)?$'), toInteger(toDouble(trim(toString(Rating)))), toInteger(null()))) ~> dcRatingCleanup",
                "dcRatingCleanup filter(!isNull(Rating_num) && Rating_num > 7) ~> flRatingGt7",
                "dcTitleCleanup select(mapColumn(",
                "          Id = movies,",
                "          Film = Film_clean,",
                "          Genere = genresgenregenre,",
                "          Valutazione = Rating_num",
                "     ),",
                "     skipDuplicateMapInputs: true,",
                "     skipDuplicateMapOutputs: true) ~> slColumnsFinal",
                "flRatingGt7 derive(Film_clean = iif(\r",
                "  endsWith(Title, \", L'\"),\r",
                "  concat(\"L'\", trim(substring(Title, 1, length(Title) - 4))),\r",
                "  iif(\r",
                "    regexMatch(Title, '^(.+),\\\\s(The|A|An)(\\\\s*\\\\(.*\\\\))?$'),\r",
                "    concat(\r",
                "      regexExtract(Title, '^(.+),\\\\s(The|A|An)(\\\\s*\\\\(.*\\\\))?$', 2),\r",
                "      ' ',\r",
                "      regexExtract(Title, '^(.+),\\\\s(The|A|An)(\\\\s*\\\\(.*\\\\))?$', 1),\r",
                "      coalesce(regexExtract(Title, '^(.+),\\\\s(The|A|An)(\\\\s*\\\\(.*\\\\))?$', 3), '')\r",
                "    ),\r",
                "    Title\r",
                "  )\r",
                ")) ~> dcTitleCleanup",
                "slColumnsFinal sink(allowSchemaDrift: true,",
                "     validateSchema: false,",
                "     partitionFileNames:['movies_filtered.csv'],",
                "     skipDuplicateMapInputs: true,",
                "     skipDuplicateMapOutputs: true,",
                "     partitionBy('hash', 1)) ~> snkMoviesFiltered"
            ]
        }
    }
}
```

=== Validazione e Publish
1.  Nel menu superiore della pipeline ho cliccato su *Validate*.
2.  Ho verificato che non ci fossero errori di configurazione (in particolare che l'attività `copy_movies_filtered` puntasse a `df_movies_transform`).
3.  Ho cliccato su *Publish all* e ho atteso la conferma di pubblicazione.
