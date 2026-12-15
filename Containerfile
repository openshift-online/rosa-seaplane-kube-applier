FROM registry.access.redhat.com/hi/go:latest-fips-builder@sha256:384ffc9909ee6f58ac8679053f5451012c76e50a96badb20d86081fdb3ea98ba AS builder

USER root

WORKDIR /app
COPY go.mod go.sum ./
COPY seaplane-dynamo/go.mod ./seaplane-dynamo/go.mod
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -o /kube-applier-aws .

FROM registry.access.redhat.com/hi/go:latest-fips@sha256:d9a6d3fc4c9675d8bf1c2106d916ce6192f79c870d2a694786db550fa35d6250
COPY --from=builder /kube-applier-aws /kube-applier-aws
USER 65532:65532
ENTRYPOINT ["/kube-applier-aws"]
