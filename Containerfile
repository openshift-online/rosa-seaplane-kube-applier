FROM registry.access.redhat.com/hi/go:latest-fips-builder@sha256:1d73eb7e04c188817c821b47b20534dcc3adf87afc8cff7957d7af97fae8b61c AS builder

USER root

WORKDIR /app
COPY go.mod go.sum ./
COPY seaplane-dynamo/go.mod ./seaplane-dynamo/go.mod
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -o /kube-applier-aws .

FROM registry.access.redhat.com/hi/go:latest-fips@sha256:a4965edfd73a17727ca3af3c694a69ae7cd27e200373b146e19b8a472384f73e
COPY --from=builder /kube-applier-aws /kube-applier-aws
USER 65532:65532
ENTRYPOINT ["/kube-applier-aws"]
