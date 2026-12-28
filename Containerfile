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
    libicu-dev \
    libssl-dev \
    libkrb5-3 \
    zlib1g \
    liblttng-ust1 \
    libatomic1 \
    && rm -rf /var/lib/apt/lists/*

# Create a non-root user for the runner
RUN useradd -m -s /bin/bash runner \
    && usermod -aG sudo runner

USER runner
WORKDIR /home/runner/actions-runner

RUN curl -o actions-runner-linux-x64.tar.gz -L \
    $(curl -s https://api.github.com/repos/actions/runner/releases/latest | jq -r '.assets[].browser_download_url' | grep "linux-x64" | head -n1) \
    && tar xzf ./actions-runner-linux-x64.tar.gz \
    && rm actions-runner-linux-x64.tar.gz

ADD --chmod=755 https://raw.githubusercontent.com/ybk5053/selfhost-runner/refs/heads/main/start-runner.sh ./start-runner.sh

ENTRYPOINT start-runner.sh
