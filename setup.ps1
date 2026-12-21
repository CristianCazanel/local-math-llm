# Installa Ollama (se manca), scarica il modello base e crea il tutor di matematica.
if (-not (Get-Command ollama -ErrorAction SilentlyContinue)) {
    winget install -e --id Ollama.Ollama
}
ollama pull qwen3:4b
ollama create math-tutor -f Modelfile
Write-Host "Pronto: ollama run math-tutor"
