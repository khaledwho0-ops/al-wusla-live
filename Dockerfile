FROM node:20-alpine

WORKDIR /app

# Create non-root user (Hugging Face requirement)
RUN adduser -D -u 1000 appuser

# Install dependencies
COPY package.json ./
RUN npm install --production && npm install mongodb-memory-server

# Pre-download MongoDB binary at build time (so startup is fast)
RUN node -e "const { MongoMemoryServer } = require('mongodb-memory-server'); MongoMemoryServer.create().then(m => { console.log('MongoDB binary cached'); m.stop(); process.exit(0); })"

# Copy app files
COPY server.js ./
COPY routes/ ./routes/
COPY models/ ./models/
COPY middleware/ ./middleware/
COPY public/ ./public/

# Fix permissions
RUN chown -R appuser:appuser /app

USER appuser

ENV PORT=7860
ENV NODE_ENV=production
EXPOSE 7860

CMD ["node", "server.js"]
