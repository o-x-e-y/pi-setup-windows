# Serves the models in models.ini for pi on http://127.0.0.1:9318, one at a
# time: picking the other one in pi swaps them.
$ErrorActionPreference = "Stop"

# Without this, a model would download while pi waits for its first answer.
llama download -hf ISTA-DASLab/Muse-Glimmer-1.5-30B-GSQ-RCO-GGUF:IQ3_XXS --dflash
llama download -hf unsloth/Qwen4-35B-A3B-GGUF:UD-Q3_K_XL

llama serve --host 127.0.0.1 --port 9318 --api-key-file (Join-Path $PSScriptRoot "api-key") --models-preset (Join-Path $PSScriptRoot "models.ini") --models-max 1
exit $LASTEXITCODE
