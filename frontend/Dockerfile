FROM node:22-alpine AS build
WORKDIR /app
COPY package*.json ./
RUN if [ -f package-lock.json ]; then npm ci; else npm install; fi
COPY . .

# The React app uses these values as Axios base URLs and appends /api/... paths.
# A slash keeps requests same-origin; Nginx below forwards those API paths internally.
ARG REACT_APP_USER_SERVICE_URL=/
ARG REACT_APP_PRODUCT_SERVICE_URL=/
ARG REACT_APP_CART_SERVICE_URL=/
ARG REACT_APP_ORDER_SERVICE_URL=/
ENV REACT_APP_USER_SERVICE_URL=${REACT_APP_USER_SERVICE_URL} \
    REACT_APP_PRODUCT_SERVICE_URL=${REACT_APP_PRODUCT_SERVICE_URL} \
    REACT_APP_CART_SERVICE_URL=${REACT_APP_CART_SERVICE_URL} \
    REACT_APP_ORDER_SERVICE_URL=${REACT_APP_ORDER_SERVICE_URL}
RUN DISABLE_ESLINT_PLUGIN=true npm run build

FROM nginx:stable-alpine
COPY --from=build /app/build /usr/share/nginx/html
COPY nginx.conf /etc/nginx/conf.d/default.conf
EXPOSE 80
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wget -q -O /dev/null http://127.0.0.1/ || exit 1
CMD ["nginx", "-g", "daemon off;"]
