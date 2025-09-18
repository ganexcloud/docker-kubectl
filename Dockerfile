FROM alpine:3.20
LABEL org.opencontainers.image.title="kubectl" \
  org.opencontainers.image.description="Minimal image with kubectl" \
  org.opencontainers.image.vendor="Ganex" \
  org.opencontainers.image.source="https://ganex.com.br"

# Build arguments
ARG KUBECTL_VERSION="v1.29.0"
ARG TARGETOS
ARG TARGETARCH

# Install dependencies
RUN set -eux; \
  apk add --no-cache ca-certificates curl; \
  update-ca-certificates

# Install kubectl
RUN set -eux; \
  url_base="https://dl.k8s.io/release/${KUBECTL_VERSION}/bin/${TARGETOS:-linux}/${TARGETARCH:-amd64}/kubectl"; \
  curl -fsSLo /tmp/kubectl "${url_base}"; \
  curl -fsSLo /tmp/kubectl.sha256 "${url_base}.sha256"; \
  echo "$(cat /tmp/kubectl.sha256)  /tmp/kubectl" | sha256sum -c -; \
  install -m 0755 /tmp/kubectl /usr/local/bin/kubectl; \
  rm -f /tmp/kubectl /tmp/kubectl.sha256

# Create a user and group used to launch processes
RUN addgroup -S kubectl -g 1000 && adduser -S -D -u 1000 -G kubectl -s /sbin/nologin kubectl
USER 1000

# Define the default command to run when container starts
ENTRYPOINT [ "kubectl" ]
CMD [ "--help" ]