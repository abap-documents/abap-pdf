CLASS zabapdoc_cl_adoc_pdf_svg DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE.

  PUBLIC SECTION.

    " A picture in the SVG format on a page: drawn as what it is - lines,
    " curves and fillings - and not as pixels, so a logo is sharp at
    " every size.
    "
    "   DATA(lo_svg) = zabapdoc_cl_adoc_pdf_svg=>create( lv_svg ).
    "   lo_svg->draw( pdf  = lo_pdf
    "                 page = lo_page
    "                 x    = 20
    "                 y    = 20
    "                 w    = 60 ).
    "
    " What is drawn: path with all its commands (curves and arcs too),
    " rect, circle, ellipse, line, polyline and polygon; text in
    " Helvetica; groups and their transform; fill, stroke, stroke-width
    " and opacity, as attributes or in a style attribute.
    "
    " What is not: gradients and patterns (nothing is filled), clip
    " paths, masks, filters, pictures inside the picture, use, style
    " sheets, the even-odd rule. skipped( ) names what a picture has of
    " them. The text is read with string handling of its own - no XML
    " library is needed.

    "! The bytes are an SVG file: a text that has an svg element - and no
    "! PNG or JPEG file
    CLASS-METHODS is_svg
      IMPORTING
        val           TYPE xstring
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! A picture. Raises when the text has no svg element
    "! @parameter val | the SVG file as text
    CLASS-METHODS create
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_cl_adoc_pdf_svg.

    "! The width of the picture in its own units: of its viewBox, or its
    "! width attribute
    METHODS width
      RETURNING
        VALUE(result) TYPE f.

    "! The height of the picture in its own units
    METHODS height
      RETURNING
        VALUE(result) TYPE f.

    "! Draws the picture into a box of a page
    "! @parameter pdf  | the document of the page
    "! @parameter page | the page
    "! @parameter x    | the left edge
    "! @parameter y    | the top edge
    "! @parameter w    | the width; 0 for what the height makes of it
    "! @parameter h    | the height; 0 for what the width makes of it.
    "!                   Without both a unit of the picture is 1/96 inch
    "! @parameter font | the font of its texts; Helvetica and its cuts
    "!                   without
    METHODS draw
      IMPORTING
        pdf  TYPE REF TO zabapdoc_cl_adoc_pdf
        page TYPE REF TO zabapdoc_cl_adoc_pdf_page
        x    TYPE numeric
        y    TYPE numeric
        w    TYPE numeric DEFAULT 0
        h    TYPE numeric DEFAULT 0
        font TYPE REF TO zabapdoc_if_adoc_pdf_font OPTIONAL.

    "! What the picture has and the page has not, each once: gradient,
    "! clipPath, mask, filter, pattern, image, use, style
    METHODS skipped
      RETURNING
        VALUE(result) TYPE string_table.

  PROTECTED SECTION.

  PRIVATE SECTION.

    CONSTANTS:
      BEGIN OF cs_kind,
        open  TYPE string VALUE `O`,
        close TYPE string VALUE `C`,
        "! an element without content: &lt;path ... /&gt;
        empty TYPE string VALUE `E`,
        text  TYPE string VALUE `T`,
      END OF cs_kind.

    " The file as a list of its tags and texts, in the order of the text
    TYPES:
      BEGIN OF ty_s_tag,
        kind  TYPE string,
        "! in lower case, without a prefix
        name  TYPE string,
        "! the attributes as they are written, a blank in front
        attrs TYPE string,
        text  TYPE string,
      END OF ty_s_tag.
    TYPES ty_t_tag TYPE STANDARD TABLE OF ty_s_tag WITH EMPTY KEY.

    " How an element is drawn: what its groups hand down, and its own.
    " A point x, y of the picture is a * x + c * y + e, b * x + d * y + f
    " on the page
    TYPES:
      BEGIN OF ty_s_state,
        a            TYPE f,
        b            TYPE f,
        c            TYPE f,
        d            TYPE f,
        e            TYPE f,
        f            TYPE f,
        "! RRGGBB; empty for none
        fill         TYPE string,
        stroke       TYPE string,
        "! in the units of the picture
        stroke_width TYPE f,
        opacity      TYPE f,
        font_size    TYPE f,
        bold         TYPE abap_bool,
        italic       TYPE abap_bool,
        "! start, middle or end
        anchor       TYPE string,
        hidden       TYPE abap_bool,
      END OF ty_s_state.
    TYPES ty_t_state TYPE STANDARD TABLE OF ty_s_state WITH EMPTY KEY.

    TYPES ty_t_number TYPE STANDARD TABLE OF f WITH EMPTY KEY.

    " A path on its way to the page: the commands of a d attribute and
    " their numbers
    TYPES:
      BEGIN OF ty_s_token,
        command TYPE string,
        number  TYPE f,
      END OF ty_s_token.
    TYPES ty_t_token TYPE STANDARD TABLE OF ty_s_token WITH EMPTY KEY.

    DATA mt_tag     TYPE ty_t_tag.
    DATA mt_skipped TYPE string_table.
    "! the picture was drawn once: what it has that a page has not is known
    DATA mv_drawn   TYPE abap_bool.
    "! the viewBox: where the picture starts and how large it is
    DATA mv_left    TYPE f.
    DATA mv_top     TYPE f.
    DATA mv_width   TYPE f.
    DATA mv_height  TYPE f.

    " while a picture is drawn
    DATA mo_pdf     TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA mo_page    TYPE REF TO zabapdoc_cl_adoc_pdf_page.
    DATA mo_font    TYPE REF TO zabapdoc_if_adoc_pdf_font.
    DATA ms_state   TYPE ty_s_state.

    "! The tags of the text
    METHODS scan
      IMPORTING
        val TYPE string.

    "! The value of an attribute; empty when the tag has none
    CLASS-METHODS attribute
      IMPORTING
        attrs         TYPE string
        name          TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! The value of a property: in the style attribute, or as an attribute
    CLASS-METHODS property
      IMPORTING
        attrs         TYPE string
        name          TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! The numbers of a text: 10, -2.5 1e3 .5.5
    CLASS-METHODS numbers
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE ty_t_number.

    "! The first number of a text, without its unit; 0 for none
    CLASS-METHODS number
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE f.

    "! A number as it is written
    CLASS-METHODS to_number
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE f.

    "! A colour as RRGGBB: #fa0, #ffaa00, rgb(255,170,0), a name; empty
    "! for none and for what is no colour
    METHODS color
      IMPORTING
        val           TYPE string
        inherited     TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! Two hexadecimal digits of a number from 0 to 255
    CLASS-METHODS hex
      IMPORTING
        val           TYPE numeric
      RETURNING
        VALUE(result) TYPE string.

    "! The state of an element: what its parent hands down, and its own
    METHODS state_of
      IMPORTING
        parent        TYPE ty_s_state
        attrs         TYPE string
      RETURNING
        VALUE(result) TYPE ty_s_state.

    "! A state with the transformations of a transform attribute
    CLASS-METHODS transformed
      IMPORTING
        state         TYPE ty_s_state
        transform     TYPE string
      RETURNING
        VALUE(result) TYPE ty_s_state.

    "! A state with one more transformation: the point is transformed by
    "! it first, then by the state
    CLASS-METHODS multiplied
      IMPORTING
        state         TYPE ty_s_state
        a             TYPE numeric
        b             TYPE numeric
        c             TYPE numeric
        d             TYPE numeric
        e             TYPE numeric
        f             TYPE numeric
      RETURNING
        VALUE(result) TYPE ty_s_state.

    "! One element with the state ms_state
    METHODS shape
      IMPORTING
        name  TYPE string
        attrs TYPE string.

    "! The commands and numbers of a d attribute
    CLASS-METHODS tokens
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE ty_t_token.

    "! The numbers of an arc with a blank behind each of its two flags: a
    "! flag is one digit, and what follows may stand right behind it -
    "! `5 5 0 015 5` is `5 5 0 0 1 5 5`
    CLASS-METHODS arc_flags
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! The path of a d attribute, on the page
    METHODS path
      IMPORTING
        val TYPE string.

    METHODS move
      IMPORTING
        x TYPE numeric
        y TYPE numeric.

    METHODS line
      IMPORTING
        x TYPE numeric
        y TYPE numeric.

    METHODS curve
      IMPORTING
        x1 TYPE numeric
        y1 TYPE numeric
        x2 TYPE numeric
        y2 TYPE numeric
        x3 TYPE numeric
        y3 TYPE numeric.

    "! An arc of an ellipse from a point to another one, as curves
    "! @parameter rx    | the radii
    "! @parameter angle | how the ellipse is turned, in degrees
    "! @parameter large | the longer one of the two arcs
    "! @parameter sweep | in the direction of growing angles
    METHODS arc
      IMPORTING
        x1    TYPE numeric
        y1    TYPE numeric
        rx    TYPE numeric
        ry    TYPE numeric
        angle TYPE numeric
        large TYPE abap_bool
        sweep TYPE abap_bool
        x2    TYPE numeric
        y2    TYPE numeric.

    "! The angle from one vector to another, in radians
    CLASS-METHODS angle_between
      IMPORTING
        ux            TYPE numeric
        uy            TYPE numeric
        vx            TYPE numeric
        vy            TYPE numeric
      RETURNING
        VALUE(result) TYPE f.

    "! An ellipse around a point, as four curves
    METHODS ellipse
      IMPORTING
        cx TYPE numeric
        cy TYPE numeric
        rx TYPE numeric
        ry TYPE numeric.

    "! A rectangle, with rounded corners when it has radii
    METHODS rectangle
      IMPORTING
        x  TYPE numeric
        y  TYPE numeric
        w  TYPE numeric
        h  TYPE numeric
        rx TYPE numeric
        ry TYPE numeric.

    "! Colours, line width and opacity of the element, before its path is
    "! written - nothing may change between a path and its painting
    "! @parameter open   | a line: it is never filled
    "! @parameter result | there is something to draw
    METHODS painted
      IMPORTING
        open          TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! Fills and strokes the path that was written
    METHODS paint
      IMPORTING
        open TYPE abap_bool DEFAULT abap_false.

    "! How much longer a length of the picture is on the page
    METHODS scale
      RETURNING
        VALUE(result) TYPE f.

    "! A text at a place of the picture
    "! @parameter result | its width in the units of the picture
    METHODS text
      IMPORTING
        x             TYPE numeric
        y             TYPE numeric
        val           TYPE string
      RETURNING
        VALUE(result) TYPE f.

    METHODS skip
      IMPORTING
        name TYPE string.

