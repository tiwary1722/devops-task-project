const express = require('express');
const app = express();
const port = 8080;

app.get('/', (req, res) => {
  const msg = process.env.GREETING_MESSAGE || 'Hello from Node App!';
  res.send(`<h1>${msg}</h1>`);
});

app.listen(port, '0.0.0.0', () => {
  console.log(`Server running on port ${port}`);
});