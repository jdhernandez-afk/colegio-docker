# syntax=docker/dockerfile:1
FROM node:22-alpine AS desarrollo
WORKDIR /app
COPY package*.json ./
RUN --mount=type=cache,target=/root/.npm if [ -f package-lock.json ]; then npm ci; else npm install; fi
COPY . .
EXPOSE 5173
CMD ["npm","run","dev"]
FROM desarrollo AS build
ARG VITE_APP_VERSION=dev
ENV VITE_APP_VERSION=$VITE_APP_VERSION
RUN npm run build
FROM nginxinc/nginx-unprivileged:1.29-alpine AS produccion
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html
EXPOSE 8080
