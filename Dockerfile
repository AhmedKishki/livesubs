# Same release as the host, so the PipeWire tools match its PipeWire 1.0.5.
FROM ubuntu:24.04

# The programs livesubs runs: pw-record and pw-dump (PipeWire capture), amixer
# (microphone gain), ip and ping (network checks). ca-certificates lets Python verify
# the providers' TLS certificates.
RUN apt-get update \
 && apt-get install -y --no-install-recommends \
      pipewire-bin alsa-utils iproute2 iputils-ping ca-certificates \
 && rm -rf /var/lib/apt/lists/*

# uv, pinned to the version used on the host, copied from its official image.
COPY --from=ghcr.io/astral-sh/uv:0.13.5 /uv /uvx /bin/

# Python 3.14.7, the exact build the host's .venv runs, stored outside root's home so the
# container can run as an ordinary user. Bytecode is compiled now, not at startup.
ENV UV_PYTHON=3.14.7 \
    UV_PYTHON_INSTALL_DIR=/opt/uv-python \
    UV_COMPILE_BYTECODE=1

WORKDIR /app

# Dependencies only, from the lockfile. This slow layer is reused until
# pyproject.toml or uv.lock changes.
COPY pyproject.toml uv.lock ./
RUN uv sync --locked --no-install-project

# Then the app itself; .dockerignore decides what "." contains. Code edits rebuild
# only from here, so the dependency layer above stays cached.
COPY . .
RUN uv sync --locked --no-editable

# Run livesubs by default: anything after the image name is passed to it.
ENV PATH="/app/.venv/bin:$PATH"
ENTRYPOINT ["livesubs"]
