FROM registry.access.redhat.com/hi/go:latest-fips-builder@sha256:8226f070f19a5351e7ecf4e2b0af7642a818bd12d77b42c685292620d6fa71dd AS builder

USER root

WORKDIR /app
COPY go.mod go.sum ./
COPY seaplane-dynamo/go.mod ./seaplane-dynamo/go.mod
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -o /kube-applier-aws .

FROM registry.access.redhat.com/hi/go:latest-fips@sha256:b0856f40b8b34a5289830bddfa61c9bbbaf29e798086bda45a864ceee380e25d
COPY --from=builder /kube-applier-aws /kube-applier-aws
USER 65532:65532
ENTRYPOINT ["/kube-applier-aws"]
