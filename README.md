# Email Marketing Analysis - SQL

## Opis projektu

Projekt edukacyjny z zakresu analizy aktywności użytkowników oraz komunikacji e-mailowej z wykorzystaniem SQL i Google BigQuery.

Celem projektu jest przygotowanie zagregowanych danych na potrzeby raportowania marketingowego oraz porównania aktywności użytkowników w poszczególnych krajach.

## Zakres analizy

- Integracja danych z kilku tabel źródłowych.
- Obliczanie liczby kont użytkowników.
- Analiza liczby wysłanych, otwartych i klikniętych wiadomości.
- Segmentacja danych według kraju, daty i parametrów konta.
- Tworzenie rankingów krajów według liczby kont i wysłanych wiadomości.
- Przygotowanie danych na potrzeby dashboardu w Looker Studio.

## Technologie

- SQL (GoogleSQL)
- Google BigQuery
- Looker Studio

## Zastosowane techniki SQL

- Common Table Expressions (CTE)
- INNER JOIN i LEFT JOIN
- UNION ALL
- Funkcje agregujące
- Funkcje okna (PARTITION BY, DENSE_RANK)
- Operacje na datach
- Grupowanie i filtrowanie danych

## Kod źródłowy

[Zapytanie SQL](email_analysis.sql)

Kod zawiera komentarze opisujące kolejne etapy przetwarzania danych.

## Ograniczenia

W ramach projektu przygotowano również dashboard w Looker Studio. Ze względu na brak aktualnego dostępu do źródłowego zbioru danych dashboard nie jest obecnie dostępny do prezentacji.

W kodzie zastosowano zastępcze identyfikatory projektu i zbioru danych. Ponowne wykonanie zapytania wymaga dostępu do odpowiednich tabel źródłowych.
