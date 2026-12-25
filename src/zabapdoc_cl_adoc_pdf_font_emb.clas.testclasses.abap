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
    LOOP AT val INTO DATA(lv_part).
      IF lv_part CO `0123456789`.
        result = result && zabapdoc_cl_adoc_pdf_font_std=>char( CONV i( lv_part ) ).
      ELSE.
        result = result && lv_part.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD sample.
    result = chars( VALUE #( ( `Na` ) ( `239` ) ( `ve, ` ) ( `252` ) ( ` ` ) ( `223` ) ( `, caf` ) ( `233` ) ( `: 1,234.56 ` ) ( `8364` ) ) ).
  ENDMETHOD.

  METHOD sample_ext.
    " Polish, Czech, Hungarian, Romanian, Latvian, Maltese, the quotes and
    " the dash
    result = chars( VALUE #( ( `Za` ) ( `380` ) ( `243` ) ( `322` ) ( `263` ) ( ` ` ) ( `268` ) ( `345` ) ( ` ` )
                             ( `336` ) ( `337` ) ( ` ` ) ( `537` ) ( `539` ) ( ` ` ) ( `275` ) ( `311` ) ( ` ` )
                             ( `289` ) ( `295` ) ( ` ` ) ( `8222` ) ( `x` ) ( `8220` ) ( ` ` ) ( `8211` ) ( ` ` )
                             ( `8226` ) ( ` ` ) ( `8230` ) ) ).
  ENDMETHOD.

  METHOD document.
    DATA(lo_pdf) = zabapdoc_cl_adoc_pdf=>create( compress = compress ).
    lo_pdf->set_pdfa( )->set_info( title = `Built-in font` ).
    DATA(lo_regular) = lo_pdf->font_ttf( zabapdoc_cl_adoc_pdf_font_emb=>regular( ) ).
    DATA(lo_bold) = lo_pdf->font_ttf( zabapdoc_cl_adoc_pdf_font_emb=>bold( ) ).
    DATA(lo_page) = lo_pdf->add_page( ).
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
    DATA(lo_font) = NEW zabapdoc_cl_adoc_pdf_font_ttf( content  = zabapdoc_cl_adoc_pdf_font_emb=>regular( )
                                                        resource = `F1` ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_font_emb=>c_regular
                                        act = lo_font->name( ) ).
    " a TrueType file, the same bytes on every call
    DATA lv_head TYPE x LENGTH 4.
    DATA(lv_file) = zabapdoc_cl_adoc_pdf_font_emb=>regular( ).
    lv_head = lv_file(4).
    cl_abap_unit_assert=>assert_equals( exp = `00010000`
                                        act = CONV string( lv_head ) ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_font_emb=>regular( )
                                        act = zabapdoc_cl_adoc_pdf_font_emb=>regular( ) ).
    " the widths of DejaVu Sans: A 684, i 278, the euro 636 thousandths
    cl_abap_unit_assert=>assert_equals( exp = 684
                                        act = CONV i( lo_font->zabapdoc_if_adoc_pdf_font~width( val = `A` size = 1000 ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 278
                                        act = CONV i( lo_font->zabapdoc_if_adoc_pdf_font~width( val = `i` size = 1000 ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 636
                                        act = CONV i( lo_font->zabapdoc_if_adoc_pdf_font~width( val = zabapdoc_cl_adoc_pdf_font_std=>char( 8364 ) size = 1000 ) ) ).
  ENDMETHOD.

  METHOD bold_font.
    DATA(lo_font) = NEW zabapdoc_cl_adoc_pdf_font_ttf( content  = zabapdoc_cl_adoc_pdf_font_emb=>bold( )
                                                        resource = `F1` ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_font_emb=>c_bold
                                        act = lo_font->name( ) ).
    " bold is wider: A 774
    cl_abap_unit_assert=>assert_equals( exp = 774
                                        act = CONV i( lo_font->zabapdoc_if_adoc_pdf_font~width( val = `A` size = 1000 ) ) ).
  ENDMETHOD.

  METHOD every_character.
    " every character the script keeps has a glyph, in both fonts
    TYPES: BEGIN OF ty_s_range,
             low  TYPE i,
             high TYPE i,
           END OF ty_s_range.
    DATA lt_range TYPE STANDARD TABLE OF ty_s_range WITH EMPTY KEY.
    lt_range = VALUE #( ( low = 32 high = 126 ) ( low = 160 high = 383 ) ( low = 402 high = 402 )
                        ( low = 536 high = 539 ) ( low = 710 high = 711 ) ( low = 728 high = 733 )
                        ( low = 8201 high = 8201 ) ( low = 8209 high = 8209 ) ( low = 8211 high = 8212 )
                        ( low = 8216 high = 8218 ) ( low = 8220 high = 8222 ) ( low = 8224 high = 8226 )
                        ( low = 8230 high = 8230 ) ( low = 8239 high = 8240 ) ( low = 8249 high = 8250 )
                        ( low = 8364 high = 8364 ) ( low = 8482 high = 8482 ) ( low = 8722 high = 8722 ) ).
    DATA(lo_regular) = NEW zabapdoc_cl_adoc_pdf_font_ttf( content  = zabapdoc_cl_adoc_pdf_font_emb=>regular( )
                                                           resource = `F1` ).
    DATA(lo_bold) = NEW zabapdoc_cl_adoc_pdf_font_ttf( content  = zabapdoc_cl_adoc_pdf_font_emb=>bold( )
                                                        resource = `F2` ).
    DATA(lv_count) = 0.
    LOOP AT lt_range INTO DATA(ls_range).
      DATA(lv_cp) = ls_range-low.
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
    DATA(lo_pdf) = zabapdoc_cl_adoc_pdf=>create( ).
    lo_pdf->set_pdfa( ).
    DATA(lo_page) = lo_pdf->add_page( ).
    lo_page->set_font( lo_pdf->font_ttf( zabapdoc_cl_adoc_pdf_font_emb=>regular( ) ) ).
    lo_page->text( x   = 10
                   y   = 10
                   val = zabapdoc_cl_adoc_pdf_font_std=>char( 937 ) ).
    TRY.
        lo_pdf->render( ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_pdf_error INTO DATA(lx).
        cl_abap_unit_assert=>assert_true( xsdbool( lx->get_text( ) CS `no glyph` ) ).
    ENDTRY.
  ENDMETHOD.

  METHOD read_back.
    TYPES: BEGIN OF ty_s_map,
             glyph TYPE string,
             text  TYPE string,
           END OF ty_s_map.
    DATA lt_map TYPE HASHED TABLE OF ty_s_map WITH UNIQUE KEY glyph.
    DATA lv_line TYPE string.

    DATA(lv_text) = zabapdoc_cl_adoc_pdf_reader=>text_of( data = content
                                                           off  = 0
                                                           len  = xstrlen( content ) ).
    " the maps: <glyph> <UTF-16> per line between beginbfchar and endbfchar
    DATA(lt_token) = zabapdoc_cl_adoc_pdf_reader=>tokens( lv_text ).
    DATA(lv_in) = abap_false.
    DATA(lv_index) = 1.
    WHILE lv_index <= lines( lt_token ).
      DATA(ls_token) = lt_token[ lv_index ].
      IF ls_token-text = `beginbfchar`.
        lv_in = abap_true.
      ELSEIF ls_token-text = `endbfchar`.
        lv_in = abap_false.
      ELSEIF lv_in = abap_true AND ls_token-kind = `H` AND lv_index < lines( lt_token ).
        INSERT VALUE #( glyph = ls_token-text
                        text  = lt_token[ lv_index + 1 ]-text ) INTO TABLE lt_map.
        lv_index = lv_index + 1.
      ENDIF.
      lv_index = lv_index + 1.
    ENDWHILE.

    " the strings of Tj, glyph by glyph
    LOOP AT lt_token INTO ls_token WHERE kind = `H`.
      lv_index = sy-tabix.
      IF lv_index = lines( lt_token ) OR lt_token[ lv_index + 1 ]-text <> `Tj`.
        CONTINUE.
      ENDIF.
      DATA(lv_hex) = substring( val = ls_token-text
                                off = 1
                                len = strlen( ls_token-text ) - 2 ).
      CLEAR lv_line.
      DATA(lv_off) = 0.
      WHILE lv_off + 4 <= strlen( lv_hex ).
        DATA(lv_glyph) = |<{ substring( val = lv_hex off = lv_off len = 4 ) }>|.
        IF NOT line_exists( lt_map[ glyph = lv_glyph ] ).
          cl_abap_unit_assert=>fail( |the glyph { lv_glyph } is not in a ToUnicode map| ).
        ENDIF.
        DATA(lv_utf16) = lt_map[ glyph = lv_glyph ]-text.
        DATA lv_cp TYPE x LENGTH 2.
        lv_cp = substring( val = lv_utf16
                           off = 1
                           len = 4 ).
        DATA lv_code TYPE i.
        lv_code = lv_cp.
        lv_line = lv_line && zabapdoc_cl_adoc_pdf_font_std=>char( lv_code ).
        lv_off = lv_off + 4.
      ENDWHILE.
      INSERT lv_line INTO TABLE result.
    ENDLOOP.
  ENDMETHOD.

  METHOD pdfa_read_back.
    DATA(lv_pdf) = document( abap_false ).
    DATA lv_hex TYPE string.
    lv_hex = lv_pdf.
    " PDF/A-3b with both fonts embedded, under their names
    cl_abap_unit_assert=>assert_true( xsdbool( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex(
        `<pdfaid:part>3</pdfaid:part><pdfaid:conformance>B</pdfaid:conformance>` ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `+DejaVuSans /` ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `+DejaVuSans-Bold /` ) ) ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `/FontFile2 ` ) ) ).
    " the text comes back as it went in
    DATA(lt_line) = read_back( lv_pdf ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lt_line ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Invoice 90004711 - ACME GmbH`
                                        act = lt_line[ 1 ] ).
    cl_abap_unit_assert=>assert_equals( exp = sample( )
                                        act = lt_line[ 2 ] ).
    cl_abap_unit_assert=>assert_equals( exp = sample_ext( )
                                        act = lt_line[ 3 ] ).
  ENDMETHOD.

  METHOD pdfa_form.
    " a PDF/A form with the built-in font as its one font
    DATA(ls_form) = zabapdoc_cl_adoc_pdf_form=>new_form( ).
    ls_form-title = `Built-in font`.
    ls_form-pdfa = abap_true.
    ls_form-fallback_font = zabapdoc_cl_adoc_pdf_font_emb=>regular( ).
    INSERT VALUE #( type = `TEXT`
                    text = sample( ) ) INTO TABLE ls_form-t_element.
    DATA(lo_pdf) = zabapdoc_cl_adoc_pdf_form=>build( ls_form ).
    DATA lv_hex TYPE string.
    lv_hex = lo_pdf->render( ).
    cl_abap_unit_assert=>assert_true( xsdbool( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `+DejaVuSans /` ) ) ).
    cl_abap_unit_assert=>assert_initial( lo_pdf->missing_chars( ) ).
  ENDMETHOD.

ENDCLASS.
