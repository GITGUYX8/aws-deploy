# ---------- FRONTEND BUILD ----------
FROM node:20-alpine AS frontend-builder

# Build the frontend app into static assets.
WORKDIR /app

# Install frontend dependencies first to improve layer caching.
COPY frontend/package*.json ./
RUN npm install

# Copy source and produce the production bundle.
COPY frontend .
RUN npm run build

# ---------- BACKEND BUILD ----------
FROM node:20-alpine

# Run the backend from its own app directory.
WORKDIR /app

# Install backend dependencies before copying the rest of the source.
COPY backend/package*.json ./
RUN npm install

# Copy backend source files into the runtime image.
COPY backend .

# Serve the built frontend from the backend's public directory.
COPY --from=frontend-builder /app/dist ./public

# Expose the backend HTTP port.
EXPOSE 3000

# Start the Node server.
CMD ["node", "server.js"]
