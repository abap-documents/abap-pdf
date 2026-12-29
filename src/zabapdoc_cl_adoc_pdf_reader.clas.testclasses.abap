CLASS ltcl_reader DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    " One page of A5 with a text in Helvetica and a blue bar, written by
    " zabapdoc_cl_adoc_pdf: as it is (a cross-reference table), saved again
    " by qpdf with object streams and a cross-reference stream, updated
    " incrementally by pypdf, and encrypted by qpdf

    METHODS classic_table           FOR TESTING.
    METHODS object_streams          FOR TESTING.
    METHODS incremental_update      FOR TESTING.
    METHODS refused                 FOR TESTING.
    METHODS place_and_background    FOR TESTING.
    METHODS background_tagged       FOR TESTING.
    METHODS dictionary_values       FOR TESTING.
    METHODS form_letterhead         FOR TESTING.
    METHODS value_named_like_a_key  FOR TESTING.
    METHODS numbers_that_are_none   FOR TESTING.
    METHODS stream_of_numbers_damaged FOR TESTING.
    METHODS wrong_length_corrected  FOR TESTING.
    METHODS predictor_of_pixels     FOR TESTING.

    METHODS file_classic
      RETURNING
        VALUE(result) TYPE xstring.
    METHODS file_objstm
      RETURNING
        VALUE(result) TYPE xstring.
    METHODS file_incremental
      RETURNING
        VALUE(result) TYPE xstring.
    METHODS file_encrypted
      RETURNING
        VALUE(result) TYPE xstring.

    "! The file of a document with the page imported, not deflated, in hex
    METHODS imported
      IMPORTING
        content       TYPE xstring
      RETURNING
        VALUE(result) TYPE string.

    "! A file of these objects, numbered from 1 on; the first is the catalog
    METHODS file
      IMPORTING
        objects       TYPE string_table
      RETURNING
        VALUE(result) TYPE xstring.

    "! The import raises the error of the library
    METHODS assert_damaged
      IMPORTING
        content TYPE xstring.

    "! What every import of the page brings along
    METHODS assert_page
      IMPORTING
        hex TYPE string.

ENDCLASS.

