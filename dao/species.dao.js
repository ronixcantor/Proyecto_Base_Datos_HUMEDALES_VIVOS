const db = require('../services/mysql.service');

const mapRow = (row) => ({
    id: row.id,
    commonName: row.common_name,
    scientificName: row.scientific_name,
    type: row.type,
    conservationStatus: row.conservation_status,
    description: row.description,
    imageUrl: row.image_url,
    isEndangered: row.is_endangered === 1
});

const getAll = async (req, res) => {
    try {
        let query = 'SELECT * FROM species ORDER BY common_name';
        const params = [];
        if (req.query.type && ['fauna', 'flora'].includes(req.query.type)) {
            query = 'SELECT * FROM species WHERE type = ? ORDER BY common_name';
            params.push(req.query.type);
        }
        const [rows] = await db.query(query, params);
        res.json(rows.map(mapRow));
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

const getByWetland = async (req, res) => {
    try {
        const [rows] = await db.query(
            `SELECT s.* FROM species s
             INNER JOIN wetland_species ws ON s.id = ws.species_id
             WHERE ws.wetland_id = ?`,
            [req.params.wetlandId]
        );
        res.json(rows.map(mapRow));
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

const create = async (req, res) => {
    const { commonName, scientificName, type, conservationStatus, description, imageUrl, isEndangered } = req.body;
    if (!commonName || !['fauna', 'flora'].includes(type)) {
        return res.status(400).json({ error: 'Bad Request' });
    }
    try {
        const [result] = await db.query(
            `INSERT INTO species (common_name, scientific_name, type, conservation_status, description, image_url, is_endangered)
             VALUES (?, ?, ?, ?, ?, ?, ?)`,
            [commonName, scientificName || null, type, conservationStatus || null, description || null, imageUrl || null, isEndangered ? 1 : 0]
        );
        res.status(201).json({ id: result.insertId, commonName });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

module.exports = { getAll, getByWetland, create };
