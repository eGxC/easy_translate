# Easy Translate AI - Backend

Production-ready translation backend using Cloudflare Workers. Provides both **online AI translation** (100+ languages) and **offline model serving** for mobile apps.

## Architecture Overview

```
┌─────────────────────────────────────────────────────────────┐
│                    Cloudflare Edge Network                   │
├─────────────────────────────────────────────────────────────┤
│  ┌─────────────────┐  ┌─────────────────┐  ┌─────────────┐  │
│  │ Workers AI      │  │ R2 Storage      │  │ KV Cache    │  │
│  │ (M2M100-1.2B)   │  │ (Model Files)   │  │ (Optional)  │  │
│  │                 │  │                 │  │             │  │
│  │ • Translation   │  │ • TFLite models │  │ • Response  │  │
│  │ • 100+ langs    │  │ • No egress fee │  │   caching   │  │
│  └─────────────────┘  └─────────────────┘  └─────────────┘  │
│                              │                               │
│                    ┌─────────▼─────────┐                    │
│                    │ Cloudflare Worker │                    │
│                    │  (API Router)     │                    │
│                    └─────────┬─────────┘                    │
└──────────────────────────────┼──────────────────────────────┘
                               │
                    ┌──────────▼──────────┐
                    │   Flutter App       │
                    │   (Mobile Client)   │
                    └─────────────────────┘
```

## Cost Analysis (Startup Friendly)

| Component | Free Tier | Paid Tier |
|-----------|-----------|-----------|
| **Workers** | 100K req/day | $5/mo unlimited |
| **Workers AI** | 10K neurons/day (~20 translations) | $0.011/1K neurons |
| **R2 Storage** | 10GB storage, 10M reads | $0.015/GB/mo |
| **R2 Egress** | **FREE** (no bandwidth fees!) | **FREE** |
| **KV Cache** | 100K reads/day | $0.50/M reads |

**Monthly estimate for 10K users:** ~$15-30/month

## Quick Start

### 1. Prerequisites

```bash
# Install Wrangler CLI
npm install -g wrangler

# Login to Cloudflare
wrangler login
```

### 2. Setup

```bash
cd cloudflare-worker
npm install

# Create R2 bucket for model storage
wrangler r2 bucket create easytranslate-models

# (Optional) Create KV namespace for caching
wrangler kv:namespace create TRANSLATION_CACHE
# Add the ID to wrangler.toml
```

### 3. Deploy

```bash
# Development
npm run dev

# Production
npm run deploy
```

## API Endpoints

### Translation (Online)

```bash
# Translate text
curl -X POST https://your-worker.workers.dev/api/translate \
  -H "Content-Type: application/json" \
  -d '{"text": "Hello world", "source_lang": "en", "target_lang": "vi"}'

# Response
{
  "success": true,
  "translated_text": "Xin chào thế giới",
  "source_lang": "en",
  "target_lang": "vi",
  "cached": false
}
```

### Language Detection

```bash
curl -X POST https://your-worker.workers.dev/api/detect \
  -H "Content-Type: application/json" \
  -d '{"text": "Xin chào thế giới"}'

# Response
{
  "success": true,
  "detected_lang": "vi",
  "confidence": 0.8
}
```

### Offline Models

```bash
# List all models
curl https://your-worker.workers.dev/api/models

# Get specific model info
curl https://your-worker.workers.dev/api/models/nllb_vi_en

# Download model file
curl -O https://your-worker.workers.dev/api/models/nllb_vi_en/download
```

---

# Getting Offline Translation Models

## Option 1: Use Online Translation Only (Recommended for MVP)

The Workers AI M2M100 model already supports 100+ languages with high quality. For most apps, this is sufficient:

**Pros:**
- Zero model management
- Always up-to-date
- No storage costs
- Works immediately

**Cons:**
- Requires internet connection
- ~500ms latency per request

## Option 2: Google ML Kit (Mobile-Native, Free)

For true offline translation on mobile, use Google's ML Kit:

```yaml
# pubspec.yaml
dependencies:
  google_mlkit_translation: ^0.11.0
```

**Supported offline languages:** 59 languages
**Model size:** ~30MB per language pair

This is what your app's `OfflineTranslationService` should use.

## Option 3: Convert NLLB to TFLite (Advanced)

If you need custom offline models, here's how to convert Meta's NLLB:

### Step 1: Download NLLB from HuggingFace

