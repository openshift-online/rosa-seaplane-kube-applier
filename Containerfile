FROM registry.access.redhat.com/hi/go:latest-fips-builder@sha256:32ec67b9a459fc53c73a08a8a43ac4e63be36570e8a6183506da93d1eb74a5ee AS builder

USER root

WORKDIR /app
COPY go.mod go.sum ./
COPY seaplane-dynamo/go.mod ./seaplane-dynamo/go.mod
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -o /kube-applier-aws .

FROM registry.access.redhat.com/hi/go:latest-fips@sha256:8535aedce50e370dce851afcdd8c70b994a7ecbbce71c322ac392ba7ab6e2b6d
COPY --from=builder /kube-applier-aws /kube-applier-aws
USER 65532:65532
ENTRYPOINT ["/kube-applier-aws"]
