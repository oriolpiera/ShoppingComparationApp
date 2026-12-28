# Issue #37 research spike: shelf-label OCR

Status: approved for **Android only** and implemented behind the OCR/capture ports.
iOS and web remain out of scope for this change.

Issue: <https://github.com/oriolpiera/ShoppingComparationApp/issues/37>

## Problem

Capture a product and price directly from a supermarket shelf label photo, then let the
user review the extracted values before saving a Price Record.

Existing capture paths in this repo:

- `ProductItemsPage` has fresh product capture (`name`, `family`, `supermarket`, `price`,
  `quantity`, `unitType`) and a barcode scan action.
- `BarcodeMatchesPage` handles barcode-first capture/registration.
- `MobileScannerPort.scanBarcode` currently works only on Android; other platforms return
  `null` and fall back to manual barcode entry.
- The repo has generated `android/` and `web/` directories; there is no `ios/` directory yet.
- The domain requires `name`, `family`, `supermarket`, `price`, `quantity`, and a compatible
  measurement unit. `Product Family` and `Supermarket` are app concepts, not shelf-label data.

## OCR options and platform constraints

| Option | Platforms | Pros | Constraints / decision |
| --- | --- | --- | --- |
| **Google ML Kit Text Recognition v2 via `google_mlkit_text_recognition`** | Android, iOS only | On-device, fast, works offline with bundled model, Latin script covers Spanish and Catalan, returns lines/blocks/bounding boxes/confidence (confidence on Android) | No web support. Plugin 1.0.3 requires Dart `^3.12.0` / Flutter `>=3.44.0` (current toolchain is Flutter 3.44.0 / Dart 3.12.0). Android bundled Latin model (`com.google.mlkit:text-recognition:16.0.1`) adds about 4 MB per script per architecture. Official Android setup says API 23+; project default minSdk is 24. iOS needs iOS 15+, Xcode 15.3+, SwiftPM linker flags, and `LatinOCRResources.bundle`. **Recommended for mobile.** |
| **Tesseract.js** | Web (browser WASM), also Node | Pure browser OCR, Apache-2.0, no server needed | Downloads WASM + language data; lower accuracy on glossy/angled shelf labels; requires a JS interop layer and worker/preprocessing work. Mobile scanner is already Android-only and web has no OCR today. **Deferred for web.** |
| **Cloud OCR (e.g. Google Cloud Vision)** | Any with network | High accuracy potential | Needs network, API keys, cost, privacy review; conflicts with offline-first/local-data goals. **Rejected.** |
| **Native Tesseract plugin (`flutter_tesseract_ocr` / `tesseract_ocr`)** | Mobile | Open source | Large traineddata/model payload and extra native packaging compared with ML Kit. **Fallback only, not first choice.** |

### Platform decision (approved)

1. **Android only** for this implementation. This matches the existing barcode scanner
   and project setup.
2. **iOS deferred.** The OCR/capture ports stay platform-agnostic so the same
   `google_mlkit_text_recognition` adapter can be enabled later once an `ios/` target is
   generated.
3. **Web deferred.** The UI shows an unsupported-platform message; a future web adapter
   could use Tesseract.js if web OCR becomes a requirement. Do not add cloud OCR.
4. **Image capture:** `image_picker` for a camera photo and gallery pick (for easier
   testing/retakes). It is declared direct now and was already present transitively via
   `flutter_zxing` 2.4.0. Android already declares `CAMERA` permission in its manifest.
5. **Offline/privacy:** bundled ML Kit model means OCR runs on-device without network.
   Temporary capture files are deleted after recognition/leaving the review page; no
   photos or raw OCR text are logged or persisted.

### Dependency approval needed (AGENTS.md)

- Add `google_mlkit_text_recognition: ^1.0.3` (new dependency; brings ML Kit).
- Promote `image_picker: ^1.2.4` to a direct dependency (already present transitively;
  no new package tree).
- Raise the declared Dart SDK floor in `pubspec.yaml` from `>=3.4.0` to match the plugin's
  `^3.12.0` requirement, or verify the project policy for minimum SDK support.
- Android plugin/build settings already match the required compile/target 36 and minSdk >= 23.
- iOS setup is out of scope until `ios/` exists; capture the required Info.plist camera/
  photo-library usage strings and ML Kit resource setup in that follow-up.

## Fields to extract

