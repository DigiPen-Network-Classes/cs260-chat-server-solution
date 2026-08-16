FROM oven/bun:1-alpine

WORKDIR /app

COPY package.json bun.lock ./
RUN bun install --frozen-lockfile

COPY src/ ./src/

# The UID is pinned rather than left to adduser's automatic allocation because Kubernetes cannot
# verify runAsNonRoot against a username — it needs a numeric UID in the image config, and refuses
# to start the container otherwise.
RUN addgroup -S -g 10001 appgroup && adduser -S -u 10001 appuser -G appgroup
USER 10001:10001

# PORT and HTTP_PORT are required env vars with no defaults (the server exits if they are unset),
# so these are documentation of the deployed values rather than anything load-bearing.
EXPOSE 10000
EXPOSE 10001

CMD ["bun", "src/index.ts"]