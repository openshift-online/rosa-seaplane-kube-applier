FROM registry.access.redhat.com/hi/go:latest-fips-builder@sha256:35992f71ca697ec0170611a784f5d6b0adb910b219a9ce216ce3aea2306462bc AS builder

USER root

WORKDIR /app
COPY go.mod go.sum ./
COPY seaplane-dynamo/go.mod ./seaplane-dynamo/go.mod
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -o /kube-applier-aws .

FROM registry.access.redhat.com/hi/go:latest-fips@sha256:03882cd10e2f4d6302e3613f60ed4098a42e3ac8ee72f6f49d20d6fd58903a54
COPY --from=builder /kube-applier-aws /kube-applier-aws
USER 65532:65532
ENTRYPOINT ["/kube-applier-aws"]
