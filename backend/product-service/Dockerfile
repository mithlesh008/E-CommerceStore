FROM node:22-alpine
WORKDIR /app
COPY package*.json ./
RUN if [ -f package-lock.json ]; then npm ci --omit=dev; else npm install --omit=dev; fi
COPY --chown=node:node . .
USER node
ENV NODE_ENV=production PORT=3002
EXPOSE 3002
CMD ["node", "server.js"]
