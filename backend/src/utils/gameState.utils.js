const { pool } = require('../config/database');

async function resetCombatStateForUser(userId) {
  try {
    const profilesResult = await pool.query(
      'SELECT id FROM user_profiles WHERE user_id = $1',
      [userId]
    );

    const profiles = profilesResult.rows;

    for (const profile of profiles) {
      await pool.query(`
        UPDATE game_state
        SET
          turn_number = 0,
          zeona = 0,
          zeonp = 0,
          zeon_to_spend = 0,
          mantain_zeon_to_spend = 0,
          updated_at = CURRENT_TIMESTAMP
        WHERE user_profile_id = $1
      `, [profile.id]);

      const readyToCastResult = await pool.query(
        'DELETE FROM ready_to_cast WHERE user_profile_id = $1',
        [profile.id]
      );

      const spellMantainResult = await pool.query(
        'DELETE FROM spell_mantain_list WHERE user_profile_id = $1',
        [profile.id]
      );

      console.log(`  - Perfil ${profile.id}: ${readyToCastResult.rowCount} ready_to_cast, ${spellMantainResult.rowCount} spell_mantain eliminados`);
    }

    console.log(`Estado de combate reseteado para usuario ${userId} (${profiles.length} perfiles)`);
    return true;
  } catch (error) {
    console.error('Error reseteando estado de combate:', error);
    throw error;
  }
}

async function resetCombatStateForProfile(profileId) {
  try {
    await pool.query(`
      UPDATE game_state
      SET
        turn_number = 0,
        zeona = 0,
        zeonp = 0,
        zeon_to_spend = 0,
        mantain_zeon_to_spend = 0,
        updated_at = CURRENT_TIMESTAMP
      WHERE user_profile_id = $1
    `, [profileId]);

    const readyToCastResult = await pool.query(
      'DELETE FROM ready_to_cast WHERE user_profile_id = $1',
      [profileId]
    );

    const spellMantainResult = await pool.query(
      'DELETE FROM spell_mantain_list WHERE user_profile_id = $1',
      [profileId]
    );

    console.log(`Estado de combate reseteado para perfil ${profileId}: ${readyToCastResult.rowCount} ready_to_cast, ${spellMantainResult.rowCount} spell_mantain eliminados`);
    return true;
  } catch (error) {
    console.error('Error reseteando estado de combate del perfil:', error);
    throw error;
  }
}

module.exports = {
  resetCombatStateForUser,
  resetCombatStateForProfile
};
