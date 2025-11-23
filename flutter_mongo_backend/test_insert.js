// test-insert.js
const mongoose = require('mongoose');
require('dotenv').config();

const ImageSchema = new mongoose.Schema({
  name: String,
  contentType: String,
  imageBase64: String,
  uploadedAt: { type: Date, default: Date.now },
});
const Image = mongoose.model('Image', ImageSchema);

mongoose.connect(process.env.MONGO_URI)
  .then(async () => {
    console.log('Connected to MongoDB');

    const img = new Image({
      name: 'test.png',
      contentType: 'image/png',
      imageBase64: 'dummy_base64_string',
    });

    await img.save();
    console.log('Image saved!');
    mongoose.disconnect();
  })
  .catch(err => {
    console.error('Error:', err);
  });