| Field | Extract from label? | Destination | Notes |
| --- | --- | --- | --- |
| **Product name** | Yes | Prefill `name` | Choose the best non-price, non-noise alphabetic line(s); strip promo/price/date noise. Always editable. |
| **Price** | Yes, primary | Prefill `price` | Parse comma or dot decimals, currency symbols/variants (`€`, `EUR`), and explicit price labels (`PVP`, `Precio`, `Preu`, `IVA incluido`, etc.). Never confuse unit price with selling price. |
| **Package quantity + unit** | Yes when clear | Prefill `quantity` + `unitType` | Map `g`, `kg`, `ml`, `cl` (convert to ml), `L`/`l`, and package/piece markers (`ud`, `uds`, `unidad`, `pieza`, `pack`) to existing units. Multipacks such as `6 x 33 cl` are low confidence and should be flagged, not silently converted. |
| **Unit price** (`€/kg`, `€/L`, `€/ud`) | Yes, validation only | Never auto-fill main price | Show computed `price / quantity` and compare with printed unit price; display a non-blocking warning when inconsistent (e.g. wrong package size or misread price). |
| **Barcode** | No in first slice | — | Do not OCR barcodes into product identity: shelf labels can contain internal codes and OCR digit errors are costly. Keep the existing barcode scan path separate. A later slice may offer a checksum-valid EAN candidate as an optional suggestion. |
| **Product Family** | No | User selects/creates in form | Shelf labels do not contain the app's canonical family boundary. Keep existing family autocomplete and Reuse-first Family Matching; never auto-create a family from OCR text. |
| **Supermarket** | No | Last-used supermarket default | Follow existing `Last-used Supermarket Default` behavior and selector. |
| **Brand** | Not separately | Part of edited name if present | Existing capture form has no separate brand field; avoid adding one in this slice. |

If quantity is not visible, leave the field unfilled (or clearly require confirmation)
rather than guessing package size. The user must explicitly save; OCR is only a prefill.

## Parsing design

Keep parsing pure Dart and independent from ML Kit/Flutter:

```text
lib/features/products/
  domain/label_ocr/
    label_ocr_port.dart          # OCR lines/boxes/confidence contract
    label_extraction.dart        # draft, candidates, warnings
    shelf_label_parser.dart      # deterministic parsing rules
  data/label_ocr/
    ml_kit_label_ocr_port.dart   # Android/iOS adapter + temp image cleanup
  application/
    label_capture_controller.dart
  presentation/
    label_capture_page.dart      # capture/review confirmation UI
```

Input to the parser: OCR lines in reading order with text, bounding box, and optional
confidence (Android only for confidence). Proposed rules:

1. **Normalize text:** trim/collapse whitespace, preserve Catalan/Spanish characters,
   normalize currency spacing. Apply OCR digit-confusion fixes only inside numeric tokens
   (`O`/`o` -> `0`, `I`/`l` -> `1`, `S` -> `5`) to avoid corrupting product names.
2. **Find price candidates:** decimal numbers with two decimals, supporting `,` and `.`,
   optional thousands separators, optional `€`/`EUR` prefix or suffix. Exclude long digit
   runs (barcodes), percentages, dates, and numbers attached to package units.
3. **Separate primary price vs unit price:** identify unit-price patterns containing
   `/kg`, `/g`, `/l`, `/ml`, `/ud`, `/unidad`, `/pieza`, or `preu/kg`/`precio/kg`. Exclude
   those from the main price. Rank remaining candidates by explicit price cues, currency
   symbol proximity, and confidence; expose all candidates if ambiguous instead of
   silently choosing.
4. **Extract quantity and unit:** match number + unit (`500 g`, `1,5 L`, `330 ml`,
   `6 ud`, `pack 4`); convert `cl` to `ml`; treat multipack `N x M unit` as low confidence
   and require user correction.
5. **Extract name:** choose the line(s) with the strongest alphabetic content, excluding
   price, unit-price, quantity, barcode/date, and promotional noise (`OFERTA`, `2x1`,
   `-20%`, `PVP`, `IVA`, `DTO.`, etc.). Prefer one or two adjacent lines and keep the text
   editable.
6. **Validate:** compute `price / quantity` and compare with extracted unit price using a
   small tolerance (for example, 5–10% or rounding tolerance); emit a warning rather than
   blocking save. Emit field-level warnings for missing price, ambiguous price candidates,
   missing quantity, multipack, or low-confidence lines.
7. **Never throw away input on failure:** if OCR yields no usable price/name, still open the
   review UI with blank/prefilled best-effort fields and a retry path.

## Confirmation UX

Entry point: add a localized **“Scan label”** action on `ProductItemsPage` near the
existing barcode scan action, with accessible tooltip and icon. On platforms without an
OCR adapter (web now, iOS until built), hide or show a clear “not available on this
platform” message; do not fail silently.

Flow after taking a photo:

1. Capture via camera (or gallery for testing), show a short hint such as filling the
   frame, avoiding glare, and holding steady.
2. Run OCR on a non-UI isolate/task; show progress, then show the review screen with the
   captured image preview (or thumbnail) and extracted fields.
