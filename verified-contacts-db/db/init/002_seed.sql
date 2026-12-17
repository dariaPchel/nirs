BEGIN;

TRUNCATE TABLE phones, licenses, websites, addresses, sources, organizations
    RESTART IDENTITY CASCADE;

INSERT INTO organizations
    (slug, display_name, short_name, full_name, kind, inn, ogrn, status,
     registry_name, registry_url, registry_checked_at)
VALUES
    ('sber', 'Сбербанк', 'ПАО Сбербанк',
     'Публичное акционерное общество «Сбербанк России»', 'bank',
     '7707083893', '1027700132195', 'действует', 'Банк России',
     'https://cbr.ru/finorg/foinfo/?ogrn=1027700132195', DATE '2026-12-17'),

    ('vtb', 'ВТБ', 'Банк ВТБ (ПАО)',
     'Банк ВТБ (публичное акционерное общество)', 'bank',
     '7702070139', '1027739609391', 'действует', 'Банк России',
     'https://cbr.ru/finorg/foinfo/?ogrn=1027739609391', DATE '2026-12-17'),

    ('tbank', 'Т-Банк', 'АО «ТБанк»',
     'Акционерное общество «ТБанк»', 'bank',
     '7710140679', '1027739642281', 'действует', 'Банк России',
     'https://cbr.ru/finorg/foinfo/?ogrn=1027739642281', DATE '2026-12-17'),

    ('alfa', 'Альфа-Банк', 'АО «Альфа-Банк»',
     'Акционерное общество «Альфа-Банк»', 'bank',
     '7728168971', '1027700067328', 'действует', 'Банк России',
     'https://cbr.ru/finorg/foinfo/?ogrn=1027700067328', DATE '2026-12-17'),

    ('gpb', 'Газпромбанк', 'Банк ГПБ (АО)',
     '«Газпромбанк» (Акционерное общество)', 'bank',
     '7744001497', '1027700167110', 'действует', 'Банк России',
     'https://cbr.ru/finorg/foinfo/?ogrn=1027700167110', DATE '2026-12-17'),

    ('rshb', 'Россельхозбанк', 'АО «Россельхозбанк»',
     'Акционерное общество «Российский Сельскохозяйственный банк»', 'bank',
     '7725114488', '1027700342890', 'действует', 'Банк России',
     'https://cbr.ru/finorg/foinfo/?ogrn=1027700342890', DATE '2026-12-17'),

    ('mts', 'МТС', 'ПАО «МТС»',
     'Публичное акционерное общество «Мобильные ТелеСистемы»', 'telecom_operator',
     '7740000076', '1027700149124', 'действует', 'Роскомнадзор',
     'https://rkn.gov.ru/activity/connection/register/license/p25900/?id=%D0%9B030-00114-77%2F00054801',
     DATE '2026-12-17'),

    ('megafon', 'МегаФон', 'ПАО «МегаФон»',
     'Публичное акционерное общество «МегаФон»', 'telecom_operator',
     '7812014560', '1027809169585', 'действует', 'Роскомнадзор',
     'https://rkn.gov.ru/activity/connection/register/license/p25500/?id=%D0%9B030-00114-77%2F00064027',
     DATE '2026-12-17'),

    ('beeline', 'Билайн', 'ПАО «ВымпелКом»',
     'Публичное акционерное общество «Вымпел-Коммуникации»', 'telecom_operator',
     '7713076301', '1027700166636', 'действует', 'Роскомнадзор',
     'https://rkn.gov.ru/activity/connection/register/license/p25200/?id=%D0%9B030-00114-77%2F00077638',
     DATE '2026-12-17'),

    ('t2', 'T2', 'ООО «Т2 Мобайл»',
     'Общество с ограниченной ответственностью «Т2 Мобайл»', 'telecom_operator',
     '7743895280', '1137746610088', 'действует', 'Роскомнадзор',
     'https://rkn.gov.ru/activity/connection/register/license/p20600/?id=%D0%9B030-00114-77%2F00066177',
     DATE '2026-12-17');

