const express = require('express');
const { getDB } = require('../database');

const router = express.Router();

router.get('/', async (req, res) => {
    try {
        const db = getDB();

        const apple = await db.collection('inventory')
            .findOne({ name: 'apples' });

        if (!apple) {
            return res.status(404).json({
                error: 'Apples not found'
            });
        }

        res.json({
            name: apple.name,
            qty: apple.qty
        });

    } catch (error) {
        console.error('Error fetching apples:', error);

        res.status(500).json({
            error: 'Internal server error'
        });
    }
});

module.exports = router;
