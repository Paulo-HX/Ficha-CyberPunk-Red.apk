# Regras base de ofuscação/preservação para builds release Android.
-keepattributes *Annotation*
-keepclassmembers class * {
    @android.webkit.JavascriptInterface <methods>;
}
