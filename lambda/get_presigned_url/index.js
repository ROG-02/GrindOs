const { randomUUID } = require('crypto');
const { S3Client, PutObjectCommand, GetObjectCommand } = require('@aws-sdk/client-s3');
const { getSignedUrl } = require('@aws-sdk/s3-request-presigner');

const s3 = new S3Client({});

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'Content-Type,Authorization',
  'Access-Control-Allow-Methods': 'POST,OPTIONS',
  'Content-Type': 'application/json',
};

exports.handler = async (event) => {
  if (event?.requestContext?.http?.method === 'OPTIONS') {
    return {
      statusCode: 200,
      headers: corsHeaders,
      body: JSON.stringify({ ok: true }),
    };
  }

  try {
    const bucketName = process.env.S3_BUCKET_NAME;
    if (!bucketName) {
      return response(500, { error: 'S3_BUCKET_NAME is not configured' });
    }

    const body = typeof event.body === 'string' ? JSON.parse(event.body) : (event.body || {});
    const userId = `${body.userId || ''}`.trim();
    const filename = `${body.filename || ''}`.trim();
    const operation = `${body.operation || ''}`.trim().toUpperCase();

    if (!userId || !filename || (operation !== 'PUT' && operation !== 'GET')) {
      return response(400, { error: 'Invalid payload. Expect userId, filename, and operation PUT|GET.' });
    }

    let key = filename;

    if (operation === 'PUT') {
      const now = new Date();
      const dateFolder = `${now.getUTCFullYear()}-${String(now.getUTCMonth() + 1).padStart(2, '0')}-${String(now.getUTCDate()).padStart(2, '0')}`;
      key = `${userId}/progress/${dateFolder}/${randomUUID()}.jpg`;

      const putCommand = new PutObjectCommand({
        Bucket: bucketName,
        Key: key,
        ContentType: 'image/jpeg',
      });

      const url = await getSignedUrl(s3, putCommand, { expiresIn: 60 * 5 });
      return response(200, { url, key });
    }

    const getCommand = new GetObjectCommand({
      Bucket: bucketName,
      Key: key,
    });

    const url = await getSignedUrl(s3, getCommand, { expiresIn: 60 * 60 });
    return response(200, { url, key });
  } catch (error) {
    return response(500, {
      error: 'Unable to generate presigned URL',
      details: error instanceof Error ? error.message : 'Unknown error',
    });
  }
};

function response(statusCode, body) {
  return {
    statusCode,
    headers: corsHeaders,
    body: JSON.stringify(body),
  };
}
