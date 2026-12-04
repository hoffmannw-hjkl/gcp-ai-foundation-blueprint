# Multi-stage Dockerfile pour un conteneur distroless ultra-léger, non-root et sans shell (<20MB)
FROM golang:1.24-alpine3.21 AS builder

WORKDIR /app

COPY go.mod ./
COPY main.go ./
COPY web ./web

# Compilation du binaire statique Go (stdlib uniquement, reproductible avec -trimpath)
RUN CGO_ENABLED=0 GOOS=linux GOARCH=amd64 go build -trimpath -ldflags="-s -w" -o rag-chatbot main.go

# Image finale distroless minimale non-root (inclut ca-certificates et tzdata, aucun shell ni package manager)
FROM gcr.io/distroless/static-debian12:nonroot

WORKDIR /app
COPY --from=builder /app/rag-chatbot /app/rag-chatbot

USER 65532:65532

EXPOSE 8080
ENV PORT=8080

ENTRYPOINT ["/app/rag-chatbot"]
