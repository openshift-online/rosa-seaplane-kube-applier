FROM registry.access.redhat.com/hi/go:latest-fips-builder@sha256:14164c3643a04ddf8bc2f1193e316d84f80d675a53894fa5fd0563253f34fb1a AS builder

USER root

WORKDIR /app
COPY go.mod go.sum ./
COPY seaplane-dynamo/go.mod ./seaplane-dynamo/go.mod
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -o /kube-applier-aws .

FROM registry.access.redhat.com/hi/go:latest-fips@sha256:2b5aba77b1f249f939e8887553291ce5c4222d2b45304c1fec0888909299ac9b
COPY --from=builder /kube-applier-aws /kube-applier-aws
USER 65532:65532
ENTRYPOINT ["/kube-applier-aws"]
