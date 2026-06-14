# CineData — Pipeline ETL su Azure Data Factory per un dataset di film

Pipeline di orchestrazione dati su **Azure Data Factory** che ingerisce un catalogo
di film da **Azure Blob Storage**, lo pulisce e trasforma con un **Mapping Data Flow**
(normalizzazione titoli, conversione sicura del rating, filtro di qualità, rinomina
dei campi in italiano) e scrive il risultato in un container di output.

> 📄 **[Leggi il report completo del progetto (PDF)](./Report_Progetto10.pdf)**
> — architettura, configurazione passo-passo del portale Azure, logica del Data Flow e screenshot delle esecuzioni reali.

Progetto del **Master in Data Engineering** di ProfessionAI (corso *Data Engineering su Azure*).

---

## 🎯 Obiettivo

Il caso di business: **CineData Solutions** gestisce grandi volumi di dati eterogenei
sui film e ha bisogno di una pipeline automatizzata che standardizzi i campi, scarti i
contenuti di bassa qualità e prepari un dataset pulito e pronto per le piattaforme di
distribuzione. La soluzione realizza questo flusso interamente con servizi gestiti Azure,
**senza scrivere codice applicativo**: tutta la logica vive in un Mapping Data Flow.

## 🏗️ Architettura

Ingestione da Blob Storage, trasformazione in un Mapping Data Flow a più step,
scrittura su Blob Storage; il tutto orchestrato da una pipeline ADF.

```mermaid
flowchart LR
    IN[("Blob Storage<br/>container input<br/>moviesDB.csv")] --> SRC

    subgraph DF["Mapping Data Flow · df_movies_transform"]
        direction LR
        SRC["Source<br/>srcMovies"] --> DCR["Derived Column<br/>pulizia Rating<br/>(Rating_num)"]
        DCR --> FLT["Filter<br/>Rating_num > 7"]
        FLT --> DCT["Derived Column<br/>normalizza Titolo<br/>(Film_clean)"]
        DCT --> SEL["Select<br/>Id · Film · Genere · Valutazione"]
        SEL --> SNK["Sink<br/>single partition"]
    end

    SNK --> OUT[("Blob Storage<br/>container output<br/>movies_filtered.csv")]

    PL["Pipeline ADF · pl_movies_transform<br/>(Data Flow activity)"] -.orchestra.-> DF
```

| Componente | Servizio | Ruolo |
|-----------|----------|-------|
| **Storage** | Azure Blob Storage (`input` / `output`) | Container per dati grezzi ed elaborati |
| **Connessione** | Linked Service (`ls_blob_cinedata`) | Accesso ADF → Blob (account key) |
| **Trasformazione** | Mapping Data Flow (`df_movies_transform`) | Pulizia, filtro e rinomina dei dati |
| **Orchestrazione** | Pipeline ADF (`pl_movies_transform`) | Esecuzione del Data Flow e monitoraggio |

## ⚙️ Logica del Data Flow

Tutta la trasformazione è dichiarativa, dentro `df_movies_transform`:

- **Pulizia del Rating** (`dcRatingCleanup`): la colonna `Rating` è testuale e può contenere
  valori non numerici; viene convertita in modo **sicuro** in intero (`Rating_num`) solo se
  effettivamente numerica (validazione via `regexMatch`), altrimenti `null`.
- **Filtro di qualità** (`flRatingGt7`): mantiene solo le righe con `Rating_num > 7`,
  escludendo prima i valori `null` così che il confronto numerico abbia sempre senso.
- **Normalizzazione del titolo** (`dcTitleCleanup`): porta i titoli in formato catalogo
  spostando l'articolo dalla coda all'inizio (`Kid, The` → `The Kid`, `Atalante, L'` →
  `L'Atalante`), preservando eventuali titoli alternativi tra parentesi — **senza tradurre**.
- **Selezione e rinomina** (`slColumnsFinal`): identifica la colonna dei generi anche con
  header anomalo nel CSV e produce lo schema finale **in italiano**: `Id`, `Film`, `Genere`,
  `Valutazione`.
- **Sink** (`snkMoviesFiltered`): scrive un **singolo file** CSV (`single partition`) con
  intestazione in `output/movies_filtered.csv`.

## 💾 Dataset

`data/moviesDB.csv` — catalogo grezzo di film (titolo, genere, anno, rating), con le
imperfezioni tipiche dei dati reali (header anomali, titoli con virgole/virgolette, rating
non sempre numerico). Fonte:
[moviesDB.csv](https://proai-datasets.s3.eu-west-3.amazonaws.com/moviesDB.csv).

## 🛠️ Stack

`Azure Data Factory` · `Mapping Data Flow` · `Azure Blob Storage` · `Linked Services / Datasets`

## 📄 Il report

Il deliverable del progetto è il **report tecnico** in [`Report_Progetto10.pdf`](./Report_Progetto10.pdf):
documenta la creazione delle risorse Azure (Resource Group, Storage Account, Data Factory),
la configurazione del Data Flow e della pipeline, gli snippet JSON di pipeline e data flow,
e gli screenshot delle esecuzioni in stato *Succeeded*.

Il report è scritto in [Typst](https://typst.app/) (sorgenti in [`src/`](./src)) e si rigenera con:

```powershell
.\build.ps1
```
