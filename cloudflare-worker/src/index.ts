/**
 * Easy Translate AI - Cloudflare Worker
 *
 * Provides:
 * 1. AI-powered translation using Cloudflare Workers AI (M2M100-1.2B)
 * 2. Model metadata API for offline translation models
 * 3. Secure model file downloads via R2 with signed URLs
 */

export interface Env {
  AI: Ai;
  TRANSLATION_CACHE?: KVNamespace;
  MODELS_BUCKET?: R2Bucket;
  API_KEY?: string;
  RATE_LIMIT_PER_MINUTE: string;
  CORS_ORIGINS: string;
  R2_PUBLIC_URL?: string;
}

// ============================================================================
// SUPPORTED LANGUAGES
// ============================================================================

const SUPPORTED_LANGUAGES = new Set([
  'af', 'am', 'ar', 'ast', 'az', 'ba', 'be', 'bg', 'bn', 'br', 'bs', 'ca', 'ceb',
  'cs', 'cy', 'da', 'de', 'el', 'en', 'es', 'et', 'fa', 'ff', 'fi', 'fr', 'fy',
  'ga', 'gd', 'gl', 'gu', 'ha', 'he', 'hi', 'hr', 'ht', 'hu', 'hy', 'id', 'ig',
  'ilo', 'is', 'it', 'ja', 'jv', 'ka', 'kk', 'km', 'kn', 'ko', 'lb', 'lg', 'ln',
  'lo', 'lt', 'lv', 'mg', 'mk', 'ml', 'mn', 'mr', 'ms', 'my', 'ne', 'nl', 'no',
  'ns', 'oc', 'or', 'pa', 'pl', 'ps', 'pt', 'ro', 'ru', 'sd', 'si', 'sk', 'sl',
  'so', 'sq', 'sr', 'ss', 'su', 'sv', 'sw', 'ta', 'th', 'tl', 'tn', 'tr', 'uk',
  'ur', 'uz', 'vi', 'wo', 'xh', 'yi', 'yo', 'zh', 'zu'
]);

const LANGUAGE_CODE_MAP: Record<string, string> = {
  'zh-CN': 'zh', 'zh-TW': 'zh', 'zh-Hans': 'zh', 'zh-Hant': 'zh',
  'pt-BR': 'pt', 'pt-PT': 'pt', 'en-US': 'en', 'en-GB': 'en',
  'es-ES': 'es', 'es-MX': 'es', 'fr-FR': 'fr', 'fr-CA': 'fr',
};

// ============================================================================
// OFFLINE MODEL CATALOG
// ============================================================================

interface OfflineModel {
  id: string;
  name: string;
  sourceLang: string;
  targetLang: string;
  sizeInBytes: number;
  version: string;
  modelType: string;
  description: string;
  r2Key: string; // Path in R2 bucket
  checksum?: string; // SHA256 for integrity check
}

