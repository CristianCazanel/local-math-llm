# local-math-llm

Tutor di matematica locale con [Ollama](https://ollama.com) + interfaccia web [Open WebUI](https://github.com/open-webui/open-webui). Pensato per un PC Windows con 16 GB di RAM e solo CPU, ma funziona anche su Mac/Linux.

Contenuto del repo:

| File | A cosa serve |
|---|---|
| `Modelfile` | Tutor basato su Qwen3 4B (PC con 16 GB, CPU) |
| `Modelfile.14b` | Stesso tutor su Qwen3 14B (24 GB di RAM o più) |
| `setup.ps1` | Installa Ollama, scarica il modello, crea `math-tutor` (Windows) |
| `docker-compose.yml` | Avvia l'interfaccia grafica Open WebUI su `http://localhost:3000` |

---

# ⚠️ SU WINDOWS USA POWERSHELL, NON CMD ⚠️

**TUTTI I COMANDI PER WINDOWS DI QUESTO README VANNO ESEGUITI IN POWERSHELL** (cerca "PowerShell" nel menu Start). Il Prompt dei comandi (`cmd`) NON funziona: `setup.ps1` è uno script PowerShell e non parte da `cmd`.

---

## Requisiti

- Windows 10 (22H2) o 11 (oppure macOS/Linux)
- 16 GB di RAM (il modello 4B ne usa circa 3-4 GB)
- Circa 3 GB liberi su disco (12 GB se usi anche il 14B)
- Connessione internet per il primo download
- Per l'interfaccia grafica: Docker Desktop

## Opzione A: Windows nativo (consigliata)

Più semplice e con meno overhead di RAM. WSL non dà accesso alla GPU Intel, quindi non porta vantaggi.

1. Apri **POWERSHELL** e verifica gli strumenti:
   ```powershell
   winget --version
   git --version
   ```
   Se manca `git`: `winget install -e --id Git.Git`, poi riapri PowerShell.

2. Clona il repo:
   ```powershell
   git clone https://github.com/CristianCazanel/local-math-llm
   cd local-math-llm
   ```
   Senza git: scarica lo zip da GitHub (Code > Download ZIP), estrailo e apri PowerShell nella cartella.

3. Esegui lo script di setup. Installa Ollama se manca, scarica `qwen3:4b` e crea `math-tutor`:
   ```powershell
   Set-ExecutionPolicy -Scope Process Bypass
   .\setup.ps1
   ```
   `Set-ExecutionPolicy -Scope Process` vale solo per quella finestra e non cambia le impostazioni di sistema.

4. Se lo script dice che `ollama` non è riconosciuto, **chiudi e riapri POWERSHELL** (il PATH si aggiorna solo nelle nuove finestre) e rilancia `.\setup.ps1`.

5. Avvia il tutor:
   ```powershell
   ollama run math-tutor
   ```
   Per uscire: `/bye`.

### Installazione manuale di Ollama (se winget non c'è)

Scarica l'installer da https://ollama.com/download, installalo, riapri POWERSHELL e poi:
```powershell
ollama pull qwen3:4b
ollama create math-tutor -f Modelfile
```

## Aggiornare un'installazione esistente

Hai già clonato il repo e fatto girare il modello? Dalla cartella del repo, in **POWERSHELL**:

```powershell
git pull
ollama create math-tutor -f Modelfile
ollama run math-tutor
```

- `git pull` scarica le novità (prompt migliorato, nuovi file).
- `ollama create` è **OBBLIGATORIO**: Ollama non rilegge il `Modelfile` da solo, quindi senza questo comando continui a usare il vecchio `math-tutor`.
- Non serve rifare `setup.ps1` né riscaricare `qwen3:4b`.

Se vuoi anche l'interfaccia web, vedi la sezione "Interfaccia grafica" più sotto (Docker Desktop + `docker compose up -d`, poi `http://localhost:3000`). Su un PC da 16 GB NON usare `math-tutor-14b`.

## Opzione B: WSL2 (Ubuntu)

Utile se lavori già in WSL. Funziona solo su CPU. Il primo passo (installare WSL) si fa da **POWERSHELL**, il resto dal terminale Ubuntu.

1. In **POWERSHELL**, se WSL non è installato:
   ```powershell
   wsl --install -d Ubuntu
   ```
   Riavvia il PC se richiesto e crea utente e password di Ubuntu.

2. Verifica di usare WSL2 (sempre da **POWERSHELL**):
   ```powershell
   wsl -l -v
   ```
   La colonna `VERSION` deve essere `2`. Altrimenti: `wsl --set-version Ubuntu 2`.

3. Facoltativo: WSL2 per default può usare il 50% della RAM (8 GB), sufficiente per il 4B. Per cambiare il limite crea `%UserProfile%\.wslconfig`:
   ```ini
   [wsl2]
   memory=10GB
   ```
   poi `wsl --shutdown` da **POWERSHELL**.

4. Nel terminale Ubuntu installa gli strumenti e Ollama:
   ```bash
   sudo apt update && sudo apt install -y git curl zstd
   curl -fsSL https://ollama.com/install.sh | sh
   ```
   `zstd` serve all'installer di Ollama.

5. Clona il repo **nel filesystem Linux** (`~`), non in `/mnt/c`, che è molto più lento:
   ```bash
   cd ~
   git clone https://github.com/CristianCazanel/local-math-llm
   cd local-math-llm
   ```

6. Verifica che il servizio Ollama sia attivo. Su Ubuntu con systemd parte da solo; se non risponde, avvialo in background:
   ```bash
   ollama list || (ollama serve > /dev/null 2>&1 &)
   sleep 3
   ```

7. Scarica il modello e crea il tutor:
   ```bash
   ollama pull qwen3:4b
   ollama create math-tutor -f Modelfile
   ollama run math-tutor
   ```

## Opzione C: macOS

```bash
brew install ollama
brew services start ollama
ollama pull qwen3:4b
ollama create math-tutor -f Modelfile
```

Con 24 GB di RAM o più usa il 14B: `ollama pull qwen3:14b && ollama create math-tutor-14b -f Modelfile.14b`.

---

## Interfaccia grafica (Open WebUI)

Il terminale mostra le formule come LaTeX grezzo. Open WebUI le renderizza e salva la cronologia delle chat.

1. Installa **Docker Desktop** (su Windows: `winget install -e --id Docker.DockerDesktop` da **POWERSHELL**, poi riavvia e avvia Docker Desktop).
2. Dalla cartella del repo, in **POWERSHELL**:
   ```powershell
   docker compose up -d
   ```
3. Apri **http://localhost:3000**. Al primo accesso crea l'account admin: resta solo in locale.
4. In alto a sinistra scegli `math-tutor` (o `math-tutor-14b`) e scrivi.

Note:
- La porta è legata a `127.0.0.1`: l'interfaccia si apre **solo dal tuo computer**, non dalla rete.
- I dati (chat, account, documenti) stanno nel volume Docker `open-webui` e sopravvivono ai riavvii.
- Per fermarla: `docker compose down`. Per aggiornarla: `docker compose pull && docker compose up -d`.
- Il dominio è sempre `localhost`: non esiste un indirizzo pubblico. Per aprirla da fuori casa servirebbe un tunnel (Tailscale o Cloudflare Tunnel).

### Se il modello risponde cose strane sui "tool" o "artefatti"

Open WebUI inietta nel prompt la descrizione dei suoi strumenti interni. Un modello piccolo (4B) può confondersi, rifiutarsi di rispondere o tradurre quel testo invece di rispondere alla domanda. Cosa fare, in ordine:

1. Il system prompt dei `Modelfile` gli dice già di ignorare quei tool. Ricrea il modello dopo ogni modifica (`ollama create ...`).
2. In Open WebUI: *Workspace > Models > math-tutor > Builtin Tools*: togli tutte le spunte.
3. *Advanced Params > Function Calling*: imposta `Default` (non `Native`).
4. Se non basta, passa al 14B: i modelli più grandi seguono meglio le istruzioni.

---

## Come "allenare" il tutor

Con Ollama non si riaddestra il modello da zero. Le strade realistiche, dalla più semplice alla più pesante:

### 1. System prompt (il `Modelfile`)

È il metodo già usato qui: la riga `SYSTEM` definisce lingua, struttura delle risposte e regole. È gratis, immediato e sufficiente per la maggior parte dei problemi di comportamento. Dopo ogni modifica:
```bash
ollama create math-tutor -f Modelfile
```
Consigli: regole brevi e concrete, una per riga; scrivi cosa NON fare (es. "non rifiutare domande di matematica").

### 2. Esempi nel Modelfile (few-shot)

Per far imitare al modello un formato preciso, aggiungi coppie domanda/risposta con `MESSAGE`:
```
MESSAGE user Calcola la derivata di x^2.
MESSAGE assistant Idea: regola della potenza. $$\frac{d}{dx}x^2 = 2x$$ Verifica: per $x=1$ la pendenza è 2.
```
Bastano 2-5 esempi buoni. Ogni esempio consuma contesto, quindi non esagerare.

### 3. I TUOI APPUNTI E LIBRI (RAG) — il metodo migliore per studiare

Il modello non impara i documenti, li **consulta** al momento della domanda. In Open WebUI:
1. *Workspace > Knowledge > +* e crea una raccolta (es. "Topologia").
2. Carica PDF, appunti, dispense (meglio testo selezionabile: un PDF scannerizzato richiede OCR).
3. In chat scrivi `#` e scegli la raccolta, oppure associala al modello da *Workspace > Models*.

Le risposte si basano sui tuoi testi, con meno invenzioni sugli enunciati. Funziona su CPU, ma con più documenti la risposta è più lenta.

### 4. Parametri e modello più grande

- `temperature` più bassa (0.2-0.4) = risposte più stabili nei calcoli.
- `num_ctx` più alto = più contesto, ma più RAM.
- Cambiare modello (`qwen3:8b`, `qwen3:14b`, `phi4-mini-reasoning`) dà quasi sempre il miglioramento più grande.

### 5. Fine-tuning vero e proprio (LoRA)

Cambia i pesi del modello con i tuoi dati (file `.jsonl` di esempi domanda/risposta). **Non è fattibile sul PC Windows a 16 GB solo CPU.** Si può fare:
- su Mac con Apple Silicon, con [mlx-lm](https://github.com/ml-explore/mlx-lm) (`mlx_lm.lora --model <modello> --train --data <cartella>`);
- su una GPU NVIDIA (anche in cloud), ad esempio con [Unsloth](https://github.com/unslothai/unsloth).

Poi l'adapter va caricato in Ollama con `ADAPTER` nel `Modelfile`, a patto che l'architettura sia supportata (da verificare nella documentazione di Ollama). Serve solo se i metodi 1-4 non bastano: richiede centinaia di esempi di qualità e spesso non batte un buon RAG.

---

## Varianti di modello

Modifica la riga `FROM` del `Modelfile`, poi ricrea il modello con `ollama create math-tutor -f Modelfile`:

| Modello | Quando |
|---|---|
| `qwen3:4b` (default) | Buon compromesso su CPU |
| `qwen3:8b` | Più capace, circa 2x più lento |
| `qwen3:14b` | 24 GB di RAM o più, molto più affidabile |
| `phi4-mini-reasoning` | Piccolo e forte in matematica |

Con il thinking attivo le risposte sono più accurate ma lente. Per disattivarlo, dentro la chat: `/set nothink`.

## Prestazioni attese

- CPU, 4B: circa 6-10 token/s. 8B: circa 3-6 token/s.
- Il thinking può richiedere qualche minuto per problema.
- Chiudi browser e app pesanti mentre il modello gira.

## Problemi comuni

| Sintomo | Soluzione |
|---|---|
| `ollama` non riconosciuto | Chiudi e riapri **POWERSHELL** |
| Script bloccato | `Set-ExecutionPolicy -Scope Process Bypass` in **POWERSHELL** |
| `setup.ps1` non parte | Stai usando `cmd`: apri **POWERSHELL** |
| `winget` non trovato | Installa Ollama a mano (vedi sopra) |
| `pull model manifest: file does not exist` | Il tag è cambiato: controlla il nome su https://ollama.com/library |
| `could not connect to ollama server` (WSL) | Avvia `ollama serve &` |
| Open WebUI non vede i modelli | Controlla che Ollama sia attivo (`ollama list`) e riavvia con `docker compose restart` |
| Risposte sui "tool"/"artefatti" | Vedi la sezione sull'interfaccia grafica sopra |
| Risposte molto lente o PC bloccato | Usa un modello più piccolo o chiudi altre app |

## Note

- I modelli piccoli sbagliano i calcoli lunghi e possono sbagliare gli enunciati dei teoremi: verifica i risultati con SymPy o Wolfram Alpha e i teoremi sul libro.
