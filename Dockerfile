# -------- Stage 1: Build the NestJS app --------
FROM node:22 AS build

# Set working directory
WORKDIR /app

# Copy package.json and lock file
COPY package*.json ./

# Install dependencies (using clean install for reproducibility)
RUN npm ci --legacy-peer-deps

# Copy source code
COPY . .

# Build the app (compiles TypeScript into dist/)
RUN npm run build


# -------- Stage 2: Run the NestJS app --------
FROM node:22-slim

# Set working directory
WORKDIR /app

# Copy only necessary files from build stage
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/dist ./dist
COPY package*.json ./

# # Copy environment variables file (optional, better use Docker secrets/ENV)
# COPY .env .env

# Expose NestJS default port
EXPOSE 3000

# Run the app in production mode
CMD ["node", "dist/main.js"]
