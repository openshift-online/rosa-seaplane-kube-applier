FROM registry.access.redhat.com/hi/go:latest-fips-builder@sha256:b1b67dee715182667391b1dd518a3935a95f2360fd96fc633d34a410bd592e1e AS builder

USER root

WORKDIR /app
COPY go.mod go.sum ./
COPY seaplane-dynamo/go.mod ./seaplane-dynamo/go.mod
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -o /kube-applier-aws .

FROM registry.access.redhat.com/hi/go:latest-fips@sha256:8b12bb2deb739c6d7e69aeccb4d2b2ff4a9c5768d92d48b379e5cc94ec08097f
COPY --from=builder /kube-applier-aws /kube-applier-aws
USER 65532:65532
ENTRYPOINT ["/kube-applier-aws"]
