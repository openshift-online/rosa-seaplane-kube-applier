FROM registry.access.redhat.com/hi/go:latest-fips-builder@sha256:f487c70562fdb7b813a3e8e76935afb28d3dd44c12631d1ab82adc1463da924c AS builder

USER root

WORKDIR /app
COPY go.mod go.sum ./
COPY seaplane-dynamo/go.mod ./seaplane-dynamo/go.mod
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -o /kube-applier-aws .

FROM registry.access.redhat.com/hi/go:latest-fips@sha256:115efe76a56597c1e4c0b50d4534fe9b4def3ae2fedf03888c2cfe43769ef6f4
COPY --from=builder /kube-applier-aws /kube-applier-aws
USER 65532:65532
ENTRYPOINT ["/kube-applier-aws"]
