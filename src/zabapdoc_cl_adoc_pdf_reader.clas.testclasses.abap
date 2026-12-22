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
    DATA temp1 TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_element.
    DATA temp2 LIKE LINE OF temp1.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA temp8 TYPE xsdboolean.
    DATA temp9 TYPE xsdboolean.
    DATA temp10 TYPE xsdboolean.
    ls_form = zabapdoc_cl_adoc_pdf_form=>new_form( ).
    ls_form-background = file_classic( ).
    ls_form-background_first = file_objstm( ).
    CLEAR temp1.
    CLEAR temp2.
    temp2-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp2-text = `one`.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-type = zabapdoc_cl_adoc_pdf_form=>cs_type-page_break.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    temp2-text = `two`.
    INSERT temp2 INTO TABLE temp1.
    CLEAR temp2.
    temp2-type = zabapdoc_cl_adoc_pdf_form=>cs_type-page_break.
    INSERT temp2 INTO TABLE temp1.
    ls_form-t_element = temp1.
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ls_form ).
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lo_pdf->page_count( ) ).
    temp8 = boolc( lo_pdf->page( 1 )->content( ) CP `q * cm /P2 Do Q*` ).
    cl_abap_unit_assert=>assert_true( temp8 ).
    temp9 = boolc( lo_pdf->page( 2 )->content( ) CP `q * cm /P1 Do Q*` ).
    cl_abap_unit_assert=>assert_true( temp9 ).
    temp10 = boolc( lo_pdf->page( 3 )->content( ) CP `q * cm /P1 Do Q*` ).
    cl_abap_unit_assert=>assert_true( temp10 ).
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

    " a blank page with three files, written by pikepdf 10.18 (qpdf) with
    " an object stream and a cross-reference stream: a name tree with two
    " leaves below /Kids - Gruesse.txt (Supplement, /UF and /Desc in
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
    lv_hex = `255044462D312E350A25BFF7A2FE0A312030206F626A0A3C3C202F54797065202F4F626A53746D202F4C656E677468203335` &&
             `39202F46696C746572202F466C6174654465636F6465202F4E2038202F4669727374203436203E3E0A73747265616D0A789C` &&
             `7592CB6E83301045F7FD8A59269B608C3120A1446912BAE843116D574D170E3829122F05A74AFFBEB6898148414260CDDCB9` &&
             `67663006040ED8360202B64BC0054C2850707C1F3C203E051FDCC0870068401FC210AC65045F5280209602F5FE06EB8D15BC` &&
             `0195DD147B9EA63C8DB2FC1A79CED24656F85A1B5C2BE673F5585B76942A4707AD8FBF9A83B56282E5D551A6356D559D4B01` &&
             `7667430CB255B7069DB614BC140DC869B4E32B4F33F6585D649D8A6084640AA9EA2D3B49A521C7BCA9CEA7A46D58F5D59B1B` &&
             `EF6514F39C89AC2A9B9FAC06EBFD5CD7392F9489B5E64D022171A84D290F3062485A6C223D7D2477DB423EBBA3224430793A` &&
             `2D167C262E626A807A69354FB438249E870F497AA02EE61EF17C8FCCC7BA59CBA50D91B847E221723FBB14F97D9CC98DCDAB` &&
             `173464383DC3193212D84DECDD749634BF23A41BC595F7921599503FF8EED87783DDBD1B2972BBBB764B30939AEFC0C78468` &&
             `5FFA0FD5B7D1670A656E6473747265616D0A656E646F626A0A31302030206F626A0A3C3C202F4C656E6774682030202F4669` &&
             `6C746572202F466C6174654465636F6465203E3E0A73747265616D0A0A656E6473747265616D0A656E646F626A0A31312030` &&
             `206F626A0A3C3C202F46696C746572202F466C6174654465636F6465202F506172616D73203C3C202F53697A65203134203E` &&
             `3E202F53756274797065202F74657874233266706C61696E202F54797065202F456D62656464656446696C65202F4C656E67` &&
             `7468203232203E3E0A73747265616D0A789CF348CDC9C957D028CF2FCA49D1E4020024D604980A656E6473747265616D0A65` &&
             `6E646F626A0A31322030206F626A0A3C3C202F46696C746572202F466C6174654465636F6465202F506172616D73203C3C20` &&
             `2F53697A65203235203E3E202F53756274797065202F74657874233266786D6C202F54797065202F456D6265646465644669` &&
             `6C65202F4C656E677468203333203E3E0A73747265616D0A789CB3B1AFC8CD51284B2D2ACECCCFB35532D43350B2B7B349D2` &&
             `B703006B76078B0A656E6473747265616D0A656E646F626A0A31332030206F626A0A3C3C202F46696C746572202F466C6174` &&
             `654465636F6465202F506172616D73203C3C202F53697A652036203E3E202F53756274797065202F74657874233266637376` &&
             `202F54797065202F456D62656464656446696C65202F4C656E677468203134203E3E0A73747265616D0A789C33B436B236E6` &&
             `0200043C01170A656E6473747265616D0A656E646F626A0A31342030206F626A0A3C3C202F54797065202F58526566202F4C` &&
             `656E677468203434202F46696C746572202F466C6174654465636F6465202F4465636F64655061726D73203C3C202F436F6C` &&
             `756D6E732034202F507265646963746F72203132203E3E202F57205B203120322031205D202F526F6F74203220302052202F` &&
             `53697A65203135202F4944205B3C33313431353932363533353839373933323338343632363433333833323739353E3C3331` &&
             `3431353932363533353839373933323338343632363433333833323739353E5D203E3E0A73747265616D0A789C6362000226` &&
             `46067E10F1898109C8632440FC67BCF5938981D11DA4780190605C0922A6320000966D06240A656E6473747265616D0A656E` &&
             `646F626A0A7374617274787265660A313032340A2525454F460A`.
    result = lv_hex.
  ENDMETHOD.

  METHOD xml.
    result = zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string(
        |<?xml version="1.0" encoding="UTF-8"?>\n<rsm:CrossIndustryInvoice xmlns:rsm="urn:un:unece:uncefact:data:| &&
        |standard:CrossIndustryInvoice:100"><rsm:ExchangedDocument><ram:ID>90004711</ram:ID></rsm:ExchangedDocument>| &&
        |<ram:Name>Gr{ zabapdoc_cl_adoc_pdf_font_std=>char( 252 ) }ner &amp; Example AG</ram:Name>| &&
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
    lo_pdf->attach( name         = |Lieferschein { zabapdoc_cl_adoc_pdf_font_std=>char( 8470 ) } 4711.txt|
                    content      = zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string( `ACME GmbH` )
                    mime         = `text/plain`
                    description  = |Gr{ zabapdoc_cl_adoc_pdf_font_std=>char( 252 ) }{ zabapdoc_cl_adoc_pdf_font_std=>char( 223 ) }e|
                    relationship = `Supplement` ).
    result = lo_pdf->render( ).
  ENDMETHOD.

  METHOD invoice_read_back.
    DATA lt_attachment TYPE zabapdoc_cl_adoc_pdf_reader=>ty_t_attachment.
    DATA ls_invoice LIKE LINE OF lt_attachment.
    FIELD-SYMBOLS <temp1> LIKE LINE OF lt_attachment.
    DATA temp2 LIKE sy-tabix.
    DATA ls_note LIKE LINE OF lt_attachment.
    FIELD-SYMBOLS <temp3> LIKE LINE OF lt_attachment.
    DATA temp4 LIKE sy-tabix.
    DATA lt_plain TYPE zabapdoc_cl_adoc_pdf_reader=>ty_t_attachment.
    lt_attachment = zabapdoc_cl_adoc_pdf_reader=>attachments( document( abap_true ) ).
    " in the order of the name tree, each once although /AF has both
    cl_abap_unit_assert=>assert_equals( exp = 2
                                        act = lines( lt_attachment ) ).
    temp2 = sy-tabix.
    READ TABLE lt_attachment INDEX 2 ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_invoice = <temp1>.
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
    temp4 = sy-tabix.
    READ TABLE lt_attachment INDEX 1 ASSIGNING <temp3>.
    sy-tabix = temp4.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_note = <temp3>.
    cl_abap_unit_assert=>assert_equals( exp = |Lieferschein { zabapdoc_cl_adoc_pdf_font_std=>char( 8470 ) } 4711.txt|
                                        act = ls_note-name ).
    cl_abap_unit_assert=>assert_equals( exp = |Gr{ zabapdoc_cl_adoc_pdf_font_std=>char( 252 ) }{ zabapdoc_cl_adoc_pdf_font_std=>char( 223 ) }e|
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
    FIELD-SYMBOLS <temp3> LIKE LINE OF lt_attachment.
    DATA temp4 LIKE sy-tabix.
    FIELD-SYMBOLS <temp5> LIKE LINE OF lt_attachment.
    DATA temp6 LIKE sy-tabix.
    FIELD-SYMBOLS <temp7> LIKE LINE OF lt_attachment.
    DATA temp8 LIKE sy-tabix.
    FIELD-SYMBOLS <temp9> LIKE LINE OF lt_attachment.
    DATA temp10 LIKE sy-tabix.
    FIELD-SYMBOLS <temp11> LIKE LINE OF lt_attachment.
    DATA temp12 LIKE sy-tabix.
    FIELD-SYMBOLS <temp13> LIKE LINE OF lt_attachment.
    DATA temp14 LIKE sy-tabix.
    FIELD-SYMBOLS <temp15> LIKE LINE OF lt_attachment.
    DATA temp16 LIKE sy-tabix.
    FIELD-SYMBOLS <temp17> LIKE LINE OF lt_attachment.
    DATA temp18 LIKE sy-tabix.
    FIELD-SYMBOLS <temp19> LIKE LINE OF lt_attachment.
    DATA temp20 LIKE sy-tabix.
    FIELD-SYMBOLS <temp21> LIKE LINE OF lt_attachment.
    DATA temp22 LIKE sy-tabix.
    FIELD-SYMBOLS <temp23> LIKE LINE OF lt_attachment.
    DATA temp24 LIKE sy-tabix.
    FIELD-SYMBOLS <temp25> LIKE LINE OF lt_attachment.
    DATA temp26 LIKE sy-tabix.
    lt_attachment = zabapdoc_cl_adoc_pdf_reader=>attachments( file_objstm( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 3
                                        act = lines( lt_attachment ) ).
    " below /Kids, the first leaf: names and description in PDFDocEncoding
    temp4 = sy-tabix.
    READ TABLE lt_attachment INDEX 1 ASSIGNING <temp3>.
    sy-tabix = temp4.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = |Gr{ zabapdoc_cl_adoc_pdf_font_std=>char( 252 ) }{ zabapdoc_cl_adoc_pdf_font_std=>char( 223 ) }e.txt|
                                        act = <temp3>-name ).
    temp6 = sy-tabix.
    READ TABLE lt_attachment INDEX 1 ASSIGNING <temp5>.
    sy-tabix = temp6.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = |Caf{ zabapdoc_cl_adoc_pdf_font_std=>char( 233 ) } { zabapdoc_cl_adoc_pdf_font_std=>char( 8364 ) }|
                                        act = <temp5>-description ).
    temp8 = sy-tabix.
    READ TABLE lt_attachment INDEX 1 ASSIGNING <temp7>.
    sy-tabix = temp8.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Supplement`
                                        act = <temp7>-relationship ).
    temp10 = sy-tabix.
    READ TABLE lt_attachment INDEX 1 ASSIGNING <temp9>.
    sy-tabix = temp10.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `text/plain`
                                        act = <temp9>-mime ).
    temp12 = sy-tabix.
    READ TABLE lt_attachment INDEX 1 ASSIGNING <temp11>.
    sy-tabix = temp12.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string( |Hello (world)\n| )
                                        act = <temp11>-content ).
    " the second leaf, in /AF as well
    temp14 = sy-tabix.
    READ TABLE lt_attachment INDEX 2 ASSIGNING <temp13>.
    sy-tabix = temp14.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `b.xml`
                                        act = <temp13>-name ).
    temp16 = sy-tabix.
    READ TABLE lt_attachment INDEX 2 ASSIGNING <temp15>.
    sy-tabix = temp16.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Data`
                                        act = <temp15>-relationship ).
    temp18 = sy-tabix.
    READ TABLE lt_attachment INDEX 2 ASSIGNING <temp17>.
    sy-tabix = temp18.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string( `<?xml version="1.0"?><b/>` )
                                        act = <temp17>-content ).
    " in /AF only: a literal string with escaped brackets
    temp20 = sy-tabix.
    READ TABLE lt_attachment INDEX 3 ASSIGNING <temp19>.
    sy-tabix = temp20.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `c (1).csv`
                                        act = <temp19>-name ).
    temp22 = sy-tabix.
    READ TABLE lt_attachment INDEX 3 ASSIGNING <temp21>.
    sy-tabix = temp22.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Source`
                                        act = <temp21>-relationship ).
    temp24 = sy-tabix.
    READ TABLE lt_attachment INDEX 3 ASSIGNING <temp23>.
    sy-tabix = temp24.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `text/csv`
                                        act = <temp23>-mime ).
    temp26 = sy-tabix.
    READ TABLE lt_attachment INDEX 3 ASSIGNING <temp25>.
    sy-tabix = temp26.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string( |1;2;3\n| )
                                        act = <temp25>-content ).
  ENDMETHOD.

  METHOD no_attachments.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lv_pdf TYPE xstring.
    DATA lo_reader TYPE REF TO zabapdoc_cl_adoc_pdf_reader.
        DATA temp27 TYPE REF TO zabapdoc_cl_adoc_pdf_writer.
        DATA lx TYPE REF TO zabapdoc_cx_adoc_pdf_error.
        DATA temp11 TYPE xsdboolean.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( ).
    lo_pdf->add_page( )->set_font( lo_pdf->font( ) )->text( x   = 10
                                                          y   = 10
                                                          val = `No files` ).
    lv_pdf = lo_pdf->render( ).
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_pdf_reader=>attachments( lv_pdf ) ).
    " a reader of no page reads the file and has nothing to write
    CREATE OBJECT lo_reader TYPE zabapdoc_cl_adoc_pdf_reader EXPORTING content = lv_pdf page = 0.
    TRY.
        CREATE OBJECT temp27 TYPE zabapdoc_cl_adoc_pdf_writer.
        lo_reader->write( temp27 ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_pdf_error INTO lx.
        temp11 = boolc( lx->get_text( ) CS `no page` ).
        cl_abap_unit_assert=>assert_true( temp11 ).
    ENDTRY.
  ENDMETHOD.

  METHOD damage.
    DATA lv_hex TYPE string.
    DATA lv_from TYPE string.
    DATA temp12 TYPE xsdboolean.
    lv_hex = content.
    lv_from = zabapdoc_cl_adoc_pdf_writer=>hex( from ).
    temp12 = boolc( lv_hex CS lv_from ).
    cl_abap_unit_assert=>assert_true( temp12 ).
    result = replace( val  = lv_hex
                      sub  = lv_from
                      with = zabapdoc_cl_adoc_pdf_writer=>hex( to ) ).
  ENDMETHOD.

  METHOD assert_refused.
        DATA lx TYPE REF TO zabapdoc_cx_adoc_pdf_error.
        DATA temp13 TYPE xsdboolean.
    TRY.
        zabapdoc_cl_adoc_pdf_reader=>attachments( content ).
        cl_abap_unit_assert=>fail( |not refused: { text }| ).
      CATCH zabapdoc_cx_adoc_pdf_error INTO lx.
        temp13 = boolc( lx->get_text( ) CS text ).
        cl_abap_unit_assert=>assert_true( act = temp13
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
