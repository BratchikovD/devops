FROM golang:1.25.6-alpine AS builder

WORKDIR /app

ENV CGO_ENABLED=0

RUN apk add --no-cache git

ARG GITLAB_TOKEN
ARG GITLAB_USER=oauth2

ENV GIT_TERMINAL_PROMPT=0
ENV GOPRIVATE=gitlab.bratchikov.pro/*
ENV GONOSUMDB=gitlab.bratchikov.pro/*
ENV GONOPROXY=gitlab.bratchikov.pro/*
ENV GOPROXY=https://proxy.golang.org,direct

COPY backend/go.mod backend/go.sum* ./
COPY backend/ .

# Клонируем приватный модуль ВНЕ рабочей директории /app
RUN git clone https://${GITLAB_USER}:${GITLAB_TOKEN}@gitlab.bratchikov.pro/djbratchik/observability.git \
    /opt/observability

# Перебиваем replace в go.mod на путь вне vendor
RUN go mod edit -replace=gitlab.bratchikov.pro/djbratchik/observability=/opt/observability

# Теперь go mod vendor сработает корректно
RUN go mod vendor

RUN go build -gcflags "all=-N -l" -o /app/server ./cmd/backend

# Этап выполнения
FROM alpine:3.19

RUN apk add --no-cache ca-certificates tzdata

RUN addgroup -g 1000 appgroup && \
    adduser -D -u 1000 -G appgroup appuser

RUN mkdir -p /app/uploads && chown -R appuser:appgroup /app

USER appuser

WORKDIR /app

COPY --from=builder /app/server .
COPY --from=builder /app/cmd/backend/config.yaml ./config.yaml

EXPOSE 8091

CMD ["./server"]