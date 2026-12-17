BEGIN;

DROP VIEW IF EXISTS v_phone_lookup;
DROP VIEW IF EXISTS v_org_cards;
DROP VIEW IF EXISTS v_row_counts;
DROP TABLE IF EXISTS phones, licenses, websites, addresses, sources, organizations CASCADE;

CREATE TABLE organizations (
    id                  bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    slug                text        NOT NULL UNIQUE,
    display_name        text        NOT NULL,
    short_name          text        NOT NULL,
    full_name           text        NOT NULL,
    kind                text        NOT NULL CHECK (kind IN ('bank', 'telecom_operator')),
    inn                 text        NOT NULL UNIQUE CHECK (inn ~ '^[0-9]{10}$'),
    ogrn                text        NOT NULL UNIQUE CHECK (ogrn ~ '^[0-9]{13}$'),
    status              text        NOT NULL,
    registry_name       text        NOT NULL,
    registry_url        text        NOT NULL UNIQUE,
    registry_checked_at date        NOT NULL,
    CONSTRAINT organizations_slug_not_blank CHECK (btrim(slug) <> '')
);

CREATE TABLE sources (
    id           bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    org_id       bigint  NOT NULL UNIQUE REFERENCES organizations(id) ON DELETE CASCADE,
    url          text    NOT NULL UNIQUE,
    title        text    NOT NULL,
    source_type  text    NOT NULL CHECK (source_type IN (
                    'official_contacts_page',
                    'official_help_page',
                    'official_feedback_page',
                    'official_article'
                )),
    retrieved_at date    NOT NULL
);

CREATE TABLE addresses (
    id           bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    org_id       bigint  NOT NULL UNIQUE REFERENCES organizations(id) ON DELETE CASCADE,
    postal_code  text    NOT NULL CHECK (postal_code ~ '^[0-9]{6}$'),
    country      text    NOT NULL DEFAULT 'Россия',
    region       text    NOT NULL,
    city         text    NOT NULL,
    address_text text    NOT NULL,
    address_kind text    NOT NULL DEFAULT 'legal' CHECK (address_kind IN ('legal', 'actual')),
    source_url   text    NOT NULL,
    retrieved_at date    NOT NULL
);

CREATE TABLE websites (
    id                bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    org_id            bigint  NOT NULL UNIQUE REFERENCES organizations(id) ON DELETE CASCADE,
    domain            text    NOT NULL UNIQUE,
    url               text    NOT NULL UNIQUE,
    is_official       boolean NOT NULL DEFAULT true,
    verification_note text    NOT NULL,
    source_url        text    NOT NULL,
    retrieved_at      date    NOT NULL
);

CREATE TABLE licenses (
    id            bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    org_id        bigint  NOT NULL UNIQUE REFERENCES organizations(id) ON DELETE CASCADE,
    license_number text   NOT NULL UNIQUE,
    license_type  text    NOT NULL,
    authority     text    NOT NULL,
    issued_at     date    NOT NULL,
    valid_until   date,
    status        text    NOT NULL,
    territory     text,
    source_url    text    NOT NULL,
    retrieved_at  date    NOT NULL,
    CONSTRAINT licenses_dates_ok CHECK (valid_until IS NULL OR valid_until >= issued_at)
);

CREATE TABLE phones (
    id           bigint GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    org_id       bigint  NOT NULL UNIQUE REFERENCES organizations(id) ON DELETE CASCADE,
    phone_raw    text    NOT NULL,
    phone_e164   text    NOT NULL CHECK (phone_e164 ~ '^\+7[0-9]{10}$'),
    short_code   text    CHECK (short_code IS NULL OR short_code ~ '^[0-9]{3,5}$'),
    role         text    NOT NULL DEFAULT 'customer_support',
    notes        text,
    source_id    bigint  NOT NULL REFERENCES sources(id) ON DELETE RESTRICT,
    retrieved_at date    NOT NULL
);

