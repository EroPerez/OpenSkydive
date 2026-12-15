FROM node:24-alpine AS build
WORKDIR /app/site
COPY site/package*.json ./
RUN npm ci
COPY docs/ /app/docs/
COPY site/ ./
RUN npm run build

FROM nginxinc/nginx-unprivileged:alpine-slim
COPY site/nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/site/dist/ /srv/openskydive/
EXPOSE 8080
