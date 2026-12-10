const express = require('express');
const path = require('path');

const { connectDB } = require('./database');
const applesRouter = require('./routes/apples');

const app = express();
const PORT = process.env.PORT || 3000;

// Serve static HTML files
app.use(express.static(path.join(__dirname, '../public')));

// API routes
app.use('/api/apples', applesRouter);

async function startServer() {
    try {
        await connectDB();

        app.listen(PORT, '0.0.0.0', () => {
            console.log(`Server is running on port ${PORT}`);
        });
    } catch (error) {
        console.error('Failed to start server:', error);
        process.exit(1);
    }
}

startServer();
