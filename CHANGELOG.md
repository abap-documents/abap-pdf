# Changelog

## 0.11.1

Fixed:

- Embedding a TrueType font ended with the runtime error `CX_SY_ARITHMETIC_OVERFLOW` on an ABAP system for a text of more than about six different characters: the number the name of the subset is made from was calculated beyond the range of an integer. The names are the same as before where it did not overflow. (Found by calculating every integer of the test suite along; the transpiled tests do not raise that error, so no test shows it.)
- A subset of a TrueType font had wrong checksums for its tables of an odd length. Viewers do not look at them; a tool that checks fonts reported them.
- Where two characters share a glyph - in many fonts the hyphen and the soft hyphen, the blank and the no-break space - the one written first was the one a reader copied and searched for both. It is the lower one now: the hyphen, the blank.
- A password with an umlaut or an accent (`set_password( owner = ... )`) was not accepted by every program: it was encoded in UTF-8, where the standard has a byte per character.

  Migration: a program that is given the password as bytes, as qpdf or poppler on a command line, needs it in Latin-1 now for such a password. Passwords in ASCII, and those with a character beyond Latin-1, are encoded as before.
- Markup over a line feed (`rich_text( |<b>one\ntwo</b>| )`, a form text with `markup = abap_true`, `<h1>one<br>two</h1>` in HTML) lost its style from the second line on.
- HTML:
  - a `>` in the value of an attribute (`<p title="a > b">`) ended the tag, and the rest of it was printed
  - with a `<head>` that is not closed, which HTML allows, nothing was printed at all
  - colours as the editors of web pages write them were ignored: `rgb(255, 0, 0)`, `rgba( )`, `!important`, and the names `aqua`, `cyan`, `fuchsia`, `magenta`, `lime`, `olive`
  - most named entities stayed as they are written (`&ugrave;`, `&Eacute;`, `&sup2;`, `&rarr;`): all of HTML 4 are read now, and the numbers 128 to 159 as the characters of Windows a browser shows
  - `&#0;`, `&#1;` or half of a surrogate pair (`&#xD800;`) ended the document with an error; they stay as they are written
  - the `caption` of a table was lost; it stands above the table now
  - `colspan` and `rowspan` were ignored, and the cells behind them stood in the wrong columns
  - an image larger than the page ran off it; it is scaled down to the room between the margins. An image is also aligned as its paragraph (`align`, `text-align`) now
  - an item of a list that starts with an image, a table or another list had no bullet or number
  - in a tagged document a list, a paragraph or a table within an item was a child of the `LI`, where PDF allows a label and a body only; it is in the `LBody` now
- `zabapdoc_cl_adoc_pdf_xdp=>convert( )`:
  - a `>` in the value of an attribute (`ref="$.ITEMS[QTY > 0].NAME"`) ended the tag: the binding was cut off and elements behind it were lost
  - a file whose configuration stands before the form was refused with `XDP: the template has no subform`
  - a table cell over several columns (`colSpan`) was as wide as one, and the cells behind it, the titles and the columns of a repeating row were in the wrong place
  - an object with an `anchorType` other than the top left corner - most turned texts of the form builder - was misplaced
  - objects with `presence="inactive"` kept their room in a flow
  - a caption with an alignment of its own and no font lost the font and the size of its field, and an invisible caption was printed
  - the items of a list in a formatted text ran together, as the words around a tab did
  - a check box with values of its own (`<items>`) was checked for the value of "off" too, and every radio button of a group was checked as soon as one was
  - a list box or drop-down list printed the key instead of the text it stands for
  - `{x}` in a static text became a placeholder
  - rows and flows from right to left were laid out from the left
  - fragments of other files (`usehref`) were left out without a note
- Forms:
  - a value of a block (`REPEAT`) that looks like a placeholder - a text `{VBELN}` in the data - was resolved a second time, with the data of the form. A value is text
  - a path as the source of a table, a block or an image (`HEAD-T_ITEMS`, a table within a structure) printed nothing; it is read now, and the generated class of such a form declares it
  - a `{` in a text without a `}` that belongs to it swallowed the text up to the next placeholder
  - bookmarks of texts with markup showed the tags
  - an image or a barcode in the flow that does not fit on the page was drawn across its bottom margin or off the page
  - `to_absolute( )`: hidden elements took room, the elements of a block were placed from the top of the page instead of the top of the block, and the space between paragraphs was left out
  - the generated class of a form (`class_of_form( )`) did not declare what only the header or the footer names
