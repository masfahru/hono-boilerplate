# Stage 1: Base
FROM node:24-slim AS base
WORKDIR /app
COPY package*.json ./

# Stage 2: Build
FROM base AS build
RUN npm ci --ignore-scripts
COPY . .
RUN npm run build

# Stage 3: Production
FROM node:24-slim AS production
WORKDIR /app

# Copy package files and install production dependencies only
COPY package*.json ./
RUN npm ci --omit=dev --ignore-scripts

# Copy built application from build stage
COPY --from=build /app/dist ./dist

# Create non-root user for security
RUN groupadd -g 1001 nodejs && \
    useradd -r -u 1001 -g nodejs nodejs && \
    chown -R nodejs:nodejs /app

USER nodejs

EXPOSE 3000

CMD ["node", "dist/index.js"]
