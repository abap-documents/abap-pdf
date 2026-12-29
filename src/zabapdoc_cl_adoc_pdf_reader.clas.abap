CLASS zabapdoc_cl_adoc_pdf_reader DEFINITION
  PUBLIC
  FINAL
  CREATE PUBLIC.

  PUBLIC SECTION.

    " A page of an existing PDF file, to be drawn on the pages of a new one
    " - a letterhead, a form printed elsewhere. zabapdoc_cl_adoc_pdf=>import_page
    " creates it, zabapdoc_cl_adoc_pdf_page=>place and =>background draw it.
    "
    " The page goes into the new file as a form XObject: its content,
    " decoded and joined, and its resources with every object they refer
    " to, copied byte for byte with new object numbers. The reader knows
    " cross-reference tables and streams, object streams and incremental
    " updates; it decodes FlateDecode, ASCII85Decode and ASCIIHexDecode
    " (the content of the page, cross-reference and object streams) - the
    " streams it only copies may have any filter. Not supported: encrypted
    " files.
    "
    " attachments( ) reads the files embedded into a PDF - the XML of a
    " ZUGFeRD / Factur-X invoice - from the same structure.

    "! @parameter content  | the bytes of the PDF file
    "! @parameter page     | the page to import, from 1; 0 chooses none -
    "!                       the file is read, write( ) raises
    "! @parameter resource | the name in the resource dictionary, `P1`
    METHODS constructor
      IMPORTING
        content  TYPE xstring
        page     TYPE i DEFAULT 1
        resource TYPE clike DEFAULT `P1`.

    "! The name of the page in the resource dictionary of the pages
    METHODS resource
      RETURNING
        VALUE(result) TYPE string.

    "! The number of pages of the file
    METHODS page_count
      RETURNING
        VALUE(result) TYPE i.

    "! The width of the imported page as a viewer shows it - its crop box,
    "! turned as its /Rotate says - in points
    METHODS width
      RETURNING
        VALUE(result) TYPE f.

    "! The height of the imported page as a viewer shows it, in points
    METHODS height
      RETURNING
        VALUE(result) TYPE f.

    "! Write the page as a form XObject, and the objects it refers to
    "! @parameter result | the object number of the form XObject
    METHODS write
      IMPORTING
        writer        TYPE REF TO zabapdoc_cl_adoc_pdf_writer
      RETURNING
        VALUE(result) TYPE i.

    "! A byte range of the file as text, one character per byte: the
    "! printable ASCII as it is, line feeds and returns as they are, every
    "! other byte a blank - for reading the structure, not the content
    METHODS text
      IMPORTING
        off           TYPE i
        len           TYPE i
      RETURNING
        VALUE(result) TYPE string.

    "! The same of any bytes
    CLASS-METHODS text_of
      IMPORTING
        data          TYPE xstring
        off           TYPE i
        len           TYPE i
      RETURNING
        VALUE(result) TYPE string.

    "! Where the box of the page starts, in points: its left and lower edge
    METHODS origin_x
      RETURNING
        VALUE(result) TYPE f.

    "! The lower edge of the box of the page, as origin_x( ) its left one
    METHODS origin_y
      RETURNING
        VALUE(result) TYPE f.

    TYPES:
      BEGIN OF ty_s_token,
        "! N number, M name, S string, H hex string, D << , E >>, A [ , B ], K keyword
        kind TYPE c LENGTH 1,
        off  TYPE i,
        len  TYPE i,
        text TYPE string,
      END OF ty_s_token.
    TYPES ty_t_token TYPE STANDARD TABLE OF ty_s_token WITH EMPTY KEY.

    "! The tokens of a text of PDF syntax: numbers, names, strings,
    "! brackets, keywords - for the structure, not for content streams
    CLASS-METHODS tokens
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE ty_t_token.

    "! The value of a key of a dictionary, as it is written: `12 0 R`,
    "! `[0 0 595 842]`, `<< ... >>`; empty when the dictionary has none
    "! @parameter dict | the dictionary, with or without its brackets
    "! @parameter key  | the key without the slash
    CLASS-METHODS dict_value
      IMPORTING
        dict          TYPE string
        key           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    TYPES:
      BEGIN OF ty_s_attachment,
        "! the file name: /UF of the file specification, else /F
        name         TYPE string,
        "! the media type, /Subtype of the embedded file: `text/xml`
        mime         TYPE string,
        "! /Desc of the file specification
        description  TYPE string,
        "! /AFRelationship (PDF/A-3): `Data`, `Alternative`, `Source`, ...
        relationship TYPE string,
        "! the bytes of the file, decoded
        content      TYPE xstring,
      END OF ty_s_attachment.
    TYPES ty_t_attachment TYPE STANDARD TABLE OF ty_s_attachment WITH EMPTY KEY.

    "! The files embedded into a PDF: those of the /EmbeddedFiles name
    "! tree of the catalog, then those of its /AF array that the tree
    "! does not have - each once. A file specification without an
    "! embedded file (a reference to a file outside) is not one. Raises
    "! for a file that is no PDF or is encrypted, a name tree that is
    "! damaged, and a stream with a filter other than FlateDecode
    "! @parameter content | the bytes of the PDF file
    CLASS-METHODS attachments
      IMPORTING
        content       TYPE xstring
      RETURNING
        VALUE(result) TYPE ty_t_attachment.

  PROTECTED SECTION.

  PRIVATE SECTION.

    TYPES:
      BEGIN OF ty_s_entry,
        num    TYPE i,
        "! 1 at an offset, 2 in an object stream
        kind   TYPE i,
        offset TYPE i,
        stream TYPE i,
        index  TYPE i,
      END OF ty_s_entry.


    " an object as it is in the file
    TYPES:
      BEGIN OF ty_s_object,
        "! the value, a dictionary of a stream without the stream
        text      TYPE string,
        "! the same bytes in hex
        hex       TYPE string,
        is_stream TYPE abap_bool,
        "! the bytes of the stream, still encoded
        data      TYPE xstring,
      END OF ty_s_object.

    DATA mv_content  TYPE xstring.
    "! the file in hex, for find_bytes( ): once, not for every object
    DATA mv_hex      TYPE string.
    "! where the cross-reference sections stand that were read
    DATA mt_section  TYPE HASHED TABLE OF i WITH UNIQUE KEY table_line.
    DATA mv_resource TYPE string.
    DATA mv_page     TYPE i.
    DATA mt_entry    TYPE HASHED TABLE OF ty_s_entry WITH UNIQUE KEY num.
    DATA mv_root     TYPE i.
    DATA mt_page     TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    " the nodes of the page tree that were followed
    DATA mt_kid      TYPE HASHED TABLE OF i WITH UNIQUE KEY table_line.
    " how many objects are being read for the sake of another one
    DATA mv_depth    TYPE i.
    DATA mv_box      TYPE string.
    DATA mv_width    TYPE f.
    DATA mv_height   TYPE f.
    DATA mv_x0       TYPE f.
    DATA mv_y0       TYPE f.
    " a page shown turned (/Rotate): the matrix of its form, with brackets
    DATA mv_matrix   TYPE string.

    TYPES:
      BEGIN OF ty_s_map,
        old TYPE i,
        new TYPE i,
      END OF ty_s_map.
    " while the page is written: the objects copied so far, and the ones
    " still to copy
    DATA mt_map      TYPE HASHED TABLE OF ty_s_map WITH UNIQUE KEY old.
    DATA mt_queue    TYPE STANDARD TABLE OF ty_s_map WITH EMPTY KEY.

    " a value of the file as text and as the same bytes in hex - a string
    " may have bytes the text has as blanks
    TYPES:
      BEGIN OF ty_s_part,
        text TYPE string,
        hex  TYPE string,
      END OF ty_s_part.
    TYPES ty_t_part TYPE STANDARD TABLE OF ty_s_part WITH EMPTY KEY.

    " while the attachments are read: the embedded file streams returned
    " so far, and the nodes of the name tree on the way down
    DATA mt_file     TYPE HASHED TABLE OF i WITH UNIQUE KEY table_line.
    DATA mt_node     TYPE HASHED TABLE OF i WITH UNIQUE KEY table_line.

    "! The value of a key of a dictionary; a reference is resolved to the
    "! object it refers to. Empty when the dictionary has none
    METHODS part_of
      IMPORTING
        dict          TYPE ty_s_part
        key           TYPE clike
      RETURNING
        VALUE(result) TYPE ty_s_part.

    "! The elements of an array, a reference `12 0 R` as one; raises for a
    "! value that is no array
    CLASS-METHODS elements
      IMPORTING
        val           TYPE ty_s_part
      RETURNING
        VALUE(result) TYPE ty_t_part.

    "! A node of the name tree of the embedded files, and the nodes below it
    METHODS name_tree
      IMPORTING
        node   TYPE ty_s_part
        num    TYPE i
        depth  TYPE i
      CHANGING
        result TYPE ty_t_attachment.

    "! A file specification: its embedded file, once
    METHODS file_spec
      IMPORTING
        spec   TYPE ty_s_part
      CHANGING
        result TYPE ty_t_attachment.

    "! The text of a string of the file: a literal or a hex string, in
    "! UTF-16BE with its byte order mark, UTF-8 with its mark or
    "! PDFDocEncoding
    CLASS-METHODS string_value
      IMPORTING
        val           TYPE ty_s_part
      RETURNING
        VALUE(result) TYPE string.

    "! The text of a name, without its slash and with #xx decoded (UTF-8)
    CLASS-METHODS name_value
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! The value of a part as an object `n 0 R` refers to it
    METHODS part
      IMPORTING
        num           TYPE i
      RETURNING
        VALUE(result) TYPE ty_s_part.

    "! Where the value of a key of a dictionary is; off is -1 when it has
    "! no such key, len -1 when the brackets of the value do not close
    CLASS-METHODS value_range
      IMPORTING
        dict TYPE string
        key  TYPE string
      EXPORTING
        off  TYPE i
        len  TYPE i.

    "! The number of a token; raises when it is none, or no integer of ABAP
    CLASS-METHODS integer
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE i.

    "! The number of a token, with its decimals
    CLASS-METHODS decimal
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE f.

    CLASS-METHODS damaged
      IMPORTING
        val TYPE clike.

    "! The object number of a reference `12 0 R`; 0 for anything else
    CLASS-METHODS ref
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE i.

    METHODS find_bytes
      IMPORTING
        val           TYPE string
        off           TYPE i
      RETURNING
        VALUE(result) TYPE i.

    METHODS read_xref
      IMPORTING
        offset TYPE i.

    METHODS object
      IMPORTING
        num           TYPE i
      RETURNING
        VALUE(result) TYPE ty_s_object.

    "! One object more that is read for the sake of another one; raises
    "! when they go round in a circle
    METHODS deeper.

    "! Where the keyword stream of an object stands, -1 for an object
    "! without one
    METHODS find_stream
      IMPORTING
        from          TYPE i
        to            TYPE i
      RETURNING
        VALUE(result) TYPE i.

    METHODS object_at
      IMPORTING
        offset        TYPE i
      RETURNING
        VALUE(result) TYPE ty_s_object.

    "! The decoded bytes of a stream: deflated, in ASCII85 or in hex, or
    "! several of them one after the other
    METHODS decode
      IMPORTING
        object        TYPE ty_s_object
      RETURNING
        VALUE(result) TYPE xstring.

    "! The bytes of a text in ASCII85 (/ASCII85Decode): five characters
    "! from ! to u are four bytes, z is four bytes of zero, ~> the end
    CLASS-METHODS ascii85
      IMPORTING
        val           TYPE xstring
      RETURNING
        VALUE(result) TYPE xstring.

    "! The bytes of a text in hex (/ASCIIHexDecode): two digits a byte,
    "! > the end
    CLASS-METHODS ascii_hex
      IMPORTING
        val           TYPE xstring
      RETURNING
        VALUE(result) TYPE xstring.

    "! A value that may be a reference: the value of the object then
    METHODS resolve
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    METHODS collect_pages
      IMPORTING
        num   TYPE i
        depth TYPE i.

    "! The size of the page as a viewer shows it: its crop box inside its
    "! media box, turned as /Rotate says - into mv_box, mv_matrix, the
    "! size and the origin
    METHODS read_box.

    "! A value of the page or of the pages above it
    METHODS inherited
      IMPORTING
        num           TYPE i
        key           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! The hex of a text with its references renumbered; new objects to
    "! copy are added to the queue
    METHODS renumber
      IMPORTING
        hex           TYPE string
        text          TYPE string
        writer        TYPE REF TO zabapdoc_cl_adoc_pdf_writer
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.


