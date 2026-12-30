# PdfBox-Android loads fonts and encodings by name and has optional JPEG 2000 support it doesn't ship.
-keep class com.tom_roush.pdfbox.** { *; }
-keep class com.tom_roush.fontbox.** { *; }
-dontwarn com.gemalto.jp2.**
-dontwarn com.tom_roush.pdfbox.**
# ML Kit finds its bundled face, text and barcode models by reflection; R8 full mode strips them
# ("getClass() on a null object" from Blur Faces in release builds only).
-keep class com.google.mlkit.** { *; }
-keep class com.google.android.gms.internal.mlkit_vision_** { *; }
-keep class com.google.android.odml.** { *; }
