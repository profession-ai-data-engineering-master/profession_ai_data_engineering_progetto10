#import "../utils.typ": *

= Contesto e Obiettivo

== Descrizione dell'Azienda
*CineData Solutions* è un'azienda leader nell'ottimizzazione e trasformazione di dataset cinematografici per piattaforme di streaming e distribuzione digitale. La sua missione è rendere i dati sui film accessibili, integrati e arricchiti per i clienti del settore entertainment.

== Sfida Aziendale
L'azienda deve gestire enormi volumi di dati eterogenei (lingue e formati diversi). La necessità principale è creare una pipeline affidabile per:
- Tradurre e standardizzare i campi.
- Filtrare i contenuti poveri (bassa valutazione).
- Preparare i dati per le piattaforme di distribuzione.

== Soluzione Proposta
Ho sviluppato una pipeline di orchestrazione dati su *Azure Data Factory (ADF)*.
Il processo automatizzato che ho implementato prevede:
1. Ingestione del file `moviesDB.csv` da Azure Blob Storage.
2. Trasformazione e pulizia (rimappatura campi, filtro qualità).
3. Salvataggio del risultato pulito su un container di destinazione.

Gli obiettivi chiave che ho perseguito sono:
- *Efficienza*: Automazione del cleaning.
- *Qualità*: Solo film con rating > 7.
- *Standardizzazione*: Schema unificato (Film, Genere, Valutazione).
