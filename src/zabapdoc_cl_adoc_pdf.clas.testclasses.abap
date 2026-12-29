"! A signer for the tests: it keeps what it was given, and returns what it was told to
CLASS lcl_signer DEFINITION FINAL.

  PUBLIC SECTION.

    INTERFACES zabapdoc_if_adoc_pdf_signer.

    DATA mv_data      TYPE xstring.
    DATA mv_signature TYPE xstring.

ENDCLASS.

CLASS lcl_signer IMPLEMENTATION.

  METHOD zabapdoc_if_adoc_pdf_signer~sign.
    mv_data = data.
    result = mv_signature.
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_pdf DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS unit_invalid            FOR TESTING.
    METHODS format_invalid          FOR TESTING.
    METHODS scale_of_units          FOR TESTING.
    METHODS page_default            FOR TESTING.
    METHODS page_formats            FOR TESTING.
    METHODS page_turned             FOR TESTING.
    METHODS page_custom_size        FOR TESTING.
    METHODS page_format_in_mm       FOR TESTING.
    METHODS page_by_number          FOR TESTING.
    METHODS font_once_per_name      FOR TESTING.
    METHODS font_unknown            FOR TESTING.
    METHODS resources_numbered      FOR TESTING.
    METHODS render_structure        FOR TESTING.
    METHODS render_content          FOR TESTING.
    METHODS render_info             FOR TESTING.
    METHODS render_without_page     FOR TESTING.
    METHODS render_twice            FOR TESTING.
    METHODS render_link             FOR TESTING.
    METHODS render_all_resources    FOR TESTING.
    METHODS render_deflated         FOR TESTING.
    METHODS bookmarks_outline       FOR TESTING.
    METHODS bookmark_page_missing   FOR TESTING.
    METHODS link_to_page            FOR TESTING.
    METHODS attachments             FOR TESTING.
    METHODS invoice                 FOR TESTING.
    METHODS form_fields             FOR TESTING.
    METHODS signature_in_its_room   FOR TESTING.
    METHODS signature_field         FOR TESTING.
    METHODS signature_refused       FOR TESTING.
    METHODS signature_tagged        FOR TESTING.
    METHODS pdfua_rendered_twice    FOR TESTING.
    METHODS language_in_catalog     FOR TESTING.
    METHODS pdfua_tagged_file       FOR TESTING.
    METHODS pdfua_links             FOR TESTING.
    METHODS pdfua_needs             FOR TESTING.
    METHODS pdfua_with_pdfa         FOR TESTING.
    METHODS pdfa_no_cmyk            FOR TESTING.
    METHODS invoice_once_more       FOR TESTING.
    METHODS link_in_ascii           FOR TESTING.

    " a font and an image made for the tests of their classes
    METHODS font_format_4
      RETURNING
        VALUE(result) TYPE xstring.
    METHODS image_rgb
      RETURNING
        VALUE(result) TYPE xstring.

    "! The file in hex holds this ASCII text
    METHODS has
      IMPORTING
        file          TYPE xstring
        text          TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! Every entry of the cross-reference table points at the object it
    "! numbers, and startxref at the table
    METHODS check_xref
      IMPORTING
        file TYPE xstring.

    METHODS num
      IMPORTING
        val           TYPE f
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.