ENDCLASS.



CLASS zabapdoc_cl_adoc_pdf_svg IMPLEMENTATION.

  METHOD is_svg.

    DATA lv_byte TYPE x LENGTH 1.

    " a text: it starts with a tag, after a byte order mark and blanks
    DATA(lv_length) = xstrlen( val ).
    DATA(lv_offset) = 0.
    WHILE lv_offset < lv_length AND lv_offset < 16.
      lv_byte = val+lv_offset(1).
      IF lv_byte = '3C'.
        result = xsdbool( find( val = to_lower( zabapdoc_cl_adoc_pdf_context=>conv_get_string_by_xstring( val ) )
                                sub = `<svg` ) >= 0 ).
        RETURN.
      ENDIF.
      IF lv_byte <> 'EF' AND lv_byte <> 'BB' AND lv_byte <> 'BF' AND lv_byte <> '20' AND lv_byte <> '0A'
          AND lv_byte <> '0D' AND lv_byte <> '09'.
        RETURN.
      ENDIF.
      lv_offset = lv_offset + 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD create.

    DATA lv_text TYPE string.

    lv_text = val.
    result = NEW #( ).
    result->scan( lv_text ).

    " the picture: its viewBox, or its width and height from 0, 0
    LOOP AT result->mt_tag ASSIGNING FIELD-SYMBOL(<tag>) WHERE name = `svg` AND kind <> cs_kind-close.
      DATA(lv_found) = abap_true.
      DATA(lt_box) = numbers( attribute( attrs = <tag>-attrs
                                         name  = `viewBox` ) ).
      IF lines( lt_box ) = 4 AND lt_box[ 3 ] > 0 AND lt_box[ 4 ] > 0.
        result->mv_left = lt_box[ 1 ].
        result->mv_top = lt_box[ 2 ].
        result->mv_width = lt_box[ 3 ].
        result->mv_height = lt_box[ 4 ].
      ELSE.
        result->mv_width = number( attribute( attrs = <tag>-attrs
                                              name  = `width` ) ).
        result->mv_height = number( attribute( attrs = <tag>-attrs
                                               name  = `height` ) ).
      ENDIF.
      EXIT.
    ENDLOOP.
    IF lv_found = abap_false.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
        EXPORTING
          val = `SVG: the text has no svg element`.
    ENDIF.
    IF result->mv_width <= 0 OR result->mv_height <= 0.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
        EXPORTING
          val = `SVG: the picture has no size - neither a viewBox nor a width and a height`.
    ENDIF.

  ENDMETHOD.

  METHOD width.

    result = mv_width.

  ENDMETHOD.

  METHOD height.

    result = mv_height.

  ENDMETHOD.

  METHOD skipped.

    " known when the picture was drawn - before that, on a page nobody keeps
    IF mv_drawn = abap_false.
      DATA(lo_pdf) = zabapdoc_cl_adoc_pdf=>create( ).
      draw( pdf  = lo_pdf
            page = lo_pdf->add_page( )
            x    = 0
            y    = 0 ).
    ENDIF.
    result = mt_skipped.

  ENDMETHOD.

  METHOD skip.

    IF NOT line_exists( mt_skipped[ table_line = name ] ).
      INSERT name INTO TABLE mt_skipped.
    ENDIF.

  ENDMETHOD.

  METHOD scan.

    DATA ls_tag   TYPE ty_s_tag.
    DATA lv_pos   TYPE i.
    DATA lv_open  TYPE i.
    DATA lv_close TYPE i.
    DATA lv_inner TYPE string.
    DATA lv_blank TYPE i.

    DATA(lv_text) = replace( val  = val
                             sub  = |\r|
                             with = ` `
                             occ  = 0 ).
    lv_text = replace( val  = lv_text
                       sub  = |\n|
                       with = ` `
                       occ  = 0 ).
    lv_text = replace( val  = lv_text
                       sub  = |\t|
                       with = ` `
                       occ  = 0 ).
    DATA(lv_length) = strlen( lv_text ).

    WHILE lv_pos < lv_length.
      lv_open = find( val = lv_text
                      sub = `<`
                      off = lv_pos ).
      IF lv_open < 0.
        EXIT.
      ENDIF.

      " what stands between two tags: a text
      IF lv_open > lv_pos.
        CLEAR ls_tag.
        ls_tag-kind = cs_kind-text.
        ls_tag-text = substring( val = lv_text
                                 off = lv_pos
                                 len = lv_open - lv_pos ).
        IF condense( ls_tag-text ) <> ``.
          " &amp; and the characters written as a number, &#233; or &#xE9;
          ls_tag-text = zabapdoc_cl_adoc_pdf_html=>plain_text( ls_tag-text ).
          INSERT ls_tag INTO TABLE mt_tag.
        ENDIF.
      ENDIF.

      " a comment, a declaration, a processing instruction: not the picture
      IF lv_length >= lv_open + 4 AND substring( val = lv_text
                                                 off = lv_open
                                                 len = 4 ) = `<!--`.
        lv_close = find( val = lv_text
                         sub = `-->`
                         off = lv_open ).
        IF lv_close < 0.
          EXIT.
        ENDIF.
        lv_pos = lv_close + 3.
        CONTINUE.
      ENDIF.
      lv_close = find( val = lv_text
                       sub = `>`
                       off = lv_open ).
      IF lv_close < 0.
        EXIT.
      ENDIF.
      lv_pos = lv_close + 1.
      lv_inner = substring( val = lv_text
                            off = lv_open + 1
                            len = lv_close - lv_open - 1 ).
      IF lv_inner IS INITIAL OR substring( val = lv_inner
                                           len = 1 ) = `?` OR substring( val = lv_inner
                                                                         len = 1 ) = `!`.
        CONTINUE.
      ENDIF.

      CLEAR ls_tag.
      DATA(lv_tail) = substring( val = lv_inner
                                 off = strlen( lv_inner ) - 1 ).
      ls_tag-kind = COND #( WHEN lv_inner(1) = `/` THEN cs_kind-close
                            WHEN lv_tail = `/` THEN cs_kind-empty
                            ELSE cs_kind-open ).
      CASE ls_tag-kind.
        WHEN cs_kind-close.
          lv_inner = substring( val = lv_inner
                                off = 1 ).
        WHEN cs_kind-empty.
          lv_inner = substring( val = lv_inner
                                len = strlen( lv_inner ) - 1 ).
      ENDCASE.
      " a blank is allowed on both sides of the = of an attribute
      lv_inner = replace( val  = condense( lv_inner )
                          sub  = ` =`
                          with = `=`
                          occ  = 0 ).
      lv_inner = replace( val  = lv_inner
                          sub  = `= `
                          with = `=`
                          occ  = 0 ).
      lv_blank = find( val = lv_inner
                       sub = ` ` ).
      IF lv_blank < 0.
        ls_tag-name = lv_inner.
      ELSE.
        ls_tag-name = substring( val = lv_inner
                                 len = lv_blank ).
        ls_tag-attrs = substring( val = lv_inner
                                  off = lv_blank ).
      ENDIF.
      " svg:path is path
      IF find( val = ls_tag-name
               sub = `:` ) >= 0.
        ls_tag-name = segment( val   = ls_tag-name
                               index = -1
                               sep   = `:` ).
      ENDIF.
      ls_tag-name = to_lower( ls_tag-name ).
      INSERT ls_tag INTO TABLE mt_tag.
    ENDWHILE.

  ENDMETHOD.

  METHOD attribute.

    DATA lv_quote TYPE string.

    DATA(lv_at) = find( val = attrs
                        sub = | { name }=| ).
    IF lv_at < 0.
      RETURN.
    ENDIF.
    DATA(lv_from) = lv_at + strlen( name ) + 2.
    IF lv_from >= strlen( attrs ).
      RETURN.
    ENDIF.
    lv_quote = substring( val = attrs
                          off = lv_from
                          len = 1 ).
    IF lv_quote <> `"` AND lv_quote <> `'`.
      RETURN.
    ENDIF.
    DATA(lv_to) = find( val = attrs
                        sub = lv_quote
                        off = lv_from + 1 ).
    IF lv_to < 0.
      RETURN.
    ENDIF.
    result = substring( val = attrs
                        off = lv_from + 1
                        len = lv_to - lv_from - 1 ).

  ENDMETHOD.

  METHOD property.

    " fill:#1a1a1a;stroke-width:0.26
    SPLIT attribute( attrs = attrs
                     name  = `style` ) AT `;` INTO TABLE DATA(lt_part).
    LOOP AT lt_part INTO DATA(lv_part).
      SPLIT lv_part AT `:` INTO DATA(lv_name) DATA(lv_value).
      IF to_lower( condense( lv_name ) ) = name.
        result = condense( lv_value ).
        RETURN.
      ENDIF.
    ENDLOOP.
    result = condense( attribute( attrs = attrs
                                  name  = name ) ).

  ENDMETHOD.

  METHOD numbers.

    DATA lv_number TYPE string.
    DATA lv_char   TYPE string.

    DATA(lv_length) = strlen( val ).
    DATA(lv_index) = 0.
    WHILE lv_index <= lv_length.
      " one more round than the text is long ends the last number
      IF lv_index < lv_length.
        lv_char = substring( val = val
                             off = lv_index
                             len = 1 ).
      ELSE.
        lv_char = ` `.
      ENDIF.
      lv_index = lv_index + 1.
      DATA(lv_ends) = abap_false.
      DATA(lv_starts) = abap_false.
      IF lv_char CO `0123456789`.
        lv_number = lv_number && lv_char.
        CONTINUE.
      ELSEIF lv_char = `.`.
        " a second point starts the next number: .5.5
        IF find( val = lv_number
                 sub = `.` ) >= 0 OR find( val = lv_number
                                           sub = `E` ) >= 0.
          lv_ends = abap_true.
          lv_starts = abap_true.
        ELSE.
          lv_number = lv_number && lv_char.
          CONTINUE.
        ENDIF.
      ELSEIF lv_char = `-` OR lv_char = `+`.
        " a sign starts a number, but for the one of an exponent
        IF lv_number IS NOT INITIAL AND substring( val = lv_number
                                                   off = strlen( lv_number ) - 1 ) = `E`.
          lv_number = lv_number && lv_char.
          CONTINUE.
        ENDIF.
        lv_ends = abap_true.
        lv_starts = abap_true.
      ELSEIF ( lv_char = `e` OR lv_char = `E` ) AND lv_number IS NOT INITIAL AND lv_number CA `0123456789`
          AND find( val = lv_number
                    sub = `E` ) < 0.
        lv_number = lv_number && `E`.
        CONTINUE.
      ELSE.
        lv_ends = abap_true.
      ENDIF.
      IF lv_ends = abap_true AND lv_number IS NOT INITIAL.
        IF lv_number CA `0123456789`.
          INSERT to_number( lv_number ) INTO TABLE result.
        ENDIF.
        CLEAR lv_number.
      ENDIF.
      IF lv_starts = abap_true.
        lv_number = lv_char.
      ENDIF.
    ENDWHILE.

  ENDMETHOD.

  METHOD number.

    DATA(lt_number) = numbers( val ).
    IF lt_number IS NOT INITIAL.
      result = lt_number[ 1 ].
    ENDIF.

  ENDMETHOD.

  METHOD to_number.

    DATA lv_exponent TYPE i.

    " mantissa and exponent, each as ABAP reads it: -0.5 and 3
    SPLIT val AT `E` INTO DATA(lv_mantissa) DATA(lv_power).
    DATA(lv_negative) = xsdbool( strlen( lv_mantissa ) > 0 AND substring( val = lv_mantissa
                                                                          len = 1 ) = `-` ).
    lv_mantissa = replace( val  = lv_mantissa
                           sub  = `-`
                           with = `` ).
    lv_mantissa = replace( val  = lv_mantissa
                           sub  = `+`
                           with = `` ).
    IF lv_mantissa IS INITIAL OR lv_mantissa NA `0123456789`.
      RETURN.
    ENDIF.
    IF substring( val = lv_mantissa
                  len = 1 ) = `.`.
      lv_mantissa = `0` && lv_mantissa.
    ENDIF.
    IF substring( val = lv_mantissa
                  off = strlen( lv_mantissa ) - 1 ) = `.`.
      lv_mantissa = lv_mantissa && `0`.
    ENDIF.
    result = lv_mantissa.
    IF lv_negative = abap_true.
      result = 0 - result.
    ENDIF.
    lv_power = replace( val  = lv_power
                        sub  = `+`
                        with = `` ).
    IF lv_power IS NOT INITIAL AND lv_power CO `-0123456789` AND lv_power CA `0123456789`.
      lv_exponent = lv_power.
      WHILE lv_exponent > 0.
        result = result * 10.
        lv_exponent = lv_exponent - 1.
      ENDWHILE.
      WHILE lv_exponent < 0.
        result = result / 10.
        lv_exponent = lv_exponent + 1.
      ENDWHILE.
    ENDIF.

  ENDMETHOD.

  METHOD hex.

    DATA lv_value TYPE i.

    lv_value = nmin( val1 = 255
                     val2 = nmax( val1 = 0
                                  val2 = round( val = val
                                                dec = 0 ) ) ).
    DATA(lv_digits) = `0123456789ABCDEF`.
    result = substring( val = lv_digits
                        off = lv_value DIV 16
                        len = 1 ) && substring( val = lv_digits
                                                off = lv_value MOD 16
                                                len = 1 ).

  ENDMETHOD.

  METHOD color.

    DATA(lv_value) = to_lower( condense( val ) ).
    IF lv_value IS INITIAL OR lv_value = `inherit`.
      result = inherited.
      RETURN.
    ENDIF.
    IF lv_value = `none` OR lv_value = `transparent`.
      RETURN.
    ENDIF.
    " a gradient or a pattern: nothing a page fills with
    IF strlen( lv_value ) >= 4 AND substring( val = lv_value
                                              len = 4 ) = `url(`.
      skip( `gradient` ).
      RETURN.
    ENDIF.

    IF substring( val = lv_value
                  len = 1 ) = `#`.
      lv_value = to_upper( substring( val = lv_value
                                      off = 1 ) ).
      IF lv_value CN `0123456789ABCDEF`.
        result = inherited.
      ELSEIF strlen( lv_value ) = 3 OR strlen( lv_value ) = 4.
        " #fa0 is #ffaa00; a fourth digit is the opacity, as the last two
        " of eight are: not read
        DO 3 TIMES.
          result = result && repeat( val = substring( val = lv_value
                                                      off = sy-index - 1
                                                      len = 1 )
                                     occ = 2 ).
        ENDDO.
      ELSEIF strlen( lv_value ) >= 6.
        result = substring( val = lv_value
                            len = 6 ).
      ELSE.
        result = inherited.
      ENDIF.
      RETURN.
    ENDIF.

    IF strlen( lv_value ) >= 4 AND substring( val = lv_value
                                              len = 4 ) = `rgb(`.
      DATA(lt_part) = numbers( lv_value ).
      IF lines( lt_part ) < 3.
        result = inherited.
        RETURN.
      ENDIF.
      " rgb(100%,50%,0%) is rgb(255,127.5,0)
      DATA(lv_factor) = COND f( WHEN find( val = lv_value
                                           sub = `%` ) >= 0 THEN '2.55' ELSE 1 ).
      " the parts as variables: the downport makes a field symbol of a
      " table expression, and the transpiled runtime multiplies a field
      " symbol of a float wrongly
      DATA lv_red   TYPE f.
      DATA lv_green TYPE f.
      DATA lv_blue  TYPE f.
      lv_red = lt_part[ 1 ].
      lv_green = lt_part[ 2 ].
      lv_blue = lt_part[ 3 ].
      result = hex( lv_red * lv_factor ) && hex( lv_green * lv_factor ) && hex( lv_blue * lv_factor ).
      RETURN.
    ENDIF.

    CASE lv_value.
      WHEN `black`.
        result = `000000`.
      WHEN `white`.
        result = `FFFFFF`.
      WHEN `red`.
        result = `FF0000`.
      WHEN `green`.
        result = `008000`.
      WHEN `lime`.
        result = `00FF00`.
      WHEN `blue`.
        result = `0000FF`.
      WHEN `yellow`.
        result = `FFFF00`.
      WHEN `orange`.
        result = `FFA500`.
      WHEN `gray` OR `grey`.
        result = `808080`.
      WHEN `silver`.
        result = `C0C0C0`.
      WHEN `navy`.
        result = `000080`.
      WHEN `maroon`.
        result = `800000`.
      WHEN `purple`.
        result = `800080`.
      WHEN `teal`.
        result = `008080`.
      WHEN `olive`.
        result = `808000`.
      WHEN `aqua` OR `cyan`.
        result = `00FFFF`.
      WHEN `fuchsia` OR `magenta`.
        result = `FF00FF`.
      WHEN `brown`.
        result = `A52A2A`.
      WHEN `pink`.
        result = `FFC0CB`.
      WHEN `gold`.
        result = `FFD700`.
      WHEN OTHERS.
        " currentColor, and a name this class does not know
        result = inherited.
    ENDCASE.

  ENDMETHOD.

  METHOD multiplied.

    result = state.
    result-a = state-a * a + state-c * b.
    result-b = state-b * a + state-d * b.
    result-c = state-a * c + state-c * d.
    result-d = state-b * c + state-d * d.
    result-e = state-a * e + state-c * f + state-e.
    result-f = state-b * e + state-d * f + state-f.

  ENDMETHOD.

  METHOD transformed.

    DATA lv_rad TYPE f.
    DATA lv_cos TYPE f.
    DATA lv_sin TYPE f.
    " the values of a function as variables, not as lt_value[ n ]: the
    " downport makes a field symbol of a table expression, and the
    " transpiled runtime multiplies a field symbol of a float wrongly
    DATA lv_1 TYPE f.
    DATA lv_2 TYPE f.
    DATA lv_3 TYPE f.
    DATA lv_4 TYPE f.
    DATA lv_5 TYPE f.
    DATA lv_6 TYPE f.

    result = state.
    " translate(10,20) rotate(45) scale(2): one after the other
    SPLIT transform AT `)` INTO TABLE DATA(lt_part).
    LOOP AT lt_part INTO DATA(lv_part).
      SPLIT lv_part AT `(` INTO DATA(lv_name) DATA(lv_values).
      lv_name = to_lower( condense( replace( val  = lv_name
                                             sub  = `,`
                                             with = ``
                                             occ  = 0 ) ) ).
      DATA(lt_value) = numbers( lv_values ).
      DATA(lv_count) = lines( lt_value ).
      CLEAR: lv_1, lv_2, lv_3, lv_4, lv_5, lv_6.
      LOOP AT lt_value INTO DATA(lv_value).
        CASE sy-tabix.
          WHEN 1.
            lv_1 = lv_value.
          WHEN 2.
            lv_2 = lv_value.
          WHEN 3.
            lv_3 = lv_value.
          WHEN 4.
            lv_4 = lv_value.
          WHEN 5.
            lv_5 = lv_value.
          WHEN 6.
            lv_6 = lv_value.
        ENDCASE.
      ENDLOOP.
      CASE lv_name.
        WHEN `matrix`.
          IF lv_count = 6.
            result = multiplied( state = result
                                 a     = lv_1
                                 b     = lv_2
                                 c     = lv_3
                                 d     = lv_4
                                 e     = lv_5
                                 f     = lv_6 ).
          ENDIF.
        WHEN `translate`.
          IF lv_count >= 1.
            result = multiplied( state = result
                                 a     = 1
                                 b     = 0
                                 c     = 0
                                 d     = 1
                                 e     = lv_1
                                 f     = COND f( WHEN lv_count >= 2 THEN lv_2 ELSE 0 ) ).
          ENDIF.
        WHEN `scale`.
          IF lv_count >= 1.
            result = multiplied( state = result
                                 a     = lv_1
                                 b     = 0
                                 c     = 0
                                 d     = COND f( WHEN lv_count >= 2 THEN lv_2 ELSE lv_1 )
                                 e     = 0
                                 f     = 0 ).
          ENDIF.
        WHEN `rotate`.
          IF lv_count >= 1.
            lv_rad = lv_1 * '3.14159265358979' / 180.
            lv_cos = cos( lv_rad ).
            lv_sin = sin( lv_rad ).
            " around a point: there, turned, and back
            IF lv_count >= 3.
              result = multiplied( state = result
                                   a     = 1
                                   b     = 0
                                   c     = 0
                                   d     = 1
                                   e     = lv_2
                                   f     = lv_3 ).
            ENDIF.
            result = multiplied( state = result
                                 a     = lv_cos
                                 b     = lv_sin
                                 c     = 0 - lv_sin
                                 d     = lv_cos
                                 e     = 0
                                 f     = 0 ).
            IF lv_count >= 3.
              result = multiplied( state = result
                                   a     = 1
                                   b     = 0
                                   c     = 0
                                   d     = 1
                                   e     = 0 - lv_2
                                   f     = 0 - lv_3 ).
            ENDIF.
          ENDIF.
        WHEN `skewx`.
          IF lv_count >= 1.
            lv_rad = lv_1 * '3.14159265358979' / 180.
            result = multiplied( state = result
                                 a     = 1
                                 b     = 0
                                 c     = tan( lv_rad )
                                 d     = 1
                                 e     = 0
                                 f     = 0 ).
          ENDIF.
        WHEN `skewy`.
          IF lv_count >= 1.
            lv_rad = lv_1 * '3.14159265358979' / 180.
            result = multiplied( state = result
                                 a     = 1
                                 b     = tan( lv_rad )
                                 c     = 0
                                 d     = 1
                                 e     = 0
                                 f     = 0 ).
          ENDIF.
      ENDCASE.
    ENDLOOP.

  ENDMETHOD.

  METHOD state_of.

    result = parent.
    DATA(lv_transform) = attribute( attrs = attrs
                                    name  = `transform` ).
    IF lv_transform IS NOT INITIAL.
      result = transformed( state     = result
                            transform = lv_transform ).
    ENDIF.

    result-fill = color( val       = property( attrs = attrs
                                               name  = `fill` )
                         inherited = parent-fill ).
    result-stroke = color( val       = property( attrs = attrs
                                                 name  = `stroke` )
                           inherited = parent-stroke ).
    DATA(lv_value) = property( attrs = attrs
                               name  = `stroke-width` ).
    IF lv_value IS NOT INITIAL.
      result-stroke_width = number( lv_value ).
    ENDIF.
    lv_value = property( attrs = attrs
                         name  = `opacity` ).
    IF lv_value IS NOT INITIAL.
      result-opacity = result-opacity * number( lv_value ).
    ENDIF.
    lv_value = property( attrs = attrs
                         name  = `fill-opacity` ).
    IF lv_value IS NOT INITIAL.
      result-opacity = result-opacity * number( lv_value ).
    ENDIF.
    IF property( attrs = attrs
                 name  = `display` ) = `none` OR property( attrs = attrs
                                                           name  = `visibility` ) = `hidden`.
      result-hidden = abap_true.
    ENDIF.
    IF property( attrs = attrs
                 name  = `fill-rule` ) = `evenodd`.
      skip( `fill-rule` ).
    ENDIF.

    " of a text
    lv_value = property( attrs = attrs
                         name  = `font-size` ).
    IF lv_value IS NOT INITIAL AND number( lv_value ) > 0.
      result-font_size = number( lv_value ).
    ENDIF.
    lv_value = to_lower( property( attrs = attrs
                                   name  = `font-weight` ) ).
    IF lv_value IS NOT INITIAL.
      result-bold = xsdbool( lv_value = `bold` OR lv_value = `bolder` OR number( lv_value ) >= 600 ).
    ENDIF.
    lv_value = to_lower( property( attrs = attrs
                                   name  = `font-style` ) ).
    IF lv_value IS NOT INITIAL.
      result-italic = xsdbool( lv_value = `italic` OR lv_value = `oblique` ).
    ENDIF.
    lv_value = to_lower( property( attrs = attrs
                                   name  = `text-anchor` ) ).
    IF lv_value IS NOT INITIAL.
      result-anchor = lv_value.
    ENDIF.

  ENDMETHOD.

  METHOD draw.

    DATA lt_state TYPE ty_t_state.
    DATA ls_state TYPE ty_s_state.
    DATA lv_w     TYPE f.
    DATA lv_h     TYPE f.
    DATA lv_skip  TYPE i.
    DATA lv_text  TYPE i.
    DATA lv_tx    TYPE f.
    DATA lv_ty    TYPE f.

    " the box: both sides, one and the other from the picture, or the
    " picture at 96 units an inch
    lv_w = w.
    lv_h = h.
    IF lv_w <= 0 AND lv_h <= 0.
      lv_w = mv_width * 72 / 96 / pdf->scale( ).
      lv_h = mv_height * 72 / 96 / pdf->scale( ).
    ELSEIF lv_w <= 0.
      lv_w = lv_h * mv_width / mv_height.
    ELSEIF lv_h <= 0.
      lv_h = lv_w * mv_height / mv_width.
    ENDIF.

    mo_pdf = pdf.
    mo_page = page.
    mo_font = font.
    mv_drawn = abap_true.

    " what nothing says: filled black, no outline, a line as wide as a unit
    ls_state-a = lv_w / mv_width.
    ls_state-d = lv_h / mv_height.
    ls_state-e = x - mv_left * ls_state-a.
    ls_state-f = y - mv_top * ls_state-d.
    ls_state-fill = `000000`.
    ls_state-stroke_width = 1.
    ls_state-opacity = 1.
    ls_state-font_size = 16.
    ls_state-anchor = `start`.
    INSERT ls_state INTO TABLE lt_state.

    LOOP AT mt_tag ASSIGNING FIELD-SYMBOL(<tag>).

      " inside what is not drawn: until it ends
      IF lv_skip > 0.
        CASE <tag>-kind.
          WHEN cs_kind-open.
            lv_skip = lv_skip + 1.
          WHEN cs_kind-close.
            lv_skip = lv_skip - 1.
        ENDCASE.
        CONTINUE.
      ENDIF.

      ls_state = lt_state[ lines( lt_state ) ].

      CASE <tag>-kind.

        WHEN cs_kind-close.
          IF lines( lt_state ) > 1.
            DELETE lt_state INDEX lines( lt_state ).
          ENDIF.
          IF <tag>-name = `text`.
            lv_text = 0.
          ENDIF.

        WHEN cs_kind-text.
          " the words of a text element, one after the other
          IF lv_text > 0 AND ls_state-hidden = abap_false.
            ms_state = ls_state.
            lv_tx = lv_tx + text( x   = lv_tx
                                  y   = lv_ty
                                  val = <tag>-text ).
          ENDIF.

        WHEN OTHERS.
          CASE <tag>-name.
            WHEN `defs` OR `metadata` OR `title` OR `desc` OR `symbol` OR `marker` OR `script` OR `namedview`.
              IF <tag>-kind = cs_kind-open.
                lv_skip = 1.
              ENDIF.
              CONTINUE.
            WHEN `clippath` OR `mask` OR `filter` OR `pattern` OR `style` OR `foreignobject`
                OR `lineargradient` OR `radialgradient`.
              IF <tag>-name = `lineargradient` OR <tag>-name = `radialgradient`.
                skip( `gradient` ).
              ELSE.
                skip( <tag>-name ).
              ENDIF.
              IF <tag>-kind = cs_kind-open.
                lv_skip = 1.
              ENDIF.
              CONTINUE.
            WHEN `image` OR `use`.
              skip( <tag>-name ).
          ENDCASE.

          " the picture itself has its place already
          IF <tag>-name = `svg` AND lines( lt_state ) = 1.
            ms_state = ls_state.
          ELSE.
            ms_state = state_of( parent = ls_state
                                 attrs  = <tag>-attrs ).
          ENDIF.
          IF <tag>-name = `text` OR <tag>-name = `tspan`.
            " where its words start: its own place, or where the last ended
            IF <tag>-name = `text`.
              lv_text = 1.
              lv_tx = 0.
              lv_ty = 0.
            ENDIF.
            DATA(lv_x) = attribute( attrs = <tag>-attrs
                                    name  = `x` ).
            IF lv_x IS NOT INITIAL.
              lv_tx = number( lv_x ).
            ENDIF.
            DATA(lv_y) = attribute( attrs = <tag>-attrs
                                    name  = `y` ).
            IF lv_y IS NOT INITIAL.
              lv_ty = number( lv_y ).
            ENDIF.
          ELSEIF ms_state-hidden = abap_false.
            shape( name  = <tag>-name
                   attrs = <tag>-attrs ).
          ENDIF.
          IF <tag>-kind = cs_kind-open.
            INSERT ms_state INTO TABLE lt_state.
          ENDIF.

      ENDCASE.
    ENDLOOP.

    CLEAR mo_pdf.
    CLEAR mo_page.
    CLEAR mo_font.

  ENDMETHOD.

  METHOD shape.

    CASE name.

      WHEN `path`.
        IF painted( ) = abap_true.
          path( attribute( attrs = attrs
                           name  = `d` ) ).
          paint( ).
        ENDIF.

      WHEN `rect`.
        DATA(lv_w) = number( attribute( attrs = attrs
                                        name  = `width` ) ).
        DATA(lv_h) = number( attribute( attrs = attrs
                                        name  = `height` ) ).
        IF lv_w > 0 AND lv_h > 0 AND painted( ) = abap_true.
          " one radius stands for the other
          DATA(lv_rx) = number( attribute( attrs = attrs
                                           name  = `rx` ) ).
          DATA(lv_ry) = number( attribute( attrs = attrs
                                           name  = `ry` ) ).
          IF lv_rx <= 0.
            lv_rx = lv_ry.
          ENDIF.
          IF lv_ry <= 0.
            lv_ry = lv_rx.
          ENDIF.
          rectangle( x  = number( attribute( attrs = attrs
                                             name  = `x` ) )
                     y  = number( attribute( attrs = attrs
                                             name  = `y` ) )
                     w  = lv_w
                     h  = lv_h
                     rx = nmin( val1 = lv_rx
                                val2 = lv_w / 2 )
                     ry = nmin( val1 = lv_ry
                                val2 = lv_h / 2 ) ).
          paint( ).
        ENDIF.

      WHEN `circle` OR `ellipse`.
        lv_rx = number( attribute( attrs = attrs
                                   name  = `rx` ) ).
        lv_ry = number( attribute( attrs = attrs
                                   name  = `ry` ) ).
        IF name = `circle`.
          lv_rx = number( attribute( attrs = attrs
                                     name  = `r` ) ).
          lv_ry = lv_rx.
        ENDIF.
        IF lv_rx > 0 AND lv_ry > 0 AND painted( ) = abap_true.
          ellipse( cx = number( attribute( attrs = attrs
                                           name  = `cx` ) )
                   cy = number( attribute( attrs = attrs
                                           name  = `cy` ) )
                   rx = lv_rx
                   ry = lv_ry ).
          paint( ).
        ENDIF.

      WHEN `line`.
        IF painted( abap_true ) = abap_true.
          move( x = number( attribute( attrs = attrs
                                       name  = `x1` ) )
                y = number( attribute( attrs = attrs
                                       name  = `y1` ) ) ).
          line( x = number( attribute( attrs = attrs
                                       name  = `x2` ) )
                y = number( attribute( attrs = attrs
                                       name  = `y2` ) ) ).
          paint( abap_true ).
        ENDIF.

      WHEN `polyline` OR `polygon`.
        DATA(lt_point) = numbers( attribute( attrs = attrs
                                             name  = `points` ) ).
        IF lines( lt_point ) >= 4 AND painted( ) = abap_true.
          " the point into variables first: the downport makes a field
          " symbol of a table expression, and the transpiled runtime
          " multiplies a field symbol of a float wrongly
          DATA lv_x TYPE f.
          DATA lv_y TYPE f.
          DATA(lv_index) = 1.
          WHILE lv_index < lines( lt_point ).
            lv_x = lt_point[ lv_index ].
            lv_y = lt_point[ lv_index + 1 ].
            IF lv_index = 1.
              move( x = lv_x
                    y = lv_y ).
            ELSE.
              line( x = lv_x
                    y = lv_y ).
            ENDIF.
            lv_index = lv_index + 2.
          ENDWHILE.
          IF name = `polygon`.
            mo_page->close_path( ).
          ENDIF.
          paint( ).
        ENDIF.

    ENDCASE.

  ENDMETHOD.

  METHOD painted.

    DATA(lv_fill) = xsdbool( ms_state-fill IS NOT INITIAL AND open = abap_false ).
    DATA(lv_stroke) = xsdbool( ms_state-stroke IS NOT INITIAL AND ms_state-stroke_width > 0 ).
    result = xsdbool( ( lv_fill = abap_true OR lv_stroke = abap_true ) AND ms_state-opacity > 0 ).
    IF result = abap_false.
      RETURN.
    ENDIF.
    " see-through: in a graphics state of its own, which paint( ) ends
    IF ms_state-opacity < 1.
      mo_page->save( ).
      mo_page->set_alpha( ms_state-opacity ).
    ENDIF.
    IF lv_fill = abap_true.
      mo_page->set_fill_color( ms_state-fill ).
    ENDIF.
    IF lv_stroke = abap_true.
      mo_page->set_draw_color( ms_state-stroke ).
      mo_page->set_line_width( ms_state-stroke_width * scale( ) * mo_pdf->scale( ) ).
    ENDIF.

  ENDMETHOD.

  METHOD scale.

    result = sqrt( abs( ms_state-a * ms_state-d - ms_state-b * ms_state-c ) ).

  ENDMETHOD.

  METHOD paint.

    DATA(lv_fill) = xsdbool( ms_state-fill IS NOT INITIAL AND open = abap_false ).
    DATA(lv_stroke) = xsdbool( ms_state-stroke IS NOT INITIAL AND ms_state-stroke_width > 0 ).
    IF lv_fill = abap_true AND lv_stroke = abap_true.
      mo_page->draw_path( `DF` ).
    ELSEIF lv_fill = abap_true.
      mo_page->draw_path( `F` ).
    ELSE.
      mo_page->draw_path( `D` ).
    ENDIF.
    IF ms_state-opacity < 1.
      mo_page->restore( ).
    ENDIF.

  ENDMETHOD.

  METHOD move.

    mo_page->move_to( x = ms_state-a * x + ms_state-c * y + ms_state-e
                      y = ms_state-b * x + ms_state-d * y + ms_state-f ).

  ENDMETHOD.

  METHOD line.

    mo_page->line_to( x = ms_state-a * x + ms_state-c * y + ms_state-e
                      y = ms_state-b * x + ms_state-d * y + ms_state-f ).

  ENDMETHOD.

  METHOD curve.

    mo_page->curve_to( x1 = ms_state-a * x1 + ms_state-c * y1 + ms_state-e
                       y1 = ms_state-b * x1 + ms_state-d * y1 + ms_state-f
                       x2 = ms_state-a * x2 + ms_state-c * y2 + ms_state-e
                       y2 = ms_state-b * x2 + ms_state-d * y2 + ms_state-f
                       x3 = ms_state-a * x3 + ms_state-c * y3 + ms_state-e
                       y3 = ms_state-b * x3 + ms_state-d * y3 + ms_state-f ).

  ENDMETHOD.

  METHOD ellipse.

    DATA lv_kx TYPE f.
    DATA lv_ky TYPE f.

    " a quarter of a circle as one curve: 0.5523 of the radius
    lv_kx = rx * '0.5522847498'.
    lv_ky = ry * '0.5522847498'.
    move( x = cx + rx
          y = cy ).
    curve( x1 = cx + rx
           y1 = cy + lv_ky
           x2 = cx + lv_kx
           y2 = cy + ry
           x3 = cx
           y3 = cy + ry ).
    curve( x1 = cx - lv_kx
           y1 = cy + ry
           x2 = cx - rx
           y2 = cy + lv_ky
           x3 = cx - rx
           y3 = cy ).
    curve( x1 = cx - rx
           y1 = cy - lv_ky
           x2 = cx - lv_kx
           y2 = cy - ry
           x3 = cx
           y3 = cy - ry ).
    curve( x1 = cx + lv_kx
           y1 = cy - ry
           x2 = cx + rx
           y2 = cy - lv_ky
           x3 = cx + rx
           y3 = cy ).
    mo_page->close_path( ).

  ENDMETHOD.

  METHOD rectangle.

    DATA lv_kx TYPE f.
    DATA lv_ky TYPE f.

    IF rx <= 0 OR ry <= 0.
      move( x = x
            y = y ).
      line( x = x + w
            y = y ).
      line( x = x + w
            y = y + h ).
      line( x = x
            y = y + h ).
      mo_page->close_path( ).
      RETURN.
    ENDIF.

    " what a corner curve keeps from the corner
    lv_kx = rx * ( 1 - '0.5522847498' ).
    lv_ky = ry * ( 1 - '0.5522847498' ).
    move( x = x + rx
          y = y ).
    line( x = x + w - rx
          y = y ).
    curve( x1 = x + w - lv_kx
           y1 = y
           x2 = x + w
           y2 = y + lv_ky
           x3 = x + w
           y3 = y + ry ).
    line( x = x + w
          y = y + h - ry ).
    curve( x1 = x + w
           y1 = y + h - lv_ky
           x2 = x + w - lv_kx
           y2 = y + h
           x3 = x + w - rx
           y3 = y + h ).
    line( x = x + rx
          y = y + h ).
    curve( x1 = x + lv_kx
           y1 = y + h
           x2 = x
           y2 = y + h - lv_ky
           x3 = x
           y3 = y + h - ry ).
    line( x = x
          y = y + ry ).
    curve( x1 = x
           y1 = y + lv_ky
           x2 = x + lv_kx
           y2 = y
           x3 = x + rx
           y3 = y ).
    mo_page->close_path( ).

  ENDMETHOD.

  METHOD tokens.

    DATA ls_token   TYPE ty_s_token.
    DATA lv_from    TYPE i.
    DATA lv_char    TYPE string.
    DATA lv_command TYPE string.

    " M 10,20 l 5 5 z: a letter is a command, but the e of an exponent
    DATA(lv_length) = strlen( val ).
    DATA(lv_index) = 0.
    WHILE lv_index <= lv_length.
      IF lv_index < lv_length.
        lv_char = substring( val = val
                             off = lv_index
                             len = 1 ).
      ELSE.
        lv_char = `Z`.
      ENDIF.
      IF lv_char CA `MmLlHhVvCcSsQqTtAaZz`.
        IF lv_index > lv_from.
          DATA(lv_numbers) = substring( val = val
                                        off = lv_from
                                        len = lv_index - lv_from ).
          IF lv_command = `A` OR lv_command = `a`.
            lv_numbers = arc_flags( lv_numbers ).
          ENDIF.
          LOOP AT numbers( lv_numbers ) INTO DATA(lv_number).
            CLEAR ls_token.
            ls_token-number = lv_number.
            INSERT ls_token INTO TABLE result.
          ENDLOOP.
        ENDIF.
        lv_command = lv_char.
        IF lv_index < lv_length.
          CLEAR ls_token.
          ls_token-command = lv_char.
          INSERT ls_token INTO TABLE result.
        ENDIF.
        lv_from = lv_index + 1.
      ENDIF.
      lv_index = lv_index + 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD arc_flags.

    DATA lv_char   TYPE string.
    " the number of the arc the character belongs to, 1 to 7
    DATA lv_which  TYPE i.
    DATA lv_number TYPE string.
    DATA lv_exp    TYPE abap_bool.

    DATA(lv_length) = strlen( val ).
    DATA(lv_index) = 0.
    WHILE lv_index < lv_length.
      lv_char = substring( val = val
                           off = lv_index
                           len = 1 ).
      lv_index = lv_index + 1.

      " what ends the number before: a separator, a sign that is none of an
      " exponent, a second point
      IF lv_number IS NOT INITIAL AND ( lv_char CN `0123456789.eE+-`
          OR ( lv_char CA `+-` AND lv_exp = abap_false )
          OR ( lv_char = `.` AND lv_number CA `.eE` ) ).
        CLEAR lv_number.
      ENDIF.
      lv_exp = xsdbool( lv_char CA `eE` ).
      IF lv_char CN `0123456789.eE+-`.
        result = |{ result }{ lv_char }|.
        CONTINUE.
      ENDIF.

      IF lv_number IS INITIAL.
        lv_which = lv_which MOD 7 + 1.
      ENDIF.
      IF ( lv_which = 4 OR lv_which = 5 ) AND lv_char CA `01`.
        result = |{ result } { lv_char } |.
        CLEAR lv_number.
      ELSE.
        result = |{ result }{ lv_char }|.
        lv_number = |{ lv_number }{ lv_char }|.
      ENDIF.
    ENDWHILE.

  ENDMETHOD.

  METHOD path.

    DATA lt_arg     TYPE ty_t_number.
    DATA lv_command TYPE string.
    DATA lv_upper   TYPE string.
    DATA lv_needed  TYPE i.
    DATA lv_x       TYPE f.
    DATA lv_y       TYPE f.
    DATA lv_start_x TYPE f.
    DATA lv_start_y TYPE f.
    " the last control point, for a curve that goes on smoothly
    DATA lv_cx      TYPE f.
    DATA lv_cy      TYPE f.
    DATA lv_last    TYPE string.
    DATA lv_dx      TYPE f.
    DATA lv_dy      TYPE f.
    DATA lv_x1      TYPE f.
    DATA lv_y1      TYPE f.
    DATA lv_x2      TYPE f.
    DATA lv_y2      TYPE f.
    DATA lv_x3      TYPE f.
    DATA lv_y3      TYPE f.

    LOOP AT tokens( val ) INTO DATA(ls_token).

      IF ls_token-command IS NOT INITIAL.
        lv_command = ls_token-command.
        CLEAR lt_arg.
        IF lv_command = `Z` OR lv_command = `z`.
          mo_page->close_path( ).
          lv_x = lv_start_x.
          lv_y = lv_start_y.
          lv_last = `Z`.
        ENDIF.
        CONTINUE.
      ENDIF.

      INSERT ls_token-number INTO TABLE lt_arg.
      lv_upper = to_upper( lv_command ).
      CASE lv_upper.
        WHEN `H` OR `V`.
          lv_needed = 1.
        WHEN `M` OR `L` OR `T`.
          lv_needed = 2.
        WHEN `S` OR `Q`.
          lv_needed = 4.
        WHEN `C`.
          lv_needed = 6.
        WHEN `A`.
          lv_needed = 7.
        WHEN OTHERS.
          " numbers without a command, or after a z
          CLEAR lt_arg.
          CONTINUE.
      ENDCASE.
      IF lines( lt_arg ) < lv_needed.
        CONTINUE.
      ENDIF.

      " a small letter counts from where the path is
      CLEAR lv_dx.
      CLEAR lv_dy.
      IF lv_command <> lv_upper.
        lv_dx = lv_x.
        lv_dy = lv_y.
      ENDIF.

      CASE lv_upper.

        WHEN `M`.
          lv_x = lt_arg[ 1 ] + lv_dx.
          lv_y = lt_arg[ 2 ] + lv_dy.
          lv_start_x = lv_x.
          lv_start_y = lv_y.
          move( x = lv_x
                y = lv_y ).
          " the points that follow are lines
          lv_command = COND #( WHEN lv_command = `M` THEN `L` ELSE `l` ).

        WHEN `L`.
          lv_x = lt_arg[ 1 ] + lv_dx.
          lv_y = lt_arg[ 2 ] + lv_dy.
          line( x = lv_x
                y = lv_y ).

        WHEN `H`.
          lv_x = lt_arg[ 1 ] + lv_dx.
          line( x = lv_x
                y = lv_y ).

        WHEN `V`.
          lv_y = lt_arg[ 1 ] + lv_dy.
          line( x = lv_x
                y = lv_y ).

        WHEN `C` OR `S`.
          IF lv_upper = `C`.
            lv_x1 = lt_arg[ 1 ] + lv_dx.
            lv_y1 = lt_arg[ 2 ] + lv_dy.
            lv_x2 = lt_arg[ 3 ] + lv_dx.
            lv_y2 = lt_arg[ 4 ] + lv_dy.
            lv_x3 = lt_arg[ 5 ] + lv_dx.
            lv_y3 = lt_arg[ 6 ] + lv_dy.
          ELSE.
            " the first control point mirrors the last one
            lv_x1 = lv_x.
            lv_y1 = lv_y.
            IF lv_last = `C`.
              lv_x1 = 2 * lv_x - lv_cx.
              lv_y1 = 2 * lv_y - lv_cy.
            ENDIF.
            lv_x2 = lt_arg[ 1 ] + lv_dx.
            lv_y2 = lt_arg[ 2 ] + lv_dy.
            lv_x3 = lt_arg[ 3 ] + lv_dx.
            lv_y3 = lt_arg[ 4 ] + lv_dy.
          ENDIF.
          curve( x1 = lv_x1
                 y1 = lv_y1
                 x2 = lv_x2
                 y2 = lv_y2
                 x3 = lv_x3
                 y3 = lv_y3 ).
          lv_cx = lv_x2.
          lv_cy = lv_y2.
          lv_x = lv_x3.
          lv_y = lv_y3.

        WHEN `Q` OR `T`.
          " one control point: as a curve with two, each two thirds on
          " the way to it
          IF lv_upper = `Q`.
            lv_x1 = lt_arg[ 1 ] + lv_dx.
            lv_y1 = lt_arg[ 2 ] + lv_dy.
            lv_x3 = lt_arg[ 3 ] + lv_dx.
            lv_y3 = lt_arg[ 4 ] + lv_dy.
          ELSE.
            lv_x1 = lv_x.
            lv_y1 = lv_y.
            IF lv_last = `Q`.
              lv_x1 = 2 * lv_x - lv_cx.
              lv_y1 = 2 * lv_y - lv_cy.
            ENDIF.
            lv_x3 = lt_arg[ 1 ] + lv_dx.
            lv_y3 = lt_arg[ 2 ] + lv_dy.
          ENDIF.
          curve( x1 = lv_x + ( lv_x1 - lv_x ) * 2 / 3
                 y1 = lv_y + ( lv_y1 - lv_y ) * 2 / 3
                 x2 = lv_x3 + ( lv_x1 - lv_x3 ) * 2 / 3
                 y2 = lv_y3 + ( lv_y1 - lv_y3 ) * 2 / 3
                 x3 = lv_x3
                 y3 = lv_y3 ).
          lv_cx = lv_x1.
          lv_cy = lv_y1.
          lv_x = lv_x3.
          lv_y = lv_y3.

        WHEN `A`.
          lv_x3 = lt_arg[ 6 ] + lv_dx.
          lv_y3 = lt_arg[ 7 ] + lv_dy.
          arc( x1    = lv_x
               y1    = lv_y
               rx    = lt_arg[ 1 ]
               ry    = lt_arg[ 2 ]
               angle = lt_arg[ 3 ]
               large = xsdbool( lt_arg[ 4 ] <> 0 )
               sweep = xsdbool( lt_arg[ 5 ] <> 0 )
               x2    = lv_x3
               y2    = lv_y3 ).
          lv_x = lv_x3.
          lv_y = lv_y3.

      ENDCASE.

      " what a smooth curve goes on from
      CASE lv_upper.
        WHEN `C` OR `S`.
          lv_last = `C`.
        WHEN `Q` OR `T`.
          lv_last = `Q`.
        WHEN OTHERS.
          lv_last = lv_upper.
      ENDCASE.
      CLEAR lt_arg.

    ENDLOOP.

  ENDMETHOD.

  METHOD angle_between.

    DATA lv_length TYPE f.
    DATA lv_cos    TYPE f.

    lv_length = sqrt( ux * ux + uy * uy ) * sqrt( vx * vx + vy * vy ).
    IF lv_length <= 0.
      RETURN.
    ENDIF.
    lv_cos = ( ux * vx + uy * vy ) / lv_length.
    lv_cos = nmin( val1 = 1
                   val2 = nmax( val1 = -1
                                val2 = lv_cos ) ).
    result = acos( lv_cos ).
    IF ux * vy - uy * vx < 0.
      result = 0 - result.
    ENDIF.

  ENDMETHOD.

  METHOD arc.

    DATA lv_rx     TYPE f.
    DATA lv_ry     TYPE f.
    DATA lv_phi    TYPE f.
    DATA lv_cos    TYPE f.
    DATA lv_sin    TYPE f.
    DATA lv_px     TYPE f.
    DATA lv_py     TYPE f.
    DATA lv_lambda TYPE f.
    DATA lv_factor TYPE f.
    DATA lv_cxp    TYPE f.
    DATA lv_cyp    TYPE f.
    DATA lv_cx     TYPE f.
    DATA lv_cy     TYPE f.
    DATA lv_theta  TYPE f.
    DATA lv_delta  TYPE f.
    DATA lv_pi     TYPE f.
    DATA lv_parts  TYPE i.
    DATA lv_step   TYPE f.
    DATA lv_t      TYPE f.
    DATA lv_from   TYPE f.
    DATA lv_to     TYPE f.
    DATA lv_u1     TYPE f.
    DATA lv_v1     TYPE f.
    DATA lv_u2     TYPE f.
    DATA lv_v2     TYPE f.
    DATA lv_u3     TYPE f.
    DATA lv_v3     TYPE f.

    lv_pi = '3.14159265358979'.
    lv_rx = abs( rx ).
    lv_ry = abs( ry ).
    " no ellipse, or no way to go: a line
    IF lv_rx <= 0 OR lv_ry <= 0 OR ( x1 = x2 AND y1 = y2 ).
      IF x1 <> x2 OR y1 <> y2.
        line( x = x2
              y = y2 ).
      ENDIF.
      RETURN.
    ENDIF.

    " from the two points to the centre and the angles: the ellipse is
    " looked at unturned, around the middle of the two points
    lv_phi = angle * lv_pi / 180.
    lv_cos = cos( lv_phi ).
    lv_sin = sin( lv_phi ).
    lv_px = lv_cos * ( x1 - x2 ) / 2 + lv_sin * ( y1 - y2 ) / 2.
    lv_py = lv_cos * ( y1 - y2 ) / 2 - lv_sin * ( x1 - x2 ) / 2.
    " radii too small to reach are made as large as needed
    lv_lambda = lv_px * lv_px / ( lv_rx * lv_rx ) + lv_py * lv_py / ( lv_ry * lv_ry ).
    IF lv_lambda > 1.
      lv_rx = lv_rx * sqrt( lv_lambda ).
      lv_ry = lv_ry * sqrt( lv_lambda ).
    ENDIF.
    lv_factor = lv_rx * lv_rx * lv_ry * lv_ry - lv_rx * lv_rx * lv_py * lv_py - lv_ry * lv_ry * lv_px * lv_px.
    IF lv_factor < 0.
      lv_factor = 0.
    ENDIF.
    lv_factor = sqrt( lv_factor / ( lv_rx * lv_rx * lv_py * lv_py + lv_ry * lv_ry * lv_px * lv_px ) ).
    IF large = sweep.
      lv_factor = 0 - lv_factor.
    ENDIF.
    lv_cxp = lv_factor * lv_rx * lv_py / lv_ry.
    lv_cyp = 0 - lv_factor * lv_ry * lv_px / lv_rx.
    lv_cx = lv_cos * lv_cxp - lv_sin * lv_cyp + ( x1 + x2 ) / 2.
    lv_cy = lv_sin * lv_cxp + lv_cos * lv_cyp + ( y1 + y2 ) / 2.
    lv_theta = angle_between( ux = 1
                              uy = 0
                              vx = ( lv_px - lv_cxp ) / lv_rx
                              vy = ( lv_py - lv_cyp ) / lv_ry ).
    lv_delta = angle_between( ux = ( lv_px - lv_cxp ) / lv_rx
                              uy = ( lv_py - lv_cyp ) / lv_ry
                              vx = ( 0 - lv_px - lv_cxp ) / lv_rx
                              vy = ( 0 - lv_py - lv_cyp ) / lv_ry ).
    IF sweep = abap_false AND lv_delta > 0.
      lv_delta = lv_delta - 2 * lv_pi.
    ELSEIF sweep = abap_true AND lv_delta < 0.
      lv_delta = lv_delta + 2 * lv_pi.
    ENDIF.

    " a curve for every quarter of a turn at most
    lv_parts = ceil( abs( lv_delta ) / ( lv_pi / 2 ) - '0.000001' ).
    IF lv_parts < 1.
      lv_parts = 1.
    ENDIF.
    lv_step = lv_delta / lv_parts.
    lv_t = tan( lv_step / 4 ) * 4 / 3.
    DO lv_parts TIMES.
      lv_from = lv_theta + ( sy-index - 1 ) * lv_step.
      lv_to = lv_from + lv_step.
      " on the circle of radius one, then stretched, turned and moved
      lv_u1 = cos( lv_from ) - lv_t * sin( lv_from ).
      lv_v1 = sin( lv_from ) + lv_t * cos( lv_from ).
      lv_u2 = cos( lv_to ) + lv_t * sin( lv_to ).
      lv_v2 = sin( lv_to ) - lv_t * cos( lv_to ).
      lv_u3 = cos( lv_to ).
      lv_v3 = sin( lv_to ).
      curve( x1 = lv_cx + lv_rx * lv_cos * lv_u1 - lv_ry * lv_sin * lv_v1
             y1 = lv_cy + lv_rx * lv_sin * lv_u1 + lv_ry * lv_cos * lv_v1
             x2 = lv_cx + lv_rx * lv_cos * lv_u2 - lv_ry * lv_sin * lv_v2
             y2 = lv_cy + lv_rx * lv_sin * lv_u2 + lv_ry * lv_cos * lv_v2
             x3 = lv_cx + lv_rx * lv_cos * lv_u3 - lv_ry * lv_sin * lv_v3
             y3 = lv_cy + lv_rx * lv_sin * lv_u3 + lv_ry * lv_cos * lv_v3 ).
    ENDDO.

  ENDMETHOD.

  METHOD text.

    DATA lv_name TYPE string.

    " the blanks of the file are one blank
    DATA(lv_text) = condense( val ).
    IF lv_text IS INITIAL OR ms_state-fill IS INITIAL OR ms_state-font_size <= 0.
      RETURN.
    ENDIF.

    DATA(lo_font) = mo_font.
    IF lo_font IS NOT BOUND.
      lv_name = `Helvetica`.
      IF ms_state-bold = abap_true AND ms_state-italic = abap_true.
        lv_name = `Helvetica-BoldOblique`.
      ELSEIF ms_state-bold = abap_true.
        lv_name = `Helvetica-Bold`.
      ELSEIF ms_state-italic = abap_true.
        lv_name = `Helvetica-Oblique`.
      ENDIF.
      lo_font = mo_pdf->font( lv_name ).
    ENDIF.
    mo_page->set_font( font = lo_font
                       size = ms_state-font_size * scale( ) * mo_pdf->scale( ) ).
    mo_page->set_text_color( ms_state-fill ).
    mo_page->text( x     = ms_state-a * x + ms_state-c * y + ms_state-e
                   y     = ms_state-b * x + ms_state-d * y + ms_state-f
                   val   = lv_text
                   align = SWITCH #( ms_state-anchor WHEN `middle` THEN `C` WHEN `end` THEN `R` ELSE `L` ) ).
    IF scale( ) > 0.
      result = mo_page->text_width( lv_text ) / scale( ).
    ENDIF.

  ENDMETHOD.

ENDCLASS.
