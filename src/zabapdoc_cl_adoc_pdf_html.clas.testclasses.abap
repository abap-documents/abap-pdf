CLASS ltcl_html DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    DATA mo_pdf    TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA mo_layout TYPE REF TO zabapdoc_cl_adoc_pdf_layout.
    DATA mo_font   TYPE REF TO zabapdoc_if_adoc_pdf_font.

    METHODS setup.
    "! A new document and layout, as every test begins with
    METHODS fresh.

    METHODS text_as_html            FOR TESTING.
    METHODS text_without_tags       FOR TESTING.
    METHODS inline_markup           FOR TESTING.
    METHODS links_and_anchors       FOR TESTING.
    METHODS blanks_and_line_breaks  FOR TESTING.
    METHODS entities_of_a_text      FOR TESTING.
    METHODS headings                FOR TESTING.
    METHODS paragraph_alignment     FOR TESTING.
    METHODS colours                 FOR TESTING.
    METHODS lists                   FOR TESTING.
    METHODS list_right_to_left      FOR TESTING.
    METHODS table_of_cells          FOR TESTING.
    METHODS table_right_to_left     FOR TESTING.
    METHODS image_in_the_text       FOR TESTING.
    METHODS skipped_parts           FOR TESTING.
    METHODS broken_html             FOR TESTING.
    METHODS page_break_before       FOR TESTING.
    METHODS structure_of_the_text   FOR TESTING.
    METHODS layout_as_it_was        FOR TESTING.
    METHODS file_of_a_text          FOR TESTING.
    METHODS brackets_in_attributes  FOR TESTING.
    METHODS head_not_closed         FOR TESTING.
    METHODS colours_of_an_editor    FOR TESTING.
    METHODS more_entities           FOR TESTING.
    METHODS caption_of_a_table      FOR TESTING.
    METHODS cells_over_columns_and_rows FOR TESTING.
    METHODS image_within_the_margins FOR TESTING.
    METHODS items_without_a_text    FOR TESTING.
    METHODS structure_of_an_item    FOR TESTING.
    METHODS image_as_svg            FOR TESTING.
    METHODS lines_of_a_pre          FOR TESTING.

    "! Flow HTML into the layout of the test
    METHODS html
      IMPORTING
        val TYPE string.

    "! How often a text is shown on the first page
    METHODS shown
      IMPORTING
        text          TYPE string
      RETURNING
        VALUE(result) TYPE i.

    METHODS content
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.

