# Changelog

## 0.11.0

Fixed:

- A bookmark to a page the document does not have (`add_bookmark( title = ... page = 5 )` in a document of one page) ended `render( )` with the runtime error `CX_SY_ITAB_LINE_NOT_FOUND`. The entry now stays in the outline and leads nowhere, as a `link_page( )` to such a page already was no link.
- A deflated stream of no bytes, as qpdf writes the content of a blank page and an attached file without content, could not be read: `import_page( )` and `assemble( )` of such a page and `zabapdoc_cl_adoc_pdf_reader=>attachments( )` of such a file - for all of its attachments - ended with `ZLIB_DECOMPRESS: not a zlib stream`.
- `import_page( page = 0 )` returned a page without a size, and placing it ended with the runtime error `CX_SY_ZERODIVIDE`. It now raises `zabapdoc_cx_adoc_pdf_error`, as every other page the file does not have.
- A table with `carry = abap_true` and no `carry_text` left room for a carry-over row of one line. Where the default text `Carried forward` takes two lines - a narrow first column - the row was written across the bottom margin. The rows now leave room for the row as it is written; such a table has one row less on a page.
- An imported page ignored its `/Rotate` and its `/CropBox`: a page a viewer shows turned - a scan, a landscape page stored upright - was placed sideways by `import_page( )` and `assemble( )`, and a cropped page came with everything its media box has around the crop box. The imported page is now the page as a viewer shows it.

  Migration: `width( )` and `height( )` of an imported page are those of the page as it is shown - swapped for a page turned by a quarter - and `origin_x( )` and `origin_y( )` are 0 for a turned page. A file whose pages have neither `/Rotate` nor a `/CropBox` different from the `/MediaBox` is imported as before.
- In a block (`REPEAT`) a format looked for its currency or unit in the row alone: `{NETWR:amount:WAERS}` for the items of an order whose currency is a field of the order printed `1,234.50 WAERS` - the name of the field as the code, and the decimals of no currency. The component is now looked for in the form's data too, as a plain placeholder of a block is.
- A tab in a text was written as a character the font does not have - `?` with a standard font, the missing glyph (a box) with an embedded one - and listed by `missing_chars( )`. It is white space now: written as a blank, as wide as one. So is a carriage return within a line, and a character without a width that comes with copied text - zero-width space and joiners, word joiner, byte order mark - is not written at all unless the embedded font has a glyph for it.
- A barcode element whose field is empty ended the whole form with `Barcode: there is no text to encode`. It is left out now, in the flow without taking room, as an image without data and an empty cell of a barcode column are.
- `check( )` of a form did not report a `REPEAT` element that is itself in a block. Such an element is not printed; it is reported as `cs_part-block` now.
- `:date` and `:time` on a numeric field of a form calculated with the digits instead of moving them: a time in a `TYPE i` or packed field printed as a time of another day, and an empty text with `:time` left its placeholder in the document. It is the date or the time now, and nothing where there is none.
- `import_page( )`, `assemble( )` and `attachments( )` read more of the files other programs write:
  - an array of filters without blanks between its names or written over several lines (`[/ASCII85Decode/FlateDecode]`), and a filter that is a reference, were refused as unknown
  - `/DecodeParms` in an array with `null`, or as a reference, were not read - the predictor was not undone and the content was garbage
  - the letters `stream` in a name or a text (`/BaseFont /BitstreamVeraSans`) cut off the object they are in
  - an object of a hybrid file which its cross-reference table marks as free and its cross-reference stream has was not found
  - a `/Prev` or `/XRefStm` that leads back to a section already read never ended; every section is read once now
  - a page with a `/MediaBox` without a width or a height ended with the runtime error `CX_SY_ZERODIVIDE`; it is a US Letter page now
  - a damaged string that ends behind a backslash ended with a runtime error instead of `zabapdoc_cx_adoc_pdf_error`

  Files of many objects are read faster: the bytes of the file are converted once, not once for each object.
- An arc of an SVG path whose flags stand together (`a5 5 0 015 5`, as tools that make SVG files smaller write it) was drawn wrongly, with everything behind it in the path. A character of an SVG text written as a number (`&#233;`) was printed as that number, an attribute with blanks around its `=` was not read, and a colour of four digits (`#f00c`) was no colour.
- A word wider than its line was cut between any two characters of the string - with an emoji in it also through the middle of that one, which left two missing glyphs.
- A PNG image with a palette kept only the first of its transparent colours: every other one, and every half transparent one, was printed opaque. All of them count now. Such an image is unpacked and gets a mask of its own, which takes longer than writing it as it is; one with a single transparent colour is written as before.
- A placeholder with the format `date` or `time` printed digits that are no day and no time - `20260231`, `256199` - as a date or a time all the same. It stays as it is written now, as it did for any other value that is no date. Zeros in a text field are no date yet and print nothing, as an empty date field does.
- In HTML an `a` without a `href` - the target of a link, `<a name="top">` - was printed blue and underlined. It is text as the text around it now.
- The name of an attached file with characters beyond ASCII was wrong in readers that take it from `/F` and not from `/UF`: it was written there as UTF-8, which a PDF does not know in that place. Both have it in UTF-16 now.
- Margins that leave no width on the page - 20 mm on both sides of a label of 40 mm - wrote a text with one character per line, over as many pages as it took. `text( )`, `rich_text( )` and a table with a column without a width now raise `zabapdoc_cx_adoc_pdf_error`, which names the margins and the width of the page. An `indent( )` alone does not raise it.

Changed:

- The producer in the properties of a document is `abap-pdf`, the name of this library. It was `abap-util`, the project the classes come from.
- The copy of the context class is that of technical-api of 2026-12-26.

Added:

- `import_page( )` and `assemble( )` read content streams written in ASCII85 or in hex (`/ASCII85Decode`, `/ASCIIHexDecode`), alone or around a deflated stream. Every file reportlab writes has its content that way; such a file was refused with `PDF: a stream with the filter /ASCII85Decode /FlateDecode cannot be read`.

## 0.10.0

Assemble selected visual pages, reuse imported resources, add copy stamps and grouped tables.

## 0.9.0

PDF forms, layout, PDF/A and barcodes. Includes a full-page regression check and a reproducible 1–1,000 page benchmark.

This is the first tagged version. There is no earlier tagged API to migrate from.

## API and update policy

Start with zabapdoc_cl_adoc_pdf, zabapdoc_cl_adoc_pdf_form, zabapdoc_cl_adoc_pdf_layout. Public methods and types documented for these entry points and the objects they return are the supported integration surface. Context copies, test classes, demos and build scripts are internal.

Versions follow Semantic Versioning. During 0.x, incompatible API changes require a minor version bump and migration notes. Patches retain the documented API. From 1.0, incompatible changes require a major version bump. Pin a tag when installing with abapGit.

Install a release by its tag `vX.Y.Z`, or by `vX.Y.Z-702` for the matching generated 7.02 source. The build checks syntax and runs transpiled ABAP Unit tests. SAP system activation and runtime behavior are unverified.
