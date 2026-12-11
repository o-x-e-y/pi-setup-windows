# Serves Qwen4 35B-A3B for pi on http://127.0.0.1:9318. The first run
# downloads the model (about 31 GB) into the Hugging Face cache.
$ErrorActionPreference = "Stop"

$llamaArgs = @(
  "serve"
  "-hf", "unsloth/Qwen4-35B-A3B-GGUF:UD-Q3_K_XL"
  "--alias", "qwen4"
  "--host", "127.0.0.1"
  "--port", "9318"
  "--sleep-idle-seconds", "600"
  "--n-gpu-layers", "all"
  "--flash-attn", "on"
  # The experts don't fit in 16 GB of VRAM: they stay in RAM, and the GPU
  # keeps a cache of the ones used most.
  "--cpu-moe"
  "--moe-cache-mib", "4096"
  # The n-gram embedding (the second shard) is read from disk as needed.
  "--load-mode", "mmap"
  "--lazy-mode", "on"
  "-ot", "per_layer_token_embd=CPU"
  "--spec-type", "draft-mtp"
  "--spec-draft-n-max", "2"
  # A subagent gets its own slot in one shared KV pool. When it runs, the
  # waiting session's slot is saved to the RAM prompt cache and restored
  # afterwards.
  "--ctx-size", "131072"
  "--parallel", "2"
  "--kv-unified"
  "--cache-ram", "4096"
  "--temp", "1.0"
  "--top-p", "0.95"
  "--top-k", "20"
  "--min-p", "0"
)

& llama @llamaArgs
exit $LASTEXITCODE
