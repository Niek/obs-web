# Build the same static files once for all target architectures.
FROM --platform=$BUILDPLATFORM node:lts-alpine AS build
WORKDIR /app
COPY package.json package-lock.json ./
RUN npm ci
COPY vite.config.js ./
COPY src ./src
COPY static ./static
RUN npm run build

FROM scratch
LABEL org.opencontainers.image.source="https://github.com/Niek/obs-web"
COPY --from=ghcr.io/static-web-server/static-web-server:2 /static-web-server /
COPY --from=build /app/public /public
USER 65534:65534
EXPOSE 8080
# Avoid long cache lifetimes for index.html and service-worker.js across upgrades.
ENV SERVER_CACHE_CONTROL_HEADERS=false
ENTRYPOINT ["/static-web-server", "--port", "8080", "--root", "/public", "--page404", "index.html"]
