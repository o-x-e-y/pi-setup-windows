# pi-setup-windows

**Model:** [unsloth/Qwen4-35B-A3B-GGUF, `UD-Q3_K_XL`](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/tree/main/UD-Q3_K_XL),
the quant [Unsloth's Qwen4 guide](https://unsloth.ai/docs/models/qwen4) recommends
for 16 GB GPUs such as the RX 9070 XT.

A local AI assistant for Windows 11: [pi](https://pi.dev) in a chat window,
running Qwen4 35B-A3B on your own PC through llama.cpp.

## Install

You need about 35 GB free on an SSD.

1. Click **Code → Download ZIP** on this page and extract it.
2. Double-click `install.cmd`. If Windows warns about it, choose **Run**.
   Answer **Y** to the questions it asks.
3. A model server window opens and downloads the model (about 31 GB) the first
   time. Wait until it says it's listening.
4. Open **Pi** from the Start menu, pick a folder and ask away.

## Good to know

- **Update Pi** in the Start menu installs the latest version of this setup.
- The model server starts when you log in and unloads the model after 10 idle
  minutes, so the first reply after a break is slower.
- The text starts small: set the font size in Pi's **Settings** (15 works well).
- Pi checks the model's actions before they run: reading passwords and keys and
  similar risky things are blocked, and unclear actions are reviewed by the model
  first. It's a guardrail, not a guarantee, so keep an eye on what it does.
- Deleted files go to the Recycle Bin.
- If Windows asks for admin rights while Pi works, that's Pi asking. Click Yes
  only if it matches what you asked for. Don't run Pi as administrator.
- If Pi doesn't open, its log is in `%LOCALAPPDATA%\pi-web.log`. If the model
  runs badly, the settings are in `start-llama.ps1`.
