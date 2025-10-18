# 1) Build stage
FROM node:18-alpine AS builder
WORKDIR /app

# copy package manifests & install deps (ignore peer-deps)
COPY package*.json ./
RUN npm ci --legacy-peer-deps

# copy rest of the sources
COPY . .

# make sure the local ng CLI is executable, then build
RUN chmod +x ./node_modules/.bin/ng \
 && npm run build -- --configuration production

# 2) Serve stage
FROM nginx:alpine
# clear out default content
RUN rm -rf /usr/share/nginx/html/*
COPY nginx.conf /etc/nginx/nginx.conf
# copy your built app
COPY --from=builder /app/dist/eco-cycle-tech-front /usr/share/nginx/html

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
