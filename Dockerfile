FROM node:22-bookworm-slim
WORKDIR /app
RUN apt-get update && apt-get install -y --no-install-recommends ca-certificates curl unzip && rm -rf /var/lib/apt/lists/*
# Pin the official OpenAI Linux amd64 release and verify its published SHA256.
RUN test "$(dpkg --print-architecture)" = amd64 && \
    curl --fail --show-error --silent --location https://github.com/openai/tunnel-client/releases/download/v0.0.16/tunnel-client-v0.0.16-linux-amd64.zip -o /tmp/tunnel.zip && \
    echo "d60cdba019bce451bcc3a15478cc5b9cb11270b049f5b56ea39a80b517f8b117  /tmp/tunnel.zip" | sha256sum -c - && \
    unzip -q /tmp/tunnel.zip -d /tmp/tunnel && \
    install -m 0755 "$(find /tmp/tunnel -type f -name tunnel-client -print -quit)" /usr/local/bin/tunnel-client && \
    rm -rf /tmp/tunnel /tmp/tunnel.zip
COPY package.json package-lock.json ./
RUN npm ci
COPY . .
RUN npm run build && npm prune --omit=dev
ENV STRONG_DATA_DIR=/data
ENV MCP_COMMAND="node /app/dist/index.js"
CMD ["sh","/app/railway-start.sh"]
