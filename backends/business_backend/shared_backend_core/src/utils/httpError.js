class HttpError extends Error {
  constructor(status, code, message, details) {
    super(message || code);
    this.name = 'HttpError';
    this.status = status;
    this.code = code;
    this.details = details;
  }
}

function createError(status, code, message, details) {
  return new HttpError(status, code, message, details);
}

function assertCondition(condition, status, code, message, details) {
  if (!condition) {
    throw createError(status, code, message, details);
  }
}

function errorHandler(error, req, res, next) {
  if (res.headersSent) {
    next(error);
    return;
  }

  if (error instanceof HttpError) {
    res.status(error.status).json({
      success: false,
      error: error.code,
      message: error.message,
      details: error.details,
    });
    return;
  }

  console.error(error);
  res.status(500).json({
    success: false,
    error: 'internal-error',
    message: error.message || 'Unexpected server error',
  });
}

module.exports = {
  HttpError,
  createError,
  assertCondition,
  errorHandler,
};
