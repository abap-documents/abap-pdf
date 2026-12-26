CLASS ltcl_font_emb DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PUBLIC SECTION.

    "! A PDF/A-3b file with the built-in fonts only: a heading in bold, a
    "! line with an umlaut, the sharp s, accents and the euro, a line of the other Latin
    "! letters of Europe. .github/scripts/pdf-validate.mjs hands the same
    "! file to veraPDF
    CLASS-METHODS document
      IMPORTING
        compress      TYPE abap_bool DEFAULT abap_true
      RETURNING
        VALUE(result) TYPE xstring.

    "! Naive, u umlaut, sharp s, cafe: 1,234.56 euro - with the diaeresis, the
    "! umlaut, the sharp s, the e acute and the euro sign
    CLASS-METHODS sample
      RETURNING
        VALUE(result) TYPE string.

    "! One letter of every Latin language of the EU beyond Latin-1
    CLASS-METHODS sample_ext
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.

    METHODS regular_font            FOR TESTING.
    METHODS bold_font               FOR TESTING.
    METHODS every_character         FOR TESTING.
    METHODS outside                 FOR TESTING.
    METHODS pdfa_read_back          FOR TESTING.
    METHODS pdfa_form               FOR TESTING.

    CLASS-METHODS chars
      IMPORTING
        val           TYPE string_table
      RETURNING
        VALUE(result) TYPE string.

    "! The text of the Tj operators of a file that is not deflated, read
    "! through the ToUnicode maps of its fonts - what a viewer copies
    METHODS read_back
      IMPORTING
        content       TYPE xstring
      RETURNING
        VALUE(result) TYPE string_table.

ENDCLASS.

