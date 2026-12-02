# FinCouple — regole R8 per le build release.

# google_mlkit_text_recognition referenzia i riconoscitori opzionali per altri
# alfabeti (cinese, devanagari, giapponese, coreano). FinCouple usa solo quello
# latino, quindi le relative classi non sono incluse nell'APK.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
