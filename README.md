# pi-setup-windows

**Model:** [unsloth/Qwen4-35B-A3B-GGUF, `UD-Q3_K_XL`](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/tree/main/UD-Q3_K_XL),
the quant [Unsloth's Qwen4 guide](https://unsloth.ai/docs/models/qwen4) recommends
for 16 GB GPUs such as the RX 9070 XT. `start-llama.ps1` downloads it for you.

A Windows setup for [pi](https://pi.dev), a minimal coding agent, running on a
local Qwen4 35B-A3B model through llama.cpp, with a chat window you open from
the Start menu. It's a port of a NixOS setup, tuned
for an RX 9070 XT (16 GB VRAM) with 32 GB RAM.

## What you get

- **Pi** in the Start menu: [Pi Web](https://github.com/agegr/pi-web), a chat
  window for pi that looks like the chatbot apps. Pick a folder, then ask.
  It runs the same pi, with the same packages and rules as below.
- **Update Pi** in the Start menu, which pulls this repo and runs
  `install.ps1` again.
- **pi** in a terminal too, with a gruvbox theme, a startup header, stash (`ctrl+s`), `!` commands
  that start a turn (`!!` only shows output), and `/exit`.
- **Auto mode** ([pi-automode](https://www.npmjs.com/package/@czottmann/pi-automode)):
  the model's tool calls are checked before they run. Read-only commands are
  allowed outright. Force pushes and `gh` writes are denied, and so is reading
  keys, `.env` files, browser profiles, Gpg4win's keys, Discord's folder, and
  the files where Steam and Epic keep their logins, or writing to the Startup
  folder or a PowerShell profile. Game folders and launcher logs stay open, so pi
  can help fix a game.
  `mshta`, `cscript`, `wscript` and `rundll32` are denied: they run scripts the
  rules can't see into, and they mostly turn up in malware.
  The rest goes past a classifier (the same local model). It's a guardrail, not
  a sandbox. Rules are in
  `agent/extensions/pi-automode/config.json`.
- **A `web` subagent** that searches the web and reads pages. Only that agent has
  the web tools, and it can only read the pages it fetched, so a page can't make
  it read your files and send them somewhere. The main session asks it questions.
- **Qwen4 35B-A3B** (Unsloth's UD-Q3_K_XL) on `http://127.0.0.1:9318`, with
  128k context shared by the main session and one subagent.
- **`trash`**, which moves files to the Recycle Bin. pi uses it instead of `rm`,
  which deletes for good.

## Install

You need Windows 11 and about 35 GB free on an SSD for the model.

1. Clone this repo, open PowerShell in it and run:

   ```powershell
   powershell -ExecutionPolicy Bypass -File install.ps1
   ```

   This installs pi (with Node.js and Git Bash, which pi asks about), llama.cpp
   and Pi Web if they're missing, and copies `agent/` to `~/.pi/agent`. A file
   there that differs is saved as `<name>.bak` first. It adds **Pi** and
   **Update Pi** to the Start menu. Then it starts the model server
   (`start-llama.ps1`) in a new window, and from then on whenever you log in,
   minimized. Add `-NoAutostart` to skip the login part.
2. The server's first start downloads about 31 GB. Wait until it says it's
   listening.
3. Open **Pi** from the Start menu. The first session installs pi's packages
   with npm, which takes a minute.

**Pi** starts the model server too if it isn't running, and Pi Web in the
background, then opens it in an Edge app window. Closing the window leaves
Pi Web running until you log out; its sessions shut down after 10 idle minutes.
If it doesn't start, its output is in `%LOCALAPPDATA%\pi-web.log`.

To use pi in a terminal instead, `cd` to a project and run `pi`. Both share
sessions and settings.

## How the model fits

The settings follow Unsloth's guide. The UD-Q3_K_XL download has two parts: the
model itself (about 19.5 GB) and an n-gram embedding table (about 11.5 GB).
`start-llama.ps1`:

- keeps the MoE experts in RAM (`--cpu-moe`) with a 4 GB cache of the busiest
  experts on the GPU (`--moe-cache-mib`), and everything else on the GPU;
- memory-maps the embedding table and reads it from disk as needed
  (`--load-mode mmap --lazy-mode on`), so it doesn't take RAM;
- uses the model's built-in multi-token prediction to speed up generation
  (`--spec-type draft-mtp`);
- unloads the model from RAM and VRAM after 10 minutes without requests
  (`--sleep-idle-seconds 600`). The next request loads it again, so the first
  reply after a break takes longer, and a long session's context is processed
  again.

Closing the server's window stops it until you log in again, or run
`start-llama.ps1` yourself.

llama.cpp's installer picks the Vulkan backend for AMD unless the HIP SDK is
installed. To try ROCm, install the
[HIP SDK](https://rocm.docs.amd.com/projects/install-on-windows/en/latest/install/install.html),
then reinstall llama.cpp with `irm https://llama.app/install.ps1 | iex`.

## If it doesn't run well

These settings are untested on this hardware, so expect to tune them in
`start-llama.ps1`:

- **Out of VRAM at startup:** lower `--moe-cache-mib`, or `--ctx-size` (then also
  `contextWindow` in `agent/models.json`).
- **Spare VRAM** (check Task Manager while it runs): raise `--moe-cache-mib`.
- **An error about `draft-mtp`:** remove the two `--spec-` lines.
- **Runs well and you want 4 bits:** replace `UD-Q3_K_XL` with `UD-IQ4_XS`
  (about 32 GB), which Unsloth recommends for 24 GB setups. The model then
  leans harder on RAM.

## What changed from the NixOS setup

- No calendar agent, MCP servers or personal skills.
- Web search tries SearXNG on `127.0.0.1:8888` first and falls back to Exa's
  free search when nothing runs there, which is what happens on a fresh install.
  Set `SEARXNG_URL` if you run SearXNG elsewhere.
- llama-server starts from a shortcut in the Startup folder instead of a
  service, and unloads the model when idle.
- Auto mode's rules describe a Windows PC and add soft denies for deleting
  files and for weakening Windows Defender or the firewall.
  NixOS and personal-tool rules are gone.
- The bash tool runs Git Bash.
- Pi Web is the main way in, so pi-open-tui is gone: its footer looked out of
  place there.

## Updating

**Update Pi** in the Start menu pulls this repo and runs `install.ps1` again,
keeping the login autostart the way it was. Nothing updates on its own:

- `agent/settings.json` pins every pi package to a version, and `install.ps1`
  pins Pi Web (`$piWebVersion`). Extensions run inside pi with your full
  permissions, and auto mode doesn't check them, so read a package's source
  before adding or bumping it.
- Pi Web runs its own copy of pi, so bumping it also updates the pi behind the
  Pi window. Check that auto mode still loads after a bump (`/automode`).
- Plugins installed or changed in Pi Web's settings are saved to the same
  `~/.pi/agent/settings.json`, which the next update overwrites. The old
  version stays in `settings.json.bak`.
