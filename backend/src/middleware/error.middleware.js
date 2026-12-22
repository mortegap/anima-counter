function errorHandler(error, req, res, next) {
  console.error('Error no manejado:', {
    message: error.message,
    stack: error.stack,
    url: req.originalUrl,
    method: req.method,
    timestamp: new Date().toISOString()
  });

  if (error.name === 'ValidationError') {
    return res.status(400).json({
      error: 'Error de validación',
      details: error.details
    });
  }

  // PostgreSQL integrity constraint violations
  if (error.code && error.code.startsWith('23')) {
    return res.status(409).json({
      error: 'Error de integridad de datos',
      message: 'Conflicto con restricciones de base de datos'
    });
  }

  res.status(error.status || 500).json({
    error: error.message || 'Error interno del servidor'
  });
}

function notFoundHandler(req, res) {
  res.status(404).json({
    error: 'Ruta no encontrada',
    path: req.originalUrl,
    method: req.method
  });
}

module.exports = {
  errorHandler,
  notFoundHandler
};
