const express = require('express');
const mongoose = require('mongoose');
const bodyParser = require('body-parser');

const app = express();
const port = 3000;

// Configura Middleware
app.use(bodyParser.urlencoded({ extended: true }));

// Configura conexión a MongoDB
// Usa variable de entorno DB_HOST o localhost por defecto
const dbHost = process.env.DB_HOST || 'localhost';
const dbName = 'mean-demo';
const mongoUrl = `mongodb://${dbHost}:27017/${dbName}`;

mongoose.connect(mongoUrl)
  .then(() => console.log('Conectado a MongoDB en ' + mongoUrl))
  .catch(err => console.error('Error conectando a MongoDB:', err));

// Define esquema de base de datos
const TraceSchema = new mongoose.Schema({
  name: String,
  message: String,
  date: { type: Date, default: Date.now }
});
const Trace = mongoose.model('Trace', TraceSchema);

// Define rutas de la aplicación
app.get('/', async (req, res) => {
  try {
    const traces = await Trace.find().sort({ date: -1 }).limit(10);

    let html = `
      <!DOCTYPE html>
      <html>
      <head>
        <title>MEAN Stack Demo</title>
        <style>
          body { font-family: sans-serif; max-width: 800px; margin: 0 auto; padding: 20px; }
          .form-group { margin-bottom: 15px; }
          label { display: block; margin-bottom: 5px; }
          input, textarea { width: 100%; padding: 8px; }
          button { padding: 10px 20px; background: #007bff; color: white; border: none; cursor: pointer; }
          .trace { border-bottom: 1px solid #eee; padding: 10px 0; }
          .meta { color: #888; font-size: 0.9em; }
        </style>
      </head>
      <body>
        <h1>MEAN Stack en AWS con Terraform</h1>
        <p>Servidor: ${require('os').hostname()}</p>
        
        <div style="background: #f9f9f9; padding: 20px; border-radius: 5px;">
          <h3>Dejar una huella</h3>
          <form action="/add" method="POST">
            <div class="form-group">
              <label>Nombre:</label>
              <input type="text" name="name" required>
            </div>
            <div class="form-group">
              <label>Mensaje:</label>
              <textarea name="message" required></textarea>
            </div>
            <button type="submit">Enviar</button>
          </form>
        </div>

        <h3>Últimos mensajes</h3>
        <div>
    `;

    traces.forEach(t => {
      html += `
        <div class="trace">
          <strong>${t.name}</strong>: ${t.message}
          <div class="meta">${t.date.toLocaleString()}</div>
        </div>
      `;
    });

    html += `
        </div>
      </body>
      </html>
    `;

    res.send(html);
  } catch (e) {
    res.status(500).send("Error: " + e.message);
  }
});

app.post('/add', async (req, res) => {
  const { name, message } = req.body;
  const trace = new Trace({ name, message });
  try {
    await trace.save();
    res.redirect('/');
  } catch (e) {
    res.status(500).send("Error guardando: " + e.message);
  }
});

app.listen(port, () => {
  console.log(`App escuchando en http://localhost:${port}`);
});
