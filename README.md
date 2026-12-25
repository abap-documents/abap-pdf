# abap-pdf

Build PDF forms purely in ABAP. One Form is one ABAP Class.

Runs on ABAP Cloud, on Standard ABAP from 7.50 on, and (branch `702`) down to NetWeaver 7.02.

## A form is a class

The definition holds the data, the implementation holds the layout:

```abap
CLASS zcl_delivery_note DEFINITION PUBLIC FINAL CREATE PUBLIC.

  PUBLIC SECTION.
    INTERFACES zabapdoc_if_adoc_pdf_data.

    TYPES:
      BEGIN OF ty_s_item,
        posnr TYPE i,
        matnr TYPE string,
        arktx TYPE string,
        lfimg TYPE p LENGTH 8 DECIMALS 2,
        meins TYPE string,
      END OF ty_s_item.
    TYPES ty_t_item TYPE STANDARD TABLE OF ty_s_item WITH DEFAULT KEY.

    " what is PUBLIC is what the form can print
    DATA vbeln   TYPE string.
    DATA name    TYPE string.
    DATA t_items TYPE ty_t_item.

ENDCLASS.

CLASS zcl_delivery_note IMPLEMENTATION.

  METHOD zabapdoc_if_adoc_pdf_data~get.

    " the layout - written by the editor
    result = `<form version="1"><TITLE>Delivery note</TITLE><FORMAT>A4</FORMAT>` &&
             `<HEADER>Delivery note {VBELN}</HEADER><FOOTER>Page {page} of {pages}</FOOTER>` &&
             `...</form>`.

  ENDMETHOD.

ENDCLASS.
```

## Print it

Fill the attributes, make one call:

```abap
DATA(lo_form) = NEW zcl_delivery_note( ).

lo_form->vbeln = `80004711`.
lo_form->name  = `ACME Corporation`.
INSERT VALUE #( posnr = 10
                matnr = `M-01`
                arktx = `Pump`
                lfimg = 12
                meins = `PC` ) INTO TABLE lo_form->t_items.

" the file, as an xstring - to download, to mail, to store, to print
DATA(lv_pdf) = zabapdoc_cl_adoc_pdf_form=>print( lo_form ).
```

And that's it:

<img width="240" alt="The printed delivery note" src="https://github.com/user-attachments/assets/eca94c42-a449-4761-b46f-05e50f106c5d" />

## Build forms with the editor

Nobody writes the layout by hand. Draw the form in the editor, export the class, paste it into your system.

