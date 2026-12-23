FROM registry.access.redhat.com/hi/go:latest-fips-builder@sha256:36ecbea691891ac08065062e8f5d2fa69cd2043ede3b401af2d6eb3eac263284 AS builder

USER root

WORKDIR /app
COPY go.mod go.sum ./
COPY seaplane-dynamo/go.mod ./seaplane-dynamo/go.mod
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -o /kube-applier-aws .

FROM registry.access.redhat.com/hi/go:latest-fips@sha256:9aa5272d06e7e1f4c4845393f3877842ae684d24a1160d7fd328878dcf675a7e
COPY --from=builder /kube-applier-aws /kube-applier-aws
USER 65532:65532
ENTRYPOINT ["/kube-applier-aws"]
