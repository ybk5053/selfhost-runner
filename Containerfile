FROM docker.io/library/debian:stable-slim

ENV DEBIAN_FRONTEND=noninteractive

RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl jq systemd \
    gettext-base git tar unzip sudo libicu76 libssl3t64 libkrb5-3 zlib1g liblttng-ust1t64 libatomic1 \
    && rm -rf /var/lib/apt/lists/*

# Create a non-root user for the runner
RUN useradd -m -u 1000 -s /bin/bash runner && usermod -aG sudo runner

USER runner
WORKDIR /home/runner/actions-runner

ARG TARGETARCH
RUN --mount=type=secret,id=github_token,uid=1000,required=false \
    case "$TARGETARCH" in amd64) arch=x64 ;; arm64) arch=arm64 ;; *) echo "bad TARGETARCH: $TARGETARCH"; exit 1 ;; esac \
    && auth_header="" && if [ -s /run/secrets/github_token ]; then \
    auth_header="Authorization: Bearer $(cat /run/secrets/github_token)"; \
    fi \
    && url=$(curl -fsSL ${auth_header:+-H "$auth_header"} https://api.github.com/repos/actions/runner/releases/latest \
    | jq -r --arg a "linux-$arch-" '[ .assets[] | select(.name | startswith("actions-runner-" + $a)) | .browser_download_url ] | if length == 1 then .[0] else error("expected 1 asset") end') \
    && curl -fsSL "$url" -o actions-runner.tar.gz \
    && tar xzf ./actions-runner.tar.gz \
    && rm -rf actions-runner.tar.gz externals/node*_alpine

WORKDIR /home/runner
    
COPY --chown=runner:runner --chmod=755 cleanup.sh ./cleanup.sh
ENV ACTIONS_RUNNER_HOOK_JOB_COMPLETED=/home/runner/actions-runner/cleanup.sh

COPY --chown=runner:runner --chmod=755 start-runner.sh ./start-runner.sh
ENTRYPOINT ["./start-runner.sh"]