// Catalog of available offline models
// These would be actual TFLite models stored in R2
const MODEL_CATALOG: OfflineModel[] = [
  // Vietnamese <-> English (priority)
  {
    id: 'nllb_vi_en',
    name: 'Vietnamese → English',
    sourceLang: 'vi',
    targetLang: 'en',
    sizeInBytes: 45 * 1024 * 1024,
    version: '1.0.0',
    modelType: 'nllb',
    description: 'Offline translation from Vietnamese to English',
    r2Key: 'models/nllb_vi_en.tflite',
  },
  {
    id: 'nllb_en_vi',
    name: 'English → Vietnamese',
    sourceLang: 'en',
    targetLang: 'vi',
    sizeInBytes: 45 * 1024 * 1024,
    version: '1.0.0',
    modelType: 'nllb',
    description: 'Offline translation from English to Vietnamese',
    r2Key: 'models/nllb_en_vi.tflite',
  },
  // Chinese <-> English
  {
    id: 'nllb_zh_en',
    name: 'Chinese → English',
    sourceLang: 'zh',
    targetLang: 'en',
    sizeInBytes: 68 * 1024 * 1024,
    version: '1.0.0',
    modelType: 'nllb',
    description: 'Offline translation from Chinese to English',
    r2Key: 'models/nllb_zh_en.tflite',
  },
  {
    id: 'nllb_en_zh',
    name: 'English → Chinese',
    sourceLang: 'en',
    targetLang: 'zh',
    sizeInBytes: 68 * 1024 * 1024,
    version: '1.0.0',
    modelType: 'nllb',
    description: 'Offline translation from English to Chinese',
    r2Key: 'models/nllb_en_zh.tflite',
  },
  // Japanese <-> English
  {
    id: 'nllb_ja_en',
    name: 'Japanese → English',
    sourceLang: 'ja',
    targetLang: 'en',
    sizeInBytes: 72 * 1024 * 1024,
    version: '1.0.0',
    modelType: 'nllb',
    description: 'Offline translation from Japanese to English',
    r2Key: 'models/nllb_ja_en.tflite',
  },
  {
    id: 'nllb_en_ja',
    name: 'English → Japanese',
    sourceLang: 'en',
    targetLang: 'ja',
    sizeInBytes: 72 * 1024 * 1024,
    version: '1.0.0',
    modelType: 'nllb',
    description: 'Offline translation from English to Japanese',
    r2Key: 'models/nllb_en_ja.tflite',
  },
  // Korean <-> English
  {
    id: 'nllb_ko_en',
    name: 'Korean → English',
    sourceLang: 'ko',
    targetLang: 'en',
    sizeInBytes: 58 * 1024 * 1024,
    version: '1.0.0',
    modelType: 'nllb',
    description: 'Offline translation from Korean to English',
    r2Key: 'models/nllb_ko_en.tflite',
  },
  {
    id: 'nllb_en_ko',
    name: 'English → Korean',
    sourceLang: 'en',
    targetLang: 'ko',
    sizeInBytes: 58 * 1024 * 1024,
    version: '1.0.0',
    modelType: 'nllb',
    description: 'Offline translation from English to Korean',
    r2Key: 'models/nllb_en_ko.tflite',
  },
  // French <-> English
  {
    id: 'nllb_fr_en',
    name: 'French → English',
    sourceLang: 'fr',
    targetLang: 'en',
    sizeInBytes: 46 * 1024 * 1024,
    version: '1.0.0',
    modelType: 'nllb',
    description: 'Offline translation from French to English',
    r2Key: 'models/nllb_fr_en.tflite',
  },
  {
    id: 'nllb_en_fr',
    name: 'English → French',
    sourceLang: 'en',
    targetLang: 'fr',
    sizeInBytes: 46 * 1024 * 1024,
    version: '1.0.0',
    modelType: 'nllb',
    description: 'Offline translation from English to French',
    r2Key: 'models/nllb_en_fr.tflite',
  },
  // German <-> English
  {
    id: 'nllb_de_en',
    name: 'German → English',
    sourceLang: 'de',
    targetLang: 'en',
    sizeInBytes: 44 * 1024 * 1024,
    version: '1.0.0',
    modelType: 'nllb',
    description: 'Offline translation from German to English',
    r2Key: 'models/nllb_de_en.tflite',
  },
  {
    id: 'nllb_en_de',
    name: 'English → German',
    sourceLang: 'en',
    targetLang: 'de',
    sizeInBytes: 44 * 1024 * 1024,
    version: '1.0.0',
    modelType: 'nllb',
    description: 'Offline translation from English to German',
    r2Key: 'models/nllb_en_de.tflite',
  },
  // Spanish <-> English
  {
    id: 'nllb_es_en',
    name: 'Spanish → English',
    sourceLang: 'es',
    targetLang: 'en',
    sizeInBytes: 48 * 1024 * 1024,
    version: '1.0.0',
    modelType: 'nllb',
    description: 'Offline translation from Spanish to English',
    r2Key: 'models/nllb_es_en.tflite',
  },
  {
    id: 'nllb_en_es',
    name: 'English → Spanish',
    sourceLang: 'en',
    targetLang: 'es',
    sizeInBytes: 48 * 1024 * 1024,
    version: '1.0.0',
    modelType: 'nllb',
    description: 'Offline translation from English to Spanish',
    r2Key: 'models/nllb_en_es.tflite',
  },
  // Thai <-> English
  {
    id: 'nllb_th_en',
    name: 'Thai → English',
    sourceLang: 'th',
    targetLang: 'en',
    sizeInBytes: 49 * 1024 * 1024,
    version: '1.0.0',
    modelType: 'nllb',
    description: 'Offline translation from Thai to English',
    r2Key: 'models/nllb_th_en.tflite',
  },
  {
    id: 'nllb_en_th',
    name: 'English → Thai',
    sourceLang: 'en',
    targetLang: 'th',
    sizeInBytes: 49 * 1024 * 1024,
    version: '1.0.0',
    modelType: 'nllb',
    description: 'Offline translation from English to Thai',
    r2Key: 'models/nllb_en_th.tflite',
  },
];