CLASS ltcl_pdf IMPLEMENTATION.

  METHOD font_format_4.

    DATA lv_hex TYPE string.

    lv_hex = `00010000000A0080000300204F532F32652660B7000000AC00000060636D6170000C00740000010C0000002C676C79660A09` &&
             `0940000001380000004468656164620C43A10000017C00000036686865610610028E000001B400000024686D747807080096` &&
             `000001D80000000C6C6F636100110022000001E4000000086D61787000050005000001EC000000206E616D65062715D20000` &&
             `020C0000006E706F7374FF9F00320000027C0000002000020258019000050000028A02BC0000008C028A02BC000001E00032` &&
             `00FA00000000000000000000000000000001000000000000000000000000544553540040004100420320FF38005A032000C8` &&
             `000000010000000001F402BC00000020000100000001000300010000000C00040020000000040002000000020042FFFF0000` &&
             `0041FFFFFFC0000100000000000100320000022602BC00030000010101010032000001F40000000002BC0000FD4400010032` &&
             `0000028A02BC00030000010101010032000002580000000002BC0000FD440001000000010000DD210C395F0F3CF5000B03E8` &&
             `000000000000000000000000000000000032000002BC02BC000000080002000000000000000100000320FF38000003200032` &&
             `003202BC00010000000000000000000000000000000301F400320258003202BC003200000000001100220001000000030004` &&
             `0001000000000001000000000000000000000000000000000000000400360003000104090001000800000003000104090002` &&
             `000E000800030001040900040012001600030001040900060010002800540065007300740052006500670075006C00610072` &&
             `005400650073007400200046006F006E007400540065007300740046006F006E007400000003000000000000FF9C00320000` &&
             `000000000000000000000000000000000000`.
    result = lv_hex.

  ENDMETHOD.

  METHOD image_rgb.

    DATA lv_hex TYPE string.

    lv_hex = `89504E470D0A1A0A0000000D4948445200000002000000020802000000FDD49A73000000054944415478DA63F8CF51E86AD7` &&
             `0000000D49444154C0C000C20CFF8100001FEE05FB61FE8DCC0000000049454E44AE426082`.
    result = lv_hex.

  ENDMETHOD.

  METHOD has.

    DATA lv_hex TYPE string.
    DATA temp1 TYPE xsdboolean.

    lv_hex = file.
    temp1 = boolc( find( val = lv_hex
sub = zabapdoc_cl_adoc_pdf_writer=>hex( text ) ) >= 0 ).
    result = temp1.

  ENDMETHOD.

  METHOD check_xref.

    DATA lv_hex    TYPE string.
    DATA lv_tail   TYPE string.
    DATA lv_x      TYPE xstring.
    DATA lv_count  TYPE i.
    DATA lv_offset TYPE i.
    DATA lv_id     TYPE i.
    DATA lv_expect TYPE string.
    DATA lv_pos TYPE i.
    DATA temp7 TYPE xsdboolean.
    TYPES temp1 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_line TYPE temp1.
    DATA temp9 TYPE xsdboolean.
    FIELD-SYMBOLS <temp1> LIKE LINE OF lt_line.
    DATA temp2 LIKE sy-tabix.
    DATA lv_range LIKE LINE OF lt_line.
    FIELD-SYMBOLS <temp2> LIKE LINE OF lt_line.
    DATA temp3 LIKE sy-tabix.
    DATA lv_first TYPE string.
    DATA lv_size TYPE string.
    FIELD-SYMBOLS <temp3> LIKE LINE OF lt_line.
    DATA temp4 LIKE sy-tabix.
      DATA lv_entry LIKE LINE OF lt_line.
      FIELD-SYMBOLS <temp4> LIKE LINE OF lt_line.
      DATA temp5 LIKE sy-tabix.
    FIELD-SYMBOLS <temp5> LIKE LINE OF lt_line.
    DATA temp6 LIKE sy-tabix.
    FIELD-SYMBOLS <temp7> LIKE LINE OF lt_line.
    DATA temp8 LIKE sy-tabix.
    FIELD-SYMBOLS <temp9> LIKE LINE OF lt_line.
    DATA temp10 LIKE sy-tabix.
    FIELD-SYMBOLS <temp11> LIKE LINE OF lt_line.
    DATA temp12 LIKE sy-tabix.

    lv_hex = file.
    lv_pos = find( val = lv_hex
                         sub = zabapdoc_cl_adoc_pdf_writer=>hex( |\nxref\n| ) ).
    temp7 = boolc( lv_pos > 0 ).
    cl_abap_unit_assert=>assert_true( temp7 ).

    " from the table to the end the file is ASCII
    lv_x = substring( val = lv_hex
                      off = lv_pos + 2 ).
    lv_tail = zabapdoc_cl_adoc_pdf_context=>conv_get_string_by_xstring( lv_x ).
    SPLIT lv_tail AT |\n| INTO TABLE lt_line.
    temp9 = boolc( lines( lt_line ) >= 2 ).
    cl_abap_unit_assert=>assert_true( temp9 ).

    temp2 = sy-tabix.
    READ TABLE lt_line INDEX 1 ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `xref`
                                        act = <temp1> ).
    temp3 = sy-tabix.
    READ TABLE lt_line INDEX 2 ASSIGNING <temp2>.
    sy-tabix = temp3.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_range = <temp2>.
    SPLIT lv_range AT ` ` INTO lv_first lv_size.
    cl_abap_unit_assert=>assert_equals( exp = `0`
                                        act = lv_first ).
    lv_count = lv_size.
    temp4 = sy-tabix.
    READ TABLE lt_line INDEX 3 ASSIGNING <temp3>.
    sy-tabix = temp4.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `0000000000 65535 f `
                                        act = <temp3> ).

    lv_id = 1.
    WHILE lv_id < lv_count.
      temp5 = sy-tabix.
      READ TABLE lt_line INDEX lv_id + 3 ASSIGNING <temp4>.
      sy-tabix = temp5.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_entry = <temp4>.
      cl_abap_unit_assert=>assert_equals( exp = 19
                                          act = strlen( lv_entry ) ).
      lv_offset = substring( val = lv_entry
                             len = 10 ).
      lv_expect = zabapdoc_cl_adoc_pdf_writer=>hex( |{ lv_id } 0 obj\n| ).
      cl_abap_unit_assert=>assert_equals( exp = lv_expect
                                          act = substring( val = lv_hex
                                                           off = lv_offset * 2
                                                           len = strlen( lv_expect ) ) ).
      lv_id = lv_id + 1.
    ENDWHILE.

    temp6 = sy-tabix.
    READ TABLE lt_line INDEX lv_count + 3 ASSIGNING <temp5>.
    sy-tabix = temp6.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `trailer`
                                        act = <temp5> ).
    temp8 = sy-tabix.
    READ TABLE lt_line INDEX lv_count + 5 ASSIGNING <temp7>.
    sy-tabix = temp8.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `startxref`
                                        act = <temp7> ).
    temp10 = sy-tabix.
    READ TABLE lt_line INDEX lv_count + 6 ASSIGNING <temp9>.
    sy-tabix = temp10.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_offset = <temp9>.
    cl_abap_unit_assert=>assert_equals( exp = lv_pos DIV 2 + 1
                                        act = lv_offset ).
    temp12 = sy-tabix.
    READ TABLE lt_line INDEX lv_count + 7 ASSIGNING <temp11>.
    sy-tabix = temp12.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `%%EOF`
                                        act = <temp11> ).

  ENDMETHOD.

  METHOD num.
    result = zabapdoc_cl_adoc_pdf_writer=>num( val ).
  ENDMETHOD.

  METHOD unit_invalid.
    TRY.
        zabapdoc_cl_adoc_pdf=>create( unit = `px` ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_pdf_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD format_invalid.
    TRY.
        zabapdoc_cl_adoc_pdf=>create( format = `B5` ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_pdf_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        zabapdoc_cl_adoc_pdf=>create( )->add_page( format = `B5` ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_pdf_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD scale_of_units.
    cl_abap_unit_assert=>assert_equals( exp = `1` act = num( zabapdoc_cl_adoc_pdf=>create( )->scale( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `2.835` act = num( zabapdoc_cl_adoc_pdf=>create( unit = `mm` )->scale( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `28.346` act = num( zabapdoc_cl_adoc_pdf=>create( unit = `CM` )->scale( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `72` act = num( zabapdoc_cl_adoc_pdf=>create( unit = `in` )->scale( ) ) ).
  ENDMETHOD.

  METHOD page_default.
    DATA lo_page TYPE REF TO zabapdoc_cl_adoc_pdf_page.
    lo_page = zabapdoc_cl_adoc_pdf=>create( )->add_page( ).
    cl_abap_unit_assert=>assert_equals( exp = `595.28` act = num( lo_page->width_pt( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `841.89` act = num( lo_page->height_pt( ) ) ).

    lo_page = zabapdoc_cl_adoc_pdf=>create( format      = `letter`
                                            orientation = `l` )->add_page( ).
    cl_abap_unit_assert=>assert_equals( exp = `792` act = num( lo_page->width_pt( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `612` act = num( lo_page->height_pt( ) ) ).
  ENDMETHOD.

  METHOD page_formats.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_page TYPE REF TO zabapdoc_cl_adoc_pdf_page.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( ).
    lo_page = lo_pdf->add_page( format = `A5` ).
    cl_abap_unit_assert=>assert_equals( exp = `419.53` act = num( lo_page->width_pt( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `595.28` act = num( lo_page->height_pt( ) ) ).
    lo_page = lo_pdf->add_page( format      = `A3`
                                orientation = `L` ).
    cl_abap_unit_assert=>assert_equals( exp = `1190.55` act = num( lo_page->width_pt( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `841.89` act = num( lo_page->height_pt( ) ) ).
    lo_page = lo_pdf->add_page( format = `Legal` ).
    cl_abap_unit_assert=>assert_equals( exp = `1008` act = num( lo_page->height_pt( ) ) ).
  ENDMETHOD.

  METHOD page_turned.
    " the orientation alone turns the format of the document
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_page TYPE REF TO zabapdoc_cl_adoc_pdf_page.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( ).
    lo_page = lo_pdf->add_page( orientation = `L` ).
    cl_abap_unit_assert=>assert_equals( exp = `841.89` act = num( lo_page->width_pt( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `595.28` act = num( lo_page->height_pt( ) ) ).
    lo_page = lo_pdf->add_page( orientation = `P` ).
    cl_abap_unit_assert=>assert_equals( exp = `595.28` act = num( lo_page->width_pt( ) ) ).

    lo_pdf = zabapdoc_cl_adoc_pdf=>create( orientation = `L` ).
    lo_page = lo_pdf->add_page( orientation = `P` ).
    cl_abap_unit_assert=>assert_equals( exp = `595.28` act = num( lo_page->width_pt( ) ) ).
    lo_page = lo_pdf->add_page( orientation = `L` ).
    cl_abap_unit_assert=>assert_equals( exp = `841.89` act = num( lo_page->width_pt( ) ) ).
  ENDMETHOD.

  METHOD page_custom_size.
    " 100 mm x 50 mm in points
    DATA lo_page TYPE REF TO zabapdoc_cl_adoc_pdf_page.
    lo_page = zabapdoc_cl_adoc_pdf=>create( unit = `mm` )->add_page( width  = 100
                                                                           height = 50 ).
    cl_abap_unit_assert=>assert_equals( exp = `283.465` act = num( lo_page->width_pt( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `141.732` act = num( lo_page->height_pt( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `100` act = num( lo_page->width( ) ) ).
  ENDMETHOD.

  METHOD page_format_in_mm.
    " a format that has no name: width x height in mm, whatever the unit
    " of the document - a label of 80 x 62 mm
    DATA lo_page TYPE REF TO zabapdoc_cl_adoc_pdf_page.
    DATA temp13 TYPE string_table.
    DATA lt_wrong LIKE temp13.
    DATA lv_wrong LIKE LINE OF lt_wrong.
    lo_page = zabapdoc_cl_adoc_pdf=>create( format = `80x62` )->add_page( ).
    cl_abap_unit_assert=>assert_equals( exp = `226.772` act = num( lo_page->width_pt( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `175.748` act = num( lo_page->height_pt( ) ) ).
    lo_page = zabapdoc_cl_adoc_pdf=>create( unit = `mm` )->add_page( format = `105.5X148` ).
    cl_abap_unit_assert=>assert_equals( exp = `105.5` act = num( lo_page->width( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `148` act = num( lo_page->height( ) ) ).
    " turned as any other format
    lo_page = zabapdoc_cl_adoc_pdf=>create( unit        = `mm`
                                            format      = `80x62`
                                            orientation = `L` )->add_page( ).
    cl_abap_unit_assert=>assert_equals( exp = `62` act = num( lo_page->width( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `80` act = num( lo_page->height( ) ) ).
    " and what is no size is no format
    CLEAR temp13.
    INSERT `80x` INTO TABLE temp13.
    INSERT `x62` INTO TABLE temp13.
    INSERT `0x62` INTO TABLE temp13.
    INSERT `80x62x10` INTO TABLE temp13.
    INSERT `8.0.1x62` INTO TABLE temp13.
    INSERT `.x.` INTO TABLE temp13.
    INSERT `80 x 62` INTO TABLE temp13.
    INSERT `-80x62` INTO TABLE temp13.
    lt_wrong = temp13.
    LOOP AT lt_wrong INTO lv_wrong.
      TRY.
          zabapdoc_cl_adoc_pdf=>create( format = lv_wrong ).
          cl_abap_unit_assert=>fail( |{ lv_wrong } is taken as a format| ).
        CATCH zabapdoc_cx_adoc_pdf_error ##NO_HANDLER.
      ENDTRY.
    ENDLOOP.
  ENDMETHOD.

  METHOD page_by_number.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_first TYPE REF TO zabapdoc_cl_adoc_pdf_page.
    DATA lo_second TYPE REF TO zabapdoc_cl_adoc_pdf_page.
    DATA temp10 TYPE xsdboolean.
    DATA temp11 TYPE xsdboolean.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( ).
    cl_abap_unit_assert=>assert_equals( exp = 0 act = lo_pdf->page_count( ) ).
    lo_first = lo_pdf->add_page( ).
    lo_second = lo_pdf->add_page( ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lo_pdf->page_count( ) ).
    temp10 = boolc( lo_pdf->page( 1 ) = lo_first ).
    cl_abap_unit_assert=>assert_true( temp10 ).
    temp11 = boolc( lo_pdf->page( 2 ) = lo_second ).
    cl_abap_unit_assert=>assert_true( temp11 ).
    TRY.
        lo_pdf->page( 0 ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_pdf_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        lo_pdf->page( 3 ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_pdf_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD font_once_per_name.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_font TYPE REF TO zabapdoc_if_adoc_pdf_font.
    DATA temp12 TYPE xsdboolean.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( ).
    lo_font = lo_pdf->font( ).
    cl_abap_unit_assert=>assert_equals( exp = `F1` act = lo_font->resource( ) ).
    temp12 = boolc( lo_pdf->font( `Helvetica` ) = lo_font ).
    cl_abap_unit_assert=>assert_true( temp12 ).
    cl_abap_unit_assert=>assert_equals( exp = `F2` act = lo_pdf->font( `Courier` )->resource( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `F1` act = lo_pdf->font( `Helvetica` )->resource( ) ).
  ENDMETHOD.

  METHOD font_unknown.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( ).
    TRY.
        lo_pdf->font( `Arial` ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_pdf_error ##NO_HANDLER.
    ENDTRY.
    " a font that could not be created takes no number
    cl_abap_unit_assert=>assert_equals( exp = `F1` act = lo_pdf->font( `Courier` )->resource( ) ).
  ENDMETHOD.

  METHOD resources_numbered.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( ).
    lo_pdf->font( ).
    cl_abap_unit_assert=>assert_equals( exp = `F2` act = lo_pdf->font_ttf( font_format_4( ) )->resource( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `F3` act = lo_pdf->font_ttf( font_format_4( ) )->resource( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `I1` act = lo_pdf->image( image_rgb( ) )->resource( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `I2` act = lo_pdf->image( image_rgb( ) )->resource( ) ).
  ENDMETHOD.

  METHOD render_structure.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_file TYPE xstring.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = abap_false ).
    lo_pdf->add_page( ).
    lo_pdf->add_page( orientation = `L` ).
    lv_file = lo_pdf->render( ).
    check_xref( lv_file ).

    " resources 1, page tree 2, a content stream and a page per page,
    " catalog 7, information 8
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `/Font << >> /XObject << >> >>` ) ).
    cl_abap_unit_assert=>assert_true(
        has( file = lv_file
             text = `<< /Type /Page /Parent 2 0 R /MediaBox [0 0 595.28 841.89] /Resources 1 0 R /Contents 3 0 R >>` ) ).
    cl_abap_unit_assert=>assert_true(
        has( file = lv_file
             text = `<< /Type /Page /Parent 2 0 R /MediaBox [0 0 841.89 595.28] /Resources 1 0 R /Contents 5 0 R >>` ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `<< /Type /Pages /Kids [ 4 0 R 6 0 R ] /Count 2 >>` ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `<< /Type /Catalog /Pages 2 0 R >>` ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `/Size 9 /Root 7 0 R /Info 8 0 R >>` ) ).
  ENDMETHOD.

  METHOD render_content.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_page TYPE REF TO zabapdoc_cl_adoc_pdf_page.
    DATA lv_file TYPE xstring.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = abap_false ).
    lo_page = lo_pdf->add_page( ).
    lo_page->set_font( lo_pdf->font( `Courier` ) ).
    lo_page->text( x   = 10
                   y   = 41
                   val = `Hi` ).
    lv_file = lo_pdf->render( ).
    check_xref( lv_file ).
    cl_abap_unit_assert=>assert_true(
        has( file = lv_file
             text = `<< /Type /Font /Subtype /Type1 /BaseFont /Courier /Encoding /WinAnsiEncoding >>` ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `/Font << /F1 1 0 R >>` ) ).
    cl_abap_unit_assert=>assert_true(
        has( file = lv_file
             text = |<< /Length 38 >>\nstream\nBT /F1 12 Tf 10 800.89 Td <4869> Tj ET\nendstream| ) ).
  ENDMETHOD.

  METHOD render_info.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_file TYPE xstring.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = abap_false ).
    lo_pdf->set_info( title  = `Ti`
                      author = `A` ).
    " set again: the later value counts, an empty one changes nothing
    lo_pdf->set_info( author = `B` ).
    lv_file = lo_pdf->render( ).
    cl_abap_unit_assert=>assert_true(
        has( file = lv_file
             text = `<< /Title <FEFF00540069> /Author <FEFF0042> /Producer (abap-pdf) >>` ) ).

    lv_file = zabapdoc_cl_adoc_pdf=>create( compress = abap_false )->render( ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `<< /Producer (abap-pdf) >>` ) ).
  ENDMETHOD.

  METHOD render_without_page.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_file TYPE xstring.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = abap_false ).
    lv_file = lo_pdf->render( ).
    check_xref( lv_file ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lo_pdf->page_count( ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `/Count 1 >>` ) ).
  ENDMETHOD.

  METHOD render_twice.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_page TYPE REF TO zabapdoc_cl_adoc_pdf_page.
    DATA lv_first TYPE xstring.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( ).
    lo_page = lo_pdf->add_page( ).
    lo_page->set_font( lo_pdf->font_ttf( font_format_4( ) ) ).
    lo_page->text( x   = 10
                   y   = 20
                   val = `AB` ).
    lv_first = lo_pdf->render( ).
    cl_abap_unit_assert=>assert_equals( exp = lv_first
                                        act = lo_pdf->render( ) ).
  ENDMETHOD.

  METHOD render_link.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_page TYPE REF TO zabapdoc_cl_adoc_pdf_page.
    DATA lv_file TYPE xstring.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = abap_false ).
    lo_page = lo_pdf->add_page( ).
    lo_page->link( x   = 0
                   y   = 0
                   w   = 10
                   h   = 10
                   url = `https://a.b` ).
    lo_page->link( x   = 0
                   y   = 20
                   w   = 10
                   h   = 10
                   url = `https://c.d` ).
    lv_file = lo_pdf->render( ).
    check_xref( lv_file ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `/Contents 3 0 R /Annots [ 4 0 R 5 0 R ] >>` ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = |4 0 obj\n<< /Type /Annot /Subtype /Link | ) ).
  ENDMETHOD.

  METHOD render_all_resources.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_page TYPE REF TO zabapdoc_cl_adoc_pdf_page.
    DATA lv_file TYPE xstring.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = abap_false ).
    lo_page = lo_pdf->add_page( ).
    lo_page->set_font( lo_pdf->font( ) )->text( x   = 10
                                                y   = 20
                                                val = `a` ).
    lo_page->set_font( lo_pdf->font_ttf( font_format_4( ) ) )->text( x   = 10
                                                                     y   = 40
                                                                     val = `AB` ).
    lo_page->image( image = lo_pdf->image( image_rgb( ) )
                    x     = 10
                    y     = 60 ).
    lv_file = lo_pdf->render( ).
    check_xref( lv_file ).
    " Helvetica is object 1, the embedded font ends with object 6, the image is 7
    cl_abap_unit_assert=>assert_true(
        has( file = lv_file
             text = `/Font << /F1 1 0 R /F2 6 0 R >> /XObject << /I1 7 0 R >> >>` ) ).
  ENDMETHOD.

  METHOD render_deflated.
    " the default: streams are deflated where CL_ABAP_GZIP is there
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_page TYPE REF TO zabapdoc_cl_adoc_pdf_page.
    DATA lv_file TYPE xstring.
        DATA temp15 TYPE xstring.
    DATA temp13 TYPE xsdboolean.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( ).
    lo_page = lo_pdf->add_page( ).
    lo_page->set_font( lo_pdf->font( ) ).
    DO 50 TIMES.
      lo_page->text( x   = 10
                     y   = sy-index * 12
                     val = `The same line again and again` ).
    ENDDO.
    lv_file = lo_pdf->render( ).
    check_xref( lv_file ).
    TRY.
        temp15 = `00`.
        zabapdoc_cl_adoc_pdf_context=>gzip_compress( temp15 ).
      CATCH cx_root.
        RETURN.
    ENDTRY.
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `/Filter /FlateDecode` ) ).
    temp13 = boolc( xstrlen( lv_file ) < xstrlen(
zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string( lo_page->content( ) ) ) ).
    cl_abap_unit_assert=>assert_true( temp13 ).
  ENDMETHOD.

  METHOD bookmarks_outline.
    " in hex: the file starts with bytes that are no UTF-8
    DATA lv_hex TYPE string.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA temp14 TYPE xsdboolean.
    DATA temp15 TYPE xsdboolean.
    DATA temp16 TYPE xsdboolean.
    DATA temp17 TYPE xsdboolean.
    DATA temp18 TYPE xsdboolean.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = abap_false ).
    lo_pdf->add_page( ).
    lo_pdf->add_page( ).
    lo_pdf->add_bookmark( `One` ).
    lo_pdf->add_bookmark( title = `Deeper`
                          level = 3
                          y     = 100 ).
    lo_pdf->add_bookmark( title = `Two`
                          page  = 1 ).
    lv_hex = lo_pdf->render( ).
    " 1 the resources, 2 the page tree, 3 and 4 the pages reserved before
    " their contents 5 and 6; then the outline 7 and its entries 8 to 10
    temp14 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex(
`<< /Type /Outlines /First 8 0 R /Last 10 0 R /Count 3 >>` ) ).
    cl_abap_unit_assert=>assert_true( temp14 ).
    " One: the last page so far, Deeper one level below (not two), Two after it
    temp15 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex(
|/Parent 7 0 R /Next 10 0 R /First 9 0 R /Last 9 0 R /Count 1 /Dest [4 0 R /XYZ 0 841.89 null]| ) ).
    cl_abap_unit_assert=>assert_true( temp15 ).
    temp16 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex(
|/Parent 8 0 R /Dest [4 0 R /XYZ 0 741.89 null]| ) ).
    cl_abap_unit_assert=>assert_true( temp16 ).
    temp17 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex(
|/Parent 7 0 R /Prev 8 0 R /Dest [3 0 R /XYZ 0 841.89 null]| ) ).
    cl_abap_unit_assert=>assert_true( temp17 ).
    temp18 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex(
`/Outlines 7 0 R /PageMode /UseOutlines >>` ) ).
    cl_abap_unit_assert=>assert_true( temp18 ).
  ENDMETHOD.

  METHOD bookmark_page_missing.
    " a page the document does not have: the entry stays in the outline
    " and leads nowhere, as a link to such a page is no link
    DATA lv_hex TYPE string.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA temp19 TYPE xsdboolean.
    DATA temp20 TYPE xsdboolean.
    DATA temp21 TYPE xsdboolean.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = abap_false ).
    lo_pdf->add_page( ).
    lo_pdf->add_bookmark( title = `Gone`
                          page  = 5 ).
    lo_pdf->add_bookmark( title = `Here`
                          page  = 1 ).
    lv_hex = lo_pdf->render( ).
    " 3 the page, 4 its content, 5 the outline, 6 and 7 its entries
    temp19 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex(
`<< /Type /Outlines /First 6 0 R /Last 7 0 R /Count 2 >>` ) ).
    cl_abap_unit_assert=>assert_true( temp19 ).
    temp20 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex(
`/Parent 5 0 R /Next 7 0 R >>` ) ).
    cl_abap_unit_assert=>assert_true( temp20 ).
    temp21 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex(
`/Parent 5 0 R /Prev 6 0 R /Dest [3 0 R /XYZ 0 841.89 null] >>` ) ).
    cl_abap_unit_assert=>assert_true( temp21 ).
  ENDMETHOD.

  METHOD link_to_page.
    DATA lv_hex TYPE string.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA temp22 TYPE xsdboolean.
    DATA temp23 TYPE xsdboolean.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = abap_false ).
    lo_pdf->add_page( )->link_page( x        = 10
                                    y        = 10
                                    w        = 100
                                    h        = 20
                                    page     = 2
                                    target_y = 41 ).
    lo_pdf->add_page( ).
    lv_hex = lo_pdf->render( ).
    temp22 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex(
`<< /Type /Annot /Subtype /Link /Rect [10 811.89 110 831.89] /Border [0 0 0] /Dest [4 0 R /XYZ 0 800.89 null] >>` ) ).
    cl_abap_unit_assert=>assert_true( temp22 ).
    " a page the document does not have: no link
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = abap_false ).
    lo_pdf->add_page( )->link_page( x    = 10
                                    y    = 10
                                    w    = 100
                                    h    = 20
                                    page = 5 ).
    lv_hex = lo_pdf->render( ).
    temp23 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `/Dest` ) ).
    cl_abap_unit_assert=>assert_false( temp23 ).
  ENDMETHOD.

  METHOD attachments.
    DATA lv_hex TYPE string.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA temp24 TYPE xsdboolean.
    DATA temp25 TYPE xsdboolean.
    DATA temp26 TYPE xsdboolean.
    DATA lv_a TYPE string.
    DATA lv_b TYPE string.
    DATA lv_names TYPE string.
    DATA temp27 TYPE xsdboolean.
    DATA temp28 TYPE xsdboolean.
    DATA temp16 TYPE xstring.
    DATA lv_umlaut TYPE string.
    DATA temp29 TYPE xsdboolean.
    DATA lv_octets TYPE string.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = abap_false ).
    lo_pdf->add_page( ).
    lo_pdf->attach( name         = `b.xml`
                    content      = zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string( `<x/>` )
                    mime         = `text/xml`
                    relationship = `Alternative` ).
    lo_pdf->attach( name    = `a.txt`
                    content = zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string( `hello` ) ).
    lv_hex = lo_pdf->render( ).
    " the file as it is, its media type a PDF name
    temp24 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex(
|<< /Type /EmbeddedFile /Subtype /text#2Fxml /Params << /Size 4 /ModDate (D:| ) ).
    cl_abap_unit_assert=>assert_true( temp24 ).
    temp25 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( |stream\n<x/>\nendstream| ) ).
    cl_abap_unit_assert=>assert_true( temp25 ).
    temp26 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex(
|/UF <{ zabapdoc_cl_adoc_pdf_writer=>hex_utf16( `b.xml` ) }> /AFRelationship /Alternative /EF << /F | ) ).
    cl_abap_unit_assert=>assert_true( temp26 ).
    " in the catalog: the names in their order, a.txt first
    lv_a = zabapdoc_cl_adoc_pdf_writer=>hex_utf16( `a.txt` ).
    lv_b = zabapdoc_cl_adoc_pdf_writer=>hex_utf16( `b.xml` ).
    lv_names = zabapdoc_cl_adoc_pdf_writer=>hex(
        |/Names << /EmbeddedFiles << /Names [ <{ lv_a }> 6 0 R <{ lv_b }> 8 0 R ] >> >> /AF [ 6 0 R 8 0 R ] >>| ).
    temp27 = boolc( lv_hex CS lv_names ).
    cl_abap_unit_assert=>assert_true( temp27 ).
    " a name in ASCII is written as it is, any other one in UTF-16
    temp28 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex(
|/F <{ zabapdoc_cl_adoc_pdf_writer=>hex( `b.xml` ) }> /UF <{ lv_b }>| ) ).
    cl_abap_unit_assert=>assert_true( temp28 ).
    temp16 = `C3BC`.
    lv_umlaut = zabapdoc_cl_adoc_pdf_context=>conv_get_string_by_xstring( temp16 ).
    lo_pdf->attach( name    = |M{ lv_umlaut }ller.txt|
                    content = zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string( `x` )
                    mime    = `text/plain` ).
    lv_hex = lo_pdf->render( ).
    temp29 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex(
`/F <FEFF004D00FC006C006C00650072002E007400780074> /UF <FEFF004D00FC006C006C00650072002E007400780074>` ) ).
    cl_abap_unit_assert=>assert_true( temp29 ).
    " one name once: attached again, it is replaced
    lo_pdf->attach( name    = `a.txt`
                    content = zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string( `again` ) ).
    lv_hex = lo_pdf->render( ).
    lv_octets = zabapdoc_cl_adoc_pdf_writer=>hex( `/Type /EmbeddedFile /Subtype /application#2Foctet-stream` ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = lv_hex
                                                     sub = lv_octets ) ).
  ENDMETHOD.

  METHOD invoice.
    " PDF/A-3 with the XML and the metadata of Factur-X; a page without
    " text needs no font
    DATA lv_hex TYPE string.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA temp30 TYPE xsdboolean.
    DATA temp31 TYPE xsdboolean.
    DATA temp32 TYPE xsdboolean.
    DATA temp33 TYPE xsdboolean.
    DATA temp34 TYPE xsdboolean.
    DATA temp35 TYPE xsdboolean.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = abap_false ).
    lo_pdf->add_page( ).
    lo_pdf->attach_invoice( zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string( `<rsm:CrossIndustryInvoice/>` ) ).
    lv_hex = lo_pdf->render( ).
    temp30 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `<pdfaid:part>3</pdfaid:part>` ) ).
    cl_abap_unit_assert=>assert_true( temp30 ).
    temp31 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex(
`<fx:DocumentFileName>factur-x.xml</fx:DocumentFileName><fx:Version>1.0</fx:Version>` &&
`<fx:ConformanceLevel>EN 16931</fx:ConformanceLevel>` ) ).
    cl_abap_unit_assert=>assert_true( temp31 ).
    temp32 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex(
`<pdfaSchema:prefix>fx</pdfaSchema:prefix>` ) ).
    cl_abap_unit_assert=>assert_true( temp32 ).
    temp33 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `/AFRelationship /Alternative` ) ).
    cl_abap_unit_assert=>assert_true( temp33 ).

    " XRechnung: its own file name; MINIMUM: data beside the document
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = abap_false ).
    lo_pdf->add_page( ).
    lo_pdf->attach_invoice( xml   = zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string( `<x/>` )
                            level = `xrechnung` ).
    lv_hex = lo_pdf->render( ).
    temp34 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex(
`<fx:DocumentFileName>xrechnung.xml</fx:DocumentFileName>` ) ).
    cl_abap_unit_assert=>assert_true( temp34 ).
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = abap_false ).
    lo_pdf->add_page( ).
    lo_pdf->attach_invoice( xml   = zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string( `<x/>` )
                            level = `MINIMUM` ).
    lv_hex = lo_pdf->render( ).
    temp35 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `/AFRelationship /Data` ) ).
    cl_abap_unit_assert=>assert_true( temp35 ).

    TRY.
        lo_pdf->attach_invoice( xml   = zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string( `<x/>` )
                                level = `COMFORT` ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_pdf_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD form_fields.
    DATA lv_hex TYPE string.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_form TYPE string.
    DATA temp36 TYPE xsdboolean.
    DATA lv_name TYPE string.
    DATA lv_value TYPE string.
    DATA lv_widget TYPE string.
    DATA temp37 TYPE xsdboolean.
    DATA temp38 TYPE xsdboolean.
    DATA lv_box TYPE string.
    DATA temp39 TYPE xsdboolean.
    DATA temp40 TYPE xsdboolean.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = abap_false ).
    lo_pdf->add_page( )->field_text( name  = `name`
                                     x     = 100
                                     y     = 100
                                     w     = 200
                                     h     = 20
                                     value = `Ada` )->field_checkbox( name    = `ok`
                                                                      x       = 100
                                                                      y       = 130
                                                                      w       = 10
                                                                      checked = abap_true ).
    lv_hex = lo_pdf->render( ).
    " the form in the catalog, with its fonts
    lv_form = zabapdoc_cl_adoc_pdf_writer=>hex( `/AcroForm << /Fields [ 7 0 R 10 0 R ] /DA (/Helv 0 Tf 0 g) ` &&
                                                  `/DR << /Font << /Helv 4 0 R /ZaDb 5 0 R >> >> >>` ).
    temp36 = boolc( lv_hex CS lv_form ).
    cl_abap_unit_assert=>assert_true( temp36 ).
    " a text field: its name and value in UTF-16, its appearance with the value
    lv_name = zabapdoc_cl_adoc_pdf_writer=>hex_utf16( `name` ).
    lv_value = zabapdoc_cl_adoc_pdf_writer=>hex_utf16( `Ada` ).
    lv_widget = zabapdoc_cl_adoc_pdf_writer=>hex(
        |<< /Type /Annot /Subtype /Widget /F 4 /Rect [100 721.89 300 741.89] /T <{ lv_name }> | &&
        |/FT /Tx /V <{ lv_value }> /DA (/Helv 10 Tf 0 g)| ).
    temp37 = boolc( lv_hex CS lv_widget ).
    cl_abap_unit_assert=>assert_true( temp37 ).
    temp38 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `Tf 0 g 2 7 Td <416461> Tj ET Q EMC` ) ).
    cl_abap_unit_assert=>assert_true( temp38 ).
    " a check box: on, two appearances
    lv_box = zabapdoc_cl_adoc_pdf_writer=>hex( `/FT /Btn /V /Yes /AS /Yes /DA (/ZaDb 0 Tf 0 g) /MK << /CA (4) /BC [0.5] >> ` &&
                                                 `/AP << /N << /Yes 8 0 R /Off 9 0 R >> >> >>` ).
    temp39 = boolc( lv_hex CS lv_box ).
    cl_abap_unit_assert=>assert_true( temp39 ).
    " the widgets are the annotations of the page
    temp40 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `/Annots [ 7 0 R 10 0 R ]` ) ).
    cl_abap_unit_assert=>assert_true( temp40 ).
  ENDMETHOD.

  METHOD language_in_catalog.
    " a language alone tags nothing
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_file TYPE xstring.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = abap_false ).
    lo_pdf->set_language( ` it-IT ` ).
    lv_file = lo_pdf->render( ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = |/Lang <{ zabapdoc_cl_adoc_pdf_writer=>hex( `it-IT` ) }> >>| ) ).
    cl_abap_unit_assert=>assert_false( has( file = lv_file
                                            text = `/StructTreeRoot` ) ).
    cl_abap_unit_assert=>assert_false( lo_pdf->structure( )->is_active( ) ).
  ENDMETHOD.

  METHOD pdfua_tagged_file.
    " a heading, a frame nobody reads, a paragraph on the second page
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_font TYPE REF TO zabapdoc_if_adoc_pdf_font.
    DATA lo_page TYPE REF TO zabapdoc_cl_adoc_pdf_page.
    DATA lv_file TYPE xstring.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = abap_false ).
    lo_pdf->set_info( title = `AB` )->set_language( `en` )->set_pdfua( ).
    lo_font = lo_pdf->font_ttf( font_format_4( ) ).
    lo_page = lo_pdf->add_page( ).
    lo_page->set_font( lo_font ).
    lo_page->tag_begin( tag = `H1` )->text( x   = 10
                                            y   = 20
                                            val = `A` )->tag_end( ).
    lo_page->rect( x = 5
                   y = 5
                   w = 100
                   h = 30 ).
    lo_page = lo_pdf->add_page( ).
    lo_page->set_font( lo_font ).
    lo_page->tag_begin( tag = `P` )->text( x   = 10
                                           y   = 20
                                           val = `B` )->tag_end( ).
    lv_file = lo_pdf->render( ).
    check_xref( lv_file ).

    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `%PDF-1.7` ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = |/Lang <{ zabapdoc_cl_adoc_pdf_writer=>hex( `en` ) }> /MarkInfo << /Marked true >> /StructTreeRoot | ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `/ViewerPreferences << /DisplayDocTitle true >> /Metadata ` ) ).
    " the pages: their place in the parent tree, their marks
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = ` /StructParents 0 >>` ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = ` /StructParents 1 >>` ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = |/H1 << /MCID 0 >> BDC\nBT | ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = |EMC\n/Artifact BMC\n5 806.89 100 30 re S\nEMC| ) ).
    " the tree: both below the Document
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `/Type /StructElem /S /H1 /P ` ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `/Type /StructElem /S /P /P ` ) ).
    " what it claims to be, and no more: no output intent, no PDF/A
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `<pdfuaid:part>1</pdfuaid:part>` ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `<dc:title><rdf:Alt><rdf:li xml:lang="x-default">AB</rdf:li>` ) ).
    cl_abap_unit_assert=>assert_false( has( file = lv_file
                                            text = `pdfaid` ) ).
    cl_abap_unit_assert=>assert_false( has( file = lv_file
                                            text = `pdfaExtension` ) ).
    cl_abap_unit_assert=>assert_false( has( file = lv_file
                                            text = `/OutputIntents` ) ).
  ENDMETHOD.

  METHOD pdfua_links.
    " a link is in the structure: the annotation names its key, the key
    " leads to the Link, the Link refers to the annotation - and the
    " tabulator follows the structure
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_page TYPE REF TO zabapdoc_cl_adoc_pdf_page.
    DATA lv_file TYPE xstring.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = abap_false ).
    lo_pdf->set_info( title = `AB` )->set_language( `en` )->set_pdfua( ).
    lo_page = lo_pdf->add_page( ).
    lo_page->link( x   = 0
                   y   = 0
                   w   = 10
                   h   = 10
                   url = `https://example.org` ).
    lo_page->link_page( x    = 0
                        y    = 20
                        w    = 10
                        h    = 10
                        page = 2 ).
    lo_pdf->add_page( ).
    lv_file = lo_pdf->render( ).
    check_xref( lv_file ).
    " two pages: the keys of the annotations are 2 and 3
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `/Subtype /Link /StructParent 2 /Rect [` ) ).
    cl_abap_unit_assert=>assert_true( has(
        file = lv_file
        text = |/Border [0 0 0] /StructParent 3 /Contents <{ zabapdoc_cl_adoc_pdf_writer=>hex_utf16( `Page 2` ) }> /Dest| ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = ` ] /Tabs /S /StructParents 0 >>` ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `/S /Link /P ` ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `/K [ << /Type /OBJR /Obj ` ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `/ParentTreeNextKey 4 >>` ) ).
  ENDMETHOD.

  METHOD pdfua_needs.
    " a title, a language, embedded fonts - and to be asked for first
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
        DATA lx_error TYPE REF TO zabapdoc_cx_adoc_pdf_error.
        DATA temp41 TYPE xsdboolean.
        DATA temp42 TYPE xsdboolean.
        DATA temp43 TYPE xsdboolean.
    DATA temp44 TYPE xsdboolean.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( ).
    lo_pdf->set_pdfua( )->set_language( `en` ).
    TRY.
        lo_pdf->render( ).
        cl_abap_unit_assert=>fail( `no title` ).
      CATCH zabapdoc_cx_adoc_pdf_error INTO lx_error.
        temp41 = boolc( lx_error->get_text( ) CS `title` ).
        cl_abap_unit_assert=>assert_true( temp41 ).
    ENDTRY.

    lo_pdf = zabapdoc_cl_adoc_pdf=>create( ).
    lo_pdf->set_pdfua( )->set_info( title = `AB` ).
    TRY.
        lo_pdf->render( ).
        cl_abap_unit_assert=>fail( `no language` ).
      CATCH zabapdoc_cx_adoc_pdf_error INTO lx_error.
        temp42 = boolc( lx_error->get_text( ) CS `language` ).
        cl_abap_unit_assert=>assert_true( temp42 ).
    ENDTRY.

    lo_pdf = zabapdoc_cl_adoc_pdf=>create( ).
    lo_pdf->set_pdfua( )->set_info( title = `AB` )->set_language( `en` ).
    lo_pdf->font( `Helvetica` ).
    TRY.
        lo_pdf->render( ).
        cl_abap_unit_assert=>fail( `a standard font` ).
      CATCH zabapdoc_cx_adoc_pdf_error INTO lx_error.
        temp43 = boolc( lx_error->get_text( ) CS `PDF/UA: the standard font Helvetica` ).
        cl_abap_unit_assert=>assert_true( temp43 ).
    ENDTRY.

    " what is drawn already is neither content nor artifact
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( ).
    lo_pdf->add_page( )->line( x1 = 0
                               y1 = 0
                               x2 = 10
                               y2 = 10 ).
    TRY.
        lo_pdf->set_pdfua( ).
        cl_abap_unit_assert=>fail( `after drawing` ).
      CATCH zabapdoc_cx_adoc_pdf_error ##NO_HANDLER.
    ENDTRY.
    " an empty page is none; asked twice it is the same document
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( ).
    lo_pdf->add_page( ).
    lo_pdf->set_pdfua( )->set_pdfua( ).
    lo_pdf->page( 1 )->line( x1 = 0
                             y1 = 0
                             x2 = 10
                             y2 = 10 ).
    temp44 = boolc( lo_pdf->page( 1 )->content( ) CS `/Artifact BMC` ).
    cl_abap_unit_assert=>assert_true( temp44 ).
  ENDMETHOD.

  METHOD pdfua_with_pdfa.
    " both, and an invoice: PDF/A wants the properties of the other two
    " described - in one description, a schema each
    DATA lv_hex TYPE string.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA temp45 TYPE xsdboolean.
    DATA temp46 TYPE xsdboolean.
    DATA temp47 TYPE xsdboolean.
    DATA temp48 TYPE xsdboolean.
    DATA temp49 TYPE xsdboolean.
    DATA temp50 TYPE xsdboolean.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = abap_false ).
    lo_pdf->set_info( title = `AB` )->set_language( `en` )->set_pdfua( ).
    lo_pdf->add_page( ).
    lo_pdf->attach_invoice( zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string( `<rsm:CrossIndustryInvoice/>` ) ).
    lv_hex = lo_pdf->render( ).
    temp45 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex(
`<pdfaid:part>3</pdfaid:part><pdfaid:conformance>B</pdfaid:conformance></rdf:Description>` ) ).
    cl_abap_unit_assert=>assert_true( temp45 ).
    temp46 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `<pdfuaid:part>1</pdfuaid:part>` ) ).
    cl_abap_unit_assert=>assert_true( temp46 ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = lv_hex
                                                     sub = zabapdoc_cl_adoc_pdf_writer=>hex( `<pdfaExtension:schemas>` ) ) ).
    temp47 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `<pdfaSchema:prefix>fx</pdfaSchema:prefix>` ) ).
    cl_abap_unit_assert=>assert_true( temp47 ).
    temp48 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `<pdfaSchema:prefix>pdfuaid</pdfaSchema:prefix>` ) ).
    cl_abap_unit_assert=>assert_true( temp48 ).
    temp49 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `/OutputIntents [` ) ).
    cl_abap_unit_assert=>assert_true( temp49 ).
    temp50 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `/StructTreeRoot ` ) ).
    cl_abap_unit_assert=>assert_true( temp50 ).
    " rendered again, the schema of PDF/UA is there once
    lv_hex = lo_pdf->render( ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = lv_hex
                                                     sub = zabapdoc_cl_adoc_pdf_writer=>hex( `<pdfaSchema:prefix>pdfuaid</pdfaSchema:prefix>` ) ) ).
  ENDMETHOD.

  METHOD signature_in_its_room.
    " the file has room for the signature; the signer gets every byte
    " around that room, and the byte range says which they are
    DATA lv_hex    TYPE string.
    DATA lv_signed TYPE string.
    DATA lo_signer TYPE REF TO lcl_signer.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_file TYPE xstring.
    DATA lv_contents TYPE string.
    DATA lv_at TYPE i.
    DATA temp51 TYPE xsdboolean.
    DATA lv_open TYPE i.
    DATA lv_close TYPE i.
    DATA lv_total TYPE i.
    DATA lv_range TYPE string.
    DATA temp52 TYPE xsdboolean.
    CREATE OBJECT lo_signer TYPE lcl_signer.
    lo_signer->mv_signature = `3082ABCDEF`.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = abap_false ).
    lo_pdf->add_page( ).
    lo_pdf->set_signature( signer = lo_signer
                           size   = 16 ).
    lv_file = lo_pdf->render( ).
    check_xref( lv_file ).
    lv_hex = lv_file.
    lv_signed = lo_signer->mv_data.

    " the signature in hex digits, zeros up to the 16 bytes
    lv_contents = zabapdoc_cl_adoc_pdf_writer=>hex( `/Contents <3082ABCDEF0000000000000000000000> /M (D:` ).
    lv_at = find( val = lv_hex
                        sub = lv_contents ).
    temp51 = boolc( lv_at > 0 ).
    cl_abap_unit_assert=>assert_true( temp51 ).
    " the bracket that opens the signature and the byte behind the one that closes it
    lv_open = lv_at DIV 2 + 10.
    lv_close = lv_open + 34.
    lv_total = strlen( lv_hex ) DIV 2.
    " the byte range: as wide as its room, blanks behind the numbers
    lv_range = |/ByteRange [0 { lv_open } { lv_close } { lv_total - lv_close }|.
    lv_range = zabapdoc_cl_adoc_pdf_context=>c_pad_right( val = lv_range
                                                          len = 46 ) && `] /Contents `.
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = lv_range && `<` ) ).
    " what was signed: the file without the signature and its brackets
    cl_abap_unit_assert=>assert_equals( exp = lv_total - 34
                                        act = strlen( lv_signed ) DIV 2 ).
    cl_abap_unit_assert=>assert_equals( exp = substring( val = lv_hex
                                                         len = lv_open * 2 ) && substring( val = lv_hex
                                                                                           off = lv_close * 2 )
                                        act = lv_signed ).
    " the bytes that were signed carry their own range
    temp52 = boolc( lv_signed CS zabapdoc_cl_adoc_pdf_writer=>hex( lv_range ) ).
    cl_abap_unit_assert=>assert_true( temp52 ).
  ENDMETHOD.

  METHOD signature_field.
    " an invisible field on the first page, announced in the catalog, in
    " a file of PDF 1.6; what the signature says about itself
    DATA lo_signer TYPE REF TO lcl_signer.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_file TYPE xstring.
    CREATE OBJECT lo_signer TYPE lcl_signer.
    lo_signer->mv_signature = `30`.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = abap_false ).
    lo_pdf->add_page( ).
    lo_pdf->add_page( ).
    lo_pdf->set_signature( signer    = lo_signer
                           name      = `Ada`
                           reason    = `Approved`
                           location  = `Bonn`
                           contact   = `ada@example.org`
                           size      = 4
                           subfilter = `ETSI.CAdES.detached` ).
    lv_file = lo_pdf->render( ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `%PDF-1.6` ) ).
    cl_abap_unit_assert=>assert_true( has(
        file = lv_file
        text = `<< /Type /Annot /Subtype /Widget /FT /Sig /T (Signature1) /TU (Signature) /V 4 0 R /F 132 /Rect [0 0 0 0] >>` ) ).
    " once, on the first page
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `/Annots [ 5 0 R ] >>` ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `/AcroForm << /Fields [ 5 0 R ] /SigFlags 3 >>` ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `<< /Type /Sig /Filter /Adobe.PPKLite /SubFilter /ETSI.CAdES.detached /ByteRange [0 ` ) ).
    cl_abap_unit_assert=>assert_true( has(
        file = lv_file
        text = |/Name <{ zabapdoc_cl_adoc_pdf_writer=>hex_utf16( `Ada` ) }> | &&
               |/Reason <{ zabapdoc_cl_adoc_pdf_writer=>hex_utf16( `Approved` ) }> | &&
               |/Location <{ zabapdoc_cl_adoc_pdf_writer=>hex_utf16( `Bonn` ) }> | &&
               |/ContactInfo <{ zabapdoc_cl_adoc_pdf_writer=>hex_utf16( `ada@example.org` ) }> >>| ) ).
    " next to the fields of a form: one AcroForm for both
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = abap_false ).
    lo_pdf->add_page( )->field_text( name = `a`
                                     x    = 10
                                     y    = 10
                                     w    = 100
                                     h    = 20 ).
    lo_pdf->set_signature( signer = lo_signer
                           size   = 4 ).
    lv_file = lo_pdf->render( ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `>> >> /SigFlags 3 >>` ) ).
    " without a signer, no file changes
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = abap_false ).
    lo_pdf->add_page( ).
    cl_abap_unit_assert=>assert_false( has( file = lo_pdf->render( )
                                            text = `/AcroForm` ) ).
  ENDMETHOD.

  METHOD signature_refused.
    DATA lo_signer TYPE REF TO lcl_signer.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
        DATA lx_error TYPE REF TO zabapdoc_cx_adoc_pdf_error.
        DATA temp53 TYPE xsdboolean.
        DATA temp54 TYPE xsdboolean.
    CREATE OBJECT lo_signer TYPE lcl_signer.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( ).
    lo_pdf->add_page( ).
    " a signer that returns nothing
    lo_pdf->set_signature( signer = lo_signer
                           size   = 4 ).
    TRY.
        lo_pdf->render( ).
        cl_abap_unit_assert=>fail( `no signature` ).
      CATCH zabapdoc_cx_adoc_pdf_error ##NO_HANDLER.
    ENDTRY.
    " more than there is room for
    lo_signer->mv_signature = `3082010203`.
    TRY.
        lo_pdf->render( ).
        cl_abap_unit_assert=>fail( `too long` ).
      CATCH zabapdoc_cx_adoc_pdf_error INTO lx_error.
        temp53 = boolc( lx_error->get_text( ) CS `5 bytes, the room is for 4` ).
        cl_abap_unit_assert=>assert_true( temp53 ).
    ENDTRY.
    " exactly as much is fine
    lo_signer->mv_signature = `30820102`.
    cl_abap_unit_assert=>assert_true( has( file = lo_pdf->render( )
                                           text = `/Contents <30820102> /M` ) ).
    " no room at all
    TRY.
        lo_pdf->set_signature( signer = lo_signer
                               size   = 0 ).
        cl_abap_unit_assert=>fail( `no room` ).
      CATCH zabapdoc_cx_adoc_pdf_error ##NO_HANDLER.
    ENDTRY.
    " signed or encrypted
    lo_pdf->set_password( `secret` ).
    TRY.
        lo_pdf->render( ).
        cl_abap_unit_assert=>fail( `encrypted` ).
      CATCH zabapdoc_cx_adoc_pdf_error INTO lx_error.
        temp54 = boolc( lx_error->get_text( ) CS `signed or encrypted` ).
        cl_abap_unit_assert=>assert_true( temp54 ).
    ENDTRY.
  ENDMETHOD.

  METHOD signature_tagged.
    " in a tagged file the field is a Form element of the structure
    DATA lo_signer TYPE REF TO lcl_signer.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_file TYPE xstring.
    DATA lv_hex TYPE string.
    CREATE OBJECT lo_signer TYPE lcl_signer.
    lo_signer->mv_signature = `30`.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = abap_false ).
    lo_pdf->set_info( title = `AB` )->set_language( `en` )->set_pdfua( ).
    lo_pdf->add_page( ).
    lo_pdf->set_signature( signer = lo_signer
                           size   = 4 ).
    lv_file = lo_pdf->render( ).
    check_xref( lv_file ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = `/F 132 /Rect [0 0 0 0] /StructParent 1 >>` ) ).
    cl_abap_unit_assert=>assert_true( has( file = lv_file
                                           text = ` ] /Tabs /S /StructParents 0 >>` ) ).
    cl_abap_unit_assert=>assert_true( has(
        file = lv_file
        text = |/S /Form /P | ) ).
    cl_abap_unit_assert=>assert_true( has(
        file = lv_file
        text = |/Alt <{ zabapdoc_cl_adoc_pdf_writer=>hex_utf16( `Signature` ) }>| ) ).
    " written once more: still one Form with one annotation
    lv_hex = lo_pdf->render( ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = lv_hex
                                                     sub = zabapdoc_cl_adoc_pdf_writer=>hex( `/S /Form ` ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = lv_hex
                                                     sub = zabapdoc_cl_adoc_pdf_writer=>hex( `/Type /OBJR` ) ) ).
  ENDMETHOD.

  METHOD pdfua_rendered_twice.
    " a tagged file with a link, written twice: the link is in the
    " structure once, with the number its annotation has this time
    DATA lv_hex TYPE string.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = abap_false ).
    lo_pdf->set_info( title = `AB` )->set_language( `en` )->set_pdfua( ).
    lo_pdf->add_page( )->link( x   = 0
                               y   = 0
                               w   = 10
                               h   = 10
                               url = `https://example.org` ).
    lo_pdf->render( ).
    lv_hex = lo_pdf->render( ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = lv_hex
                                                     sub = zabapdoc_cl_adoc_pdf_writer=>hex( `/Type /OBJR` ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1
                                        act = count( val = lv_hex
                                                     sub = zabapdoc_cl_adoc_pdf_writer=>hex( `/S /Link ` ) ) ).
  ENDMETHOD.

  METHOD pdfa_no_cmyk.
    " the output intent of the file is sRGB: a picture in CMYK does not
    " belong to it
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA temp17 TYPE xstring.
        DATA lx_error TYPE REF TO zabapdoc_cx_adoc_pdf_error.
        DATA temp55 TYPE xsdboolean.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( ).
    lo_pdf->add_page( ).
    temp17 = `FFD8FFC0001408000300040401110002110003110004110` && `0FFD9`.
    lo_pdf->image( temp17 ).
    lo_pdf->render( ).
    lo_pdf->set_pdfa( ).
    TRY.
        lo_pdf->render( ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_pdf_error INTO lx_error.
        temp55 = boolc( lx_error->get_text( ) CS `CMYK` ).
        cl_abap_unit_assert=>assert_true( temp55 ).
    ENDTRY.
  ENDMETHOD.

  METHOD invoice_once_more.
    " a document has one invoice: the last one
    DATA lv_hex TYPE string.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_xml TYPE xstring.
    DATA temp56 TYPE xsdboolean.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = abap_false ).
    lo_pdf->add_page( ).
    lo_pdf->add_xmp( `<rdf:Description rdf:about="own"/>` ).
    lv_xml = zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string( `<x/>` ).
    lo_pdf->attach_invoice( lv_xml ).
    lo_pdf->attach_invoice( xml   = lv_xml
                            level = `XRECHNUNG` ).
    lv_hex = lo_pdf->render( ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = count( val = lv_hex sub = zabapdoc_cl_adoc_pdf_writer=>hex( `<fx:DocumentFileName>` ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = count( val = lv_hex sub = zabapdoc_cl_adoc_pdf_writer=>hex( `<pdfaSchema:prefix>fx<` ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = count( val = lv_hex sub = zabapdoc_cl_adoc_pdf_writer=>hex( `rdf:about="own"` ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = count( val = lv_hex sub = zabapdoc_cl_adoc_pdf_writer=>hex( `/Type /Filespec` ) ) ).
    temp56 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `<fx:DocumentFileName>xrechnung.xml<` ) ).
    cl_abap_unit_assert=>assert_true( temp56 ).
  ENDMETHOD.

  METHOD link_in_ascii.
    " the address of a link is ASCII: a blank and an umlaut are escaped
    DATA lv_hex TYPE string.
    DATA temp18 TYPE xstring.
    DATA lv_u TYPE string.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA temp57 TYPE xsdboolean.
    temp18 = `C3BC`.
    lv_u = zabapdoc_cl_adoc_pdf_context=>conv_get_string_by_xstring( temp18 ).
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = abap_false ).
    lo_pdf->add_page( )->link( x   = 10
                               y   = 10
                               w   = 10
                               h   = 10
                               url = |https://example.org/a b/{ lv_u }?q=%20| ).
    lv_hex = lo_pdf->render( ).
    temp57 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex(
|/URI <{ zabapdoc_cl_adoc_pdf_writer=>hex( `https://example.org/a%20b/%C3%BC?q=%20` ) }>| ) ).
    cl_abap_unit_assert=>assert_true( temp57 ).
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_assemble DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.
    METHODS assemble FOR TESTING.
ENDCLASS.
CLASS ltcl_assemble IMPLEMENTATION.
  METHOD assemble.
    DATA doc TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA bytes TYPE xstring.
    DATA temp19 TYPE zabapdoc_cl_adoc_pdf=>ty_sources.
    DATA temp20 LIKE LINE OF temp19.
    DATA temp6 TYPE zabapdoc_cl_adoc_pdf=>ty_selection.
    DATA out TYPE xstring.
    DATA first TYPE REF TO zabapdoc_cl_adoc_pdf_reader.
        DATA temp21 TYPE zabapdoc_cl_adoc_pdf=>ty_sources.
        DATA temp22 LIKE LINE OF temp21.
        DATA temp8 TYPE zabapdoc_cl_adoc_pdf=>ty_selection.
    doc = zabapdoc_cl_adoc_pdf=>create( ).
    doc->add_page( width = 300 height = 400 ).
    doc->add_page( width = 400 height = 300 ).
    bytes = doc->render( ).
    CLEAR temp19.
    CLEAR temp20.
    temp20-content = bytes.
    CLEAR temp6.
    INSERT 2 INTO TABLE temp6.
    INSERT 1 INTO TABLE temp6.
    INSERT 2 INTO TABLE temp6.
    temp20-pages = temp6.
    INSERT temp20 INTO TABLE temp19.
    CLEAR temp20.
    temp20-content = bytes.
    INSERT temp20 INTO TABLE temp19.
    out = zabapdoc_cl_adoc_pdf=>assemble( sources = temp19
                                                stamp   = `COPY` ).
    CREATE OBJECT first TYPE zabapdoc_cl_adoc_pdf_reader EXPORTING CONTENT = out.
    cl_abap_unit_assert=>assert_equals( act = first->page_count( ) exp = 5 ).
    cl_abap_unit_assert=>assert_equals( act = first->width( ) exp = 400 ).
    TRY.
        CLEAR temp21.
        temp22-content = bytes.
        CLEAR temp8.
        INSERT 1 INTO TABLE temp8.
        INSERT 3 INTO TABLE temp8.
        temp22-pages = temp8.
        INSERT temp22 INTO TABLE temp21.
        zabapdoc_cl_adoc_pdf=>assemble( temp21 ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_pdf_error.
    ENDTRY.
  ENDMETHOD.
ENDCLASS.
