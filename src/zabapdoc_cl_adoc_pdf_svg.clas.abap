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
    " Helvetica, turned as well; groups and their transform; fill and
    " fill-rule, stroke with its width, ends, corners and dashes, and
    " opacity, as attributes or in a style attribute - also those of the
    " svg element itself, and currentColor.
    "
    " What is not: gradients and patterns (nothing is filled), clip
    " paths, masks, filters, pictures inside the picture, use, style
    " sheets. skipped( ) names what a picture has of them, and a colour
    " it does not know. The page has its colours, line width and font
    " back when the picture is drawn. The text is read with string handling of its own - no XML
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
    "! clipPath, mask, filter, pattern, image, use, style, the name of a
    "! colour that is none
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
    TYPES ty_t_tag TYPE STANDARD TABLE OF ty_s_tag WITH DEFAULT KEY.

    TYPES ty_t_number TYPE STANDARD TABLE OF f WITH DEFAULT KEY.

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
        "! what currentColor stands for
        color        TYPE string,
        "! in the units of the picture
        stroke_width TYPE f,
        "! of the element with all its groups, of its filling and of its
        "! outline: the property, and what the colour itself says
        opacity      TYPE f,
        fill_opacity TYPE f,
        fill_alpha   TYPE f,
        line_opacity TYPE f,
        line_alpha   TYPE f,
        "! the ends and the corners of a line as PDF counts them, 0 to 2
        cap          TYPE i,
        join         TYPE i,
        miter        TYPE f,
        "! dashes and gaps in the units of the picture; empty for a line
        dash         TYPE ty_t_number,
        dash_start   TYPE f,
        "! filled by the even-odd rule
        evenodd      TYPE abap_bool,
        font_size    TYPE f,
        bold         TYPE abap_bool,
        italic       TYPE abap_bool,
        "! start, middle or end
        anchor       TYPE string,
        "! not displayed, nor anything in it
        hidden       TYPE abap_bool,
        "! hidden, but what is in it can be visible again
        invisible    TYPE abap_bool,
      END OF ty_s_state.
    TYPES ty_t_state TYPE STANDARD TABLE OF ty_s_state WITH DEFAULT KEY.

    " A path on its way to the page: the commands of a d attribute and
    " their numbers
    TYPES:
      BEGIN OF ty_s_token,
        command TYPE string,
        number  TYPE f,
      END OF ty_s_token.
    TYPES ty_t_token TYPE STANDARD TABLE OF ty_s_token WITH DEFAULT KEY.

    " The words of a text that belong together: placed when all of them
    " are known, since they are centred or end at a point as one
    TYPES:
      BEGIN OF ty_s_piece,
        text  TYPE string,
        "! how far it is moved from where the piece before ended
        dx    TYPE f,
        dy    TYPE f,
        state TYPE ty_s_state,
      END OF ty_s_piece.
    TYPES ty_t_piece TYPE STANDARD TABLE OF ty_s_piece WITH DEFAULT KEY.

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
    " its text: the pieces, the point they start from, how far the next one
    " is moved, and whether a blank stands in front of it
    DATA mt_piece   TYPE ty_t_piece.
    DATA mv_text_x  TYPE f.
    DATA mv_text_y  TYPE f.
    DATA mv_text_dx TYPE f.
    DATA mv_text_dy TYPE f.
    DATA mv_blank   TYPE abap_bool.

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

    "! A length in the units of the picture: 5, 5px, 5mm, 1.2em, 50%
    "! @parameter font  | the font size an em is of
    "! @parameter whole | what a percentage is of
    CLASS-METHODS length
      IMPORTING
        val           TYPE string
        font          TYPE f DEFAULT 16
        whole         TYPE f DEFAULT 100
      RETURNING
        VALUE(result) TYPE f.

    "! The length of an attribute of the element with the state ms_state
    "! @parameter across | abap_true: a percentage is of the width of the
    "!                     picture, abap_false: of its height
    METHODS measure
      IMPORTING
        attrs         TYPE string
        name          TYPE string
        across        TYPE abap_bool
      RETURNING
        VALUE(result) TYPE f.

    "! A share from 0 to 1: 0.5 or 50%
    CLASS-METHODS share
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE f.

    "! A colour as RRGGBB: #fa0, #ffaa00, rgb(255,170,0), a name; empty
    "! for none and for what is no colour
    "! @parameter current | what currentColor stands for
    METHODS color
      IMPORTING
        val           TYPE string
        inherited     TYPE string
        current       TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! How opaque a colour is by itself: rgba(0,0,0,0.5), #0008, #00000080
    CLASS-METHODS alpha
      IMPORTING
        val           TYPE string
        inherited     TYPE f
      RETURNING
        VALUE(result) TYPE f.

    "! The colour of a name, in lower case; empty for one there is not
    CLASS-METHODS named_color
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! The dashes and gaps of a line
    CLASS-METHODS dashes
      IMPORTING
        val           TYPE string
        font          TYPE f
      RETURNING
        VALUE(result) TYPE ty_t_number.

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

    "! The state ms_state fills, or draws an outline
    METHODS fills
      IMPORTING
        open          TYPE abap_bool
      RETURNING
        VALUE(result) TYPE abap_bool.

    METHODS strokes
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! What is drawn is in a graphics state of its own: see-through, or a
    "! line with ends, corners or dashes
    METHODS own_graphics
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

    "! The start of a text or a part of it: its place, when it has one, and
    "! how far it is moved
    METHODS text_start
      IMPORTING
        name  TYPE string
        attrs TYPE string.

    "! Words of a text, kept in mt_piece
    METHODS text_words
      IMPORTING
        val TYPE string.

    "! Writes the pieces of mt_piece
    METHODS text_end.

    "! The font of a piece of text on the page
    METHODS text_font
      IMPORTING
        state TYPE ty_s_state.

    "! Words at a point of the picture, turned as the picture is
    METHODS text_write
      IMPORTING
        x   TYPE f
        y   TYPE f
        val TYPE string.

    METHODS skip
      IMPORTING
        name TYPE string.

ENDCLASS.



