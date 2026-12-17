Fonts in this folder are used only for generating the PDF stats report
(lib/services/pdf_report_service.dart), not the app UI.

- DejaVuSans.ttf / DejaVuSans-Bold.ttf: DejaVu Fonts, Bitstream Vera
  License (free, redistributable). Subset to Latin + extended Latin +
  general punctuation ranges needed for en/tr/es labels.
- NotoSansArabic.ttf, NotoSansBengali.ttf, NotoSansDevanagari.ttf:
  Google Noto Fonts, SIL Open Font License 1.1 (free, redistributable).
  Each instantiated to a static Regular weight and subset to its own
  Unicode block + basic Latin, to keep asset size down.
