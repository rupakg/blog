FROM alpine:3.25.1

# Install Hugo, checked against the release's checksums
ARG HUGO_VERSION=0.173.2
ARG TARGETARCH
RUN apk add --no-cache wget \
    && cd /tmp \
    && file="hugo_${HUGO_VERSION}_linux-${TARGETARCH}.tar.gz" \
    && base="https://github.com/gohugoio/hugo/releases/download/v${HUGO_VERSION}" \
    && wget -q "$base/$file" "$base/hugo_${HUGO_VERSION}_checksums.txt" \
    && grep " $file\$" "hugo_${HUGO_VERSION}_checksums.txt" | sha256sum -c - \
    && tar -xzf "$file" -C /usr/local/bin hugo \
    && rm "$file" "hugo_${HUGO_VERSION}_checksums.txt"

WORKDIR /site

COPY . .

EXPOSE 1313

CMD ["hugo", "server", "-D", "--buildFuture", "--bind", "0.0.0.0"]
