FROM registry.access.redhat.com/hi/go:latest-fips-builder@sha256:96d3e8fd36346dc982db1142617825a6fa2a649323f844a2ef10de01044c0bbf AS builder

USER root

WORKDIR /app
COPY go.mod go.sum ./
COPY seaplane-dynamo/go.mod ./seaplane-dynamo/go.mod
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -o /kube-applier-aws .

FROM registry.access.redhat.com/hi/go:latest-fips@sha256:9f055c71c5f02fbf8338a24c1bf79f95723acb79d93ce5ef55f2360f971b16d8
COPY --from=builder /kube-applier-aws /kube-applier-aws
USER 65532:65532
ENTRYPOINT ["/kube-applier-aws"]
