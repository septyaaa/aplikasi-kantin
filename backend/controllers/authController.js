const db = require('../config/db');

// POST /api/auth/register
const register = async (req, res) => {
  try {
    const nama = req.body.nama || req.body.name;
    const { email, password, role } = req.body;

    if (!nama || !email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Nama, email, dan password wajib diisi',
      });
    }

    const [existing] = await db.query('SELECT id FROM users WHERE email = ?', [email]);
    if (existing.length > 0) {
      return res.status(409).json({
        success: false,
        message: 'Email sudah terdaftar',
      });
    }

    const [result] = await db.query(
      'INSERT INTO users (nama, email, password, role) VALUES (?, ?, ?, ?)',
      [nama, email, password, role || 'pembeli']
    );

    return res.status(201).json({
      success: true,
      message: 'Registrasi user berhasil',
      data: {
        id: result.insertId,
        nama,
        email,
        role: role || 'pembeli',
      },
    });
  } catch (error) {
    console.error('Error register:', error);
    return res.status(500).json({
      success: false,
      message: 'Gagal melakukan registrasi',
      error: error.message,
    });
  }
};

// POST /api/auth/login
const login = async (req, res) => {
  try {
    const { email, password } = req.body;

    if (!email || !password) {
      return res.status(400).json({
        success: false,
        message: 'Email dan password wajib diisi',
      });
    }

    const [rows] = await db.query(
      'SELECT id, nama, email, role FROM users WHERE email = ? AND password = ? LIMIT 1',
      [email, password]
    );

    if (rows.length === 0) {
      return res.status(401).json({
        success: false,
        message: 'Email atau password salah',
      });
    }

    return res.status(200).json({
      success: true,
      message: 'Login berhasil',
      data: rows[0],
    });
  } catch (error) {
    console.error('Error login:', error);
    return res.status(500).json({
      success: false,
      message: 'Gagal melakukan login',
      error: error.message,
    });
  }
};

module.exports = {
  register,
  login,
};