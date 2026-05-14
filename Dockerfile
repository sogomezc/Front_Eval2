# ================================
# ETAPA 1: Builder
# Instala dependencias y prepara el entorno virtual
# ================================
FROM python:3.11-slim AS builder

# Directorio de trabajo
WORKDIR /app

# Copiar archivo de dependencias
COPY requirements.txt .

# Crear entorno virtual e instalar dependencias dentro de él
RUN python -m venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"
RUN pip install --no-cache-dir --upgrade pip && \
    pip install --no-cache-dir -r requirements.txt

# ================================
# ETAPA 2: Production
# Imagen final limpia con solo lo necesario
# ================================
FROM python:3.11-slim AS production

# Crear usuario no root por seguridad (mínimo privilegio)
RUN groupadd -r appgroup && useradd -r -g appgroup appuser

# Directorio de trabajo
WORKDIR /app

# Copiar el entorno virtual desde la etapa builder
COPY --from=builder /opt/venv /opt/venv
ENV PATH="/opt/venv/bin:$PATH"

# Copiar el código fuente de la aplicación
COPY app.py .
COPY templates/ ./templates/

# Cambiar propietario al usuario no root
RUN chown -R appuser:appgroup /app

# Cambiar al usuario no root
USER appuser

# Exponer el puerto que usa Flask
EXPOSE 5000

# Variable de entorno para que Flask no corra en modo debug en producción
ENV FLASK_ENV=production
ENV DEBUG=False

# Comando para iniciar el servidor Flask
CMD ["python", "app.py"]