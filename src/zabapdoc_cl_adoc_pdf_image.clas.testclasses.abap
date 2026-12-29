CLASS ltcl_image DEFINITION DEFERRED.
CLASS zabapdoc_cl_adoc_pdf_image DEFINITION LOCAL FRIENDS ltcl_image.

CLASS ltcl_image DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    METHODS jpeg_size               FOR TESTING.
    METHODS jpeg_write              FOR TESTING.
    METHODS jpeg_gray               FOR TESTING.
    METHODS png_size                FOR TESTING.
    METHODS png_rgb_write           FOR TESTING.
    METHODS png_palette_write       FOR TESTING.
    METHODS png_palette_transparent FOR TESTING.
    METHODS png_gray_key            FOR TESTING.
    METHODS png_rgb_key             FOR TESTING.
    METHODS png_alpha_split         FOR TESTING.
    METHODS png_alpha_split_16      FOR TESTING.
    METHODS png_alpha_write         FOR TESTING.
    METHODS png_interlaced          FOR TESTING.
    METHODS png_without_data        FOR TESTING.
    METHODS not_an_image            FOR TESTING.
    METHODS truncated               FOR TESTING.
    METHODS png_sizes_out_of_range  FOR TESTING.

    " tiny files made for this test. JPEG: 4 x 3 RGB and 5 x 2 grey. PNG,
    " every row with filter 0: 2 x 2 RGB in two IDAT chunks, 2 x 2 RGBA,
    " 2 x 1 grey with alpha in 16 bit, 2 x 2 palette of four colours with
    " the second one transparent, 2 x 1 grey and 1 x 1 RGB with a colour
    " key, 1 x 1 interlaced
    METHODS image_jpeg
      RETURNING
        VALUE(result) TYPE xstring.
    METHODS image_jpeggray
      RETURNING
        VALUE(result) TYPE xstring.
    METHODS image_rgb
      RETURNING
        VALUE(result) TYPE xstring.
    METHODS image_rgba
      RETURNING
        VALUE(result) TYPE xstring.
    METHODS image_ga16
      RETURNING
        VALUE(result) TYPE xstring.
    METHODS image_pal
      RETURNING
        VALUE(result) TYPE xstring.
    METHODS image_gray
      RETURNING
        VALUE(result) TYPE xstring.
    METHODS image_rgbkey
      RETURNING
        VALUE(result) TYPE xstring.
    METHODS image_inter
      RETURNING
        VALUE(result) TYPE xstring.

    METHODS image
      IMPORTING
        content       TYPE xstring
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_pdf_image.

    METHODS rendered
      IMPORTING
        content       TYPE xstring
      RETURNING
        VALUE(result) TYPE string.

    METHODS has_gzip
      RETURNING
        VALUE(result) TYPE abap_bool.

ENDCLASS.

