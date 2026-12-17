\pset pager off

\echo '=== 1. Количество строк в каждой таблице (ожидается 10) ==='
SELECT table_name, row_count
FROM v_row_counts;

\echo ''
\echo '=== 2. Поиск по номеру телефона: организация, ИНН, адрес, сайт ==='
SELECT
    phone_e164,
    display_name,
    inn,
    ogrn,
    address_text,
    domain,
    license_number,
    phone_source_url,
    phone_verified_at
FROM v_phone_lookup
WHERE phone_e164 = '+78005555550';

\echo ''
\echo '=== 3. Тот же поиск напрямую через таблицы ==='
SELECT
    o.display_name,
    o.inn,
    o.ogrn,
    a.address_text,
    w.domain,
    p.phone_e164,
    p.short_code
FROM phones AS p
JOIN organizations AS o ON o.id = p.org_id
JOIN addresses AS a ON a.org_id = o.id
JOIN websites AS w ON w.org_id = o.id
WHERE p.phone_e164 = '+78007000611';

\echo ''
\echo '=== 4. Все официальные телефоны поддержки ==='
SELECT display_name, phone_raw, phone_e164, short_code, inn, domain
FROM v_org_cards
ORDER BY organization_id;

\echo ''
\echo '=== 5. Поиск по названию (полезно для RAG-инструмента) ==='
SELECT display_name, inn, phone_e164, domain
FROM v_phone_lookup
WHERE display_name ILIKE '%банк%'
ORDER BY display_name;

\echo ''
\echo '=== 6. Сроки действия лицензий операторов связи ==='
SELECT display_name, license_number, license_type, license_valid_until
FROM v_org_cards
WHERE license_valid_until IS NOT NULL
ORDER BY license_valid_until;

\echo ''
\echo '=== 7. Проверка: лицензий с истёкшим сроком нет ==='
SELECT count(*) AS expired_licenses
FROM v_org_cards
WHERE license_valid_until IS NOT NULL
  AND license_valid_until < DATE '2026-12-17';
