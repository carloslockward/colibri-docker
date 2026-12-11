# colibri-docker

Docker image for [colibri](https://github.com/JustVugg/colibri) with a CUDA-enabled engine built at image build time. The image contains no models. You download the model you want at runtime into a mounted volume.

- colibri version: `v2.4.0` (set by `COLIBRI_VERSION` in the Dockerfile)
- Engine families: `qwen38` (runs Qwen4-35B-A3B and Qwen3.8-Flash-Next). Change with `--build-arg ENGINES="qwen38 qwen36"`.
- CUDA arch: `sm_86` (RTX 30-series, e.g. RTX 3060). For other cards use `--build-arg CUDA_ARCH=sm_89` (RTX 40), or `portable` for sm_80 to sm_120 (about 6x slower to build).
- Image: `ghcr.io/carloslockward/colibri-docker`

## Build and publish

Images are built by GitHub Actions on pushed tags `vX.Y.Z` and tagged `vX.Y.Z` and `latest`.

## Run on Unraid

Requires the NVIDIA Driver plugin. Configure:

- Extra parameters: `--gpus all`
- Port `8790`: chat web UI. Port `8000`: OpenAI/Anthropic-compatible API (`/v1`).
- Path `/models` to a host folder, e.g. `/mnt/user/appdata/colibri/models` (written as 99:100)
- `COLI_MODEL`: path of the downloaded model directory to serve, e.g. `/models/qwen4-35b`. Leave empty until a model is downloaded; the container then idles so you can open a console.
- `COLI_ALLOWED_HOSTS`: comma-separated host names/IPs used to reach the UI (e.g. the Unraid IP), required by colibri's DNS-rebinding guard.

## Download a model

Open a console in the container and run the interactive setup. It shows which models fit your hardware and downloads the one you pick into `/models`:

```
python3 /app/coli setup --dir /models
```

If setup starts a server at the end, stop it (Ctrl-C): it binds to 127.0.0.1 inside the container. Set `COLI_MODEL` to the downloaded directory and restart the container.

To pick a model directly, use `--model qwen4-35b`. To list the options: `python3 /app/coli setup --list`.

## Status

Not yet built or tested. The first build will confirm the CUDA build, the runtime setup flags, and whether `coli setup` reuses the prebuilt engine instead of rebuilding it.