CLASS zabapdoc_cl_adoc_pdf_svg IMPLEMENTATION.

  METHOD is_svg.

    DATA lv_byte TYPE x LENGTH 1.

    " a text: it starts with a tag, after a byte order mark and blanks
    DATA lv_length TYPE i.
    DATA lv_offset TYPE i.
        DATA temp1 TYPE xsdboolean.
    lv_length = xstrlen( val ).
    lv_offset = 0.
    WHILE lv_offset < lv_length AND lv_offset < 16.
      lv_byte = val+lv_offset(1).
      IF lv_byte = '3C'.
        temp1 = boolc( find( val = to_lower( zabapdoc_cl_adoc_pdf_context=>conv_get_string_by_xstring( val ) )
sub = `<svg` ) >= 0 ).
        result = temp1.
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
    FIELD-SYMBOLS <tag> LIKE LINE OF result->mt_tag.
      DATA lv_found LIKE abap_true.
      DATA lt_box TYPE zabapdoc_cl_adoc_pdf_svg=>ty_t_number.
      FIELD-SYMBOLS <temp1> LIKE LINE OF lt_box.
      DATA temp2 LIKE sy-tabix.
      FIELD-SYMBOLS <temp2> LIKE LINE OF lt_box.
      DATA temp3 LIKE sy-tabix.
        FIELD-SYMBOLS <temp3> LIKE LINE OF lt_box.
        DATA temp4 LIKE sy-tabix.
        FIELD-SYMBOLS <temp5> LIKE LINE OF lt_box.
        DATA temp6 LIKE sy-tabix.
        FIELD-SYMBOLS <temp7> LIKE LINE OF lt_box.
        DATA temp8 LIKE sy-tabix.
        FIELD-SYMBOLS <temp9> LIKE LINE OF lt_box.
        DATA temp10 LIKE sy-tabix.

    lv_text = val.
    CREATE OBJECT result.
    result->scan( lv_text ).

    " the picture: its viewBox, or its width and height from 0, 0
    LOOP AT result->mt_tag ASSIGNING <tag> WHERE name = `svg` AND kind <> cs_kind-close.
      lv_found = abap_true.
      lt_box = numbers( attribute( attrs = <tag>-attrs
                                         name  = `viewBox` ) ).
      IF lines( lt_box ) = 4.
        temp2 = sy-tabix.
        READ TABLE lt_box INDEX 3 ASSIGNING <temp1>.
        sy-tabix = temp2.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
      ENDIF.
      IF lines( lt_box ) = 4 AND <temp1> > 0.
        temp3 = sy-tabix.
        READ TABLE lt_box INDEX 4 ASSIGNING <temp2>.
        sy-tabix = temp3.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
      ENDIF.
      IF lines( lt_box ) = 4 AND <temp1> > 0 AND <temp2> > 0.
        temp4 = sy-tabix.
        READ TABLE lt_box INDEX 1 ASSIGNING <temp3>.
        sy-tabix = temp4.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        result->mv_left = <temp3>.
        temp6 = sy-tabix.
        READ TABLE lt_box INDEX 2 ASSIGNING <temp5>.
        sy-tabix = temp6.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        result->mv_top = <temp5>.
        temp8 = sy-tabix.
        READ TABLE lt_box INDEX 3 ASSIGNING <temp7>.
        sy-tabix = temp8.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        result->mv_width = <temp7>.
        temp10 = sy-tabix.
        READ TABLE lt_box INDEX 4 ASSIGNING <temp9>.
        sy-tabix = temp10.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        result->mv_height = <temp9>.
      ELSE.
        result->mv_width = length( attribute( attrs = <tag>-attrs
                                              name  = `width` ) ).
        result->mv_height = length( attribute( attrs = <tag>-attrs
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
      DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.

    " known when the picture was drawn - before that, on a page nobody keeps
    IF mv_drawn = abap_false.
      lo_pdf = zabapdoc_cl_adoc_pdf=>create( ).
      draw( pdf  = lo_pdf
            page = lo_pdf->add_page( )
            x    = 0
            y    = 0 ).
    ENDIF.
    result = mt_skipped.

  ENDMETHOD.

  METHOD skip.

    DATA temp11 LIKE sy-subrc.
    READ TABLE mt_skipped WITH KEY table_line = name TRANSPORTING NO FIELDS.
    temp11 = sy-subrc.
    IF NOT temp11 = 0.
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
    DATA lv_first TYPE string.
    DATA lv_last  TYPE string.
    " inside a text element: a blank between two of its parts counts
    DATA lv_text_open TYPE abap_bool.

    DATA lv_text TYPE string.
    DATA lv_length TYPE i.
          DATA temp12 TYPE string.
          DATA temp13 TYPE string.
      DATA lv_tail TYPE string.
      DATA temp14 TYPE zabapdoc_cl_adoc_pdf_svg=>ty_s_tag-kind.
        DATA temp2 TYPE xsdboolean.
    lv_text = replace( val  = val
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
    lv_length = strlen( lv_text ).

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
        IF condense( ls_tag-text ) <> `` OR lv_text_open = abap_true.
          " &amp; and the characters written as a number, &#233; or &#xE9;
          " - the blanks at both ends stay: they part it from what is beside
          IF substring( val = ls_tag-text
len = 1 ) = ` `.
            temp12 = ` `.
          ELSE.
            CLEAR temp12.
          ENDIF.
          lv_first = temp12.
          IF substring( val = ls_tag-text
off = strlen( ls_tag-text ) - 1 ) = ` `.
            temp13 = ` `.
          ELSE.
            CLEAR temp13.
          ENDIF.
          lv_last = temp13.
          ls_tag-text = lv_first && condense( zabapdoc_cl_adoc_pdf_html=>plain_text( ls_tag-text ) ) && lv_last.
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
      lv_tail = substring( val = lv_inner
                                 off = strlen( lv_inner ) - 1 ).
      IF lv_inner(1) = `/`.
        temp14 = cs_kind-close.
      ELSEIF lv_tail = `/`.
        temp14 = cs_kind-empty.
      ELSE.
        temp14 = cs_kind-open.
      ENDIF.
      ls_tag-kind = temp14.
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
        ls_tag-name = substring_after( val = ls_tag-name
                                       sub = `:`
                                       occ = -1 ).
      ENDIF.
      ls_tag-name = to_lower( ls_tag-name ).
      IF ls_tag-name = `text`.
        temp2 = boolc( ls_tag-kind = cs_kind-open ).
        lv_text_open = temp2.
      ENDIF.
      INSERT ls_tag INTO TABLE mt_tag.
    ENDWHILE.

  ENDMETHOD.

  METHOD attribute.

    DATA lv_quote TYPE string.

    DATA lv_at TYPE i.
    DATA lv_from TYPE i.
    DATA lv_to TYPE i.
    lv_at = find( val = attrs
                        sub = | { name }=| ).
    IF lv_at < 0.
      RETURN.
    ENDIF.
    lv_from = lv_at + strlen( name ) + 2.
    IF lv_from >= strlen( attrs ).
      RETURN.
    ENDIF.
    lv_quote = substring( val = attrs
                          off = lv_from
                          len = 1 ).
    IF lv_quote <> `"` AND lv_quote <> `'`.
      RETURN.
    ENDIF.
    lv_to = find( val = attrs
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
    TYPES temp1 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_part TYPE temp1.
    DATA lv_part LIKE LINE OF lt_part.
      DATA lv_name TYPE string.
      DATA lv_value TYPE string.
    SPLIT attribute( attrs = attrs
                     name  = `style` ) AT `;` INTO TABLE lt_part.
    LOOP AT lt_part INTO lv_part.
      SPLIT lv_part AT `:` INTO lv_name lv_value.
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

    DATA lv_length TYPE i.
    DATA lv_index TYPE i.
      DATA lv_ends LIKE abap_false.
      DATA lv_starts LIKE abap_false.
    lv_length = strlen( val ).
    lv_index = 0.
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
      lv_ends = abap_false.
      lv_starts = abap_false.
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

    DATA lt_number TYPE zabapdoc_cl_adoc_pdf_svg=>ty_t_number.
      FIELD-SYMBOLS <temp15> LIKE LINE OF lt_number.
      DATA temp16 LIKE sy-tabix.
    lt_number = numbers( val ).
    IF lt_number IS NOT INITIAL.
      temp16 = sy-tabix.
      READ TABLE lt_number INDEX 1 ASSIGNING <temp15>.
      sy-tabix = temp16.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      result = <temp15>.
    ENDIF.

  ENDMETHOD.

  METHOD to_number.

    DATA lv_exponent TYPE i.

    " mantissa and exponent, each as ABAP reads it: -0.5 and 3
    DATA lv_mantissa TYPE string.
    DATA lv_power TYPE string.
    DATA lv_negative TYPE abap_bool.
    DATA temp3 TYPE xsdboolean.
      DATA temp17 TYPE i.
    SPLIT val AT `E` INTO lv_mantissa lv_power.
    temp3 = boolc( strlen( lv_mantissa ) > 0 AND substring( val = lv_mantissa
len = 1 ) = `-` ).
    lv_negative = temp3.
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
    TRY.
        result = lv_mantissa.
      CATCH cx_root.
        " more digits than a number has
        RETURN.
    ENDTRY.
    IF lv_negative = abap_true.
      result = 0 - result.
    ENDIF.
    lv_power = replace( val  = lv_power
                        sub  = `+`
                        with = `` ).
    IF lv_power IS NOT INITIAL AND lv_power CO `-0123456789` AND lv_power CA `0123456789`.
      " a thousand million is far outside of every picture
      IF strlen( lv_power ) > 3 AND lv_power(1) = `-`.
        temp17 = -99.
      ELSEIF strlen( lv_power ) > 3.
        temp17 = 9.
      ELSE.
        temp17 = lv_power.
      ENDIF.
      lv_exponent = temp17.
      WHILE lv_exponent > 0 AND abs( result ) < 1000000000.
        result = result * 10.
        lv_exponent = lv_exponent - 1.
      ENDWHILE.
      WHILE lv_exponent < 0 AND abs( result ) > '0.000000001'.
        result = result / 10.
        lv_exponent = lv_exponent + 1.
      ENDWHILE.
    ENDIF.

  ENDMETHOD.

  METHOD length.

    " a number and its unit, 96 units of the picture to the inch
    DATA lv_unit TYPE string.
    DATA lv_value TYPE string.
    DATA lv_length TYPE i.
        DATA temp18 TYPE f.

    result = number( val ).
    lv_value = to_lower( condense( val ) ).
    lv_length = strlen( lv_value ).
    IF lv_length > 1 AND substring( val = lv_value
                                    off = lv_length - 1 ) = `%`.
      result = result * whole / 100.
      RETURN.
    ENDIF.
    IF lv_length > 2.
      lv_unit = substring( val = lv_value
                           off = lv_length - 2 ).
    ENDIF.
    CASE lv_unit.
      WHEN `mm`.
        result = result * 96 / '25.4'.
      WHEN `cm`.
        result = result * 96 / '2.54'.
      WHEN `in`.
        result = result * 96.
      WHEN `pt`.
        result = result * 96 / 72.
      WHEN `pc`.
        result = result * 16.
      WHEN `em`.
        " rem: of the font size of the picture
        IF lv_value CS `rem`.
          temp18 = 16.
        ELSE.
          temp18 = font.
        ENDIF.
        result = result * temp18.
      WHEN `ex`.
        result = result * font / 2.
    ENDCASE.

  ENDMETHOD.

  METHOD measure.

    DATA temp19 TYPE f.
    IF across = abap_true.
      temp19 = mv_width.
    ELSE.
      temp19 = mv_height.
    ENDIF.
    result = length( val   = attribute( attrs = attrs
                                        name  = name )
                     font  = ms_state-font_size
                     whole = temp19 ).

  ENDMETHOD.

  METHOD share.

    result = length( val   = val
                     whole = 1 ).
    result = nmax( val1 = 0
                   val2 = nmin( val1 = 1
                                val2 = result ) ).

  ENDMETHOD.

  METHOD hex.

    DATA lv_value TYPE i.
    DATA lv_digits TYPE string.

    lv_value = nmin( val1 = 255
                     val2 = nmax( val1 = 0
                                  val2 = round( val = val
                                                dec = 0 ) ) ).
    lv_digits = `0123456789ABCDEF`.
    result = substring( val = lv_digits
                        off = lv_value DIV 16
                        len = 1 ) && substring( val = lv_digits
                                                off = lv_value MOD 16
                                                len = 1 ).

  ENDMETHOD.

  METHOD color.

    DATA lv_value TYPE string.
      DATA lt_part TYPE zabapdoc_cl_adoc_pdf_svg=>ty_t_number.
      DATA temp20 TYPE f.
      DATA lv_factor LIKE temp20.
      DATA lv_red TYPE f.
      DATA lv_green TYPE f.
      DATA lv_blue TYPE f.
      FIELD-SYMBOLS <temp21> LIKE LINE OF lt_part.
      DATA temp22 LIKE sy-tabix.
      FIELD-SYMBOLS <temp23> LIKE LINE OF lt_part.
      DATA temp24 LIKE sy-tabix.
      FIELD-SYMBOLS <temp25> LIKE LINE OF lt_part.
      DATA temp26 LIKE sy-tabix.
    lv_value = to_lower( condense( val ) ).
    IF lv_value IS INITIAL OR lv_value = `inherit`.
      result = inherited.
      RETURN.
    ENDIF.
    IF lv_value = `none` OR lv_value = `transparent`.
      RETURN.
    ENDIF.
    IF lv_value = `currentcolor`.
      result = current.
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
        " of eight are: alpha( )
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

    IF find( val = lv_value
             sub = `rgb(` ) = 0 OR find( val = lv_value
                                         sub = `rgba(` ) = 0.
      lt_part = numbers( lv_value ).
      IF lines( lt_part ) < 3.
        result = inherited.
        RETURN.
      ENDIF.
      " rgb(100%,50%,0%) is rgb(255,127.5,0); one percentage is the opacity
      IF count( val = lv_value
sub = `%` ) >= 3.
        temp20 = '2.55'.
      ELSE.
        temp20 = 1.
      ENDIF.
      lv_factor = temp20.
      " the parts as variables: the downport makes a field symbol of a
      " table expression, and the transpiled runtime multiplies a field
      " symbol of a float wrongly
      temp22 = sy-tabix.
      READ TABLE lt_part INDEX 1 ASSIGNING <temp21>.
      sy-tabix = temp22.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_red = <temp21>.
      temp24 = sy-tabix.
      READ TABLE lt_part INDEX 2 ASSIGNING <temp23>.
      sy-tabix = temp24.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_green = <temp23>.
      temp26 = sy-tabix.
      READ TABLE lt_part INDEX 3 ASSIGNING <temp25>.
      sy-tabix = temp26.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_blue = <temp25>.
      result = hex( lv_red * lv_factor ) && hex( lv_green * lv_factor ) && hex( lv_blue * lv_factor ).
      RETURN.
    ENDIF.

    result = named_color( lv_value ).
    IF result IS INITIAL.
      " a name, or a way to write a colour, this class does not know
      skip( lv_value ).
      result = inherited.
    ENDIF.

  ENDMETHOD.

  METHOD alpha.
    DATA lv_value TYPE string.
    DATA lv_length TYPE i.
      DATA lv_hex TYPE x LENGTH 1.
      DATA lv_byte TYPE i.
      DATA temp27 TYPE string.
      DATA lt_part TYPE zabapdoc_cl_adoc_pdf_svg=>ty_t_number.
        FIELD-SYMBOLS <temp28> LIKE LINE OF lt_part.
        DATA temp29 LIKE sy-tabix.

    result = 1.
    lv_value = to_upper( condense( val ) ).
    IF lv_value IS INITIAL OR lv_value = `INHERIT`.
      result = inherited.
      RETURN.
    ENDIF.
    lv_length = strlen( lv_value ).

    " #RGBA and #RRGGBBAA: the last digit, twice, or the last two
    IF lv_value(1) = `#`.
      IF lv_value CN `#0123456789ABCDEF` OR ( lv_length <> 5 AND lv_length <> 9 ).
        RETURN.
      ENDIF.
      IF lv_length = 5.
        temp27 = repeat( val = substring( val = lv_value
off = 4 )
occ = 2 ).
      ELSE.
        temp27 = substring( val = lv_value
off = 7 ).
      ENDIF.
      lv_hex = temp27.
      lv_byte = lv_hex.
      result = lv_byte / 255.
      RETURN.
    ENDIF.

    " the fourth value of rgb( ) and rgba( )
    IF find( val = lv_value
             sub = `RGB` ) = 0.
      lt_part = numbers( lv_value ).
      IF lines( lt_part ) >= 4.
        temp29 = sy-tabix.
        READ TABLE lt_part INDEX 4 ASSIGNING <temp28>.
        sy-tabix = temp29.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        result = <temp28>.
        IF substring( val = lv_value
                      off = nmax( val1 = 0
                                  val2 = lv_length - 2 ) ) = `%)`
            AND count( val = lv_value
                       sub = `%` ) <> 3.
          result = result / 100.
        ENDIF.
        result = nmax( val1 = 0
                       val2 = nmin( val1 = 1
                                    val2 = result ) ).
      ENDIF.
    ENDIF.

  ENDMETHOD.

  METHOD named_color.

    " the colours of CSS
    DATA lv_colors TYPE string.
    DATA lv_at TYPE i.
    lv_colors = ` aliceblue:F0F8FF antiquewhite:FAEBD7 aqua:00FFFF aquamarine:7FFFD4 azure:F0FFFF beige:F5F5DC` &&
                ` bisque:FFE4C4 black:000000 blanchedalmond:FFEBCD blue:0000FF blueviolet:8A2BE2 brown:A52A2A` &&
                ` burlywood:DEB887 cadetblue:5F9EA0 chartreuse:7FFF00 chocolate:D2691E coral:FF7F50` &&
                ` cornflowerblue:6495ED cornsilk:FFF8DC crimson:DC143C cyan:00FFFF darkblue:00008B darkcyan:008B8B` &&
                ` darkgoldenrod:B8860B darkgray:A9A9A9 darkgreen:006400 darkgrey:A9A9A9 darkkhaki:BDB76B` &&
                ` darkmagenta:8B008B darkolivegreen:556B2F darkorange:FF8C00 darkorchid:9932CC darkred:8B0000` &&
                ` darksalmon:E9967A darkseagreen:8FBC8F darkslateblue:483D8B darkslategray:2F4F4F` &&
                ` darkslategrey:2F4F4F darkturquoise:00CED1 darkviolet:9400D3 deeppink:FF1493 deepskyblue:00BFFF` &&
                ` dimgray:696969 dimgrey:696969 dodgerblue:1E90FF firebrick:B22222 floralwhite:FFFAF0` &&
                ` forestgreen:228B22 fuchsia:FF00FF gainsboro:DCDCDC ghostwhite:F8F8FF gold:FFD700 goldenrod:DAA520` &&
                ` gray:808080 green:008000 greenyellow:ADFF2F grey:808080 honeydew:F0FFF0 hotpink:FF69B4` &&
                ` indianred:CD5C5C indigo:4B0082 ivory:FFFFF0 khaki:F0E68C lavender:E6E6FA lavenderblush:FFF0F5` &&
                ` lawngreen:7CFC00 lemonchiffon:FFFACD lightblue:ADD8E6 lightcoral:F08080 lightcyan:E0FFFF` &&
                ` lightgoldenrodyellow:FAFAD2 lightgray:D3D3D3 lightgreen:90EE90 lightgrey:D3D3D3 lightpink:FFB6C1` &&
                ` lightsalmon:FFA07A lightseagreen:20B2AA lightskyblue:87CEFA lightslategray:778899` &&
                ` lightslategrey:778899 lightsteelblue:B0C4DE lightyellow:FFFFE0 lime:00FF00 limegreen:32CD32` &&
                ` linen:FAF0E6 magenta:FF00FF maroon:800000 mediumaquamarine:66CDAA mediumblue:0000CD` &&
                ` mediumorchid:BA55D3 mediumpurple:9370DB mediumseagreen:3CB371 mediumslateblue:7B68EE` &&
                ` mediumspringgreen:00FA9A mediumturquoise:48D1CC mediumvioletred:C71585 midnightblue:191970` &&
                ` mintcream:F5FFFA mistyrose:FFE4E1 moccasin:FFE4B5 navajowhite:FFDEAD navy:000080 oldlace:FDF5E6` &&
                ` olive:808000 olivedrab:6B8E23 orange:FFA500 orangered:FF4500 orchid:DA70D6 palegoldenrod:EEE8AA` &&
                ` palegreen:98FB98 paleturquoise:AFEEEE palevioletred:DB7093 papayawhip:FFEFD5 peachpuff:FFDAB9` &&
                ` peru:CD853F pink:FFC0CB plum:DDA0DD powderblue:B0E0E6 purple:800080 rebeccapurple:663399 red:FF0000` &&
                ` rosybrown:BC8F8F royalblue:4169E1 saddlebrown:8B4513 salmon:FA8072 sandybrown:F4A460` &&
                ` seagreen:2E8B57 seashell:FFF5EE sienna:A0522D silver:C0C0C0 skyblue:87CEEB slateblue:6A5ACD` &&
                ` slategray:708090 slategrey:708090 snow:FFFAFA springgreen:00FF7F steelblue:4682B4 tan:D2B48C` &&
                ` teal:008080 thistle:D8BFD8 tomato:FF6347 turquoise:40E0D0 violet:EE82EE wheat:F5DEB3 white:FFFFFF` &&
                ` whitesmoke:F5F5F5 yellow:FFFF00 yellowgreen:9ACD32`.
    lv_at = find( val = lv_colors
                        sub = | { val }:| ).
    IF lv_at >= 0.
      result = substring( val = lv_colors
                          off = lv_at + strlen( val ) + 2
                          len = 6 ).
    ENDIF.

  ENDMETHOD.

  METHOD dashes.

    " 5 3, or 5px,3px; with an odd number of values once more from the
    " start. PDF does the same, but not with nothing but zeros
    DATA lv_sum TYPE f.

    TYPES temp2 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_part TYPE temp2.
    DATA lv_part LIKE LINE OF lt_part.
      DATA lv_length TYPE f.
    SPLIT condense( translate( val  = val
                               from = `,`
                               to   = ` ` ) ) AT ` ` INTO TABLE lt_part.
    LOOP AT lt_part INTO lv_part.
      IF lv_part NA `0123456789`.
        CLEAR result.
        RETURN.
      ENDIF.
      lv_length = length( val  = lv_part
                                font = font ).
      IF lv_length < 0.
        CLEAR result.
        RETURN.
      ENDIF.
      lv_sum = lv_sum + lv_length.
      INSERT lv_length INTO TABLE result.
    ENDLOOP.
    IF lv_sum <= 0.
      CLEAR result.
    ENDIF.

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
    TYPES temp3 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_part TYPE temp3.
    DATA lv_part LIKE LINE OF lt_part.
      DATA lv_name TYPE string.
      DATA lv_values TYPE string.
      DATA lt_value TYPE zabapdoc_cl_adoc_pdf_svg=>ty_t_number.
      DATA lv_count TYPE i.
      DATA lv_value LIKE LINE OF lt_value.
            DATA temp30 TYPE f.
            DATA temp31 TYPE f.

    result = state.
    " translate(10,20) rotate(45) scale(2): one after the other
    SPLIT transform AT `)` INTO TABLE lt_part.
    LOOP AT lt_part INTO lv_part.
      SPLIT lv_part AT `(` INTO lv_name lv_values.
      lv_name = to_lower( condense( replace( val  = lv_name
                                             sub  = `,`
                                             with = ``
                                             occ  = 0 ) ) ).
      lt_value = numbers( lv_values ).
      lv_count = lines( lt_value ).
      CLEAR: lv_1, lv_2, lv_3, lv_4, lv_5, lv_6.
      LOOP AT lt_value INTO lv_value.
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
            IF lv_count >= 2.
              temp30 = lv_2.
            ELSE.
              temp30 = 0.
            ENDIF.
            result = multiplied( state = result
                                 a     = 1
                                 b     = 0
                                 c     = 0
                                 d     = 1
                                 e     = lv_1
                                 f     = temp30 ).
          ENDIF.
        WHEN `scale`.
          IF lv_count >= 1.
            IF lv_count >= 2.
              temp31 = lv_2.
            ELSE.
              temp31 = lv_1.
            ENDIF.
            result = multiplied( state = result
                                 a     = lv_1
                                 b     = 0
                                 c     = 0
                                 d     = temp31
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
    DATA lv_transform TYPE string.
    DATA lv_value TYPE string.
    DATA temp1 TYPE string.
    DATA temp2 TYPE string.
    DATA temp3 TYPE string.
      DATA temp4 TYPE xsdboolean.
      DATA temp5 TYPE xsdboolean.

    result = parent.
    lv_transform = attribute( attrs = attrs
                                    name  = `transform` ).
    IF lv_transform IS NOT INITIAL.
      result = transformed( state     = result
                            transform = lv_transform ).
    ENDIF.

    " of a text - first, since an em is of the font size
    lv_value = property( attrs = attrs
                               name  = `font-size` ).
    IF number( lv_value ) > 0.
      result-font_size = length( val   = lv_value
                                 font  = parent-font_size
                                 whole = parent-font_size ).
    ENDIF.

    " its colours
    result-color = color( val       = property( attrs = attrs
                                                name  = `color` )
                          inherited = parent-color
                          current   = parent-color ).
    lv_value = property( attrs = attrs
                         name  = `fill` ).
    result-fill = color( val       = lv_value
                         inherited = parent-fill
                         current   = result-color ).
    result-fill_alpha = alpha( val       = lv_value
                               inherited = parent-fill_alpha ).
    lv_value = property( attrs = attrs
                         name  = `stroke` ).
    result-stroke = color( val       = lv_value
                           inherited = parent-stroke
                           current   = result-color ).
    result-line_alpha = alpha( val       = lv_value
                               inherited = parent-line_alpha ).

    " the opacity of a group counts for all that is in it, the other two
    " are handed down as a colour is
    lv_value = property( attrs = attrs
                         name  = `opacity` ).
    IF lv_value CA `0123456789`.
      result-opacity = result-opacity * share( lv_value ).
    ENDIF.
    lv_value = property( attrs = attrs
                         name  = `fill-opacity` ).
    IF lv_value CA `0123456789`.
      result-fill_opacity = share( lv_value ).
    ENDIF.
    lv_value = property( attrs = attrs
                         name  = `stroke-opacity` ).
    IF lv_value CA `0123456789`.
      result-line_opacity = share( lv_value ).
    ENDIF.

    " its line
    lv_value = property( attrs = attrs
                         name  = `stroke-width` ).
    IF lv_value CA `0123456789`.
      result-stroke_width = length( val  = lv_value
                                    font = result-font_size ).
    ENDIF.
    temp1 = to_lower( property( attrs = attrs name = `stroke-linecap` ) ).
    CASE temp1.
      WHEN `butt`.
        result-cap = 0.
      WHEN `round`.
        result-cap = 1.
      WHEN `square`.
        result-cap = 2.
    ENDCASE.
    temp2 = to_lower( property( attrs = attrs name = `stroke-linejoin` ) ).
    CASE temp2.
      WHEN `miter` OR `miter-clip` OR `arcs`.
        result-join = 0.
      WHEN `round`.
        result-join = 1.
      WHEN `bevel`.
        result-join = 2.
    ENDCASE.
    lv_value = property( attrs = attrs
                         name  = `stroke-miterlimit` ).
    IF number( lv_value ) >= 1.
      result-miter = number( lv_value ).
    ENDIF.
    lv_value = to_lower( property( attrs = attrs
                                   name  = `stroke-dasharray` ) ).
    IF lv_value IS NOT INITIAL AND lv_value <> `inherit`.
      result-dash = dashes( val  = lv_value
                            font = result-font_size ).
    ENDIF.
    lv_value = property( attrs = attrs
                         name  = `stroke-dashoffset` ).
    IF lv_value CA `0123456789`.
      result-dash_start = length( val  = lv_value
                                  font = result-font_size ).
    ENDIF.

    temp3 = to_lower( property( attrs = attrs name = `fill-rule` ) ).
    CASE temp3.
      WHEN `evenodd`.
        result-evenodd = abap_true.
      WHEN `nonzero`.
        result-evenodd = abap_false.
    ENDCASE.

    IF property( attrs = attrs
                 name  = `display` ) = `none`.
      result-hidden = abap_true.
    ENDIF.
    CASE property( attrs = attrs
                   name  = `visibility` ).
      WHEN `hidden` OR `collapse`.
        result-invisible = abap_true.
      WHEN `visible`.
        result-invisible = abap_false.
    ENDCASE.

    " and the cut and the place of a text
    lv_value = to_lower( property( attrs = attrs
                                   name  = `font-weight` ) ).
    IF lv_value IS NOT INITIAL.
      temp4 = boolc( lv_value = `bold` OR lv_value = `bolder` OR number( lv_value ) >= 600 ).
      result-bold = temp4.
    ENDIF.
    lv_value = to_lower( property( attrs = attrs
                                   name  = `font-style` ) ).
    IF lv_value IS NOT INITIAL.
      temp5 = boolc( lv_value = `italic` OR lv_value = `oblique` ).
      result-italic = temp5.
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
    DATA lv_text  TYPE abap_bool.
    FIELD-SYMBOLS <tag> LIKE LINE OF mt_tag.
      FIELD-SYMBOLS <temp32> LIKE LINE OF lt_state.
      DATA temp33 LIKE sy-tabix.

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
    ls_state-color = `000000`.
    ls_state-opacity = 1.
    ls_state-fill_opacity = 1.
    ls_state-fill_alpha = 1.
    ls_state-line_opacity = 1.
    ls_state-line_alpha = 1.
    ls_state-miter = 4.
    ls_state-font_size = 16.
    ls_state-anchor = `start`.
    INSERT ls_state INTO TABLE lt_state.

    " colours, line and font of the page are those of before afterwards
    " a corner is cut off where it is longer than 4 times the line width -
    " 10 times is what a page begins with
    mo_page->save( ).
    mo_page->raw( `4 M` ).

    LOOP AT mt_tag ASSIGNING <tag>.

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

      temp33 = sy-tabix.
      READ TABLE lt_state INDEX lines( lt_state ) ASSIGNING <temp32>.
      sy-tabix = temp33.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      ls_state = <temp32>.

      CASE <tag>-kind.

        WHEN cs_kind-close.
          IF lines( lt_state ) > 1.
            DELETE lt_state INDEX lines( lt_state ).
          ENDIF.
          IF <tag>-name = `text`.
            text_end( ).
            lv_text = abap_false.
          ENDIF.

        WHEN cs_kind-text.
          " the words of a text element, one after the other
          IF lv_text = abap_true AND ls_state-hidden = abap_false.
            ms_state = ls_state.
            text_words( <tag>-text ).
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
            WHEN `image` OR `use` OR `textpath`.
              skip( <tag>-name ).
            WHEN `svg`.
              " a picture in the picture: drawn, but not in a place of its own
              IF lines( lt_state ) > 1.
                skip( <tag>-name ).
              ENDIF.
          ENDCASE.

          " what the picture itself says counts for all of it: an icon has
          " its colours there
          ms_state = state_of( parent = ls_state
                               attrs  = <tag>-attrs ).
          IF <tag>-name = `text` OR <tag>-name = `tspan`.
            lv_text = abap_true.
            text_start( name  = <tag>-name
                        attrs = <tag>-attrs ).
            IF <tag>-name = `text` AND <tag>-kind = cs_kind-empty.
              lv_text = abap_false.
            ENDIF.
          ELSEIF ms_state-hidden = abap_false AND ms_state-invisible = abap_false.
            shape( name  = <tag>-name
                   attrs = <tag>-attrs ).
          ENDIF.
          IF <tag>-kind = cs_kind-open.
            INSERT ms_state INTO TABLE lt_state.
          ENDIF.

      ENDCASE.
    ENDLOOP.

    " a text that is not closed
    text_end( ).
    mo_page->restore( ).

    CLEAR mo_pdf.
    CLEAR mo_page.
    CLEAR mo_font.

  ENDMETHOD.

  METHOD shape.
        DATA lv_w TYPE f.
        DATA lv_h TYPE f.
          DATA lv_rx TYPE f.
          DATA lv_ry TYPE f.
        DATA lt_point TYPE zabapdoc_cl_adoc_pdf_svg=>ty_t_number.
          DATA lv_x TYPE f.
          DATA lv_y TYPE f.
          DATA lv_index TYPE i.
            FIELD-SYMBOLS <temp34> LIKE LINE OF lt_point.
            DATA temp35 LIKE sy-tabix.
            FIELD-SYMBOLS <temp36> LIKE LINE OF lt_point.
            DATA temp37 LIKE sy-tabix.

    CASE name.

      WHEN `path`.
        IF painted( ) = abap_true.
          path( attribute( attrs = attrs
                           name  = `d` ) ).
          paint( ).
        ENDIF.

      WHEN `rect`.
        lv_w = measure( attrs  = attrs
                              name   = `width`
                              across = abap_true ).
        lv_h = measure( attrs  = attrs
                              name   = `height`
                              across = abap_false ).
        IF lv_w > 0 AND lv_h > 0 AND painted( ) = abap_true.
          " one radius stands for the other
          lv_rx = measure( attrs  = attrs
                                 name   = `rx`
                                 across = abap_true ).
          lv_ry = measure( attrs  = attrs
                                 name   = `ry`
                                 across = abap_false ).
          IF lv_rx <= 0.
            lv_rx = lv_ry.
          ENDIF.
          IF lv_ry <= 0.
            lv_ry = lv_rx.
          ENDIF.
          rectangle( x  = measure( attrs  = attrs
                                   name   = `x`
                                   across = abap_true )
                     y  = measure( attrs  = attrs
                                   name   = `y`
                                   across = abap_false )
                     w  = lv_w
                     h  = lv_h
                     rx = nmin( val1 = lv_rx
                                val2 = lv_w / 2 )
                     ry = nmin( val1 = lv_ry
                                val2 = lv_h / 2 ) ).
          paint( ).
        ENDIF.

      WHEN `circle` OR `ellipse`.
        lv_rx = measure( attrs  = attrs
                         name   = `rx`
                         across = abap_true ).
        lv_ry = measure( attrs  = attrs
                         name   = `ry`
                         across = abap_false ).
        IF name = `circle`.
          lv_rx = measure( attrs  = attrs
                           name   = `r`
                           across = abap_true ).
          lv_ry = lv_rx.
        ENDIF.
        IF lv_rx > 0 AND lv_ry > 0 AND painted( ) = abap_true.
          ellipse( cx = measure( attrs  = attrs
                                 name   = `cx`
                                 across = abap_true )
                   cy = measure( attrs  = attrs
                                 name   = `cy`
                                 across = abap_false )
                   rx = lv_rx
                   ry = lv_ry ).
          paint( ).
        ENDIF.

      WHEN `line`.
        IF painted( abap_true ) = abap_true.
          move( x = measure( attrs  = attrs
                             name   = `x1`
                             across = abap_true )
                y = measure( attrs  = attrs
                             name   = `y1`
                             across = abap_false ) ).
          line( x = measure( attrs  = attrs
                             name   = `x2`
                             across = abap_true )
                y = measure( attrs  = attrs
                             name   = `y2`
                             across = abap_false ) ).
          paint( abap_true ).
        ENDIF.

      WHEN `polyline` OR `polygon`.
        lt_point = numbers( attribute( attrs = attrs
                                             name  = `points` ) ).
        IF lines( lt_point ) >= 4 AND painted( ) = abap_true.
          " the point into variables first: the downport makes a field
          " symbol of a table expression, and the transpiled runtime
          " multiplies a field symbol of a float wrongly
          lv_index = 1.
          WHILE lv_index < lines( lt_point ).
            temp35 = sy-tabix.
            READ TABLE lt_point INDEX lv_index ASSIGNING <temp34>.
            sy-tabix = temp35.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            lv_x = <temp34>.
            temp37 = sy-tabix.
            READ TABLE lt_point INDEX lv_index + 1 ASSIGNING <temp36>.
            sy-tabix = temp37.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            lv_y = <temp36>.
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

    DATA lv_scale  TYPE f.
    DATA lv_dashes TYPE string.

    DATA lv_fill TYPE abap_bool.
    DATA lv_stroke TYPE abap_bool.
    DATA temp6 TYPE xsdboolean.
          DATA lv_dash LIKE LINE OF ms_state-dash.
    lv_fill = fills( open ).
    lv_stroke = strokes( ).
    temp6 = boolc( lv_fill = abap_true OR lv_stroke = abap_true ).
    result = temp6.
    IF result = abap_false.
      RETURN.
    ENDIF.
    lv_scale = scale( ) * mo_pdf->scale( ).
    " see-through, dashes: in a graphics state of its own, which paint( )
    " ends
    IF own_graphics( ) = abap_true.
      mo_page->save( ).
      IF ms_state-opacity * ms_state-fill_opacity * ms_state-fill_alpha < 1
          OR ms_state-opacity * ms_state-line_opacity * ms_state-line_alpha < 1.
        mo_page->set_alpha( fill   = ms_state-opacity * ms_state-fill_opacity * ms_state-fill_alpha
                            stroke = ms_state-opacity * ms_state-line_opacity * ms_state-line_alpha ).
      ENDIF.
      IF lv_stroke = abap_true.
        IF ms_state-cap <> 0.
          mo_page->raw( |{ ms_state-cap } J| ).
        ENDIF.
        IF ms_state-join <> 0.
          mo_page->raw( |{ ms_state-join } j| ).
        ENDIF.
        IF ms_state-miter <> 4.
          mo_page->raw( |{ zabapdoc_cl_adoc_pdf_writer=>num( ms_state-miter ) } M| ).
        ENDIF.
        IF ms_state-dash IS NOT INITIAL.
          LOOP AT ms_state-dash INTO lv_dash.
            lv_dashes = |{ lv_dashes } { zabapdoc_cl_adoc_pdf_writer=>num( lv_dash * lv_scale ) }|.
          ENDLOOP.
          mo_page->raw( |[{ condense( lv_dashes ) }] | &&
                        |{ zabapdoc_cl_adoc_pdf_writer=>num( nmax( val1 = 0
                                                                   val2 = ms_state-dash_start * lv_scale ) ) } d| ).
        ENDIF.
      ENDIF.
    ENDIF.
    IF lv_fill = abap_true.
      mo_page->set_fill_color( ms_state-fill ).
    ENDIF.
    IF lv_stroke = abap_true.
      mo_page->set_draw_color( ms_state-stroke ).
      mo_page->set_line_width( ms_state-stroke_width * lv_scale ).
    ENDIF.

  ENDMETHOD.

  METHOD fills.

    DATA temp7 TYPE xsdboolean.
    temp7 = boolc( ms_state-fill IS NOT INITIAL AND open = abap_false
AND ms_state-opacity * ms_state-fill_opacity * ms_state-fill_alpha > 0 ).
    result = temp7.

  ENDMETHOD.

  METHOD strokes.

    DATA temp8 TYPE xsdboolean.
    temp8 = boolc( ms_state-stroke IS NOT INITIAL AND ms_state-stroke_width > 0
AND ms_state-opacity * ms_state-line_opacity * ms_state-line_alpha > 0 ).
    result = temp8.

  ENDMETHOD.

  METHOD own_graphics.

    DATA temp9 TYPE xsdboolean.
    temp9 = boolc( ms_state-opacity * ms_state-fill_opacity * ms_state-fill_alpha < 1
OR ms_state-opacity * ms_state-line_opacity * ms_state-line_alpha < 1
OR ( strokes( ) = abap_true
AND ( ms_state-cap <> 0 OR ms_state-join <> 0
OR ms_state-miter <> 4 OR ms_state-dash IS NOT INITIAL ) ) ).
    result = temp9.

  ENDMETHOD.

  METHOD scale.

    result = sqrt( abs( ms_state-a * ms_state-d - ms_state-b * ms_state-c ) ).

  ENDMETHOD.

  METHOD paint.

    DATA lv_fill TYPE abap_bool.
      DATA temp38 TYPE string.
    lv_fill = fills( open ).
    IF lv_fill = abap_true AND ms_state-evenodd = abap_true.
      IF strokes( ) = abap_true.
        temp38 = `B*`.
      ELSE.
        temp38 = `f*`.
      ENDIF.
      mo_page->raw( temp38 ).
    ELSEIF lv_fill = abap_true AND strokes( ) = abap_true.
      mo_page->draw_path( `DF` ).
    ELSEIF lv_fill = abap_true.
      mo_page->draw_path( `F` ).
    ELSE.
      mo_page->draw_path( `D` ).
    ENDIF.
    IF own_graphics( ) = abap_true.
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
    DATA lv_length TYPE i.
    DATA lv_index TYPE i.
          DATA lv_numbers TYPE string.
          DATA temp39 TYPE zabapdoc_cl_adoc_pdf_svg=>ty_t_number.
          DATA lv_number LIKE LINE OF temp39.
    lv_length = strlen( val ).
    lv_index = 0.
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
          lv_numbers = substring( val = val
                                        off = lv_from
                                        len = lv_index - lv_from ).
          IF lv_command = `A` OR lv_command = `a`.
            lv_numbers = arc_flags( lv_numbers ).
          ENDIF.
          temp39 = numbers( lv_numbers ).
          LOOP AT temp39 INTO lv_number.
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

    DATA lv_length TYPE i.
    DATA lv_index TYPE i.
      DATA temp10 TYPE xsdboolean.
    lv_length = strlen( val ).
    lv_index = 0.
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
      temp10 = boolc( lv_char CA `eE` ).
      lv_exp = temp10.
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

    DATA temp40 TYPE zabapdoc_cl_adoc_pdf_svg=>ty_t_token.
    DATA ls_token LIKE LINE OF temp40.
          FIELD-SYMBOLS <temp41> LIKE LINE OF lt_arg.
          DATA temp42 LIKE sy-tabix.
          FIELD-SYMBOLS <temp43> LIKE LINE OF lt_arg.
          DATA temp44 LIKE sy-tabix.
          DATA temp45 TYPE string.
          FIELD-SYMBOLS <temp46> LIKE LINE OF lt_arg.
          DATA temp47 LIKE sy-tabix.
          FIELD-SYMBOLS <temp48> LIKE LINE OF lt_arg.
          DATA temp49 LIKE sy-tabix.
          FIELD-SYMBOLS <temp50> LIKE LINE OF lt_arg.
          DATA temp51 LIKE sy-tabix.
          FIELD-SYMBOLS <temp52> LIKE LINE OF lt_arg.
          DATA temp53 LIKE sy-tabix.
            FIELD-SYMBOLS <temp54> LIKE LINE OF lt_arg.
            DATA temp55 LIKE sy-tabix.
            FIELD-SYMBOLS <temp56> LIKE LINE OF lt_arg.
            DATA temp57 LIKE sy-tabix.
            FIELD-SYMBOLS <temp58> LIKE LINE OF lt_arg.
            DATA temp59 LIKE sy-tabix.
            FIELD-SYMBOLS <temp60> LIKE LINE OF lt_arg.
            DATA temp61 LIKE sy-tabix.
            FIELD-SYMBOLS <temp62> LIKE LINE OF lt_arg.
            DATA temp63 LIKE sy-tabix.
            FIELD-SYMBOLS <temp64> LIKE LINE OF lt_arg.
            DATA temp65 LIKE sy-tabix.
            FIELD-SYMBOLS <temp66> LIKE LINE OF lt_arg.
            DATA temp67 LIKE sy-tabix.
            FIELD-SYMBOLS <temp68> LIKE LINE OF lt_arg.
            DATA temp69 LIKE sy-tabix.
            FIELD-SYMBOLS <temp70> LIKE LINE OF lt_arg.
            DATA temp71 LIKE sy-tabix.
            FIELD-SYMBOLS <temp72> LIKE LINE OF lt_arg.
            DATA temp73 LIKE sy-tabix.
            FIELD-SYMBOLS <temp74> LIKE LINE OF lt_arg.
            DATA temp75 LIKE sy-tabix.
            FIELD-SYMBOLS <temp76> LIKE LINE OF lt_arg.
            DATA temp77 LIKE sy-tabix.
            FIELD-SYMBOLS <temp78> LIKE LINE OF lt_arg.
            DATA temp79 LIKE sy-tabix.
            FIELD-SYMBOLS <temp80> LIKE LINE OF lt_arg.
            DATA temp81 LIKE sy-tabix.
            FIELD-SYMBOLS <temp82> LIKE LINE OF lt_arg.
            DATA temp83 LIKE sy-tabix.
            FIELD-SYMBOLS <temp84> LIKE LINE OF lt_arg.
            DATA temp85 LIKE sy-tabix.
          FIELD-SYMBOLS <temp86> LIKE LINE OF lt_arg.
          DATA temp87 LIKE sy-tabix.
          FIELD-SYMBOLS <temp88> LIKE LINE OF lt_arg.
          DATA temp89 LIKE sy-tabix.
          FIELD-SYMBOLS <temp90> LIKE LINE OF lt_arg.
          DATA temp91 LIKE sy-tabix.
          FIELD-SYMBOLS <temp4> LIKE LINE OF lt_arg.
          DATA temp5 LIKE sy-tabix.
          FIELD-SYMBOLS <temp30> LIKE LINE OF lt_arg.
          DATA temp31 LIKE sy-tabix.
          FIELD-SYMBOLS <temp1> LIKE LINE OF lt_arg.
          DATA temp2 LIKE sy-tabix.
          FIELD-SYMBOLS <temp2> LIKE LINE OF lt_arg.
          DATA temp3 LIKE sy-tabix.
          DATA temp11 TYPE xsdboolean.
          DATA temp1 TYPE xsdboolean.
    temp40 = tokens( val ).
    LOOP AT temp40 INTO ls_token.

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
          temp42 = sy-tabix.
          READ TABLE lt_arg INDEX 1 ASSIGNING <temp41>.
          sy-tabix = temp42.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          lv_x = <temp41> + lv_dx.
          temp44 = sy-tabix.
          READ TABLE lt_arg INDEX 2 ASSIGNING <temp43>.
          sy-tabix = temp44.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          lv_y = <temp43> + lv_dy.
          lv_start_x = lv_x.
          lv_start_y = lv_y.
          move( x = lv_x
                y = lv_y ).
          " the points that follow are lines
          IF lv_command = `M`.
            temp45 = `L`.
          ELSE.
            temp45 = `l`.
          ENDIF.
          lv_command = temp45.

        WHEN `L`.
          temp47 = sy-tabix.
          READ TABLE lt_arg INDEX 1 ASSIGNING <temp46>.
          sy-tabix = temp47.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          lv_x = <temp46> + lv_dx.
          temp49 = sy-tabix.
          READ TABLE lt_arg INDEX 2 ASSIGNING <temp48>.
          sy-tabix = temp49.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          lv_y = <temp48> + lv_dy.
          line( x = lv_x
                y = lv_y ).

        WHEN `H`.
          temp51 = sy-tabix.
          READ TABLE lt_arg INDEX 1 ASSIGNING <temp50>.
          sy-tabix = temp51.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          lv_x = <temp50> + lv_dx.
          line( x = lv_x
                y = lv_y ).

        WHEN `V`.
          temp53 = sy-tabix.
          READ TABLE lt_arg INDEX 1 ASSIGNING <temp52>.
          sy-tabix = temp53.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          lv_y = <temp52> + lv_dy.
          line( x = lv_x
                y = lv_y ).

        WHEN `C` OR `S`.
          IF lv_upper = `C`.
            temp55 = sy-tabix.
            READ TABLE lt_arg INDEX 1 ASSIGNING <temp54>.
            sy-tabix = temp55.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            lv_x1 = <temp54> + lv_dx.
            temp57 = sy-tabix.
            READ TABLE lt_arg INDEX 2 ASSIGNING <temp56>.
            sy-tabix = temp57.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            lv_y1 = <temp56> + lv_dy.
            temp59 = sy-tabix.
            READ TABLE lt_arg INDEX 3 ASSIGNING <temp58>.
            sy-tabix = temp59.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            lv_x2 = <temp58> + lv_dx.
            temp61 = sy-tabix.
            READ TABLE lt_arg INDEX 4 ASSIGNING <temp60>.
            sy-tabix = temp61.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            lv_y2 = <temp60> + lv_dy.
            temp63 = sy-tabix.
            READ TABLE lt_arg INDEX 5 ASSIGNING <temp62>.
            sy-tabix = temp63.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            lv_x3 = <temp62> + lv_dx.
            temp65 = sy-tabix.
            READ TABLE lt_arg INDEX 6 ASSIGNING <temp64>.
            sy-tabix = temp65.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            lv_y3 = <temp64> + lv_dy.
          ELSE.
            " the first control point mirrors the last one
            lv_x1 = lv_x.
            lv_y1 = lv_y.
            IF lv_last = `C`.
              lv_x1 = 2 * lv_x - lv_cx.
              lv_y1 = 2 * lv_y - lv_cy.
            ENDIF.
            temp67 = sy-tabix.
            READ TABLE lt_arg INDEX 1 ASSIGNING <temp66>.
            sy-tabix = temp67.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            lv_x2 = <temp66> + lv_dx.
            temp69 = sy-tabix.
            READ TABLE lt_arg INDEX 2 ASSIGNING <temp68>.
            sy-tabix = temp69.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            lv_y2 = <temp68> + lv_dy.
            temp71 = sy-tabix.
            READ TABLE lt_arg INDEX 3 ASSIGNING <temp70>.
            sy-tabix = temp71.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            lv_x3 = <temp70> + lv_dx.
            temp73 = sy-tabix.
            READ TABLE lt_arg INDEX 4 ASSIGNING <temp72>.
            sy-tabix = temp73.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            lv_y3 = <temp72> + lv_dy.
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
            temp75 = sy-tabix.
            READ TABLE lt_arg INDEX 1 ASSIGNING <temp74>.
            sy-tabix = temp75.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            lv_x1 = <temp74> + lv_dx.
            temp77 = sy-tabix.
            READ TABLE lt_arg INDEX 2 ASSIGNING <temp76>.
            sy-tabix = temp77.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            lv_y1 = <temp76> + lv_dy.
            temp79 = sy-tabix.
            READ TABLE lt_arg INDEX 3 ASSIGNING <temp78>.
            sy-tabix = temp79.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            lv_x3 = <temp78> + lv_dx.
            temp81 = sy-tabix.
            READ TABLE lt_arg INDEX 4 ASSIGNING <temp80>.
            sy-tabix = temp81.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            lv_y3 = <temp80> + lv_dy.
          ELSE.
            lv_x1 = lv_x.
            lv_y1 = lv_y.
            IF lv_last = `Q`.
              lv_x1 = 2 * lv_x - lv_cx.
              lv_y1 = 2 * lv_y - lv_cy.
            ENDIF.
            temp83 = sy-tabix.
            READ TABLE lt_arg INDEX 1 ASSIGNING <temp82>.
            sy-tabix = temp83.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            lv_x3 = <temp82> + lv_dx.
            temp85 = sy-tabix.
            READ TABLE lt_arg INDEX 2 ASSIGNING <temp84>.
            sy-tabix = temp85.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            lv_y3 = <temp84> + lv_dy.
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
          temp87 = sy-tabix.
          READ TABLE lt_arg INDEX 6 ASSIGNING <temp86>.
          sy-tabix = temp87.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          lv_x3 = <temp86> + lv_dx.
          temp89 = sy-tabix.
          READ TABLE lt_arg INDEX 7 ASSIGNING <temp88>.
          sy-tabix = temp89.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          lv_y3 = <temp88> + lv_dy.
          temp91 = sy-tabix.
          READ TABLE lt_arg INDEX 1 ASSIGNING <temp90>.
          sy-tabix = temp91.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          temp5 = sy-tabix.
          READ TABLE lt_arg INDEX 2 ASSIGNING <temp4>.
          sy-tabix = temp5.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          temp31 = sy-tabix.
          READ TABLE lt_arg INDEX 3 ASSIGNING <temp30>.
          sy-tabix = temp31.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          temp2 = sy-tabix.
          READ TABLE lt_arg INDEX 4 ASSIGNING <temp1>.
          sy-tabix = temp2.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          temp3 = sy-tabix.
          READ TABLE lt_arg INDEX 5 ASSIGNING <temp2>.
          sy-tabix = temp3.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          temp11 = boolc( <temp1> <> 0 ).
          temp1 = boolc( <temp2> <> 0 ).
          arc( x1    = lv_x
               y1    = lv_y
               rx    = <temp90>
               ry    = <temp4>
               angle = <temp30>
               large = temp11
               sweep = temp1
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

  METHOD text_start.

    " a place of its own: what was before ends there
    DATA lv_x TYPE string.
    DATA lv_y TYPE string.
    lv_x = attribute( attrs = attrs
                            name  = `x` ).
    lv_y = attribute( attrs = attrs
                            name  = `y` ).
    IF name = `text`.
      text_end( ).
      CLEAR mv_text_x.
      CLEAR mv_text_y.
      CLEAR mv_text_dx.
      CLEAR mv_text_dy.
      CLEAR mv_blank.
    ELSEIF lv_x IS NOT INITIAL OR lv_y IS NOT INITIAL.
      text_end( ).
    ENDIF.
    IF lv_x IS NOT INITIAL.
      mv_text_x = measure( attrs  = attrs
                           name   = `x`
                           across = abap_true ).
      CLEAR mv_blank.
    ENDIF.
    IF lv_y IS NOT INITIAL.
      mv_text_y = measure( attrs  = attrs
                           name   = `y`
                           across = abap_false ).
    ENDIF.
    mv_text_dx = mv_text_dx + measure( attrs  = attrs
                                       name   = `dx`
                                       across = abap_true ).
    mv_text_dy = mv_text_dy + measure( attrs  = attrs
                                       name   = `dy`
                                       across = abap_false ).

  ENDMETHOD.

  METHOD text_words.

    DATA ls_piece TYPE ty_s_piece.

    " the blanks of the file are one blank - also between two parts of the
    " text - and none in front of it
    DATA lv_text TYPE string.
    DATA temp12 TYPE xsdboolean.
    lv_text = condense( val ).
    IF lv_text IS INITIAL.
      mv_blank = abap_true.
      RETURN.
    ENDIF.
    IF mt_piece IS NOT INITIAL AND ( mv_blank = abap_true OR substring( val = val
                                                                        len = 1 ) = ` ` ).
      ls_piece-text = ` `.
    ENDIF.
    ls_piece-text = ls_piece-text && lv_text.
    ls_piece-dx = mv_text_dx.
    ls_piece-dy = mv_text_dy.
    ls_piece-state = ms_state.
    INSERT ls_piece INTO TABLE mt_piece.
    CLEAR mv_text_dx.
    CLEAR mv_text_dy.
    temp12 = boolc( substring( val = val
off = strlen( val ) - 1 ) = ` ` ).
    mv_blank = temp12.

  ENDMETHOD.

  METHOD text_end.

    DATA lv_width TYPE f.
    DATA lv_scale TYPE f.
    DATA lv_anchor TYPE zabapdoc_cl_adoc_pdf_svg=>ty_s_state-anchor.
    FIELD-SYMBOLS <temp6> LIKE LINE OF mt_piece.
    DATA temp7 LIKE sy-tabix.
      DATA ls_piece LIKE LINE OF mt_piece.

    IF mt_piece IS INITIAL.
      RETURN.
    ENDIF.

    " how wide all of it is: centred on its point, or ending there
    temp7 = sy-tabix.
    READ TABLE mt_piece INDEX 1 ASSIGNING <temp6>.
    sy-tabix = temp7.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_anchor = <temp6>-state-anchor.
    IF lv_anchor = `middle` OR lv_anchor = `end`.
      LOOP AT mt_piece INTO ls_piece.
        text_font( ls_piece-state ).
        lv_scale = scale( ).
        lv_width = lv_width + ls_piece-dx.
        IF lv_scale > 0.
          lv_width = lv_width + mo_page->text_width( ls_piece-text ) / lv_scale.
        ENDIF.
      ENDLOOP.
      IF lv_anchor = `middle`.
        lv_width = lv_width / 2.
      ENDIF.
      mv_text_x = mv_text_x - lv_width.
    ENDIF.

    LOOP AT mt_piece INTO ls_piece.
      text_font( ls_piece-state ).
      lv_scale = scale( ).
      mv_text_x = mv_text_x + ls_piece-dx.
      mv_text_y = mv_text_y + ls_piece-dy.
      IF lv_scale <= 0.
        CONTINUE.
      ENDIF.
      IF ms_state-invisible = abap_false AND fills( abap_false ) = abap_true.
        text_write( x   = mv_text_x
                    y   = mv_text_y
                    val = ls_piece-text ).
      ENDIF.
      mv_text_x = mv_text_x + mo_page->text_width( ls_piece-text ) / lv_scale.
    ENDLOOP.
    CLEAR mt_piece.

  ENDMETHOD.

  METHOD text_font.

    DATA lv_name TYPE string.
    DATA lo_font LIKE mo_font.

    ms_state = state.
    lo_font = mo_font.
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

  ENDMETHOD.

  METHOD text_write.

    DATA lv_x     TYPE f.
    DATA lv_y     TYPE f.
    DATA lv_angle TYPE f.
    DATA lv_own TYPE abap_bool.
    DATA temp13 TYPE xsdboolean.

    lv_x = ms_state-a * x + ms_state-c * y + ms_state-e.
    lv_y = ms_state-b * x + ms_state-d * y + ms_state-f.
    mo_page->set_text_color( ms_state-fill ).
    temp13 = boolc( ms_state-opacity * ms_state-fill_opacity * ms_state-fill_alpha < 1 ).
    lv_own = temp13.
    IF lv_own = abap_true.
      mo_page->save( ).
      mo_page->set_alpha( ms_state-opacity * ms_state-fill_opacity * ms_state-fill_alpha ).
    ENDIF.
    IF ms_state-b = 0 AND ms_state-a >= 0.
      mo_page->text( x   = lv_x
                     y   = lv_y
                     val = val ).
    ELSE.
      " where the picture has turned its base line; y goes down there
      lv_angle = angle_between( ux = 1
                                uy = 0
                                vx = ms_state-a
                                vy = ms_state-b ).
      mo_page->text_rotated( x     = lv_x
                             y     = lv_y
                             val   = val
                             angle = 0 - lv_angle * 180 / '3.14159265358979' ).
    ENDIF.
    IF lv_own = abap_true.
      mo_page->restore( ).
    ENDIF.

  ENDMETHOD.

ENDCLASS.
