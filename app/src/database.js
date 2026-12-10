const { MongoClient } = require('mongodb');

const mongoUrl = process.env.MONGO_URL || 'mongodb://localhost:27017';
const dbName = process.env.DB_NAME || 'applesdb';

let client;
let db;

async function connectDB() {
    client = new MongoClient(mongoUrl);
    await client.connect();

    db = client.db(dbName);

    console.log('Connected to MongoDB');
    return db;
}

function getDB() {
    if (!db) {
        throw new Error('Database is not connected');
    }

    return db;
}

module.exports = { connectDB, getDB };
