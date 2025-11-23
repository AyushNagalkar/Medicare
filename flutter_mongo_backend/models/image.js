const mongoose = require('mongoose');

const ImageSchema = new mongoose.Schema({
  name: String,
  contentType: String,
  imageBase64: String, // Store base64 directly
  uploadedAt: {
    type: Date,
    default: Date.now,
  }
}, { collection: 'images' });

module.exports = mongoose.model('Image', ImageSchema);