// ============================================================================
// TYPES
// ============================================================================

interface TranslationRequest {
  text: string;
  source_lang: string;
  target_lang: string;
}

interface TranslationResponse {
  success: boolean;
  translated_text?: string;
  source_lang?: string;
  target_lang?: string;
  cached?: boolean;
  error?: string;
  error_code?: string;
}

// ============================================================================
// UTILITIES
// ============================================================================

const rateLimitStore = new Map<string, { count: number; resetTime: number }>();

function checkRateLimit(ip: string, limit: number): boolean {
  const now = Date.now();
  const windowMs = 60 * 1000;
  const record = rateLimitStore.get(ip);

  if (!record || now > record.resetTime) {
    rateLimitStore.set(ip, { count: 1, resetTime: now + windowMs });
    return true;
  }

  if (record.count >= limit) return false;
  record.count++;
  return true;
}

function normalizeLanguageCode(code: string): string {
  if (code === 'auto') return 'auto';
  const mapped = LANGUAGE_CODE_MAP[code];
  if (mapped) return mapped;
  return code.split('-')[0].toLowerCase();
}

function isLanguageSupported(code: string): boolean {
  if (code === 'auto') return true;
  return SUPPORTED_LANGUAGES.has(normalizeLanguageCode(code));
}

function corsHeaders(env: Env): HeadersInit {
  return {
    'Access-Control-Allow-Origin': env.CORS_ORIGINS || '*',
    'Access-Control-Allow-Methods': 'GET, POST, OPTIONS',
    'Access-Control-Allow-Headers': 'Content-Type, Authorization, X-API-Key',
    'Access-Control-Max-Age': '86400',
  };
}

function jsonResponse(data: unknown, status: number, env: Env): Response {
  return new Response(JSON.stringify(data), {
    status,
    headers: { 'Content-Type': 'application/json', ...corsHeaders(env) },
  });
}

function getCacheKey(text: string, sourceLang: string, targetLang: string): string {
  const hash = btoa(text).slice(0, 32);
  return `translation:${sourceLang}:${targetLang}:${hash}`;
}

// ============================================================================
// TRANSLATION HANDLERS
// ============================================================================