```python
# convert_nllb.py
from transformers import AutoModelForSeq2SeqLM, AutoTokenizer
import torch

# Use distilled version (smaller)
model_name = "facebook/nllb-200-distilled-600M"

print("Downloading model...")
model = AutoModelForSeq2SeqLM.from_pretrained(model_name)
tokenizer = AutoTokenizer.from_pretrained(model_name)

print(f"Model size: {sum(p.numel() for p in model.parameters()) / 1e6:.1f}M parameters")
```

### Step 2: Export to ONNX

```python
import torch.onnx

# Create dummy input
dummy_input = tokenizer("Hello world", return_tensors="pt")

# Export
torch.onnx.export(
    model,
    (dummy_input["input_ids"], dummy_input["attention_mask"]),
    "nllb_vi_en.onnx",
    opset_version=14,
    input_names=["input_ids", "attention_mask"],
    output_names=["output"],
    dynamic_axes={
        "input_ids": {0: "batch", 1: "sequence"},
        "attention_mask": {0: "batch", 1: "sequence"},
        "output": {0: "batch", 1: "sequence"}
    }
)
```

### Step 3: Convert ONNX to TFLite

```python
import onnx
from onnx_tf.backend import prepare
import tensorflow as tf

# Load ONNX model
onnx_model = onnx.load("nllb_vi_en.onnx")
tf_rep = prepare(onnx_model)

# Export as TensorFlow SavedModel
tf_rep.export_graph("nllb_vi_en_tf")

# Convert to TFLite
converter = tf.lite.TFLiteConverter.from_saved_model("nllb_vi_en_tf")
converter.optimizations = [tf.lite.Optimize.DEFAULT]
converter.target_spec.supported_types = [tf.float16]  # Quantize

tflite_model = converter.convert()

with open("nllb_vi_en.tflite", "wb") as f:
    f.write(tflite_model)

print(f"TFLite model size: {len(tflite_model) / 1024 / 1024:.1f} MB")
```

### Step 4: Upload to R2

```bash
# Upload model to R2
wrangler r2 object put easytranslate-models/models/nllb_vi_en.tflite \
  --file=./nllb_vi_en.tflite

# Verify
wrangler r2 object list easytranslate-models
```

## Reality Check: TFLite Translation Models

**Important:** Converting full NLLB to TFLite for mobile is challenging:

| Challenge | Reality |
|-----------|---------|
| Model Size | 600MB → ~150MB after quantization (still large) |
| Inference Speed | Slow on mobile (2-5 seconds per translation) |
| Memory Usage | High RAM requirement (~500MB) |
| Tokenizer | Needs SentencePiece integration |

**Recommendation:** For production apps, use a hybrid approach:
1. **Online first** - Use Workers AI for best quality
2. **ML Kit fallback** - For common language pairs when offline
3. **Custom TFLite** - Only if you have specific requirements

---

## Flutter Integration

Update your app to use this backend:

```dart
// lib/core/constants/api_constants.dart
class ApiConstants {
  static const String translationApiUrl =
    'https://easy-translate-ai.your-subdomain.workers.dev';

  // Optional API key
  static const String? apiKey = null; // or 'your-secret-key'
}
```

```dart
// Example usage
final response = await http.post(
  Uri.parse('${ApiConstants.translationApiUrl}/api/translate'),
  headers: {
    'Content-Type': 'application/json',
    if (ApiConstants.apiKey != null)
      'X-API-Key': ApiConstants.apiKey!,
  },
  body: jsonEncode({
    'text': 'Hello world',
    'source_lang': 'en',
    'target_lang': 'vi',
  }),
);
```

---

## Security

### API Key Authentication

```bash
# Set API key secret
wrangler secret put API_KEY
# Enter: your-secret-api-key
```

### Rate Limiting

Built-in rate limiting: 60 requests/minute per IP (configurable in wrangler.toml)

### CORS

Default: Allow all origins (`*`)
For production, restrict to your app's domain in wrangler.toml

---

## Monitoring

### Health Check

```bash
curl https://your-worker.workers.dev/api/health

{
  "status": "healthy",
  "service": "easy-translate-ai",
  "version": "2.0.0",
  "features": {
    "onlineTranslation": true,
    "offlineModels": true,
    "caching": false
  },
  "supported_languages": 100,
  "available_models": 16
}
```

### Cloudflare Dashboard

Monitor requests, errors, and performance at:
https://dash.cloudflare.com → Workers & Pages → easy-translate-ai

---

## Troubleshooting

### "Model not available for download"

Models need to be uploaded to R2 first. See "Getting Offline Translation Models" section.

### "Rate limit exceeded"

Wait 1 minute or increase `RATE_LIMIT_PER_MINUTE` in wrangler.toml.

### Workers AI errors

Check your Cloudflare plan includes Workers AI. Free tier has limited neurons/day.

---

## License

MIT
