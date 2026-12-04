FROM registry.access.redhat.com/hi/go:latest-fips-builder@sha256:e7aac04242bff407464f1458ab77edf1ba582f07c6a6505fe7cd34556290da27 AS builder

USER root

WORKDIR /app
COPY go.mod go.sum ./
COPY seaplane-dynamo/go.mod ./seaplane-dynamo/go.mod
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -o /kube-applier-aws .

FROM registry.access.redhat.com/hi/go:latest-fips@sha256:7d1a3ba53fcdae6bd780409158a12fac79ff504126b70d8ec920f9635d5df5e1
COPY --from=builder /kube-applier-aws /kube-applier-aws
USER 65532:65532
ENTRYPOINT ["/kube-applier-aws"]