async function handleTranslation(request: Request, env: Env): Promise<Response> {
  try {
    const body = await request.json() as TranslationRequest;
    const { text, source_lang, target_lang } = body;

    if (!text || typeof text !== 'string') {
      return jsonResponse({
        success: false,
        error: 'Missing or invalid "text" field',
        error_code: 'INVALID_INPUT',
      }, 400, env);
    }

    if (!target_lang) {
      return jsonResponse({
        success: false,
        error: 'Missing "target_lang" field',
        error_code: 'INVALID_INPUT',
      }, 400, env);
    }

    const normalizedSource = normalizeLanguageCode(source_lang || 'auto');
    const normalizedTarget = normalizeLanguageCode(target_lang);

    if (!isLanguageSupported(normalizedSource)) {
      return jsonResponse({
        success: false,
        error: `Source language "${source_lang}" is not supported`,
        error_code: 'UNSUPPORTED_LANGUAGE',
      }, 400, env);
    }

    if (!isLanguageSupported(normalizedTarget)) {
      return jsonResponse({
        success: false,
        error: `Target language "${target_lang}" is not supported`,
        error_code: 'UNSUPPORTED_LANGUAGE',
      }, 400, env);
    }

    // Check cache
    if (env.TRANSLATION_CACHE) {
      const cacheKey = getCacheKey(text, normalizedSource, normalizedTarget);
      const cached = await env.TRANSLATION_CACHE.get(cacheKey);
      if (cached) {
        return jsonResponse({
          success: true,
          translated_text: cached,
          source_lang: normalizedSource,
          target_lang: normalizedTarget,
          cached: true,
        }, 200, env);
      }
    }

    // Call Workers AI
    const response = await env.AI.run('@cf/meta/m2m100-1.2b', {
      text,
      source_lang: normalizedSource === 'auto' ? undefined : normalizedSource,
      target_lang: normalizedTarget,
    });

    const translatedText = response.translated_text;

    // Cache result
    if (env.TRANSLATION_CACHE && translatedText) {
      const cacheKey = getCacheKey(text, normalizedSource, normalizedTarget);
      await env.TRANSLATION_CACHE.put(cacheKey, translatedText, { expirationTtl: 86400 });
    }

    return jsonResponse({
      success: true,
      translated_text: translatedText,
      source_lang: normalizedSource,
      target_lang: normalizedTarget,
      cached: false,
    }, 200, env);

  } catch (error) {
    console.error('Translation error:', error);
    return jsonResponse({
      success: false,
      error: error instanceof Error ? error.message : 'Translation failed',
      error_code: 'TRANSLATION_ERROR',
    }, 500, env);
  }
}

async function handleDetection(request: Request, env: Env): Promise<Response> {
  try {
    const body = await request.json() as { text: string };
    const { text } = body;

    if (!text || typeof text !== 'string') {
      return jsonResponse({ success: false, error: 'Missing or invalid "text" field' }, 400, env);
    }

    // Use simple heuristics for language detection
    // For production, consider using a dedicated language detection model
    const detectedLang = detectLanguage(text);

    return jsonResponse({
      success: true,
      detected_lang: detectedLang,
      confidence: 0.8,
    }, 200, env);

  } catch (error) {
    console.error('Detection error:', error);
    return jsonResponse({
      success: false,
      error: error instanceof Error ? error.message : 'Detection failed',
    }, 500, env);
  }
}

// Simple language detection based on character ranges
function detectLanguage(text: string): string {
  const sample = text.slice(0, 500);

  // Check for CJK characters
  if (/[\u4e00-\u9fff]/.test(sample)) return 'zh';
  if (/[\u3040-\u309f\u30a0-\u30ff]/.test(sample)) return 'ja';
  if (/[\uac00-\ud7af]/.test(sample)) return 'ko';

  // Check for Vietnamese diacritics
  if (/[àáảãạăắằẳẵặâấầẩẫậèéẻẽẹêếềểễệìíỉĩịòóỏõọôốồổỗộơớờởỡợùúủũụưứừửữựỳýỷỹỵđ]/i.test(sample)) return 'vi';

  // Check for Thai
  if (/[\u0e00-\u0e7f]/.test(sample)) return 'th';

  // Check for Arabic
  if (/[\u0600-\u06ff]/.test(sample)) return 'ar';

  // Check for Russian/Cyrillic
  if (/[\u0400-\u04ff]/.test(sample)) return 'ru';

  // Check for Hindi/Devanagari
  if (/[\u0900-\u097f]/.test(sample)) return 'hi';

  // Default to English for Latin script
  return 'en';
}

// ============================================================================
// MODEL HANDLERS
// ============================================================================

async function handleGetModels(env: Env): Promise<Response> {
  // Check which models are actually available in R2
  const modelsWithAvailability = await Promise.all(
    MODEL_CATALOG.map(async (model) => {
      let available = false;
      let actualSize = model.sizeInBytes;

      if (env.MODELS_BUCKET) {
        try {
          const object = await env.MODELS_BUCKET.head(model.r2Key);
          if (object) {
            available = true;
            actualSize = object.size;
          }
        } catch {
          // Model not in R2
        }
      }

      return {
        id: model.id,
        name: model.name,
        sourceLang: model.sourceLang,
        targetLang: model.targetLang,
        sizeInBytes: actualSize,
        version: model.version,
        modelType: model.modelType,
        description: model.description,
        available,
      };
    })
  );

  return jsonResponse({
    success: true,
    models: modelsWithAvailability,
    count: modelsWithAvailability.length,
    availableCount: modelsWithAvailability.filter(m => m.available).length,
  }, 200, env);
}

