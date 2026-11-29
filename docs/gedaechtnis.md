# Making the agent's memory faster: the reranker on the Intel graphics

*Measured on 29 Nov 2026 on the iDX6011 Pro. Deutsch: [gedaechtnis.de.md](gedaechtnis.de.md).*

My agent (Hermes Agent) uses Hindsight as its memory. For every query Hindsight picks candidates and has a reranker (`bge-reranker-v2-m3`) order them by meaning. That step took about 40 seconds here. It now takes 2.6 seconds, without changing the program and without loading the big graphics card.

## Result

| Step | Change | Time per query |
|---|---|---|
| Start | reranker inside Hindsight, defaults | 39 to 44 s |
| 1 | 6 threads, candidates sorted by length, batch size 4 | 12.7 s |
| 2 | reranker as a llama.cpp service on the built-in Intel graphics, Q8 file | 2.6 s |

Eight fixed queries, 50 candidates per query, about 1,300 entries in the memory, measured in the running service while the large language model was loaded on the RX 7900 XTX.

## Why it was slow

**Padding.** Hindsight sends the candidates through the model in batches of 32 and pads every batch to the length of its longest entry. One long entry makes 31 short ones just as expensive. Two switches fix that: `HINDSIGHT_API_RERANKER_LOCAL_BUCKET_BATCHING=true` sorts by length, `HINDSIGHT_API_RERANKER_LOCAL_BATCH_SIZE=4` makes the batches smaller. The scores stay the same.

**Too many threads on mixed cores.** The Core Ultra 7 255H has 6 fast, 8 medium and 2 slow cores. Hindsight takes all 16, and the fast ones then wait for the slow ones. With `OMP_NUM_THREADS=6` it was clearly faster. On a server with eight equally fast cores the opposite held: fewer threads were slower there.

## The Intel graphics

Besides the card in the dock, the iDX has built-in Intel graphics that still have room besides video and photos. llama.cpp can run the reranker on them (Vulkan), and Hindsight can talk to such a service through its Cohere-compatible interface.

| Reranker | Time | available memory |
|---|---|---|
| inside Hindsight (step 1) | 12.7 s | 4,178 MiB |
| llama.cpp on the CPU, FP16 | 8.3 s | not measured |
| llama.cpp on the Intel graphics, FP16 (1.16 GB) | 4.8 s | 2,995 MiB (before 3,986) |
| llama.cpp on the Intel graphics, Q8 (636 MB) | 2.6 s | 4,086 MiB |

The small file is faster than the large one and agrees with the previous model: the first hit is the same in 8 of 8 queries, and of the first five hits 4.9 agree on average.

## What is not true, although it seems obvious

- **No memory is freed.** Hindsight needs about 0.8 GiB less, the new service about 1 GiB (rounded docker stats values), and the Intel graphics take their memory from main memory. In sum it stays the same.
- **The order is not bit-identical.** llama.cpp scores slightly differently from the implementation inside Hindsight: of the first ten hits 9.1 agree on average (rank correlation 0.967). The top agrees, further down it deviates slightly.
- **There is no fallback.** If the service is down, the memory query fails.

## Two traps

- **Do not use the `tei` provider.** It asks for `/info` at startup. llama.cpp does not have that, and Hindsight then does not start at all. The `cohere` provider with `/v1/rerank` as its address works.
- **Bind the graphics by their PCI path**, not by `renderD128`. Otherwise the service can end up on the other card after a reboot and take memory away from the language model.

## Rebuilding it, and checking after updates

The Compose excerpt is in [`konfig/hindsight-rerank/`](../konfig/hindsight-rerank/). The script `pruefe-rerank.sh` there checks three things after every update of Hindsight or llama.cpp: whether the service computes on the Intel graphics, whether eight fixed queries stay under six seconds on average, and whether the first hit is still the same as in the stored reference in at least six of eight queries. The queries in `abfragen.py` are examples; replace them with ones that fit your own memory.
