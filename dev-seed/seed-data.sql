-- Dev-only accounts. Password: demo123
INSERT INTO users (username, email, password_hash, display_name)
VALUES (
    'demo',
    'demo@example.com',
    'ffb76fd228ab8f8e9aafee47964cb082:5b1121252d9642ff3d4bca345b334b66906b23372181c77eafdae249102308f020916117e433bcd2736b8ea0896ceab4e80309aa89d1427eb424c10ee12ef38b',
    'Usuario Demo'
) ON CONFLICT (username) DO NOTHING;

-- Password: test123
INSERT INTO users (username, email, password_hash, display_name)
VALUES (
    'testuser',
    'test@example.com',
    '7537c13b8867da5bf158564adc472040:37f000d48c3c8f3b0d8e8a72bffb9a619c4c945672da8fbf0f2f28cdbc1b93cfaa50924bc4464d0128cc341c65c1739a3188022ae48aab9c702a92598c590500',
    'Test User'
) ON CONFLICT (username) DO NOTHING;

INSERT INTO user_profiles (user_id, name)
SELECT id, 'Mago Elemental'
FROM users
WHERE username = 'demo'
ON CONFLICT DO NOTHING;

INSERT INTO user_profiles (user_id, name)
SELECT id, 'Guerrero Místico'
FROM users
WHERE username = 'demo'
ON CONFLICT DO NOTHING;

INSERT INTO user_profiles (user_id, name)
SELECT id, 'Perfil de Test'
FROM users
WHERE username = 'testuser'
ON CONFLICT DO NOTHING;

INSERT INTO game_state (
    user_profile_id,
    turn_number,
    zeon,
    rzeon,
    act,
    rzeoni,
    zeona,
    zeonp,
    acu,
    lock_state,
    zeon_to_spend,
    mantain_zeon_to_spend
)
SELECT
    up.id,
    0,      -- turn_number
    450,    -- zeon (max)
    450,    -- rzeon (reserve)
    12,     -- act
    85,     -- rzeoni
    0,      -- zeona
    0,      -- zeonp
    false,  -- acu
    0,      -- lock_state
    0,      -- zeon_to_spend
    0       -- mantain_zeon_to_spend
FROM user_profiles up
JOIN users u ON up.user_id = u.id
WHERE u.username = 'demo' AND up.name = 'Mago Elemental'
ON CONFLICT DO NOTHING;

INSERT INTO game_state (
    user_profile_id,
    turn_number,
    zeon,
    rzeon,
    act,
    rzeoni,
    zeona,
    zeonp,
    acu,
    lock_state,
    zeon_to_spend,
    mantain_zeon_to_spend
)
SELECT
    up.id,
    0,      -- turn_number
    200,    -- zeon (max)
    200,    -- rzeon (reserve)
    8,      -- act
    45,     -- rzeoni
    0,      -- zeona
    0,      -- zeonp
    false,  -- acu
    0,      -- lock_state
    0,      -- zeon_to_spend
    0       -- mantain_zeon_to_spend
FROM user_profiles up
JOIN users u ON up.user_id = u.id
WHERE u.username = 'demo' AND up.name = 'Guerrero Místico'
ON CONFLICT DO NOTHING;

INSERT INTO game_state (
    user_profile_id,
    turn_number,
    zeon,
    rzeon,
    act,
    rzeoni,
    zeona,
    zeonp,
    acu,
    lock_state,
    zeon_to_spend,
    mantain_zeon_to_spend
)
SELECT
    up.id,
    0, 0, 0, 0, 0, 0, 0, false, 0, 0, 0
FROM user_profiles up
JOIN users u ON up.user_id = u.id
WHERE u.username = 'testuser'
ON CONFLICT DO NOTHING;

INSERT INTO spells (
    user_profile_id,
    spell_name,
    spell_base,
    spell_inter,
    spell_advanced,
    spell_arcane,
    spell_via,
    spell_base_mantain,
    spell_inter_mantain,
    spell_advanced_mantain,
    spell_arcane_mantain
)
SELECT
    up.id,
    'Bola de Fuego',
    40,     -- base
    80,     -- inter
    120,    -- advanced
    180,    -- arcane
    'Fuego',
    0, 0, 0, 0  -- no upkeep
FROM user_profiles up
JOIN users u ON up.user_id = u.id
WHERE u.username = 'demo' AND up.name = 'Mago Elemental'
ON CONFLICT DO NOTHING;

INSERT INTO spells (
    user_profile_id,
    spell_name,
    spell_base,
    spell_inter,
    spell_advanced,
    spell_arcane,
    spell_via,
    spell_base_mantain,
    spell_inter_mantain,
    spell_advanced_mantain,
    spell_arcane_mantain
)
SELECT
    up.id,
    'Escudo Mágico',
    30,     -- base
    60,     -- inter
    90,     -- advanced
    140,    -- arcane
    'Protección',
    10,     -- base mantain
    20,     -- inter mantain
    35,     -- advanced mantain
    50      -- arcane mantain
FROM user_profiles up
JOIN users u ON up.user_id = u.id
WHERE u.username = 'demo' AND up.name = 'Mago Elemental'
ON CONFLICT DO NOTHING;

INSERT INTO spells (
    user_profile_id,
    spell_name,
    spell_base,
    spell_inter,
    spell_advanced,
    spell_arcane,
    spell_via,
    spell_base_mantain,
    spell_inter_mantain,
    spell_advanced_mantain,
    spell_arcane_mantain
)
SELECT
    up.id,
    'Rayo de Hielo',
    50,     -- base
    100,    -- inter
    150,    -- advanced
    220,    -- arcane
    'Agua',
    0, 0, 0, 0  -- no upkeep
FROM user_profiles up
JOIN users u ON up.user_id = u.id
WHERE u.username = 'demo' AND up.name = 'Mago Elemental'
ON CONFLICT DO NOTHING;
