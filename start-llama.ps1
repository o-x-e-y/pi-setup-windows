# Serves the models in models.ini for pi on http://127.0.0.1:9318, one at a
# time: picking the other one in pi swaps them.
$ErrorActionPreference = "Stop"
# models.ini looks for Qwen4 in a folder next to it.
Set-Location $PSScriptRoot

# Without this, a model would download while pi waits for its first answer.
llama download -hf ISTA-DASLab/Muse-Glimmer-1.5-30B-GSQ-RCO-GGUF:IQ3_XXS --dflash
# -hf can't fetch this one: its second part has another name on Hugging Face.
$repo = "https://huggingface.co/ISTA-DASLab/Qwen4-35B-A3B-GSQ-RCO-GGUF/resolve/main"
$files = [ordered]@{
  "Qwen4-35B-A3B-GSQ-RCO-IQ3_XXS-00001-of-00002.gguf" = "Qwen4-35B-A3B-GSQ-RCO-IQ3_XXS-00001-of-00002.gguf"
  "Qwen4-35B-A3B-GSQ-RCO-IQ3_XXS-00002-of-00002.gguf" = "ngram/Qwen4-35B-A3B-ngram-Q8_0.gguf"
  "mmproj-Qwen4-35B-A3B-BF16.gguf" = "mmproj-Qwen4-35B-A3B-BF16.gguf"
}
New-Item -ItemType Directory -Force qwen4 | Out-Null
foreach ($name in $files.Keys) {
  if (Test-Path "qwen4/$name") { continue }
  Write-Host "Downloading $name"
  curl.exe -fL -C - -o "qwen4/$name.part" "$repo/$($files[$name])"
  if ($LASTEXITCODE -eq 0) { Move-Item "qwen4/$name.part" "qwen4/$name" }
}

llama serve --host 127.0.0.1 --port 9318 --api-key-file (Join-Path $PSScriptRoot "api-key") --models-preset (Join-Path $PSScriptRoot "models.ini") --models-max 1
exit $LASTEXITCODE