CLASS ltcl_font_emb IMPLEMENTATION.

  METHOD chars.
    " a code point in decimal, or a text as it is - the source stays ASCII
    DATA lv_part LIKE LINE OF val.
        DATA temp1 TYPE i.
    LOOP AT val INTO lv_part.
      IF lv_part CO `0123456789`.
        temp1 = lv_part.
        result = result && zabapdoc_cl_adoc_pdf_font_std=>char( temp1 ).
      ELSE.
        result = result && lv_part.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD sample.
    DATA temp2 TYPE string_table.
    CLEAR temp2.
    INSERT `Na` INTO TABLE temp2.
    INSERT `239` INTO TABLE temp2.
    INSERT `ve, ` INTO TABLE temp2.
    INSERT `252` INTO TABLE temp2.
    INSERT ` ` INTO TABLE temp2.
    INSERT `223` INTO TABLE temp2.
    INSERT `, caf` INTO TABLE temp2.
    INSERT `233` INTO TABLE temp2.
    INSERT `: 1,234.56 ` INTO TABLE temp2.
    INSERT `8364` INTO TABLE temp2.
    result = chars( temp2 ).
  ENDMETHOD.

  METHOD sample_ext.
    " Polish, Czech, Hungarian, Romanian, Latvian, Maltese, the quotes and
    " the dash
    DATA temp4 TYPE string_table.
    CLEAR temp4.
    INSERT `Za` INTO TABLE temp4.
    INSERT `380` INTO TABLE temp4.
    INSERT `243` INTO TABLE temp4.
    INSERT `322` INTO TABLE temp4.
    INSERT `263` INTO TABLE temp4.
    INSERT ` ` INTO TABLE temp4.
    INSERT `268` INTO TABLE temp4.
    INSERT `345` INTO TABLE temp4.
    INSERT ` ` INTO TABLE temp4.
    INSERT `336` INTO TABLE temp4.
    INSERT `337` INTO TABLE temp4.
    INSERT ` ` INTO TABLE temp4.
    INSERT `537` INTO TABLE temp4.
    INSERT `539` INTO TABLE temp4.
    INSERT ` ` INTO TABLE temp4.
    INSERT `275` INTO TABLE temp4.
    INSERT `311` INTO TABLE temp4.
    INSERT ` ` INTO TABLE temp4.
    INSERT `289` INTO TABLE temp4.
    INSERT `295` INTO TABLE temp4.
    INSERT ` ` INTO TABLE temp4.
    INSERT `8222` INTO TABLE temp4.
    INSERT `x` INTO TABLE temp4.
    INSERT `8220` INTO TABLE temp4.
    INSERT ` ` INTO TABLE temp4.
    INSERT `8211` INTO TABLE temp4.
    INSERT ` ` INTO TABLE temp4.
    INSERT `8226` INTO TABLE temp4.
    INSERT ` ` INTO TABLE temp4.
    INSERT `8230` INTO TABLE temp4.
    result = chars( temp4 ).
  ENDMETHOD.

  METHOD document.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_regular TYPE REF TO zabapdoc_if_adoc_pdf_font.
    DATA lo_bold TYPE REF TO zabapdoc_if_adoc_pdf_font.
    DATA lo_page TYPE REF TO zabapdoc_cl_adoc_pdf_page.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = compress ).
    lo_pdf->set_pdfa( )->set_info( title = `Built-in font` ).
    lo_regular = lo_pdf->font_ttf( zabapdoc_cl_adoc_pdf_font_emb=>regular( ) ).
    lo_bold = lo_pdf->font_ttf( zabapdoc_cl_adoc_pdf_font_emb=>bold( ) ).
    lo_page = lo_pdf->add_page( ).
    lo_page->set_font( font = lo_bold
                       size = 16 ).
    lo_page->text( x   = 56
                   y   = 60
                   val = `Invoice 90004711 - ACME GmbH` ).
    lo_page->set_font( font = lo_regular
                       size = 12 ).
    lo_page->text( x   = 56
                   y   = 90
                   val = sample( ) ).
    lo_page->text( x   = 56
                   y   = 110
                   val = sample_ext( ) ).
    result = lo_pdf->render( ).
  ENDMETHOD.

  METHOD regular_font.
    DATA lo_font TYPE REF TO zabapdoc_cl_adoc_pdf_font_ttf.
    DATA lv_head TYPE x LENGTH 4.
    DATA lv_file TYPE xstring.
    DATA temp6 TYPE string.
    DATA temp7 TYPE i.
    DATA temp8 TYPE i.
    DATA temp9 TYPE i.
    CREATE OBJECT lo_font TYPE zabapdoc_cl_adoc_pdf_font_ttf EXPORTING content = zabapdoc_cl_adoc_pdf_font_emb=>regular( ) resource = `F1`.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_font_emb=>c_regular
                                        act = lo_font->name( ) ).
    " a TrueType file, the same bytes on every call
    lv_file = zabapdoc_cl_adoc_pdf_font_emb=>regular( ).
    lv_head = lv_file(4).
    temp6 = lv_head.
    cl_abap_unit_assert=>assert_equals( exp = `00010000`
                                        act = temp6 ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_font_emb=>regular( )
                                        act = zabapdoc_cl_adoc_pdf_font_emb=>regular( ) ).
    " the widths of DejaVu Sans: A 684, i 278, the euro 636 thousandths
    temp7 = lo_font->zabapdoc_if_adoc_pdf_font~width( val = `A` size = 1000 ).
    cl_abap_unit_assert=>assert_equals( exp = 684
                                        act = temp7 ).
    temp8 = lo_font->zabapdoc_if_adoc_pdf_font~width( val = `i` size = 1000 ).
    cl_abap_unit_assert=>assert_equals( exp = 278
                                        act = temp8 ).
    temp9 = lo_font->zabapdoc_if_adoc_pdf_font~width( val = zabapdoc_cl_adoc_pdf_font_std=>char( 8364 ) size = 1000 ).
    cl_abap_unit_assert=>assert_equals( exp = 636
                                        act = temp9 ).
  ENDMETHOD.

  METHOD bold_font.
    DATA lo_font TYPE REF TO zabapdoc_cl_adoc_pdf_font_ttf.
    DATA temp10 TYPE i.
    CREATE OBJECT lo_font TYPE zabapdoc_cl_adoc_pdf_font_ttf EXPORTING content = zabapdoc_cl_adoc_pdf_font_emb=>bold( ) resource = `F1`.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_font_emb=>c_bold
                                        act = lo_font->name( ) ).
    " bold is wider: A 774
    temp10 = lo_font->zabapdoc_if_adoc_pdf_font~width( val = `A` size = 1000 ).
    cl_abap_unit_assert=>assert_equals( exp = 774
                                        act = temp10 ).
  ENDMETHOD.

  METHOD every_character.
    " every character the script keeps has a glyph, in both fonts
    TYPES: BEGIN OF ty_s_range,
             low  TYPE i,
             high TYPE i,
           END OF ty_s_range.
    TYPES temp1 TYPE STANDARD TABLE OF ty_s_range WITH DEFAULT KEY.
