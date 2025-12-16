# Przewodnik instalacji

## Wymagania wstępne

Przed rozpoczęciem instalacji upewnij się, że masz zainstalowane:

- Docker Engine 20.10 lub nowszy
- Docker Compose 2.0 lub nowszy
- Git (opcjonalnie, do klonowania repozytorium)

!!! warning "Wymagania systemowe"
    Minimalne wymagania:
    - 2 GB RAM
    - 10 GB wolnego miejsca na dysku
    - Połączenie internetowe (do pobierania obrazów Docker)

## Instalacja

### Krok 1: Pobierz projekt

```bash
git clone https://github.com/yourusername/combo-docs.git
cd combo-docs
```

### Krok 2: Skonfiguruj zmienne środowiskowe

Utwórz plik `.env` na podstawie `.env.example`:

```bash
cp .env.example .env
```

Edytuj plik `.env` i ustaw:

```env
GOPOS_API_URL=https://api.gopos.example.com
GOPOS_API_KEY=your_api_key_here
DATABASE_URL=postgresql://user:password@db:5432/combo
SECRET_KEY=your_secret_key_here
```

!!! danger "Bezpieczeństwo"
    Nigdy nie commituj pliku `.env` do repozytorium! Zawiera on wrażliwe dane dostępowe.

### Krok 3: Uruchom aplikację

```bash
docker-compose up -d
```

To polecenie:
- Pobierze wymagane obrazy Docker
- Utworzy kontenery dla wszystkich serwisów
- Skonfiguruje sieć i wolumeny
- Uruchomi aplikację w tle

### Krok 4: Sprawdź status

```bash
docker-compose ps
```

Powinieneś zobaczyć wszystkie kontenery w stanie `Up`:

| Name | Status | Ports |
|------|--------|-------|
| combo-backend | Up | 8000/tcp |
| combo-frontend | Up | 0.0.0.0:8080->80/tcp |
| combo-db | Up | 5432/tcp |

## Konfiguracja

### Połączenie z GOpos API

W pliku `.env` ustaw:

```env
GOPOS_API_URL=https://twoj-serwer.gopos.pl/api/v1
GOPOS_API_KEY=twoj_klucz_api
GOPOS_SYNC_INTERVAL=300  # sekundy (5 minut)
```

### Konfiguracja bazy danych

```env
POSTGRES_DB=combo
POSTGRES_USER=combo_user
POSTGRES_PASSWORD=bezpieczne_haslo
```

### Porty aplikacji

Domyślnie aplikacja używa następujących portów:

- **8080** - Frontend dashboard
- **8000** - Backend API
- **5432** - PostgreSQL (tylko wewnętrznie)

Możesz zmienić porty w pliku `docker-compose.yml`:

```yaml
ports:
  - "8080:80"  # Zmień 8080 na inny port
```

## Pierwsze uruchomienie

1. **Otwórz przeglądarkę** i przejdź do `http://localhost:8080`

2. **Zaloguj się** używając domyślnych danych:
    - Login: `admin`
    - Hasło: `admin123` (zmień po pierwszym logowaniu!)

3. **Skonfiguruj połączenie** z GOpos API w ustawieniach

4. **Poczekaj na pierwszą synchronizację** danych (może potrwać kilka minut)

## Rozwiązywanie problemów

### Kontenery nie startują

```bash
# Sprawdź logi
docker-compose logs

# Sprawdź szczegółowe logi konkretnego serwisu
docker-compose logs backend
```

### Problem z połączeniem do API

!!! tip "Diagnostyka"
    1. Sprawdź, czy URL API jest poprawny
    2. Zweryfikuj klucz API w systemie GOpos
    3. Sprawdź logi: `docker-compose logs backend`

### Baza danych nie łączy się

```bash
# Sprawdź status kontenera bazy danych
docker-compose ps db

# Sprawdź logi
docker-compose logs db
```

## Aktualizacja

Aby zaktualizować aplikację do najnowszej wersji:

```bash
# Zatrzymaj kontenery
docker-compose down

# Pobierz najnowsze zmiany
git pull

# Zbuduj ponownie obrazy
docker-compose build --no-cache

# Uruchom ponownie
docker-compose up -d
```

## Następne kroki

- Przejdź do [Architektura](architecture.md), aby poznać strukturę systemu
- Przeczytaj [Integracja API](api-integration.md), aby skonfigurować połączenie z GOpos
- Zobacz [Dashboard](dashboard.md), aby poznać funkcjonalności panelu
