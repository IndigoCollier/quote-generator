# ──────────────────────────────────────────────
# STAGE 1: Install dependencies
# ──────────────────────────────────────────────
FROM node:20-alpine AS deps

# Set the working directory inside the container
WORKDIR /app

# Copy only the files needed to install dependencies
COPY package.json package-lock.json* ./

# Install dependencies
RUN npm ci

# ──────────────────────────────────────────────
# STAGE 2: Build the application
# ──────────────────────────────────────────────
FROM node:20-alpine AS builder

WORKDIR /app

# Bring in the installed node_modules from Stage 1
COPY --from=deps /app/node_modules ./node_modules

# Copy the rest of the source code
COPY . .

# Build the Next.js app for production
RUN npm run build

# ──────────────────────────────────────────────
# STAGE 3: Run the application (final image)
# ──────────────────────────────────────────────
FROM node:20-alpine AS runner

WORKDIR /app

# Set environment to production
ENV NODE_ENV=production

# Create a non-root user for security
RUN addgroup --system --gid 1001 nodejs
RUN adduser --system --uid 1001 nextjs

# Copy only what's needed to run the app
COPY --from=builder /app/public ./public
COPY --from=builder /app/.next/standalone ./
COPY --from=builder /app/.next/static ./.next/static

# Give ownership to the non-root user
RUN chown -R nextjs:nodejs /app

# Switch to non-root user
USER nextjs

# Tell Docker this container listens on port 3000
EXPOSE 3000

# Set hostname
ENV HOSTNAME="0.0.0.0"

# Start the app
CMD ["node", "server.js"]