INSERT INTO sources (org_id, url, title, source_type, retrieved_at)
SELECT o.id, v.url, v.title, v.source_type, DATE '2026-12-17'
FROM (VALUES
    ('sber', 'https://www.sberbank.ru/ru/person/contacts',
     'Официальные контакты ПАО Сбербанк', 'official_contacts_page'),
    ('vtb', 'https://www.vtb.ru/about/contacts/',
     'Официальные контакты Банка ВТБ', 'official_contacts_page'),
    ('tbank', 'https://www.tbank.ru/contacts/',
     'Официальные контакты Т-Банка', 'official_contacts_page'),
    ('alfa', 'https://click.alfabank.ru/cs/groups/public/documents/document/alfa_help07_01.html',
     'Контактная информация — справка «Альфа-Клик»', 'official_help_page'),
    ('gpb', 'https://www.gazprombank.ru/feedback/',
     'Обращение в банк: горячая линия Газпромбанка', 'official_feedback_page'),
    ('rshb', 'https://www.rshb.ru/about/contacts',
     'Контакты и реквизиты АО «Россельхозбанк»', 'official_contacts_page'),
    ('mts', 'https://support.mts.ru/mts_mobilnaya_svyaz/vosstanovlenie-i-zamena-sim-karti/chto-delat-esli-poteryalas-sim-karta',
     'Служба поддержки МТС: что делать, если потерялась SIM-карта', 'official_help_page'),
    ('megafon', 'https://moscow.megafon.ru/help/contacts/',
     'Контакты поддержки МегаФон (Москва)', 'official_contacts_page'),
    ('beeline', 'https://moskva.beeline.ru/customers/support/mobile/mobilniy-internet/nashi-kontakty/',
     'Наши контакты Билайн (Москва)', 'official_contacts_page'),
    ('t2', 'https://yar.t2.ru/journal/article/how-to-call-tele2-from-mts',
     'Как позвонить оператору T2 с МТС', 'official_article')
) AS v(slug, url, title, source_type)
JOIN organizations AS o ON o.slug = v.slug;

INSERT INTO addresses
    (org_id, postal_code, region, city, address_text, address_kind, source_url, retrieved_at)
SELECT o.id, v.postal_code, v.region, v.city, v.address_text,
       'legal', o.registry_url, DATE '2026-12-17'
FROM (VALUES
    ('sber',    '117312', 'Москва', 'Москва',
     'г. Москва, ул. Вавилова, д. 19'),
    ('vtb',     '191144', 'Санкт-Петербург', 'Санкт-Петербург',
     'г. Санкт-Петербург, пер. Дегтярный, д. 11, литер А'),
    ('tbank',   '127287', 'Москва', 'Москва',
     'г. Москва, ул. 2-я Хуторская, д. 38А, стр. 26'),
    ('alfa',    '107078', 'Москва', 'Москва',
     'г. Москва, ул. Каланчёвская, д. 27'),
    ('gpb',     '117420', 'Москва', 'Москва',
     'г. Москва, ул. Намёткина, д. 16, к. 1'),
    ('rshb',    '119034', 'Москва', 'Москва',
     'г. Москва, Гагаринский пер., д. 3'),
    ('mts',     '109147', 'Москва', 'Москва',
     'г. Москва, ул. Марксистская, д. 4, стр. 1'),
    ('megafon', '127006', 'Москва', 'Москва',
     'г. Москва, пер. Оружейный, д. 41'),
    ('beeline', '127083', 'Москва', 'Москва',
     'г. Москва, ул. 8 Марта, д. 10, стр. 14'),
    ('t2',      '108811', 'Москва', 'Москва',
     'г. Москва, 22-й км Киевского шоссе, двлд. 6, стр. 1, этаж 5, ком. 33')
) AS v(slug, postal_code, region, city, address_text)
JOIN organizations AS o ON o.slug = v.slug;

INSERT INTO websites
    (org_id, domain, url, is_official, verification_note, source_url, retrieved_at)
SELECT o.id, v.domain, v.url, true, v.verification_note, o.registry_url, DATE '2026-12-17'
FROM (VALUES
    ('sber', 'sberbank.ru', 'https://www.sberbank.ru',
     'Основной сайт указан в карточке участника финансового рынка Банка России.'),
    ('vtb', 'vtb.ru', 'https://www.vtb.ru',
     'Основной сайт указан в карточке участника финансового рынка Банка России.'),
    ('tbank', 'tbank.ru', 'https://www.tbank.ru',
     'Основной сайт указан в карточке участника финансового рынка Банка России.'),
    ('alfa', 'alfabank.ru', 'https://alfabank.ru',
     'Основной сайт указан в карточке участника финансового рынка Банка России.'),
    ('gpb', 'gazprombank.ru', 'https://www.gazprombank.ru',
     'Основной сайт указан в карточке участника финансового рынка Банка России.'),
    ('rshb', 'rshb.ru', 'https://www.rshb.ru',
     'Основной сайт указан в карточке участника финансового рынка Банка России.'),
    ('mts', 'mts.ru', 'https://mts.ru',
     'Домен совпадает с доменом официальной электронной почты лицензиата в реестре Роскомнадзора.'),
    ('megafon', 'megafon.ru', 'https://megafon.ru',
     'Домен совпадает с доменом официальной электронной почты лицензиата в реестре Роскомнадзора.'),
    ('beeline', 'beeline.ru', 'https://www.beeline.ru',
     'Домен совпадает с доменом официальной электронной почты лицензиата в реестре Роскомнадзора.'),
    ('t2', 't2.ru', 'https://t2.ru',
     'Домен совпадает с доменом официальной электронной почты лицензиата в реестре Роскомнадзора.')
) AS v(slug, domain, url, verification_note)
JOIN organizations AS o ON o.slug = v.slug;

