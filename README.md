# colibri-docker

Docker image for [colibri](https://github.com/JustVugg/colibri) with a CUDA-enabled engine built at image build time. The image contains no models. Models are downloaded from the web UI's Models page into a mounted volume.

- colibri version: `v2.4.0` (set by `COLIBRI_VERSION` in the Dockerfile)
- Engine families: `qwen38` (runs Qwen4-35B-A3B and Qwen3.8-Flash-Next). Change with `--build-arg ENGINES="qwen38 qwen36"`. Only families built into the image can be switched to.
- CUDA arch: `sm_86` (RTX 30-series, e.g. RTX 3060). For other cards use `--build-arg CUDA_ARCH=sm_89` (RTX 40), or `portable` for sm_80 to sm_120 (about 6x slower to build).
- Image: `ghcr.io/carloslockward/colibri-docker`

## Build and publish

Images are built by GitHub Actions on pushed tags `vX.Y.Z` and tagged `vX.Y.Z` and `latest`.

## Run on Unraid

Requires the NVIDIA Driver plugin. Configure:

- Extra parameters: `--gpus all`
- Ports: `8790` (chat web UI and Models page), `8000` (OpenAI/Anthropic-compatible API, `/v1`)
- Path `/models` to a host folder, e.g. `/mnt/user/appdata/colibri/models` (written as 99:100)
- `COLI_ALLOWED_HOSTS` (optional): comma-separated host names or IPs clients use to reach the API, e.g. your Unraid IP. Defaults to `*` (any host), which is fine on a home network.
- `COLI_API_KEY` (recommended): API key required by clients of port 8000. Unset means the API is unauthenticated.

The container starts the web UI with no model loaded. Open `http://<unraid-ip>:8790`, go to the Models page, download a model, and click it to start serving. The API on port 8000 becomes available once a model is running.

Exposure: the Models page can download and switch models for anyone who can reach port 8790. Only expose it on networks you trust.

## Status

Not yet built or tested. The first build will confirm the CUDA build, the Models-page download and switch flow, and whether the GPU is visible to the UI.