CLASS zabapdoc_cl_adoc_pdf_reader IMPLEMENTATION.

  METHOD constructor.

    DATA lv_start TYPE i.

    mv_content = content.
    mv_resource = resource.
    mv_page = page.

    IF xstrlen( mv_content ) < 16 OR text( off = 0 len = 5 ) <> `%PDF-`.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
        EXPORTING
          val = `PDF: not a PDF file`.
    ENDIF.

    " startxref near the end: where the last cross-reference section is
    DATA(lv_tail) = nmin( val1 = 1024
                          val2 = xstrlen( mv_content ) ).
    DATA(lv_end) = text( off = xstrlen( mv_content ) - lv_tail
                         len = lv_tail ).
    DATA(lv_pos) = find( val = lv_end
                         sub = `startxref`
                         occ = -1 ).
    IF lv_pos < 0.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
        EXPORTING
          val = `PDF: the file has no startxref`.
    ENDIF.
    DATA(lt_token) = tokens( substring( val = lv_end
                                        off = lv_pos + 9 ) ).
    IF lt_token IS INITIAL OR lt_token[ 1 ]-kind <> `N`.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
        EXPORTING
          val = `PDF: the file has no startxref`.
    ENDIF.
    lv_start = integer( lt_token[ 1 ]-text ).
    read_xref( lv_start ).

    IF mv_root = 0.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
        EXPORTING
          val = `PDF: the file has no catalog`.
    ENDIF.

    " no page: the file is read, for attachments( )
    IF mv_page = 0.
      RETURN.
    ENDIF.

    " the pages in their order
    DATA(lv_pages) = ref( dict_value( dict = object( mv_root )-text
                                      key  = `Pages` ) ).
    collect_pages( num   = lv_pages
                   depth = 0 ).
    IF mv_page < 1 OR mv_page > lines( mt_page ).
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
        EXPORTING
          val = |PDF: the file has no page { mv_page } - it has { lines( mt_page ) }|.
    ENDIF.

    read_box( ).

  ENDMETHOD.

  METHOD read_box.

    DATA lt_number TYPE STANDARD TABLE OF f WITH EMPTY KEY.
    DATA lv_x0     TYPE f.
    DATA lv_y0     TYPE f.
    DATA lv_x1     TYPE f.
    DATA lv_y1     TYPE f.
    DATA lv_rotate TYPE i.
    DATA lv_a      TYPE f.
    DATA lv_b      TYPE f.
    DATA lv_cx0    TYPE f.
    DATA lv_cy0    TYPE f.
    DATA lv_cx1    TYPE f.
    DATA lv_cy1    TYPE f.

    " the media box, of the page or the pages above it
    mv_box = resolve( inherited( num = mt_page[ mv_page ]
                                 key = `MediaBox` ) ).
    LOOP AT tokens( mv_box ) INTO DATA(ls_token) WHERE kind = `N`.
      INSERT decimal( ls_token-text ) INTO TABLE lt_number.
    ENDLOOP.
    IF lines( lt_number ) <> 4.
      " US Letter, what a viewer assumes
      CLEAR lt_number.
      INSERT CONV f( 0 ) INTO TABLE lt_number.
      INSERT CONV f( 0 ) INTO TABLE lt_number.
      INSERT CONV f( 612 ) INTO TABLE lt_number.
      INSERT CONV f( 792 ) INTO TABLE lt_number.
    ENDIF.
    " two opposite corners, in any order
    lv_a = lt_number[ 1 ].
    lv_b = lt_number[ 3 ].
    lv_x0 = nmin( val1 = lv_a
                  val2 = lv_b ).
    lv_x1 = nmax( val1 = lv_a
                  val2 = lv_b ).
    lv_a = lt_number[ 2 ].
    lv_b = lt_number[ 4 ].
    lv_y0 = nmin( val1 = lv_a
                  val2 = lv_b ).
    lv_y1 = nmax( val1 = lv_a
                  val2 = lv_b ).

    IF lv_x1 <= lv_x0 OR lv_y1 <= lv_y0.
      " a box without a width or a height is none
      lv_x0 = 0.
      lv_y0 = 0.
      lv_x1 = 612.
      lv_y1 = 792.
    ENDIF.

    " the crop box: what a viewer shows of the page, and no more of it
    " than the media box has. A crop box beside the page is none
    CLEAR lt_number.
    LOOP AT tokens( resolve( inherited( num = mt_page[ mv_page ]
                                        key = `CropBox` ) ) ) INTO ls_token WHERE kind = `N`.
      INSERT decimal( ls_token-text ) INTO TABLE lt_number.
    ENDLOOP.
    IF lines( lt_number ) = 4.
      lv_a = lt_number[ 1 ].
      lv_b = lt_number[ 3 ].
      lv_cx0 = nmax( val1 = lv_x0
                     val2 = nmin( val1 = lv_a
                                  val2 = lv_b ) ).
      lv_cx1 = nmin( val1 = lv_x1
                     val2 = nmax( val1 = lv_a
                                  val2 = lv_b ) ).
      lv_a = lt_number[ 2 ].
      lv_b = lt_number[ 4 ].
      lv_cy0 = nmax( val1 = lv_y0
                     val2 = nmin( val1 = lv_a
                                  val2 = lv_b ) ).
      lv_cy1 = nmin( val1 = lv_y1
                     val2 = nmax( val1 = lv_a
                                  val2 = lv_b ) ).
      IF lv_cx1 > lv_cx0 AND lv_cy1 > lv_cy0.
        lv_x0 = lv_cx0.
        lv_y0 = lv_cy0.
        lv_x1 = lv_cx1.
        lv_y1 = lv_cy1.
      ENDIF.
    ENDIF.
    mv_x0 = lv_x0.
    mv_y0 = lv_y0.
    mv_width = lv_x1 - lv_x0.
    mv_height = lv_y1 - lv_y0.
    " written anew: the numbers, whatever the file wrote around them
    mv_box = |[{ zabapdoc_cl_adoc_pdf_writer=>num( lv_x0 ) } { zabapdoc_cl_adoc_pdf_writer=>num( lv_y0 ) } | &&
             |{ zabapdoc_cl_adoc_pdf_writer=>num( lv_x1 ) } { zabapdoc_cl_adoc_pdf_writer=>num( lv_y1 ) }]|.

    " /Rotate: the page is shown turned clockwise, by a multiple of 90
    " degrees. The matrix of the form turns it the same way and moves the
    " lower left corner of what is shown to 0 0 - the page is placed as a
    " viewer shows it, a quarter turn with width and height swapped
    DATA(lt_rotate) = tokens( resolve( inherited( num = mt_page[ mv_page ]
                                                  key = `Rotate` ) ) ).
    IF lines( lt_rotate ) = 1 AND lt_rotate[ 1 ]-kind = `N`.
      TRY.
          lv_rotate = lt_rotate[ 1 ]-text.
        CATCH cx_root.
          lv_rotate = 0.
      ENDTRY.
    ENDIF.
    lv_rotate = lv_rotate MOD 360.
    CASE lv_rotate.
      WHEN 90.
        mv_matrix = |[0 -1 1 0 { zabapdoc_cl_adoc_pdf_writer=>num( 0 - lv_y0 ) } { zabapdoc_cl_adoc_pdf_writer=>num( lv_x1 ) }]|.
      WHEN 180.
        mv_matrix = |[-1 0 0 -1 { zabapdoc_cl_adoc_pdf_writer=>num( lv_x1 ) } { zabapdoc_cl_adoc_pdf_writer=>num( lv_y1 ) }]|.
      WHEN 270.
        mv_matrix = |[0 1 -1 0 { zabapdoc_cl_adoc_pdf_writer=>num( lv_y1 ) } { zabapdoc_cl_adoc_pdf_writer=>num( 0 - lv_x0 ) }]|.
      WHEN OTHERS.
        RETURN.
    ENDCASE.
    mv_x0 = 0.
    mv_y0 = 0.
    IF lv_rotate <> 180.
      mv_width = lv_y1 - lv_y0.
      mv_height = lv_x1 - lv_x0.
    ENDIF.

  ENDMETHOD.

  METHOD resource.

    result = mv_resource.

  ENDMETHOD.

  METHOD page_count.

    result = lines( mt_page ).

  ENDMETHOD.

  METHOD width.

    result = mv_width.

  ENDMETHOD.

  METHOD height.

    result = mv_height.

  ENDMETHOD.

  METHOD text.

    result = text_of( data = mv_content
                      off  = off
                      len  = len ).

  ENDMETHOD.

  METHOD origin_x.

    result = mv_x0.

  ENDMETHOD.

  METHOD origin_y.

    result = mv_y0.

  ENDMETHOD.

  METHOD text_of.

    DATA lv_x    TYPE x LENGTH 1.
    DATA lv_code TYPE i.
    DATA lt_char TYPE string_table.

    " the printable characters of ASCII, from the blank on
    CONSTANTS lc_ascii TYPE string VALUE ` !"#$%&'()*+,-./0123456789:;<=>?@ABCDEFGHIJKLMNOPQRSTUVWXYZ[\]^_``abcdefghijklmnopqrstuvwxyz{|}~`.

    DATA(lv_end) = nmin( val1 = off + len
                         val2 = xstrlen( data ) ).
    DATA(lv_off) = nmax( val1 = off
                         val2 = 0 ).
    WHILE lv_off < lv_end.
      lv_x = data+lv_off(1).
      lv_code = lv_x.
      IF lv_code >= 32 AND lv_code <= 126.
        INSERT substring( val = lc_ascii
                          off = lv_code - 32
                          len = 1 ) INTO TABLE lt_char.
      ELSEIF lv_code = 10.
        INSERT |\n| INTO TABLE lt_char.
      ELSEIF lv_code = 13.
        INSERT |\r| INTO TABLE lt_char.
      ELSE.
        INSERT ` ` INTO TABLE lt_char.
      ENDIF.
      lv_off = lv_off + 1.
    ENDWHILE.
    result = concat_lines_of( lt_char ).

  ENDMETHOD.

  METHOD tokens.

    DATA ls_token TYPE ty_s_token.
    DATA lv_depth TYPE i.
    DATA lv_char  TYPE string.
    DATA lv_end   TYPE i.

    DATA(lv_length) = strlen( val ).
    DATA(lv_off) = 0.
    WHILE lv_off < lv_length.
      lv_char = val+lv_off(1).
      CLEAR ls_token.
      ls_token-off = lv_off.

      " white space, a comment
      IF lv_char = ` ` OR lv_char = |\n| OR lv_char = |\r| OR lv_char = |\t|.
        lv_off = lv_off + 1.
        CONTINUE.
      ENDIF.
      IF lv_char = `%`.
        WHILE lv_off < lv_length AND val+lv_off(1) <> |\n| AND val+lv_off(1) <> |\r|.
          lv_off = lv_off + 1.
        ENDWHILE.
        CONTINUE.
      ENDIF.

      IF lv_char = `(`.
        " a literal string: balanced brackets, a backslash escapes
        ls_token-kind = `S`.
        lv_depth = 0.
        WHILE lv_off < lv_length.
          lv_char = val+lv_off(1).
          CASE lv_char.
            WHEN `\`.
              lv_off = nmin( val1 = lv_off + 2
                             val2 = lv_length ).
              CONTINUE.
            WHEN `(`.
              lv_depth = lv_depth + 1.
            WHEN `)`.
              lv_depth = lv_depth - 1.
              IF lv_depth = 0.
                lv_off = lv_off + 1.
                EXIT.
              ENDIF.
          ENDCASE.
          lv_off = lv_off + 1.
        ENDWHILE.
      ELSEIF lv_char = `<` AND lv_off + 1 < lv_length AND val+lv_off(2) = `<<`.
        ls_token-kind = `D`.
        lv_off = lv_off + 2.
      ELSEIF lv_char = `>` AND lv_off + 1 < lv_length AND val+lv_off(2) = `>>`.
        ls_token-kind = `E`.
        lv_off = lv_off + 2.
      ELSEIF lv_char = `<`.
        ls_token-kind = `H`.
        lv_end = find( val = val
                       sub = `>`
                       off = lv_off ).
        lv_off = COND #( WHEN lv_end < 0 THEN lv_length ELSE lv_end + 1 ).
      ELSEIF lv_char = `[`.
        ls_token-kind = `A`.
        lv_off = lv_off + 1.
      ELSEIF lv_char = `]`.
        ls_token-kind = `B`.
        lv_off = lv_off + 1.
      ELSE.
        " a name, a number or a keyword: up to a delimiter
        ls_token-kind = COND #( WHEN lv_char = `/` THEN `M` ELSE `K` ).
        lv_off = lv_off + 1.
        WHILE lv_off < lv_length.
          lv_char = val+lv_off(1).
          IF lv_char CA ` ()<>[]{}/%` OR lv_char = |\n| OR lv_char = |\r| OR lv_char = |\t|.
            EXIT.
          ENDIF.
          lv_off = lv_off + 1.
        ENDWHILE.
        IF ls_token-kind = `K` AND substring( val = val
                                              off = ls_token-off
                                              len = lv_off - ls_token-off ) CO `0123456789.+-`.
          ls_token-kind = `N`.
        ENDIF.
      ENDIF.

      ls_token-len = lv_off - ls_token-off.
      ls_token-text = substring( val = val
                                 off = ls_token-off
                                 len = ls_token-len ).
      INSERT ls_token INTO TABLE result.
    ENDWHILE.

  ENDMETHOD.

  METHOD dict_value.

    DATA lv_off TYPE i.
    DATA lv_len TYPE i.

    value_range( EXPORTING dict = dict
                           key  = key
                 IMPORTING off  = lv_off
                           len  = lv_len ).
    IF lv_len > 0.
      result = substring( val = dict
                          off = lv_off
                          len = lv_len ).
    ENDIF.

  ENDMETHOD.

  METHOD value_range.

    DATA lv_depth TYPE i.

    off = -1.
    len = -1.
    DATA(lt_token) = tokens( dict ).
    " inside the outer brackets, at their level: a name, then its value -
    " which may be a name too: /Type /F is no key F
    DATA(lv_level) = COND i( WHEN lt_token IS NOT INITIAL AND lt_token[ 1 ]-kind = `D` THEN 1 ELSE 0 ).
    DATA(lv_value) = abap_false.
    LOOP AT lt_token INTO DATA(ls_token).
      DATA(lv_index) = sy-tabix.
      IF lv_depth = lv_level AND ls_token-kind = `M` AND lv_value = abap_false.
        lv_value = abap_true.
        IF ls_token-text <> |/{ key }| OR lv_index >= lines( lt_token ).
          CONTINUE.
        ENDIF.
        " the value: one token, a reference of three, or a bracketed one
        DATA(ls_first) = lt_token[ lv_index + 1 ].
        off = ls_first-off.
        IF ls_first-kind = `D` OR ls_first-kind = `A`.
          DATA(lv_inner) = 0.
          LOOP AT lt_token INTO DATA(ls_inner) FROM lv_index + 1.
            CASE ls_inner-kind.
              WHEN `D` OR `A`.
                lv_inner = lv_inner + 1.
              WHEN `E` OR `B`.
                lv_inner = lv_inner - 1.
                IF lv_inner = 0.
                  len = ls_inner-off + ls_inner-len - off.
                  RETURN.
                ENDIF.
            ENDCASE.
          ENDLOOP.
          RETURN.
        ENDIF.
        len = ls_first-len.
        IF ls_first-kind = `N` AND lv_index + 3 <= lines( lt_token ).
          IF lt_token[ lv_index + 2 ]-kind = `N` AND lt_token[ lv_index + 3 ]-text = `R`.
            len = lt_token[ lv_index + 3 ]-off + 1 - off.
          ENDIF.
        ENDIF.
        RETURN.
      ENDIF.
      CASE ls_token-kind.
        WHEN `D` OR `A`.
          lv_depth = lv_depth + 1.
        WHEN `E` OR `B`.
          lv_depth = lv_depth - 1.
      ENDCASE.
      IF lv_depth = lv_level.
        lv_value = abap_false.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD integer.

    TRY.
        result = val.
      CATCH cx_root.
        damaged( |PDF: the file is damaged ({ val } is no number)| ).
    ENDTRY.

  ENDMETHOD.

  METHOD decimal.

    TRY.
        result = val.
      CATCH cx_root.
        damaged( |PDF: the file is damaged ({ val } is no number)| ).
    ENDTRY.
    " a length of a page: far more than any page has
    IF abs( result ) > 1000000000.
      damaged( |PDF: the file is damaged ({ val } is out of range)| ).
    ENDIF.

  ENDMETHOD.

  METHOD ref.

    DATA(lt_token) = tokens( val ).
    IF lines( lt_token ) = 3 AND lt_token[ 1 ]-kind = `N` AND lt_token[ 2 ]-kind = `N` AND lt_token[ 3 ]-text = `R`.
      result = integer( lt_token[ 1 ]-text ).
    ENDIF.

  ENDMETHOD.

  METHOD find_bytes.

    " in the hex of the file, on a byte boundary
    DATA(lv_hex) = zabapdoc_cl_adoc_pdf_writer=>hex( val ).
    IF mv_hex IS INITIAL.
      mv_hex = mv_content.
    ENDIF.
    result = off * 2.
    DO.
      result = find( val = mv_hex
                     sub = lv_hex
                     off = result ).
      IF result < 0 OR result MOD 2 = 0.
        EXIT.
      ENDIF.
      result = result + 1.
    ENDDO.
    IF result >= 0.
      result = result DIV 2.
    ENDIF.

  ENDMETHOD.

  METHOD read_xref.

    DATA ls_entry   TYPE ty_s_entry.
    DATA lv_trailer TYPE string.
    DATA lv_num     TYPE i.
    DATA lv_count   TYPE i.
    DATA lt_free    TYPE STANDARD TABLE OF i WITH EMPTY KEY.

    IF offset <= 0 OR offset >= xstrlen( mv_content ).
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
        EXPORTING
          val = `PDF: the cross-reference of the file is damaged`.
    ENDIF.

    " a section that was read already: /Prev and /XRefStm of a damaged
    " file may point in a circle
    IF line_exists( mt_section[ table_line = offset ] ).
      RETURN.
    ENDIF.
    INSERT offset INTO TABLE mt_section.

    IF text( off = offset len = 4 ) = `xref`.
      " a table: sections of a first number and a count, 20 bytes an entry
      DATA(lv_end) = find_bytes( val = `trailer`
                                 off = offset ).
      IF lv_end < 0.
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
          EXPORTING
            val = `PDF: the cross-reference table has no trailer`.
      ENDIF.
      DATA(lt_token) = tokens( text( off = offset + 4 len = lv_end - offset - 4 ) ).
      DATA(lv_index) = 1.
      WHILE lv_index + 1 <= lines( lt_token ).
        lv_num = integer( lt_token[ lv_index ]-text ).
        lv_count = integer( lt_token[ lv_index + 1 ]-text ).
        lv_index = lv_index + 2.
        DO lv_count TIMES.
          IF lv_index + 2 > lines( lt_token ).
            EXIT.
          ENDIF.
          " a newer section came first: it wins
          DATA(lv_kind) = lt_token[ lv_index + 2 ]-text.
          DATA(lv_known) = xsdbool( line_exists( mt_entry[ num = lv_num ] ) ).
          IF lv_kind = `n` AND lv_known = abap_false.
            CLEAR ls_entry.
            ls_entry-num = lv_num.
            ls_entry-kind = 1.
            ls_entry-offset = integer( lt_token[ lv_index ]-text ).
            INSERT ls_entry INTO TABLE mt_entry.
          ELSEIF lv_kind = `f` AND lv_known = abap_false.
            INSERT lv_num INTO TABLE lt_free.
          ENDIF.
          lv_index = lv_index + 3.
          lv_num = lv_num + 1.
        ENDDO.
      ENDWHILE.
      DATA(lv_next) = find_bytes( val = `startxref`
                                  off = lv_end ).
      lv_trailer = text( off = lv_end + 7
                         len = COND #( WHEN lv_next > 0 THEN lv_next - lv_end - 7 ELSE 4096 ) ).
      " a hybrid file: a stream with the compressed objects as well
      DATA(lv_stream) = dict_value( dict = lv_trailer
                                    key  = `XRefStm` ).
      IF lv_stream IS NOT INITIAL.
        read_xref( integer( lv_stream ) ).
      ENDIF.
      " free only now: the table of a hybrid file calls the compressed
      " objects free, and the stream says where they are
      LOOP AT lt_free INTO lv_num.
        IF NOT line_exists( mt_entry[ num = lv_num ] ).
          INSERT VALUE #( num = lv_num kind = 0 ) INTO TABLE mt_entry.
        ENDIF.
      ENDLOOP.
    ELSE.
      " a cross-reference stream
      DATA(ls_object) = object_at( offset ).
      lv_trailer = ls_object-text.
      IF dict_value( dict = lv_trailer
                     key  = `Type` ) <> `/XRef`.
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
          EXPORTING
            val = `PDF: the cross-reference of the file is damaged`.
      ENDIF.
      DATA(lv_data) = decode( ls_object ).
      DATA lt_width TYPE STANDARD TABLE OF i WITH EMPTY KEY.
      LOOP AT tokens( dict_value( dict = lv_trailer
                                  key  = `W` ) ) INTO DATA(ls_w) WHERE kind = `N`.
        INSERT integer( ls_w-text ) INTO TABLE lt_width.
      ENDLOOP.
      DATA(lv_index_text) = dict_value( dict = lv_trailer
                                        key  = `Index` ).
      IF lv_index_text IS INITIAL.
        lv_index_text = |[0 { dict_value( dict = lv_trailer key = `Size` ) }]|.
      ENDIF.
      DATA lt_section TYPE STANDARD TABLE OF i WITH EMPTY KEY.
      LOOP AT tokens( lv_index_text ) INTO DATA(ls_i) WHERE kind = `N`.
        INSERT integer( ls_i-text ) INTO TABLE lt_section.
      ENDLOOP.
      IF lines( lt_width ) <> 3.
        damaged( `PDF: the cross-reference stream is damaged` ).
      ENDIF.
      " a field has up to eight bytes, and a row has at least one
      LOOP AT lt_width INTO DATA(lv_width) WHERE table_line < 0 OR table_line > 8.
        damaged( `PDF: the cross-reference stream is damaged` ).
      ENDLOOP.
      IF lt_width[ 1 ] + lt_width[ 2 ] + lt_width[ 3 ] = 0.
        damaged( `PDF: the cross-reference stream is damaged` ).
      ENDIF.
      DATA(lv_row) = lt_width[ 1 ] + lt_width[ 2 ] + lt_width[ 3 ].
      DATA(lv_pos) = 0.
      DATA(lv_section) = 1.
      WHILE lv_section + 1 <= lines( lt_section ).
        lv_num = lt_section[ lv_section ].
        lv_count = lt_section[ lv_section + 1 ].
        DO lv_count TIMES.
          IF lv_pos + lv_row > xstrlen( lv_data ).
            EXIT.
          ENDIF.
          " the fields, big-endian; a type of width 0 is 1
          DATA lv_field TYPE i.
          DATA lt_field TYPE STANDARD TABLE OF i WITH EMPTY KEY.
          CLEAR lt_field.
          LOOP AT lt_width INTO lv_width.
            lv_field = 0.
            DO lv_width TIMES.
              DATA lv_byte TYPE x LENGTH 1.
              lv_byte = lv_data+lv_pos(1).
              " more than an integer holds is no offset in a file
              IF lv_field >= 8388608.
                damaged( `PDF: the cross-reference stream is damaged` ).
              ENDIF.
              lv_field = lv_field * 256 + lv_byte.
              lv_pos = lv_pos + 1.
            ENDDO.
            IF sy-tabix = 1 AND lv_width = 0.
              lv_field = 1.
            ENDIF.
            INSERT lv_field INTO TABLE lt_field.
          ENDLOOP.
          IF NOT line_exists( mt_entry[ num = lv_num ] ).
            CLEAR ls_entry.
            ls_entry-num = lv_num.
            ls_entry-kind = lt_field[ 1 ].
            CASE ls_entry-kind.
              WHEN 1.
                ls_entry-offset = lt_field[ 2 ].
              WHEN 2.
                ls_entry-stream = lt_field[ 2 ].
                ls_entry-index = lt_field[ 3 ].
            ENDCASE.
            INSERT ls_entry INTO TABLE mt_entry.
          ENDIF.
          lv_num = lv_num + 1.
        ENDDO.
        lv_section = lv_section + 2.
      ENDWHILE.
    ENDIF.

    IF dict_value( dict = lv_trailer
                   key  = `Encrypt` ) IS NOT INITIAL.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
        EXPORTING
          val = `PDF: an encrypted file cannot be imported`.
    ENDIF.
    IF mv_root = 0.
      mv_root = ref( dict_value( dict = lv_trailer
                                 key  = `Root` ) ).
    ENDIF.
    " an incremental update: the sections before it
    DATA(lv_prev) = dict_value( dict = lv_trailer
                                key  = `Prev` ).
    IF lv_prev IS NOT INITIAL.
      read_xref( integer( lv_prev ) ).
    ENDIF.

  ENDMETHOD.

  METHOD find_stream.

    " the keyword stands behind the >> of its dictionary: the letters of
    " /BaseFont /BitstreamVeraSans or of a text are none
    result = find_bytes( val = `stream`
                         off = from ).
    WHILE result >= 0 AND result < to.
      DATA(lv_before) = condense( translate( val  = text( off = from
                                                          len = result - from )
                                             from = |\r\n|
                                             to   = `  ` ) ).
      IF lv_before CP `*>>`.
        RETURN.
      ENDIF.
      result = find_bytes( val = `stream`
                           off = result + 6 ).
    ENDWHILE.
    result = -1.

  ENDMETHOD.

  METHOD object_at.

    DATA lv_hex TYPE string.
    DATA lv_off TYPE i.
    DATA lv_len TYPE i.

    " n g obj, the value, then stream or endobj
    DATA(lv_end) = find_bytes( val = `endobj`
                               off = offset ).
    IF lv_end < 0.
      lv_end = xstrlen( mv_content ).
    ENDIF.
    DATA(lv_stream) = find_stream( from = offset
                                   to   = lv_end ).
    DATA(lv_head) = text( off = offset
                          len = nmin( val1 = 64
                                      val2 = lv_end - offset ) ).
    DATA(lv_obj) = find( val = lv_head
                         sub = `obj` ).
    IF lv_obj < 0.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
        EXPORTING
          val = |PDF: there is no object at { offset }|.
    ENDIF.
    DATA(lv_start) = offset + lv_obj + 3.

    IF lv_stream >= 0.
      result-is_stream = abap_true.
      result-text = text( off = lv_start
                          len = lv_stream - lv_start ).
      DATA(lv_dict_length) = lv_stream - lv_start.
      lv_hex = mv_content+lv_start(lv_dict_length).
      result-hex = lv_hex.
      " the data starts after the end of the line of the keyword
      DATA(lv_data) = lv_stream + 6.
      IF text( off = lv_data len = 1 ) = |\r|.
        lv_data = lv_data + 1.
      ENDIF.
      IF text( off = lv_data len = 1 ) = |\n|.
        lv_data = lv_data + 1.
      ENDIF.
      deeper( ).
      DATA(lv_length_text) = resolve( dict_value( dict = result-text
                                                  key  = `Length` ) ).
      mv_depth = mv_depth - 1.
      DATA lv_length TYPE i.
      lv_length_text = condense( lv_length_text ).
      IF lv_length_text CO `0123456789` AND lv_length_text IS NOT INITIAL AND strlen( lv_length_text ) < 10.
        lv_length = lv_length_text.
      ENDIF.
      IF lv_length <= 0 OR lv_length > xstrlen( mv_content ) - lv_data.
        " a wrong length: up to endstream
        DATA(lv_endstream) = find_bytes( val = `endstream`
                                         off = lv_data ).
        IF lv_endstream < 0.
          damaged( |PDF: the file is damaged (the stream at { offset } has no end)| ).
        ENDIF.
        lv_length = lv_endstream - lv_data.
        " a length of 0 that is right: nothing but the end of a line is there
        IF lv_length_text = `0` AND ( lv_length = 1 OR lv_length = 2 ).
          DATA(lv_gap) = text( off = lv_data
                               len = lv_length ).
          IF lv_gap CO |\r\n|.
            lv_length = 0.
          ENDIF.
        ENDIF.
      ENDIF.
      IF lv_length > 0.
        result-data = mv_content+lv_data(lv_length).
      ENDIF.
      " a copy of the stream says how long it is
      IF lv_length_text <> |{ lv_length }|.
        value_range( EXPORTING dict = result-text
                               key  = `Length`
                     IMPORTING off  = lv_off
                               len  = lv_len ).
        IF lv_len > 0.
          result-text = replace( val  = result-text
                                 off  = lv_off
                                 len  = lv_len
                                 with = |{ lv_length }| ).
          result-hex = replace( val  = result-hex
                                off  = lv_off * 2
                                len  = lv_len * 2
                                with = zabapdoc_cl_adoc_pdf_writer=>hex( |{ lv_length }| ) ).
        ENDIF.
      ENDIF.
    ELSE.
      result-text = text( off = lv_start
                          len = lv_end - lv_start ).
      DATA(lv_value_length) = lv_end - lv_start.
      lv_hex = mv_content+lv_start(lv_value_length).
      result-hex = lv_hex.
    ENDIF.

  ENDMETHOD.

  METHOD object.

    DATA lv_first TYPE i.
    DATA lv_hex   TYPE string.

    ASSIGN mt_entry[ num = num ] TO FIELD-SYMBOL(<entry>).
    IF <entry> IS NOT ASSIGNED OR <entry>-kind = 0.
      result-text = `null`.
      result-hex = zabapdoc_cl_adoc_pdf_writer=>hex( `null` ).
      RETURN.
    ENDIF.
    IF <entry>-kind = 1.
      result = object_at( <entry>-offset ).
      RETURN.
    ENDIF.

    " in an object stream: pairs of number and offset, then the objects
    DATA(lv_stream) = <entry>-stream.
    DATA(lv_index) = <entry>-index.
    deeper( ).
    DATA(ls_stream) = object( lv_stream ).
    mv_depth = mv_depth - 1.
    DATA(lv_data) = decode( ls_stream ).
    lv_first = integer( dict_value( dict = ls_stream-text
                                    key  = `First` ) ).
    DATA(lt_head) = tokens( text_of( data = lv_data
                                     off  = 0
                                     len  = lv_first ) ).
    DATA(lv_pair) = lv_index * 2 + 1.
    IF lv_pair + 1 > lines( lt_head ).
      result-text = `null`.
      result-hex = zabapdoc_cl_adoc_pdf_writer=>hex( `null` ).
      RETURN.
    ENDIF.
    DATA(lv_off) = lv_first + integer( lt_head[ lv_pair + 1 ]-text ).
    DATA(lv_next) = xstrlen( lv_data ).
    IF lv_pair + 3 <= lines( lt_head ).
      lv_next = lv_first + integer( lt_head[ lv_pair + 3 ]-text ).
    ENDIF.
    IF lv_off < 0 OR lv_next < lv_off OR lv_next > xstrlen( lv_data ).
      damaged( |PDF: the file is damaged (object { num } is not in its object stream)| ).
    ENDIF.
    result-text = text_of( data = lv_data
                           off  = lv_off
                           len  = lv_next - lv_off ).
    DATA(lv_object_length) = lv_next - lv_off.
    lv_hex = lv_data+lv_off(lv_object_length).
    result-hex = lv_hex.

  ENDMETHOD.

  METHOD deeper.

    mv_depth = mv_depth + 1.
    IF mv_depth > 20.
      damaged( `PDF: the file is damaged (an object refers back to itself)` ).
    ENDIF.

  ENDMETHOD.

  METHOD decode.

    DATA lv_row     TYPE i.
    DATA lv_columns TYPE i.
    DATA lv_bits    TYPE i.
    DATA lv_colors  TYPE i VALUE 1.
    DATA lv_pixel   TYPE i.

    result = object-data.
    DATA(lv_filter) = resolve( dict_value( dict = object-text
                                           key  = `Filter` ) ).
    " a stream of no bytes is empty whatever its filter: qpdf writes the
    " content of a blank page and an attached file without content that
    " way, and no bytes are no zlib stream
    IF lv_filter IS INITIAL OR result IS INITIAL.
      RETURN.
    ENDIF.
    " one filter or several, undone in the order they are named: deflated
    " and then written in ASCII85 is what reportlab does with every stream
    DATA(lv_inflated) = abap_false.
    LOOP AT tokens( lv_filter ) INTO DATA(ls_filter) WHERE kind = `M`.
      CASE ls_filter-text.
        WHEN `/FlateDecode` OR `/Fl`.
          result = zabapdoc_cl_adoc_pdf_context=>zlib_decompress( result ).
          lv_inflated = abap_true.
        WHEN `/ASCII85Decode` OR `/A85`.
          result = ascii85( result ).
        WHEN `/ASCIIHexDecode` OR `/AHx`.
          result = ascii_hex( result ).
        WHEN OTHERS.
          RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
            EXPORTING
              val = |PDF: a stream with the filter { condense( translate( val = lv_filter from = `[]` to = `  ` ) ) } cannot be read|.
      ENDCASE.
    ENDLOOP.
    IF lv_inflated = abap_false.
      RETURN.
    ENDIF.

    " a PNG predictor: every row starts with its filter byte
    DATA(lv_parms) = resolve( dict_value( dict = object-text
                                          key  = `DecodeParms` ) ).
    " of several filters only the deflated one has parameters: [null << >>]
    DATA(lv_dict) = find( val = lv_parms
                          sub = `<<` ).
    IF lv_dict > 0.
      lv_parms = substring( val = lv_parms
                            off = lv_dict ).
    ENDIF.
    IF lv_parms IS INITIAL OR dict_value( dict = lv_parms key = `Predictor` ) IS INITIAL
        OR integer( dict_value( dict = lv_parms key = `Predictor` ) ) < 10.
      RETURN.
    ENDIF.
    " the bytes of a row, and those of a pixel - one at least
    lv_columns = 1.
    IF dict_value( dict = lv_parms key = `Columns` ) IS NOT INITIAL.
      lv_columns = integer( dict_value( dict = lv_parms key = `Columns` ) ).
    ENDIF.
    lv_bits = 8.
    IF dict_value( dict = lv_parms key = `BitsPerComponent` ) IS NOT INITIAL.
      lv_bits = integer( dict_value( dict = lv_parms key = `BitsPerComponent` ) ).
    ENDIF.
    IF dict_value( dict = lv_parms key = `Colors` ) IS NOT INITIAL.
      lv_colors = integer( dict_value( dict = lv_parms key = `Colors` ) ).
    ENDIF.
    IF lv_bits < 1 OR lv_bits > 16 OR lv_colors < 1 OR lv_colors > 32 OR lv_columns < 1.
      damaged( `PDF: the file is damaged (the parameters of a stream are out of range)` ).
    ENDIF.
    lv_bits = lv_bits * lv_colors.
    IF lv_columns > xstrlen( result ) * 8 DIV lv_bits.
      damaged( `PDF: the file is damaged (a stream is shorter than a row of it)` ).
    ENDIF.
    lv_pixel = nmax( val1 = 1
                     val2 = lv_bits DIV 8 ).
    lv_columns = ( lv_columns * lv_bits + 7 ) DIV 8.
    DATA lt_prev TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    DATA lt_now  TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    DATA lt_out  TYPE string_table.
    DATA lv_x    TYPE x LENGTH 1.
    DATA lv_filter_type TYPE i.
    DATA lv_value TYPE i.
    DATA lv_a TYPE i.
    DATA lv_b TYPE i.
    DATA lv_c TYPE i.
    DO lv_columns TIMES.
      INSERT 0 INTO TABLE lt_prev.
    ENDDO.
    DATA(lv_pos) = 0.
    WHILE lv_pos + 1 + lv_columns <= xstrlen( result ).
      lv_x = result+lv_pos(1).
      lv_filter_type = lv_x.
      lv_pos = lv_pos + 1.
      CLEAR lt_now.
      DATA lv_line TYPE string.
      CLEAR lv_line.
      lv_row = 0.
      WHILE lv_row < lv_columns.
        lv_x = result+lv_pos(1).
        lv_value = lv_x.
        lv_a = COND #( WHEN lv_row >= lv_pixel THEN lt_now[ lv_row - lv_pixel + 1 ] ELSE 0 ).
        lv_b = lt_prev[ lv_row + 1 ].
        lv_c = COND #( WHEN lv_row >= lv_pixel THEN lt_prev[ lv_row - lv_pixel + 1 ] ELSE 0 ).
        CASE lv_filter_type.
          WHEN 1.
            lv_value = lv_value + lv_a.
          WHEN 2.
            lv_value = lv_value + lv_b.
          WHEN 3.
            lv_value = lv_value + ( lv_a + lv_b ) DIV 2.
          WHEN 4.
            DATA(lv_p) = lv_a + lv_b - lv_c.
            IF abs( lv_p - lv_a ) <= abs( lv_p - lv_b ) AND abs( lv_p - lv_a ) <= abs( lv_p - lv_c ).
              lv_value = lv_value + lv_a.
            ELSEIF abs( lv_p - lv_b ) <= abs( lv_p - lv_c ).
              lv_value = lv_value + lv_b.
            ELSE.
              lv_value = lv_value + lv_c.
            ENDIF.
        ENDCASE.
        lv_value = lv_value MOD 256.
        INSERT lv_value INTO TABLE lt_now.
        lv_x = lv_value.
        lv_line = lv_line && lv_x.
        lv_pos = lv_pos + 1.
        lv_row = lv_row + 1.
      ENDWHILE.
      INSERT lv_line INTO TABLE lt_out.
      lt_prev = lt_now.
    ENDWHILE.
    result = concat_lines_of( lt_out ).

  ENDMETHOD.

  METHOD ascii85.

    DATA lv_x     TYPE x LENGTH 1.
    DATA lv_code  TYPE i.
    DATA lv_off   TYPE i.
    DATA lv_count TYPE i.
    " five digits of base 85 reach 2^32: more than an integer holds
    DATA lv_value TYPE p LENGTH 8 DECIMALS 0.
    DATA lv_high  TYPE i.
    DATA lv_low   TYPE i.
    DATA lv_group TYPE string.
    DATA lt_out   TYPE string_table.

    DATA(lv_length) = xstrlen( val ).
    WHILE lv_off < lv_length.
      lv_x = val+lv_off(1).
      lv_code = lv_x.
      lv_off = lv_off + 1.
      " white space between the characters; ~ of the end mark ~>
      IF lv_code = 32 OR lv_code = 10 OR lv_code = 13 OR lv_code = 9 OR lv_code = 12 OR lv_code = 0.
        CONTINUE.
      ENDIF.
      IF lv_code = 126.
        EXIT.
      ENDIF.
      IF lv_code = 122 AND lv_count = 0.
        INSERT `00000000` INTO TABLE lt_out.
        CONTINUE.
      ENDIF.
      IF lv_code < 33 OR lv_code > 117.
        damaged( `PDF: the file is damaged (a stream in ASCII85 has a character that is none of it)` ).
      ENDIF.
      lv_value = lv_value * 85 + lv_code - 33.
      lv_count = lv_count + 1.
      IF lv_count = 5.
        IF lv_value > 4294967295.
          damaged( `PDF: the file is damaged (a stream in ASCII85 has a group out of range)` ).
        ENDIF.
        lv_high = lv_value DIV 65536.
        lv_low = lv_value MOD 65536.
        INSERT zabapdoc_cl_adoc_pdf_writer=>hex_word( lv_high ) && zabapdoc_cl_adoc_pdf_writer=>hex_word( lv_low )
               INTO TABLE lt_out.
        lv_value = 0.
        lv_count = 0.
      ENDIF.
    ENDWHILE.

    " a last group of two to four characters: filled up with u, and one
    " byte less than it has characters
    IF lv_count = 1.
      damaged( `PDF: the file is damaged (a stream in ASCII85 ends with a single character)` ).
    ENDIF.
    IF lv_count > 1.
      DO 5 - lv_count TIMES.
        lv_value = lv_value * 85 + 84.
      ENDDO.
      IF lv_value > 4294967295.
        damaged( `PDF: the file is damaged (a stream in ASCII85 has a group out of range)` ).
      ENDIF.
      lv_high = lv_value DIV 65536.
      lv_low = lv_value MOD 65536.
      lv_group = zabapdoc_cl_adoc_pdf_writer=>hex_word( lv_high ) && zabapdoc_cl_adoc_pdf_writer=>hex_word( lv_low ).
      INSERT substring( val = lv_group
                        len = ( lv_count - 1 ) * 2 ) INTO TABLE lt_out.
    ENDIF.
    result = concat_lines_of( lt_out ).

  ENDMETHOD.

  METHOD ascii_hex.

    " every byte that is no printable ASCII is a blank in the text
    DATA(lv_text) = text_of( data = val
                             off  = 0
                             len  = xstrlen( val ) ).
    DATA(lv_end) = find( val = lv_text
                         sub = `>` ).
    IF lv_end >= 0.
      lv_text = substring( val = lv_text
                           len = lv_end ).
    ENDIF.
    lv_text = to_upper( translate( val  = lv_text
                                   from = |\r\n|
                                   to   = `  ` ) ).
    lv_text = replace( val  = lv_text
                       sub  = ` `
                       with = ``
                       occ  = 0 ).
    IF lv_text CN `0123456789ABCDEF`.
      damaged( `PDF: the file is damaged (a stream of /ASCIIHexDecode has a character that is no hex digit)` ).
    ENDIF.
    " a last digit alone has a 0 behind it
    IF strlen( lv_text ) MOD 2 = 1.
      lv_text = lv_text && `0`.
    ENDIF.
    result = lv_text.

  ENDMETHOD.

  METHOD resolve.

    DATA(lv_num) = ref( val ).
    IF lv_num = 0.
      result = val.
      RETURN.
    ENDIF.
    result = condense( object( lv_num )-text ).

  ENDMETHOD.

  METHOD collect_pages.

    " a tree that points back at itself must not be followed for ever
    IF depth > 32 OR num = 0.
      RETURN.
    ENDIF.
    DATA(lv_text) = object( num )-text.
    DATA(lv_type) = dict_value( dict = lv_text
                                key  = `Type` ).
    IF lv_type = `/Page`.
      INSERT num INTO TABLE mt_page.
      RETURN.
    ENDIF.
    " a node is there once: two kids that are the node itself are followed
    " a thousand million times otherwise
    IF line_exists( mt_kid[ table_line = num ] ).
      RETURN.
    ENDIF.
    INSERT num INTO TABLE mt_kid.
    DATA(lt_token) = tokens( resolve( dict_value( dict = lv_text
                                                  key  = `Kids` ) ) ).
    DATA(lv_index) = 1.
    WHILE lv_index + 2 <= lines( lt_token ).
      IF lt_token[ lv_index ]-kind = `N` AND lt_token[ lv_index + 2 ]-text = `R`.
        collect_pages( num   = integer( lt_token[ lv_index ]-text )
                       depth = depth + 1 ).
        lv_index = lv_index + 3.
      ELSE.
        lv_index = lv_index + 1.
      ENDIF.
    ENDWHILE.

  ENDMETHOD.

  METHOD inherited.

    DATA(lv_num) = num.
    DO 32 TIMES.
      DATA(lv_text) = object( lv_num )-text.
      result = dict_value( dict = lv_text
                           key  = key ).
      IF result IS NOT INITIAL.
        RETURN.
      ENDIF.
      lv_num = ref( dict_value( dict = lv_text
                                key  = `Parent` ) ).
      IF lv_num = 0.
        RETURN.
      ENDIF.
    ENDDO.

  ENDMETHOD.

  METHOD renumber.

    DATA lt_part TYPE string_table.
    DATA lv_last TYPE i.
    DATA ls_map  TYPE ty_s_map.

    " every n g R: the number in the new file, a new one for an object
    " not copied yet
    DATA(lt_token) = tokens( text ).
    DATA(lv_index) = 1.
    WHILE lv_index + 2 <= lines( lt_token ).
      IF lt_token[ lv_index ]-kind = `N` AND lt_token[ lv_index + 1 ]-kind = `N` AND lt_token[ lv_index + 2 ]-text = `R`.
        DATA(lv_old) = integer( lt_token[ lv_index ]-text ).
        IF line_exists( mt_map[ old = lv_old ] ).
          ls_map = mt_map[ old = lv_old ].
        ELSE.
          ls_map-old = lv_old.
          ls_map-new = writer->reserve( ).
          INSERT ls_map INTO TABLE mt_map.
          INSERT ls_map INTO TABLE mt_queue.
        ENDIF.
        DATA(lv_from) = lt_token[ lv_index ]-off.
        DATA(lv_to) = lt_token[ lv_index + 2 ]-off + 1.
        INSERT substring( val = hex
                          off = lv_last * 2
                          len = ( lv_from - lv_last ) * 2 ) INTO TABLE lt_part.
        INSERT zabapdoc_cl_adoc_pdf_writer=>hex( |{ ls_map-new } 0 R| ) INTO TABLE lt_part.
        lv_last = lv_to.
        lv_index = lv_index + 3.
      ELSE.
        lv_index = lv_index + 1.
      ENDIF.
    ENDWHILE.
    INSERT substring( val = hex
                      off = lv_last * 2 ) INTO TABLE lt_part.
    result = concat_lines_of( lt_part ).

  ENDMETHOD.

  METHOD write.

    DATA lt_data  TYPE string_table.
    DATA lv_hex   TYPE string.

    IF mv_page = 0.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
        EXPORTING
          val = `PDF: no page of the file was chosen`.
    ENDIF.
    DATA(lv_page) = mt_page[ mv_page ].

    " the content: one stream or several, decoded and joined
    DATA(lv_contents) = dict_value( dict = object( lv_page )-text
                                    key  = `Contents` ).
    DATA(lt_token) = tokens( resolve( lv_contents ) ).
    IF ref( lv_contents ) > 0 AND object( ref( lv_contents ) )-is_stream = abap_true.
      lt_token = tokens( lv_contents ).
    ENDIF.
    DATA(lv_index) = 1.
    WHILE lv_index + 2 <= lines( lt_token ).
      IF lt_token[ lv_index ]-kind = `N` AND lt_token[ lv_index + 2 ]-text = `R`.
        DATA(ls_content) = object( integer( lt_token[ lv_index ]-text ) ).
        IF ls_content-is_stream = abap_true.
          lv_hex = decode( ls_content ).
          INSERT lv_hex INTO TABLE lt_data.
          INSERT zabapdoc_cl_adoc_pdf_writer=>hex( |\n| ) INTO TABLE lt_data.
        ENDIF.
        lv_index = lv_index + 3.
      ELSE.
        lv_index = lv_index + 1.
      ENDIF.
    ENDWHILE.
    DATA lv_content TYPE xstring.
    lv_content = concat_lines_of( lt_data ).

    " the resources, of the page or the pages above it, with what they
    " refer to - copied with new numbers
    DATA(lv_resources) = inherited( num = lv_page
                                    key = `Resources` ).
    IF ref( lv_resources ) > 0.
      lv_resources = condense( object( ref( lv_resources ) )-text ).
    ENDIF.
    IF lv_resources IS INITIAL.
      lv_resources = `<< >>`.
    ENDIF.
    CLEAR mt_map.
    CLEAR mt_queue.
    DATA(lv_resources_hex) = renumber( hex    = zabapdoc_cl_adoc_pdf_writer=>hex( lv_resources )
                                       text   = lv_resources
                                       writer = writer ).

    WHILE mt_queue IS NOT INITIAL.
      DATA(ls_next) = mt_queue[ 1 ].
      DELETE mt_queue INDEX 1.
      DATA(ls_object) = object( ls_next-old ).
      " the page tree is not copied: a page of the old file is no page here
      DATA(lv_type) = dict_value( dict = ls_object-text
                                  key  = `Type` ).
      IF lv_type = `/Page` OR lv_type = `/Pages` OR lv_type = `/Catalog`.
        writer->set_raw( id  = ls_next-new
                         hex = zabapdoc_cl_adoc_pdf_writer=>hex( `null` ) ).
        CONTINUE.
      ENDIF.
      lv_hex = renumber( hex    = ls_object-hex
                         text   = ls_object-text
                         writer = writer ).
      IF ls_object-is_stream = abap_true.
        DATA lv_bytes TYPE string.
        lv_bytes = ls_object-data.
        lv_hex = lv_hex && zabapdoc_cl_adoc_pdf_writer=>hex( |stream\n| ) && lv_bytes &&
                 zabapdoc_cl_adoc_pdf_writer=>hex( |\nendstream| ).
      ENDIF.
      writer->set_raw( id  = ls_next-new
                       hex = lv_hex ).
    ENDWHILE.

    " the form, in the size of the page; its resources as copied
    DATA(lv_resources_text) = zabapdoc_cl_adoc_pdf_context=>conv_get_string_by_xstring( CONV xstring( lv_resources_hex ) ).
    DATA(lv_matrix) = mv_matrix.
    IF lv_matrix IS NOT INITIAL.
      lv_matrix = | /Matrix { lv_matrix }|.
    ENDIF.
    result = writer->add_stream( dict    = |/Type /XObject /Subtype /Form /BBox { mv_box }{ lv_matrix } /Resources { lv_resources_text }|
                                 content = lv_content ).

  ENDMETHOD.

  METHOD attachments.

    DATA(lo_reader) = NEW zabapdoc_cl_adoc_pdf_reader( content = content
                                                       page    = 0 ).
    DATA(ls_catalog) = lo_reader->part( lo_reader->mv_root ).

    " the name tree first: it has the names a viewer lists
    DATA(ls_names) = lo_reader->part_of( dict = ls_catalog
                                         key  = `Names` ).
    IF ls_names-text IS NOT INITIAL.
      DATA(lv_tree) = dict_value( dict = ls_names-text
                                  key  = `EmbeddedFiles` ).
      IF lv_tree IS NOT INITIAL.
        lo_reader->name_tree( EXPORTING node   = lo_reader->part_of( dict = ls_names
                                                                     key  = `EmbeddedFiles` )
                                        num    = ref( lv_tree )
                                        depth  = 0
                              CHANGING  result = result ).
      ENDIF.
    ENDIF.

    " then the associated files of the document (PDF/A-3) that it does not have
    DATA(ls_af) = lo_reader->part_of( dict = ls_catalog
                                      key  = `AF` ).
    IF ls_af-text IS NOT INITIAL.
      LOOP AT elements( ls_af ) INTO DATA(ls_element).
        DATA(lv_num) = ref( ls_element-text ).
        lo_reader->file_spec( EXPORTING spec   = COND #( WHEN lv_num > 0 THEN lo_reader->part( lv_num ) ELSE ls_element )
                              CHANGING  result = result ).
      ENDLOOP.
    ENDIF.

  ENDMETHOD.

  METHOD part.

    DATA(ls_object) = object( num ).
    result-text = ls_object-text.
    result-hex = ls_object-hex.

  ENDMETHOD.

  METHOD part_of.

    DATA lv_off TYPE i.
    DATA lv_len TYPE i.

    " as dict_value( ), with the bytes of the value as well
    value_range( EXPORTING dict = dict-text
                           key  = key
                 IMPORTING off  = lv_off
                           len  = lv_len ).
    IF lv_off < 0.
      RETURN.
    ENDIF.
    IF lv_len < 0.
      " the key is there, its value is not: brackets that do not close
      damaged( |PDF: the value of /{ key } is damaged| ).
    ENDIF.
    result-text = substring( val = dict-text
                             off = lv_off
                             len = lv_len ).
    DATA(lv_num) = ref( result-text ).
    IF lv_num > 0.
      result = part( lv_num ).
      RETURN.
    ENDIF.
    result-hex = substring( val = dict-hex
                            off = lv_off * 2
                            len = lv_len * 2 ).

  ENDMETHOD.

  METHOD elements.

    DATA lv_depth TYPE i.
    DATA lv_start TYPE i.
    DATA ls_part  TYPE ty_s_part.

    DATA(lt_token) = tokens( val-text ).
    IF lt_token IS INITIAL OR lt_token[ 1 ]-kind <> `A` OR lt_token[ lines( lt_token ) ]-kind <> `B`.
      damaged( |PDF: an array was expected, not { substring( val = val-text len = nmin( val1 = 40 val2 = strlen( val-text ) ) ) }| ).
    ENDIF.

    DATA(lv_index) = 2.
    WHILE lv_index < lines( lt_token ).
      DATA(ls_token) = lt_token[ lv_index ].
      lv_start = lv_index.
      " n g R is one element
      DATA(ls_second) = VALUE ty_s_token( lt_token[ lv_index + 1 ] OPTIONAL ).
      DATA(ls_third) = VALUE ty_s_token( lt_token[ lv_index + 2 ] OPTIONAL ).
      DATA(lv_ref) = xsdbool( ls_token-kind = `N` AND ls_second-kind = `N` AND ls_third-text = `R` ).
      IF ls_token-kind = `A` OR ls_token-kind = `D`.
        " a value in brackets, up to the one that closes it
        lv_depth = 0.
        WHILE lv_index < lines( lt_token ).
          DATA(lv_kind) = lt_token[ lv_index ]-kind.
          CASE lv_kind.
            WHEN `A` OR `D`.
              lv_depth = lv_depth + 1.
            WHEN `B` OR `E`.
              lv_depth = lv_depth - 1.
          ENDCASE.
          IF lv_depth = 0.
            EXIT.
          ENDIF.
          lv_index = lv_index + 1.
        ENDWHILE.
        IF lv_depth <> 0.
          damaged( `PDF: an array is not closed` ).
        ENDIF.
      ELSEIF ls_token-kind = `B` OR ls_token-kind = `E`.
        damaged( `PDF: an array is damaged` ).
      ELSEIF lv_ref = abap_true.
        lv_index = lv_index + 2.
      ENDIF.
      DATA(lv_off) = lt_token[ lv_start ]-off.
      DATA(lv_len) = lt_token[ lv_index ]-off + lt_token[ lv_index ]-len - lv_off.
      ls_part-text = substring( val = val-text
                                off = lv_off
                                len = lv_len ).
      ls_part-hex = substring( val = val-hex
                               off = lv_off * 2
                               len = lv_len * 2 ).
      INSERT ls_part INTO TABLE result.
      lv_index = lv_index + 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD name_tree.

    " a tree that points back at itself, or deeper than any real one
    IF depth > 32 OR ( num > 0 AND line_exists( mt_node[ table_line = num ] ) ).
      damaged( `PDF: the name tree of the embedded files is damaged - it refers back to itself` ).
    ENDIF.
    IF num > 0.
      INSERT num INTO TABLE mt_node.
    ENDIF.
    DATA(lt_token) = tokens( node-text ).
    IF lt_token IS INITIAL OR lt_token[ 1 ]-kind <> `D`.
      damaged( `PDF: a node of the name tree of the embedded files is no dictionary` ).
    ENDIF.

    " the leaves: pairs of a name and a file specification
    DATA(ls_names) = part_of( dict = node
                              key  = `Names` ).
    IF ls_names-text IS NOT INITIAL.
      DATA(lt_element) = elements( ls_names ).
      IF lines( lt_element ) MOD 2 <> 0.
        damaged( `PDF: the name tree of the embedded files has a name without a file` ).
      ENDIF.
      DATA(lv_index) = 1.
      WHILE lv_index < lines( lt_element ).
        DATA(ls_key) = lt_element[ lv_index ].
        DATA(ls_value) = lt_element[ lv_index + 1 ].
        IF ls_key-text IS INITIAL OR ( ls_key-text(1) <> `(` AND ls_key-text(1) <> `<` ).
          damaged( `PDF: a name of the name tree of the embedded files is no string` ).
        ENDIF.
        DATA(lv_num) = ref( ls_value-text ).
        IF lv_num > 0.
          ls_value = part( lv_num ).
        ELSEIF condense( ls_value-text ) NP `<<*`.
          damaged( `PDF: a name of the name tree of the embedded files has no file specification` ).
        ENDIF.
        file_spec( EXPORTING spec   = ls_value
                   CHANGING  result = result ).
        lv_index = lv_index + 2.
      ENDWHILE.
    ENDIF.

    " the nodes below: references only
    DATA(ls_kids) = part_of( dict = node
                             key  = `Kids` ).
    IF ls_kids-text IS NOT INITIAL.
      LOOP AT elements( ls_kids ) INTO DATA(ls_kid).
        lv_num = ref( ls_kid-text ).
        IF lv_num = 0.
          damaged( `PDF: a node of the name tree of the embedded files is no reference` ).
        ENDIF.
        name_tree( EXPORTING node   = part( lv_num )
                             num    = lv_num
                             depth  = depth + 1
                   CHANGING  result = result ).
      ENDLOOP.
    ENDIF.

  ENDMETHOD.

  METHOD file_spec.

    DATA ls_attachment TYPE ty_s_attachment.

    DATA(lt_token) = tokens( spec-text ).
    IF lt_token IS INITIAL OR lt_token[ 1 ]-kind <> `D`.
      damaged( `PDF: a file specification of an embedded file is no dictionary` ).
    ENDIF.

    " the embedded file: /UF or /F of /EF - none, and it is a file outside
    DATA(lv_ef) = dict_value( dict = spec-text
                              key  = `EF` ).
    IF lv_ef IS INITIAL.
      RETURN.
    ENDIF.
    lv_ef = resolve( lv_ef ).
    DATA(lv_num) = ref( dict_value( dict = lv_ef
                                    key  = `UF` ) ).
    IF lv_num = 0.
      lv_num = ref( dict_value( dict = lv_ef
                                key  = `F` ) ).
    ENDIF.
    IF lv_num = 0.
      damaged( `PDF: the embedded file of a file specification is no reference` ).
    ENDIF.
    IF line_exists( mt_file[ table_line = lv_num ] ).
      RETURN.
    ENDIF.
    DATA(ls_stream) = object( lv_num ).
    IF ls_stream-is_stream = abap_false.
      damaged( |PDF: the embedded file { lv_num } 0 R is no stream| ).
    ENDIF.
    INSERT lv_num INTO TABLE mt_file.

    ls_attachment-name = string_value( part_of( dict = spec
                                                key  = `UF` ) ).
    IF ls_attachment-name IS INITIAL.
      ls_attachment-name = string_value( part_of( dict = spec
                                                  key  = `F` ) ).
    ENDIF.
    ls_attachment-description = string_value( part_of( dict = spec
                                                       key  = `Desc` ) ).
    ls_attachment-relationship = name_value( dict_value( dict = spec-text
                                                         key  = `AFRelationship` ) ).
    ls_attachment-mime = name_value( dict_value( dict = ls_stream-text
                                                 key  = `Subtype` ) ).
    ls_attachment-content = decode( ls_stream ).
    INSERT ls_attachment INTO TABLE result.

  ENDMETHOD.

  METHOD string_value.

    DATA lt_byte TYPE string_table.
    DATA lv_x    TYPE x LENGTH 1.
    DATA lv_code TYPE i.
    DATA lv_bytes TYPE xstring.

    DATA(lv_text) = condense( val-text ).
    IF lv_text IS INITIAL OR ( lv_text(1) <> `<` AND lv_text(1) <> `(` ).
      RETURN.
    ENDIF.

    IF lv_text(1) = `<`.
      " hex digits, white space between them; a last odd digit is followed by 0
      DATA lv_hex TYPE string.
      DATA(lv_digits) = to_upper( lv_text ).
      DATA(lv_pos) = 1.
      WHILE lv_pos < strlen( lv_digits ) - 1.
        IF lv_digits+lv_pos(1) CA `0123456789ABCDEF`.
          lv_hex = lv_hex && lv_digits+lv_pos(1).
        ENDIF.
        lv_pos = lv_pos + 1.
      ENDWHILE.
      IF strlen( lv_hex ) MOD 2 = 1.
        lv_hex = lv_hex && `0`.
      ENDIF.
      lv_bytes = lv_hex.
    ELSE.
      " the bytes between the brackets, with the escapes of the backslash
      DATA lv_all TYPE xstring.
      lv_all = val-hex.
      DATA(lv_start) = find( val = val-text
                             sub = `(` ).
      DATA(lv_end) = find( val = val-text
                           sub = `)`
                           occ = -1 ).
      DATA(lv_off) = lv_start + 1.
      WHILE lv_off < lv_end.
        lv_x = lv_all+lv_off(1).
        lv_code = lv_x.
        lv_off = lv_off + 1.
        IF lv_code = 92 AND lv_off < lv_end.
          lv_x = lv_all+lv_off(1).
          lv_code = lv_x.
          lv_off = lv_off + 1.
          CASE lv_code.
            " \n, \r, \t, \b and \f
            WHEN 110.
              lv_code = 10.
            WHEN 114.
              lv_code = 13.
            WHEN 116.
              lv_code = 9.
            WHEN 98.
              lv_code = 8.
            WHEN 102.
              lv_code = 12.
            WHEN 10 OR 13.
              " a line continued: neither the backslash nor the line end
              IF lv_code = 13 AND lv_off < lv_end.
                lv_x = lv_all+lv_off(1).
                IF lv_x = '0A'.
                  lv_off = lv_off + 1.
                ENDIF.
              ENDIF.
              CONTINUE.
            WHEN 48 OR 49 OR 50 OR 51 OR 52 OR 53 OR 54 OR 55.
              " up to three octal digits
              lv_code = lv_code - 48.
              DO 2 TIMES.
                IF lv_off >= lv_end.
                  EXIT.
                ENDIF.
                lv_x = lv_all+lv_off(1).
                IF lv_x < '30' OR lv_x > '37'.
                  EXIT.
                ENDIF.
                lv_code = lv_code * 8 + lv_x - 48.
                lv_off = lv_off + 1.
              ENDDO.
              lv_code = lv_code MOD 256.
          ENDCASE.
        ENDIF.
        lv_x = lv_code.
        INSERT CONV string( lv_x ) INTO TABLE lt_byte.
      ENDWHILE.
      lv_bytes = concat_lines_of( lt_byte ).
    ENDIF.

    DATA(lv_length) = xstrlen( lv_bytes ).
    IF lv_length >= 2 AND lv_bytes(2) = 'FEFF'.
      " UTF-16BE, a pair of surrogates one character
      DATA lv_word TYPE x LENGTH 2.
      DATA lv_low  TYPE i.
      lv_off = 2.
      WHILE lv_off + 1 < lv_length.
        lv_word = lv_bytes+lv_off(2).
        lv_code = lv_word.
        lv_off = lv_off + 2.
        IF lv_code >= 55296 AND lv_code <= 56319 AND lv_off + 1 < lv_length.
          lv_word = lv_bytes+lv_off(2).
          lv_low = lv_word.
          IF lv_low >= 56320 AND lv_low <= 57343.
            lv_code = 65536 + ( lv_code - 55296 ) * 1024 + ( lv_low - 56320 ).
            lv_off = lv_off + 2.
          ENDIF.
        ENDIF.
        result = result && zabapdoc_cl_adoc_pdf_font_std=>char( lv_code ).
      ENDWHILE.
    ELSEIF lv_length >= 3 AND lv_bytes(3) = 'EFBBBF'.
      lv_bytes = lv_bytes+3.
      result = zabapdoc_cl_adoc_pdf_context=>conv_get_string_by_xstring( lv_bytes ).
    ELSE.
      " PDFDocEncoding: Latin-1 but for 18-1F and 80-A0 (ISO 32000-1, annex D)
      DATA(lt_doc) = VALUE string_table( ( `728 711 710 729 733 731 730 732` )
                                         ( `8226 8224 8225 8230 8212 8211 402 8260 8249 8250 8722 8240 8222 8220 8221 8216` )
                                         ( `8217 8218 8482 64257 64258 321 338 352 376 381 305 322 339 353 382 65533 8364` ) ).
      SPLIT concat_lines_of( table = lt_doc sep = ` ` ) AT ` ` INTO TABLE DATA(lt_code).
      lv_off = 0.
      WHILE lv_off < lv_length.
        lv_x = lv_bytes+lv_off(1).
        lv_code = lv_x.
        IF lv_code >= 24 AND lv_code <= 31.
          lv_code = lt_code[ lv_code - 23 ].
        ELSEIF lv_code >= 128 AND lv_code <= 160.
          lv_code = lt_code[ lv_code - 119 ].
        ENDIF.
        result = result && zabapdoc_cl_adoc_pdf_font_std=>char( lv_code ).
        lv_off = lv_off + 1.
      ENDWHILE.
    ENDIF.

  ENDMETHOD.

  METHOD name_value.

    DATA lv_hex TYPE string.

    DATA(lv_name) = condense( val ).
    IF lv_name IS INITIAL OR lv_name(1) <> `/`.
      RETURN.
    ENDIF.
    lv_name = substring( val = lv_name
                         off = 1 ).
    IF lv_name NS `#`.
      result = lv_name.
      RETURN.
    ENDIF.
    " #xx is a byte; the bytes are UTF-8
    DATA(lv_off) = 0.
    WHILE lv_off < strlen( lv_name ).
      IF lv_name+lv_off(1) = `#` AND lv_off + 2 < strlen( lv_name )
          AND to_upper( substring( val = lv_name off = lv_off + 1 len = 2 ) ) CO `0123456789ABCDEF`.
        lv_hex = lv_hex && to_upper( substring( val = lv_name off = lv_off + 1 len = 2 ) ).
        lv_off = lv_off + 3.
      ELSE.
        lv_hex = lv_hex && zabapdoc_cl_adoc_pdf_writer=>hex( substring( val = lv_name off = lv_off len = 1 ) ).
        lv_off = lv_off + 1.
      ENDIF.
    ENDWHILE.
    result = zabapdoc_cl_adoc_pdf_context=>conv_get_string_by_xstring( CONV xstring( lv_hex ) ).

  ENDMETHOD.

  METHOD damaged.

    RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
      EXPORTING
        val = val.

  ENDMETHOD.

ENDCLASS.
