FROM golang:1.27.4-alpine@sha256:70bd7ddea8b6cbe5d6943cde279d6b67feb10cc924fb9100d1d8757c1575b280 AS build

WORKDIR /src
COPY go.* ./
COPY cmd ./cmd
COPY internal ./internal
RUN CGO_ENABLED=0 go build -trimpath -ldflags="-s -w" -o /out/result-uploader ./cmd/uploader

FROM gcr.io/distroless/static:nonroot@sha256:8ce6dd87e9823c5b48dcfb2c8604714ccb351ce59607327bcc4957448da279b5

LABEL org.opencontainers.image.source="https://github.com/testofthings/result-uploader" \
      org.opencontainers.image.description="Uploads tool results to the Test of Things web app" \
      org.opencontainers.image.licenses="MIT"

COPY --from=build /out/result-uploader /result-uploader

# nonroot of the base image
USER 65532:65532
WORKDIR /work
ENTRYPOINT ["/result-uploader"]
