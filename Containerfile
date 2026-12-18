FROM registry.access.redhat.com/hi/go:latest-fips-builder@sha256:2606e93f3892429f20cab5bc52d2e81cdaaa98553fcec5fcc7c054dcdf51c08c AS builder

USER root

WORKDIR /app
COPY go.mod go.sum ./
COPY seaplane-dynamo/go.mod ./seaplane-dynamo/go.mod
RUN go mod download
COPY . .
RUN CGO_ENABLED=0 GOOS=linux go build -o /kube-applier-aws .

FROM registry.access.redhat.com/hi/go:latest-fips@sha256:97cc3df738d26c0da45ead59d4b83f143264fc4450926ceca4dfce770b39b4f6
COPY --from=builder /kube-applier-aws /kube-applier-aws
USER 65532:65532
ENTRYPOINT ["/kube-applier-aws"]