DATA lt_range TYPE temp1.
    DATA temp11 LIKE lt_range.
    DATA temp12 LIKE LINE OF temp11.
    DATA lo_regular TYPE REF TO zabapdoc_cl_adoc_pdf_font_ttf.
    DATA lo_bold TYPE REF TO zabapdoc_cl_adoc_pdf_font_ttf.
    DATA lv_count TYPE i.
    DATA ls_range LIKE LINE OF lt_range.
      DATA lv_cp LIKE ls_range-low.
    CLEAR temp11.
    temp12-low = 32.
    temp12-high = 126.
    INSERT temp12 INTO TABLE temp11.
    temp12-low = 160.
    temp12-high = 383.
    INSERT temp12 INTO TABLE temp11.
    temp12-low = 402.
    temp12-high = 402.
    INSERT temp12 INTO TABLE temp11.
    temp12-low = 536.
    temp12-high = 539.
    INSERT temp12 INTO TABLE temp11.
    temp12-low = 710.
    temp12-high = 711.
    INSERT temp12 INTO TABLE temp11.
    temp12-low = 728.
    temp12-high = 733.
    INSERT temp12 INTO TABLE temp11.
    temp12-low = 8201.
    temp12-high = 8201.
    INSERT temp12 INTO TABLE temp11.
    temp12-low = 8209.
    temp12-high = 8209.
    INSERT temp12 INTO TABLE temp11.
    temp12-low = 8211.
    temp12-high = 8212.
    INSERT temp12 INTO TABLE temp11.
    temp12-low = 8216.
    temp12-high = 8218.
    INSERT temp12 INTO TABLE temp11.
    temp12-low = 8220.
    temp12-high = 8222.
    INSERT temp12 INTO TABLE temp11.
    temp12-low = 8224.
    temp12-high = 8226.
    INSERT temp12 INTO TABLE temp11.
    temp12-low = 8230.
    temp12-high = 8230.
    INSERT temp12 INTO TABLE temp11.
    temp12-low = 8239.
    temp12-high = 8240.
    INSERT temp12 INTO TABLE temp11.
    temp12-low = 8249.
    temp12-high = 8250.
    INSERT temp12 INTO TABLE temp11.
    temp12-low = 8364.
    temp12-high = 8364.
    INSERT temp12 INTO TABLE temp11.
    temp12-low = 8482.
    temp12-high = 8482.
    INSERT temp12 INTO TABLE temp11.
    temp12-low = 8722.
    temp12-high = 8722.
    INSERT temp12 INTO TABLE temp11.
    lt_range = temp11.
    CREATE OBJECT lo_regular TYPE zabapdoc_cl_adoc_pdf_font_ttf EXPORTING content = zabapdoc_cl_adoc_pdf_font_emb=>regular( ) resource = `F1`.
    CREATE OBJECT lo_bold TYPE zabapdoc_cl_adoc_pdf_font_ttf EXPORTING content = zabapdoc_cl_adoc_pdf_font_emb=>bold( ) resource = `F2`.
    lv_count = 0.
    LOOP AT lt_range INTO ls_range.
      lv_cp = ls_range-low.
      WHILE lv_cp <= ls_range-high.
        cl_abap_unit_assert=>assert_differs( exp = 0
                                             act = lo_regular->glyph( lv_cp )
                                             msg = |regular: no glyph for { lv_cp }| ).
        cl_abap_unit_assert=>assert_differs( exp = 0
                                             act = lo_bold->glyph( lv_cp )
                                             msg = |bold: no glyph for { lv_cp }| ).
        lv_count = lv_count + 1.
        lv_cp = lv_cp + 1.
      ENDWHILE.
    ENDLOOP.
    cl_abap_unit_assert=>assert_equals( exp = 353
                                        act = lv_count ).
  ENDMETHOD.

  METHOD outside.
    " Greek is not in it: the missing glyph, and PDF/A refuses it
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_page TYPE REF TO zabapdoc_cl_adoc_pdf_page.
        DATA lx TYPE REF TO zabapdoc_cx_adoc_pdf_error.
        DATA temp1 TYPE xsdboolean.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( ).
    lo_pdf->set_pdfa( ).
    lo_page = lo_pdf->add_page( ).
    lo_page->set_font( lo_pdf->font_ttf( zabapdoc_cl_adoc_pdf_font_emb=>regular( ) ) ).
    lo_page->text( x   = 10
                   y   = 10
                   val = zabapdoc_cl_adoc_pdf_font_std=>char( 937 ) ).
    TRY.
        lo_pdf->render( ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_pdf_error INTO lx.
        temp1 = boolc( lx->get_text( ) CS `no glyph` ).
        cl_abap_unit_assert=>assert_true( temp1 ).
    ENDTRY.
  ENDMETHOD.

  METHOD read_back.
    TYPES: BEGIN OF ty_s_map,
             glyph TYPE string,
             text  TYPE string,
           END OF ty_s_map.
    TYPES temp3 TYPE HASHED TABLE OF ty_s_map WITH UNIQUE KEY glyph.
DATA lt_map TYPE temp3.
    DATA lv_line TYPE string.

    DATA lv_text TYPE string.
    DATA lt_token TYPE zabapdoc_cl_adoc_pdf_reader=>ty_t_token.
    DATA lv_in LIKE abap_false.
    DATA lv_index TYPE i.
      DATA ls_token LIKE LINE OF lt_token.
      FIELD-SYMBOLS <temp1> LIKE LINE OF lt_token.
      DATA temp2 LIKE sy-tabix.
        DATA temp13 TYPE ty_s_map.
        FIELD-SYMBOLS <temp3> LIKE LINE OF lt_token.
        DATA temp4 LIKE sy-tabix.
      FIELD-SYMBOLS <temp14> LIKE LINE OF lt_token.
      DATA temp15 LIKE sy-tabix.
      DATA lv_hex TYPE string.
      DATA lv_off TYPE i.
        DATA lv_glyph TYPE string.
        DATA temp16 LIKE sy-subrc.
        DATA temp17 LIKE sy-tabix.
        DATA lv_utf16 TYPE ty_s_map-text.
        FIELD-SYMBOLS <temp5> LIKE LINE OF lt_map.
        DATA temp6 LIKE sy-tabix.
        DATA lv_cp TYPE x LENGTH 2.
        DATA lv_code TYPE i.
    lv_text = zabapdoc_cl_adoc_pdf_reader=>text_of( data = content
                                                          off  = 0
                                                          len  = xstrlen( content ) ).
    " the maps: <glyph> <UTF-16> per line between beginbfchar and endbfchar
    lt_token = zabapdoc_cl_adoc_pdf_reader=>tokens( lv_text ).
    lv_in = abap_false.
    lv_index = 1.
    WHILE lv_index <= lines( lt_token ).
      temp2 = sy-tabix.
      READ TABLE lt_token INDEX lv_index ASSIGNING <temp1>.
      sy-tabix = temp2.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      ls_token = <temp1>.
      IF ls_token-text = `beginbfchar`.
        lv_in = abap_true.
      ELSEIF ls_token-text = `endbfchar`.
        lv_in = abap_false.
      ELSEIF lv_in = abap_true AND ls_token-kind = `H` AND lv_index < lines( lt_token ).
        CLEAR temp13.
        temp13-glyph = ls_token-text.
        temp4 = sy-tabix.
        READ TABLE lt_token INDEX lv_index + 1 ASSIGNING <temp3>.
        sy-tabix = temp4.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        temp13-text = <temp3>-text.
        INSERT temp13 INTO TABLE lt_map.
        lv_index = lv_index + 1.
      ENDIF.
      lv_index = lv_index + 1.
    ENDWHILE.

    " the strings of Tj, glyph by glyph
    LOOP AT lt_token INTO ls_token WHERE kind = `H`.
      lv_index = sy-tabix.
      IF NOT ( lv_index = lines( lt_token ) ).
        temp15 = sy-tabix.
        READ TABLE lt_token INDEX lv_index + 1 ASSIGNING <temp14>.
        sy-tabix = temp15.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
      ENDIF.
      IF lv_index = lines( lt_token ) OR <temp14>-text <> `Tj`.
        CONTINUE.
      ENDIF.
      lv_hex = substring( val = ls_token-text
                                off = 1
                                len = strlen( ls_token-text ) - 2 ).
      CLEAR lv_line.
      lv_off = 0.
      WHILE lv_off + 4 <= strlen( lv_hex ).
        lv_glyph = |<{ substring( val = lv_hex off = lv_off len = 4 ) }>|.
        temp17 = sy-tabix.
        READ TABLE lt_map WITH KEY glyph = lv_glyph TRANSPORTING NO FIELDS.
        temp16 = sy-subrc.
        sy-tabix = temp17.
        IF NOT temp16 = 0.
          cl_abap_unit_assert=>fail( |the glyph { lv_glyph } is not in a ToUnicode map| ).
        ENDIF.
        temp6 = sy-tabix.
        READ TABLE lt_map WITH KEY glyph = lv_glyph ASSIGNING <temp5>.
        sy-tabix = temp6.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_utf16 = <temp5>-text.
        lv_cp = substring( val = lv_utf16
                           off = 1
                           len = 4 ).
        lv_code = lv_cp.
        lv_line = lv_line && zabapdoc_cl_adoc_pdf_font_std=>char( lv_code ).
        lv_off = lv_off + 4.
      ENDWHILE.
      INSERT lv_line INTO TABLE result.
    ENDLOOP.
  ENDMETHOD.

  METHOD pdfa_read_back.
    DATA lv_pdf TYPE xstring.
    DATA lv_hex TYPE string.
    DATA temp2 TYPE xsdboolean.
    DATA temp3 TYPE xsdboolean.
    DATA temp4 TYPE xsdboolean.
    DATA temp5 TYPE xsdboolean.
    DATA lt_line TYPE string_table.
    FIELD-SYMBOLS <temp18> LIKE LINE OF lt_line.
    DATA temp19 LIKE sy-tabix.
    FIELD-SYMBOLS <temp20> LIKE LINE OF lt_line.
    DATA temp21 LIKE sy-tabix.
    FIELD-SYMBOLS <temp22> LIKE LINE OF lt_line.
    DATA temp23 LIKE sy-tabix.
    lv_pdf = document( abap_false ).
    lv_hex = lv_pdf.
    " PDF/A-3b with both fonts embedded, under their names
    temp2 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex(
`<pdfaid:part>3</pdfaid:part><pdfaid:conformance>B</pdfaid:conformance>` ) ).
    cl_abap_unit_assert=>assert_true( temp2 ).
    temp3 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `+DejaVuSans /` ) ).
    cl_abap_unit_assert=>assert_true( temp3 ).
    temp4 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `+DejaVuSans-Bold /` ) ).
    cl_abap_unit_assert=>assert_true( temp4 ).
    temp5 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `/FontFile2 ` ) ).
    cl_abap_unit_assert=>assert_true( temp5 ).
    " the text comes back as it went in
    lt_line = read_back( lv_pdf ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lt_line ) ).
    temp19 = sy-tabix.
    READ TABLE lt_line INDEX 1 ASSIGNING <temp18>.
    sy-tabix = temp19.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Invoice 90004711 - ACME GmbH`
                                        act = <temp18> ).
    temp21 = sy-tabix.
    READ TABLE lt_line INDEX 2 ASSIGNING <temp20>.
    sy-tabix = temp21.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = sample( )
                                        act = <temp20> ).
    temp23 = sy-tabix.
    READ TABLE lt_line INDEX 3 ASSIGNING <temp22>.
    sy-tabix = temp23.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = sample_ext( )
                                        act = <temp22> ).
  ENDMETHOD.

  METHOD pdfa_form.
    " a PDF/A form with the built-in font as its one font
    DATA ls_form TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA temp24 TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_hex TYPE string.
    DATA temp6 TYPE xsdboolean.
    ls_form = zabapdoc_cl_adoc_pdf_form=>new_form( ).
    ls_form-title = `Built-in font`.
    ls_form-pdfa = abap_true.
    ls_form-fallback_font = zabapdoc_cl_adoc_pdf_font_emb=>regular( ).
    CLEAR temp24.
    temp24-type = `TEXT`.
    temp24-text = sample( ).
    INSERT temp24 INTO TABLE ls_form-t_element.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ls_form ).
    lv_hex = lo_pdf->render( ).
    temp6 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `+DejaVuSans /` ) ).
    cl_abap_unit_assert=>assert_true( temp6 ).
    cl_abap_unit_assert=>assert_initial( lo_pdf->missing_chars( ) ).
  ENDMETHOD.

ENDCLASS.
