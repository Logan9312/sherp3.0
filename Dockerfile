# syntax=docker/dockerfile:1.29
FROM debian:trixie-slim AS build

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates clang curl git libc6-dev lld sqlite3 \
    && rm -rf /var/lib/apt/lists/*

RUN curl -fsSL --retry 5 -o /tmp/install.sh https://raw.githubusercontent.com/anomalyco/blood/427981f4d5a53da52eaa1f70b75170bd23c2de46/tools/install/install.sh \
    && sh /tmp/install.sh --version 0.0.25
ENV PATH="/root/.blood/bin:${PATH}"

WORKDIR /src
COPY sqlite/fetch.sh sqlite/
RUN ./sqlite/fetch.sh
COPY . .
RUN ./courses/build.sh && rm data/ualberta.ca.json
RUN blood pkg fetch && blood build sherp.main --opt 3 --lto full -o bin/sherp

FROM debian:trixie-slim

RUN apt-get update \
    && apt-get install -y --no-install-recommends ca-certificates \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app
COPY --from=build /src/data data
COPY attachments attachments
COPY --from=build /src/bin/sherp /usr/local/bin/sherp

ENV MALLOC_ARENA_MAX=1 MALLOC_TRIM_THRESHOLD_=65536

CMD ["sherp"]
