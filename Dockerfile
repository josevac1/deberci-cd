# Primera etapa: instalar dependencias y ejecutar pruebas
FROM node:20-alpine AS test

# Carpeta de trabajo dentro de la imagen
WORKDIR /app

# Copiar primero los archivos de dependencias
COPY package*.json ./

# Instalar exactamente las dependencias del package-lock.json
RUN npm ci

# Copiar el código, las pruebas y la interfaz
COPY server.js db.js server.test.js ./
COPY public ./public

# Ejecutar las pruebas; si fallan, el build se detiene
RUN npm test


# Segunda etapa: imagen final de producción
FROM node:20-alpine AS production

# Definir la carpeta de trabajo
WORKDIR /app

# Variables predeterminadas
ENV NODE_ENV=production
ENV PORT=3000

# Copiar los archivos de dependencias
COPY package*.json ./

# Instalar solo las dependencias necesarias en producción
RUN npm ci --omit=dev

# Copiar únicamente lo necesario para ejecutar la aplicación
COPY server.js db.js ./
COPY public ./public

# Crear la carpeta donde se guardarán los productos
RUN mkdir -p /app/data

# Documentar el puerto usado por la aplicación
EXPOSE 3000

# Comando que inicia la aplicación
CMD ["node", "server.js"]