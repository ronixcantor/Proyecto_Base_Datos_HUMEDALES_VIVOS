const db = require('../services/mysql.service');

const mapRow = (row) => ({
    id: row.id,
    name: row.name,
    status: row.status,
    areaHa: row.area_ha,
    latitude: parseFloat(row.latitude),
    longitude: parseFloat(row.longitude),
    district: row.district,
    wetlandType: row.wetland_type,
    description: row.description,
    fullDescription: row.full_description,
    biodiversity: row.biodiversity,
    threats: row.threats,
    imageUrl: row.image_url
});

const getAll = async (req, res) => {
    try {
        const [rows] = await db.query('SELECT * FROM wetland ORDER BY name');
        res.json(rows.map(mapRow));
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

const getById = async (req, res) => {
    try {
        const [rows] = await db.query('SELECT * FROM wetland WHERE id = ?', [req.params.id]);
        if (!rows[0]) return res.status(404).json({ error: 'Not found' });

        const wetland = mapRow(rows[0]);
        const [speciesRows] = await db.query(
            `SELECT s.* FROM species s
             INNER JOIN wetland_species ws ON s.id = ws.species_id
             WHERE ws.wetland_id = ?`,
            [req.params.id]
        );
        wetland.species = speciesRows;
        res.json(wetland);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

const updateStatus = async (req, res) => {
    const { status } = req.body;
    const valid = ['good', 'threatened', 'critical'];
    if (!valid.includes(status)) return res.status(400).json({ error: 'Invalid status' });
    try {
        const [result] = await db.query(
            'UPDATE wetland SET status = ? WHERE id = ?',
            [status, req.params.id]
        );
        if (result.affectedRows === 0) return res.status(404).json({ error: 'Not found' });
        res.json({ message: 'Status updated' });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

module.exports = { getAll, getById, updateStatus };
