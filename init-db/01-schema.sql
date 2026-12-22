CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
    NEW.updated_at = CURRENT_TIMESTAMP;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

CREATE OR REPLACE FUNCTION cleanup_expired_sessions()
RETURNS void AS $$
BEGIN
    DELETE FROM user_sessions
    WHERE expires_at < CURRENT_TIMESTAMP OR is_revoked = true;
END;
$$ LANGUAGE plpgsql;

CREATE TABLE IF NOT EXISTS users (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    username VARCHAR(50) UNIQUE NOT NULL,
    email VARCHAR(255) UNIQUE NOT NULL,
    password_hash VARCHAR(255) NOT NULL,
    display_name VARCHAR(100),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_login TIMESTAMP,
    is_active BOOLEAN DEFAULT true
);

CREATE TABLE IF NOT EXISTS user_sessions (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    token_hash VARCHAR(255) NOT NULL,
    expires_at TIMESTAMP NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_revoked BOOLEAN DEFAULT false
);

CREATE TABLE IF NOT EXISTS user_profiles (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_id UUID REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS game_state (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_profile_id UUID REFERENCES user_profiles(id) ON DELETE CASCADE,
    turn_number INTEGER DEFAULT 0,
    zeon INTEGER DEFAULT 0,
    rzeon INTEGER DEFAULT 0,
    act INTEGER DEFAULT 0,
    rzeoni INTEGER DEFAULT 0,
    zeona INTEGER DEFAULT 0,
    zeonp INTEGER DEFAULT 0,
    acu BOOLEAN DEFAULT false,
    lock_state INTEGER DEFAULT 0,
    zeon_to_spend INTEGER DEFAULT 0,
    mantain_zeon_to_spend INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS spells (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_profile_id UUID REFERENCES user_profiles(id) ON DELETE CASCADE,
    spell_name VARCHAR(100) NOT NULL,
    spell_base INTEGER NOT NULL,
    spell_inter INTEGER NOT NULL,
    spell_advanced INTEGER NOT NULL,
    spell_arcane INTEGER NOT NULL,
    spell_via VARCHAR(50),
    spell_base_mantain INTEGER DEFAULT 0,
    spell_inter_mantain INTEGER DEFAULT 0,
    spell_advanced_mantain INTEGER DEFAULT 0,
    spell_arcane_mantain INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS ready_to_cast (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_profile_id UUID REFERENCES user_profiles(id) ON DELETE CASCADE,
    spell_id UUID REFERENCES spells(id) ON DELETE CASCADE,
    spell_name VARCHAR(100) NOT NULL,
    spell_zeon INTEGER NOT NULL,
    spell_mantain INTEGER DEFAULT 0,
    spell_mantain_turn BOOLEAN DEFAULT false,
    spell_index INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE IF NOT EXISTS spell_mantain_list (
    id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
    user_profile_id UUID REFERENCES user_profiles(id) ON DELETE CASCADE,
    spell_id UUID REFERENCES spells(id) ON DELETE CASCADE,
    spell_name VARCHAR(100) NOT NULL,
    spell_mantain INTEGER NOT NULL,
    spell_index INTEGER,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX IF NOT EXISTS idx_users_username ON users(username);
CREATE INDEX IF NOT EXISTS idx_users_email ON users(email);

CREATE INDEX IF NOT EXISTS idx_user_sessions_user_id ON user_sessions(user_id);
CREATE INDEX IF NOT EXISTS idx_user_sessions_token_hash ON user_sessions(token_hash);

CREATE INDEX IF NOT EXISTS idx_user_profiles_user_id ON user_profiles(user_id);

CREATE INDEX IF NOT EXISTS idx_game_state_user_profile ON game_state(user_profile_id);

CREATE INDEX IF NOT EXISTS idx_spells_user_profile ON spells(user_profile_id);

CREATE INDEX IF NOT EXISTS idx_ready_to_cast_user_profile ON ready_to_cast(user_profile_id);

CREATE INDEX IF NOT EXISTS idx_spell_mantain_list_user_profile ON spell_mantain_list(user_profile_id);

CREATE TRIGGER update_users_updated_at
    BEFORE UPDATE ON users
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_user_profiles_updated_at
    BEFORE UPDATE ON user_profiles
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

CREATE TRIGGER update_game_state_updated_at
    BEFORE UPDATE ON game_state
    FOR EACH ROW
    EXECUTE FUNCTION update_updated_at_column();

COMMENT ON TABLE users IS 'Accounts';
COMMENT ON TABLE user_sessions IS 'Issued JWTs, used as a revocation list';
COMMENT ON TABLE user_profiles IS 'Characters of each account';
COMMENT ON TABLE game_state IS 'Zeon counter state, one row per profile';
COMMENT ON TABLE spells IS 'Grimoire';
COMMENT ON TABLE ready_to_cast IS 'Spells prepared for the next cast, cleared on login and reset';
COMMENT ON TABLE spell_mantain_list IS 'Maintained spells, cleared on login and reset';

COMMENT ON COLUMN game_state.turn_number IS 'Current turn';
COMMENT ON COLUMN game_state.zeon IS 'Max Zeon';
COMMENT ON COLUMN game_state.rzeon IS 'Current Zeon reserve';
COMMENT ON COLUMN game_state.act IS 'Character ACT';
COMMENT ON COLUMN game_state.rzeoni IS 'Zeon regeneration';
COMMENT ON COLUMN game_state.zeona IS 'Zeon accumulated this turn';
COMMENT ON COLUMN game_state.zeonp IS 'Lost Zeon';
COMMENT ON COLUMN game_state.acu IS 'Accumulating';
COMMENT ON COLUMN game_state.lock_state IS 'Lock state';
COMMENT ON COLUMN game_state.zeon_to_spend IS 'Zeon to spend on the next cast';
COMMENT ON COLUMN game_state.mantain_zeon_to_spend IS 'Upkeep of maintained spells';