INSERT INTO licenses
    (org_id, license_number, license_type, authority, issued_at, valid_until,
     status, territory, source_url, retrieved_at)
SELECT o.id, v.license_number, v.license_type, v.authority,
       v.issued_at::date, v.valid_until::date, v.status, v.territory,
       o.registry_url, DATE '2026-12-17'
FROM (VALUES
    ('sber', '1481', 'Генеральная лицензия на осуществление банковских операций',
     'Банк России', '2015-08-11', NULL, 'действующая', NULL),
    ('vtb', '1000', 'Генеральная лицензия на осуществление банковских операций',
     'Банк России', '2015-07-08', NULL, 'действующая', NULL),
    ('tbank', '2673', 'Универсальная лицензия на осуществление банковских операций',
     'Банк России', '2024-07-09', NULL, 'действующая', NULL),
    ('alfa', '1326', 'Генеральная лицензия на осуществление банковских операций',
     'Банк России', '2015-01-16', NULL, 'действующая', NULL),
    ('gpb', '354', 'Генеральная лицензия на осуществление банковских операций',
     'Банк России', '2014-12-29', NULL, 'действующая', NULL),
    ('rshb', '3349', 'Генеральная лицензия на осуществление банковских операций',
     'Банк России', '2015-08-12', NULL, 'действующая', NULL),
    ('mts', 'Л030-00114-77/00054801', 'Услуги подвижной радиотелефонной связи',
     'Роскомнадзор', '2016-08-30', '2031-12-29', 'действующая',
     'Москва; Московская область'),
    ('megafon', 'Л030-00114-77/00064027', 'Услуги подвижной радиотелефонной связи',
     'Роскомнадзор', '2018-03-01', '2027-02-17', 'действующая',
     'Москва; Московская область'),
    ('beeline', 'Л030-00114-77/00077638', 'Услуги подвижной радиотелефонной связи',
     'Роскомнадзор', '2020-07-16', '2028-04-28', 'действующая',
     'Белгородская область; Брянская область; Владимирская область; Воронежская область; Ивановская область; Калужская область; Костромская область; Курская область; Липецкая область; Нижегородская область; Орловская область; Рязанская область; Смоленская область; Тамбовская область; Тверская область; Тульская область; Ярославская область'),
    ('t2', 'Л030-00114-77/00066177', 'Услуги подвижной радиотелефонной связи',
     'Роскомнадзор', '2018-06-09', '2027-10-24', 'действующая',
     'Республика Адыгея (Адыгея)')
) AS v(slug, license_number, license_type, authority, issued_at, valid_until,
      status, territory)
JOIN organizations AS o ON o.slug = v.slug;

INSERT INTO phones
    (org_id, phone_raw, phone_e164, short_code, role, notes, source_id, retrieved_at)
SELECT o.id, v.phone_raw, v.phone_e164, v.short_code, 'customer_support',
       v.notes, s.id, DATE '2026-12-17'
FROM (VALUES
    ('sber', '8 800 555-55-50', '+78005555550', '900',
     'Бесплатный звонок по России; короткий номер 900.'),
    ('vtb', '8 (800) 100-24-24', '+78001002424', '1000',
     'Бесплатный звонок по России; короткий номер 1000; для Москвы и МО +7 495 777-24-24.'),
    ('tbank', '8 800 333-33-33', '+78003333333', '999',
     'Бесплатный звонок по России; короткий номер 999.'),
    ('alfa', '8 800 200-00-00', '+78002000000', NULL,
     'Бесплатные звонки по России; для Москвы и Московской области +7 495 788-88-78.'),
    ('gpb', '8 800 100-07-01', '+78001000701', '400',
     'Бесплатно по России; короткий номер 400; из-за рубежа +7 495 980-41-41.'),
    ('rshb', '8 (800) 100-01-00', '+78001000100', NULL,
     'Для частных клиентов; бесплатный звонок по России.'),
    ('mts', '8 800 250-08-90', '+78002500890', '0890',
     'Бесплатно с любого номера по России; короткий номер 0890.'),
    ('megafon', '8 800 550-05-00', '+78005500500', '0500',
     'С номера любого оператора; для абонентов МегаФон — 0500.'),
    ('beeline', '8-800-700-0611', '+78007000611', '0611',
     'Бесплатно; короткий номер 0611; из-за рубежа +7 495 797-27-27.'),
    ('t2', '8 800 101 0611', '+78001010611', '611',
     'Для звонков с городского или другого оператора; для абонентов T2 — 611.')
) AS v(slug, phone_raw, phone_e164, short_code, notes)
JOIN organizations AS o ON o.slug = v.slug
JOIN sources AS s ON s.org_id = o.id;

ANALYZE organizations;
ANALYZE sources;
ANALYZE addresses;
ANALYZE websites;
ANALYZE licenses;
ANALYZE phones;

COMMIT;
