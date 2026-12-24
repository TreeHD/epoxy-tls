# syntax=docker/dockerfile:1
FROM rust:bookworm AS builder
WORKDIR /src
RUN apt-get update && apt-get install -y --no-install-recommends \
    clang cmake git libssl-dev pkg-config build-essential \
    && rm -rf /var/lib/apt/lists/*
COPY . .
# Build the server from the workspace root: it depends on ../wisp.
# Keep the repository .git directory: server/build.rs reads Git metadata.
RUN cargo build --release --locked -p epoxy-server

FROM debian:bookworm-slim
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates libssl3 \
    && rm -rf /var/lib/apt/lists/*
COPY --from=builder /src/target/release/epoxy-server /usr/local/bin/epoxy-server
RUN mkdir -p /etc/epoxy && chown 65534:65534 /etc/epoxy
USER 65534:65534
EXPOSE 4000
ENTRYPOINT ["/usr/local/bin/epoxy-server"]
CMD ["/etc/epoxy/config.toml"]
