# VOICE_TEST_GUIDE.md — Evaluating Provisional Hindi/Hinglish AI Voices

## 1. Running the Voice Pipeline
From `TERAHVI/`:
```powershell
& "$env:LOCALAPPDATA\Programs\Python\Python312\python.exe" tools\voice_pipeline\generate_voice_samples.py
```
Outputs are saved under `assets/audio/voice_samples/` alongside `voice_manifest.json`.

## 2. Test Coverage Matrix
Every run generates and normalizes provisional samples testing:
1. **Natural Hindi (`hi-IN`):** Dadi (`"Beta, khana thanda ho raha hai"`), Panditji, Kamla.
2. **Hindi-English Code-Switching:** Aarav (`"Dadi, I was eighteen when I left."`).
3. **Regional Warmth & Humour:** Chotu (`"Bhaiya, kal raat main aapko bazaar mein dekha tha"`), Kaka.
4. **Emotional Shifts:** Meera (`"Tumhare ghar mein ab koi rehta nahi"`), Devendra's tired confession.
5. **Whispering / Low Energy:** Child whisper (`"Peechhe mat band karna"`).
6. **Crying / Cracked Delivery:** 1986 child confession (`"Maine darwaza band kar diya tha"`).
7. **Telephone Filtering:** Rotary phone call (`300Hz–3000Hz` narrow bandpass + subtle line crackle: `"Dev? Ab toh khol de."`).
8. **Vintage Nagra Tape Distortion:** Magnetic flutter + soft saturation + oxide hiss (`14TH DAY` splice).

## 3. Quality Review Checklist (For Future Hindi Editor / Consultant)
- [ ] **Pronunciation:** Check nasal vowels (*mein*, *hain*, *nahi*) and retroflex consonants (*kothi*, *thanda*, *terahvi*). Where `edge-tts` mispronounces Romanized Hinglish, swap input text to **Devanagari script** (`बेटा, खाना ठंडा हो रहा है`) for dramatically cleaner Hindi inflection.
- [ ] **Pacing & Pauses:** Verify pause tags (`...` / `<break>` or FFmpeg silence padding) feel deliberate rather than rushed.
- [ ] **Loudness Consistency:** Confirm whispers remain intelligible at `-16 LUFS` without clipping.
