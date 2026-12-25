FROM registry.access.redhat.com/hi/go:latest-fips-builder@sha256:05654f7c64ea3ef8d095cfe3b83919f0a9ace891d939cddd3e6ffdaebfa40437 AS builder

USER root

WORKDIR /app
COPY go.mod go.sum ./
COPY seaplane-dynamo/go.mod ./seaplane-dynamo/go.mod
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -o /kube-applier-aws .

FROM registry.access.redhat.com/hi/go:latest-fips@sha256:a08d8e8bf06c9f944d2cf0e21f1f2ebe966f809de5e83dbac6036d94831e1c97
COPY --from=builder /kube-applier-aws /kube-applier-aws
USER 65532:65532
ENTRYPOINT ["/kube-applier-aws"]