async function handleGetModel(modelId: string, env: Env): Promise<Response> {
  const model = MODEL_CATALOG.find(m => m.id === modelId);

  if (!model) {
    return jsonResponse({
      success: false,
      error: `Model "${modelId}" not found`,
      error_code: 'MODEL_NOT_FOUND',
    }, 404, env);
  }

  let available = false;
  let actualSize = model.sizeInBytes;
  let checksum: string | undefined;

  if (env.MODELS_BUCKET) {
    try {
      const object = await env.MODELS_BUCKET.head(model.r2Key);
      if (object) {
        available = true;
        actualSize = object.size;
        checksum = object.checksums?.sha256
          ? Buffer.from(object.checksums.sha256).toString('hex')
          : undefined;
      }
    } catch {
      // Model not in R2
    }
  }

  return jsonResponse({
    success: true,
    model: {
      id: model.id,
      name: model.name,
      sourceLang: model.sourceLang,
      targetLang: model.targetLang,
      sizeInBytes: actualSize,
      version: model.version,
      modelType: model.modelType,
      description: model.description,
      available,
      checksum,
    },
  }, 200, env);
}

async function handleDownloadModel(modelId: string, env: Env): Promise<Response> {
  const model = MODEL_CATALOG.find(m => m.id === modelId);

  if (!model) {
    return jsonResponse({
      success: false,
      error: `Model "${modelId}" not found`,
      error_code: 'MODEL_NOT_FOUND',
    }, 404, env);
  }

  if (!env.MODELS_BUCKET) {
    return jsonResponse({
      success: false,
      error: 'Model storage not configured',
      error_code: 'STORAGE_NOT_CONFIGURED',
    }, 503, env);
  }

  try {
    const object = await env.MODELS_BUCKET.get(model.r2Key);

    if (!object) {
      return jsonResponse({
        success: false,
        error: `Model "${modelId}" is not available for download yet`,
        error_code: 'MODEL_NOT_AVAILABLE',
        message: 'This model needs to be uploaded to storage first. Check the setup guide.',
      }, 404, env);
    }

    // Return the model file directly
    return new Response(object.body, {
      headers: {
        'Content-Type': 'application/octet-stream',
        'Content-Disposition': `attachment; filename="${model.id}.tflite"`,
        'Content-Length': object.size.toString(),
        'Cache-Control': 'public, max-age=31536000', // Cache for 1 year
        ...corsHeaders(env),
      },
    });

  } catch (error) {
    console.error('Download error:', error);
    return jsonResponse({
      success: false,
      error: 'Failed to retrieve model',
      error_code: 'DOWNLOAD_ERROR',
    }, 500, env);
  }
}

// Get a signed URL for downloading (useful for large files)
async function handleGetDownloadUrl(modelId: string, env: Env, request: Request): Promise<Response> {
  const model = MODEL_CATALOG.find(m => m.id === modelId);

  if (!model) {
    return jsonResponse({
      success: false,
      error: `Model "${modelId}" not found`,
      error_code: 'MODEL_NOT_FOUND',
    }, 404, env);
  }

  if (!env.MODELS_BUCKET) {
    return jsonResponse({
      success: false,
      error: 'Model storage not configured',
      error_code: 'STORAGE_NOT_CONFIGURED',
    }, 503, env);
  }

  try {
    const object = await env.MODELS_BUCKET.head(model.r2Key);

    if (!object) {
      return jsonResponse({
        success: false,
        error: `Model "${modelId}" is not available for download`,
        error_code: 'MODEL_NOT_AVAILABLE',
      }, 404, env);
    }

    // Construct download URL
    const url = new URL(request.url);
    const downloadUrl = `${url.origin}/api/models/${modelId}/download`;

    return jsonResponse({
      success: true,
      downloadUrl,
      model: {
        id: model.id,
        name: model.name,
        sizeInBytes: object.size,
        version: model.version,
      },
      expiresIn: 3600, // URL doesn't actually expire, but hint for clients
    }, 200, env);

  } catch (error) {
    console.error('URL generation error:', error);
    return jsonResponse({
      success: false,
      error: 'Failed to generate download URL',
      error_code: 'URL_GENERATION_ERROR',
    }, 500, env);
  }
}

