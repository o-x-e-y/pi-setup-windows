# Serves Muse Glimmer 1.5 30B for pi on http://127.0.0.1:9318. The first run
# downloads the model (about 16 GB) into the Hugging Face cache.
$ErrorActionPreference = "Stop"

$llamaArgs = @(
  "serve"
  "-hf", "unsloth/Muse-Glimmer-1.5-30B-GGUF:UD-Q3_K_XL"
  "--alias", "muse-glimmer"
  "--host", "127.0.0.1"
  "--port", "9318"
  "--sleep-idle-seconds", "600"
  "--n-gpu-layers", "all"
  "--flash-attn", "on"
  # The model and its context take 14.5 of the 16 GB of VRAM, so the image
  # encoder stays in RAM.
  "--no-mmproj-offload"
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
