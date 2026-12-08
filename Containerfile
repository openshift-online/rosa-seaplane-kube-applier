FROM registry.access.redhat.com/hi/go:latest-fips-builder@sha256:12c8aa5c2024a14dbf42f4a7cf5f6c30dc63f891db651b782edbd1fa0f825ea8 AS builder

USER root

WORKDIR /app
COPY go.mod go.sum ./
COPY seaplane-dynamo/go.mod ./seaplane-dynamo/go.mod
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -o /kube-applier-aws .

FROM registry.access.redhat.com/hi/go:latest-fips@sha256:17e1ec3f9be05468723aa7a8402bd9816545775fcf1dd28fd77beeac6dce4ad6
COPY --from=builder /kube-applier-aws /kube-applier-aws
USER 65532:65532
ENTRYPOINT ["/kube-applier-aws"]
