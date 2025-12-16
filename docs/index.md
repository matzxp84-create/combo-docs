# combo - Dashboard Sprzedaży GOpos

!!! info "O projekcie"
    **combo** to aplikacja webowa oparta na Docker, która integruje się z systemem GOpos poprzez API, 
    pobiera dane o sprzedaży i prezentuje je w formie interaktywnego dashboardu w przeglądarce.

## 🚀 Szybki start

=== "Docker Compose"

    ```bash
    docker-compose up -d
    ```

=== "Docker CLI"

    ```bash
    docker run -d -p 8080:8080 combo:latest
    ```

## ✨ Główne funkcje

- 📊 **Dashboard sprzedaży** - Wizualizacja danych sprzedażowych w czasie rzeczywistym
- 🔌 **Integracja GOpos API** - Automatyczne pobieranie danych z systemu GOpos
- 🐳 **Docker** - Gotowa do wdrożenia konteneryzowana aplikacja
- 📈 **Raporty** - Generowanie zestawień sprzedaży w różnych formatach
- 🔄 **Synchronizacja** - Automatyczna aktualizacja danych co określony interwał

## 📚 Dokumentacja

- [**Wprowadzenie**](introduction.md) - Poznaj projekt combo
- [**Przewodnik**](guide.md) - Instalacja i konfiguracja
- [**Architektura**](architecture.md) - Struktura systemu i komponenty
- [**Integracja API**](api-integration.md) - Połączenie z GOpos API
- [**Dashboard**](dashboard.md) - Funkcjonalności panelu użytkownika
- [**Docker**](docker.md) - Konfiguracja i wdrażanie kontenerów

## 🛠️ Wymagania

- Docker Engine 20.10+
- Docker Compose 2.0+
- Dostęp do API systemu GOpos
- Przeglądarka internetowa (Chrome, Firefox, Edge)

## 📞 Wsparcie

Masz pytania? Sprawdź [przewodnik](guide.md) lub [dokumentację API](api-integration.md).
