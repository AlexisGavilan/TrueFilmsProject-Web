# 1. Etapa de instalación y construcción (Build)
FROM node:20-alpine AS builder
WORKDIR /app

# Copia los archivos de dependencias
COPY package.json package-lock.json ./

# Instala las dependencias
RUN npm install

# Copia el resto del código fuente del frontend
COPY . .

# Variables públicas necesarias en tiempo de compilación (build) para Next.js
ARG NEXT_PUBLIC_API_URL
ARG NEXT_PUBLIC_INSTAGRAM_URL
ARG NEXT_PUBLIC_TIKTOK_URL
ARG NEXT_PUBLIC_YOUTUBE_URL

ENV NEXT_PUBLIC_API_URL=$NEXT_PUBLIC_API_URL \
    NEXT_PUBLIC_INSTAGRAM_URL=$NEXT_PUBLIC_INSTAGRAM_URL \
    NEXT_PUBLIC_TIKTOK_URL=$NEXT_PUBLIC_TIKTOK_URL \
    NEXT_PUBLIC_YOUTUBE_URL=$NEXT_PUBLIC_YOUTUBE_URL

# Compila la aplicación para producción (genera la carpeta .next)
RUN npm run build

# 2. Etapa de producción (Ejecución ligera)
FROM node:20-alpine AS runner
WORKDIR /app

ENV NODE_ENV=production

# Copia los archivos necesarios generados en la compilación
COPY --from=builder /app/public ./public
COPY --from=builder /app/.next/standalone ./
COPY --from=builder /app/.next/static ./.next/static

# Expone el puerto por defecto de Next.js
EXPOSE 3000
ENV PORT=3000
ENV HOSTNAME="0.0.0.0"

# Comando para arrancar la aplicación en producción
CMD ["node", "server.js"]