CLASS ltcl_html IMPLEMENTATION.

  METHOD setup.
    fresh( ).
  ENDMETHOD.

  METHOD fresh.
    " A4 in points with a margin of 50, Courier at 10 points: 6 points a
    " character, a line every 12.5 points, the first baseline at 783.28
    mo_pdf = zabapdoc_cl_adoc_pdf=>create( ).
    mo_font = mo_pdf->font( `Courier` ).
    CREATE OBJECT mo_layout EXPORTING PDF = mo_pdf.
    mo_layout->set_margins( left   = 50
                            top    = 50
                            right  = 50
                            bottom = 50 ).
  ENDMETHOD.

  METHOD html.
    zabapdoc_cl_adoc_pdf_html=>flow( pdf    = mo_pdf
                                     layout = mo_layout
                                     val    = val
                                     font   = mo_font ).
  ENDMETHOD.

  METHOD content.
    result = mo_pdf->page( 1 )->content( ).
  ENDMETHOD.

  METHOD shown.
    result = count( val = content( )
                    sub = |{ mo_font->encode( text ) } Tj| ).
  ENDMETHOD.

  METHOD text_as_html.
    cl_abap_unit_assert=>assert_equals( exp = `a &amp; b &lt;c&gt;`
                                        act = zabapdoc_cl_adoc_pdf_html=>html_text( `a & b <c>` ) ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_pdf_html=>html_text( `` ) ).
  ENDMETHOD.

  METHOD inline_markup.
    DATA temp1 TYPE xsdboolean.
    DATA temp2 TYPE xsdboolean.
    DATA temp3 TYPE xsdboolean.
    DATA temp4 TYPE xsdboolean.
    " bold is the second font of the document, italic the third; the
    " blank before a word stands before its markup
    html( `<p>a <b>b</b> <em>c</em> <u>d</u></p>` ).
    temp1 = boolc( content( ) CS |BT /F1 10 Tf 50 783.28 Td { mo_font->encode( `a ` ) } Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp1 ).
    temp2 = boolc( content( ) CS |BT /F2 10 Tf 62 783.28 Td { mo_font->encode( `b` ) } Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp2 ).
    temp3 = boolc( content( ) CS |BT /F3 10 Tf 74 783.28 Td { mo_font->encode( `c` ) } Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp3 ).
    " the underline is as wide as the letter
    temp4 = boolc( content( ) CS `86 782.28 m 92 782.28 l S` ).
    cl_abap_unit_assert=>assert_true( temp4 ).
  ENDMETHOD.

  METHOD links_and_anchors.
    DATA temp5 TYPE xsdboolean.
    DATA temp6 TYPE xsdboolean.
    DATA temp7 TYPE xsdboolean.
    DATA temp8 TYPE xsdboolean.
    " a link is blue and underlined; the target of a link is plain text, and
    " what follows either of them is too
    html( `<p><a href="https://example.com">x</a> y</p>` ).
    temp5 = boolc( content( ) CS `0 0 0.8 rg` ).
    cl_abap_unit_assert=>assert_true( temp5 ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = count( val = content( ) sub = ` l S` ) ).
    fresh( ).
    html( `<p><a name="top">x</a> <b><a id="t">y</a></b> z</p>` ).
    temp6 = boolc( content( ) CS `0 0 0.8 rg` ).
    cl_abap_unit_assert=>assert_false( temp6 ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = count( val = content( ) sub = ` l S` ) ).
    temp7 = boolc( content( ) CS |BT /F2 10 Tf 62 783.28 Td { mo_font->encode( `y` ) } Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp7 ).
    temp8 = boolc( content( ) CS |BT /F1 10 Tf 68 783.28 Td { mo_font->encode( ` z` ) } Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp8 ).
  ENDMETHOD.

  METHOD blanks_and_line_breaks.
    DATA temp9 TYPE xsdboolean.
    DATA temp10 TYPE xsdboolean.
    " blanks, tabs and line feeds are one blank; a br is a line feed, and
    " the markup goes on behind it
    html( |<p>  a\n   b\t c <b>d<br>  e</b></p>| ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( `a b c ` ) ).
    temp9 = boolc( content( ) CS |BT /F2 10 Tf 86 783.28 Td { mo_font->encode( `d` ) } Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp9 ).
    temp10 = boolc( content( ) CS |BT /F2 10 Tf 50 770.78 Td { mo_font->encode( `e` ) } Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp10 ).
  ENDMETHOD.

  METHOD entities_of_a_text.
    " named, decimal and in hex; one that is not known stays, and what
    " looks like a tag afterwards is text
    html( `<p>&amp; &lt;b&gt; &#65;&#x42; &nope; a &lt; b</p>` ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( `& <b> AB &nope; a < b` ) ).
    " in hex up to six digits; seven, or beyond U+10FFFF, stay as written
    fresh( ).
    html( `<p>&#x000043; &#x0000043; &#x110000;</p>` ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( `C &#x0000043; &#x110000;` ) ).
  ENDMETHOD.

  METHOD headings.
    DATA temp11 TYPE xsdboolean.
    DATA temp12 TYPE xsdboolean.
    " a heading is bold and larger by its level; half of the text size is
    " between two paragraphs
    html( `<h1>T</h1><p>x</p><h3>S</h3>` ).
    temp11 = boolc( content( ) CS |BT /F2 20 Tf 50 | ).
    cl_abap_unit_assert=>assert_true( temp11 ).
    temp12 = boolc( content( ) CS |BT /F2 11.7 Tf 50 | ).
    cl_abap_unit_assert=>assert_true( temp12 ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( `x` ) ).
  ENDMETHOD.

  METHOD paragraph_alignment.
    DATA temp13 TYPE xsdboolean.
    DATA temp14 TYPE xsdboolean.
    " by style or by attribute; 495.28 points between the margins
    html( `<p style="text-align: right">ab</p><p align="center">ab</p><div dir="rtl">ab</div>` ).
    temp13 = boolc( content( ) CS |BT /F1 10 Tf 533.28 783.28 Td| ).
    cl_abap_unit_assert=>assert_true( temp13 ).
    temp14 = boolc( content( ) CS |BT /F1 10 Tf 291.64 | ).
    cl_abap_unit_assert=>assert_true( temp14 ).
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = count( val = content( )
                                                     sub = |BT /F1 10 Tf 533.28 | ) ).
  ENDMETHOD.

  METHOD colours.
    DATA temp15 TYPE xsdboolean.
    DATA temp16 TYPE xsdboolean.
    DATA temp17 TYPE xsdboolean.
    " of a span, a font and a block; #RGB and a name
    html( `<p><span style="color:#C00">a</span><font color="blue">b</font></p><p style="color: #00ff00">c</p>` ).
    temp15 = boolc( content( ) CS |q 0.8 0 0 rg BT /F1 10 Tf 50 783.28 Td <61> Tj ET Q| ).
    cl_abap_unit_assert=>assert_true( temp15 ).
    temp16 = boolc( content( ) CS |q 0 0 1 rg BT /F1 10 Tf 56 783.28 Td <62> Tj ET Q| ).
    cl_abap_unit_assert=>assert_true( temp16 ).
    temp17 = boolc( content( ) CS |q 0 1 0 rg BT /F1 10 Tf 50 | ).
    cl_abap_unit_assert=>assert_true( temp17 ).
  ENDMETHOD.

  METHOD lists.
    DATA temp18 TYPE xsdboolean.
    DATA temp19 TYPE xsdboolean.
    " the items start 18 points further right, their bullet or number
    " stands in that margin; an item that is not closed ends at the next
    html( `<ul><li>one<li>two</ul><ol><li>x</li></ol>` ).
    temp18 = boolc( content( ) CS |BT /F1 10 Tf 68 783.28 Td { mo_font->encode( `one` ) } Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp18 ).
    temp19 = boolc( content( ) CS |BT /F1 10 Tf 68 770.78 Td { mo_font->encode( `two` ) } Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp19 ).
    " two bullets and the number, each 12.6 points left of its item
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = count( val = content( )
                                                     sub = |BT /F1 10 Tf 55.4 | ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( `1.` ) ).
    " behind the lists the margin is where it was
    cl_abap_unit_assert=>assert_equals( exp = `50`
                                        act = zabapdoc_cl_adoc_pdf_writer=>num( mo_layout->margin_left( ) ) ).
  ENDMETHOD.

  METHOD table_of_cells.
    DATA temp20 TYPE xsdboolean.
    DATA temp21 TYPE xsdboolean.
    " a first row of header cells is the header row; the cells are their
    " text, a column is aligned as its first cell
    html( `<table><tr><th>A</th><th align="right">B</th></tr>` &&
          `<tr><td>1 <b>x</b><br>y</td><td>2</td></tr><tr><td>3</td></tr></table>` ).
    temp20 = boolc( content( ) CS `0.91 0.91 0.91 rg` ).
    cl_abap_unit_assert=>assert_true( temp20 ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( `A` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( `1 x y` ) ).
    " `2` ends three points before the right margin
    temp21 = boolc( content( ) CS |Tf 536.28 761.78 Td <32> Tj| ).
    cl_abap_unit_assert=>assert_true( temp21 ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( `3` ) ).
  ENDMETHOD.

  METHOD table_right_to_left.
    DATA temp22 TYPE xsdboolean.
    DATA temp23 TYPE xsdboolean.
    html( `<table dir="rtl"><tr><td>1</td><td>2</td></tr></table>` ).
    " two columns of 247.64: the first one ends at 545.28, `1` three before it
    temp22 = boolc( content( ) CS |Tf 536.28 780.28 Td <31> Tj| ).
    cl_abap_unit_assert=>assert_true( temp22 ).
    temp23 = boolc( content( ) CS |Tf 288.64 780.28 Td <32> Tj| ).
    cl_abap_unit_assert=>assert_true( temp23 ).
  ENDMETHOD.

  METHOD image_in_the_text.
    " a PNG of 2 x 2 pixels in the HTML itself, 40 pixels wide: 30 points;
    " one that would have to be fetched is left out
    DATA lv_hex TYPE string.
    DATA lv_png TYPE xstring.
    DATA temp24 TYPE xsdboolean.
    lv_hex = `89504E470D0A1A0A0000000D4948445200000002000000020802000000FDD49A73000000054944415478DA63F8CF51E86AD7` &&
             `0000000D49444154C0C000C20CFF8100001FEE05FB61FE8DCC0000000049454E44AE426082`.
    lv_png = lv_hex.
    html( |<p>a</p><img src="https://example.org/x.png">| &&
          |<img width="40" src="data:image/png;base64,{ zabapdoc_cl_adoc_pdf_context=>conv_encode_x_base64( lv_png ) }"><p>b</p>| ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = content( )
                                                     sub = ` Do Q` ) ).
    temp24 = boolc( content( ) CS `q 30 0 0 30 50 ` ).
    cl_abap_unit_assert=>assert_true( temp24 ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( `b` ) ).
  ENDMETHOD.

  METHOD skipped_parts.
    " head, style, script and comments are no text - whatever is in them
    html( `<html><head><title>T</title><style>p { color: red } a<b</style></head><body>` &&
          `<script>if (a<b) { x = "</p>"; }</script><!-- <b>no</b> --><p>yes</p></body></html>` ).
    cl_abap_unit_assert=>assert_equals( exp = |BT /F1 10 Tf 50 783.28 Td { mo_font->encode( `yes` ) } Tj ET|
                                        act = content( ) ).
  ENDMETHOD.

  METHOD broken_html.
    DATA temp25 TYPE xsdboolean.
    " a tag that is never closed ends with the text, one that was never
    " opened is nothing, an unknown element is its content
    html( `</b>a</div> <x-y>b</x-y> <b>c` ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( `a b ` ) ).
    temp25 = boolc( content( ) CS |BT /F2 10 Tf 74 783.28 Td { mo_font->encode( `c` ) } Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp25 ).
    " nothing at all
    fresh( ).
    html( `` ).
    html( `<p></p><br>` ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = mo_pdf->page_count( ) ).
  ENDMETHOD.

  METHOD page_break_before.
    DATA temp26 TYPE xsdboolean.
    html( `<p>a</p><h2 style="page-break-before: always">b</h2>` ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = mo_pdf->page_count( ) ).
    temp26 = boolc( mo_pdf->page( 2 )->content( ) CS |BT /F2 15 Tf 50 | ).
    cl_abap_unit_assert=>assert_true( temp26 ).
  ENDMETHOD.

  METHOD structure_of_the_text.
    DATA lo_struct TYPE REF TO zabapdoc_cl_adoc_pdf_struct.
    DATA temp1 TYPE string_table.
    DATA lt_tag LIKE temp1.
    DATA lv_tag LIKE LINE OF lt_tag.
    " tagged: headings, paragraphs, a list with its items, a table
    mo_pdf->set_pdfua( ).
    html( `<h2>T</h2><p>x</p><ul><li>a</li></ul><table><tr><th>H</th></tr><tr><td>1</td></tr></table>` ).
    lo_struct = mo_pdf->structure( ).
    CLEAR temp1.
    INSERT `Document` INTO TABLE temp1.
    INSERT `H2` INTO TABLE temp1.
    INSERT `P` INTO TABLE temp1.
    INSERT `L` INTO TABLE temp1.
    INSERT `LI` INTO TABLE temp1.
    INSERT `Lbl` INTO TABLE temp1.
    INSERT `LBody` INTO TABLE temp1.
    INSERT `Table` INTO TABLE temp1.
    INSERT `TR` INTO TABLE temp1.
    INSERT `TH` INTO TABLE temp1.
    INSERT `TR` INTO TABLE temp1.
    INSERT `TD` INTO TABLE temp1.
    lt_tag = temp1.
    LOOP AT lt_tag INTO lv_tag.
      cl_abap_unit_assert=>assert_equals( exp = lv_tag
                                          act = lo_struct->tag( sy-tabix )
                                          msg = |element { sy-tabix }| ).
    ENDLOOP.
    cl_abap_unit_assert=>assert_initial( lo_struct->tag( 13 ) ).
    " the list was closed: what follows belongs to the document again
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lo_struct->current( ) ).
  ENDMETHOD.

  METHOD layout_as_it_was.
    DATA temp27 TYPE xsdboolean.
    " behind the HTML the layout has the font and the size of its text
    html( `<h1>T</h1>` ).
    mo_layout->text( `after` ).
    temp27 = boolc( content( ) CS |BT /F1 10 Tf 50 | ).
    cl_abap_unit_assert=>assert_true( temp27 ).
  ENDMETHOD.

  METHOD file_of_a_text.
    " a file from one call; its title is the one of the HTML
    DATA lv_hex TYPE string.
    DATA temp28 TYPE xsdboolean.
    DATA temp29 TYPE xsdboolean.
    lv_hex = zabapdoc_cl_adoc_pdf_html=>render( `<title>My title</title><h1>Hello</h1><p>World</p>` ).
    cl_abap_unit_assert=>assert_equals( exp = `255044462D` act = substring( val = lv_hex
                                                                            len = 10 ) ).
    temp28 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex(
|/Title <{ zabapdoc_cl_adoc_pdf_writer=>hex_utf16( `My title` ) }>| ) ).
    cl_abap_unit_assert=>assert_true( temp28 ).
    " the one asked for comes first
    lv_hex = zabapdoc_cl_adoc_pdf_html=>render( val   = `<title>My title</title><p>World</p>`
                                                title = `Other` ).
    temp29 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex(
|/Title <{ zabapdoc_cl_adoc_pdf_writer=>hex_utf16( `Other` ) }>| ) ).
    cl_abap_unit_assert=>assert_true( temp29 ).
  ENDMETHOD.

  METHOD list_right_to_left.
    DATA temp30 TYPE xsdboolean.
    DATA temp31 TYPE xsdboolean.
    DATA temp32 TYPE xsdboolean.
    " from right to left the items end 18 points before the right margin,
    " and their bullet stands in that margin
    html( `<ul dir="rtl"><li>ab</li></ul><p>cd</p>` ).
    temp30 = boolc( content( ) CS |BT /F1 10 Tf 515.28 783.28 Td { mo_font->encode( `ab` ) } Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp30 ).
    temp31 = boolc( content( ) CS |BT /F1 10 Tf 533.88 783.28 Td <95> Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp31 ).
    " behind the list the margins and the direction are what they were
    temp32 = boolc( content( ) CS |BT /F1 10 Tf 50 765.78 Td { mo_font->encode( `cd` ) } Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp32 ).
  ENDMETHOD.

  METHOD text_without_tags.
    " the text of every block on a line of its own; what is no text of
    " the document is left out
    cl_abap_unit_assert=>assert_equals(
        exp = |Title\nA bold word & more\none\ntwo\nPos Text\n10 Pump\na < b|
        act = zabapdoc_cl_adoc_pdf_html=>plain_text(
                  `<head><title>no</title><style>p { x: 1 }</style></head><h1>Title</h1>` &&
                  |<p>A  <b>bold</b>\n word &amp; more</p><!-- <p>no</p> --><ul><li>one<li>two</ul>| &&
                  `<table><tr><th>Pos</th><th>Text</th></tr><tr><td>10</td><td>Pump</td></tr></table>a < b` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `plain`
                                        act = zabapdoc_cl_adoc_pdf_html=>plain_text( `plain` ) ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_pdf_html=>plain_text( `<p></p><br>` ) ).
  ENDMETHOD.

  METHOD brackets_in_attributes.
    " a > in a value ends no tag; a quote that is never closed is none
    html( `<p title="a > b">Hello</p><p title = 'c > d'>two</p>` ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( `Hello` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( `two` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = count( val = content( ) sub = ` Tj` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = |Hello\nx\ny|
        act = zabapdoc_cl_adoc_pdf_html=>plain_text( `<p title="a > b">Hello</p><p title="c>x</p><p a=>y</p>` ) ).
  ENDMETHOD.

  METHOD head_not_closed.
    " the end tag of a head may be left out
    DATA lv_html TYPE string.
    DATA temp33 TYPE xsdboolean.
    lv_html = `<html><head><title>T</title><meta charset="utf-8"><body><p>yes</p></body></html>`.
    html( lv_html ).
    cl_abap_unit_assert=>assert_equals( exp = |BT /F1 10 Tf 50 783.28 Td { mo_font->encode( `yes` ) } Tj ET|
                                        act = condense( content( ) ) ).
    temp33 = boolc( zabapdoc_cl_adoc_pdf_html=>plain_text( lv_html ) CS `yes` ).
    cl_abap_unit_assert=>assert_true( temp33 ).
  ENDMETHOD.

  METHOD colours_of_an_editor.
    html( `<p style="color: rgb(255, 0, 0) !important">r</p><p style="color:rgba(0%, 100%, 0%, .5)">g</p>` &&
          `<p style="color:Fuchsia">f</p><p style="color:rgb(1,x,2)">n</p>` ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = count( val = content( ) sub = `1 0 0 rg` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = count( val = content( ) sub = `0 1 0 rg` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = count( val = content( ) sub = `1 0 1 rg` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 3 act = count( val = content( ) sub = ` rg` ) ).
  ENDMETHOD.

  METHOD more_entities.
    " u grave, E acute, a superscript two, an arrow, the en dash of
    " Windows; what is no character stays as it is written
    DATA temp3 TYPE xstring.
    temp3 = `C3B9C389C2B2E28692E28093`.
    cl_abap_unit_assert=>assert_equals(
        exp = zabapdoc_cl_adoc_pdf_context=>conv_get_string_by_xstring( temp3 )
        act = zabapdoc_cl_adoc_pdf_html=>plain_text( `&ugrave;&Eacute;&sup2;&rarr;&#150;` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `a&#0;b&#1;c&#xD800;d`
        act = zabapdoc_cl_adoc_pdf_html=>plain_text( `a&#0;b&#1;c&#xD800;d` ) ).
  ENDMETHOD.

  METHOD caption_of_a_table.
    DATA temp34 TYPE xsdboolean.
    " above the table, in the middle; a table of nothing else has it too
    html( `<table><caption>Sales</caption><tr><td>1</td></tr></table><table><caption>Only</caption></table>` ).
    " 495.28 wide, five characters of 6
    temp34 = boolc( content( ) CS |BT /F1 10 Tf 282.64 783.28 Td { mo_font->encode( `Sales` ) } Tj ET| ).
    cl_abap_unit_assert=>assert_true(
        temp34 ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( `1` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( `Only` ) ).
  ENDMETHOD.

  METHOD cells_over_columns_and_rows.
    DATA temp1 TYPE string_table.
    DATA temp4 LIKE temp1.
    DATA lv_text LIKE LINE OF temp4.
      DATA temp35 TYPE xsdboolean.
    DATA temp3 TYPE string_table.
    DATA temp5 LIKE temp3.
      DATA temp36 TYPE xsdboolean.
    DATA temp37 TYPE xsdboolean.
    " two columns of 247.64: what stands in the second one starts at 300.64
    html( `<table><tr><td>a</td><td>b</td></tr><tr><td colspan="2">c</td></tr>` &&
          `<tr><td rowspan="2">d</td><td>e</td></tr><tr><td>f</td></tr><tr><td>g</td><td>h</td></tr></table>` ).
    CLEAR temp1.
    INSERT `a` INTO TABLE temp1.
    INSERT `c` INTO TABLE temp1.
    INSERT `d` INTO TABLE temp1.
    INSERT `g` INTO TABLE temp1.
    temp4 = temp1.
    LOOP AT temp4 INTO lv_text.
      temp35 = boolc( content( ) CP |*Tf 53 +++.++ Td { mo_font->encode( lv_text ) } Tj*| ).
      cl_abap_unit_assert=>assert_true( act = temp35
                                        msg = lv_text ).
    ENDLOOP.
    CLEAR temp3.
    INSERT `b` INTO TABLE temp3.
    INSERT `e` INTO TABLE temp3.
    INSERT `f` INTO TABLE temp3.
    INSERT `h` INTO TABLE temp3.
    temp5 = temp3.
    LOOP AT temp5 INTO lv_text.
      temp36 = boolc( content( ) CP |*Tf 300.64 +++.++ Td { mo_font->encode( lv_text ) } Tj*| ).
      cl_abap_unit_assert=>assert_true( act = temp36
                                        msg = lv_text ).
    ENDLOOP.
    " columns no cell starts in are none: one column, over the whole width
    fresh( ).
    html( `<table><tr><td colspan="5" align="right">x</td></tr></table>` ).
    temp37 = boolc( content( ) CS |Tf 536.28 780.28 Td { mo_font->encode( `x` ) } Tj| ).
    cl_abap_unit_assert=>assert_true( temp37 ).
  ENDMETHOD.

  METHOD image_within_the_margins.
    DATA lv_hex TYPE string.
    DATA lv_png TYPE xstring.
    DATA lv_src TYPE string.
    DATA temp38 TYPE xsdboolean.
    DATA temp39 TYPE xsdboolean.
    DATA temp40 TYPE xsdboolean.
    DATA temp41 TYPE xsdboolean.
    lv_hex = `89504E470D0A1A0A0000000D4948445200000002000000020802000000FDD49A73000000054944415478DA63F8CF51E86AD7` &&
             `0000000D49444154C0C000C20CFF8100001FEE05FB61FE8DCC0000000049454E44AE426082`.
    lv_png = lv_hex.
    lv_src = |src="data:image/png;base64,{ zabapdoc_cl_adoc_pdf_context=>conv_encode_x_base64( lv_png ) }"|.
    " 3000 pixels are 2250 points: as wide as the text at most
    html( |<img width="3000" { lv_src }>| ).
    temp38 = boolc( content( ) CS `q 495.28 0 0 495.28 50 ` ).
    cl_abap_unit_assert=>assert_true( temp38 ).
    " and as high as the page has room for: 841.89 less the margins
    fresh( ).
    html( |<img width="40" height="3000" { lv_src }>| ).
    temp39 = boolc( content( ) CS ` 0 0 741.89 50 50 cm` ).
    cl_abap_unit_assert=>assert_true( temp39 ).
    " aligned as its paragraph: 30 points in the middle and at the right
    fresh( ).
    html( |<p align="center"><img width="40" { lv_src }></p><p align="right"><img width="40" { lv_src }></p>| ).
    temp40 = boolc( content( ) CS `q 30 0 0 30 282.64 ` ).
    cl_abap_unit_assert=>assert_true( temp40 ).
    temp41 = boolc( content( ) CS `q 30 0 0 30 515.28 ` ).
    cl_abap_unit_assert=>assert_true( temp41 ).
  ENDMETHOD.

  METHOD items_without_a_text.
    DATA lv_hex TYPE string.
    DATA lv_png TYPE xstring.
    DATA lv_src TYPE string.
    lv_hex = `89504E470D0A1A0A0000000D4948445200000002000000020802000000FDD49A73000000054944415478DA63F8CF51E86AD7` &&
             `0000000D49444154C0C000C20CFF8100001FEE05FB61FE8DCC0000000049454E44AE426082`.
    lv_png = lv_hex.
    lv_src = |src="data:image/png;base64,{ zabapdoc_cl_adoc_pdf_context=>conv_encode_x_base64( lv_png ) }"|.
    " an item that starts with an image, a table or a list has its bullet
    html( |<ul><li><img width="40" { lv_src }></li><li><table><tr><td>x</td></tr></table></li>| &&
          `<li><ul><li>y</li></ul></li></ul>` ).
    cl_abap_unit_assert=>assert_equals( exp = 4 act = count( val = content( )
                                                             sub = `<95> Tj` ) ).
  ENDMETHOD.

  METHOD structure_of_an_item.
    DATA lo_struct TYPE REF TO zabapdoc_cl_adoc_pdf_struct.
    DATA temp6 TYPE string_table.
    DATA lt_tag LIKE temp6.
    DATA lv_tag LIKE LINE OF lt_tag.
    DATA lo_writer TYPE REF TO zabapdoc_cl_adoc_pdf_writer.
    DATA lv_hex TYPE string.
    DATA temp8 TYPE zabapdoc_cl_adoc_pdf_struct=>ty_t_page.
    DATA temp9 LIKE LINE OF temp8.
    DATA temp42 TYPE xsdboolean.
    DATA temp43 TYPE xsdboolean.
    DATA temp44 TYPE xsdboolean.
    " a list and a paragraph in an item belong to the body of the item: an
    " LI has a label and a body only
    mo_pdf->set_pdfua( ).
    html( `<ul><li>a<ul><li>b</li></ul><p>c</p></li><li>d</li></ul>` ).
    lo_struct = mo_pdf->structure( ).
    CLEAR temp6.
    INSERT `Document` INTO TABLE temp6.
    INSERT `L` INTO TABLE temp6.
    INSERT `LI` INTO TABLE temp6.
    INSERT `Lbl` INTO TABLE temp6.
    INSERT `LBody` INTO TABLE temp6.
    INSERT `L` INTO TABLE temp6.
    INSERT `LI` INTO TABLE temp6.
    INSERT `Lbl` INTO TABLE temp6.
    INSERT `LBody` INTO TABLE temp6.
    INSERT `P` INTO TABLE temp6.
    INSERT `LI` INTO TABLE temp6.
    INSERT `Lbl` INTO TABLE temp6.
    INSERT `LBody` INTO TABLE temp6.
    lt_tag = temp6.
    LOOP AT lt_tag INTO lv_tag.
      cl_abap_unit_assert=>assert_equals( exp = lv_tag
                                          act = lo_struct->tag( sy-tabix )
                                          msg = |element { sy-tabix }| ).
    ENDLOOP.
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lo_struct->current( ) ).
    " the root is the object 1 and the element n the object n + 1: the
    " inner list and the paragraph are kids of the body, not of the item
    CREATE OBJECT lo_writer TYPE zabapdoc_cl_adoc_pdf_writer EXPORTING COMPRESS = abap_false.
    CLEAR temp8.
    temp9-page = mo_pdf->page( 1 ).
    temp9-id = 99.
    INSERT temp9 INTO TABLE temp8.
    lv_hex = lo_writer->render( lo_struct->write( writer = lo_writer
                                                  t_page = temp8 ) ).
    temp42 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `/S /LBody /P 4 0 R ` ) ).
    cl_abap_unit_assert=>assert_true( temp42 ).
    temp43 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `/S /L /P 6 0 R ` ) ).
    cl_abap_unit_assert=>assert_true( temp43 ).
    temp44 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `/S /P /P 6 0 R ` ) ).
    cl_abap_unit_assert=>assert_true( temp44 ).
  ENDMETHOD.

  METHOD image_as_svg.
    " a picture in SVG is drawn: 40 pixels are 30 points
    DATA lv_svg TYPE xstring.
    DATA lv_content TYPE string.
    DATA temp45 TYPE xsdboolean.
    lv_svg = zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string(
        `<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 2 1"><rect width="2" height="1" fill="#f00"/></svg>` ).
    html( |<img width="40" src="data:image/svg+xml;base64,{ zabapdoc_cl_adoc_pdf_context=>conv_encode_x_base64( lv_svg ) }"><p>b</p>| ).
    lv_content = content( ).
    temp45 = boolc( lv_content CS |1 0 0 rg\n50 791.89 m\n80 791.89 l\n80 776.89 l\n50 776.89 l\nh\nf| ).
    cl_abap_unit_assert=>assert_true( temp45 ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( `b` ) ).
  ENDMETHOD.

  METHOD lines_of_a_pre.
    DATA temp46 TYPE xsdboolean.
    " the line feeds of a preformatted text are kept, the first one is none
    html( |<pre>\none two\n\n<b>three\nfour</b>\n<i>five</i>\n</pre><p>a\nb</p>| ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( `one two` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( `three` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( `four` ) ).
    " below the four lines above it, one of them empty
    temp46 = boolc( content( ) CS |BT /F3 10 Tf 50 733.28 Td { mo_font->encode( `five` ) } Tj ET| ).
    cl_abap_unit_assert=>assert_true( temp46 ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = shown( `a b` ) ).
  ENDMETHOD.

ENDCLASS.