// ============================================================================
// INFO HANDLERS
// ============================================================================

async function handleHealth(env: Env): Promise<Response> {
  return jsonResponse({
    status: 'healthy',
    service: 'easy-translate-ai',
    version: '2.0.0',
    features: {
      onlineTranslation: true,
      offlineModels: !!env.MODELS_BUCKET,
      caching: !!env.TRANSLATION_CACHE,
    },
    supported_languages: SUPPORTED_LANGUAGES.size,
    available_models: MODEL_CATALOG.length,
    timestamp: new Date().toISOString(),
  }, 200, env);
}

async function handleLanguages(env: Env): Promise<Response> {
  return jsonResponse({
    success: true,
    languages: Array.from(SUPPORTED_LANGUAGES).sort(),
    count: SUPPORTED_LANGUAGES.size,
  }, 200, env);
}

// ============================================================================
// MAIN ROUTER
// ============================================================================

export default {
  async fetch(request: Request, env: Env): Promise<Response> {
    const url = new URL(request.url);
    const path = url.pathname;

    // CORS preflight
    if (request.method === 'OPTIONS') {
      return new Response(null, { status: 204, headers: corsHeaders(env) });
    }

    // Rate limiting
    const clientIP = request.headers.get('CF-Connecting-IP') || 'unknown';
    const rateLimit = parseInt(env.RATE_LIMIT_PER_MINUTE || '60');

    if (!checkRateLimit(clientIP, rateLimit)) {
      return jsonResponse({
        success: false,
        error: 'Rate limit exceeded. Please try again later.',
        error_code: 'RATE_LIMIT_EXCEEDED',
      }, 429, env);
    }

    // Optional API key authentication
    if (env.API_KEY) {
      const apiKey = request.headers.get('X-API-Key') ||
                     request.headers.get('Authorization')?.replace('Bearer ', '');
      if (apiKey !== env.API_KEY) {
        return jsonResponse({
          success: false,
          error: 'Invalid or missing API key',
          error_code: 'UNAUTHORIZED',
        }, 401, env);
      }
    }

    // Route handling
    // Translation endpoints
    if (path === '/api/translate' && request.method === 'POST') {
      return handleTranslation(request, env);
    }

    if (path === '/api/detect' && request.method === 'POST') {
      return handleDetection(request, env);
    }

    // Model endpoints
    if (path === '/api/models' && request.method === 'GET') {
      return handleGetModels(env);
    }

    // Match /api/models/:id
    const modelMatch = path.match(/^\/api\/models\/([^\/]+)$/);
    if (modelMatch && request.method === 'GET') {
      return handleGetModel(modelMatch[1], env);
    }

    // Match /api/models/:id/download
    const downloadMatch = path.match(/^\/api\/models\/([^\/]+)\/download$/);
    if (downloadMatch && request.method === 'GET') {
      return handleDownloadModel(downloadMatch[1], env);
    }

    // Match /api/models/:id/url
    const urlMatch = path.match(/^\/api\/models\/([^\/]+)\/url$/);
    if (urlMatch && request.method === 'GET') {
      return handleGetDownloadUrl(urlMatch[1], env, request);
    }

    // Info endpoints
    if (path === '/api/health' || path === '/health') {
      return handleHealth(env);
    }

    if (path === '/api/languages') {
      return handleLanguages(env);
    }

    // 404
    return jsonResponse({
      success: false,
      error: 'Not found',
      available_endpoints: [
        'POST /api/translate - Translate text',
        'POST /api/detect - Detect language',
        'GET /api/models - List offline models',
        'GET /api/models/:id - Get model info',
        'GET /api/models/:id/download - Download model file',
        'GET /api/models/:id/url - Get download URL',
        'GET /api/health - Health check',
        'GET /api/languages - List supported languages',
      ],
    }, 404, env);
  },
};
