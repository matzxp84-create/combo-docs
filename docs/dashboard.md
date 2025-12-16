# Dashboard - Panel użytkownika

## Przegląd dashboardu

Dashboard combo to interaktywny panel, który prezentuje dane sprzedażowe z systemu GOpos 
w formie wykresów, tabel i statystyk. Dostępny jest przez przeglądarkę internetową na porcie `8080`.

## Dostęp do dashboardu

1. Uruchom aplikację: `docker-compose up -d`
2. Otwórz przeglądarkę: `http://localhost:8080`
3. Zaloguj się używając swoich danych

## Główne sekcje

### 📊 Przegląd sprzedaży

Główny widok dashboardu pokazuje kluczowe metryki:

- **Dzienna sprzedaż** - Całkowita wartość sprzedaży dzisiaj
- **Miesięczna sprzedaż** - Suma sprzedaży w bieżącym miesiącu
- **Liczba transakcji** - Ilość zrealizowanych transakcji
- **Średnia wartość transakcji** - Średnia wartość pojedynczej transakcji

### 📈 Wykresy sprzedaży

#### Wykres liniowy - Trendy czasowe

```javascript
// Przykład danych dla wykresu
{
  labels: ['Pon', 'Wt', 'Śr', 'Czw', 'Pt', 'Sob', 'Nie'],
  datasets: [{
    label: 'Sprzedaż (PLN)',
    data: [1250, 1890, 2100, 1750, 2300, 1950, 1650],
    borderColor: 'rgb(75, 192, 192)',
    tension: 0.1
  }]
}
```

#### Wykres kołowy - Podział kategorii

Pokazuje rozkład sprzedaży według kategorii produktów.

#### Wykres słupkowy - Porównanie sklepów

Porównuje wyniki sprzedaży między różnymi sklepami.

### 📋 Tabela transakcji

Interaktywna tabela z wszystkimi transakcjami:

| Data | Sklep | Wartość | Produkty | Status |
|------|-------|---------|----------|--------|
| 2024-01-15 10:30 | Sklep Główny | 1,250.50 PLN | 5 | ✅ Zakończona |
| 2024-01-15 11:15 | Sklep 2 | 890.25 PLN | 3 | ✅ Zakończona |
| 2024-01-15 12:00 | Sklep Główny | 2,100.00 PLN | 8 | ✅ Zakończona |

**Funkcje tabeli:**
- ✅ Sortowanie po kolumnach
- ✅ Filtrowanie po dacie, sklepie, wartości
- ✅ Eksport do CSV/Excel
- ✅ Paginacja

### 🔍 Filtry i wyszukiwanie

#### Filtry daty

- **Dzisiaj** - Dane z dzisiejszego dnia
- **Wczoraj** - Dane z wczoraj
- **Ostatnie 7 dni** - Dane z ostatniego tygodnia
- **Ostatnie 30 dni** - Dane z ostatniego miesiąca
- **Niestandardowy zakres** - Wybierz własny zakres dat

#### Filtry sklepu

- Wybór konkretnego sklepu
- Wszystkie sklepy (domyślnie)
- Grupowanie po regionach

#### Wyszukiwanie

Wyszukiwanie w transakcjach po:
- Numerze transakcji
- Nazwie produktu
- Kliencie

## Eksport danych

### Eksport do PDF

Kliknij przycisk **"Eksportuj PDF"** aby wygenerować raport:

```javascript
// Przykład funkcji eksportu
function exportToPDF() {
  const reportData = {
    dateRange: selectedDateRange,
    stores: selectedStores,
    sales: filteredSalesData
  };
  
  generatePDFReport(reportData);
}
```

### Eksport do Excel

Eksportuj dane do pliku Excel (.xlsx):

- Wszystkie transakcje z wybranego zakresu
- Wykresy jako obrazy
- Podsumowania i statystyki

### Eksport do CSV

Szybki eksport danych do CSV dla dalszej analizy w Excel lub innych narzędziach.

## Widoki dashboardu

### Widok domyślny

Standardowy widok z wszystkimi sekcjami:
- Metryki na górze
- Wykresy w środku
- Tabela transakcji na dole

### Widok kompaktowy

Uproszczony widok dla mniejszych ekranów:
- Tylko kluczowe metryki
- Jeden główny wykres
- Uproszczona tabela

### Widok pełnoekranowy

Pełnoekranowy widok wykresów dla prezentacji:
- Większe wykresy
- Ukryte menu nawigacyjne
- Tryb prezentacji

## Aktualizacje w czasie rzeczywistym

Dashboard automatycznie odświeża dane:

- **Auto-refresh** - Co 30 sekund (domyślnie)
- **Manual refresh** - Przycisk odświeżania
- **WebSocket** - Aktualizacje w czasie rzeczywistym (opcjonalnie)

```javascript
// Auto-refresh implementation
setInterval(() => {
  fetchSalesData()
    .then(data => updateDashboard(data))
    .catch(error => console.error('Error refreshing:', error));
}, 30000); // 30 seconds
```

## Responsywność

Dashboard jest w pełni responsywny i działa na:

- 💻 **Desktop** - Pełna funkcjonalność
- 📱 **Tablet** - Zoptymalizowany układ
- 📱 **Mobile** - Uproszczony widok

### Breakpoints

```css
/* Mobile */
@media (max-width: 768px) {
  .dashboard-grid {
    grid-template-columns: 1fr;
  }
}

/* Tablet */
@media (min-width: 769px) and (max-width: 1024px) {
  .dashboard-grid {
    grid-template-columns: repeat(2, 1fr);
  }
}

/* Desktop */
@media (min-width: 1025px) {
  .dashboard-grid {
    grid-template-columns: repeat(3, 1fr);
  }
}
```

## Personalizacja

### Układ dashboardu

Użytkownicy mogą dostosować układ:
- Przeciąganie i upuszczanie sekcji
- Ukrywanie/pokazywanie sekcji
- Zmiana rozmiaru wykresów

### Kolory i motywy

- **Jasny motyw** - Domyślny
- **Ciemny motyw** - Dla pracy wieczorami
- **Niestandardowe kolory** - Dostosuj kolory wykresów

### Zapisywanie widoków

Zapisz ulubione widoki i filtry:
- "Raport dzienny"
- "Analiza miesięczna"
- "Porównanie sklepów"

## Powiadomienia

Dashboard może wyświetlać powiadomienia o:

- ⚠️ **Nowych transakcjach** - Gdy pojawi się nowa transakcja
- 📊 **Progach sprzedaży** - Gdy osiągnięto cel sprzedażowy
- 🔔 **Błędach synchronizacji** - Gdy wystąpi problem z API

## Skróty klawiszowe

| Skrót | Akcja |
|-------|-------|
| `Ctrl + R` | Odśwież dane |
| `Ctrl + E` | Eksportuj PDF |
| `Ctrl + F` | Otwórz wyszukiwanie |
| `Esc` | Zamknij menu/filtry |
| `←` / `→` | Nawigacja między wykresami |

## Następne kroki

- [Przewodnik](guide.md) - Instalacja i konfiguracja
- [API Integration](api-integration.md) - Szczegóły integracji z GOpos

