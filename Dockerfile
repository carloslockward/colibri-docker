# colibri engine image: CUDA-enabled colibri built at build time, no models included.
# Models are downloaded at runtime into the /models volume, e.g.:
#   docker exec -it colibri python3 /app/coli setup --dir /models
# Pinned to a colibri release; bump COLIBRI_VERSION deliberately.

ARG CUDA_VERSION=12.8.1

# --------------------------------------------------------------------------
# Stage 1: build colibri and the engines.
FROM nvidia/cuda:${CUDA_VERSION}-devel-ubuntu24.04 AS build

ARG COLIBRI_VERSION=v2.4.0
# Engine families to build. qwen38 runs Qwen4-35B-A3B and Qwen3.8-Flash-Next.
ARG ENGINES="qwen38"
# "portable" emits SASS for sm_80..sm_120 (covers RTX 3060 / sm_86).
ARG CUDA_ARCH=portable

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && \
    apt-get install -y --no-install-recommends git build-essential ca-certificates && \
    rm -rf /var/lib/apt/lists/*

WORKDIR /src
RUN git clone --depth 1 --branch "${COLIBRI_VERSION}" https://github.com/JustVugg/colibri.git .

WORKDIR /src/c
RUN make colibri CUDA=1 CUDA_ARCH="${CUDA_ARCH}" && \
    for engine in ${ENGINES}; do \
        make "${engine}" CUDA=1 CUDA_ARCH="${CUDA_ARCH}" || exit 1; \
    done

# --------------------------------------------------------------------------
# Stage 2: runtime. CUDA runtime libraries (cudart, cuBLAS) come with the base.
FROM nvidia/cuda:${CUDA_VERSION}-runtime-ubuntu24.04

ENV DEBIAN_FRONTEND=noninteractive

# Runs as Unraid's conventional nobody:users (99:100) so files written to the
# /models bind mount match the rest of appdata. GID 100 ("users") exists in the base.
RUN apt-get update && \
    apt-get install -y --no-install-recommends python3 libgomp1 ca-certificates && \
    rm -rf /var/lib/apt/lists/* && \
    useradd -m -d /home/colibri -u 99 -g 100 colibri && \
    mkdir /models && chown 99:100 /models

WORKDIR /app
COPY --from=build --chown=99:100 /src/c/ ./
RUN find /app -name '*.o' -delete

ARG COLIBRI_VERSION=v2.4.0
LABEL org.opencontainers.image.source="https://github.com/carloslockward/colibri-docker" \
      org.opencontainers.image.version="${COLIBRI_VERSION}" \
      org.opencontainers.image.description="colibri inference engine (CUDA), models downloaded at runtime"

ENV PYTHONUNBUFFERED=1

VOLUME ["/models"]
EXPOSE 8000

USER colibri
ENTRYPOINT ["python3", "/app/coli"]
CMD ["--help"]
