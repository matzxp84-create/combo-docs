# Architektura systemu

## Przegląd architektury

combo wykorzystuje architekturę mikroserwisową opartą na kontenerach Docker, 
co zapewnia elastyczność, skalowalność i łatwość wdrożenia.

## Diagram architektury

```mermaid
graph TB
    subgraph "External"
        GOpos[GOpos API]
        Browser[Przeglądarka]
    end
    
    subgraph "Docker Network"
        subgraph "Frontend Container"
            Frontend[Dashboard Frontend<br/>React/Vue]
        end
        
        subgraph "Backend Container"
            API[Backend API<br/>Python/FastAPI]
            Scheduler[Task Scheduler<br/>Celery]
        end
        
        subgraph "Database Container"
            DB[(PostgreSQL<br/>Database)]
        end
        
        subgraph "Cache Container"
            Redis[(Redis<br/>Cache)]
        end
    end
    
    GOpos -->|HTTPS API| API
    API -->|Store| DB
    API -->|Cache| Redis
    Scheduler -->|Sync| API
    API -->|REST API| Frontend
    Frontend -->|Display| Browser
    Frontend -->|Query| API
```

## Komponenty systemu

### Frontend Dashboard

**Technologie:**
- React/Vue.js
- Chart.js / D3.js (wykresy)
- Material-UI / Tailwind CSS (stylowanie)

**Funkcje:**
- Wyświetlanie danych sprzedażowych
- Interaktywne wykresy i tabele
- Filtrowanie i sortowanie
- Eksport raportów

**Port:** `8080`

### Backend API

**Technologie:**
- Python 3.11+
- FastAPI (framework webowy)
- SQLAlchemy (ORM)
- Pydantic (walidacja danych)

**Funkcje:**
- Endpointy REST API
- Integracja z GOpos API
- Przetwarzanie danych
- Zarządzanie sesjami użytkowników

**Port:** `8000` (wewnętrzny)

### Task Scheduler

**Technologie:**
- Celery (task queue)
- Redis (broker)

**Funkcje:**
- Automatyczna synchronizacja z GOpos
- Zaplanowane zadania (raporty, backup)
- Przetwarzanie asynchroniczne

### Database

**Technologie:**
- PostgreSQL 15+

**Struktura:**
- Tabele sprzedaży
- Tabele produktów
- Tabele użytkowników
- Tabele konfiguracji

**Port:** `5432` (wewnętrzny)

### Cache

**Technologie:**
- Redis 7+

**Funkcje:**
- Cache zapytań API
- Sesje użytkowników
- Temporary data storage

**Port:** `6379` (wewnętrzny)

## Przepływ danych

### 1. Synchronizacja z GOpos

```mermaid
sequenceDiagram
    participant Scheduler
    participant API
    participant GOpos
    participant DB
    
    Scheduler->>API: Trigger sync
    API->>GOpos: GET /sales?date=2024-01-01
    GOpos-->>API: JSON Response
    API->>API: Validate & Transform
    API->>DB: INSERT/UPDATE sales
    API->>Redis: Cache results
```

### 2. Wyświetlanie dashboardu

```mermaid
sequenceDiagram
    participant Browser
    participant Frontend
    participant API
    participant Redis
    participant DB
    
    Browser->>Frontend: Load dashboard
    Frontend->>API: GET /api/sales
    API->>Redis: Check cache
    alt Cache hit
        Redis-->>API: Cached data
    else Cache miss
        API->>DB: Query sales
        DB-->>API: Results
        API->>Redis: Store cache
    end
    API-->>Frontend: JSON data
    Frontend->>Frontend: Render charts
    Frontend-->>Browser: Display dashboard
```

## Struktura plików

```
combo/
├── docker-compose.yml          # Konfiguracja Docker
├── .env                        # Zmienne środowiskowe
├── backend/
│   ├── app/
│   │   ├── api/               # Endpointy API
│   │   ├── models/            # Modele bazy danych
│   │   ├── services/          # Logika biznesowa
│   │   └── tasks/             # Zadania Celery
│   ├── requirements.txt
│   └── Dockerfile
├── frontend/
│   ├── src/
│   │   ├── components/        # Komponenty React/Vue
│   │   ├── views/            # Widoki dashboardu
│   │   └── services/         # API clients
│   ├── package.json
│   └── Dockerfile
└── database/
    └── migrations/            # Migracje bazy danych
```

## Bezpieczeństwo

### Warstwy bezpieczeństwa

1. **Network isolation** - Kontenery w izolowanej sieci Docker
2. **API authentication** - JWT tokens dla API
3. **HTTPS** - Szyfrowanie komunikacji
4. **Input validation** - Walidacja wszystkich danych wejściowych
5. **SQL injection protection** - ORM z parametrized queries

### Zmienne środowiskowe

Wszystkie wrażliwe dane przechowywane są w zmiennych środowiskowych:

```env
SECRET_KEY=your-secret-key-here
DATABASE_PASSWORD=secure-password
GOPOS_API_KEY=api-key-from-gopos
```

## Skalowanie

### Poziome skalowanie

Możesz uruchomić wiele instancji backendu:

```yaml
services:
  backend:
    deploy:
      replicas: 3
```

### Load balancing

Nginx jako reverse proxy przed frontendem:

```yaml
services:
  nginx:
    image: nginx:alpine
    ports:
      - "80:80"
    depends_on:
      - frontend
```

## Monitoring

### Logi

Wszystkie serwisy logują do stdout/stderr:

```bash
docker-compose logs -f backend
```

### Metryki

Backend udostępnia endpoint z metrykami:

```
GET /metrics
```

## Następne kroki

- [Integracja API](api-integration.md) - Szczegóły połączenia z GOpos
- [Dashboard](dashboard.md) - Funkcjonalności interfejsu użytkownika