CLASS ltcl_reader IMPLEMENTATION.

  METHOD file_classic.
    DATA lv_hex TYPE string.
    lv_hex = `255044462D312E340A25E2E3CFD30A312030206F626A0A3C3C202F54797065202F466F6E74202F53756274797065202F5479` &&
             `706531202F42617365466F6E74202F48656C766574696361202F456E636F64696E67202F57696E416E7369456E636F64696E` &&
             `67203E3E0A656E646F626A0A322030206F626A0A3C3C202F50726F63536574205B2F504446202F54657874202F496D616765` &&
             `42202F496D61676543202F496D616765495D202F466F6E74203C3C202F4631203120302052203E3E202F584F626A65637420` &&
             `3C3C203E3E203E3E0A656E646F626A0A332030206F626A0A3C3C202F54797065202F5061676573202F4B696473205B203520` &&
             `302052205D202F436F756E742031203E3E0A656E646F626A0A342030206F626A0A3C3C202F4C656E677468203835202F4669` &&
             `6C746572202F466C6174654465636F6465203E3E0A73747265616D0A789C1DCBB10D80300C04C09E297E02F38E6C2705A200` &&
             `C1041E01824499FD0B24AEBF2D319F8A42648713AE2EA5212F2CB68757AB165E4BB4F0D0B015F9E2C8895240315002E3998C` &&
             `70FBA3925062DCE81F74B8133C0A656E6473747265616D0A656E646F626A0A352030206F626A0A3C3C202F54797065202F50` &&
             `616765202F506172656E74203320302052202F4D65646961426F78205B302030203431392E3533203539352E32385D202F52` &&
             `65736F7572636573203220302052202F436F6E74656E7473203420302052203E3E0A656E646F626A0A362030206F626A0A3C` &&
             `3C202F54797065202F436174616C6F67202F5061676573203320302052203E3E0A656E646F626A0A372030206F626A0A3C3C` &&
             `202F50726F64756365722028616261702D7574696C29203E3E0A656E646F626A0A787265660A3020380A3030303030303030` &&
             `30302036353533352066200A30303030303030303135203030303030206E200A30303030303030313132203030303030206E` &&
             `200A30303030303030323136203030303030206E200A30303030303030323735203030303030206E200A3030303030303034` &&
             `3331203030303030206E200A30303030303030353431203030303030206E200A30303030303030353930203030303030206E` &&
             `200A747261696C65720A3C3C202F53697A652038202F526F6F74203620302052202F496E666F203720302052203E3E0A7374` &&
             `617274787265660A3633330A2525454F460A`.
    result = lv_hex.
  ENDMETHOD.

  METHOD file_objstm.
    DATA lv_hex TYPE string.
    lv_hex = `255044462D312E350A25BFF7A2FE0A312030206F626A0A3C3C202F54797065202F4F626A53746D202F4C656E677468203236` &&
             `35202F46696C746572202F466C6174654465636F6465202F4E2036202F4669727374203333203E3E0A73747265616D0A789C` &&
             `4D906F4BC33010C6DFFB299E97FAC265E91FDBC118D8EA708858364141F6224D4389D464B4A9CC6FEF2DED5609E48EBBE77E` &&
             `CF7101E608910688C0931031029EE00E218F90208CD2ABE5122C139D5A5BE3C09E54F3A39C9602ECD1485B695383BD6B736F` &&
             `3A3D15767DE97E0F0AEC8D7E3E04304F58AD3CD1E73EE10868852D35C08AD6CA9D72F8A4F4614D73EA489E9B6F51AB6C8CF9` &&
             `1837D8837DBC965F4A7A108D8FE8DCF6C426D7675D75848A3D7E7FDEA2A0E16ED21AA78CEB907A117B519516993DD2D89C5E` &&
             `C417B3988EB28867417A4214A22539DDCAABB7AAB37D2B09170E85C9E16C30B845FFDBB970A2B1F545D1DAAA97AAC5B528C5` &&
             `E1B677BAB939F5FE006BF471C20A656E6473747265616D0A656E646F626A0A382030206F626A0A3C3C202F46696C74657220` &&
             `2F466C6174654465636F6465202F4C656E677468203835203E3E0A73747265616D0A789C1DCBB10D80300C04C09E297E02F3` &&
             `8E6C2705A200C1041E01824499FD0B24AEBF2D319F8A42648713AE2EA5212F2CB68757AB165E4BB4F0D0B015F9E2C8895240` &&
             `315002E3998C70FBA3925062DCE81F74B8133C0A656E6473747265616D0A656E646F626A0A392030206F626A0A3C3C202F54` &&
             `797065202F58526566202F4C656E677468203334202F46696C746572202F466C6174654465636F6465202F4465636F646550` &&
             `61726D73203C3C202F436F6C756D6E732034202F507265646963746F72203132203E3E202F57205B203120322031205D202F` &&
             `496E666F203720302052202F526F6F74203620302052202F53697A65203130202F4944205B3C396466303632373530386662` &&
             `64393638393335326333633933343536353433373E3C39646630363237353038666264393638393335326333633933343536` &&
             `353433373E5D203E3E0A73747265616D0A789C636200022646067E10F1898109C863C44AFC67ACF9CDC4C0388701003C0404` &&
             `310A656E6473747265616D0A656E646F626A0A7374617274787265660A3533370A2525454F460A`.
    result = lv_hex.
  ENDMETHOD.

  METHOD file_incremental.
    DATA lv_hex TYPE string.
    lv_hex = `255044462D312E340A25E2E3CFD30A312030206F626A0A3C3C202F54797065202F466F6E74202F53756274797065202F5479` &&
             `706531202F42617365466F6E74202F48656C766574696361202F456E636F64696E67202F57696E416E7369456E636F64696E` &&
             `67203E3E0A656E646F626A0A322030206F626A0A3C3C202F50726F63536574205B2F504446202F54657874202F496D616765` &&
             `42202F496D61676543202F496D616765495D202F466F6E74203C3C202F4631203120302052203E3E202F584F626A65637420` &&
             `3C3C203E3E203E3E0A656E646F626A0A332030206F626A0A3C3C202F54797065202F5061676573202F4B696473205B203520` &&
             `302052205D202F436F756E742031203E3E0A656E646F626A0A342030206F626A0A3C3C202F4C656E677468203835202F4669` &&
             `6C746572202F466C6174654465636F6465203E3E0A73747265616D0A789C1DCBB10D80300C04C09E297E02F38E6C2705A200` &&
             `C1041E01824499FD0B24AEBF2D319F8A42648713AE2EA5212F2CB68757AB165E4BB4F0D0B015F9E2C8895240315002E3998C` &&
             `70FBA3925062DCE81F74B8133C0A656E6473747265616D0A656E646F626A0A352030206F626A0A3C3C202F54797065202F50` &&
             `616765202F506172656E74203320302052202F4D65646961426F78205B302030203431392E3533203539352E32385D202F52` &&
             `65736F7572636573203220302052202F436F6E74656E7473203420302052203E3E0A656E646F626A0A362030206F626A0A3C` &&
             `3C202F54797065202F436174616C6F67202F5061676573203320302052203E3E0A656E646F626A0A372030206F626A0A3C3C` &&
             `202F50726F64756365722028616261702D7574696C29203E3E0A656E646F626A0A787265660A3020380A3030303030303030` &&
             `30302036353533352066200A30303030303030303135203030303030206E200A30303030303030313132203030303030206E` &&
             `200A30303030303030323136203030303030206E200A30303030303030323735203030303030206E200A3030303030303034` &&
             `3331203030303030206E200A30303030303030353431203030303030206E200A30303030303030353930203030303030206E` &&
             `200A747261696C65720A3C3C202F53697A652038202F526F6F74203620302052202F496E666F203720302052203E3E0A7374` &&
             `617274787265660A3633330A2525454F460A372030206F626A0A3C3C0A2F50726F64756365722028616261705C3035357574` &&
             `696C290A2F5469746C6520287632290A3E3E0A656E646F626A0A382030206F626A3C3C0A2F54797065202F585265660A2F53` &&
             `697A6520390A2F526F6F742036203020520A2F46696C746572202F466C6174654465636F64650A2F496E646578205B203720` &&
             `31205D0A2F57205B203120342031205D0A2F496E666F2037203020520A2F50726576203633330A2F4C656E6774682031340A` &&
             `3E3E0A73747265616D0A789C636460604E61000000DD00690A656E6473747265616D0A656E646F626A0A7374617274787265` &&
             `660A3932360A2525454F460A`.
    result = lv_hex.
  ENDMETHOD.

  METHOD file_encrypted.
    DATA lv_hex TYPE string.
    lv_hex = `255044462D312E360A25BFF7A2FE0A312030206F626A0A3C3C202F5061676573203320302052202F54797065202F43617461` &&
             `6C6F67203E3E0A656E646F626A0A322030206F626A0A3C3C202F50726F6475636572203C3137356466656436333162396365` &&
             `3365326562353031373230636635373565663163316337383431613166383838636362343132323365623837303635356164` &&
             `3E203E3E0A656E646F626A0A332030206F626A0A3C3C202F436F756E742031202F4B696473205B203420302052205D202F54` &&
             `797065202F5061676573203E3E0A656E646F626A0A342030206F626A0A3C3C202F436F6E74656E7473203520302052202F4D` &&
             `65646961426F78205B20302030203431392E3533203539352E3238205D202F506172656E74203320302052202F5265736F75` &&
             `72636573203620302052202F54797065202F50616765203E3E0A656E646F626A0A352030206F626A0A3C3C202F46696C7465` &&
             `72202F466C6174654465636F6465202F4C656E67746820313132203E3E0A73747265616D0AA5FF2FDD135FE3FF4D6DCB3864` &&
             `91CB467C2F4B618B66F58DF659DF703B482CF4F6D9DFCCF1E240FE034CB4989504ABDF168E5845B62646A81C1EB12A1EDF63` &&
             `62BC4335B25081771492B6FF766D3E2154F60D5A82C92EEBB5FDEDD53E6F2B51FDB8A678EF9CB0CABB67B3D4CEC5E2BFAA0A` &&
             `656E6473747265616D0A656E646F626A0A362030206F626A0A3C3C202F466F6E74203C3C202F4631203720302052203E3E20` &&
             `2F50726F63536574205B202F504446202F54657874202F496D61676542202F496D61676543202F496D61676549205D202F58` &&
             `4F626A656374203C3C203E3E203E3E0A656E646F626A0A372030206F626A0A3C3C202F42617365466F6E74202F48656C7665` &&
             `74696361202F456E636F64696E67202F57696E416E7369456E636F64696E67202F53756274797065202F5479706531202F54` &&
             `797065202F466F6E74203E3E0A656E646F626A0A382030206F626A0A3C3C202F4346203C3C202F5374644346203C3C202F41` &&
             `7574684576656E74202F446F634F70656E202F43464D202F4145535632202F4C656E677468203136203E3E203E3E202F4669` &&
             `6C746572202F5374616E64617264202F4C656E67746820313238202F4F203C37376238666230393830323264336162333432` &&
             `3337656135363433633038373130656135313233666335663838626639393361363863636135663132623430663E202F4F45` &&
             `203C3E202F50202D31303238202F522034202F53746D46202F5374644346202F53747246202F5374644346202F55203C3765` &&
             `6436373461633538646461313935303233393965383764333138383664663030323134343639393062396534313134303731` &&
             `6134643931303439383463313E202F5545203C3E202F562034203E3E0A656E646F626A0A787265660A3020390A3030303030` &&
             `30303030302036353533352066200A30303030303030303135203030303030206E200A303030303030303036342030303030` &&
             `30206E200A30303030303030313632203030303030206E200A30303030303030323231203030303030206E200A3030303030` &&
             `3030333333203030303030206E200A30303030303030353137203030303030206E200A303030303030303632332030303030` &&
             `30206E200A30303030303030373230203030303030206E200A747261696C6572203C3C202F496E666F203220302052202F52` &&
             `6F6F74203120302052202F53697A652039202F4944205B3C3964663036323735303866626439363839333532633363393334` &&
             `3536353433373E3C39646630363237353038666264393638393335326333633933343536353433373E5D202F456E63727970` &&
             `74203820302052203E3E0A7374617274787265660A313033360A2525454F460A`.
    result = lv_hex.
  ENDMETHOD.

  METHOD file.
    DATA lv_text TYPE string.
    DATA lv_xref TYPE string.
    DATA lv_object LIKE LINE OF objects.
    lv_text = |%PDF-1.4\n|.
    lv_xref = |xref\n0 { lines( objects ) + 1 }\n0000000000 65535 f \n|.
    LOOP AT objects INTO lv_object.
      lv_xref = |{ lv_xref }{ strlen( lv_text ) WIDTH = 10 ALIGN = RIGHT PAD = '0' } 00000 n \n|.
      lv_text = |{ lv_text }{ sy-tabix } 0 obj\n{ lv_object }\nendobj\n|.
    ENDLOOP.
    result = zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string(
        |{ lv_text }{ lv_xref }trailer\n<< /Size { lines( objects ) + 1 } /Root 1 0 R >>\nstartxref\n{ strlen( lv_text ) }\n%%EOF\n| ).
  ENDMETHOD.

  METHOD assert_damaged.
        DATA temp1 TYPE REF TO zabapdoc_cl_adoc_pdf_reader.
    TRY.
        CREATE OBJECT temp1 TYPE zabapdoc_cl_adoc_pdf_reader EXPORTING CONTENT = content.
        temp1->page_count( ).
      CATCH zabapdoc_cx_adoc_pdf_error.
        RETURN.
    ENDTRY.
    cl_abap_unit_assert=>fail( `the file was read` ).
  ENDMETHOD.

  METHOD imported.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = abap_false ).
    lo_pdf->add_page( )->background( lo_pdf->import_page( content ) ).
    result = lo_pdf->render( ).
  ENDMETHOD.

  METHOD assert_page.
    " a form in the size of A5, its resources with the font copied
    DATA temp1 TYPE xsdboolean.
    DATA temp2 TYPE xsdboolean.
    DATA temp3 TYPE xsdboolean.
    DATA temp4 TYPE xsdboolean.
    DATA temp5 TYPE xsdboolean.
    temp1 = boolc( hex CS zabapdoc_cl_adoc_pdf_writer=>hex(
`/Type /XObject /Subtype /Form /BBox [0 0 419.53 595.28] /Resources ` ) ).
    cl_abap_unit_assert=>assert_true( temp1 ).
    temp2 = boolc( hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `/BaseFont /Helvetica` ) ).
    cl_abap_unit_assert=>assert_true( temp2 ).
    " the content of the page: the text and the bar
    temp3 = boolc( hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `<4C657474657268656164> Tj` ) ).
    cl_abap_unit_assert=>assert_true( temp3 ).
    temp4 = boolc( hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `re f` ) ).
    cl_abap_unit_assert=>assert_true( temp4 ).
    " in the resources of the pages as P1
    temp5 = boolc( hex CS zabapdoc_cl_adoc_pdf_writer=>hex( ` /P1 ` ) ).
    cl_abap_unit_assert=>assert_true( temp5 ).
  ENDMETHOD.

  METHOD classic_table.
    DATA lo_page TYPE REF TO zabapdoc_cl_adoc_pdf_reader.
    CREATE OBJECT lo_page TYPE zabapdoc_cl_adoc_pdf_reader EXPORTING CONTENT = file_classic( ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lo_page->page_count( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `419.53` act = zabapdoc_cl_adoc_pdf_writer=>num( lo_page->width( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `595.28` act = zabapdoc_cl_adoc_pdf_writer=>num( lo_page->height( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `P1` act = lo_page->resource( ) ).
    assert_page( imported( file_classic( ) ) ).
  ENDMETHOD.

  METHOD object_streams.
    " the font is in an object stream, found through a cross-reference stream
    assert_page( imported( file_objstm( ) ) ).
  ENDMETHOD.

  METHOD incremental_update.
    " a second section that points to the first with /Prev
    assert_page( imported( file_incremental( ) ) ).
  ENDMETHOD.

  METHOD refused.
    DATA lo_reader TYPE REF TO zabapdoc_cl_adoc_pdf_reader.
        DATA lx TYPE REF TO zabapdoc_cx_adoc_pdf_error.
        DATA temp6 TYPE xsdboolean.
        DATA temp7 TYPE xsdboolean.
    TRY.
        CREATE OBJECT lo_reader EXPORTING CONTENT = file_encrypted( ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_pdf_error INTO lx.
        temp6 = boolc( lx->get_text( ) CS `encrypted` ).
        cl_abap_unit_assert=>assert_true( temp6 ).
    ENDTRY.
    TRY.
        CREATE OBJECT lo_reader EXPORTING CONTENT = zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string( `no PDF at all, not even close` ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_pdf_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        CREATE OBJECT lo_reader EXPORTING content = file_classic( ) page = 2.
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_pdf_error INTO lx.
        temp7 = boolc( lx->get_text( ) CS `has 1` ).
        cl_abap_unit_assert=>assert_true( temp7 ).
    ENDTRY.
  ENDMETHOD.

  METHOD place_and_background.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_import TYPE REF TO zabapdoc_cl_adoc_pdf_reader.
    DATA lo_page TYPE REF TO zabapdoc_cl_adoc_pdf_page.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( ).
    lo_import = lo_pdf->import_page( file_classic( ) ).
    lo_page = lo_pdf->add_page( ).
    lo_page->rect( x = 1
                   y = 1
                   w = 1
                   h = 1 ).
    " the background under what was drawn before
    lo_page->background( lo_import ).
    " half the size, 100 points from the left and from the top
    lo_page->place( page = lo_import
                    x    = 100
                    y    = 100
                    w    = `209.765` ).
    cl_abap_unit_assert=>assert_equals(
        exp = |q 1 0 0 1 0 246.61 cm /P1 Do Q\n1 839.89 1 1 re S\nq 0.5 0 0 0.5 100 444.25 cm /P1 Do Q|
        act = lo_page->content( ) ).
  ENDMETHOD.

  METHOD background_tagged.
    " under a tagged page the background is an artifact of its own, in
    " front of the marks that are there - also of an artifact that is
    " still open at the end of the page
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_import TYPE REF TO zabapdoc_cl_adoc_pdf_reader.
    DATA lo_page TYPE REF TO zabapdoc_cl_adoc_pdf_page.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( ).
    lo_pdf->set_pdfua( ).
    lo_import = lo_pdf->import_page( file_classic( ) ).
    lo_page = lo_pdf->add_page( ).
    lo_page->tag_begin( tag = `P` )->rect( x = 1
                                           y = 1
                                           w = 1
                                           h = 1 )->tag_end( ).
    lo_page->rect( x = 1
                   y = 1
                   w = 1
                   h = 1 ).
    lo_page->background( lo_import ).
    cl_abap_unit_assert=>assert_equals(
        exp = |/Artifact BMC\nq 1 0 0 1 0 246.61 cm /P1 Do Q\nEMC\n| &&
              |/P << /MCID 0 >> BDC\n1 839.89 1 1 re S\nEMC\n/Artifact BMC\n1 839.89 1 1 re S\nEMC|
        act = lo_page->content( ) ).
    " and what is drawn next goes on in the artifact that was open
    lo_page->rect( x = 1
                   y = 1
                   w = 1
                   h = 1 ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = count( val = lo_page->content( )
                                                     sub = `EMC` ) ).
  ENDMETHOD.

  METHOD dictionary_values.
    DATA lv_dict TYPE string.
    lv_dict = `<< /Type /Page /MediaBox [0 0 10 20] /Resources << /Font << /F1 5 0 R >> >> /Contents 7 0 R /S (a /Type b) >>`.
    cl_abap_unit_assert=>assert_equals( exp = `/Page`
                                        act = zabapdoc_cl_adoc_pdf_reader=>dict_value( dict = lv_dict key = `Type` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `[0 0 10 20]`
                                        act = zabapdoc_cl_adoc_pdf_reader=>dict_value( dict = lv_dict key = `MediaBox` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `<< /Font << /F1 5 0 R >> >>`
                                        act = zabapdoc_cl_adoc_pdf_reader=>dict_value( dict = lv_dict key = `Resources` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `7 0 R`
                                        act = zabapdoc_cl_adoc_pdf_reader=>dict_value( dict = lv_dict key = `Contents` ) ).
    " a key of an inner dictionary, a name in a string: not found
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_pdf_reader=>dict_value( dict = lv_dict key = `F1` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `(a /Type b)`
                                        act = zabapdoc_cl_adoc_pdf_reader=>dict_value( dict = lv_dict key = `S` ) ).
  ENDMETHOD.

  METHOD form_letterhead.
    " under every page, the first page one of its own; in the file once each
    DATA ls_form TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA temp2 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp3 LIKE LINE OF temp2.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA temp8 TYPE xsdboolean.
    DATA temp9 TYPE xsdboolean.
    DATA temp10 TYPE xsdboolean.
    ls_form = zabapdoc_cl_adoc_pdf_form=>new_form( ).
    ls_form-background = file_classic( ).
    ls_form-background_first = file_objstm( ).
    CLEAR temp2.
    CLEAR temp3.
    temp3-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp3-text = `one`.
    INSERT temp3 INTO TABLE temp2.
    CLEAR temp3.
    temp3-type = zabapdoc_cl_adoc_pdf_form=>cs_type-page_break.
    INSERT temp3 INTO TABLE temp2.
    CLEAR temp3.
    temp3-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp3-text = `two`.
    INSERT temp3 INTO TABLE temp2.
    CLEAR temp3.
    temp3-type = zabapdoc_cl_adoc_pdf_form=>cs_type-page_break.
    INSERT temp3 INTO TABLE temp2.
    ls_form-t_element = temp2.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ls_form ).
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lo_pdf->page_count( ) ).
    temp8 = boolc( lo_pdf->page( 1 )->content( ) CP `q * cm /P2 Do Q*` ).
    cl_abap_unit_assert=>assert_true( temp8 ).
    temp9 = boolc( lo_pdf->page( 2 )->content( ) CP `q * cm /P1 Do Q*` ).
    cl_abap_unit_assert=>assert_true( temp9 ).
    temp10 = boolc( lo_pdf->page( 3 )->content( ) CP `q * cm /P1 Do Q*` ).
    cl_abap_unit_assert=>assert_true( temp10 ).
  ENDMETHOD.

  METHOD value_named_like_a_key.
    DATA temp4 TYPE string_table.
    DATA temp1 LIKE LINE OF temp4.
    DATA lt_attachment TYPE zabapdoc_cl_adoc_pdf_reader=>ty_t_attachment.
    FIELD-SYMBOLS <temp6> LIKE LINE OF lt_attachment.
    DATA temp7 LIKE sy-tabix.
    DATA temp8 TYPE string.
    FIELD-SYMBOLS <temp2> LIKE LINE OF lt_attachment.
    DATA temp3 LIKE sy-tabix.
    " a name that is the value of another key is no key
    cl_abap_unit_assert=>assert_equals(
        exp = `(a.xml)`
        act = zabapdoc_cl_adoc_pdf_reader=>dict_value( dict = `<< /Type /F /F (a.xml) /EF << /F 5 0 R >> >>`
                                                       key  = `F` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = `[1 2]`
        act = zabapdoc_cl_adoc_pdf_reader=>dict_value( dict = `<< /N 3 0 R /S /W /A [/W /X] /W [1 2] >>`
                                                       key  = `W` ) ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_pdf_reader=>dict_value( dict = `<< /BaseFont /W >>`
                                                                                  key  = `W` ) ).
    " an attachment whose file specification has the type of old files
    CLEAR temp4.
    INSERT `<< /Type /Catalog /Pages 2 0 R /AF [3 0 R] >>` INTO TABLE temp4.
    INSERT `<< /Type /Pages /Kids [] /Count 0 >>` INTO TABLE temp4.
    INSERT `<< /Type /F /F (a.txt) /EF << /F 4 0 R >> >>` INTO TABLE temp4.
    temp1 = |<< /Length 3 >>\nstream\nabc\nendstream|.
    INSERT temp1 INTO TABLE temp4.
    lt_attachment = zabapdoc_cl_adoc_pdf_reader=>attachments( file( temp4 ) ).
    temp7 = sy-tabix.
    READ TABLE lt_attachment INDEX 1 ASSIGNING <temp6>.
    sy-tabix = temp7.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `a.txt` act = <temp6>-name ).
    temp3 = sy-tabix.
    READ TABLE lt_attachment INDEX 1 ASSIGNING <temp2>.
    sy-tabix = temp3.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp8 = <temp2>-content.
    cl_abap_unit_assert=>assert_equals( exp = `616263` act = temp8 ).
  ENDMETHOD.

  METHOD numbers_that_are_none.
    " an error of the library, not one of the conversion - and no loop
    DATA temp9 TYPE string_table.
    DATA temp11 TYPE string_table.
    DATA temp13 TYPE string_table.
    DATA temp15 TYPE string_table.
    DATA temp4 LIKE LINE OF temp15.
    CLEAR temp9.
    INSERT `<< /Type /Catalog /Pages 2 0 R >>` INTO TABLE temp9.
    INSERT `<< /Type /Pages /Kids [3 0 R] >>` INTO TABLE temp9.
    INSERT `<< /Type /Page /MediaBox [0 0 1-2 .] >>` INTO TABLE temp9.
    assert_damaged( file( temp9 ) ).
    CLEAR temp11.
    INSERT `<< /Type /Catalog /Pages 2-3 0 R >>` INTO TABLE temp11.
    assert_damaged( file( temp11 ) ).
    assert_damaged( zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string( |%PDF-1.4\nxref 0 1\nstartxref\n1.-2\n%%EOF| ) ).
    assert_damaged( zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string( |%PDF-1.4\nxref 0 1\nstartxref\n99999999999\n%%EOF| ) ).
    " a page tree that points back at itself, twice in every node
    CLEAR temp13.
    INSERT `<< /Type /Catalog /Pages 2 0 R >>` INTO TABLE temp13.
    INSERT `<< /Type /Pages /Kids [2 0 R 2 0 R 2 0 R] >>` INTO TABLE temp13.
    assert_damaged( file( temp13 ) ).
    " a length that is its own object
    CLEAR temp15.
    INSERT `<< /Type /Catalog /Pages 2 0 R >>` INTO TABLE temp15.
    temp4 = |<< /Type /Pages /Length 2 0 R >>\nstream\nabc\nendstream|.
    INSERT temp4 INTO TABLE temp15.
    assert_damaged( file( temp15 ) ).
  ENDMETHOD.

  METHOD stream_of_numbers_damaged.
    " a cross-reference stream: an offset out of range, rows of no width,
    " an object that is in the object stream it is itself
    DATA lv_head TYPE string.
    DATA lv_tail TYPE string.
    lv_head = |%PDF-1.5\n1 0 obj\n<< /Type /XRef /Size 3 /Root 2 0 R /Filter /ASCIIHexDecode|.
    lv_tail = |\nendstream\nendobj\nstartxref\n9\n%%EOF|.
    assert_damaged( zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string(
        |{ lv_head } /W [1 4 1] /Length 37 >>\nstream\n000000000000 01FFFFFFFF00 01FFFFFFFF00{ lv_tail }| ) ).
    assert_damaged( zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string(
        |{ lv_head } /W [0 0 0] /Index [0 2000000000] /Length 2 >>\nstream\n00{ lv_tail }| ) ).
    assert_damaged( zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string(
        |{ lv_head } /W [1 2 1] /Length 26 >>\nstream\n00000000 01000900 02000200{ lv_tail }| ) ).
  ENDMETHOD.

  METHOD wrong_length_corrected.
    " a font file whose /Length is wrong is read up to its end - and
    " written with the length it has
    DATA temp17 TYPE string_table.
    DATA temp5 LIKE LINE OF temp17.
    DATA lv_hex TYPE string.
    DATA temp11 TYPE xsdboolean.
    CLEAR temp17.
    INSERT `<< /Type /Catalog /Pages 2 0 R >>` INTO TABLE temp17.
    INSERT `<< /Type /Pages /Kids [3 0 R] >>` INTO TABLE temp17.
    INSERT `<< /Type /Page /MediaBox [0 0 100 200] /Resources << /XObject << /X 4 0 R >> >> >>` INTO TABLE temp17.
    temp5 = |<< /Subtype /Form /Length 99999 /BBox [0 0 1 1] >>\nstream\n0 0 1 1 re f\nendstream|.
    INSERT temp5 INTO TABLE temp17.
    lv_hex = imported( file( temp17 ) ).
    temp11 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex(
|<< /Subtype /Form /Length 13 /BBox [0 0 1 1] >>\nstream\n0 0 1 1 re f\n\nendstream| ) ).
    cl_abap_unit_assert=>assert_true( temp11 ).
  ENDMETHOD.

  METHOD predictor_of_pixels.
    " a stream of rows of two pixels of three bytes: the byte in front of
    " one is that of the pixel before it
    DATA lv_rows TYPE xstring.
    DATA lv_packed TYPE string.
    DATA temp19 TYPE string_table.
    DATA temp6 LIKE LINE OF temp19.
    DATA lv_hex TYPE string.
    DATA temp12 TYPE xsdboolean.
    lv_rows = `01203020010101` && `02000000010101`.
    lv_packed = zabapdoc_cl_adoc_pdf_context=>zlib_compress( lv_rows ).
    CLEAR temp19.
    INSERT `<< /Type /Catalog /Pages 2 0 R >>` INTO TABLE temp19.
    INSERT `<< /Type /Pages /Kids [3 0 R] >>` INTO TABLE temp19.
    INSERT `<< /Type /Page /MediaBox [0 0 100 200] /Contents 4 0 R >>` INTO TABLE temp19.
    temp6 = |<< /Filter [/ASCIIHexDecode /FlateDecode] /DecodeParms [null << /Predictor 15 /Colors 3 /Columns 2 >>] | &&
|/Length { strlen( lv_packed ) } >>\nstream\n{ lv_packed }\nendstream|.
    INSERT temp6 INTO TABLE temp19.
    lv_hex = imported( file( temp19 ) ).
    " 20 30 20, 21 31 21 and 20 30 20, 22 32 22
    temp12 = boolc( lv_hex CS `203020213121203020223222` ).
    cl_abap_unit_assert=>assert_true( temp12 ).
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_attachments DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS invoice_read_back       FOR TESTING.
    METHODS object_streams          FOR TESTING.
    METHODS no_attachments          FOR TESTING.
    METHODS damaged_name_tree       FOR TESTING.
    METHODS not_a_pdf               FOR TESTING.
    METHODS name_tree_loops         FOR TESTING.

    " a blank page with three files, written by pikepdf 10.19 (qpdf) with
    " an object stream and a cross-reference stream: a name tree with two
    " leaves below /Kids - Naive.txt (Supplement, /UF and /Desc in
    " PDFDocEncoding, Cafe and the euro) and b.xml (Data) - and /AF with
    " b.xml and c (1).csv (Source, a literal string with escapes), which
    " the tree does not have
    METHODS file_objstm
      RETURNING
        VALUE(result) TYPE xstring.

    " a blank page, written by pikepdf 10.18, whose name tree of embedded
    " files is one node with itself as its kid
    METHODS file_cycle
      RETURNING
        VALUE(result) TYPE xstring.

    "! A document with an invoice attached, and a second file
    METHODS document
      IMPORTING
        compress      TYPE abap_bool
      RETURNING
        VALUE(result) TYPE xstring.

    METHODS xml
      RETURNING
        VALUE(result) TYPE xstring.

    "! The file with one text replaced by another of the same length -
    "! the cross-reference stays right
    METHODS damage
      IMPORTING
        content       TYPE xstring
        from          TYPE string
        to            TYPE string
      RETURNING
        VALUE(result) TYPE xstring.

    METHODS assert_refused
      IMPORTING
        content TYPE xstring
        text    TYPE string.

ENDCLASS.

CLASS ltcl_attachments IMPLEMENTATION.

  METHOD file_objstm.
    DATA lv_hex TYPE string.
    lv_hex = `255044462D312E350A25BFF7A2FE0A312030206F626A0A3C3C202F54797065202F4F626A53746D202F4C656E677468203334` &&
             `38202F46696C746572202F466C6174654465636F6465202F4E2038202F4669727374203436203E3E0A73747265616D0A789C` &&
             `7592CB6EC2301045F7FD8A59C2063B2F8748111505B2698B106D57A50B9358D4525EC206D1AFEE2FD4765EA652A428B166EE` &&
             `DC3333B10B183C701C0C3E38810F01B83E01025E1841087E18C21C8279041110821FE218D032814F25C0B05702FDFE02B4A5` &&
             `0513A0B39BE2C8B28C6509CFDBC833CF84AA981B6DD4562C16FA413B7A522ACF04D1FB4FCD00ADA8A479755269435B559752` &&
             `82D3DBF81DB2513706BDB694AC9402D434C6F195659C3E553755A7232EC62A8575F58E9E95B223EF99A82EE7B46958F73598` &&
             `77DECB64CF722A79558A6F5E037ABBD475CE0A6D82D64CA410FB1E710861918B2956169BC44C9FA8DD36908FFEA809094CB6` &&
             `F4F1CA66F226A71DD02CAD66A911ABFC6F971F6962AD766593DC81E4DAA4E3EC56E42394363736A6D98BCDF0068667335238` &&
             `4C9CC374968AEB08E94ED1F25E78C1A5FEAFF6B4F6B9BF5CF792A0BF47FF6CDA71BAAF5DDE86C850FA070772CE4B0A656E64` &&
             `73747265616D0A656E646F626A0A31302030206F626A0A3C3C202F4C656E6774682030203E3E0A73747265616D0A0A656E64` &&
             `73747265616D0A656E646F626A0A31312030206F626A0A3C3C202F46696C746572202F466C6174654465636F6465202F5061` &&
             `72616D73203C3C202F53697A65203134203E3E202F53756274797065202F74657874233266706C61696E202F54797065202F` &&
             `456D62656464656446696C65202F4C656E677468203232203E3E0A73747265616D0A789CF348CDC9C957D028CF2FCA49D1E4` &&
             `020024D604980A656E6473747265616D0A656E646F626A0A31322030206F626A0A3C3C202F46696C746572202F466C617465` &&
             `4465636F6465202F506172616D73203C3C202F53697A65203235203E3E202F53756274797065202F74657874233266786D6C` &&
             `202F54797065202F456D62656464656446696C65202F4C656E677468203333203E3E0A73747265616D0A789CB3B1AFC8CD51` &&
             `284B2D2ACECCCFB35532D43350B2B7B349D2B703006B76078B0A656E6473747265616D0A656E646F626A0A31332030206F62` &&
             `6A0A3C3C202F46696C746572202F466C6174654465636F6465202F506172616D73203C3C202F53697A652036203E3E202F53` &&
             `756274797065202F74657874233266637376202F54797065202F456D62656464656446696C65202F4C656E67746820313420` &&
             `3E3E0A73747265616D0A789C33B436B236E60200043C01170A656E6473747265616D0A656E646F626A0A31342030206F626A` &&
             `0A3C3C202F54797065202F58526566202F4C656E677468203434202F46696C746572202F466C6174654465636F6465202F44` &&
             `65636F64655061726D73203C3C202F436F6C756D6E732034202F507265646963746F72203132203E3E202F57205B20312032` &&
             `2031205D202F526F6F74203220302052202F53697A65203135202F4944205B3C333134313539323635333538393739333233` &&
             `38343632363433333833323739353E3C33313431353932363533353839373933323338343632363433333833323739353E5D` &&
             `203E3E0A73747265616D0A789C636200022646067E10F1898109C8632440FC673CFF938981D108A4780190605C09624D6500` &&
             `00941306030A656E6473747265616D0A656E646F626A0A7374617274787265660A3939320A2525454F460A`.
    result = lv_hex.
  ENDMETHOD.

  METHOD xml.
    result = zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string(
        |<?xml version="1.0" encoding="UTF-8"?>\n<rsm:CrossIndustryInvoice xmlns:rsm="urn:un:unece:uncefact:data:| &&
        |standard:CrossIndustryInvoice:100"><rsm:ExchangedDocument><ram:ID>90004711</ram:ID></rsm:ExchangedDocument>| &&
        |<ram:Name>Zo{ zabapdoc_cl_adoc_pdf_font_std=>char( 235 ) } &amp; Example AG</ram:Name>| &&
        |</rsm:CrossIndustryInvoice>\n| ).
  ENDMETHOD.

  METHOD document.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_page TYPE REF TO zabapdoc_cl_adoc_pdf_page.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = compress ).
    lo_pdf->set_info( title = `Invoice 90004711` ).
    lo_page = lo_pdf->add_page( ).
    lo_page->set_font( lo_pdf->font_ttf( zabapdoc_cl_adoc_pdf_font_emb=>regular( ) ) ).
    lo_page->text( x   = 50
                   y   = 50
                   val = `Invoice 90004711 - ACME GmbH` ).
    lo_pdf->attach_invoice( xml   = xml( )
                            level = `MINIMUM` ).
    lo_pdf->attach( name         = |Delivery note { zabapdoc_cl_adoc_pdf_font_std=>char( 8470 ) } 4711.txt|
                    content      = zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string( `ACME GmbH` )
                    mime         = `text/plain`
                    description  = |Na{ zabapdoc_cl_adoc_pdf_font_std=>char( 239 ) }ve|
                    relationship = `Supplement` ).
    result = lo_pdf->render( ).
  ENDMETHOD.

  METHOD invoice_read_back.
    DATA lt_attachment TYPE zabapdoc_cl_adoc_pdf_reader=>ty_t_attachment.
    DATA ls_invoice LIKE LINE OF lt_attachment.
    FIELD-SYMBOLS <temp7> LIKE LINE OF lt_attachment.
    DATA temp8 LIKE sy-tabix.
    DATA ls_note LIKE LINE OF lt_attachment.
    FIELD-SYMBOLS <temp9> LIKE LINE OF lt_attachment.
    DATA temp10 LIKE sy-tabix.
    DATA lt_plain TYPE zabapdoc_cl_adoc_pdf_reader=>ty_t_attachment.
    lt_attachment = zabapdoc_cl_adoc_pdf_reader=>attachments( document( abap_true ) ).
    " in the order of the name tree, each once although /AF has both
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_attachment ) ).
    temp8 = sy-tabix.
    READ TABLE lt_attachment INDEX 2 ASSIGNING <temp7>.
    sy-tabix = temp8.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_invoice = <temp7>.
    cl_abap_unit_assert=>assert_equals( exp = `factur-x.xml`
                                        act = ls_invoice-name ).
    cl_abap_unit_assert=>assert_equals( exp = `text/xml`
                                        act = ls_invoice-mime ).
    cl_abap_unit_assert=>assert_equals( exp = `Data`
                                        act = ls_invoice-relationship ).
    cl_abap_unit_assert=>assert_equals( exp = `Factur-X invoice`
                                        act = ls_invoice-description ).
    " byte for byte
    cl_abap_unit_assert=>assert_equals( exp = xml( )
                                        act = ls_invoice-content ).
    temp10 = sy-tabix.
    READ TABLE lt_attachment INDEX 1 ASSIGNING <temp9>.
    sy-tabix = temp10.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_note = <temp9>.
    cl_abap_unit_assert=>assert_equals( exp = |Delivery note { zabapdoc_cl_adoc_pdf_font_std=>char( 8470 ) } 4711.txt|
                                        act = ls_note-name ).
    cl_abap_unit_assert=>assert_equals( exp = |Na{ zabapdoc_cl_adoc_pdf_font_std=>char( 239 ) }ve|
                                        act = ls_note-description ).
    cl_abap_unit_assert=>assert_equals( exp = `Supplement`
                                        act = ls_note-relationship ).
    cl_abap_unit_assert=>assert_equals( exp = `text/plain`
                                        act = ls_note-mime ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string( `ACME GmbH` )
                                        act = ls_note-content ).
    " the same of a file that is not deflated
    lt_plain = zabapdoc_cl_adoc_pdf_reader=>attachments( document( abap_false ) ).
    cl_abap_unit_assert=>assert_equals( exp = lt_attachment
                                        act = lt_plain ).
  ENDMETHOD.

  METHOD object_streams.
    DATA lt_attachment TYPE zabapdoc_cl_adoc_pdf_reader=>ty_t_attachment.
    FIELD-SYMBOLS <temp21> LIKE LINE OF lt_attachment.
    DATA temp22 LIKE sy-tabix.
    FIELD-SYMBOLS <temp23> LIKE LINE OF lt_attachment.
    DATA temp24 LIKE sy-tabix.
    FIELD-SYMBOLS <temp25> LIKE LINE OF lt_attachment.
    DATA temp26 LIKE sy-tabix.
    FIELD-SYMBOLS <temp27> LIKE LINE OF lt_attachment.
    DATA temp28 LIKE sy-tabix.
    FIELD-SYMBOLS <temp29> LIKE LINE OF lt_attachment.
    DATA temp30 LIKE sy-tabix.
    FIELD-SYMBOLS <temp31> LIKE LINE OF lt_attachment.
    DATA temp32 LIKE sy-tabix.
    FIELD-SYMBOLS <temp33> LIKE LINE OF lt_attachment.
    DATA temp34 LIKE sy-tabix.
    FIELD-SYMBOLS <temp35> LIKE LINE OF lt_attachment.
    DATA temp36 LIKE sy-tabix.
    FIELD-SYMBOLS <temp37> LIKE LINE OF lt_attachment.
    DATA temp38 LIKE sy-tabix.
    FIELD-SYMBOLS <temp39> LIKE LINE OF lt_attachment.
    DATA temp40 LIKE sy-tabix.
    FIELD-SYMBOLS <temp41> LIKE LINE OF lt_attachment.
    DATA temp42 LIKE sy-tabix.
    FIELD-SYMBOLS <temp43> LIKE LINE OF lt_attachment.
    DATA temp44 LIKE sy-tabix.
    lt_attachment = zabapdoc_cl_adoc_pdf_reader=>attachments( file_objstm( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lt_attachment ) ).
    " below /Kids, the first leaf: names and description in PDFDocEncoding
    temp22 = sy-tabix.
    READ TABLE lt_attachment INDEX 1 ASSIGNING <temp21>.
    sy-tabix = temp22.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = |Na{ zabapdoc_cl_adoc_pdf_font_std=>char( 239 ) }ve.txt|
                                        act = <temp21>-name ).
    temp24 = sy-tabix.
    READ TABLE lt_attachment INDEX 1 ASSIGNING <temp23>.
    sy-tabix = temp24.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = |Caf{ zabapdoc_cl_adoc_pdf_font_std=>char( 233 ) } { zabapdoc_cl_adoc_pdf_font_std=>char( 8364 ) }|
                                        act = <temp23>-description ).
    temp26 = sy-tabix.
    READ TABLE lt_attachment INDEX 1 ASSIGNING <temp25>.
    sy-tabix = temp26.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Supplement`
                                        act = <temp25>-relationship ).
    temp28 = sy-tabix.
    READ TABLE lt_attachment INDEX 1 ASSIGNING <temp27>.
    sy-tabix = temp28.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `text/plain`
                                        act = <temp27>-mime ).
    temp30 = sy-tabix.
    READ TABLE lt_attachment INDEX 1 ASSIGNING <temp29>.
    sy-tabix = temp30.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string( |Hello (world)\n| )
                                        act = <temp29>-content ).
    " the second leaf, in /AF as well
    temp32 = sy-tabix.
    READ TABLE lt_attachment INDEX 2 ASSIGNING <temp31>.
    sy-tabix = temp32.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `b.xml`
                                        act = <temp31>-name ).
    temp34 = sy-tabix.
    READ TABLE lt_attachment INDEX 2 ASSIGNING <temp33>.
    sy-tabix = temp34.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Data`
                                        act = <temp33>-relationship ).
    temp36 = sy-tabix.
    READ TABLE lt_attachment INDEX 2 ASSIGNING <temp35>.
    sy-tabix = temp36.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string( `<?xml version="1.0"?><b/>` )
                                        act = <temp35>-content ).
    " in /AF only: a literal string with escaped brackets
    temp38 = sy-tabix.
    READ TABLE lt_attachment INDEX 3 ASSIGNING <temp37>.
    sy-tabix = temp38.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `c (1).csv`
                                        act = <temp37>-name ).
    temp40 = sy-tabix.
    READ TABLE lt_attachment INDEX 3 ASSIGNING <temp39>.
    sy-tabix = temp40.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Source`
                                        act = <temp39>-relationship ).
    temp42 = sy-tabix.
    READ TABLE lt_attachment INDEX 3 ASSIGNING <temp41>.
    sy-tabix = temp42.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `text/csv`
                                        act = <temp41>-mime ).
    temp44 = sy-tabix.
    READ TABLE lt_attachment INDEX 3 ASSIGNING <temp43>.
    sy-tabix = temp44.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string( |1;2;3\n| )
                                        act = <temp43>-content ).
  ENDMETHOD.

  METHOD no_attachments.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_pdf TYPE xstring.
    DATA lo_reader TYPE REF TO zabapdoc_cl_adoc_pdf_reader.
        DATA temp45 TYPE REF TO zabapdoc_cl_adoc_pdf_writer.
        DATA lx TYPE REF TO zabapdoc_cx_adoc_pdf_error.
        DATA temp13 TYPE xsdboolean.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( ).
    lo_pdf->add_page( )->set_font( lo_pdf->font( ) )->text( x   = 10
                                                            y   = 10
                                                            val = `No files` ).
    lv_pdf = lo_pdf->render( ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_pdf_reader=>attachments( lv_pdf ) ).
    " a reader of no page reads the file and has nothing to write
    CREATE OBJECT lo_reader TYPE zabapdoc_cl_adoc_pdf_reader EXPORTING content = lv_pdf page = 0.
    TRY.
        CREATE OBJECT temp45 TYPE zabapdoc_cl_adoc_pdf_writer.
        lo_reader->write( temp45 ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_pdf_error INTO lx.
        temp13 = boolc( lx->get_text( ) CS `no page` ).
        cl_abap_unit_assert=>assert_true( temp13 ).
    ENDTRY.
  ENDMETHOD.

  METHOD damage.
    DATA lv_hex TYPE string.
    DATA lv_from TYPE string.
    DATA temp14 TYPE xsdboolean.
    lv_hex = content.
    lv_from = zabapdoc_cl_adoc_pdf_writer=>hex( from ).
    temp14 = boolc( lv_hex CS lv_from ).
    cl_abap_unit_assert=>assert_true( temp14 ).
    result = replace( val  = lv_hex
                      sub  = lv_from
                      with = zabapdoc_cl_adoc_pdf_writer=>hex( to ) ).
  ENDMETHOD.

  METHOD assert_refused.
        DATA lx TYPE REF TO zabapdoc_cx_adoc_pdf_error.
        DATA temp15 TYPE xsdboolean.
    TRY.
        zabapdoc_cl_adoc_pdf_reader=>attachments( content ).
        cl_abap_unit_assert=>fail( |not refused: { text }| ).
      CATCH zabapdoc_cx_adoc_pdf_error INTO lx.
        temp15 = boolc( lx->get_text( ) CS text ).
        cl_abap_unit_assert=>assert_true( act = temp15
                                          msg = lx->get_text( ) ).
    ENDTRY.
  ENDMETHOD.

  METHOD damaged_name_tree.
    DATA lv_pdf TYPE xstring.
    lv_pdf = document( abap_false ).
    " a node below that is a string, not a reference
    assert_refused( content = damage( content = lv_pdf
                                      from    = `/EmbeddedFiles << /Names [`
                                      to      = `/EmbeddedFiles << /Kids  [` )
                    text    = `no reference` ).
    " a name with something that is no file specification
    assert_refused( content = damage( content = lv_pdf
                                      from    = ` 0 R ] >> >> /AF`
                                      to      = ` 0 X ] >> >> /AF` )
                    text    = `name tree` ).
    " a name without its file
    assert_refused( content = damage( content = lv_pdf
                                      from    = ` 0 R ] >> >> /AF`
                                      to      = ` 0 R 1]>> >> /AF` )
                    text    = `without a file` ).
    " a tree that is no dictionary
    assert_refused( content = damage( content = lv_pdf
                                      from    = `/EmbeddedFiles << /Names [`
                                      to      = `/EmbeddedFiles 0  /Names [` )
                    text    = `no dictionary` ).
    " an array that is not closed
    assert_refused( content = damage( content = lv_pdf
                                      from    = ` 0 R ] >> >> /AF`
                                      to      = ` 0 R [ >> >> /AF` )
                    text    = `is damaged` ).
  ENDMETHOD.

  METHOD not_a_pdf.
    assert_refused( content = zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string( `<?xml version="1.0"?><invoice/> - no PDF at all` )
                    text    = `not a PDF` ).
  ENDMETHOD.

  METHOD file_cycle.
    DATA lv_hex TYPE string.
    lv_hex = `255044462D312E330A25BFF7A2FE0A312030206F626A0A3C3C202F4E616D6573203C3C202F456D62656464656446696C6573` &&
             `203220302052203E3E202F5061676573203320302052202F54797065202F436174616C6F67203E3E0A656E646F626A0A3220` &&
             `30206F626A0A3C3C202F4B696473205B203220302052205D203E3E0A656E646F626A0A332030206F626A0A3C3C202F436F75` &&
             `6E742031202F4B696473205B203420302052205D202F54797065202F5061676573203E3E0A656E646F626A0A342030206F62` &&
             `6A0A3C3C202F436F6E74656E7473203520302052202F4D65646961426F78205B203020302031303020313030205D202F5061` &&
             `72656E74203320302052202F5265736F7572636573203C3C203E3E202F54797065202F50616765203E3E0A656E646F626A0A` &&
             `352030206F626A0A3C3C202F4C656E6774682030202F46696C746572202F466C6174654465636F6465203E3E0A7374726561` &&
             `6D0A0A656E6473747265616D0A656E646F626A0A787265660A3020360A303030303030303030302036353533352066200A30` &&
             `303030303030303135203030303030206E200A30303030303030303938203030303030206E200A3030303030303031333520` &&
             `3030303030206E200A30303030303030313934203030303030206E200A30303030303030333030203030303030206E200A74` &&
             `7261696C6572203C3C202F526F6F74203120302052202F53697A652036202F4944205B3C3331343135393236353335383937` &&
             `3933323338343632363433333833323739353E3C333134313539323635333538393739333233383436323634333338333237` &&
             `39353E5D203E3E0A7374617274787265660A3337300A2525454F460A`.
    result = lv_hex.
  ENDMETHOD.

  METHOD name_tree_loops.
    " refused, not followed for ever
    assert_refused( content = file_cycle( )
                    text    = `refers back to itself` ).
    " a kid that is no object of the file
    assert_refused( content = damage( content = file_cycle( )
                                      from    = `/Kids [ 2 0 R ]`
                                      to      = `/Kids [ 9 0 R ]` )
                    text    = `no dictionary` ).
  ENDMETHOD.

ENDCLASS.

CLASS ltcl_built DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    " Files written here object by object with zabapdoc_cl_adoc_pdf_writer:
    " what other programs write and zabapdoc_cl_adoc_pdf never does

    METHODS empty_deflated_content    FOR TESTING.
    METHODS empty_deflated_attachment FOR TESTING.
    METHODS page_zero_refused         FOR TESTING.
    METHODS page_rotated              FOR TESTING.
    METHODS page_rotation_odd         FOR TESTING.
    METHODS page_cropped              FOR TESTING.
    METHODS content_ascii85           FOR TESTING.
    METHODS content_ascii_hex         FOR TESTING.
    METHODS content_filter_unknown    FOR TESTING.
    METHODS content_filter_spelling   FOR TESTING.
    METHODS content_predictor         FOR TESTING.
    METHODS page_without_size         FOR TESTING.
    METHODS stream_in_a_name          FOR TESTING.
    METHODS tokens_cut_off            FOR TESTING.
    METHODS hybrid_file               FOR TESTING.
    METHODS sections_in_a_circle      FOR TESTING.

    "! The file of a document with the page of a file imported whose
    "! content stream is as given - not deflated, in hex
    METHODS imported
      IMPORTING
        dict          TYPE string
        content       TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! The size an imported page has, and what the file says of its form
    METHODS assert_form
      IMPORTING
        page   TYPE string
        width  TYPE string
        height TYPE string
        form   TYPE string.

    "! A file of one page
    "! @parameter page    | entries of the page dictionary: its boxes
    "! @parameter dict    | entries of the dictionary of the content stream
    "! @parameter content | the bytes of the content stream, as they are
    "! @parameter catalog | entries of the catalog
    "! @parameter writer  | a writer that holds objects already
    METHODS file
      IMPORTING
        page          TYPE string DEFAULT `/MediaBox [0 0 200 100]`
        dict          TYPE string OPTIONAL
        content       TYPE xstring OPTIONAL
        catalog       TYPE string OPTIONAL
        writer        TYPE REF TO zabapdoc_cl_adoc_pdf_writer OPTIONAL
          PREFERRED PARAMETER page
      RETURNING
        VALUE(result) TYPE xstring.

ENDCLASS.

CLASS ltcl_built IMPLEMENTATION.

  METHOD file.
    DATA lo_writer LIKE writer.
    DATA lv_pages TYPE i.
    DATA lv_content TYPE i.
    DATA lv_page TYPE i.
    lo_writer = writer.
    IF lo_writer IS NOT BOUND.
      CREATE OBJECT lo_writer EXPORTING COMPRESS = abap_false.
    ENDIF.
    lv_pages = lo_writer->reserve( ).
    lv_content = lo_writer->add_stream( dict     = dict
                                              content  = content
                                              compress = abap_false ).
    lv_page = lo_writer->add_object(
        |<< /Type /Page /Parent { lv_pages } 0 R { page } /Resources << >> /Contents { lv_content } 0 R >>| ).
    lo_writer->set_object( id  = lv_pages
                           val = |<< /Type /Pages /Kids [{ lv_page } 0 R] /Count 1 >>| ).
    result = lo_writer->render( lo_writer->add_object( |<< /Type /Catalog /Pages { lv_pages } 0 R { catalog } >>| ) ).
  ENDMETHOD.

  METHOD empty_deflated_content.
    " qpdf writes the content of a blank page as a deflated stream of no
    " bytes at all - no zlib stream, and nothing to inflate
    DATA lv_hex TYPE string.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_import TYPE REF TO zabapdoc_cl_adoc_pdf_reader.
    DATA temp16 TYPE xsdboolean.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = abap_false ).
    lo_import = lo_pdf->import_page( file( dict = `/Filter /FlateDecode` ) ).
    lo_pdf->add_page( )->place( lo_import ).
    lv_hex = lo_pdf->render( ).
    temp16 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex(
`<< /Type /XObject /Subtype /Form /BBox [0 0 200 100] /Resources << >> /Length 1 >>` ) ).
    cl_abap_unit_assert=>assert_true( temp16 ).
  ENDMETHOD.

  METHOD empty_deflated_attachment.
    " an attached file of no bytes, deflated: the file is listed, empty
    DATA lo_writer TYPE REF TO zabapdoc_cl_adoc_pdf_writer.
    DATA temp46 TYPE xstring.
    DATA lv_empty TYPE i.
    DATA lv_full TYPE i.
    DATA lt_file TYPE zabapdoc_cl_adoc_pdf_reader=>ty_t_attachment.
    FIELD-SYMBOLS <temp47> LIKE LINE OF lt_file.
    DATA temp48 LIKE sy-tabix.
    FIELD-SYMBOLS <temp49> LIKE LINE OF lt_file.
    DATA temp50 LIKE sy-tabix.
    FIELD-SYMBOLS <temp51> LIKE LINE OF lt_file.
    DATA temp52 LIKE sy-tabix.
    CREATE OBJECT lo_writer TYPE zabapdoc_cl_adoc_pdf_writer EXPORTING COMPRESS = abap_false.
    CLEAR temp46.
    lv_empty = lo_writer->add_stream( dict     = `/Type /EmbeddedFile /Filter /FlateDecode`
                                            content  = temp46
                                            compress = abap_false ).
    lv_full = lo_writer->add_stream( dict     = `/Type /EmbeddedFile`
                                           content  = zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string( `hello` )
                                           compress = abap_false ).
    lt_file = zabapdoc_cl_adoc_pdf_reader=>attachments( file(
        writer  = lo_writer
        catalog = |/Names << /EmbeddedFiles << /Names [(a.txt) << /Type /Filespec /F (a.txt) /EF << /F { lv_empty } 0 R >> >> | &&
                  |(b.txt) << /Type /Filespec /F (b.txt) /EF << /F { lv_full } 0 R >> >>] >> >>| ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( lt_file ) ).
    temp48 = sy-tabix.
    READ TABLE lt_file INDEX 1 ASSIGNING <temp47>.
    sy-tabix = temp48.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `a.txt` act = <temp47>-name ).
    temp50 = sy-tabix.
    READ TABLE lt_file INDEX 1 ASSIGNING <temp49>.
    sy-tabix = temp50.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_initial( <temp49>-content ).
    temp52 = sy-tabix.
    READ TABLE lt_file INDEX 2 ASSIGNING <temp51>.
    sy-tabix = temp52.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string( `hello` )
                                        act = <temp51>-content ).
  ENDMETHOD.

  METHOD page_zero_refused.
    " pages are counted from 1: page 0 is no page to draw - it was taken,
    " and placing it divided by its width of zero
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
        DATA lx TYPE REF TO zabapdoc_cx_adoc_pdf_error.
        DATA temp17 TYPE xsdboolean.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( ).
    TRY.
        lo_pdf->import_page( content = file( )
                             page    = 0 ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_pdf_error INTO lx.
        temp17 = boolc( lx->get_text( ) CS `no page 0` ).
        cl_abap_unit_assert=>assert_true( temp17 ).
    ENDTRY.
  ENDMETHOD.

  METHOD assert_form.
    DATA lv_hex TYPE string.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_import TYPE REF TO zabapdoc_cl_adoc_pdf_reader.
    DATA temp18 TYPE xsdboolean.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = abap_false ).
    lo_import = lo_pdf->import_page( file( page ) ).
    cl_abap_unit_assert=>assert_equals( exp = width
                                        act = zabapdoc_cl_adoc_pdf_writer=>num( lo_import->width( ) )
                                        msg = page ).
    cl_abap_unit_assert=>assert_equals( exp = height
                                        act = zabapdoc_cl_adoc_pdf_writer=>num( lo_import->height( ) )
                                        msg = page ).
    lo_pdf->add_page( )->place( lo_import ).
    lv_hex = lo_pdf->render( ).
    temp18 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex(
|/Subtype /Form { form } /Resources| ) ).
    cl_abap_unit_assert=>assert_true( act = temp18
                                      msg = page ).
  ENDMETHOD.

  METHOD page_rotated.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_page TYPE REF TO zabapdoc_cl_adoc_pdf_page.
    " /Rotate turns the page clockwise when it is shown: the imported page
    " is the page as a viewer shows it, its lower left corner at 0 0. A
    " quarter turn swaps width and height
    assert_form( page   = `/MediaBox [0 0 200 100] /Rotate 90`
                 width  = `100`
                 height = `200`
                 form   = `/BBox [0 0 200 100] /Matrix [0 -1 1 0 0 200]` ).
    assert_form( page   = `/MediaBox [0 0 200 100] /Rotate 180`
                 width  = `200`
                 height = `100`
                 form   = `/BBox [0 0 200 100] /Matrix [-1 0 0 -1 200 100]` ).
    assert_form( page   = `/MediaBox [0 0 200 100] /Rotate 270`
                 width  = `100`
                 height = `200`
                 form   = `/BBox [0 0 200 100] /Matrix [0 1 -1 0 100 0]` ).
    " a box that does not start at 0 0
    assert_form( page   = `/MediaBox [10 20 210 120] /Rotate 90`
                 width  = `100`
                 height = `200`
                 form   = `/BBox [10 20 210 120] /Matrix [0 -1 1 0 -20 210]` ).
    " the turned page is placed like any other: its corner at the corner
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( ).
    lo_page = lo_pdf->add_page( ).
    lo_page->place( lo_pdf->import_page( file( `/MediaBox [10 20 210 120] /Rotate 90` ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `q 1 0 0 1 0 641.89 cm /P1 Do Q`
                                        act = lo_page->content( ) ).
  ENDMETHOD.

  METHOD page_rotation_odd.
    " a turn to the left is one to the right, a full turn none; what is
    " no multiple of 90 is no rotation of a page
    assert_form( page   = `/MediaBox [0 0 200 100] /Rotate -90`
                 width  = `100`
                 height = `200`
                 form   = `/BBox [0 0 200 100] /Matrix [0 1 -1 0 100 0]` ).
    assert_form( page   = `/MediaBox [0 0 200 100] /Rotate 450`
                 width  = `100`
                 height = `200`
                 form   = `/BBox [0 0 200 100] /Matrix [0 -1 1 0 0 200]` ).
    assert_form( page   = `/MediaBox [0 0 200 100] /Rotate 360`
                 width  = `200`
                 height = `100`
                 form   = `/BBox [0 0 200 100]` ).
    assert_form( page   = `/MediaBox [0 0 200 100] /Rotate 45`
                 width  = `200`
                 height = `100`
                 form   = `/BBox [0 0 200 100]` ).
  ENDMETHOD.

  METHOD page_cropped.
    " a viewer shows the crop box, not the media box around it: so does
    " the imported page
    assert_form( page   = `/MediaBox [0 0 200 100] /CropBox [20 10 120 60]`
                 width  = `100`
                 height = `50`
                 form   = `/BBox [20 10 120 60]` ).
    " the corners in any order, and no further than the media box
    assert_form( page   = `/MediaBox [0 0 200 100] /CropBox [300 60 20 -10]`
                 width  = `180`
                 height = `60`
                 form   = `/BBox [20 0 200 60]` ).
    " a crop box beside the page is none
    assert_form( page   = `/MediaBox [0 0 200 100] /CropBox [300 300 400 400]`
                 width  = `200`
                 height = `100`
                 form   = `/BBox [0 0 200 100]` ).
    " cropped and turned
    assert_form( page   = `/MediaBox [0 0 200 100] /CropBox [20 10 120 60] /Rotate 90`
                 width  = `50`
                 height = `100`
                 form   = `/BBox [20 10 120 60] /Matrix [0 -1 1 0 -10 120]` ).
  ENDMETHOD.

  METHOD imported.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = abap_false ).
    lo_pdf->add_page( )->place( lo_pdf->import_page( file(
        dict    = dict
        content = zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string( content ) ) ) ).
    result = lo_pdf->render( ).
  ENDMETHOD.

  METHOD content_ascii85.
    " reportlab writes every content stream deflated and then in ASCII85
    DATA temp19 TYPE xsdboolean.
    DATA temp20 TYPE xsdboolean.
    DATA temp21 TYPE xsdboolean.
    DATA temp22 TYPE xsdboolean.
    DATA temp23 TYPE xsdboolean.
    DATA temp24 TYPE xsdboolean.
        DATA lx TYPE REF TO zabapdoc_cx_adoc_pdf_error.
        DATA temp25 TYPE xsdboolean.
    temp19 = boolc( imported( dict = `/Filter [/ASCII85Decode /FlateDecode]`
content = `GapQd0MjG+US:_A1]S1O!rr~>` )
CS zabapdoc_cl_adoc_pdf_writer=>hex( |stream\n0 0 10 10 re f\n\nendstream| ) ).
    cl_abap_unit_assert=>assert_true( temp19 ).
    " a last group of two, three and four characters is one, two and
    " three bytes; white space between the characters is none of them
    temp20 = boolc( imported( dict = `/Filter /ASCII85Decode`
content = `0J54*B)~>` )
CS zabapdoc_cl_adoc_pdf_writer=>hex( |stream\n0.5 g\n\nendstream| ) ).
    cl_abap_unit_assert=>assert_true( temp20 ).
    temp21 = boolc( imported( dict = `/Filter /ASCII85Decode`
content = |0d&1n\n0d(LL \r\n+D(\n~>| )
CS zabapdoc_cl_adoc_pdf_writer=>hex( |stream\n1 1 1 rg f\n\nendstream| ) ).
    cl_abap_unit_assert=>assert_true( temp21 ).
    temp22 = boolc( imported( dict = `/Filter [/ASCII85Decode]`
content = `E?J*~>` )
CS zabapdoc_cl_adoc_pdf_writer=>hex( |stream\nq Q\n\nendstream| ) ).
    cl_abap_unit_assert=>assert_true( temp22 ).
    " whole groups only, without the end mark; z is four bytes of zero
    temp23 = boolc( imported( dict = `/Filter /A85`
content = `0d(ZI` )
CS zabapdoc_cl_adoc_pdf_writer=>hex( |stream\n1 w\n\n\nendstream| ) ).
    cl_abap_unit_assert=>assert_true( temp23 ).
    temp24 = boolc( imported( dict = `/Filter /ASCII85Decode`
content = `zE?J*c~>` )
CS |{ zabapdoc_cl_adoc_pdf_writer=>hex( |stream\n| ) }00000000{
zabapdoc_cl_adoc_pdf_writer=>hex( |q Q\n\n\nendstream| ) }| ).
    cl_abap_unit_assert=>assert_true( temp24 ).
    " what is no character of ASCII85
    TRY.
        imported( dict    = `/Filter /ASCII85Decode`
                  content = `0J5{4*B)~>` ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_pdf_error INTO lx.
        temp25 = boolc( lx->get_text( ) CS `ASCII85` ).
        cl_abap_unit_assert=>assert_true( temp25 ).
    ENDTRY.
  ENDMETHOD.

  METHOD content_ascii_hex.
    " two digits a byte, white space ignored, > the end; a last digit
    " alone has a 0 behind it
    DATA temp26 TYPE xsdboolean.
    DATA temp27 TYPE xsdboolean.
    DATA temp28 TYPE xsdboolean.
        DATA lx TYPE REF TO zabapdoc_cx_adoc_pdf_error.
        DATA temp29 TYPE xsdboolean.
    temp26 = boolc( imported( dict = `/Filter /ASCIIHexDecode`
content = |30 2e3520\n67>| )
CS zabapdoc_cl_adoc_pdf_writer=>hex( |stream\n0.5 g\n\nendstream| ) ).
    cl_abap_unit_assert=>assert_true( temp26 ).
    temp27 = boolc( imported( dict = `/Filter [/AHx]`
content = `7120512>` )
CS zabapdoc_cl_adoc_pdf_writer=>hex( |stream\nq Q \n\nendstream| ) ).
    cl_abap_unit_assert=>assert_true( temp27 ).
    " deflated, then in hex
    temp28 = boolc( imported( dict = `/Filter [/ASCIIHexDecode /FlateDecode]`
content = `789C335030503004C2A25400099D021A>` )
CS zabapdoc_cl_adoc_pdf_writer=>hex( |stream\n0 0 1 1 re\n\nendstream| ) ).
    cl_abap_unit_assert=>assert_true( temp28 ).
    TRY.
        imported( dict    = `/Filter /ASCIIHexDecode`
                  content = `30 2G>` ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_pdf_error INTO lx.
        temp29 = boolc( lx->get_text( ) CS `ASCIIHex` ).
        cl_abap_unit_assert=>assert_true( temp29 ).
    ENDTRY.
  ENDMETHOD.

  METHOD content_filter_unknown.
        DATA lx TYPE REF TO zabapdoc_cx_adoc_pdf_error.
        DATA temp30 TYPE xsdboolean.
    " a filter that is not read is named
    TRY.
        imported( dict    = `/Filter [/ASCII85Decode /LZWDecode]`
                  content = `E?J*~>` ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_pdf_error INTO lx.
        temp30 = boolc( lx->get_text( ) CS `/LZWDecode` ).
        cl_abap_unit_assert=>assert_true( temp30 ).
    ENDTRY.
  ENDMETHOD.

  METHOD content_filter_spelling.
    " names need no blank between them, and a line may end there
    DATA lv_expected TYPE string.
    DATA temp31 TYPE xsdboolean.
    DATA temp32 TYPE xsdboolean.
    DATA lv_hex TYPE string.
    DATA lo_writer TYPE REF TO zabapdoc_cl_adoc_pdf_writer.
    DATA lv_filter TYPE i.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA temp33 TYPE xsdboolean.
    lv_expected = zabapdoc_cl_adoc_pdf_writer=>hex( |stream\n0 0 10 10 re f\n\nendstream| ).
    temp31 = boolc( imported( dict = `/Filter[/ASCII85Decode/FlateDecode]`
content = `GapQd0MjG+US:_A1]S1O!rr~>` ) CS lv_expected ).
    cl_abap_unit_assert=>assert_true( temp31 ).
    temp32 = boolc( imported( dict = |/Filter [\n/ASCII85Decode\n/FlateDecode\n]|
content = `GapQd0MjG+US:_A1]S1O!rr~>` ) CS lv_expected ).
    cl_abap_unit_assert=>assert_true( temp32 ).
    " the filter in an object of its own
    CREATE OBJECT lo_writer TYPE zabapdoc_cl_adoc_pdf_writer EXPORTING COMPRESS = abap_false.
    lv_filter = lo_writer->add_object( `[/ASCII85Decode /FlateDecode]` ).
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = abap_false ).
    lo_pdf->add_page( )->place( lo_pdf->import_page( file(
        writer  = lo_writer
        dict    = |/Filter { lv_filter } 0 R|
        content = zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string( `GapQd0MjG+US:_A1]S1O!rr~>` ) ) ) ).
    lv_hex = lo_pdf->render( ).
    temp33 = boolc( lv_hex CS lv_expected ).
    cl_abap_unit_assert=>assert_true( temp33 ).
  ENDMETHOD.

  METHOD content_predictor.
    " two rows of four bytes, the second the difference to the first (Up),
    " deflated and in hex: the parameters stand behind the null of the
    " filter that has none
    DATA lv_rows TYPE xstring.
    DATA lv_packed TYPE string.
    DATA temp34 TYPE xsdboolean.
    lv_rows = zabapdoc_cl_adoc_pdf_writer=>hex( `0 g ` ).
    lv_rows = |00{ lv_rows }0200000000|.
    lv_packed = zabapdoc_cl_adoc_pdf_context=>zlib_compress( lv_rows ).
    temp34 = boolc( imported( dict = `/Filter [/AHx /Fl] /DecodeParms [null << /Predictor 15 /Columns 4 >>]`
content = |{ lv_packed }>| )
CS zabapdoc_cl_adoc_pdf_writer=>hex( |stream\n0 g 0 g \n\nendstream| ) ).
    cl_abap_unit_assert=>assert_true( temp34 ).
  ENDMETHOD.

  METHOD page_without_size.
    " placing it divided by its width of zero
    assert_form( page   = `/MediaBox [0 0 0 0]`
                 width  = `612`
                 height = `792`
                 form   = `/BBox [0 0 612 792]` ).
  ENDMETHOD.

  METHOD stream_in_a_name.
    " the letters of the keyword in the name of a font and in a text: the
    " objects are dictionaries all the same, copied to their end
    DATA lv_hex TYPE string.
    DATA lo_writer TYPE REF TO zabapdoc_cl_adoc_pdf_writer.
    DATA lv_font TYPE i.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA temp35 TYPE xsdboolean.
    CREATE OBJECT lo_writer TYPE zabapdoc_cl_adoc_pdf_writer EXPORTING COMPRESS = abap_false.
    lv_font = lo_writer->add_object(
        `<< /Type /Font /Subtype /Type1 /BaseFont /BitstreamVeraSans /Note (stream one) /Encoding /WinAnsiEncoding >>` ).
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = abap_false ).
    lo_pdf->add_page( )->place( lo_pdf->import_page( file(
        writer = lo_writer
        page   = |/MediaBox [0 0 200 100] /Resources << /Font << /F1 { lv_font } 0 R >> >>| ) ) ).
    lv_hex = lo_pdf->render( ).
    temp35 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex(
|/BaseFont /BitstreamVeraSans /Note (stream one) /Encoding /WinAnsiEncoding >>\n\nendobj| ) ).
    cl_abap_unit_assert=>assert_true( temp35 ).
  ENDMETHOD.

  METHOD tokens_cut_off.
    " a text that ends behind its backslash
    DATA lt_token TYPE zabapdoc_cl_adoc_pdf_reader=>ty_t_token.
    FIELD-SYMBOLS <temp53> LIKE LINE OF lt_token.
    DATA temp54 LIKE sy-tabix.
    lt_token = zabapdoc_cl_adoc_pdf_reader=>tokens( `/T (ab\` ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( lt_token ) ).
    temp54 = sy-tabix.
    READ TABLE lt_token INDEX 2 ASSIGNING <temp53>.
    sy-tabix = temp54.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `(ab\` act = <temp53>-text ).
  ENDMETHOD.

  METHOD hybrid_file.
    " the table for old readers calls the compressed object 4 free, the
    " stream of /XRefStm says that it is the first one in object 5
    DATA lv_hex  TYPE string.
    DATA lv_x    TYPE xstring.
    TYPES temp9 TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
DATA lt_off  TYPE temp9.
    DATA lv_file TYPE string.
    DATA temp11 TYPE string_table.
    DATA temp1 LIKE LINE OF temp11.
    DATA temp2 LIKE LINE OF temp11.
    DATA temp3 LIKE LINE OF temp11.
    DATA temp4 LIKE LINE OF temp11.
    DATA temp5 LIKE LINE OF temp11.
    DATA temp55 LIKE temp11.
    DATA lv_part LIKE LINE OF temp55.
      DATA temp56 LIKE LINE OF lt_off.
    DATA lv_xref TYPE i.
    FIELD-SYMBOLS <temp57> LIKE LINE OF lt_off.
    DATA temp58 LIKE sy-tabix.
    FIELD-SYMBOLS <temp13> LIKE LINE OF lt_off.
    DATA temp14 LIKE sy-tabix.
    FIELD-SYMBOLS <temp6> LIKE LINE OF lt_off.
    DATA temp7 LIKE sy-tabix.
    FIELD-SYMBOLS <temp1> LIKE LINE OF lt_off.
    DATA temp6 LIKE sy-tabix.
    FIELD-SYMBOLS <temp2> LIKE LINE OF lt_off.
    DATA temp8 LIKE sy-tabix.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA temp36 TYPE xsdboolean.

    lv_hex = zabapdoc_cl_adoc_pdf_writer=>hex( |%PDF-1.5\n| ).
    CLEAR temp11.
    temp1 = |1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n|.
    INSERT temp1 INTO TABLE temp11.
    temp2 = |2 0 obj\n<< /Type /Pages /Kids [3 0 R] /Count 1 /MediaBox [0 0 200 100] >>\nendobj\n|.
    INSERT temp2 INTO TABLE temp11.
    temp3 = |3 0 obj\n<< /Type /Page /Parent 2 0 R /Resources << /Font << /F1 4 0 R >> >> >>\nendobj\n|.
    INSERT temp3 INTO TABLE temp11.
    temp4 = |5 0 obj\n<< /Type /ObjStm /N 1 /First 4 /Length 41 >>\nstream\n4 0 << /Type /Font /BaseFont /Courier >>\nendstream\nendobj\n|.
    INSERT temp4 INTO TABLE temp11.
    temp5 = |6 0 obj\n<< /Type /XRef /Size 7 /Index [4 1] /W [1 2 1] /Length 4 >>\nstream\n|.
    INSERT temp5 INTO TABLE temp11.
    temp55 = temp11.
    LOOP AT temp55 INTO lv_part.
      temp56 = strlen( lv_hex ) DIV 2.
      INSERT temp56 INTO TABLE lt_off.
      lv_hex = lv_hex && zabapdoc_cl_adoc_pdf_writer=>hex( lv_part ).
    ENDLOOP.
    lv_hex = |{ lv_hex }02000500{ zabapdoc_cl_adoc_pdf_writer=>hex( |\nendstream\nendobj\n| ) }|.
    lv_xref = strlen( lv_hex ) DIV 2.
    temp58 = sy-tabix.
    READ TABLE lt_off INDEX 1 ASSIGNING <temp57>.
    sy-tabix = temp58.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp14 = sy-tabix.
    READ TABLE lt_off INDEX 2 ASSIGNING <temp13>.
    sy-tabix = temp14.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp7 = sy-tabix.
    READ TABLE lt_off INDEX 3 ASSIGNING <temp6>.
    sy-tabix = temp7.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp6 = sy-tabix.
    READ TABLE lt_off INDEX 4 ASSIGNING <temp1>.
    sy-tabix = temp6.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp8 = sy-tabix.
    READ TABLE lt_off INDEX 5 ASSIGNING <temp2>.
    sy-tabix = temp8.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_hex = lv_hex && zabapdoc_cl_adoc_pdf_writer=>hex(
        |xref\n0 6\n0000000004 65535 f \n{ <temp57> WIDTH = 10 ALIGN = RIGHT PAD = '0' } 00000 n \n| &&
        |{ <temp13> WIDTH = 10 ALIGN = RIGHT PAD = '0' } 00000 n \n{ <temp6> WIDTH = 10 ALIGN = RIGHT PAD = '0' } 00000 n \n| &&
        |0000000000 00000 f \n{ <temp1> WIDTH = 10 ALIGN = RIGHT PAD = '0' } 00000 n \n| &&
        |trailer\n<< /Size 7 /Root 1 0 R /XRefStm { <temp2> } >>\nstartxref\n{ lv_xref }\n%%EOF\n| ).
    lv_x = lv_hex.

    lo_pdf = zabapdoc_cl_adoc_pdf=>create( compress = abap_false ).
    lo_pdf->add_page( )->place( lo_pdf->import_page( lv_x ) ).
    lv_file = lo_pdf->render( ).
    temp36 = boolc( lv_file CS zabapdoc_cl_adoc_pdf_writer=>hex( `/BaseFont /Courier` ) ).
    cl_abap_unit_assert=>assert_true( temp36 ).
  ENDMETHOD.

  METHOD sections_in_a_circle.
    " two cross-reference sections, each the one before the other: read
    " once each, not for ever
    DATA lv_text TYPE string.
    DATA lv_pages TYPE i.
    DATA lv_page TYPE i.
    DATA lv_first TYPE i.
    DATA lv_section TYPE string.
    DATA lv_second TYPE i.
    DATA lo_page TYPE REF TO zabapdoc_cl_adoc_pdf_reader.
    lv_text = |%PDF-1.4\n1 0 obj\n<< /Type /Catalog /Pages 2 0 R >>\nendobj\n|.
    lv_pages = strlen( lv_text ).
    lv_text = |{ lv_text }2 0 obj\n<< /Type /Pages /Kids [3 0 R] /Count 1 >>\nendobj\n|.
    lv_page = strlen( lv_text ).
    lv_text = |{ lv_text }3 0 obj\n<< /Type /Page /Parent 2 0 R /MediaBox [0 0 200 100] >>\nendobj\n|.
    lv_first = strlen( lv_text ).
    " both sections have the same length, so the second starts where the
    " text ends with the first one
    lv_section = |xref\n1 3\n0000000009 00000 n \n{ lv_pages WIDTH = 10 ALIGN = RIGHT PAD = '0' } 00000 n \n| &&
                       |{ lv_page WIDTH = 10 ALIGN = RIGHT PAD = '0' } 00000 n \ntrailer\n<< /Size 4 /Root 1 0 R /Prev |.
    lv_second = lv_first + strlen( |{ lv_section }{ lv_first } >>\nstartxref\n0\n%%EOF\n| ).
    lv_text = |{ lv_text }{ lv_section }{ lv_second } >>\nstartxref\n0\n%%EOF\n| &&
              |{ lv_section }{ lv_first } >>\nstartxref\n{ lv_second }\n%%EOF\n|.
    CREATE OBJECT lo_page TYPE zabapdoc_cl_adoc_pdf_reader EXPORTING CONTENT = zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string( lv_text ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lo_page->page_count( ) ).
  ENDMETHOD.

ENDCLASS.
