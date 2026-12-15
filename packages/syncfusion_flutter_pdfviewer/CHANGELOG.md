## Unreleased

**Bugs**

* Now, the `SfPdfViewer` widget resolves an issue where a layout exception occurred during route transitions and gesture navigations.

## [35.1.43] - 11/03/2026

* No changes.

## [35.1.42] - 10/27/2026

**Bugs**

* Now, the `SfPdfViewer` widget resolves an issue where read-only AcroForm fields were rendered twice on Android, causing duplicate text display in SfPdfViewer.

## [35.1.41] - 10/20/2026

* No changes.

## [35.1.40+1] - 10/14/2026

* No changes.

## [35.1.40] - 10/13/2026

* No changes.

## [35.1.39] - 10/07/2026

* No changes.

## [35.1.37] - 09/29/2026

* No changes.

## [34.2.9] - 09/22/2026

* No changes.

## [34.2.8] - 09/15/2026

* No changes.

## [34.2.7] - 09/08/2026

**Bugs**

* Now, the `SfPdfViewer` widget resolves an issue where Sticky Note annotations were not rendered in Flutter Web Release builds.

## [34.2.6] - 09/01/2026

* No changes.

## [34.2.5] - 08/25/2026

* No changes.

## [34.2.4] - 08/18/2026

* No changes.

## [34.2.3] - 08/11/2026

**Bugs**

* Now, the `SfPdfViewer` widget provides live zoomLevel updates during pinch gestures, ensuring overlay alignment.

## [34.2.2] - 08/05/2026

* No changes.

## [34.1.33] - 07/28/2026

* No changes.

## [34.1.32] - 07/21/2026

* No changes.

## [34.1.31] - 07/14/2026

* No changes.

## [34.1.30] - 07/09/2026

**Bugs**

* Now, the `SfPdfViewer` widget correctly aligns pages in Single-Page Layout mode when switching documents and navigating between pages.
* Now, the `SfPdfViewer` widget correctly applies directionality in the hyperlink dialog, ensuring proper alignment.

## [34.1.29] - 07/06/2026

* No changes.

## [33.2.15] - 06/24/2026

* No changes.

## [33.2.13+1] - 06/18/2026

**General**

