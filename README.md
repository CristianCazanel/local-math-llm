# local-math-llm

Tutor di matematica locale con [Ollama](https://ollama.com), pensato per un PC Windows con 16 GB di RAM e solo CPU.

## Uso

```powershell
.\setup.ps1
ollama run math-tutor
```

Crea il modello `math-tutor`: Qwen3 4B con un system prompt da tutor (italiano, passaggi, LaTeX).

## Varianti

- Più capace, ma più lento: cambia `FROM` in `qwen3:8b` nel `Modelfile`.
- Più veloce sulla matematica: `FROM phi4-mini-reasoning`.
- Senza thinking (più rapido): in sessione `/set nothink`.

## Note

- Su CPU, un modello 8B fa circa 3-6 token/s.
- Per le formule renderizzate usa Open WebUI o LM Studio.
- Controlla i risultati numerici con SymPy o Wolfram.
