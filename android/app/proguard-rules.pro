# FinCouple — regole R8 per le build release.
#
# Firebase (Auth, Firestore, Storage) e i plugin FlutterFire includono le
# proprie regole "consumer": la build release con Firebase + ML Kit è stata
# verificata (compilazione R8 e avvio su emulatore) senza regole aggiuntive.

# google_mlkit_text_recognition referenzia i riconoscitori opzionali per altri
# alfabeti (cinese, devanagari, giapponese, coreano). FinCouple usa solo quello
# latino, quindi le relative classi non sono incluse nell'APK.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
