ALTER TABLE game_state
ADD COLUMN IF NOT EXISTS life_points INTEGER DEFAULT 0;

COMMENT ON COLUMN game_state.life_points IS 'Current life points';
