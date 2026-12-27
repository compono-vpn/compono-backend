-- COM-227: from February 1, 2027 Start opens 3 countries and Pro 5. A squad with
-- the inbounds of the default squad that hides the other countries' hosts. No
-- user is in them yet; compono-billing moves plans to these ids on that day.
-- Hosts created later show up here until they are excluded too.
INSERT INTO "internal_squads" ("uuid", "name")
SELECT squad."uuid", squad."name"
FROM (VALUES
    ('5c0f1a3e-7d52-4b1e-9a60-03c0a7e10003'::uuid, 'Start-3-countries'),
    ('5c0f1a3e-7d52-4b1e-9a60-03c0a7e10005'::uuid, 'Pro-5-countries')
) AS squad("uuid", "name")
WHERE EXISTS (SELECT 1 FROM "internal_squads" WHERE "uuid" = '683111d4-ab20-4422-a74b-559bb4501dc4')
ON CONFLICT DO NOTHING;

INSERT INTO "internal_squad_inbounds" ("internal_squad_uuid", "inbound_uuid")
SELECT squad."uuid", inbound."inbound_uuid"
FROM "internal_squads" squad
JOIN "internal_squad_inbounds" inbound ON inbound."internal_squad_uuid" = '683111d4-ab20-4422-a74b-559bb4501dc4'
WHERE squad."uuid" IN ('5c0f1a3e-7d52-4b1e-9a60-03c0a7e10003', '5c0f1a3e-7d52-4b1e-9a60-03c0a7e10005')
ON CONFLICT DO NOTHING;

INSERT INTO "internal_squad_host_exclusions" ("squad_uuid", "host_uuid")
SELECT squad."uuid", host."uuid"
FROM "internal_squads" squad
JOIN "hosts" host
    ON host."remark" ~ '🇨🇭|🇳🇴|🇬🇧|🇹🇷'
    OR (squad."uuid" = '5c0f1a3e-7d52-4b1e-9a60-03c0a7e10003' AND host."remark" ~ '🇩🇪|🇱🇹')
WHERE squad."uuid" IN ('5c0f1a3e-7d52-4b1e-9a60-03c0a7e10003', '5c0f1a3e-7d52-4b1e-9a60-03c0a7e10005')
UNION
SELECT squad."uuid", existing."host_uuid"
FROM "internal_squads" squad
JOIN "internal_squad_host_exclusions" existing ON existing."squad_uuid" = '683111d4-ab20-4422-a74b-559bb4501dc4'
WHERE squad."uuid" IN ('5c0f1a3e-7d52-4b1e-9a60-03c0a7e10003', '5c0f1a3e-7d52-4b1e-9a60-03c0a7e10005')
ON CONFLICT DO NOTHING;

-- The database log is where the result can be checked.
DO $$
DECLARE
    line TEXT;
BEGIN
    FOR line IN
        SELECT squad."name" || ' shows: ' || COALESCE(STRING_AGG(host."remark", ', ' ORDER BY host."view_position"), 'nothing')
        FROM "internal_squads" squad
        LEFT JOIN "hosts" host ON NOT host."is_disabled" AND NOT host."is_hidden"
            AND (host."config_profile_inbound_uuid" IS NULL OR host."config_profile_inbound_uuid" IN (
                SELECT inbound."inbound_uuid" FROM "internal_squad_inbounds" inbound
                WHERE inbound."internal_squad_uuid" = squad."uuid"
            ))
            AND NOT EXISTS (
                SELECT 1 FROM "internal_squad_host_exclusions" hidden
                WHERE hidden."squad_uuid" = squad."uuid" AND hidden."host_uuid" = host."uuid"
            )
        WHERE squad."uuid" IN ('5c0f1a3e-7d52-4b1e-9a60-03c0a7e10003', '5c0f1a3e-7d52-4b1e-9a60-03c0a7e10005')
        GROUP BY squad."name"
    LOOP
        RAISE LOG 'COM-227 %', line;
    END LOOP;
END $$;
