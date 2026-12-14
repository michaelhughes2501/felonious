const router = require('express').Router()
const assistantController = require('../controllers/assistantController')
const rateLimit = require('../middleware/rateLimit')

// The chat route can call a paid model API; cap it per IP so the key can't be drained.
const chatLimit = rateLimit({ windowMs: 60_000, max: 20 })

router.get('/api/assistant/events', assistantController.getEvents)
router.post('/api/assistant/chat', chatLimit, assistantController.chat)

module.exports = router
