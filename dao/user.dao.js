const db = require('../services/mysql.service');

const register = async (req, res) => {
    const { name, email, password } = req.body;
    if (!name || !email || !password) return res.status(400).json({ error: 'Bad Request' });
    try {
        const [existing] = await db.query('SELECT id FROM `user` WHERE email = ?', [email]);
        if (existing.length > 0) return res.status(409).json({ error: 'Email already registered' });
        const [result] = await db.query(
            'INSERT INTO `user` (name, email, password_hash) VALUES (?, ?, ?)',
            [name, email, password]
        );
        res.status(201).json({ id: result.insertId, name, email });
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

const login = async (req, res) => {
    const { email, password } = req.body;
    if (!email || !password) return res.status(400).json({ error: 'Bad Request' });
    try {
        const [rows] = await db.query(
            'SELECT id, name, email, role FROM `user` WHERE email = ? AND password_hash = ?',
            [email, password]
        );
        if (!rows[0]) return res.status(401).json({ error: 'Invalid credentials' });
        res.json(rows[0]);
    } catch (err) {
        res.status(500).json({ error: err.message });
    }
};

module.exports = { register, login };
