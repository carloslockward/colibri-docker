# colibri-docker

Docker image for [colibri](https://github.com/JustVugg/colibri) with a CUDA-enabled engine built at image build time. The image contains no models. You download the model you want at runtime into a mounted volume.

- colibri version: `v2.4.0` (set by `COLIBRI_VERSION` in the Dockerfile)
- Engine families: `qwen38` (runs Qwen4-35B-A3B and Qwen3.8-Flash-Next). Change with `--build-arg ENGINES="qwen38 qwen36"`.
- CUDA arch: `portable` (SASS for sm_80 to sm_120, including the RTX 3060).
- Image: `ghcr.io/carloslockward/colibri-docker`

## Build and publish

Images are built by GitHub Actions on pushed tags `vX.Y.Z` and tagged `vX.Y.Z` and `latest`.

## Run on Unraid

Requires the NVIDIA Driver plugin. Map:

- `/models` to a host folder, e.g. `/mnt/user/appdata/colibri/models`
- Port `8000`
- Extra parameter: `--gpus all`

## Download a model

Open a shell in the container and run the interactive setup. It shows which models fit your hardware, downloads the one you pick into `/models`, and starts the server:

```
docker exec -it colibri python3 /app/coli setup --dir /models
```

To pick a model directly, use `--model qwen4-35b`. To list the options: `python3 /app/coli setup --list`.

## Status

Not yet built or tested. The first build will confirm the CUDA build, the runtime setup flags, and whether `coli setup` reuses the prebuilt engine instead of rebuilding it.
