# Choosing a model

Candidates for the bot that takes ELIZA's place.
They come from reading in December 2026, and none of them has been tried here yet.

## What it has to fit

- **Fully open:** the weights, the training data and the code are all published.
- **Tuned for chat,** not only a base model.
- **Small enough for CI.**
  [GitHub's free machines for public repos](https://docs.github.com/en/actions/reference/runners/github-hosted-runners)
  have 4 CPU cores, 16 GB of memory and no GPU, and every run downloads the model again.

Most tests should use a fake model with scripted replies.
Only a check or two needs a real one, and can ask only that it replied, not what it said.

## Candidates

| Where it runs | Model | Download |
|---|---|---|
| CI, or any computer | [SmolLM2 360M](https://huggingface.co/HuggingFaceTB/SmolLM2-360M-Instruct) | about 370 MB, at 8 bits |
| A computer with an 8 GB GPU | [SmolLM3 3B](https://huggingface.co/HuggingFaceTB/SmolLM3-3B) | about 2 GB, at 4 bits |

The small one will often be wrong, which is fine for a toy.

[Olmicro](https://huggingface.co/allenai/olmicro-2.7b-base) is fully open and comes in five sizes,
but it has no chat version yet.

## What runs it in CI

| Runtime | |
|---|---|
| ONNX Runtime | Try this first: a 28 MB install, but the text-generation loop is ours to write |
| llama-cpp-python | PyPI has no ready-made build, so every run would compile it |
| PyTorch | over 500 MB, plus NVIDIA packages that CI can't use |
| Ollama | about 1.7 GB |

## Safety

- Use formats that hold only data: safetensors, GGUF or ONNX.
  PyTorch's older pickle files can run code when they're loaded.
- Don't turn on `trust_remote_code`, which runs Python from the model's repo.
- Pin the download to an exact commit.
