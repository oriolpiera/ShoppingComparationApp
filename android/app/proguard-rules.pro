# google_mlkit_text_recognition references optional non-Latin script recognizers
# at compile time that are not bundled with the app. Shelf-label OCR only uses
# the Latin recognizer, so suppress R8 errors for the missing optional classes.
-dontwarn com.google.mlkit.vision.text.chinese.**
-dontwarn com.google.mlkit.vision.text.devanagari.**
-dontwarn com.google.mlkit.vision.text.japanese.**
-dontwarn com.google.mlkit.vision.text.korean.**