CLASS ltcl_image IMPLEMENTATION.

  METHOD image_jpeg.

    DATA lv_hex TYPE string.

    lv_hex = `FFD8FFE000104A46494600010100000100010000FFDB0043001B12141714111B1716171E1C1B2028422B28252528513A3D30` &&
             `42605565645F555D5B6A7899816A7190735B5D85B586909EA3ABADAB6780BCC9BAA6C799A8ABA4FFDB0043011C1E1E282328` &&
             `4E2B2B4EA46E5D6EA4A4A4A4A4A4A4A4A4A4A4A4A4A4A4A4A4A4A4A4A4A4A4A4A4A4A4A4A4A4A4A4A4A4A4A4A4A4A4A4A4A4` &&
             `A4A4A4A4A4A4A4A4FFC00011080003000403012200021101031101FFC4001500010100000000000000000000000000000004` &&
             `FFC40014100100000000000000000000000000000000FFC4001501010100000000000000000000000000000405FFC4001411` &&
             `0100000000000000000000000000000000FFDA000C03010002110311003F008401D61FFFD9`.
    result = lv_hex.

  ENDMETHOD.

  METHOD image_jpeggray.

    DATA lv_hex TYPE string.

    lv_hex = `FFD8FFE000104A46494600010100000100010000FFDB0043001B12141714111B1716171E1C1B2028422B28252528513A3D30` &&
             `42605565645F555D5B6A7899816A7190735B5D85B586909EA3ABADAB6780BCC9BAA6C799A8ABA4FFC0000B08000200050101` &&
             `1100FFC40014000100000000000000000000000000000004FFC40014100100000000000000000000000000000000FFDA0008` &&
             `010100003F0023FFD9`.
    result = lv_hex.

  ENDMETHOD.

  METHOD image_rgb.

    DATA lv_hex TYPE string.

    lv_hex = `89504E470D0A1A0A0000000D4948445200000002000000020802000000FDD49A73000000054944415478DA63F8CF51E86AD7` &&
             `0000000D49444154C0C000C20CFF8100001FEE05FB61FE8DCC0000000049454E44AE426082`.
    result = lv_hex.

  ENDMETHOD.

  METHOD image_rgba.

    DATA lv_hex TYPE string.

    lv_hex = `89504E470D0A1A0A0000000D494844520000000200000002080600000072B60D24000000164944415478DA63F8CFC0F01F08` &&
             `1B1840B480828103003721051D77F1B9990000000049454E44AE426082`.
    result = lv_hex.

  ENDMETHOD.

  METHOD image_ga16.

    DATA lv_hex TYPE string.

    lv_hex = `89504E470D0A1A0A0000000D49484452000000020000000110040000000EBB6B42000000114944415478DA631032F9FF7FF5` &&
             `59860600128D043D81E0DE150000000049454E44AE426082`.
    result = lv_hex.

  ENDMETHOD.

  METHOD image_pal.

    DATA lv_hex TYPE string.

    lv_hex = `89504E470D0A1A0A0000000D49484452000000020000000202030000000FD8E5B70000000C504C5445FF000000FF000000FF` &&
             `FFFF00D6028F7B0000000274524E53FF00E5B7304A0000000C4944415478DA639060D8000000FC00C963EE414E0000000049` &&
             `454E44AE426082`.
    result = lv_hex.

  ENDMETHOD.

  METHOD image_gray.

    DATA lv_hex TYPE string.

    lv_hex = `89504E470D0A1A0A0000000D4948445200000002000000010800000000D14920560000000274524E5300C8E32C87BA000000` &&
             `0B4944415478DA636038010000CB00C9FA6CB48B0000000049454E44AE426082`.
    result = lv_hex.

  ENDMETHOD.

  METHOD image_rgbkey.

    DATA lv_hex TYPE string.

    lv_hex = `89504E470D0A1A0A0000000D4948445200000001000000010802000000907753DE0000000674524E53000100020003C94BAB` &&
             `F50000000C4944415478DA636064620600000E0007E99237D40000000049454E44AE426082`.
    result = lv_hex.

  ENDMETHOD.

  METHOD image_inter.

    DATA lv_hex TYPE string.

    lv_hex = `89504E470D0A1A0A0000000D4948445200000001000000010802000001E77063480000000C4944415478DA63606462060000` &&
             `0E0007E99237D40000000049454E44AE426082`.
    result = lv_hex.

  ENDMETHOD.

  METHOD image.
    CREATE OBJECT result EXPORTING content = content resource = `I1`.
  ENDMETHOD.

  METHOD rendered.
    DATA lo_writer TYPE REF TO zabapdoc_cl_adoc_pdf_writer.
    CREATE OBJECT lo_writer TYPE zabapdoc_cl_adoc_pdf_writer EXPORTING COMPRESS = abap_false.
    result = lo_writer->render( image( content )->write( lo_writer ) ).
  ENDMETHOD.

  METHOD has_gzip.
        DATA temp1 TYPE xstring.
    TRY.
        temp1 = `00`.
        zabapdoc_cl_adoc_pdf_context=>gzip_compress( temp1 ).
        result = abap_true.
      CATCH cx_root.
        result = abap_false.
    ENDTRY.
  ENDMETHOD.

  METHOD jpeg_size.
    DATA lo_image TYPE REF TO zabapdoc_cl_adoc_pdf_image.
    lo_image = image( image_jpeg( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `JPEG` act = lo_image->format( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 4 act = lo_image->width( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lo_image->height( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `I1` act = lo_image->resource( ) ).
  ENDMETHOD.

  METHOD jpeg_write.
    DATA lv_hex TYPE string.
    DATA lv_expect TYPE string.
    DATA temp1 TYPE xsdboolean.
    DATA lv_file TYPE string.
    DATA temp2 TYPE xsdboolean.
    lv_hex = rendered( image_jpeg( ) ).
    lv_expect = zabapdoc_cl_adoc_pdf_writer=>hex(
        `<< /Type /XObject /Subtype /Image /Width 4 /Height 3 /ColorSpace /DeviceRGB ` &&
        |/BitsPerComponent 8 /Filter /DCTDecode /Length 287 >>\nstream\n| ).
    temp1 = boolc( lv_hex CS lv_expect ).
    cl_abap_unit_assert=>assert_true( temp1 ).
    " the file goes in as it is
    lv_file = image_jpeg( ).
    temp2 = boolc( lv_hex CS lv_file ).
    cl_abap_unit_assert=>assert_true( temp2 ).
  ENDMETHOD.

  METHOD jpeg_gray.
    DATA lo_image TYPE REF TO zabapdoc_cl_adoc_pdf_image.
    DATA lv_hex TYPE string.
    DATA lv_expect TYPE string.
    DATA temp3 TYPE xsdboolean.
    lo_image = image( image_jpeggray( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 5 act = lo_image->width( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lo_image->height( ) ).
    lv_hex = rendered( image_jpeggray( ) ).
    lv_expect = zabapdoc_cl_adoc_pdf_writer=>hex( `/ColorSpace /DeviceGray /BitsPerComponent 8 /Filter /DCTDecode` ).
    temp3 = boolc( lv_hex CS lv_expect ).
    cl_abap_unit_assert=>assert_true( temp3 ).
  ENDMETHOD.

  METHOD png_size.
    DATA lo_image TYPE REF TO zabapdoc_cl_adoc_pdf_image.
    lo_image = image( image_rgb( ) ).
    cl_abap_unit_assert=>assert_equals( exp = `PNG` act = lo_image->format( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lo_image->width( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lo_image->height( ) ).
    lo_image = image( image_ga16( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lo_image->width( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lo_image->height( ) ).
  ENDMETHOD.

  METHOD png_rgb_write.
    " the pixel data of both IDAT chunks, joined and not unpacked
    DATA lv_hex TYPE string.
    DATA lv_expect TYPE string.
    DATA temp4 TYPE xsdboolean.
    DATA temp5 TYPE xsdboolean.
    DATA temp6 TYPE xsdboolean.
    DATA lo_image TYPE REF TO zabapdoc_cl_adoc_pdf_image.
    DATA lv_idat TYPE xstring.
    DATA temp2 TYPE xstring.
    lv_hex = rendered( image_rgb( ) ).
    lv_expect = zabapdoc_cl_adoc_pdf_writer=>hex(
        `<< /Type /XObject /Subtype /Image /Width 2 /Height 2 /ColorSpace /DeviceRGB ` &&
        `/BitsPerComponent 8 /Filter /FlateDecode ` &&
        `/DecodeParms << /Predictor 15 /Colors 3 /BitsPerComponent 8 /Columns 2 >> /Length ` ).
    temp4 = boolc( lv_hex CS lv_expect ).
    cl_abap_unit_assert=>assert_true( temp4 ).
    temp5 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `/SMask` ) ).
    cl_abap_unit_assert=>assert_false( temp5 ).
    temp6 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `/Mask` ) ).
    cl_abap_unit_assert=>assert_false( temp6 ).

    IF has_gzip( ) = abap_false.
      RETURN.
    ENDIF.
    " two rows: filter byte 0, then red and green, blue and white
    lo_image = image( image_rgb( ) ).
    lv_idat = lo_image->mv_idat.
    temp2 = `00FF000000FF00000000FFFFFFFF`.
    cl_abap_unit_assert=>assert_equals( exp = temp2
                                        act = zabapdoc_cl_adoc_pdf_context=>zlib_decompress( lv_idat ) ).
  ENDMETHOD.

  METHOD png_palette_write.
    DATA lv_hex TYPE string.
    DATA lv_expect TYPE string.
    DATA temp7 TYPE xsdboolean.
    lv_hex = rendered( image_pal( ) ).
    lv_expect = zabapdoc_cl_adoc_pdf_writer=>hex(
        `/ColorSpace [/Indexed /DeviceRGB 3 <FF000000FF000000FFFFFF00>] /BitsPerComponent 2 ` &&
        `/Filter /FlateDecode /DecodeParms << /Predictor 15 /Colors 1 /BitsPerComponent 2 /Columns 2 >> ` &&
        `/Mask [1 1] /Length ` ).
    temp7 = boolc( lv_hex CS lv_expect ).
    cl_abap_unit_assert=>assert_true( temp7 ).
  ENDMETHOD.

  METHOD png_palette_transparent.
    DATA lv_png TYPE string.
    DATA lv_hex TYPE string.
    DATA lv_rows TYPE string.
    DATA temp3 TYPE xstring.
    DATA temp8 TYPE xsdboolean.
    DATA temp9 TYPE xsdboolean.
    DATA temp4 TYPE xstring.
    DATA temp5 TYPE xstring.
    DATA temp10 TYPE xsdboolean.
    DATA temp11 TYPE xsdboolean.
    DATA temp6 TYPE xstring.
    DATA temp7 TYPE xstring.
    DATA temp12 TYPE xsdboolean.
    IF has_gzip( ) = abap_false.
      RETURN.
    ENDIF.

    " a palette of four colours, 5 x 2 pixels of two bits, the second row
    " filtered: 0 1 2 3 0 and 3 2 1 0 1. The colours 0 and 1 transparent,
    " one next to the other: a range of masked colours
    lv_png = `89504E470D0A1A0A0000000D4948445200000005000000020203000000ED04FECE0000000C504C5445FF000000FF000000FF` &&
             `FFFF00D6028F7B0000000374524E530000FFD7742B530000000E49444154789C639066603AE900000265012704B9C7A00000` &&
             `000049454E44AE426082`.
    temp3 = lv_png.
    lv_hex = rendered( temp3 ).
    temp8 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( ` /Mask [0 1] /Length ` ) ).
    cl_abap_unit_assert=>assert_true( temp8 ).
    temp9 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `/SMask` ) ).
    cl_abap_unit_assert=>assert_false( temp9 ).

    " the colours 0 and 2: a mask with the alpha of every pixel
    lv_png = `89504E470D0A1A0A0000000D4948445200000005000000020203000000ED04FECE0000000C504C5445FF000000FF000000FF` &&
             `FFFF00D6028F7B0000000374524E5300FF00695239AC0000000E49444154789C639066603AE900000265012704B9C7A00000` &&
             `000049454E44AE426082`.
    temp4 = lv_png.
    lv_rows = image( temp4 )->png_palette_alpha( ).
    cl_abap_unit_assert=>assert_equals( exp = `0000FF00FF0000FF00FF00FF`
                                        act = lv_rows ).
    temp5 = lv_png.
    lv_hex = rendered( temp5 ).
    temp10 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( ` /SMask 1 0 R /Length ` ) ).
    cl_abap_unit_assert=>assert_true( temp10 ).
    temp11 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `/Mask` ) ).
    cl_abap_unit_assert=>assert_false( temp11 ).

    " a colour half transparent, a byte per pixel
    lv_png = `89504E470D0A1A0A0000000D4948445200000004000000010803000000CEE2FFFF0000000C504C5445FF000000FF000000FF` &&
             `FFFF00D6028F7B0000000274524E53FF80080FB36A0000000D49444154789C63646064640400001000055A09284700000000` &&
             `49454E44AE426082`.
    temp6 = lv_png.
    lv_rows = image( temp6 )->png_palette_alpha( ).
    cl_abap_unit_assert=>assert_equals( exp = `00FF80FFFF`
                                        act = lv_rows ).

    " every colour opaque: no mask at all
    lv_png = `89504E470D0A1A0A0000000D4948445200000004000000010803000000CEE2FFFF0000000C504C5445FF000000FF000000FF` &&
             `FFFF00D6028F7B0000000274524E53FFFFC8B5DFC70000000D49444154789C63646064640400001000055A09284700000000` &&
             `49454E44AE426082`.
    temp7 = lv_png.
    lv_hex = rendered( temp7 ).
    temp12 = boolc( lv_hex CS zabapdoc_cl_adoc_pdf_writer=>hex( `Mask` ) ).
    cl_abap_unit_assert=>assert_false( temp12 ).
  ENDMETHOD.

  METHOD png_gray_key.
    DATA lv_hex TYPE string.
    DATA lv_expect TYPE string.
    DATA temp13 TYPE xsdboolean.
    DATA temp14 TYPE xsdboolean.
    lv_hex = rendered( image_gray( ) ).
    lv_expect = zabapdoc_cl_adoc_pdf_writer=>hex( `/ColorSpace /DeviceGray /BitsPerComponent 8 ` ).
    temp13 = boolc( lv_hex CS lv_expect ).
    cl_abap_unit_assert=>assert_true( temp13 ).
    lv_expect = zabapdoc_cl_adoc_pdf_writer=>hex( `/Columns 2 >> /Mask [200 200] /Length ` ).
    temp14 = boolc( lv_hex CS lv_expect ).
    cl_abap_unit_assert=>assert_true( temp14 ).
  ENDMETHOD.

  METHOD png_rgb_key.
    DATA lv_hex TYPE string.
    DATA lv_expect TYPE string.
    DATA temp15 TYPE xsdboolean.
    lv_hex = rendered( image_rgbkey( ) ).
    lv_expect = zabapdoc_cl_adoc_pdf_writer=>hex( `/Columns 1 >> /Mask [1 1 2 2 3 3 ] /Length ` ).
    temp15 = boolc( lv_hex CS lv_expect ).
    cl_abap_unit_assert=>assert_true( temp15 ).
  ENDMETHOD.

  METHOD png_alpha_split.
    DATA lv_color TYPE xstring.
    DATA lv_alpha TYPE xstring.
    DATA temp1 TYPE REF TO zabapdoc_cl_adoc_pdf_image.
    DATA temp8 TYPE xstring.
    DATA temp9 TYPE xstring.
    IF has_gzip( ) = abap_false.
      RETURN.
    ENDIF.
    " rows of red (opaque) and green (half), blue (clear) and 10 20 30 (40)
    temp1 = image( image_rgba( ) ).
    temp1->png_split_alpha( IMPORTING color = lv_color
                                                       alpha = lv_alpha ).
    temp8 = `00FF000000FF00000000FF102030`.
    cl_abap_unit_assert=>assert_equals( exp = temp8
                                        act = lv_color ).
    temp9 = `00FF80000040`.
    cl_abap_unit_assert=>assert_equals( exp = temp9
                                        act = lv_alpha ).
  ENDMETHOD.

  METHOD png_alpha_split_16.
    DATA lv_color TYPE xstring.
    DATA lv_alpha TYPE xstring.
    DATA temp1 TYPE REF TO zabapdoc_cl_adoc_pdf_image.
    DATA temp10 TYPE xstring.
    DATA temp11 TYPE xstring.
    IF has_gzip( ) = abap_false.
      RETURN.
    ENDIF.
    " one row of two pixels, grey and alpha two bytes each
    temp1 = image( image_ga16( ) ).
    temp1->png_split_alpha( IMPORTING color = lv_color
                                                       alpha = lv_alpha ).
    temp10 = `001234ABCD`.
    cl_abap_unit_assert=>assert_equals( exp = temp10
                                        act = lv_color ).
    temp11 = `00FFFF0080`.
    cl_abap_unit_assert=>assert_equals( exp = temp11
                                        act = lv_alpha ).
  ENDMETHOD.

  METHOD png_alpha_write.
    DATA lv_hex TYPE string.
    DATA lv_expect TYPE string.
    DATA temp16 TYPE xsdboolean.
    DATA temp17 TYPE xsdboolean.
    IF has_gzip( ) = abap_false.
      RETURN.
    ENDIF.
    " the transparency first, as a grey image the colour image points at
    lv_hex = rendered( image_rgba( ) ).
    lv_expect = zabapdoc_cl_adoc_pdf_writer=>hex(
        |1 0 obj\n<< /Type /XObject /Subtype /Image /Width 2 /Height 2 /ColorSpace /DeviceGray | &&
        `/BitsPerComponent 8 /Filter /FlateDecode ` &&
        `/DecodeParms << /Predictor 15 /Colors 1 /BitsPerComponent 8 /Columns 2 >> /Length ` ).
    temp16 = boolc( lv_hex CS lv_expect ).
    cl_abap_unit_assert=>assert_true( temp16 ).
    lv_expect = zabapdoc_cl_adoc_pdf_writer=>hex(
        `/DecodeParms << /Predictor 15 /Colors 3 /BitsPerComponent 8 /Columns 2 >> /SMask 1 0 R /Length ` ).
    temp17 = boolc( lv_hex CS lv_expect ).
    cl_abap_unit_assert=>assert_true( temp17 ).
  ENDMETHOD.

  METHOD png_interlaced.
    DATA lv_png TYPE string.
    DATA lv_rows TYPE string.
    DATA lv_idat TYPE xstring.
    DATA lo_inter TYPE REF TO zabapdoc_cl_adoc_pdf_image.
    DATA temp12 TYPE xstring.
    DATA temp13 TYPE xstring.
    DATA temp14 TYPE xstring.
    DATA temp15 TYPE xstring.
    DATA temp16 TYPE xstring.
    DATA temp17 TYPE xstring.
    DATA lo_image TYPE REF TO zabapdoc_cl_adoc_pdf_image.
    DATA temp18 TYPE xstring.
    DATA lv_color TYPE xstring.
    DATA lv_alpha TYPE xstring.
    " Adam7: the seven passes, filtered with all five filters, come back as
    " the rows of a plain image - filter 0, then the pixels
    IF has_gzip( ) = abap_false.
      RETURN.
    ENDIF.

    " 1 x 1 RGB
    lo_inter = image( image_inter( ) ).
    lv_idat = lo_inter->mv_idat.
    temp12 = `00010203`.
    cl_abap_unit_assert=>assert_equals( exp = temp12
                                        act = zabapdoc_cl_adoc_pdf_context=>zlib_decompress( lv_idat ) ).

    " 5 x 5 RGB
    lv_png = `89504E470D0A1A0A0000000D4948445200000005000000050802000001750A81240000006149444154789C015600A9FF00A5` &&
             `4DCA00D6237B004DFAD78AF22100BB1D6D01AEB3FE009D5C34201E69EEE8B900182530132CDE0160BE319E1C6F02B4696FEB` &&
             `498F002ED91E3F721FCB1971174494D6493C01997F5CE3AA3D81864C967657432F73F56322B64903FC980000000049454E44` &&
             `AE426082`.
    lv_rows = `00A54DCA182530BB1D6D132CDED6237B002ED91E3F721FCB1971174494D6493C009D5C3460BE31201E69FEDAA0EEE8B90099` &&
             `7F5C7C2999FDAFE593253CD654AF004DFAD71427A0AEB3FEE9232F8AF221`.
    temp13 = lv_png.
    lo_inter = image( temp13 ).
    lv_idat = lo_inter->mv_idat.
    temp14 = lv_rows.
    cl_abap_unit_assert=>assert_equals( exp = temp14
                                        act = zabapdoc_cl_adoc_pdf_context=>zlib_decompress( lv_idat ) ).

    " 10 x 3 grey of one bit: eight pixels a byte
    lv_png = `89504E470D0A1A0A0000000D494844520000000A000000030100000001F541934E0000001549444154789C6374606C00C20A` &&
             `C60F2C198C9EE5001AE603DBB22E78E50000000049454E44AE426082`.
    lv_rows = `007D800049C0003BC0`.
    temp15 = lv_png.
    lo_inter = image( temp15 ).
    lv_idat = lo_inter->mv_idat.
    temp16 = lv_rows.
    cl_abap_unit_assert=>assert_equals( exp = temp16
                                        act = zabapdoc_cl_adoc_pdf_context=>zlib_decompress( lv_idat ) ).

    " 3 x 3 RGBA: the alpha channel is split off the plain rows
    lv_png = `89504E470D0A1A0A0000000D4948445200000003000000030806000001212F85290000003349444154789C633954E6ABC5C2` &&
             `F623B68DE5A4E9B7B312724E0F59A27CCBCA993F593FD76799C0E4754D77E137571DD5EE8D005D9210E1156D929600000000` &&
             `49454E44AE426082`.
    lv_rows = `00C2764D2A5A4D767706F85D860090024AD6BDA3401BE9C8CBCC00C935F6CD1F61226AE15338AE`.
    temp17 = lv_png.
    lo_image = image( temp17 ).
    lv_idat = lo_image->mv_idat.
    temp18 = lv_rows.
    cl_abap_unit_assert=>assert_equals( exp = temp18
                                        act = zabapdoc_cl_adoc_pdf_context=>zlib_decompress( lv_idat ) ).
    lo_image->png_split_alpha( IMPORTING color = lv_color
                                         alpha = lv_alpha ).
    cl_abap_unit_assert=>assert_equals( exp = 3 * ( 1 + 3 * 3 ) act = xstrlen( lv_color ) ).
    cl_abap_unit_assert=>assert_equals( exp = 3 * ( 1 + 3 ) act = xstrlen( lv_alpha ) ).
  ENDMETHOD.

  METHOD png_without_data.
    " the signature and the header chunk, nothing after it
    DATA lv_file TYPE xstring.
    DATA lv_head TYPE xstring.
    lv_file = image_rgb( ).
    lv_head = lv_file(33).
    TRY.
        image( lv_head ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_pdf_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD not_an_image.
        DATA temp19 TYPE xstring.
    DATA lv_empty TYPE xstring.
    TRY.
        temp19 = `474946383961010001000000`.
        image( temp19 ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_pdf_error ##NO_HANDLER.
    ENDTRY.
    TRY.
        image( lv_empty ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_pdf_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD truncated.
    " a JPEG that ends before its frame header has no size
    DATA lv_file TYPE xstring.
    DATA lv_head TYPE xstring.
    lv_file = image_jpeg( ).
    lv_head = lv_file(20).
    TRY.
        image( lv_head ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_pdf_error ##NO_HANDLER.
    ENDTRY.
  ENDMETHOD.

  METHOD png_sizes_out_of_range.
    " a damaged header - sizes whose bytes no integer holds, no size at
    " all, a depth there is none of -: an error of the library
    DATA lv_png TYPE string.
    DATA temp20 TYPE string_table.
    DATA lt_header LIKE temp20.
    DATA lv_header LIKE LINE OF lt_header.
          DATA temp22 TYPE xstring.
          DATA lx_error TYPE REF TO zabapdoc_cx_adoc_pdf_error.
          DATA temp18 TYPE xsdboolean.
    lv_png = image_rgba( ).
    CLEAR temp20.
    INSERT `7FFFFFFF7FFFFFFF0806` INTO TABLE temp20.
    INSERT `100000001000000008060000` INTO TABLE temp20.
    INSERT `00000000000000020806` INTO TABLE temp20.
    INSERT `0000000200000002FF06` INTO TABLE temp20.
    INSERT `00000002000000020C03` INTO TABLE temp20.
    INSERT `00000002000000020402` INTO TABLE temp20.
    lt_header = temp20.
    LOOP AT lt_header INTO lv_header.
      TRY.
          temp22 = replace( val = lv_png
off = 32
len = strlen( lv_header )
with = lv_header ).
          image( temp22 ).
          cl_abap_unit_assert=>fail( lv_header ).
        CATCH zabapdoc_cx_adoc_pdf_error INTO lx_error.
          temp18 = boolc( lx_error->get_text( ) CS `damaged` ).
          cl_abap_unit_assert=>assert_true( temp18 ).
      ENDTRY.
    ENDLOOP.
  ENDMETHOD.

ENDCLASS.
