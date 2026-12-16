const mysql = require('mysql2')
require('dotenv').config({ quiet: true })

const pool = mysql.createPool({
  host: process.env.DB_HOST || 'localhost',
  port: Number(process.env.DB_PORT) || 3306,
  user: process.env.DB_USER || 'root',
  password: process.env.DB_PASS || '',
  database: process.env.DB_NAME || 'felonious',
  // MySQL 8's default auth (caching_sha2_password) needs TLS or, on a trusted
  // private network such as Docker Compose, public key retrieval.
  ssl: process.env.DB_SSL === 'true' ? {} : undefined,
  allowPublicKeyRetrieval: process.env.DB_ALLOW_PUBLIC_KEY_RETRIEVAL === 'true',
  waitForConnections: true,
  connectionLimit: 10,
})

module.exports = pool.promise()