- Tables:
  - a sum with more digits than the type of its values ended with `CX_SY_ARITHMETIC_OVERFLOW` on an ABAP system (short packed numbers, integers); it is added up with room for it, and written as before
  - the header row stood alone at the end of a page when the first row did not fit below it
  - with `carry = abap_true` a table that starts at the end of a page began with a row `Brought forward` without an amount
- `rich_text( )` ended with an error for a `<color=...>` whose six characters are no colour; it is text.
- SVG pictures:
  - the attributes of the `svg` element itself were ignored: icons drawn with `<svg fill="none" stroke="currentColor" ...>` came as black shapes
  - `stroke-dasharray`, `stroke-linecap`, `stroke-linejoin`, `stroke-miterlimit`, `fill-rule="evenodd"`, `stroke-opacity`, colours with an opacity, most colour names, `visibility`, and lengths with a unit or in percent were ignored
  - the blanks between the parts of a text (`Hi <tspan>there</tspan>`) were lost, a `tspan` with a place of its own stood behind the text before it, `text-anchor` counted for each part by itself, and a turned text was not turned
  - the page went on with the colours and the font of the picture
- Fonts:
  - a CID-keyed OpenType font (`.otf`, most fonts of Chinese, Japanese and Korean) whose glyphs are in another order than their identifiers printed wrong characters
  - a font of symbols, whose only character map is the one for symbols, was not read
  - a damaged font ended with a runtime error of ABAP instead of `zabapdoc_cx_adoc_pdf_error`
- `import_page( )`, `assemble( )` and `attachments( )`:
  - numbers and lengths of a damaged file ended with a runtime error of ABAP; references that lead back to themselves never ended
  - a name as the value of a key was taken for the key it is called like (`/Type /F /F (a.xml)`)
  - the predictors of PNG were undone as if a pixel had one byte: what is written with `/Colors` or `/BitsPerComponent` was garbage
  - a wrong `/Length` was copied with the stream it is wrong for
- A PNG file with a wrong size or a damaged length ended with a runtime error of ABAP, and so did a coordinate beyond two million points.
- GS1-128:
  - the separator (FNC1) was missing behind a value of a fixed length whose identifier a scanner does not know the length of - `(422)276(414)...`, the country of origin - and the scanner read what follows as a part of it
  - about 60 application identifiers were refused as unknown: `(427)`, `(710)` to `(717)` (the numbers of medicines), `(4300)` to `(4333)`, `(7020)` to `(7041)`, `(7230)` to `(7259)` and more
  - the keys of `(253)`, `(255)`, `(402)` and `(8003)` given one digit short got no check digit
- PDF/A: a CMYK JPEG image was written into a file whose colours are declared as sRGB, which a validator refuses. `render( )` raises now, as for a font that is not embedded.
- `attach_invoice( )` called twice wrote the metadata of both invoices. The last one is the invoice of the document.
- The address of a link with a blank or an umlaut was written as it is; it is escaped (`%20`, `%C3%BC`).
- HTML: the line feeds of a `<pre>` were lost, and a picture in SVG ended the document with an error; it is drawn.

Added:

- `zabapdoc_cl_adoc_pdf_layout`: `width( )` and `height( )`, the room between the margins, and `markup_lines( )`, the lines of a text with markup.
- Forms: a condition may compare: `NAME=A` prints an element only when the value is A, `!NAME=A` when it is another one. The format `choice` prints a text for a value: `{STATUS:choice:A=Open;B=Closed}`.
- Forms: a text that looks like a placeholder is printed as it is with the character U+2060, which has no width, behind its `{`. There was no way to print `{x}` before.

Migration:

- An element in the flow that did not fit on its page is on the next one now: an image, a barcode, and the first row of a table with its header row.
- An XDP form converted again has other conditions for its check boxes and radio buttons; one that was converted before and stored keeps those it has.
- `file( )` of a CID-keyed OpenType font returns its outlines alone (CFF), as they are embedded.
- An SVG picture whose `svg` element has a `fill`, a `stroke` or an `opacity` looks as in a browser now.
- `restore( )` of a page also brings back the colour of the text and the font that `save( )` found.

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
