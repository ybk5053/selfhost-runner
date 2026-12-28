FROM docker.io/library/debian:stable-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    curl \
    gettext-base \
    git \
    jq \
    tar \
    unzip \
    sudo \
    libicu76 \
    libssl3t64 \
    libkrb5-3 \
    zlib1g \
    liblttng-ust1t64 \
    libatomic1 \
    && rm -rf /var/lib/apt/lists/*

# Create a non-root user for the runner
RUN useradd -m -s /bin/bash runner && usermod -aG sudo runner

USER runner
WORKDIR /home/runner/actions-runner

ARG TARGETARCH
RUN case "$TARGETARCH" in amd64) arch=x64 ;; arm64) arch=arm64 ;; *) echo "bad TARGETARCH: $TARGETARCH"; exit 1 ;; esac && echo $arch \
    && url=$(curl -s https://api.github.com/repos/actions/runner/releases/latest \
    | jq -r --arg a "linux-$arch-" '[ .assets[] | select(.name | startswith("actions-runner-" + $a)) | .browser_download_url ] | if length == 1 then .[0] else error("expected 1 asset") end') \
    && echo $url && curl -o actions-runner.tar.gz -L "$url" \
    && tar xzf ./actions-runner.tar.gz \
    && rm -rf actions-runner.tar.gz externals/node*_alpine

ADD --chmod=755 https://raw.githubusercontent.com/ybk5053/selfhost-runner/refs/heads/main/start-runner.sh ./start-runner.sh

ENTRYPOINT ["./start-runner.sh"]