3. Review form (scrollable full-screen page or large bottom sheet):
   - `Product name` (prefilled/editable)
   - `Product family` (existing autocomplete, required, never auto-created)
   - `Supermarket` (last-used default, editable)
   - `Price` (prefilled/editable; highlight warnings/alternatives)
   - `Quantity` and `Unit type` (prefilled/editable; include `g` and `ml` in the choices —
     the domain already supports them, even though the current form exposes only `kg`, `L`,
     `unit`)
   - Optional read-only computed unit price and printed unit-price mismatch warning
   - Expandable **“Recognized text”** section showing raw OCR lines/confidence for trust
     and debugging
4. Actions: **Retake**, **Cancel**, **Save**. Saving uses the same validation and
   fresh-capture persistence rules as manual capture; only an explicit Save creates a
   Price Record. Show the same success/refresh behavior as existing capture, with new
   strings in both `app_en.arb` and `app_ca.arb`.

## Testing plan

- **Parser unit tests (pure Dart, deterministic fixtures):** Spanish/Catalan labels, comma
  decimals, currency variants, `€/kg` vs selling price, quantities in g/ml/cl/L/unit,
  multipacks, barcodes/dates/percentages ignored, noisy OCR, multiple price candidates,
  missing price, unit-price mismatch warning.
- **Controller tests:** fake `LabelOcrPort` and image source; cancellation, OCR failure,
  empty result, cleanup of temporary file, no save before confirmation.
- **Widget tests:** review page prefill/edit/validation, warnings, expandable raw text,
  retake, cancel, save; family autocomplete and supermarket default; both locales.
- **Android device/emulator smoke:** ML Kit plugin + camera capture on real shelf labels;
  measure release APK size impact and OCR latency. ML Kit/plugin code stays behind the
  port so unit/widget tests never invoke it.

## Implementation status

Implemented in this change:

- Dependencies: `google_mlkit_text_recognition ^1.0.3`, direct `image_picker ^1.2.4`;
  Dart SDK floor raised to `>=3.12.0` to match the plugin requirement.
- Domain: pure `ShelfLabelParser`, extraction draft/warnings, OCR/photo ports.
- Data: `MlKitLabelOcrPort` (Android-only support check), `ImagePickerLabelPhotoSource`,
  conditional temporary-photo cleanup.
- Application: `LabelCaptureService` orchestration and cleanup on OCR failure.
- Presentation: `LabelCapturePage` capture/review flow with warnings, alternate price
  chips, image preview, raw recognized text, unit choices including `g`/`ml`, and an
  Android-only “Scan shelf label” action on `ProductItemsPage`.
- Localization: new strings in English and Catalan.
- Tests: parser unit tests, capture-service tests, review-page widget tests, and
  ProductItemsPage label-scan integration widget tests.

Still follow-up work: on-device shelf-label validation/parser tuning and APK size/latency
measurement on an Android device; iOS/web adapters only if requested later.

## Review learnings applied

Greptile review of the initial implementation surfaced behaviors now covered by docs and
tests:

- Shelf-label captures default to `packaged` Purchase Mode; the review screen exposes an
  opt-in **Fresh product** switch for weighted/piece semantics.
- Unit-price layouts include `12,50 €/kg`, `€/kg 12,50`, `12,50 /kg`, and `preu/kg 4,50`;
  all are excluded before selling-price extraction.
- Millilitres (`ml`) infer the `liter` Shopping Unit so `330 ml` captures can save.
- Save failures restore review controls, keep edited fields, log with `developer.log`, and
  show a localized message; back navigation is blocked while saving.
- Temporary photo cleanup stays best-effort but reports failures through logging instead
  of silently swallowing them.

## Sources

- Issue #37 and triage note: <https://github.com/oriolpiera/ShoppingComparationApp/issues/37>
- ML Kit Text Recognition v2 overview: <https://developers.google.com/ml-kit/vision/text-recognition/v2>
- ML Kit Text Recognition v2 Android setup and bundled/unbundled details:
  <https://developers.google.com/ml-kit/vision/text-recognition/v2/android>
- ML Kit Text Recognition v2 supported languages (including Catalan and Spanish):
  <https://developers.google.com/ml-kit/vision/text-recognition/v2/languages>
- `google_mlkit_text_recognition` package README and requirements:
  <https://pub.dev/packages/google_mlkit_text_recognition>
- Plugin Android Gradle dependencies (`com.google.mlkit:text-recognition:16.0.1`):
  <https://github.com/flutter-ml/google_ml_kit_flutter/blob/master/packages/google_mlkit_text_recognition/android/build.gradle>
- `image_picker` package docs: <https://pub.dev/packages/image_picker>
- Tesseract.js repository and scope:
  <https://github.com/naptha/tesseract.js>
- Local repository references: `lib/features/home/presentation/pages/product_items_page.dart`,
  `lib/features/products/presentation/barcode_matches_page.dart`,
  `lib/core/scanner/mobile_scanner_port.dart`, `lib/features/persistence/domain/units/measurement.dart`,
  `pubspec.yaml`, `pubspec.lock`, `android/app/src/main/AndroidManifest.xml`.