CREATE INDEX idx_phones_phone_e164 ON phones (phone_e164);
CREATE INDEX idx_organizations_inn ON organizations (inn);
CREATE INDEX idx_organizations_ogrn ON organizations (ogrn);

COMMENT ON TABLE organizations IS 'Карточки организаций. В демо-наборе 10 организаций: 6 банков и 4 оператора связи.';
COMMENT ON TABLE sources IS 'Официальные страницы, подтверждающие основной телефон поддержки.';
COMMENT ON TABLE addresses IS 'Юридические адреса из реестров Банка России и Роскомнадзора.';
COMMENT ON TABLE websites IS 'Основные официальные сайты. Для банков источник — карточка Банка России; для операторов связи домен сверен с доменом официальной почты в реестре Роскомнадзора.';
COMMENT ON TABLE licenses IS 'По одной действующей лицензии на организацию для демонстрации. Для операторов связи это не исчерпывающий перечень лицензий.';
COMMENT ON TABLE phones IS 'Один основной официальный телефон поддержки на организацию. В продуктовой схеме телефоны должны быть many-to-many.';
COMMENT ON COLUMN phones.short_code IS 'Короткий номер для абонентов соответствующей сети, если он подтверждён официальным источником.';

CREATE VIEW v_org_cards AS
SELECT
    o.id                    AS organization_id,
    o.slug,
    o.display_name,
    o.short_name,
    o.full_name,
    o.kind,
    o.inn,
    o.ogrn,
    o.status                AS organization_status,
    o.registry_name,
    o.registry_url,
    o.registry_checked_at,
    a.postal_code,
    a.country,
    a.region,
    a.city,
    a.address_text,
    a.address_kind,
    w.domain,
    w.url                   AS website_url,
    w.is_official,
    w.verification_note     AS website_verification_note,
    p.phone_raw,
    p.phone_e164,
    p.short_code,
    p.role                  AS phone_role,
    p.notes                 AS phone_notes,
    s.url                   AS phone_source_url,
    s.title                 AS phone_source_title,
    s.retrieved_at          AS phone_verified_at,
    l.license_number,
    l.license_type,
    l.authority             AS license_authority,
    l.issued_at             AS license_issued_at,
    l.valid_until           AS license_valid_until,
    l.status                AS license_status,
    l.territory             AS license_territory,
    l.source_url            AS license_source_url
FROM organizations AS o
LEFT JOIN addresses  AS a ON a.org_id = o.id
LEFT JOIN websites   AS w ON w.org_id = o.id
LEFT JOIN phones     AS p ON p.org_id = o.id
LEFT JOIN sources    AS s ON s.id = p.source_id
LEFT JOIN licenses   AS l ON l.org_id = o.id;

CREATE VIEW v_phone_lookup AS
SELECT
    phone_e164,
    phone_raw,
    short_code,
    phone_role,
    phone_notes,
    display_name,
    short_name,
    full_name,
    kind,
    inn,
    ogrn,
    address_text,
    domain,
    website_url,
    license_number,
    license_type,
    license_status,
    phone_source_url,
    phone_source_title,
    phone_verified_at
FROM v_org_cards;

CREATE VIEW v_row_counts AS
SELECT table_name, row_count
FROM (
    SELECT 1 AS ord, 'organizations' AS table_name, count(*)::bigint AS row_count FROM organizations
    UNION ALL
    SELECT 2, 'sources',   count(*)::bigint FROM sources
    UNION ALL
    SELECT 3, 'addresses', count(*)::bigint FROM addresses
    UNION ALL
    SELECT 4, 'websites',  count(*)::bigint FROM websites
    UNION ALL
    SELECT 5, 'licenses',  count(*)::bigint FROM licenses
    UNION ALL
    SELECT 6, 'phones',    count(*)::bigint FROM phones
) AS counts
ORDER BY ord;

COMMIT;
