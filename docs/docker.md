# Docker - Konfiguracja i wdrażanie

## Przegląd konteneryzacji

combo jest w pełni konteneryzowana aplikacja wykorzystująca Docker i Docker Compose 
do zarządzania wszystkimi komponentami systemu.

## Struktura Docker

### docker-compose.yml

```yaml
version: '3.8'

services:
  backend:
    build: ./backend
    environment:
      - DATABASE_URL=postgresql://user:pass@db:5432/combo
      - GOPOS_API_URL=${GOPOS_API_URL}
      - GOPOS_API_KEY=${GOPOS_API_KEY}
    depends_on:
      - db
      - redis
    ports:
      - "8000:8000"
  
  frontend:
    build: ./frontend
    ports:
      - "8080:80"
    depends_on:
      - backend
  
  db:
    image: postgres:15-alpine
    environment:
      - POSTGRES_DB=combo
      - POSTGRES_USER=combo_user
      - POSTGRES_PASSWORD=${POSTGRES_PASSWORD}
    volumes:
      - postgres_data:/var/lib/postgresql/data
  
  redis:
    image: redis:7-alpine
    volumes:
      - redis_data:/data

volumes:
  postgres_data:
  redis_data:
```

## Obrazy Docker

### Backend Image

**Dockerfile:**

```dockerfile
FROM python:3.11-slim

WORKDIR /app

# Install dependencies
COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

# Copy application
COPY . .

# Expose port
EXPOSE 8000

# Run application
CMD ["uvicorn", "app.main:app", "--host", "0.0.0.0", "--port", "8000"]
```

**Build:**

```bash
docker build -t combo-backend:latest ./backend
```

### Frontend Image

**Dockerfile:**

```dockerfile
FROM node:18-alpine AS builder

WORKDIR /app
COPY package*.json ./
RUN npm ci

COPY . .
RUN npm run build

FROM nginx:alpine
COPY --from=builder /app/dist /usr/share/nginx/html
EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
```

**Build:**

```bash
docker build -t combo-frontend:latest ./frontend
```

## Zarządzanie kontenerami

### Uruchamianie

```bash
# Uruchom wszystkie serwisy
docker-compose up -d

# Uruchom z logami
docker-compose up

# Uruchom tylko wybrane serwisy
docker-compose up -d backend db
```

### Zatrzymywanie

```bash
# Zatrzymaj wszystkie serwisy
docker-compose down

# Zatrzymaj i usuń wolumeny
docker-compose down -v

# Zatrzymaj bez usuwania kontenerów
docker-compose stop
```

### Status

```bash
# Sprawdź status kontenerów
docker-compose ps

# Sprawdź wykorzystanie zasobów
docker stats
```

### Logi

```bash
# Wszystkie logi
docker-compose logs

# Logi konkretnego serwisu
docker-compose logs backend

# Logi w czasie rzeczywistym
docker-compose logs -f backend

# Ostatnie 100 linii
docker-compose logs --tail=100 backend
```

## Wolumeny Docker

### Persistent Data

Dane są przechowywane w wolumenach Docker:

```yaml
volumes:
  postgres_data:    # Baza danych PostgreSQL
  redis_data:      # Cache Redis
```

### Backup wolumenów

```bash
# Backup bazy danych
docker run --rm \
  -v combo_postgres_data:/data \
  -v $(pwd):/backup \
  alpine tar czf /backup/postgres_backup.tar.gz /data

# Restore bazy danych
docker run --rm \
  -v combo_postgres_data:/data \
  -v $(pwd):/backup \
  alpine tar xzf /backup/postgres_backup.tar.gz -C /
```

## Sieci Docker

### Domyślna sieć

Docker Compose automatycznie tworzy sieć dla wszystkich serwisów:

```bash
# Sprawdź sieci
docker network ls

# Sprawdź szczegóły sieci
docker network inspect combo_default
```

### Komunikacja między kontenerami

Kontenery komunikują się używając nazw serwisów:

```python
# Backend łączy się z bazą danych
DATABASE_URL = "postgresql://user:pass@db:5432/combo"
#                                    ^^^ nazwa serwisu
```

## Zmienne środowiskowe

### Plik .env

```env
# Database
POSTGRES_PASSWORD=secure_password_here
DATABASE_URL=postgresql://combo_user:secure_password_here@db:5432/combo

# GOpos API
GOPOS_API_URL=https://api.gopos.pl/api/v1
GOPOS_API_KEY=your_api_key_here
GOPOS_SYNC_INTERVAL=300

# Application
SECRET_KEY=your_secret_key_here
DEBUG=false
```

### Przekazywanie zmiennych

```yaml
services:
  backend:
    environment:
      - DATABASE_URL=${DATABASE_URL}
      - GOPOS_API_KEY=${GOPOS_API_KEY}
    env_file:
      - .env
```

## Health Checks

### Definicja health check

```yaml
services:
  backend:
    healthcheck:
      test: ["CMD", "curl", "-f", "http://localhost:8000/health"]
      interval: 30s
      timeout: 10s
      retries: 3
      start_period: 40s
```

### Sprawdzanie statusu

```bash
# Sprawdź status health check
docker-compose ps

# Szczegóły health check
docker inspect combo-backend-1 | jq '.[0].State.Health'
```

## Skalowanie

### Skalowanie serwisów

```bash
# Uruchom 3 instancje backendu
docker-compose up -d --scale backend=3

# Uruchom 2 instancje frontendu z load balancerem
docker-compose up -d --scale frontend=2
```

### Load Balancing

Dodaj Nginx jako load balancer:

```yaml
services:
  nginx:
    image: nginx:alpine
    ports:
      - "80:80"
    volumes:
      - ./nginx.conf:/etc/nginx/nginx.conf
    depends_on:
      - frontend
```

## Monitoring

### Metryki kontenerów

```bash
# Wykorzystanie zasobów
docker stats

# Szczegółowe metryki
docker stats --format "table {{.Container}}\t{{.CPUPerc}}\t{{.MemUsage}}"
```

### Prometheus Integration

```yaml
services:
  prometheus:
    image: prom/prometheus
    volumes:
      - ./prometheus.yml:/etc/prometheus/prometheus.yml
    ports:
      - "9090:9090"
```

## Troubleshooting

### Problemy z połączeniem

```bash
# Sprawdź logi
docker-compose logs backend

# Sprawdź sieć
docker network inspect combo_default

# Test połączenia między kontenerami
docker-compose exec backend ping db
```

### Problemy z wolumenami

```bash
# Sprawdź wolumeny
docker volume ls

# Szczegóły wolumenu
docker volume inspect combo_postgres_data

# Usuń wolumen (UWAGA: usuwa dane!)
docker volume rm combo_postgres_data
```

### Rebuild kontenerów

```bash
# Rebuild bez cache
docker-compose build --no-cache

# Rebuild konkretnego serwisu
docker-compose build --no-cache backend

# Rebuild i restart
docker-compose up -d --build
```

## Production Deployment

### Security Best Practices

!!! danger "Produkcja"
    - ✅ Używaj silnych haseł w `.env`
    - ✅ Nie commituj `.env` do repozytorium
    - ✅ Używaj HTTPS (reverse proxy)
    - ✅ Ogranicz dostęp do portów
    - ✅ Regularnie aktualizuj obrazy

### Reverse Proxy (Nginx)

```nginx
server {
    listen 80;
    server_name combo.example.com;
    
    location / {
        proxy_pass http://frontend:80;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
    
    location /api {
        proxy_pass http://backend:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
    }
}
```

### SSL/TLS

Użyj Let's Encrypt z Certbot:

```bash
docker run -it --rm \
  -v certbot-certs:/etc/letsencrypt \
  certbot/certbot certonly \
  --standalone -d combo.example.com
```

## Następne kroki

- [Przewodnik](guide.md) - Instalacja i konfiguracja
- [Architektura](architecture.md) - Struktura systemu

