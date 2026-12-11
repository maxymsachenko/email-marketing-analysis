-- Email Marketing Analysis
-- Dialekt SQL: Google BigQuery (GoogleSQL)
-- Cel: analiza aktywności użytkowników i komunikacji e-mailowej.
-- Projekt edukacyjny z zakresu analizy danych.
-- Oryginalny zbiór danych nie jest obecnie dostępny.
-- project_id.dataset_name oznacza zastępczą ścieżkę do danych.

WITH


-- Obliczenie liczby kont według daty utworzenia, kraju oraz parametrów przypisanych do konta


  account_metrics AS (
    SELECT
      s.date,
      sp.country,
      a.send_interval,
      a.is_verified,
      a.is_unsubscribed,
      COUNT(a.id) AS account_cnt
    FROM `project_id.dataset_name.account` AS a
    JOIN `project_id.dataset_name.account_session` AS acs
      ON acs.account_id = a.id
    JOIN `project_id.dataset_name.session_params` AS sp
      ON acs.ga_session_id = sp.ga_session_id
    JOIN `project_id.dataset_name.session` AS s
      ON acs.ga_session_id = s.ga_session_id
    GROUP BY 1, 2, 3, 4, 5
  ),


  -- Obliczenie liczby wysłanych, otwartych i klikniętych wiadomości według daty wysłania oraz tych samych parametrów konta


  email_metrics AS (
    SELECT
    -- sent_date przechowuje liczbę dni od daty bazowej sesji. dlatego rzeczywista data wysłania wymaga dodania tego odstępu.
      date_add(s.date, INTERVAL es.sent_date day) AS date,
      sp.country,
      a.send_interval,
      a.is_verified,
      a.is_unsubscribed,
      -- DISTINCT zapobiega wielokrotnemu liczeniu tej samej wiadomości,jeżeli została otwarta lub kliknięta więcej niż raz.
      COUNT(DISTINCT es.id_message) AS sent_msg,
      COUNT(DISTINCT eo.id_message) AS open_msg,
      COUNT(DISTINCT ev.id_message) AS visit_msg
    FROM `project_id.dataset_name.email_sent` AS es
    LEFT JOIN `project_id.dataset_name.email_open` AS eo
      ON es.id_message = eo.id_message
    LEFT JOIN `project_id.dataset_name.email_visit` AS ev
      ON es.id_message = ev.id_message
    JOIN `project_id.dataset_name.account` AS a
      ON es.id_account = a.id
    JOIN `project_id.dataset_name.account_session` AS acs
      ON es.id_account = acs.account_id
    JOIN `project_id.dataset_name.session_params` AS sp
      ON acs.ga_session_id = sp.ga_session_id
    JOIN `project_id.dataset_name.session` AS s
      ON acs.ga_session_id = s.ga_session_id
    GROUP BY 1, 2, 3, 4, 5
  ),


  --Połączenie wskaźników kont i wiadomości w jeden zestaw.


  unified_metrics AS (
    SELECT
      date,
      country,
      send_interval,
      is_verified,
      is_unsubscribed,
      account_cnt,
      0 AS sent_msg,
      0 AS open_msg,
      0 AS visit_msg
    FROM account_metrics


    UNION ALL


    SELECT
      date,
      country,
      send_interval,
      is_verified,
      is_unsubscribed,
      0 AS account_cnt,
      sent_msg,
      open_msg,
      visit_msg
    FROM email_metrics
  ),


  -- Ponowne grupowanie łączy wiersze dotyczące tej samej daty, kraju i parametrów konta po wykonaniu UNION ALL.


  metrics_with_country_totals AS (
    SELECT
      date,
      country,
      send_interval,
      is_verified,
      is_unsubscribed,
      sum(account_cnt) AS account_cnt,
      sum(sent_msg) AS sent_msg,
      sum(open_msg) AS open_msg,
      sum(visit_msg) AS visit_msg,
      -- Funkcje okna sumują wyniki kraju ze wszystkich dat i wszystkich segmentów
      sum(sum(account_cnt))
        OVER (PARTITION BY country) AS total_country_account_cnt,
      sum(sum(sent_msg)) OVER (PARTITION BY country) AS total_country_sent_cnt
    FROM unified_metrics
    GROUP BY 1, 2, 3, 4, 5
  ),


  -- Utworzenie dwóch niezależnych rankingów krajów na podstawie wcześniej obliczonych sum krajowych.


  final AS (
    SELECT
      *,
      DENSE_RANK()
        OVER (ORDER BY total_country_account_cnt DESC)
        AS rank_total_country_account_cnt,
      DENSE_RANK()
        OVER (ORDER BY total_country_sent_cnt DESC)
        AS rank_total_country_sent_cnt
    FROM metrics_with_country_totals
  )


SELECT
  date,
  country,
  send_interval,
  is_verified,
  is_unsubscribed,
  account_cnt,
  sent_msg,
  open_msg,
  visit_msg,
  total_country_account_cnt,
  total_country_sent_cnt,
  rank_total_country_account_cnt,
  rank_total_country_sent_cnt
FROM final
-- Pozostawienie krajów należących do pierwszej dziesiątki przynajmniej jednego z dwóch rankingów.
WHERE rank_total_country_account_cnt <= 10
OR rank_total_country_sent_cnt <= 10

