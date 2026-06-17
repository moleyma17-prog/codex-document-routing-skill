# Sample Prompts

## Native-first routing

`Read this PDF and summarize the main points. Use native handling first unless extraction quality is poor.`

## Explicit MarkItDown request

`Convert this PDF to Markdown with MarkItDown and keep the table structure if possible.`

## Weak native extraction

`The text I got from this PDF looks garbled. Try a better fallback and tell me why you switched.`

## OCR route

`This scanned PDF is image-heavy. Use OCR if needed and keep a raw result plus a cleaned helper result.`

## Azure CU route

`This report has tables, captions, and layout that matter. Use a higher-fidelity route if the standard extraction is insufficient.`
