# -------- Stage 1: Build the NestJS app --------
FROM node:22 AS build

# Set working directory
WORKDIR /app

# Copy package.json and package-lock.json
COPY package*.json ./

# Install dependencies
RUN npm ci --legacy-peer-deps

# Copy rest of the source code
COPY . .

# Build the NestJS app (compiles TypeScript into dist/)
RUN npm run build


# -------- Stage 2: Run the NestJS app --------
FROM node:22-slim

# Set working directory
WORKDIR /app

# Copy only necessary files from build stage
COPY --from=build /app/node_modules ./node_modules
COPY --from=build /app/dist ./dist
COPY package*.json ./

# Expose NestJS default port
EXPOSE 3000

# Run the app in production mode
CMD ["node", "dist/main.js"]
