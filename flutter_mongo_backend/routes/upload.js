const express = require('express');
const router = express.Router();
const multer = require('multer');
const Image = require('../models/image');

const storage = multer.memoryStorage();
const upload = multer({
  storage: storage,
  limits: { fileSize: 10 * 1024 * 1024 }, // 10MB limit
  fileFilter: (req, file, cb) => {
    if (file.mimetype.startsWith('image/')) {
      cb(null, true);
    } else {
      cb(new Error('Only images are allowed!'), false);
    }
  }
});

// Upload route
router.post('/', upload.single('image'), async (req, res) => {
  try {
    if (!req.file) return res.status(400).json({ error: 'No file received' });

    // Fix content type if invalid
    let contentType = req.file.mimetype;
    if (contentType === 'application/ectet-stream') {
      contentType = 'image/jpeg'; // Default to JPEG
    }

    const image = new Image({
      name: req.file.originalname,
      contentType: contentType,
      imageBase64: req.file.buffer.toString('base64') // Store directly as base64
    });

    await image.save();
    res.json({ message: 'Image uploaded successfully' });
  } catch (err) {
    console.error("Upload error:", err);
    res.status(500).json({ 
      error: 'Image upload failed',
      details: err.message 
    });
  }
});

// Get all images
router.get('/', async (req, res) => {
  try {
    const images = await Image.find().sort({ uploadedAt: -1 });
    res.json(images); // Return directly since imageBase64 is already present
  } catch (err) {
    console.error("Fetch error:", err);
    res.status(500).json({ 
      error: 'Failed to fetch images',
      details: err.message 
    });
  }
});

module.exports = router;