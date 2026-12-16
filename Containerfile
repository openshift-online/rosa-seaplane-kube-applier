FROM registry.access.redhat.com/hi/go:latest-fips-builder@sha256:0aa5e347a94da588cfc101b33e89722b48b76895c18e5140ea89e2e842bfdf29 AS builder

USER root

WORKDIR /app
COPY go.mod go.sum ./
COPY seaplane-dynamo/go.mod ./seaplane-dynamo/go.mod
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -o /kube-applier-aws .

FROM registry.access.redhat.com/hi/go:latest-fips@sha256:800d4a06d6747e1eda522acff81cf8e3ac45419ef7907412994a8442a01f42b2
COPY --from=builder /kube-applier-aws /kube-applier-aws
USER 65532:65532
ENTRYPOINT ["/kube-applier-aws"]
