# 用 musl 靜態連結，執行階段的映像檔裡沒有任何函式庫（沒有 glibc、OpenSSL），
# Artifact Registry 的弱點掃描就不會再回報用不到的系統套件。
# HTTPS 走 rustls，根憑證內建在執行檔裡（webpki-roots），不需要系統的憑證或 OpenSSL。
FROM rust:1-slim-trixie AS build
RUN apt-get update \
    && apt-get install -y --no-install-recommends musl-tools \
    && rm -rf /var/lib/apt/lists/* \
    && rustup target add x86_64-unknown-linux-musl
WORKDIR /app
COPY Cargo.toml Cargo.lock ./
COPY src ./src
RUN cargo build --release --locked --target x86_64-unknown-linux-musl

FROM gcr.io/distroless/static-debian13:nonroot
COPY --from=build /app/target/x86_64-unknown-linux-musl/release/line-gift-pending-address /line-gift-pending-address
ENTRYPOINT ["/line-gift-pending-address"]
