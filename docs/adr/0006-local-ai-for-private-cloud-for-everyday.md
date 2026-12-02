# 0006 Local AI for private work, cloud for everyday work

Status: Accepted 2026-11-04. Model choices reviewed 2026-11-13 after a bake-off.

## Context

I had a GPU box and a question: do I buy a bigger card and run a local assistant as my daily driver?

What I value in an assistant is context: it knows me and why I'm asking. That comes from software (memory, notes, history), not from a GPU. Cloud models also give better answers on health and finance questions. The only reason to ask those locally is not wanting the question to leave the house. Quick facts are better from a model that can look things up.

I measured the box I already own. A 12 GB card runs 12B-class models at 90 to 120 tokens per second, and speech-to-text runs at about 27 times real time. A 12B model with a 16K context window already uses about 11 of 12 GB, so 32K probably won't fit. That's the real wall.

## Decision

- **Local models do high-volume first passes** where per-token cost and privacy add up: audio transcription, bulk tagging, bulk summarizing, and questions I don't want leaving the house.
- **Cloud assistants do daily work**, anything that needs judgment or context, and anything that goes out under my name.
- **No new GPU.** The free test still applies: run a larger model with CPU offload, and if I keep using it, then the 12 GB wall is real.
- **Keep the model runner running.** It unloads models after 5 idle minutes, so idle cost is near zero. Keep the chat UI as a prompt test bench, not a daily chat.
- **Run a bake-off before changing a model.** The best local summarizer was good for routine work, and weaker than the cloud on tasks that need careful judgment. I kept two models for testing, left production unchanged, and removed the rest. A monthly task checks for better models.

## Consequences

- Private data and bulk jobs stay on hardware I control.
- The GPU box is a helper. Nothing breaks if it's off.
- Two systems mean two sets of habits. The split is simple: local first pass, cloud judgment.
- Local model quality moves fast. The monthly check is how I keep up.

## What would change our mind

- Cloud token cost climbs enough to matter.
- A local model matches cloud quality on judgment tasks in a bake-off.
- The 12 GB limit blocks a real need after the CPU-offload test.