**[Try it in the browser](https://abap-documents.github.io/app-pdf-form-editor/?app_start=z2ui5_cl_pdf_editor)** - no system needed.

<img width="600" alt="The form editor" src="https://github.com/user-attachments/assets/37e406ef-3c67-4439-9c27-19136dbd3fcf" />

It comes with 18 samples to start from - invoices, delivery notes, labels, letters:

<img width="280" alt="Sample form" src="https://github.com/user-attachments/assets/79a2467c-e63f-4d65-b58a-ecffd4091015" />
<img width="280" alt="Sample form" src="https://github.com/user-attachments/assets/c1826f5a-f4f0-4002-806b-d9619cea8649" />
<img width="280" alt="Sample form" src="https://github.com/user-attachments/assets/d3f6a12d-1644-4e0d-a896-803dd2205be7" />

To run the editor on your own system, install [app-pdf-form-editor](https://github.com/abap-documents/app-pdf-form-editor). Printing does not need it.

## What is in the box

- Texts that wrap, tables over several pages with sums, headers and footers
- Images (PNG, JPEG, SVG drawn as vectors), standard fonts and embedded TrueType fonts - and a built-in one
  (DejaVu Sans, regular and bold, the Latin languages of Europe) for PDF/A without a font file:
  `lo_pdf->font_ttf( zabapdoc_cl_adoc_pdf_font_emb=>regular( ) )`
- Barcodes: Code 128, GS1-128, EAN-13, QR, Data Matrix
- PDF/A-3b and Factur-X / ZUGFeRD, attachments, bookmarks, form fields, password protection
- Reading the attachments of a PDF - the XML of a received e-invoice:
  `zabapdoc_cl_adoc_pdf_reader=>attachments( lv_pdf )`
- An existing PDF page as the background of a form
- Tagged PDF for screen readers (PDF/UA-1): headings, paragraphs, tables and figures in a structure tree
- Digital signatures: the file leaves room, a signer of yours (SSF, a signing service) fills it
- Hebrew and Arabic: text from right to left, Arabic letters joined (with an embedded font that has them),
  tables and lists mirrored
- One form in several languages: `zabapdoc_cl_adoc_pdf_form=>print( data = lo_form language = `it` )`
- A start from an Adobe form: `zabapdoc_cl_adoc_pdf_xdp=>convert( lv_xdp )` reads the layout of an Adobe form
  (its XDP file) and returns a form with the same texts, fields, frames, images, barcodes, tables, master pages and
  page breaks - with the types of its interface when the context and the interface are handed in too, and a list of
  what it left out (scripts, above all: only "hide when empty" and page numbers are translated)

## Installation

With [abapGit](https://abapgit.org) - one pull, no dependencies:

- `main` on ABAP Cloud and Standard ABAP from 7.50 on
- the branch `702` on older releases

### Renamed in 2026-12

The classes and interfaces were renamed from `zabaputil_<type>_util_` to `zabapdoc_<type>_adoc_`: `zabaputil_cl_util_pdf_form` is now `zabapdoc_cl_adoc_pdf_form`. If you installed an earlier version, pull the new one with abapGit, change your own code to the new names, then delete the old `zabaputil_*_util_pdf*` objects.

## Contributing

The project is at an early stage. Issues and pull requests are welcome - see [AGENTS.md](AGENTS.md) for how the
code is built and tested.

## Thanks

abap-pdf stands on the work of others:

- **Where it started:** [open-abap-pdf](https://github.com/open-abap/open-abap-pdf) by Lars Hvam,
  [zcl_pdf](https://github.com/beraadim/zcl_pdf) by Bjørn Espen Raadim and
  [abapPDF](https://github.com/IbrahimAsiriDev/abappdf) by Ibrahim Asiri
- **Built and tested without an SAP system:** [abaplint](https://github.com/abaplint/abaplint), the
  [abaplint transpiler](https://github.com/abaplint/transpiler), [open-abap-core](https://github.com/open-abap/open-abap-core)
  and [steampunk-2305-api-intersect-702](https://github.com/abapedia/steampunk-2305-api-intersect-702)
- **Files and barcodes checked with:** [veraPDF](https://verapdf.org), [Mustang](https://github.com/ZUGFeRD/mustangproject),
  [factur-x](https://github.com/akretion/factur-x), [qpdf](https://github.com/qpdf/qpdf),
  [pikepdf](https://github.com/pikepdf/pikepdf), [pypdf](https://github.com/py-pdf/pypdf),
  [poppler](https://poppler.freedesktop.org), [fontTools](https://github.com/fonttools/fonttools),
  [zxing-cpp](https://github.com/zxing-cpp/zxing-cpp), [zxing-wasm](https://github.com/Sec-ant/zxing-wasm),
  [python-barcode](https://github.com/WhyNotHugo/python-barcode), [segno](https://github.com/heuer/segno),
  [bwip-js](https://github.com/metafloor/bwip-js), [unicode-bidi](https://github.com/servo/unicode-bidi) (through
  [python-bidi](https://github.com/MeirKriheli/python-bidi)), [arabic-reshaper](https://github.com/mpcabd/python-arabic-reshaper)
  and the [DejaVu fonts](https://dejavu-fonts.github.io)
- **Adobe forms to convert:** the templates of SAP's
  [forms-service-by-adobe-samples](https://github.com/SAP-samples/forms-service-by-adobe-samples) and of
  [abapGit-tests/SFPF](https://github.com/abapGit-tests/SFPF) - read to check the converter, not part of this repository
- **The editor:** [abap2UI5](https://github.com/abap2UI5/abap2UI5) and [pdfme](https://pdfme.com), served by
  [custom-controls](https://github.com/abap2UI5-addons/custom-controls)

## License

MIT - see [LICENSE](LICENSE). What of the work of others is in the classes - the two projects they
started from, the copies of the context class, the tables of the barcodes, the font metrics of
Adobe, the character properties of Unicode, the subset of DejaVu Sans - is listed with its notice and its licence in
[LICENSES-THIRD-PARTY.txt](LICENSES-THIRD-PARTY.txt).

## Reproduce the report benchmark

After `npm ci` and `npm run auto_transpile`, run `node .github/scripts/benchmark.mjs`.
Each size starts a fresh Node process. Elapsed time covers document creation through rendering. Peak RSS includes runtime initialization. A page contains a heading, twelve order lines and a page number.

One local run on Apple silicon with Node 22.22.2 and the ABAP transpiler gave these results. Timings vary with hardware and load. SAP kernel measurements are pending.

| Pages | Elapsed ms | Peak process KiB | PDF bytes |
| ---: | ---: | ---: | ---: |
| 1 | 29 | 185904 | 1230 |
| 10 | 70 | 194768 | 6189 |
| 100 | 302 | 206576 | 56294 |
| 1000 | 2124 | 262640 | 562239 |

The report workflow renders all ten pages of the second case with PDFium. Inspect the PDF and difference image before updating the reference with `python .github/scripts/compare-pages.py --update`. The check compares local image regions and tolerates small rasterization differences.

[Version history, public API and upgrade policy](CHANGELOG.md)

## 0.10.0

Assemble selected visual pages, reuse imported resources, add copy stamps and grouped tables.

`assemble` accepts a table of PDF bytes and optional one-based page lists. For example, 2, 1, 2 repeats the second page without embedding its resource twice. Each input is limited to 50 MiB and the result to 1000 pages. Use smaller batches for large sources. The method retains the source page dimensions. It creates a new visual document. Interactive fields, annotations, signatures, reading structure and conformance metadata are not transferred. The optional short stamp is printed at the top left in a standard font.

Use `grouped` on the layout with preformatted rows and optional subtotal rows. The caller owns rounding and grouping. Use the existing embedded font and fallback APIs for multilingual content. CI reads structural tags, text and figures in the accessible fixture. Manual review of reading order and meaningful alternatives is still necessary.
