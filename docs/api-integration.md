# Integracja z GOpos API

## Przegląd integracji

combo integruje się z systemem GOpos poprzez REST API, pobierając dane o sprzedaży, 
produktach i transakcjach w czasie rzeczywistym lub zgodnie z harmonogramem.

## Autoryzacja

### Klucz API

Aby uzyskać dostęp do API GOpos, potrzebujesz klucza API:

1. Zaloguj się do panelu administracyjnego GOpos
2. Przejdź do **Ustawienia → API**
3. Wygeneruj nowy klucz API
4. Skopiuj klucz do zmiennej środowiskowej `GOPOS_API_KEY`

!!! warning "Bezpieczeństwo klucza API"
    Klucz API jest wrażliwym danym. Przechowuj go bezpiecznie w zmiennych środowiskowych 
    i nigdy nie commituj do repozytorium.

### Nagłówki żądań

Wszystkie żądania do API GOpos wymagają nagłówka autoryzacji:

```http
Authorization: Bearer YOUR_API_KEY
Content-Type: application/json
```

## Endpointy API

### Pobieranie danych sprzedaży

**Endpoint:** `GET /api/v1/sales`

**Parametry zapytania:**

| Parametr | Typ | Wymagany | Opis |
|----------|-----|----------|------|
| `date_from` | string | Tak | Data początkowa (YYYY-MM-DD) |
| `date_to` | string | Tak | Data końcowa (YYYY-MM-DD) |
| `store_id` | integer | Nie | ID sklepu (filtrowanie) |
| `limit` | integer | Nie | Limit wyników (domyślnie 100) |
| `offset` | integer | Nie | Offset dla paginacji |

**Przykład żądania:**

```bash
curl -X GET "https://api.gopos.pl/api/v1/sales?date_from=2024-01-01&date_to=2024-01-31" \
  -H "Authorization: Bearer YOUR_API_KEY" \
  -H "Content-Type: application/json"
```

**Przykład odpowiedzi:**

```json
{
  "status": "success",
  "data": [
    {
      "id": 12345,
      "date": "2024-01-15T10:30:00Z",
      "store_id": 1,
      "store_name": "Sklep Główny",
      "total": 1250.50,
      "items": [
        {
          "product_id": 101,
          "product_name": "Produkt A",
          "quantity": 2,
          "price": 625.25
        }
      ]
    }
  ],
  "pagination": {
    "total": 150,
    "limit": 100,
    "offset": 0
  }
}
```

### Pobieranie listy produktów

**Endpoint:** `GET /api/v1/products`

**Przykład:**

```bash
curl -X GET "https://api.gopos.pl/api/v1/products" \
  -H "Authorization: Bearer YOUR_API_KEY"
```

### Pobieranie danych sklepu

**Endpoint:** `GET /api/v1/stores`

## Konfiguracja w combo

### Plik .env

```env
# GOpos API Configuration
GOPOS_API_URL=https://api.gopos.pl/api/v1
GOPOS_API_KEY=your_api_key_here
GOPOS_SYNC_INTERVAL=300  # sekundy (5 minut)
GOPOS_TIMEOUT=30         # timeout żądania w sekundach
```

### Konfiguracja w kodzie

Backend automatycznie używa zmiennych środowiskowych:

```python
import os
import requests

GOPOS_API_URL = os.getenv('GOPOS_API_URL')
GOPOS_API_KEY = os.getenv('GOPOS_API_KEY')

headers = {
    'Authorization': f'Bearer {GOPOS_API_KEY}',
    'Content-Type': 'application/json'
}

response = requests.get(
    f'{GOPOS_API_URL}/sales',
    headers=headers,
    params={'date_from': '2024-01-01', 'date_to': '2024-01-31'}
)
```

## Synchronizacja danych

### Automatyczna synchronizacja

combo automatycznie synchronizuje dane z GOpos w określonych interwałach:

```python
# Celery task
@celery_app.task
def sync_gopos_data():
    """Synchronizuje dane sprzedaży z GOpos API"""
    date_from = datetime.now() - timedelta(days=1)
    date_to = datetime.now()
    
    sales_data = fetch_sales_from_gopos(date_from, date_to)
    save_to_database(sales_data)
```

### Harmonogram synchronizacji

Konfiguracja w `celerybeat-schedule`:

```python
CELERY_BEAT_SCHEDULE = {
    'sync-gopos-every-5-minutes': {
        'task': 'tasks.sync_gopos_data',
        'schedule': 300.0,  # co 5 minut
    },
}
```

### Ręczna synchronizacja

Możesz również wywołać synchronizację ręcznie przez API:

```bash
curl -X POST "http://localhost:8000/api/sync" \
  -H "Authorization: Bearer YOUR_JWT_TOKEN"
```

## Obsługa błędów

### Retry mechanism

combo automatycznie ponawia nieudane żądania:

```python
from tenacity import retry, stop_after_attempt, wait_exponential

@retry(
    stop=stop_after_attempt(3),
    wait=wait_exponential(multiplier=1, min=4, max=10)
)
def fetch_from_gopos(url, headers, params):
    response = requests.get(url, headers=headers, params=params)
    response.raise_for_status()
    return response.json()
```

### Logowanie błędów

Wszystkie błędy są logowane:

```python
import logging

logger = logging.getLogger(__name__)

try:
    data = fetch_from_gopos(url, headers, params)
except requests.exceptions.RequestException as e:
    logger.error(f"Error fetching from GOpos API: {e}")
    # Handle error
```

## Rate limiting

GOpos API może mieć limity żądań. combo respektuje te limity:

```python
import time
from functools import wraps

def rate_limit(max_calls=100, period=60):
    """Decorator do ograniczania liczby wywołań API"""
    calls = []
    
    def decorator(func):
        @wraps(func)
        def wrapper(*args, **kwargs):
            now = time.time()
            calls[:] = [c for c in calls if c > now - period]
            
            if len(calls) >= max_calls:
                sleep_time = period - (now - calls[0])
                time.sleep(sleep_time)
            
            calls.append(time.time())
            return func(*args, **kwargs)
        return wrapper
    return decorator
```

## Testowanie integracji

### Test połączenia

```bash
# Sprawdź połączenie z API
curl -X GET "https://api.gopos.pl/api/v1/stores" \
  -H "Authorization: Bearer YOUR_API_KEY"
```

### Test w combo

```bash
# Uruchom test synchronizacji
docker-compose exec backend python -m pytest tests/test_gopos_integration.py
```

## Monitoring

### Logi synchronizacji

```bash
# Sprawdź logi synchronizacji
docker-compose logs backend | grep "sync"
```

### Metryki API

Backend udostępnia metryki dotyczące integracji:

```
GET /metrics/gopos
```

Zwraca:
- Liczba udanych synchronizacji
- Liczba błędów
- Średni czas odpowiedzi API
- Status ostatniej synchronizacji

## Najlepsze praktyki

!!! tip "Rekomendacje"
    - ✅ Używaj cache dla często pobieranych danych
    - ✅ Implementuj retry logic dla niestabilnych połączeń
    - ✅ Monitoruj limity API i rate limiting
    - ✅ Loguj wszystkie błędy dla łatwiejszego debugowania
    - ✅ Używaj paginacji dla dużych zbiorów danych

## Następne kroki

- [Dashboard](dashboard.md) - Zobacz jak dane są wyświetlane
- [Architektura](architecture.md) - Poznaj strukturę systemu

