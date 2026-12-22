const express = require('express');
const router = express.Router();
const spellsController = require('../controllers/spellsController');
const { authenticateToken, verifyProfileAccess } = require('../middleware/auth.middleware');

router.use(authenticateToken);

router.get('/:profileId', verifyProfileAccess, spellsController.getReadyToCast);
router.post('/:profileId', verifyProfileAccess, spellsController.createReadyToCast);
router.delete('/:profileId/:readyToCastId', verifyProfileAccess, spellsController.deleteReadyToCast);
router.delete('/:profileId', verifyProfileAccess, spellsController.deleteAllReadyToCast);

module.exports = router;
