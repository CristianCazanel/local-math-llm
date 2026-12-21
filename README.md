# local-math-llm

Tutor di matematica locale con [Ollama](https://ollama.com), pensato per un PC Windows con 16 GB di RAM e solo CPU (GPU Intel integrata, non sfruttata).

Il repo crea il modello `math-tutor`: Qwen3 4B con un system prompt da tutor (italiano, passaggi uno alla volta, formule in LaTeX).

## Requisiti

- Windows 10 (22H2) o 11
- 16 GB di RAM (il modello ne usa circa 3-4 GB)
- Circa 3 GB liberi su disco
- Connessione internet per il primo download

## Opzione A: Windows nativo (consigliata)

Più semplice e con meno overhead di RAM. WSL non dà accesso alla GPU Intel, quindi non porta vantaggi.

1. Apri **PowerShell** e verifica gli strumenti:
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

4. Se lo script dice che `ollama` non è riconosciuto, **chiudi e riapri PowerShell** (il PATH si aggiorna solo nelle nuove finestre) e rilancia `.\setup.ps1`.

5. Avvia il tutor:
   ```powershell
   ollama run math-tutor
   ```
   Per uscire: `/bye`.

### Installazione manuale di Ollama (se winget non c'è)

Scarica l'installer da https://ollama.com/download, installalo, riapri PowerShell e poi:
```powershell
ollama pull qwen3:4b
ollama create math-tutor -f Modelfile
```

## Opzione B: WSL2 (Ubuntu)

Utile se lavori già in WSL. Funziona solo su CPU.

1. In PowerShell (una volta sola), se WSL non è installato:
   ```powershell
   wsl --install -d Ubuntu
   ```
   Riavvia il PC se richiesto e crea utente e password di Ubuntu.

2. Verifica di usare WSL2:
   ```powershell
   wsl -l -v
   ```
   La colonna `VERSION` deve essere `2`. Altrimenti: `wsl --set-version Ubuntu 2`.

3. Facoltativo: WSL2 per default può usare il 50% della RAM (8 GB), sufficiente per il 4B. Per cambiare il limite crea `%UserProfile%\.wslconfig`:
   ```ini
   [wsl2]
   memory=10GB
   ```
   poi `wsl --shutdown` da PowerShell.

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

## Uso

- Per uscire dalla chat: `/bye`
- Per vedere i modelli installati: `ollama list`
- Per rimuovere il tutor: `ollama rm math-tutor`

Esempio di domanda: `Calcola la derivata di x^2 * sin(x) e spiega i passaggi.`

## Varianti

Modifica la riga `FROM` del `Modelfile`, poi ricrea il modello con `ollama create math-tutor -f Modelfile`:

| Modello | Quando |
|---|---|
| `qwen3:4b` (default) | Buon compromesso su CPU |
| `qwen3:8b` | Più capace, circa 2x più lento |
| `phi4-mini-reasoning` | Piccolo e forte in matematica |

Con il thinking attivo le risposte sono più accurate ma lente. Per disattivarlo, dentro la chat: `/set nothink`.

## Prestazioni attese

- CPU, 4B: circa 6-10 token/s. 8B: circa 3-6 token/s.
- Il thinking può richiedere qualche minuto per problema.
- Chiudi browser e app pesanti mentre il modello gira.

## Problemi comuni

| Sintomo | Soluzione |
|---|---|
| `ollama` non riconosciuto | Chiudi e riapri il terminale |
| Script bloccato da PowerShell | `Set-ExecutionPolicy -Scope Process Bypass` |
| `winget` non trovato | Installa Ollama a mano (vedi sopra) |
| `pull model manifest: file does not exist` | Il tag è cambiato: controlla il nome su https://ollama.com/library |
| `could not connect to ollama server` (WSL) | Avvia `ollama serve &` |
| Risposte molto lente o PC bloccato | Usa un modello più piccolo o chiudi altre app |

## Note

- Per le formule renderizzate usa [Open WebUI](https://github.com/open-webui/open-webui) o [LM Studio](https://lmstudio.ai) al posto del terminale.
- I modelli piccoli sbagliano i calcoli lunghi: verifica i risultati con SymPy o Wolfram Alpha.
