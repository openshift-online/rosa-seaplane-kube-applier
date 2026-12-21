FROM registry.access.redhat.com/hi/go:latest-fips-builder@sha256:5d07a33078f3fa58bd972607c8744ac6c705d796161d90223b0ee0d399997334 AS builder

USER root

WORKDIR /app
COPY go.mod go.sum ./
COPY seaplane-dynamo/go.mod ./seaplane-dynamo/go.mod
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -o /kube-applier-aws .

FROM registry.access.redhat.com/hi/go:latest-fips@sha256:5b2ccba6181a2a8fe58cd59b03c6a22a2b9aaffc67773e95194288203b0ffcd7
COPY --from=builder /kube-applier-aws /kube-applier-aws
USER 65532:65532
ENTRYPOINT ["/kube-applier-aws"]
