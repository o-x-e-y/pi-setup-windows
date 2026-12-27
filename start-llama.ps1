# Serves Muse Glimmer 1.5 30B for pi on http://127.0.0.1:9318. The first run
# downloads the model (about 17 GB) into the Hugging Face cache.
$ErrorActionPreference = "Stop"

$llamaArgs = @(
  "serve"
  "-hf", "ISTA-DASLab/Muse-Glimmer-1.5-30B-GSQ-RCO-GGUF:IQ3_XXS"
  "--alias", "muse-glimmer"
  "--host", "127.0.0.1"
  "--port", "9318"
  "--sleep-idle-seconds", "600"
  "--n-gpu-layers", "all"
  "--flash-attn", "on"
  # The model, its context and the drafter take 13.9 of the 16 GB of VRAM, so
  # the image encoder stays in RAM.
  "--no-mmproj-offload"
  "--spec-type", "draft-dflash2"
  "--spec-draft-ngl", "all"
  "--spec-draft-n-max", "4"
  "--spec-draft-sampling", "probabilistic"
  # A subagent gets its own slot in one shared KV pool. When it runs, the
  # waiting session's slot is saved to the RAM prompt cache and restored
  # afterwards.
  "--ctx-size", "131072"
  "--parallel", "2"
  "--kv-unified"
  "--cache-ram", "4096"
  "--temp", "1.0"
  "--top-p", "0.95"
  "--top-k", "64"
  # For requests that name no effort: the model's own default is xhigh.
  "--reasoning-effort", "low"
)

& llama @llamaArgs
exit $LASTEXITCODE
