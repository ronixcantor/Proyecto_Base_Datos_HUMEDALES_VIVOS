const db = require('../services/mysql.service');

const generateTrackingNumber = () => {
    return 'REP-' + Date.now().toString().slice(-6) + Math.floor(Math.random() * 100);
};

const mapRow = (row) => ({
    id: row.id,
    wetlandId: row.wetland_id,
    wetlandName: row.wetland_name,
    threatType: row.threat_type,
    description: row.description,
    contactName: row.contact_name,
    contactEmail: row.contact_email,
    contactPhone: row.contact_phone,
    trackingNumber: row.tracking_number,
    status: row.status,
    createdAt: row.created_at
});

const getAll = async (req, res) => {
    try {
        let query = `SELECT r.*, w.name AS wetland_name FROM report r
                     INNER JOIN wetland w ON r.wetland_id = w.id
                     ORDER BY r.created_at DESC`;
        const params = [];
        if (req.query.email) {
            query = `SELECT r.*, w.name AS wetland_name FROM report r
                     INNER JOIN wetland w ON r.wetland_id = w.id
                     WHERE r.contact_email = ? ORDER BY r.created_at DESC`;
            params.push(req.query.email);
        }
        const [rows] = await db.query(query, params);
        res.json(rows.map(mapRow));
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

const getById = async (req, res) => {
    try {
        const [rows] = await db.query(
            `SELECT r.*, w.name AS wetland_name FROM report r
             INNER JOIN wetland w ON r.wetland_id = w.id WHERE r.id = ?`,
            [req.params.id]
        );
        if (!rows[0]) return res.status(404).json({ error: 'Not found' });
        res.json(mapRow(rows[0]));
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

const create = async (req, res) => {
    const { wetlandId, threatType, description, contactName, contactEmail, contactPhone } = req.body;
    if (!wetlandId || !threatType || !description || !contactName || !contactEmail) {
        return res.status(400).json({ error: 'Bad Request' });
    }
    const trackingNumber = generateTrackingNumber();
    try {
        const [result] = await db.query(
            `INSERT INTO report (wetland_id, threat_type, description, contact_name, contact_email, contact_phone, tracking_number)
             VALUES (?, ?, ?, ?, ?, ?, ?)`,
            [wetlandId, threatType, description, contactName, contactEmail, contactPhone || null, trackingNumber]
        );
        res.status(201).json({ id: result.insertId, trackingNumber });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

const updateStatus = async (req, res) => {
    const { status } = req.body;
    const valid = ['pending', 'reviewing', 'resolved'];
    if (!valid.includes(status)) return res.status(400).json({ error: 'Invalid status' });
    try {
        const [result] = await db.query(
            'UPDATE report SET status = ? WHERE id = ?',
            [status, req.params.id]
        );
        if (result.affectedRows === 0) return res.status(404).json({ error: 'Not found' });
        res.json({ message: 'Status updated' });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

const deleteById = async (req, res) => {
    try {
        const [result] = await db.query('DELETE FROM report WHERE id = ?', [req.params.id]);
        if (result.affectedRows === 0) return res.status(404).json({ error: 'Not found' });
        res.json({ message: 'Report deleted' });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

module.exports = { getAll, getById, create, updateStatus, deleteById };
