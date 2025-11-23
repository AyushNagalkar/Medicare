
require('dotenv').config();
const express = require('express'); 
const mongoose = require('mongoose');
const cors = require('cors');


const app = express();
app.use(express.json());
app.use(cors());

// MongoDB connection
mongoose.connect(process.env.MONGO_URI)
  .then(() => console.log('✅ MongoDB connected'))
  .catch(err => console.error('❌ MongoDB connection error:', err));

// Routes
const registerRoute = require('./routes/register');
app.use('/register', registerRoute);

const uploadRoute = require('./routes/upload');
app.use('/upload', uploadRoute);




// Test route
app.get('/', (req, res) => res.send('Server is running'));

// Start server
const PORT = process.env.PORT || 3000;
app.listen(PORT, () => console.log(`🚀 Server running on http://localhost:${PORT}`));
