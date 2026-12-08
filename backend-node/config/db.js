const mysql = require('mysql2')
require('dotenv').config({ quiet: true })

const pool = mysql.createPool({
  host: process.env.DB_HOST || 'localhost',
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASS || '',
  database: process.env.DB_NAME || 'felonious',
  waitForConnections: true,
  connectionLimit: 10,
})

module.exports = pool.promise()
