# MedQuest Pro — Prototype 0.1.0

A responsive medical MCQ practice and CBT prototype.

## Run locally

The fastest option is to serve this folder with any static web server, for example:

```bash
python -m http.server 8000
```

Then open `http://localhost:8000`.

You can also open `index.html` directly, but PDF.js and the PWA manifest work most reliably over localhost/HTTPS.

## Included in this first build

- Responsive dashboard and navigation
- All-subject catalogue (preclinical, para-clinical and clinical categories represented)
- Sample question bank with practice mode and instant feedback
- Timed CBT simulation with question palette, answer selection, review flags and auto-submit
- Bookmarks and incorrect-answer lists
- Basic performance analytics and exam history
- Browser-local persistence using localStorage
- PDF text extraction using PDF.js CDN; extracted text can be downloaded
- Light/dark appearance toggle

## Current limitations — important

This is a frontend prototype, not yet a production multi-user platform. It does not currently include Supabase authentication, cloud synchronization, server-side storage, automatic reliable MCQ parsing, OCR for scanned PDFs, or verified automatic answer-key extraction. PDF text is extracted for inspection only; it is not silently converted into published MCQs. Add those features in the next development phase before using it as a complete university question-bank system.

The sample questions are demonstration content and must not be treated as an authoritative medical question bank.

## Next implementation milestones

1. Add Supabase project, schema, authentication and row-level security.
2. Add secure PDF storage and import-job records.
3. Implement a review-first parser that preserves exact question text, numbering, option order, source page and embedded images.
4. Add manual answer-key verification and question publishing workflow.
5. Add persistent user attempts, revision scheduling and cloud analytics.
6. Add automated tests for scoring, timers, imports and question integrity.

## Suggested production database model

See `supabase/schema.sql` for the initial relational schema.
