# Tuning a model

How to find good speculative decoding settings for a new model on this setup.
The numbers come from benchmarks of Muse Glimmer on the RX 9070 XT on 27 and 28
December 2026 (llama.cpp b13719).

## The idea

A small drafter guesses the next tokens and the model checks them all in one
step. Two things decide the speed:

- **Accepted drafts per step.** Depends on the model, drafter, prompt and seed.
  It came out the same on every repeat, even while the PC was slow.
- **Time per step.** Depends on the hardware, the draft length and what else is
  using the card. It hardly depends on the prompt.

The `timings` in each llama-server answer give both:

```
steps             = predicted_n - draft_n_accepted
accepted per step = draft_n_accepted / steps
ms per step       = predicted_ms / steps
tok/s             = 1000 * (1 + accepted per step) / ms per step
```

Glimmer's time per step, worked out from the reported medians:

| `spec-draft-n-max` | 0 | 1 | 2 | 3 | 15 |
|---|---|---|---|---|---|
| ms per step | 22 | 34 | 38 | 47 | 65 |

So drafting 15 is worth it once about 2 drafts per step are accepted
(65 / 22 = 2.9 tokens per step, one of which the model makes itself).

## Steps

1. **Leave VRAM free.** Windows moves what doesn't fit to RAM without an error.
   Close other programs, note the free VRAM with the model loaded, and keep
   `mmproj-offload = false` if it is tight.
2. **Measure without a drafter** (`spec-type = none`). A drafter can be slower
   than none: Glimmer with `n-max = 4` and greedy drafts was, on new code.
3. **Pick the drafter.** Look for a DFlash one first. It drafts a whole block at
   once, so long drafts are cheap. MTP drafts one token at a time.
4. **Set `spec-draft-sampling = probabilistic` and `spec-draft-p-min = 0`.** At
   temperature 1 this beat greedy at every draft length. Test it again for a
   model that runs at a low temperature, where the two are closer.
5. **Try draft lengths.** For DFlash, start at its block size minus 1, which is
   the maximum; the server log shows `block_size`. For MTP, try 1 to 4.
   Measure each one: the acceptance at one length doesn't predict another.
6. **Compare with the time per step from the start.** Repeat the first
   configuration at the end. If its time per step changed, the PC did, and the
   speeds in between can't be compared. The accepted drafts still can.

## Benchmarking pitfalls

- **Use real work.** Pi asks for `high` thinking and often gets short answers
  between tool calls. Test those as well as long answers, on both new code and
  edits: the best setting differs. In the first 768 tokens of new code, drafting
  2 beat 15 (56 against 50 tok/s); on whole answers 15 won easily (92 against 68).
- **Always run the old settings too**, with the same prompts and answer length.
- **Restart the server before every request when testing `ngram-mod`.** It
  remembers text from earlier requests, also with `cache_prompt = false`, so
  repeating a prompt makes it look faster than it is.
- **Change one thing at a time**, use fixed seeds and set `cache_prompt = false`.

## Results so far

Glimmer, tok/s, median of five kinds of prompt, first 768 tokens:

| Settings | tok/s |
|---|---|
| No drafter | 44.7 |
| `n-max = 4`, greedy (the old settings) | 52.6 |
| `n-max = 2`, probabilistic | 62.3 |
| `n-max = 15`, probabilistic (in use) | 67.2 |

No use for Glimmer: `n-max` above 15 (the drafter's limit), `p-min = 0.35`,
an f16 KV cache for the drafter, and another `ubatch-size`.

Once, the same settings ran at half speed: 139 ms per step instead of 65. The
cause wasn't found; full VRAM is a guess.

## Still to test

- **Qwen4 with `spec-draft-sampling = probabilistic`.** It also runs at
  temperature 1, and its MTP drafter supports it.
- **Qwen4 with a DFlash-2 drafter** instead of MTP. Unsloth has
  [one of 0.22 GiB](https://huggingface.co/unsloth/Qwen4-35B-A3B-GGUF/tree/main/MTP).
  Its experts run from RAM, so measure the time per step again: the table above
  doesn't apply.
- **`ngram-mod` for Glimmer.** It gave +23% on an edit and -12% on new code, but
  the server wasn't restarted between requests, so the gain may be too high.
- **The old Glimmer settings on whole answers.** They were only measured while
  the PC was slow, so the gain there isn't known.