* Upgraded the [`device_info_plus`](https://pub.dev/packages/device_info_plus) package to the latest version `13.1.0`.

**Bugs**

* Now, the `SfPdfViewer` widget prevents duplication of read-only form fields when reopening a saved PDF without flattening.

## [33.2.13] - 06/16/2026

* No changes.

## [33.2.12] - 06/09/2026

* No changes.

## [33.2.10] - 06/02/2026

**Bugs**

* Now, the `SfPdfViewer` widget resolved an issue caused by null page references in document-level form fields.

## [33.2.8] - 05/26/2026

* No changes.

## [33.2.7] - 05/19/2026

* No changes.

## [33.2.6] - 05/13/2026

* No changes.

## [33.2.5] - 05/05/2026

* No changes.

## [33.2.4] - 04/28/2026

* No changes.

## [33.2.3] - 04/21/2026

* No changes.

## [33.1.49] - 04/14/2026

* No changes.

## [33.1.47] - 04/07/2026

* No changes.

## [33.1.46] - 03/31/2026

**Bugs**

* Now, the `SfPdfViewer` widget resolved an issue where form fields were accidentally focused while scrolling

## [33.1.45] - 03/24/2026

* No changes.

## [33.1.44] - 03/16/2026

**Bugs**

* Now, the `SfPdfViewer` widget resolved an out-of-memory issue when opening large PDF documents.

## [32.2.9] - 03/10/2026

* No changes.

## [32.2.8] - 03/03/2026

* No changes.

## [32.2.7] - 02/24/2026

* No changes.

## [32.2.5] - 02/17/2026

**Feature**

* Now, SfPdfViewer prerenders nearby pages to reduce loading delays when scrolling.

## [32.2.4] - 02/11/2026

* No changes.

## [32.2.3] - 02/05/2026

* No changes.

## [32.1.25] - 01/27/2026

**Bugs**

* Now, the `onAnnotationEdited` callback will be triggered when text is added to a newly created sticky note annotation from the UI on desktop platforms.

* Now, the `SfPdfViewer` widget will no longer freeze the UI when opening large password-protected PDFs.

## [32.1.24] - 01/20/2026

* No changes.

## [32.1.23] - 01/13/2026

* No changes.

## [32.1.22] - 01/06/2026

* No changes.

## [32.1.21] - 12/30/2025

**Bugs**

* Now, the `SfPdfViewer` widget will no longer crash with an out-of-memory error when loading large PDF documents on iPhone 16.

## [32.1.20] - 12/23/2025

**Bugs**

* Now, the `SfPdfViewer` widget renders pages correctly when using the `syncfusion_pdfviewer_android` package on lower-end Android devices.

## [32.1.19] - 12/16/2025

* No changes.

## [31.2.18] - 12/09/2025

* No changes.

## [31.2.16] - 12/02/2025

* No changes.

## [31.2.15] - 11/25/2025

**General**

* The compatible version of our Flutter PDF Viewer widget has been updated to Flutter SDK 3.38.

## [31.2.12] - 11/18/2025

* No changes.

## [31.2.10] - 11/12/2025

* No changes.

## [31.2.5] - 11/04/2025

**Bugs**

* Now, in the `SfPdfViewer` widget, exceptions that occur while switching PDF documents are handled through the `onDocumentLoadFailed` callback.

## [31.2.4] - 10/28/2025

* No changes.

## [31.2.3] - 10/22/2025

**Bugs**

* Now, in the `SfPdfViewer` widget, sticky note annotations can be added and selected using a stylus on Android devices.

**General**

* Updated the Android configuration to support Google Play's 16KB memory page size requirement.

## [31.2.2] - 10/15/2025

**Features**

* Improved document loading performance across all platforms: 39% on Windows, 35% on Android, 23% on Web platform, 19% on macOS, 34% on iOS and 45% on Linux.

**General**

* Updated the Android `compileSdkVersion` to 36.

## [31.1.23] - 10/07/2025

* No changes.

## [31.1.22] - 10/01/2025

**General**

* Upgraded the [`device_info_plus`](https://pub.dev/packages/device_info_plus) package to the latest version `12.1.0`.

## [31.1.21] - 09/23/2025

* No changes.

## [31.1.20] - 09/17/2025

**General**

* The compatible version of our Flutter PDF Viewer widget has been updated to Flutter SDK 3.35.0.

**Bugs**

* Now, in the `SfPdfViewer` widget, hyperlink and document link navigation are restricted while in annotation modes.

## [31.1.19] - 09/12/2025

* No changes.

## [31.1.18] - 09/10/2025

**Breaking changes**

* Now, in the `SfPdfViewer` widget, the [page number](https://pub.dev/documentation/syncfusion_flutter_pdfviewer/latest/pdfviewer/PdfViewerController/pageNumber.html) API is updated when the page crosses the center of the viewport instead of the top of the viewport.

## [31.1.17] - 09/05/2025

* No changes.

## [30.2.40] - 08/07/2025

**Features**

* Added support for free space text selection in the `SfPdfViewer` widget, allowing users to extend text selection by dragging over non-text regions within a PDF page.

## [30.1.40] - 07/15/2025

**Bugs**

* Now, the `SfPdfViewer` widget will not be disposed when a valid page number is entered in the page navigation dialog, provided it is wrapped in a nested navigator.

## [30.1.37] - 06/25/2025

**General**

* The compatible version of our Flutter PDF Viewer widget has been updated to Flutter SDK 3.32.0.

**Features**

* Linux platform support has been provided.

## [29.2.10] - 06/10/2025

* Added support for rendering pages using the open-source PDFium library through an optional package (`syncfusion_pdfviewer_android`).

**Bugs**

* Now, read-only form fields are rendered with the specified background color, or with a transparent background if no color is set.
* Now, screen readers read the selected text in PDF documents when accessibility mode is enabled.

## [29.2.8] - 06/03/2025

**Bugs**

* Now, in single page layout mode, the page changes only when swiped in the scroll direction, and not when slightly panned.
* Now, the `SfPdfViewer` widget will no longer crash with an Out of Memory exception when viewing a PDF document with large page dimensions.
* Now, in single-page layout mode, setting the zoom level in the onPageChanged callback will not cause the page to move to the bottom in the vertical scroll direction or to the right in the horizontal scroll direction.
* Now, the sticky note icon will maintain the same size on all pages, and the icon size is improved on mobile platforms.

## [29.1.41] - 05/06/2025

**Bugs**

* Improved the performance in loading large password-protected documents by leveraging the password parameter supported in the native (platform) PDF rendering APIs.
* Now, the pages will be centered in single-page layout mode when switching between pages in a PDF document with different page sizes.

## [29.1.39] - 04/22/2025
 
**General**

* The minimum Dart version has been updated to 3.7.

**Bugs**

* Now, the page no longer jumps to a previous one when scrolling to the top or left edge in single page layout mode.

## [29.1.33] - 03/25/2025

**General**

*  The compatible version of our Flutter PDF Viewer widget has been updated to Flutter SDK 3.29.0.
*  The Syncfusion<sup>&reg;</sup> Flutter PDF Viewer example sample have been updated to support [kotlin build scripts](https://docs.flutter.dev/release/breaking-changes/flutter-gradle-plugin-apply) in Android platform.
*  Provided support for [Swift package manager](https://docs.flutter.dev/packages-and-plugins/swift-package-manager/for-app-developers) in iOS and macOS platforms.

**Features**

* Provided support to load PDF documents from any source using the unified `SfPdfViewer.new` constructor.
* Now, scrollbars will be displayed for single-page documents on desktop platforms.
* Now, scrollbars will be displayed in Single Page Layout mode on desktop platforms.

## [28.2.7] - 02/25/2025

**General**

* The minimum Dart version of our Flutter widgets has been updated to 3.4 from 3.3.
* Upgraded the `intl` package to the latest version 0.20.0.

**Bugs**

* Now, the scroll offest value will be accurate when the `SfPdfViewer` widget is used in Single page layout mode.

## [28.2.5] - 02/11/2025

* Now, the application no longer crashes when loading a single-page document created using the `syncfusion_flutter_pdf` library on specific iOS devices.

## [28.1.39] - 01/14/2025

**Bugs**

* Now, the PDF document loads properly when using newer versions of the pdf.js library on the web platform.
* Now, the PDF document with invalid annotation bounds will be loaded properly in the `SfPdfViewer` widget.

## [28.1.38] - 01/07/2024

**General**

* Upgraded the [`device_info_plus`](https://pub.dev/packages/device_info_plus) package to the latest version `11.0.0`.

## [27.2.5] - 12/03/2024

**Bugs**

* Now, 'tel' links in PDF documents open properly in the `SfPdfViewer` widget.
* Now, the browser's built-in context menu is only disabled in routes with the `SfPdfViewer` widget.

## [26.2.14] - 09/10/2024

**General**

* The compatible version of our Flutter PDF Viewer widget has been updated to Flutter SDK 3.24.0.

## [26.2.8] - 08/06/2024

**Bugs**

* Now, the second page is rendered properly when loading a two-page PDF document in the `SfPdfViewer` widget on the Android platform.

## [26.2.7] - 07/30/2024

**Bugs**

* Now, the multi-line textbox form field will not lose focus as soon as it is focused.

## [26.2.4] - 07/24/2024

**Features**

* Provided text alignment support for form fields in PDF documents.

## [26.1.42] - 07/16/2024

**Bugs**

* Now, the `SfPdfViewer` will not crash unexpectedly when loading PDF documents while the device is in landscape orientation.
* Improved the performance of the `SfPdfViewer` widget when loading PDF documents with a large number of form fields.

**Features**

* Provided support to add, remove, modify, and save sticky note annotations in PDF files.

**General**

* Upgraded the `device_info_plus` package to the latest version 10.1.0.

## [26.1.41] - 07/09/2024

**Bugs**

* Now, the soft keyboard will not hide immediately when focusing on the text form field in the `SfPdfViewer` widget if `Scaffold.resizeToAvoidBottomInset` is set to false.

## [26.1.40] - 07/02/2024

**Bugs**

* Now, the PDF document with invalid annotation bounds will be loaded properly in the `SfPdfViewer` widget.

**General**

* Updated the 'js' package version constraints to '>=0.6.3 <0.8.0' in the `syncfusion_pdfviewer_web` package.

## [26.1.39] - 06/25/2024

**Bugs**

* Now, the copied text will correctly match the selected Right-to-Left (RTL) text in the `SfPdfViewer` widget.

## [26.1.35] - 06/11/2024

**Features**

* Now, the pages being rendered will have good quality at the initial zoom level. The rendering performance of pages in the viewer for large documents has also been improved for all platforms. Especially on the web and Android platforms, we have achieved approximately an 80% deduction in the rendering time for a document of 50 MB size.
* Provided support to scroll right-to-left (RTL) horizontally in the RTL layout. This will help you accommodate languages that are read from right to left for better continuity in reading.
* Provided support to customize the visibility of the built-in text selection menu. This can help users design their own customized text selection menu.

## [25.2.6] - 05/28/2024

**Bugs**

* Now, the soft keyboard will not hide immediately when focusing on the text form field in a particular PDF document.
* Now, the `SfPdfViewer` will not crash unexpectedly when loading a particular PDF document on the iOS platform.

## [25.2.5] - 05/21/2024

**Bugs**

* Now, the page number will be retained when switching the page layout from single page to continuous page layout in the `SfPdfViewer` widget.

## [25.2.3] - 05/08/2024

**Features**

* Provided support for letter spacing in the textbox form fields.

## [25.1.41] - 04/23/2024

**Bugs**

* Now, the page will be rendered properly after switching the device orientation from portrait to landscape or vice versa in the `SfPdfViewer` widget.

## [25.1.38] - 04/02/2024

**Bugs**

* Now, the `SfPdfViewer` will not crash unexpectedly due to the high memory usage when loading and unloading the large and high-resolution PDF documents frequently.

## [25.1.35] - 03/15/2024

**Features**

* Provided support for loading the PDF document on a specified page.
* Provided support for active viewport rendering. That is, at a higher zoom level, this feature renders only the part of the PDF document that is visible on the screen, ignoring the parts that are outside the viewport.
* Provided support to undo and redo the data filled in PDF forms.

**General**

* Provided the Material 3 theme support.

## [24.2.9] - 03/05/2024

**General**

* Upgraded the `js` package to the latest version 0.7.1 in the `syncfusion_pdfviewer_web` package.

## [24.2.8] - 02/27/2024

**Bugs**

* Now the page will be centered while zooming out in landscape orientation with pinch gestures in Single Page layout mode.

## [24.2.7] - 02/20/2024

**Features**

* Provided support to check and uncheck the grouped checkbox form fields that behave like a radio button in the PDF document.

## [24.2.5] - 02/13/2024

**Bugs**

* Now, the `SfPdfViewer` will not crash unexpectedly when closing the application before the PDF document is loaded on iOS and macOS platforms.

## [24.1.47] - 01/23/2024

**Bugs**

* Now, when viewing a single-page document in a continuous page layout, the user can fully zoom out of the document with a pinch gesture in the `SfPdfViewer` widget.

## [24.1.46] - 01/17/2024

**Bugs**

* Now, the application will not crash when switching the PDF document in the `SfPdfViewer` widget on the Windows platform.

**General**

* Upgraded the `intl` package to the latest version 0.19.0.

## [24.1.45] - 01/09/2024

**Bugs**

* Now, the `SfPdfViewer` will render the PDF pages considering the crop box value in iOS.
* Now, when using German locale, the 'Open' label in the hyperlink and password dialogs will be translated properly.

## [24.1.41] - 18/12/2023

**Bugs**

* Now, the `SfPdfViewer` will be properly deployed without namespace errors when built with a Gradle version greater than 8.x.

**Features**

* Provided support to add, remove, modify, and save text markup annotations in PDF files. The available text markups are highlight, underline, strikethrough, and squiggly.
* Provided support to scroll vertically in single-page layout mode.

## [23.2.6] - 11/28/2023 

**Bugs**

* Now, the `SfPdfViewer` will render the PDF pages considering the crop box value in iOS.
* Now, the position is maintained in the zoomed document when performing panning in `SfPdfViewer`.
* Now, the focus of the text form field is maintained when scrolling is performed in `SfPdfViewer`.

**Features**

* Enhanced the user experience of the scroll head by increasing its size in `SfPdfViewer`.

## [23.2.4] - 11/20/2023

**Bugs**

* Now, the `SfPdfViewer` will trigger the `onTap` callback when there is a slight touch slop too.

## [23.1.44] - 11/07/2023

**Bugs**

* Now, the `SfPdfViewer` does not trigger the `onTap` callback when performing a double-tap zoom.
* Now, in the single-page layout mode, the page position is maintained properly in landscape orientation when performing zoom in a specific PDF document.

**Features**

* Support to render the background color in the form fields has been provided.

## [23.1.42] - 10/24/2023

**Bugs**

* Now, the form fields are properly rendered in a document with a different page size in `SfPdfViewer`.

**Features**

* Provided support to render **digital signatures** in existing PDF documents in a non-interactive way to avoid data loss while viewing. The document's integrity is preserved if no editing operation is performed.

## [23.1.40] - 10/10/2023

**Bugs**

* Now, the default selection of the first item in the radio button form fields has been removed.

**Features**

* Provided the support to restrict the text form field editing based on its maximum length.

## [23.1.38] - 09/26/2023

**Bugs**

* Now, the PDF page content will be clear on iOS when zoomed in.

**Features**

* Provided support for the `continueImportOnError` option in the `importFormData` method.

## [23.1.36] - 09/15/2023

**Bugs**

* Now, the `pagePosition` property in `PdfGestureDetails` will return the tapped position in the PDF page coordinates.

## [22.2.10] - 08/22/2023

**Bugs**

* Now, the `AlertDialog` or `DatePicker` dialog is properly closed when invoked in the `onFormFieldFocusChange` callback.

**Features**

* Enhanced the user experience of the combo box form field by switching the `PopupMenuButton` with a `DropdownButton` widget in `SfPdfViewer`.
* Support for localization for the texts in the built-in signature pad dialog has been provided.

## [22.2.5] - 07/27/2023

**Bugs**

* The multi-line text form fields will now have the proper font size.

**Features**

* Support for filling out the list box form field has been provided.
* Support for filling or editing form fields programmatically has been provided.
* Provided focus change and value change callback support for form fields.
* Provided the support for the `onTap` callback to retrieve the page number, position, and page position when tapping on the `SfPdfViewer`.

## [22.1.34] - 06/21/2023

**Features**

* Support for filling out the form fields, such as text boxes, dropdown menus, checkboxes, radio buttons, and signatures, has been provided. It also offers additional features, such as the ability to save, export, and import the form data.
* Support for loading the pages with the width fitted on the Windows and Web platforms has been provided.

**General**

* Upgraded the `http` package to the latest version 1.0.0.
* Upgraded the `device_info_plus` package to the latest version 9.0.2.

## [21.2.4] - 05/09/2023

**Bugs**

* Now, the `SfPdfViewer` does not execute the `onDocumentLoaded` callback before the Pdf document loads.

## [21.2.3] - 05/03/2023

**Features**

* Support for customising the visibility of the page loading busy indicator has been provided.

## [21.1.38] - 04/04/2023

**Bugs**

* Now, the `SfPdfViewer` does not cause excessive widget rebuilding when no actions are performed on the PDF.

## [20.4.55] - 03/21/2023

**Bugs**

* Now, the `SfPdfViewer` does not cause text fields to lose focus when scrolling is active on an Android tablet or the iPad.
* Now, the keyboard shortcut navigation on the web platform works properly.

**Features**

* Support to set and adjust the maximum zoom level has been provided.

## [20.4.51] - 02/21/2022

* The password dialog is now displayed properly in the `SfPdfViewer` when localized.

## [20.4.43] - 01/10/2022

* Support for scrolling via remote button clicks on Android TV has been provided.

## [20.3.58] - 11/22/2022

**Bugs**

* Now, the PDF page will not be zoomed while performing a mouse scroll in the mobile view of the web platform.

**Features**

* Support for the text web link navigation has been provided.

## [20.3.52] - 10/26/2022

* When copying PDF content from the `SfPdfViewer` widget, spacing between the words is now added properly.

## [20.3.47] - 09/29/2022

**Features**

* Now, text search will be performed asynchronously on mobile and desktop platforms.
* Now, the busy indicator will be displayed before rendering the pages.

**Breaking changes**

* The `searchText` method will now return just the `PdfTextSearchResult` object instead of the `Future<PdfTextSearchResult>`.  Since the search will be performed asynchronously, the results will be returned periodically on a page-by-page basis, which can be retrieved using the `addListener` method in the application.
* When we navigate to a particular page and perform a search, then the first instance to be highlighted will be the document's first one instead of the navigated page's first instance.

## [20.2.44-beta] - 08/16/2022

* Now, the scrolling works with the appropriate scrolling animation on a document with the default zoom level.

## [20.2.43-beta] - 08/08/2022

**Bugs**

* Now, the PDF pages are positioned properly when setting the `initialZoomLevel`.
* Now, the cache memory will be cleared properly after loading a PDF document in the `SfPdfViewer` widget.

## [20.2.36-beta] - 06/30/2022

**Features**

* Open URLs or website links in the default browser just by clicking them. Also, hide or customize the built-in hyperlink navigation dialog.
* Now, the `SfPdfViewer` supports changing the user interface and functionalities like text search and copying text to suit the RTL languages.
* Enhanced the performance of the scroll fling animation to provide smoother and fluid scrolling. That is, the time taken by scroll fling action has been reduced up to 60%.

**Bugs**

* The application will no longer crash while loading a high-quality document in the `SfPdfViewer` widget.
* Now, the PDF pages will be rendered properly while switching the device orientation from portrait to landscape or vice versa.


## [20.1.57-beta] - 05/24/2022

**Bugs**

* Now,  the application will not close unexpectedly when scrolling the specific PDF document on the iOS device.
* Now,  the clarity of the PDF page is updated properly when changing the orientation.

## [20.1.56-beta] - 05/17/2022

* Resolved linter warnings due to Flutter 3 SDK upgradation.

## [20.1.47-beta] - 04/04/2022

**Features**

* Windows platform support has been provided.

**Bugs**

* The scrolling and panning performance in zoomed documents has now been improved.

**Breaking changes**

The following platform packages have been renamed. No changes in your pubspec.yaml is required since these changes will be reflected automatically.

| Old package name                                  | New package name                        |
|:-------------------------------------------------:|:---------------------------------------:|
| syncfusion_flutter_pdfviewer_platform_interface   | syncfusion_pdfviewer_platform_interface |
| syncfusion_flutter_pdfviewer_web                  | syncfusion_pdfviewer_web                |
| syncfusion_flutter_pdfviewer_macos                | syncfusion_pdfviewer_macos              |

## [19.4.55-beta] - 03/08/2022

* Now, the SfPdfViewer widget won't be crashed when scrolling continuously over the zoomed document.

## [19.4.48-beta] - 01/31/2022

**Breaking changes**

* `searchTextHighlightColor` property has been deprecated, instead use the `currentSearchTextHighlightColor` and `otherSearchTextHighlightColor` for customizing the search text highlight color.

## [19.4.40-beta] - 12/28/2021

* Now, PDF document will be loaded from the page of first occurrence when `searchText` is performed in `onDocumentLoaded` callback.

## [19.4.38-beta] - 12/17/2021

**Features**

* Support for loading password-protected or encrypted documents has been provided.
* Now, Page regions will be rendered in high resolution when a user zooms in on the page.

**Bugs**

* Now, PDF pages won't be overlapped when multi PDFs are placed inside `IndexedStack`

## [19.3.57-beta] - 12/07/2021

* `DisplayMetrics` deprecation warnings for Android R SDK in Android Plugin has been cleared now.

## [19.3.56-beta] - 11/30/2021

* Now, Linefeed will be included while copying PDF content in desktop platforms.

## [19.3.55-beta] - 11/23/2021

* PDF page clarity has been improved now when smaller page width document is loaded.

## [19.3.53-beta] - 11/12/2021

* Now, PDF pages can be panned when text selection is disabled.

## [19.3.46-beta] - 10/19/2021

* Support for text selection in multi-column PDF has been provided.

## [19.3.45-beta] - 10/12/2021

* Now, Network images won't be reloaded when rebuilding the SfPdfViewer widget.

## [19.3.43-beta] - 09/30/2021

**Features**

* Support for screen reading has been provided.
* Now, PDF document can be viewed page by page horizontally.
* Horizontal scrolling support has been provided.
* Support for text selection and text search in rotated document has been provided.

## [19.2.57-beta] - 08/24/2021

* Now, SfPdfViewer widget won't be rebuilding continuously without any user interaction.

## [19.2.51-beta] - 08/03/2021

* Now, `searchText` method works properly in `onDocumentLoaded` callback.

## [19.2.46-beta] - 07/06/2021

* Now, Grayscale images will be displayed properly in a PDF document while viewing in iOS 14.1 or later versions.

## [19.2.44-beta] - 06/30/2021

* The macOS platform support has been provided.

## [19.1.56-beta] - 04/13/2021

* Added headers parameter in `SfPdfViewer.network`.
* Now, PDF document will be displayed properly inside the `SizedBox` or `Container` Widgets in Web platform.

## [19.1.55-beta] - 04/06/2021

**Features**

* The Web platform support has been provided.
* Support to view the rotated PDF documents in the iOS platform has been provided.

## [18.4.48-beta] - 03/16/2021

* Now, the `computeDryLayout` has been implemented and SfPdfViewer widget will be compatible in all channels of Flutter SDK.

## [18.4.42-beta] - 02/09/2021

**Breaking changes**

* Now, the text selection color and handle color can be customized using `selectionColor` and `selectionHandleColor` properties of `TextSelectionTheme` respectively.

## [18.4.31-beta] - 12/22/2020

**Features**

* Now, the highlighted search instance in the zoomed document will be navigate properly.

## [18.4.30-beta] - 12/17/2020

**Features**

* Text Search - Select text presented in a PDF document.
* Text Selection - Search for text and navigate to all its occurrences in a PDF document instantly.
* Document Link Annotation - Navigate to the desired topic or position by tapping the document link annotation of the topics in the table of contents in a PDF document.
* Support to adjust the space between the pages has been provided.
* Provided `initialScrollOffset` and `initialZoomLevel` property to display the PDF document loaded with the specified scroll offset and zoom level respectively.

## [18.3.53-beta] - 12/08/2020

**Features**

* Page storage support has been provided, which preserves scroll offset and zoom level.
* Now, the async operation will be cancelled in case widget is being disposed and added mounted checks.

## [18.3.47-beta] - 11/05/2020

**Features**

* Now, the temporary PDF file created by Syncfusion<sup>&reg;</sup> Flutter SfPdfViewer will be inaccessible.

## [18.3.35-beta] - 10/01/2020

Initial release.

**Features**

* Virtual Scrolling - Easily scroll through the pages in the document with a fluent experience. The pages are rendered only when required to increase the loading and scrolling performance.
* Magnification - The content of the document can be efficiently zoomed in and out.
* Page navigation - Navigate to the desired pages instantly.
* Bookmark navigation - Bookmarks saved in the document are loaded and made ready for easy navigation. This feature helps navigate the topics bookmarked already within the PDF document.
* Themes - Easily switch between light and dark themes.
* Localization - All static text within the PDF Viewer can be localized to any supported language.