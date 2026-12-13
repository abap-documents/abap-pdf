CLASS zabaputil_cl_util_pdf_xdp DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE.

  PUBLIC SECTION.

    " The layout of an Adobe form as a form of this library: what the form
    " builder (transaction SFP, the Forms Service by Adobe) keeps as an XDP
    " file - the XML of the XML Forms Architecture - is read as text and
    " comes back as a form (zabaputil_cl_util_pdf_form=>ty_s_form) that is
    " printed without Adobe Document Services.
    "
    "   DATA(ls_result) = zabaputil_cl_util_pdf_xdp=>convert( lv_xdp ).
    "   DATA(lv_pdf) = zabaputil_cl_util_pdf_form=>render( ls_result-form ).
    "
    " The form is absolute: every element stands where the template has
    " it, and what the template lets flow (a subform that lays out from
    " the top down, a table) is laid out here once with the sizes the
    " template gives.
    "
    " What is read: the size of the page and its content area (the
    " margins); what stands on the master page (on every page); subforms -
    " positioned, flowing down or across, tables with their rows; texts,
    " also formatted ones with the fields they embed; fields with their
    " caption and their binding as placeholders ({KUNNR}, {HEAD-CITY}; a
    " date, a time and a number in the format of the user); rectangles,
    " lines, borders, PNG and JPEG images that are embedded, image fields
    " and barcodes; a row or a subform that repeats per row of the data
    " as a table or a REPEAT block; a rotation; hidden objects (hidden
    " here too).
    "
    " What is not: scripts (FormCalc, JavaScript) and everything they do,
    " page breaks and further master pages, images that are linked or of
    " another type, fonts other than the standard ones (Helvetica, Times,
    " Courier stand in), arcs, check boxes, a repetition inside a
    " repetition. Of what concerns the content, t_note says so - a
    " template is a start for a form, not its copy.

    TYPES:
      BEGIN OF ty_s_result,
        "! the form
        form    TYPE zabaputil_cl_util_pdf_form=>ty_s_form,
        "! what the template binds, as the form names it: the values, the
        "! tables and their columns - the attributes a data class of the
        "! form needs
        t_field TYPE zabaputil_cl_util_pdf_form=>ty_t_field,
        "! what the template has and the form has not, a line each
        t_note  TYPE string_table,
      END OF ty_s_result.

    "! The form of a template, with what it binds and what was left out.
    "! Raises when the text has no template
    "! @parameter val | the XDP file as text
    CLASS-METHODS convert
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE ty_s_result.

    "! The form of a template alone
    "! @parameter val | the XDP file as text
    CLASS-METHODS to_form
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE zabaputil_cl_util_pdf_form=>ty_s_form.

  PROTECTED SECTION.

  PRIVATE SECTION.

    " The template as a list of its elements in the order of the text:
    " what an element holds are the rows up to its last one, so the
    " children of a node are walked without a key
    TYPES:
      BEGIN OF ty_s_node,
        "! the name without its prefix; #text for a text
        name  TYPE string,
        "! the attributes as they are written, a blank in front
        attrs TYPE string,
        "! of a text: the text
        text  TYPE string,
        "! the index of the last node inside
        last  TYPE i,
      END OF ty_s_node.
    TYPES ty_t_node TYPE STANDARD TABLE OF ty_s_node WITH EMPTY KEY.

    " What a container hands down to what it holds
    TYPES:
      BEGIN OF ty_s_context,
        "! the data the container is bound to: HEAD, HEAD-ADDRESS
        path       TYPE string,
        "! inside a row: the table the row is of
        source     TYPE string,
        "! inside a REPEAT block: its name
        block      TYPE string,
        every_page TYPE abap_bool,
        hidden     TYPE abap_bool,
      END OF ty_s_context.

    " Where an object stands on the page, and how it is turned
    TYPES:
      BEGIN OF ty_s_frame,
        x       TYPE f,
        y       TYPE f,
        angle   TYPE f,
        context TYPE ty_s_context,
      END OF ty_s_frame.

    TYPES:
      BEGIN OF ty_s_inset,
        left   TYPE f,
        top    TYPE f,
        right  TYPE f,
        bottom TYPE f,
      END OF ty_s_inset.

    TYPES:
      BEGIN OF ty_s_box,
        x TYPE f,
        y TYPE f,
        w TYPE f,
        h TYPE f,
      END OF ty_s_box.

    TYPES:
      BEGIN OF ty_s_font,
        name  TYPE string,
        "! in points
        size  TYPE f,
        color TYPE string,
        align TYPE string,
        "! top, middle or bottom
        valign TYPE string,
      END OF ty_s_font.

    TYPES:
      BEGIN OF ty_s_border,
        "! there is something to draw
        shown   TYPE abap_bool,
        outline TYPE abap_bool,
        "! in points
        width   TYPE f,
        color   TYPE string,
        fill    TYPE string,
        radius  TYPE f,
      END OF ty_s_border.

    TYPES:
      BEGIN OF ty_s_bind,
        path   TYPE string,
        "! it names data
        bound  TYPE abap_bool,
        "! match="none": no data
        none   TYPE abap_bool,
        "! once per row of the data
        repeat TYPE abap_bool,
      END OF ty_s_bind.

    TYPES:
      BEGIN OF ty_s_rich,
        text   TYPE string,
        markup TYPE abap_bool,
      END OF ty_s_rich.

    TYPES:
      BEGIN OF ty_s_id,
        id   TYPE string,
        node TYPE i,
      END OF ty_s_id.
    TYPES ty_t_id TYPE STANDARD TABLE OF ty_s_id WITH EMPTY KEY.

    " A draw or a field on its way to elements
    TYPES:
      BEGIN OF ty_s_object,
        node  TYPE i,
        name  TYPE string,
        frame TYPE ty_s_frame,
        w     TYPE f,
        h     TYPE f,
        "! as high as its content needs: the template gives it no height
        grows TYPE abap_bool,
        "! what is inside its margins, from its top left corner
        box   TYPE ty_s_box,
        font  TYPE ty_s_font,
      END OF ty_s_object.

    DATA mt_node     TYPE ty_t_node.
    DATA ms_form     TYPE zabaputil_cl_util_pdf_form=>ty_s_form.
    DATA mt_field    TYPE zabaputil_cl_util_pdf_form=>ty_t_field.
    DATA mt_note     TYPE string_table.
    "! the fields with an id
    DATA mt_id       TYPE ty_t_id.
    "! the ids of the fields a text embeds
    DATA mt_floating TYPE string_table.
    "! while a formatted text is read: it has markup
    DATA mv_markup   TYPE abap_bool.
    "! while a formatted text is read: what its fields are bound in
    DATA ms_rich     TYPE ty_s_context.
    "! while a formatted text is read: the object it is of
    DATA mv_rich_name TYPE string.

    "! The nodes of the template element of the text
    METHODS parse
      IMPORTING
        val TYPE clike.

    "! A text between two tags as a node
    "! @parameter raw | as it is written: no entities (a CDATA section)
    METHODS text_node
      IMPORTING
        val TYPE string
        raw TYPE abap_bool DEFAULT abap_false.

    "! A text without its entities: &amp;amp; &amp;lt; &amp;#10; &amp;#xA;
    CLASS-METHODS decode
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! The value of an attribute of a node; empty when it has none
    METHODS attribute
      IMPORTING
        node          TYPE i
        name          TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! The first child of that name; 0 for none
    METHODS child
      IMPORTING
        node          TYPE i
        name          TYPE clike
      RETURNING
        VALUE(result) TYPE i.

    "! The first child that is an element; 0 for none
    METHODS first_element
      IMPORTING
        node          TYPE i
      RETURNING
        VALUE(result) TYPE i.

    "! All the text inside a node
    METHODS text_of
      IMPORTING
        node          TYPE i
      RETURNING
        VALUE(result) TYPE string.

    "! A measurement in mm: 12.7mm, 0.5in, 8pt, 1cm; inches without a unit
    CLASS-METHODS length
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE f.

    "! A measurement in points
    CLASS-METHODS points
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE f.

    "! A plain number; 0 for what is none
    CLASS-METHODS number
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE f.

    "! A colour 255,128,0 as FF8000; empty for what is none
    CLASS-METHODS color
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! A number with two decimals
    CLASS-METHODS rounded
      IMPORTING
        val           TYPE numeric
      RETURNING
        VALUE(result) TYPE f.

    "! A number as a format writes it: 80, 215.9
    CLASS-METHODS number_text
      IMPORTING
        val           TYPE numeric
      RETURNING
        VALUE(result) TYPE string.

    "! The form of the nodes
    METHODS template.

    "! The format of a page of that size in mm: a name, or the size itself
    METHODS page_format
      IMPORTING
        w TYPE numeric
        h TYPE numeric.

    "! What a container holds, each at its place
    "! @parameter x      | the top left corner of the container on the page
    "! @parameter w      | its width, when the one who holds it says so (a cell)
    "! @parameter h      | its height, likewise
    "! @parameter width  | the room it has, for what flows across
    "! @parameter result | its height
    METHODS container
      IMPORTING
        node          TYPE i
        x             TYPE numeric
        y             TYPE numeric
        w             TYPE numeric DEFAULT 0
        h             TYPE numeric DEFAULT 0
        width         TYPE numeric DEFAULT 0
        context       TYPE ty_s_context
      RETURNING
        VALUE(result) TYPE f.

    "! A subform, a draw or a field at a place; anything else is nothing
    "! @parameter result | its height
    METHODS place
      IMPORTING
        node          TYPE i
        x             TYPE numeric
        y             TYPE numeric
        w             TYPE numeric DEFAULT 0
        h             TYPE numeric DEFAULT 0
        width         TYPE numeric DEFAULT 0
        context       TYPE ty_s_context
      RETURNING
        VALUE(result) TYPE f.

    "! A subform: bound to data, once per row of it, or as it is
    METHODS subform
      IMPORTING
        node          TYPE i
        x             TYPE numeric
        y             TYPE numeric
        w             TYPE numeric DEFAULT 0
        h             TYPE numeric DEFAULT 0
        width         TYPE numeric DEFAULT 0
        context       TYPE ty_s_context
      RETURNING
        VALUE(result) TYPE f.

    "! A subform that is a table: its rows from the top down, a row that
    "! repeats as a table element with the row above it as its header
    METHODS table
      IMPORTING
        node          TYPE i
        x             TYPE numeric
        y             TYPE numeric
        context       TYPE ty_s_context
      RETURNING
        VALUE(result) TYPE f.

    "! The table element of a row that repeats
    "! @parameter header | the row with the titles, 0 for none
    "! @parameter widths | the widths of the columns in mm
    METHODS table_element
      IMPORTING
        node          TYPE i
        header        TYPE i
        name          TYPE string
        source        TYPE string
        widths        TYPE string_table
        x             TYPE numeric
        y             TYPE numeric
        context       TYPE ty_s_context
      RETURNING
        VALUE(result) TYPE f.

    "! The height of a row: its own, or the highest of its cells
    METHODS row_height
      IMPORTING
        node          TYPE i
      RETURNING
        VALUE(result) TYPE f.

    "! The node repeats: occur with a max of more than one
    METHODS repeats
      IMPORTING
        node          TYPE i
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! A draw or a field as elements
    "! @parameter result | its height
    METHODS object
      IMPORTING
        node          TYPE i
        x             TYPE numeric
        y             TYPE numeric
        w             TYPE numeric DEFAULT 0
        h             TYPE numeric DEFAULT 0
        context       TYPE ty_s_context
      RETURNING
        VALUE(result) TYPE f.

    "! What a draw shows: a text, a rectangle, a line, an image
    METHODS draw
      IMPORTING
        object TYPE ty_s_object.

    "! A field: its caption and the placeholder of its value, an image
    "! from the data, a barcode
    METHODS field
      IMPORTING
        object TYPE ty_s_object.

    "! An image the template carries
    METHODS image
      IMPORTING
        object TYPE ty_s_object
        node   TYPE i.

    "! The barcode of a field
    METHODS barcode
      IMPORTING
        object TYPE ty_s_object
        node   TYPE i
        text   TYPE string.

    "! A text element in a box of an object
    METHODS add_text
      IMPORTING
        object TYPE ty_s_object
        box    TYPE ty_s_box
        font   TYPE ty_s_font
        name   TYPE string
        text   TYPE string
        markup TYPE abap_bool DEFAULT abap_false.

    "! A text without the characters of an icon font (the private use
    "! area): no standard font has them
    "! @parameter name | the object the text is of, for the note
    METHODS printable
      IMPORTING
        val           TYPE string
        name          TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! A rectangle for a border that shows
    "! @parameter index | where in the form; behind the others without it
    METHODS add_border
      IMPORTING
        border TYPE ty_s_border
        frame  TYPE ty_s_frame
        name   TYPE string
        box    TYPE ty_s_box
        index  TYPE i DEFAULT 0.

    "! An element into the form, at a place inside its turned object
    METHODS add
      IMPORTING
        element TYPE zabaputil_cl_util_pdf_form=>ty_s_element
        frame   TYPE ty_s_frame
        dx      TYPE numeric
        dy      TYPE numeric
        index   TYPE i DEFAULT 0.

    "! The margins of a node
    METHODS insets
      IMPORTING
        node          TYPE i
      RETURNING
        VALUE(result) TYPE ty_s_inset.

    "! Font, size, colour and alignment of a node
    METHODS font_of
      IMPORTING
        node          TYPE i
      RETURNING
        VALUE(result) TYPE ty_s_font.

    "! The border a node has as a child: border, or the rectangle itself
    "! @parameter node | the border or rectangle element, 0 for none
    METHODS border_of
      IMPORTING
        node          TYPE i
      RETURNING
        VALUE(result) TYPE ty_s_border.

    "! What a node is bound to
    "! @parameter path | what its container is bound to
    METHODS bind_of
      IMPORTING
        node          TYPE i
        path          TYPE string
      RETURNING
        VALUE(result) TYPE ty_s_bind.

    "! A reference $.HEAD.CITY as a path HEAD-CITY
    CLASS-METHODS path_of
      IMPORTING
        ref           TYPE string
        base          TYPE string
      RETURNING
        VALUE(result) TYPE ty_s_bind.

    "! The placeholder of a field: {HEAD-CITY}, {BUDAT:date}; empty when
    "! it is bound to nothing
    METHODS placeholder
      IMPORTING
        node          TYPE i
        context       TYPE ty_s_context
      RETURNING
        VALUE(result) TYPE string.

    "! How the value of a field is shown: :date, :time, :number:2
    METHODS format_of
      IMPORTING
        node          TYPE i
      RETURNING
        VALUE(result) TYPE string.

    "! A formatted text (XHTML) as the text of an element
    METHODS rich
      IMPORTING
        node          TYPE i
        name          TYPE string
        context       TYPE ty_s_context
      RETURNING
        VALUE(result) TYPE ty_s_rich.

    "! What a node of a formatted text holds
    METHODS rich_node
      IMPORTING
        node          TYPE i
      RETURNING
        VALUE(result) TYPE string.

    "! An element of a formatted text with its style as markup
    METHODS styled
      IMPORTING
        node          TYPE i
      RETURNING
        VALUE(result) TYPE string.

    "! The value of a property of a style: color of `color:#ff0000;font-weight:bold`
    CLASS-METHODS style_value
      IMPORTING
        style         TYPE string
        name          TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! Line ends and tabs as blanks, several blanks as one
    CLASS-METHODS blanks
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    METHODS note
      IMPORTING
        val TYPE string.

    "! A field of the data the form names
    METHODS field_add
      IMPORTING
        path    TYPE string
        kind    TYPE string
        context TYPE ty_s_context.

    "! The scripts of the template, each as a note
    METHODS scripts.

ENDCLASS.



CLASS zabaputil_cl_util_pdf_xdp IMPLEMENTATION.

  METHOD convert.

    DATA(lo_xdp) = NEW zabaputil_cl_util_pdf_xdp( ).
    lo_xdp->parse( val ).
    lo_xdp->template( ).
    result-form = lo_xdp->ms_form.
    result-t_field = lo_xdp->mt_field.
    result-t_note = lo_xdp->mt_note.

  ENDMETHOD.

  METHOD to_form.

    result = convert( val )-form.

  ENDMETHOD.

  METHOD parse.

    DATA lv_xml   TYPE string.
    DATA lt_open  TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    DATA ls_node  TYPE ty_s_node.
    DATA lv_pos   TYPE i.
    DATA lv_end   TYPE i.
    DATA lv_open  TYPE i.
    DATA lv_close TYPE i.
    DATA lv_tag   TYPE string.
    DATA lv_top   TYPE i.
    DATA lv_blank TYPE i.
    DATA lv_self  TYPE abap_bool.

    lv_xml = val.
    lv_pos = find( val = lv_xml
                   sub = `<template` ).
    IF lv_pos < 0.
      RAISE EXCEPTION TYPE zabaputil_cx_util_pdf_error
        EXPORTING
          val = `XDP: the text has no template element - it is no Adobe form`.
    ENDIF.
    lv_end = find( val = lv_xml
                   sub = `</template>`
                   off = lv_pos ).
    IF lv_end < 0.
      lv_end = strlen( lv_xml ).
    ELSE.
      lv_end = lv_end + 11.
    ENDIF.
    " the template alone: the packets around it (the data, the
    " configuration, the locales) are not the form
    lv_xml = substring( val = lv_xml
                        off = lv_pos
                        len = lv_end - lv_pos ).
    lv_end = strlen( lv_xml ).
    lv_pos = 0.

    WHILE lv_pos < lv_end.
      lv_open = find( val = lv_xml
                      sub = `<`
                      off = lv_pos ).
      IF lv_open < 0.
        EXIT.
      ENDIF.
      IF lv_open > lv_pos.
        text_node( substring( val = lv_xml
                              off = lv_pos
                              len = lv_open - lv_pos ) ).
      ENDIF.

      " a comment, a CDATA section, a processing instruction
      IF lv_end - lv_open >= 4 AND substring( val = lv_xml
                                              off = lv_open
                                              len = 4 ) = `<!--`.
        lv_close = find( val = lv_xml
                         sub = `-->`
                         off = lv_open ).
        IF lv_close < 0.
          EXIT.
        ENDIF.
        lv_pos = lv_close + 3.
        CONTINUE.
      ENDIF.
      IF lv_end - lv_open >= 9 AND substring( val = lv_xml
                                              off = lv_open
                                              len = 9 ) = `<![CDATA[`.
        lv_close = find( val = lv_xml
                         sub = `]]>`
                         off = lv_open ).
        IF lv_close < 0.
          EXIT.
        ENDIF.
        text_node( val = substring( val = lv_xml
                                    off = lv_open + 9
                                    len = lv_close - lv_open - 9 )
                   raw = abap_true ).
        lv_pos = lv_close + 3.
        CONTINUE.
      ENDIF.
      IF lv_end - lv_open >= 2 AND substring( val = lv_xml
                                              off = lv_open
                                              len = 2 ) = `<?`.
        lv_close = find( val = lv_xml
                         sub = `?>`
                         off = lv_open ).
        IF lv_close < 0.
          EXIT.
        ENDIF.
        lv_pos = lv_close + 2.
        CONTINUE.
      ENDIF.

      lv_close = find( val = lv_xml
                       sub = `>`
                       off = lv_open ).
      IF lv_close < 0.
        EXIT.
      ENDIF.
      lv_tag = substring( val = lv_xml
                          off = lv_open + 1
                          len = lv_close - lv_open - 1 ).
      lv_pos = lv_close + 1.
      IF lv_tag IS INITIAL.
        CONTINUE.
      ENDIF.

      " a closing tag ends the element that is open
      IF substring( val = lv_tag
                    len = 1 ) = `/`.
        lv_top = lines( lt_open ).
        IF lv_top > 0.
          DATA(lv_ended) = lt_open[ lv_top ].
          mt_node[ lv_ended ]-last = lines( mt_node ).
          DELETE lt_open INDEX lv_top.
        ENDIF.
        CONTINUE.
      ENDIF.
      IF substring( val = lv_tag
                    len = 1 ) = `!`.
        CONTINUE.
      ENDIF.

      lv_self = abap_false.
      IF substring( val = lv_tag
                    off = strlen( lv_tag ) - 1 ) = `/`.
        lv_self = abap_true.
        lv_tag = substring( val = lv_tag
                            len = strlen( lv_tag ) - 1 ).
      ENDIF.
      lv_tag = replace( val  = lv_tag
                        sub  = |\n|
                        with = ` `
                        occ  = 0 ).
      lv_tag = replace( val  = lv_tag
                        sub  = |\r|
                        with = ` `
                        occ  = 0 ).
      lv_tag = replace( val  = lv_tag
                        sub  = |\t|
                        with = ` `
                        occ  = 0 ).

      CLEAR ls_node.
      lv_blank = find( val = lv_tag
                       sub = ` ` ).
      IF lv_blank < 0.
        ls_node-name = lv_tag.
      ELSE.
        ls_node-name = substring( val = lv_tag
                                  len = lv_blank ).
        ls_node-attrs = substring( val = lv_tag
                                   off = lv_blank ).
      ENDIF.
      " without its prefix: xfa:data is data
      DATA(lv_colon) = find( val = ls_node-name
                             sub = `:` ).
      IF lv_colon >= 0.
        ls_node-name = substring( val = ls_node-name
                                  off = lv_colon + 1 ).
      ENDIF.
      INSERT ls_node INTO TABLE mt_node.
      DATA(lv_index) = lines( mt_node ).
      mt_node[ lv_index ]-last = lv_index.
      IF lv_self = abap_false.
        INSERT lv_index INTO TABLE lt_open.
      ENDIF.

      " a field with an id may be embedded in a text; a span that embeds
      " one names it
      IF ls_node-name = `field`.
        DATA(lv_id) = attribute( node = lv_index
                                 name = `id` ).
        IF lv_id IS NOT INITIAL.
          INSERT VALUE #( id   = lv_id
                          node = lv_index ) INTO TABLE mt_id.
        ENDIF.
      ELSEIF ls_node-name = `span`.
        DATA(lv_embed) = attribute( node = lv_index
                                    name = `xfa:embed` ).
        IF strlen( lv_embed ) > 1 AND substring( val = lv_embed
                                                 len = 1 ) = `#`.
          INSERT substring( val = lv_embed
                            off = 1 ) INTO TABLE mt_floating.
        ENDIF.
      ENDIF.

    ENDWHILE.

    " what was never closed ends with the text
    LOOP AT lt_open INTO lv_top.
      mt_node[ lv_top ]-last = lines( mt_node ).
    ENDLOOP.

  ENDMETHOD.

  METHOD text_node.

    DATA ls_node TYPE ty_s_node.

    " the line ends and the indentation between two elements are no text;
    " blanks alone are - a formatted text has them between two spans
    IF raw = abap_false.
      DATA(lv_plain) = replace( val  = val
                                sub  = |\n|
                                with = ``
                                occ  = 0 ).
      lv_plain = replace( val  = lv_plain
                          sub  = |\r|
                          with = ``
                          occ  = 0 ).
      lv_plain = replace( val  = lv_plain
                          sub  = |\t|
                          with = ``
                          occ  = 0 ).
      IF lv_plain CO ` ` AND strlen( lv_plain ) < strlen( val ).
        RETURN.
      ENDIF.
    ENDIF.
    IF val IS INITIAL.
      RETURN.
    ENDIF.

    ls_node-name = `#text`.
    IF raw = abap_true.
      ls_node-text = val.
    ELSE.
      ls_node-text = decode( val ).
    ENDIF.
    INSERT ls_node INTO TABLE mt_node.
    DATA(lv_index) = lines( mt_node ).
    mt_node[ lv_index ]-last = lv_index.

  ENDMETHOD.

  METHOD decode.

    DATA lv_off  TYPE i.
    DATA lv_amp  TYPE i.
    DATA lv_semi TYPE i.
    DATA lv_code TYPE i.
    DATA lv_x    TYPE x LENGTH 4.
    DATA lv_name TYPE string.

    IF find( val = val
             sub = `&` ) < 0.
      result = val.
      RETURN.
    ENDIF.

    DATA(lv_len) = strlen( val ).
    WHILE lv_off < lv_len.
      lv_amp = find( val = val
                     sub = `&`
                     off = lv_off ).
      IF lv_amp < 0.
        EXIT.
      ENDIF.
      result = result && substring( val = val
                                    off = lv_off
                                    len = lv_amp - lv_off ).
      lv_off = lv_amp + 1.
      lv_semi = find( val = val
                      sub = `;`
                      off = lv_amp ).
      CLEAR lv_code.
      IF lv_semi > lv_amp + 1 AND lv_semi - lv_amp <= 10.
        lv_name = substring( val = val
                             off = lv_amp + 1
                             len = lv_semi - lv_amp - 1 ).
        CASE lv_name.
          WHEN `amp`.
            lv_code = 38.
          WHEN `lt`.
            lv_code = 60.
          WHEN `gt`.
            lv_code = 62.
          WHEN `quot`.
            lv_code = 34.
          WHEN `apos`.
            lv_code = 39.
          WHEN OTHERS.
            IF strlen( lv_name ) > 2 AND to_lower( substring( val = lv_name
                                                              len = 2 ) ) = `#x`.
              DATA(lv_hex) = to_upper( substring( val = lv_name
                                                  off = 2 ) ).
              IF lv_hex CO `0123456789ABCDEF` AND strlen( lv_hex ) <= 6.
                lv_hex = repeat( val = `0`
                                 occ = 8 - strlen( lv_hex ) ) && lv_hex.
                lv_x = lv_hex.
                lv_code = lv_x.
              ENDIF.
            ELSEIF strlen( lv_name ) > 1 AND substring( val = lv_name
                                                       len = 1 ) = `#`.
              DATA(lv_digits) = substring( val = lv_name
                                           off = 1 ).
              IF lv_digits CO `0123456789` AND strlen( lv_digits ) <= 7.
                lv_code = lv_digits.
              ENDIF.
            ENDIF.
        ENDCASE.
      ENDIF.
      IF lv_code > 0 AND lv_code <= 1114111.
        result = result && zabaputil_cl_util_pdf_font_std=>char( lv_code ).
        lv_off = lv_semi + 1.
      ELSE.
        result = result && `&`.
      ENDIF.
    ENDWHILE.
    IF lv_off < lv_len.
      result = result && substring( val = val
                                    off = lv_off ).
    ENDIF.

  ENDMETHOD.

  METHOD attribute.

    DATA lv_at    TYPE i.
    DATA lv_end   TYPE i.
    DATA lv_quote TYPE string.
    DATA lv_name  TYPE string.

    IF node < 1 OR node > lines( mt_node ).
      RETURN.
    ENDIF.
    lv_name = name.
    DATA(lv_attrs) = mt_node[ node ]-attrs.
    IF lv_attrs IS INITIAL.
      RETURN.
    ENDIF.
    lv_quote = `"`.
    lv_at = find( val = lv_attrs
                  sub = | { lv_name }="| ).
    IF lv_at < 0.
      lv_quote = `'`.
      lv_at = find( val = lv_attrs
                    sub = | { lv_name }='| ).
    ENDIF.
    IF lv_at < 0.
      RETURN.
    ENDIF.
    lv_at = lv_at + strlen( lv_name ) + 3.
    lv_end = find( val = lv_attrs
                   sub = lv_quote
                   off = lv_at ).
    IF lv_end < 0.
      RETURN.
    ENDIF.
    result = decode( substring( val = lv_attrs
                                off = lv_at
                                len = lv_end - lv_at ) ).

  ENDMETHOD.

  METHOD child.

    DATA lv_name TYPE string.

    IF node < 1 OR node > lines( mt_node ).
      RETURN.
    ENDIF.
    lv_name = name.
    DATA(lv_index) = node + 1.
    DATA(lv_last) = mt_node[ node ]-last.
    WHILE lv_index <= lv_last.
      IF mt_node[ lv_index ]-name = lv_name.
        result = lv_index.
        RETURN.
      ENDIF.
      lv_index = mt_node[ lv_index ]-last + 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD first_element.

    IF node < 1 OR node > lines( mt_node ).
      RETURN.
    ENDIF.
    DATA(lv_index) = node + 1.
    DATA(lv_last) = mt_node[ node ]-last.
    WHILE lv_index <= lv_last.
      IF mt_node[ lv_index ]-name <> `#text`.
        result = lv_index.
        RETURN.
      ENDIF.
      lv_index = mt_node[ lv_index ]-last + 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD text_of.

    IF node < 1 OR node > lines( mt_node ).
      RETURN.
    ENDIF.
    DATA(lv_index) = node.
    DATA(lv_last) = mt_node[ node ]-last.
    WHILE lv_index <= lv_last.
      IF mt_node[ lv_index ]-name = `#text`.
        result = result && mt_node[ lv_index ]-text.
      ENDIF.
      lv_index = lv_index + 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD number.

    DATA lv_text TYPE string.

    lv_text = val.
    lv_text = condense( lv_text ).
    IF lv_text IS INITIAL OR lv_text CN `0123456789.-` OR lv_text NA `0123456789`.
      RETURN.
    ENDIF.
    " one sign, in front; one point
    IF find( val = lv_text
             sub = `-`
             occ = -1 ) > 0 OR count( val = lv_text
                                      sub = `.` ) > 1.
      RETURN.
    ENDIF.
    result = lv_text.

  ENDMETHOD.

  METHOD length.

    DATA lv_text TYPE string.
    DATA lv_unit TYPE string.

    lv_text = val.
    lv_text = to_lower( condense( lv_text ) ).
    DATA(lv_len) = strlen( lv_text ).
    IF lv_len = 0.
      RETURN.
    ENDIF.
    IF lv_len > 2.
      lv_unit = substring( val = lv_text
                           off = lv_len - 2 ).
      IF lv_unit = `mm` OR lv_unit = `cm` OR lv_unit = `in` OR lv_unit = `pt`.
        lv_text = substring( val = lv_text
                             len = lv_len - 2 ).
      ELSE.
        CLEAR lv_unit.
      ENDIF.
    ENDIF.
    result = number( lv_text ).
    CASE lv_unit.
      WHEN `mm`.
        RETURN.
      WHEN `cm`.
        result = result * 10.
      WHEN `pt`.
        result = result * 254 / 720.
      WHEN OTHERS.
        " an inch, also without a unit
        result = result * 254 / 10.
    ENDCASE.

  ENDMETHOD.

  METHOD points.

    result = length( val ) * 720 / 254.

  ENDMETHOD.

  METHOD color.

    DATA lv_text  TYPE string.
    DATA lv_part  TYPE string.
    DATA lv_value TYPE i.
    DATA lt_part  TYPE string_table.

    lv_text = val.
    IF lv_text IS INITIAL.
      RETURN.
    ENDIF.
    SPLIT lv_text AT `,` INTO TABLE lt_part.
    IF lines( lt_part ) <> 3.
      RETURN.
    ENDIF.
    DATA(lv_digits) = `0123456789ABCDEF`.
    LOOP AT lt_part INTO lv_part.
      lv_value = number( lv_part ).
      IF lv_value < 0.
        lv_value = 0.
      ELSEIF lv_value > 255.
        lv_value = 255.
      ENDIF.
      result = result && substring( val = lv_digits
                                    off = lv_value DIV 16
                                    len = 1 ) && substring( val = lv_digits
                                                            off = lv_value MOD 16
                                                            len = 1 ).
    ENDLOOP.

  ENDMETHOD.

  METHOD rounded.

    DATA lv_packed TYPE zabaputil_cl_util_pdf_form=>ty_length.

    lv_packed = val.
    result = lv_packed.

  ENDMETHOD.

  METHOD number_text.

    DATA lv_packed TYPE zabaputil_cl_util_pdf_form=>ty_length.

    lv_packed = val.
    result = condense( |{ lv_packed }| ).
    IF find( val = result
             sub = `.` ) < 0.
      RETURN.
    ENDIF.
    WHILE strlen( result ) > 1 AND substring( val = result
                                              off = strlen( result ) - 1 ) = `0`.
      result = substring( val = result
                          len = strlen( result ) - 1 ).
    ENDWHILE.
    IF strlen( result ) > 1 AND substring( val = result
                                           off = strlen( result ) - 1 ) = `.`.
      result = substring( val = result
                          len = strlen( result ) - 1 ).
    ENDIF.

  ENDMETHOD.

  METHOD template.

    DATA ls_context TYPE ty_s_context.
    DATA lv_w       TYPE f.
    DATA lv_h       TYPE f.
    DATA lv_swap    TYPE f.
    DATA lv_x       TYPE f.
    DATA lv_y       TYPE f.
    DATA lv_cw      TYPE f.
    DATA lv_ch      TYPE f.
    DATA lv_height  TYPE f.
    DATA lv_pages   TYPE i.

    ms_form = zabaputil_cl_util_pdf_form=>new_form( ).
    ms_form-absolute = abap_true.

    DATA(lv_root) = child( node = 1
                           name = `subform` ).
    IF lv_root = 0.
      RAISE EXCEPTION TYPE zabaputil_cx_util_pdf_error
        EXPORTING
          val = `XDP: the template has no subform`.
    ENDIF.
    ms_form-name = attribute( node = lv_root
                              name = `name` ).
    DATA(lv_locale) = attribute( node = lv_root
                                 name = `locale` ).
    IF lv_locale IS NOT INITIAL AND lv_locale <> `ambient`.
      ms_form-language = replace( val  = lv_locale
                                  sub  = `_`
                                  with = `-` ).
    ENDIF.

    " the page: a letter with the content all over it, when nothing says so
    lv_w = '215.9'.
    lv_h = '279.4'.
    DATA(lv_area) = child( node = child( node = lv_root
                                         name = `pageSet` )
                           name = `pageArea` ).
    DATA(lv_content) = 0.
    IF lv_area > 0.
      DATA(lv_medium) = child( node = lv_area
                               name = `medium` ).
      IF lv_medium > 0.
        DATA(lv_short) = length( attribute( node = lv_medium
                                            name = `short` ) ).
        DATA(lv_long) = length( attribute( node = lv_medium
                                           name = `long` ) ).
        IF lv_short > 0 AND lv_long > 0.
          lv_w = lv_short.
          lv_h = lv_long.
        ENDIF.
        IF attribute( node = lv_medium
                      name = `orientation` ) = `landscape`.
          lv_swap = lv_w.
          lv_w = lv_h.
          lv_h = lv_swap.
        ENDIF.
      ENDIF.
      lv_content = child( node = lv_area
                          name = `contentArea` ).
    ENDIF.
    page_format( w = lv_w
                 h = lv_h ).

    lv_cw = lv_w.
    lv_ch = lv_h.
    IF lv_content > 0.
      lv_x = length( attribute( node = lv_content
                                name = `x` ) ).
      lv_y = length( attribute( node = lv_content
                                name = `y` ) ).
      lv_cw = length( attribute( node = lv_content
                                 name = `w` ) ).
      lv_ch = length( attribute( node = lv_content
                                 name = `h` ) ).
      IF lv_cw <= 0.
        lv_cw = lv_w - lv_x.
      ENDIF.
      IF lv_ch <= 0.
        lv_ch = lv_h - lv_y.
      ENDIF.
    ENDIF.
    ms_form-margin_left = lv_x.
    ms_form-margin_top = lv_y.
    ms_form-margin_right = nmax( val1 = 0
                                 val2 = lv_w - lv_x - lv_cw ).
    ms_form-margin_bottom = nmax( val1 = 0
                                  val2 = lv_h - lv_y - lv_ch ).

    " what the master page shows is on every page
    IF lv_area > 0.
      ls_context-every_page = abap_true.
      container( node    = lv_area
                 x       = 0
                 y       = 0
                 width   = lv_w
                 context = ls_context ).
      DATA(lv_set) = child( node = lv_root
                            name = `pageSet` ).
      DATA(lv_index) = lv_set + 1.
      WHILE lv_index <= mt_node[ lv_set ]-last.
        IF mt_node[ lv_index ]-name = `pageArea`.
          lv_pages = lv_pages + 1.
        ENDIF.
        lv_index = mt_node[ lv_index ]-last + 1.
      ENDWHILE.
      IF lv_pages > 1.
        note( |{ lv_pages } master pages: the first one is taken over, for every page| ).
      ENDIF.
    ENDIF.

    CLEAR ls_context.
    lv_height = container( node    = lv_root
                           x       = lv_x
                           y       = lv_y
                           w       = lv_cw
                           width   = lv_cw
                           context = ls_context ).
    IF lv_height > lv_ch + 1.
      note( |the content is { number_text( lv_height ) } mm high and a page has room for { number_text( lv_ch )
            } mm: what stands below is not on the page - a form has one page to draw on| ).
    ENDIF.

    scripts( ).

  ENDMETHOD.

  METHOD page_format.

    DATA lv_format TYPE string.
    DATA lv_fw     TYPE f.
    DATA lv_fh     TYPE f.

    " A3 A4 A5 LETTER LEGAL, each with its width and height in tenths of a mm
    DATA(lt_format) = VALUE string_table( ( `A3 2970 4200` )
                                          ( `A4 2100 2970` )
                                          ( `A5 1480 2100` )
                                          ( `LETTER 2159 2794` )
                                          ( `LEGAL 2159 3556` ) ).
    LOOP AT lt_format INTO lv_format.
      SPLIT lv_format AT ` ` INTO DATA(lv_name) DATA(lv_width) DATA(lv_height).
      lv_fw = lv_width.
      lv_fw = lv_fw / 10.
      lv_fh = lv_height.
      lv_fh = lv_fh / 10.
      IF abs( w - lv_fw ) < 1 AND abs( h - lv_fh ) < 1.
        ms_form-format = lv_name.
        ms_form-orientation = `P`.
        RETURN.
      ENDIF.
      IF abs( w - lv_fh ) < 1 AND abs( h - lv_fw ) < 1.
        ms_form-format = lv_name.
        ms_form-orientation = `L`.
        RETURN.
      ENDIF.
    ENDLOOP.

    " a size of its own: width x height in mm
    ms_form-format = |{ number_text( w ) }x{ number_text( h ) }|.
    ms_form-orientation = `P`.

  ENDMETHOD.

  METHOD container.

    DATA ls_frame  TYPE ty_s_frame.
    DATA ls_box    TYPE ty_s_box.
    DATA lv_cursor TYPE f.
    DATA lv_across TYPE f.
    DATA lv_line   TYPE f.
    DATA lv_extent TYPE f.
    DATA lv_child  TYPE f.
    DATA lv_cx     TYPE f.
    DATA lv_cy     TYPE f.
    DATA lv_cw     TYPE f.
    DATA lv_w      TYPE f.
    DATA lv_h      TYPE f.
    DATA lv_room   TYPE f.

    DATA(lv_layout) = attribute( node = node
                                 name = `layout` ).
    lv_w = w.
    IF lv_w <= 0.
      lv_w = length( attribute( node = node
                                name = `w` ) ).
    ENDIF.
    IF lv_w <= 0.
      lv_w = width.
    ENDIF.
    lv_h = h.
    IF lv_h <= 0.
      lv_h = length( attribute( node = node
                                name = `h` ) ).
    ENDIF.
    DATA(ls_inset) = insets( node ).
    lv_room = lv_w - ls_inset-left - ls_inset-right.
    IF lv_room < 0.
      lv_room = 0.
    ENDIF.

    " a border goes behind what the container holds
    DATA(lv_first) = lines( ms_form-t_element ) + 1.

    IF lv_layout = `table`.
      lv_extent = table( node    = node
                         x       = x + ls_inset-left
                         y       = y + ls_inset-top
                         context = context ).
    ELSE.
      DATA(lv_index) = node + 1.
      DATA(lv_last) = mt_node[ node ]-last.
      WHILE lv_index <= lv_last.
        DATA(lv_name) = mt_node[ lv_index ]-name.
        IF lv_name = `subform` OR lv_name = `area` OR lv_name = `exclGroup` OR lv_name = `subformSet`
            OR lv_name = `draw` OR lv_name = `field`.
          " what is hidden takes no room in a flow
          DATA(lv_hidden) = xsdbool( attribute( node = lv_index
                                                name = `presence` ) = `hidden` ).
          CASE lv_layout.
            WHEN `tb`.
              lv_cx = x + ls_inset-left.
              lv_cy = y + ls_inset-top + lv_cursor.
              lv_child = place( node    = lv_index
                                x       = lv_cx
                                y       = lv_cy
                                width   = lv_room
                                context = context ).
              IF lv_hidden = abap_false.
                lv_cursor = lv_cursor + lv_child.
              ENDIF.
              lv_extent = lv_cursor.
            WHEN `lr-tb` OR `rl-tb` OR `row`.
              lv_cw = length( attribute( node = lv_index
                                         name = `w` ) ).
              IF lv_cw <= 0.
                lv_cw = length( attribute( node = lv_index
                                           name = `minW` ) ).
              ENDIF.
              " across until the room is used up, then the next line
              IF lv_layout <> `row` AND lv_across > 0 AND lv_room > 0 AND lv_across + lv_cw > lv_room + '0.01'.
                lv_cursor = lv_cursor + lv_line.
                lv_across = 0.
                lv_line = 0.
              ENDIF.
              lv_cx = x + ls_inset-left + lv_across.
              lv_cy = y + ls_inset-top + lv_cursor.
              lv_child = place( node    = lv_index
                                x       = lv_cx
                                y       = lv_cy
                                width   = lv_room
                                context = context ).
              IF lv_hidden = abap_false.
                lv_across = lv_across + lv_cw.
                IF lv_child > lv_line.
                  lv_line = lv_child.
                ENDIF.
              ENDIF.
              lv_extent = lv_cursor + lv_line.
            WHEN OTHERS.
              " at its own place
              DATA(lv_dy) = length( attribute( node = lv_index
                                               name = `y` ) ).
              lv_cx = x + ls_inset-left + length( attribute( node = lv_index
                                                             name = `x` ) ).
              lv_cy = y + ls_inset-top + lv_dy.
              lv_child = place( node    = lv_index
                                x       = lv_cx
                                y       = lv_cy
                                width   = lv_room
                                context = context ).
              IF lv_dy + lv_child > lv_extent.
                lv_extent = lv_dy + lv_child.
              ENDIF.
          ENDCASE.
        ENDIF.
        lv_index = mt_node[ lv_index ]-last + 1.
      ENDWHILE.
    ENDIF.

    result = lv_h.
    IF result <= 0.
      result = lv_extent + ls_inset-top + ls_inset-bottom.
      DATA(lv_min) = length( attribute( node = node
                                        name = `minH` ) ).
      IF result < lv_min.
        result = lv_min.
      ENDIF.
    ENDIF.

    DATA(ls_border) = border_of( child( node = node
                                        name = `border` ) ).
    " not around a table: it is as high as its rows make it
    IF ls_border-shown = abap_true AND lv_w > 0 AND result > 0 AND lv_layout <> `table`.
      ls_frame-x = x.
      ls_frame-y = y.
      ls_frame-context = context.
      ls_box-w = lv_w.
      ls_box-h = result.
      add_border( border = ls_border
                  frame  = ls_frame
                  name   = |{ attribute( node = node
                                         name = `name` ) }_border|
                  box    = ls_box
                  index  = lv_first ).
    ENDIF.

  ENDMETHOD.

  METHOD place.

    CASE mt_node[ node ]-name.
      WHEN `subform` OR `area` OR `exclGroup` OR `subformSet`.
        result = subform( node    = node
                          x       = x
                          y       = y
                          w       = w
                          h       = h
                          width   = width
                          context = context ).
      WHEN `draw` OR `field`.
        result = object( node    = node
                         x       = x
                         y       = y
                         w       = w
                         h       = h
                         context = context ).
    ENDCASE.

  ENDMETHOD.

  METHOD repeats.

    DATA(lv_occur) = child( node = node
                            name = `occur` ).
    IF lv_occur = 0.
      RETURN.
    ENDIF.
    DATA(lv_max) = attribute( node = lv_occur
                              name = `max` ).
    IF lv_max IS INITIAL.
      RETURN.
    ENDIF.
    result = xsdbool( number( lv_max ) < 0 OR number( lv_max ) > 1 ).

  ENDMETHOD.

  METHOD subform.

    DATA ls_element TYPE zabaputil_cl_util_pdf_form=>ty_s_element.
    DATA ls_frame   TYPE ty_s_frame.

    DATA(ls_context) = context.
    DATA(lv_name) = attribute( node = node
                               name = `name` ).
    DATA(lv_presence) = attribute( node = node
                                   name = `presence` ).
    IF lv_presence = `hidden` OR lv_presence = `invisible` OR lv_presence = `inactive`.
      ls_context-hidden = abap_true.
    ENDIF.

    " where the template starts a page, the form goes on
    DATA(lv_break) = child( node = node
                            name = `breakBefore` ).
    IF lv_break = 0.
      lv_break = child( node = node
                        name = `breakAfter` ).
    ENDIF.
    IF lv_break > 0.
      DATA(lv_target) = attribute( node = lv_break
                                   name = `targetType` ).
    ELSE.
      lv_break = child( node = node
                        name = `break` ).
      IF lv_break > 0.
        lv_target = attribute( node = lv_break
                               name = `before` ).
        IF lv_target IS INITIAL OR lv_target = `auto`.
          lv_target = attribute( node = lv_break
                                 name = `after` ).
        ENDIF.
      ENDIF.
    ENDIF.
    IF lv_target = `pageArea` OR lv_target = `contentArea`.
      note( |{ lv_name }: its page break is not taken over| ).
    ENDIF.
    IF mt_node[ node ]-name = `subformSet`.
      note( |{ lv_name }: a set of subforms - they are taken over one below the other| ).
    ENDIF.

    DATA(ls_bind) = bind_of( node = node
                             path = ls_context-path ).
    DATA(lv_repeat) = ls_bind-repeat.
    IF lv_repeat = abap_false AND ls_bind-none = abap_false AND repeats( node ) = abap_true.
      lv_repeat = abap_true.
      IF ls_bind-bound = abap_false AND lv_name IS NOT INITIAL.
        " bound by its name
        ls_bind = path_of( ref  = |$.{ lv_name }[*]|
                           base = ls_context-path ).
      ENDIF.
    ENDIF.

    IF lv_repeat = abap_true AND ls_bind-path IS NOT INITIAL.
      IF ls_context-source IS NOT INITIAL OR ls_context-every_page = abap_true.
        note( |{ lv_name }: a repetition inside a repetition is not taken over - it is there once| ).
        CLEAR ls_context-path.
      ELSE.
        " once per row: a REPEAT element and its block
        ls_element-type = zabaputil_cl_util_pdf_form=>cs_type-repeat.
        ls_element-name = lv_name.
        IF ls_element-name IS INITIAL.
          ls_element-name = `BLOCK`.
        ENDIF.
        DATA(lv_count) = 1.
        DATA(lv_unique) = ls_element-name.
        WHILE line_exists( ms_form-t_element[ type = zabaputil_cl_util_pdf_form=>cs_type-repeat
                                              name = lv_unique ] ).
          lv_count = lv_count + 1.
          lv_unique = |{ ls_element-name }_{ lv_count }|.
        ENDWHILE.
        ls_element-name = lv_unique.
        ls_element-source = ls_bind-path.
        ls_frame-x = x.
        ls_frame-y = y.
        ls_frame-context = ls_context.
        add( element = ls_element
             frame   = ls_frame
             dx      = 0
             dy      = 0 ).
        DATA(lv_at) = lines( ms_form-t_element ).
        field_add( path    = ls_bind-path
                   kind    = zabaputil_cl_util_pdf_form=>cs_field_kind-table
                   context = ls_context ).
        ls_context-source = ls_bind-path.
        ls_context-block = ls_element-name.
        CLEAR ls_context-path.
        " the block counts its y from its own top
        result = container( node    = node
                            x       = x
                            y       = 0
                            w       = w
                            h       = h
                            width   = width
                            context = ls_context ).
        ms_form-t_element[ lv_at ]-h = result.
        RETURN.
      ENDIF.
    ELSEIF ls_bind-bound = abap_true.
      ls_context-path = ls_bind-path.
    ENDIF.

    result = container( node    = node
                        x       = x
                        y       = y
                        w       = w
                        h       = h
                        width   = width
                        context = ls_context ).

  ENDMETHOD.

  METHOD row_height.

    result = length( attribute( node = node
                                name = `h` ) ).
    IF result > 0.
      RETURN.
    ENDIF.
    result = length( attribute( node = node
                                name = `minH` ) ).
    DATA(lv_index) = node + 1.
    DATA(lv_last) = mt_node[ node ]-last.
    WHILE lv_index <= lv_last.
      DATA(lv_name) = mt_node[ lv_index ]-name.
      IF lv_name = `draw` OR lv_name = `field` OR lv_name = `subform`.
        DATA(lv_h) = length( attribute( node = lv_index
                                        name = `h` ) ).
        IF lv_h <= 0.
          lv_h = length( attribute( node = lv_index
                                    name = `minH` ) ).
        ENDIF.
        IF lv_h > result.
          result = lv_h.
        ENDIF.
      ENDIF.
      lv_index = mt_node[ lv_index ]-last + 1.
    ENDWHILE.
    IF result <= 0.
      " a line of text
      result = 6.
    ENDIF.

  ENDMETHOD.

  METHOD table.

    DATA lt_width  TYPE string_table.
    DATA lt_row    TYPE STANDARD TABLE OF i WITH EMPTY KEY.
    DATA lv_row    TYPE i.
    DATA lv_cursor TYPE f.
    DATA lv_across TYPE f.
    DATA lv_w      TYPE f.
    DATA lv_h      TYPE f.
    DATA lv_cell   TYPE i.
    DATA lv_header TYPE i.
    DATA lv_static TYPE abap_bool.

    DATA(lv_name) = attribute( node = node
                               name = `name` ).
    DATA(lv_widths) = condense( attribute( node = node
                                           name = `columnWidths` ) ).
    IF lv_widths IS NOT INITIAL.
      SPLIT lv_widths AT ` ` INTO TABLE lt_width.
    ENDIF.

    " the rows, in their order
    DATA(lv_index) = node + 1.
    DATA(lv_last) = mt_node[ node ]-last.
    WHILE lv_index <= lv_last.
      IF mt_node[ lv_index ]-name = `subform`.
        INSERT lv_index INTO TABLE lt_row.
      ENDIF.
      lv_index = mt_node[ lv_index ]-last + 1.
    ENDWHILE.

    LOOP AT lt_row INTO lv_row.
      DATA(lv_tabix) = sy-tabix.
      DATA(lv_hidden) = xsdbool( attribute( node = lv_row
                                            name = `presence` ) = `hidden` ).
      DATA(ls_context) = context.
      DATA(ls_bind) = bind_of( node = lv_row
                               path = context-path ).
      DATA(lv_repeat) = ls_bind-repeat.
      IF lv_repeat = abap_false AND ls_bind-none = abap_false AND repeats( lv_row ) = abap_true.
        lv_repeat = abap_true.
        IF ls_bind-bound = abap_false.
          DATA(lv_row_name) = attribute( node = lv_row
                                         name = `name` ).
          IF lv_row_name IS NOT INITIAL.
            ls_bind = path_of( ref  = |$.{ lv_row_name }[*]|
                               base = context-path ).
          ENDIF.
        ENDIF.
      ENDIF.
      IF lv_repeat = abap_true AND ( ls_bind-path IS INITIAL OR context-source IS NOT INITIAL
          OR context-every_page = abap_true ).
        IF ls_bind-path IS NOT INITIAL.
          note( |{ lv_name }: a repetition inside a repetition is not taken over - its row is there once| ).
        ENDIF.
        lv_repeat = abap_false.
      ENDIF.

      IF lv_repeat = abap_true.
        " the row above it gives the titles, when it has nothing but texts
        lv_header = 0.
        IF lv_tabix > 1 AND lv_static = abap_true.
          lv_header = lt_row[ lv_tabix - 1 ].
        ENDIF.
        lv_h = table_element( node    = lv_row
                              header  = lv_header
                              name    = lv_name
                              source  = ls_bind-path
                              widths  = lt_width
                              x       = x
                              y       = y + lv_cursor
                              context = context ).
        IF lv_hidden = abap_false.
          lv_cursor = lv_cursor + lv_h.
        ENDIF.
        lv_static = abap_false.
        CONTINUE.
      ENDIF.

      " a row of texts that the next row repeats under is its header: it
      " waits for that row
      lv_static = abap_false.
      IF lv_tabix < lines( lt_row ) AND context-source IS INITIAL AND context-every_page = abap_false.
        DATA(lv_next) = lt_row[ lv_tabix + 1 ].
        DATA(ls_next) = bind_of( node = lv_next
                                 path = context-path ).
        IF ls_next-none = abap_false AND ( ls_next-repeat = abap_true OR repeats( lv_next ) = abap_true )
            AND child( node = lv_row
                       name = `field` ) = 0 AND child( node = lv_row
                                                       name = `subform` ) = 0.
          lv_static = abap_true.
          CONTINUE.
        ENDIF.
      ENDIF.

      " a row as it is: its cells side by side
      IF ls_bind-bound = abap_true.
        ls_context-path = ls_bind-path.
      ENDIF.
      IF lv_hidden = abap_true OR attribute( node = lv_row
                                             name = `presence` ) = `invisible`.
        ls_context-hidden = abap_true.
      ENDIF.
      lv_h = row_height( lv_row ).
      lv_across = 0.
      lv_cell = 0.
      lv_index = lv_row + 1.
      WHILE lv_index <= mt_node[ lv_row ]-last.
        DATA(lv_kind) = mt_node[ lv_index ]-name.
        IF lv_kind = `draw` OR lv_kind = `field` OR lv_kind = `subform`.
          lv_cell = lv_cell + 1.
          lv_w = 0.
          IF lv_cell <= lines( lt_width ).
            lv_w = length( lt_width[ lv_cell ] ).
          ENDIF.
          IF lv_w <= 0.
            lv_w = length( attribute( node = lv_index
                                      name = `w` ) ).
          ENDIF.
          place( node    = lv_index
                 x       = x + lv_across
                 y       = y + lv_cursor
                 w       = lv_w
                 h       = lv_h
                 context = ls_context ).
          lv_across = lv_across + lv_w.
        ENDIF.
        lv_index = mt_node[ lv_index ]-last + 1.
      ENDWHILE.
      IF lv_hidden = abap_false.
        lv_cursor = lv_cursor + lv_h.
      ENDIF.
    ENDLOOP.

    result = lv_cursor.

  ENDMETHOD.

  METHOD table_element.

    DATA ls_element TYPE zabaputil_cl_util_pdf_form=>ty_s_element.
    DATA ls_column  TYPE zabaputil_cl_util_pdf_form=>ty_s_column.
    DATA ls_frame   TYPE ty_s_frame.
    DATA ls_context TYPE ty_s_context.
    DATA lt_title   TYPE string_table.
    DATA lv_cell    TYPE i.
    DATA lv_total   TYPE f.
    DATA lv_w       TYPE f.
    DATA lv_fonts   TYPE abap_bool.
    DATA lv_lines   TYPE abap_bool.

    ls_element-type = zabaputil_cl_util_pdf_form=>cs_type-table.
    ls_element-name = name.
    IF ls_element-name IS INITIAL.
      ls_element-name = attribute( node = node
                                   name = `name` ).
    ENDIF.
    ls_element-source = source.
    field_add( path    = source
               kind    = zabaputil_cl_util_pdf_form=>cs_field_kind-table
               context = context ).

    " the titles: the texts of the cells of the row above
    IF header > 0.
      DATA(lv_index) = header + 1.
      WHILE lv_index <= mt_node[ header ]-last.
        IF mt_node[ lv_index ]-name = `draw`.
          DATA(lv_value) = child( node = lv_index
                                  name = `value` ).
          DATA(lv_title) = blanks( text_of( lv_value ) ).
          INSERT condense( lv_title ) INTO TABLE lt_title.
          " a header row with a fill gives the table its header colour
          IF ls_element-options-header_fill IS INITIAL.
            ls_element-options-header_fill = border_of( child( node = lv_index
                                                               name = `border` ) )-fill.
          ENDIF.
        ENDIF.
        lv_index = mt_node[ lv_index ]-last + 1.
      ENDWHILE.
    ENDIF.

    " the cells of the row are the columns; inside the row a binding
    " names a component of it
    ls_context-source = source.
    lv_index = node + 1.
    WHILE lv_index <= mt_node[ node ]-last.
      DATA(lv_kind) = mt_node[ lv_index ]-name.
      IF lv_kind = `draw` OR lv_kind = `field` OR lv_kind = `subform`.
        lv_cell = lv_cell + 1.
        CLEAR ls_column.
        IF lv_kind = `field`.
          DATA(ls_bind) = bind_of( node = lv_index
                                   path = `` ).
          ls_column-name = ls_bind-path.
          IF ls_column-name IS NOT INITIAL.
            field_add( path    = ls_column-name
                       kind    = zabaputil_cl_util_pdf_form=>cs_field_kind-column
                       context = ls_context ).
          ENDIF.
          DATA(lv_code) = child( node = child( node = lv_index
                                               name = `ui` )
                                 name = `barcode` ).
          IF lv_code > 0.
            DATA(lv_type) = to_lower( attribute( node = lv_code
                                                 name = `type` ) ).
            IF lv_type = `qrcode`.
              ls_column-symbology = zabaputil_cl_util_pdf_barcode=>cs_type-qr.
            ELSEIF lv_type = `datamatrix`.
              ls_column-symbology = zabaputil_cl_util_pdf_barcode=>cs_type-datamatrix.
            ELSEIF lv_type = `ean13`.
              ls_column-symbology = zabaputil_cl_util_pdf_barcode=>cs_type-ean13.
            ELSE.
              ls_column-symbology = zabaputil_cl_util_pdf_barcode=>cs_type-code128.
            ENDIF.
          ENDIF.
        ELSE.
          note( |{ ls_element-name }: column { lv_cell } is no field - its content is not taken over| ).
        ENDIF.
        IF lv_cell <= lines( lt_title ).
          ls_column-title = lt_title[ lv_cell ].
        ENDIF.
        lv_w = 0.
        IF lv_cell <= lines( widths ).
          lv_w = length( widths[ lv_cell ] ).
        ENDIF.
        IF lv_w <= 0.
          lv_w = length( attribute( node = lv_index
                                    name = `w` ) ).
        ENDIF.
        ls_column-width = lv_w.
        lv_total = lv_total + lv_w.
        DATA(ls_font) = font_of( lv_index ).
        ls_column-align = ls_font-align.
        " the font of the table is the one of its first cell
        IF lv_fonts = abap_false.
          lv_fonts = abap_true.
          ls_element-font = ls_font-name.
          IF ls_font-size <> 10.
            ls_element-size = ls_font-size.
          ENDIF.
          ls_element-color = ls_font-color.
        ENDIF.
        IF border_of( child( node = lv_index
                             name = `border` ) )-outline = abap_true.
          lv_lines = abap_true.
        ENDIF.
        INSERT ls_column INTO TABLE ls_element-t_column.
      ENDIF.
      lv_index = mt_node[ lv_index ]-last + 1.
    ENDWHILE.
    IF lv_lines = abap_false.
      ls_element-options-border = zabaputil_cl_util_pdf_layout=>cs_border-none.
    ENDIF.

    ls_element-w = lv_total.
    result = row_height( node ).
    IF header > 0.
      result = result + row_height( header ).
    ENDIF.
    ls_element-h = result.
    ls_frame-x = x.
    ls_frame-y = y.
    ls_frame-context = context.
    add( element = ls_element
         frame   = ls_frame
         dx      = 0
         dy      = 0 ).

  ENDMETHOD.

  METHOD object.

    DATA ls_object TYPE ty_s_object.
    DATA ls_box    TYPE ty_s_box.

    ls_object-node = node.
    ls_object-name = attribute( node = node
                                name = `name` ).
    DATA(lv_kind) = mt_node[ node ]-name.

    " a field a text embeds is printed in that text
    IF lv_kind = `field`.
      DATA(lv_id) = attribute( node = node
                               name = `id` ).
      IF lv_id IS NOT INITIAL AND line_exists( mt_floating[ table_line = lv_id ] ).
        RETURN.
      ENDIF.
    ENDIF.

    ls_object-frame-x = x.
    ls_object-frame-y = y.
    ls_object-frame-context = context.
    ls_object-frame-angle = number( attribute( node = node
                                               name = `rotate` ) ).
    DATA(lv_presence) = attribute( node = node
                                   name = `presence` ).
    IF lv_presence = `hidden` OR lv_presence = `invisible` OR lv_presence = `inactive`.
      ls_object-frame-context-hidden = abap_true.
    ENDIF.

    ls_object-w = w.
    IF ls_object-w <= 0.
      ls_object-w = length( attribute( node = node
                                       name = `w` ) ).
    ENDIF.
    IF ls_object-w <= 0.
      ls_object-w = length( attribute( node = node
                                       name = `minW` ) ).
    ENDIF.
    ls_object-h = h.
    IF ls_object-h <= 0.
      ls_object-h = length( attribute( node = node
                                       name = `h` ) ).
    ENDIF.
    IF ls_object-h <= 0.
      ls_object-grows = abap_true.
      ls_object-h = length( attribute( node = node
                                       name = `minH` ) ).
    ENDIF.
    DATA(ls_inset) = insets( node ).
    ls_object-font = font_of( node ).
    IF ls_object-h <= 0.
      " a line of its text
      ls_object-h = ls_object-font-size * 5 / 4 * 254 / 720 + ls_inset-top + ls_inset-bottom.
    ENDIF.
    result = ls_object-h.

    ls_box-w = ls_object-w.
    ls_box-h = ls_object-h.
    add_border( border = border_of( child( node = node
                                           name = `border` ) )
                frame  = ls_object-frame
                name   = |{ ls_object-name }_border|
                box    = ls_box ).

    ls_object-box-x = ls_inset-left.
    ls_object-box-y = ls_inset-top.
    ls_object-box-w = nmax( val1 = 0
                            val2 = ls_object-w - ls_inset-left - ls_inset-right ).
    ls_object-box-h = nmax( val1 = 0
                            val2 = ls_object-h - ls_inset-top - ls_inset-bottom ).

    IF lv_kind = `draw`.
      draw( ls_object ).
    ELSE.
      field( ls_object ).
    ENDIF.

  ENDMETHOD.

  METHOD draw.

    DATA ls_element TYPE zabaputil_cl_util_pdf_form=>ty_s_element.

    DATA(lv_content) = first_element( child( node = object-node
                                             name = `value` ) ).
    IF lv_content = 0.
      RETURN.
    ENDIF.

    CASE mt_node[ lv_content ]-name.

      WHEN `exData`.
        DATA(ls_rich) = rich( node    = lv_content
                              name    = object-name
                              context = object-frame-context ).
        add_text( object = object
                  box    = object-box
                  font   = object-font
                  name   = object-name
                  text   = ls_rich-text
                  markup = ls_rich-markup ).

      WHEN `rectangle`.
        DATA(ls_border) = border_of( lv_content ).
        IF ls_border-shown = abap_true.
          add_border( border = ls_border
                      frame  = object-frame
                      name   = object-name
                      box    = VALUE #( w = object-w
                                        h = object-h ) ).
        ENDIF.

      WHEN `line`.
        DATA(lv_edge) = child( node = lv_content
                               name = `edge` ).
        IF attribute( node = lv_edge
                      name = `presence` ) = `hidden`.
          RETURN.
        ENDIF.
        ls_element-type = zabaputil_cl_util_pdf_form=>cs_type-line.
        ls_element-name = object-name.
        ls_element-w = object-w.
        " a line without a height lies flat - it has no text to be as high as
        IF object-grows = abap_false.
          ls_element-h = object-h.
        ENDIF.
        ls_element-size = points( attribute( node = lv_edge
                                             name = `thickness` ) ).
        ls_element-color = color( attribute( node = child( node = lv_edge
                                                           name = `color` )
                                             name = `value` ) ).
        IF ls_element-color = `000000`.
          CLEAR ls_element-color.
        ENDIF.
        " from the bottom left to the top right
        IF attribute( node = lv_content
                      name = `slope` ) = `/` AND object-w > 0 AND ls_element-h > 0.
          DATA(lv_drop) = ls_element-h.
          ls_element-h = 0 - lv_drop.
          add( element = ls_element
               frame   = object-frame
               dx      = 0
               dy      = lv_drop ).
        ELSE.
          add( element = ls_element
               frame   = object-frame
               dx      = 0
               dy      = 0 ).
        ENDIF.

      WHEN `image`.
        image( object = object
               node   = lv_content ).

      WHEN `arc`.
        note( |{ object-name }: an arc is not taken over| ).

      WHEN OTHERS.
        " a text, or a value that is written as one
        add_text( object = object
                  box    = object-box
                  font   = object-font
                  name   = object-name
                  text   = text_of( lv_content ) ).

    ENDCASE.

  ENDMETHOD.

  METHOD image.

    DATA ls_element TYPE zabaputil_cl_util_pdf_form=>ty_s_element.

    DATA(lv_type) = to_lower( attribute( node = node
                                         name = `contentType` ) ).
    DATA(lv_data) = text_of( node ).
    lv_data = replace( val  = lv_data
                       sub  = |\n|
                       with = ``
                       occ  = 0 ).
    lv_data = replace( val  = lv_data
                       sub  = |\r|
                       with = ``
                       occ  = 0 ).
    lv_data = replace( val  = lv_data
                       sub  = ` `
                       with = ``
                       occ  = 0 ).
    IF lv_data IS INITIAL.
      IF attribute( node = node
                    name = `href` ) IS NOT INITIAL.
        note( |{ object-name }: the image is a link to a file - it is not in the template| ).
      ENDIF.
      RETURN.
    ENDIF.
    IF find( val = lv_type
             sub = `png` ) < 0 AND find( val = lv_type
                                         sub = `jpeg` ) < 0 AND find( val = lv_type
                                                                      sub = `jpg` ) < 0.
      note( |{ object-name }: an image of the type { lv_type } is not taken over - PNG and JPEG are| ).
      RETURN.
    ENDIF.

    ls_element-type = zabaputil_cl_util_pdf_form=>cs_type-image.
    ls_element-name = object-name.
    ls_element-w = object-box-w.
    ls_element-h = object-box-h.
    ls_element-image = zabaputil_cl_util_pdf_context=>conv_decode_x_base64( lv_data ).
    add( element = ls_element
         frame   = object-frame
         dx      = object-box-x
         dy      = object-box-y ).

  ENDMETHOD.

  METHOD field.

    DATA ls_element TYPE zabaputil_cl_util_pdf_form=>ty_s_element.
    DATA ls_value   TYPE ty_s_box.
    DATA ls_caption TYPE ty_s_box.
    DATA lv_reserve TYPE f.
    DATA lv_text    TYPE string.
    DATA lv_label   TYPE string.
    DATA lv_markup  TYPE abap_bool.

    DATA(lv_ui) = first_element( child( node = object-node
                                        name = `ui` ) ).
    DATA(lv_widget) = `textEdit`.
    IF lv_ui > 0.
      lv_widget = mt_node[ lv_ui ]-name.
    ENDIF.
    IF lv_widget = `button`.
      RETURN.
    ENDIF.
    IF lv_widget = `signature` OR lv_widget = `passwordEdit`.
      note( |{ object-name }: a { lv_widget } field is not taken over| ).
      RETURN.
    ENDIF.

    " the value: the placeholder of what the field is bound to, or the
    " text the template gives it
    DATA(lv_value) = child( node = object-node
                            name = `value` ).
    lv_text = placeholder( node    = object-node
                           context = object-frame-context ).
    IF lv_text IS INITIAL AND lv_widget <> `imageEdit`.
      lv_text = text_of( lv_value ).
    ENDIF.

    " the caption takes its share of the box
    ls_value = object-box.
    DATA(lv_caption) = child( node = object-node
                              name = `caption` ).
    DATA(ls_font) = object-font.
    IF lv_caption > 0 AND attribute( node = lv_caption
                                     name = `presence` ) <> `hidden`.
      DATA(lv_content) = first_element( child( node = lv_caption
                                               name = `value` ) ).
      IF lv_content > 0 AND mt_node[ lv_content ]-name = `exData`.
        DATA(ls_rich) = rich( node    = lv_content
                              name    = object-name
                              context = object-frame-context ).
        lv_label = ls_rich-text.
        lv_markup = ls_rich-markup.
      ELSEIF lv_content > 0.
        lv_label = text_of( lv_content ).
      ENDIF.
      IF child( node = lv_caption
                name = `font` ) > 0 OR child( node = lv_caption
                                              name = `para` ) > 0.
        ls_font = font_of( lv_caption ).
      ENDIF.
    ENDIF.
    IF lv_label IS NOT INITIAL.
      lv_reserve = length( attribute( node = lv_caption
                                      name = `reserve` ) ).
      DATA(lv_placement) = attribute( node = lv_caption
                                      name = `placement` ).
      ls_caption = object-box.
      CASE lv_placement.
        WHEN `top` OR `bottom`.
          IF lv_reserve <= 0.
            lv_reserve = ls_font-size * 5 / 4 * 254 / 720.
          ENDIF.
          ls_caption-h = lv_reserve.
          ls_value-h = nmax( val1 = 0
                             val2 = ls_value-h - lv_reserve ).
          IF lv_placement = `top`.
            ls_value-y = ls_value-y + lv_reserve.
          ELSE.
            ls_caption-y = ls_caption-y + ls_value-h.
          ENDIF.
        WHEN OTHERS.
          IF lv_reserve <= 0.
            " as wide as its text, roughly: half the size a character
            lv_reserve = strlen( lv_label ) * ls_font-size / 2 * 254 / 720 + 1.
          ENDIF.
          ls_caption-w = lv_reserve.
          ls_value-w = nmax( val1 = 0
                             val2 = ls_value-w - lv_reserve ).
          IF lv_placement = `right`.
            ls_caption-x = ls_caption-x + ls_value-w.
          ELSE.
            ls_value-x = ls_value-x + lv_reserve.
          ENDIF.
      ENDCASE.
      add_text( object = object
                box    = ls_caption
                font   = ls_font
                name   = |{ object-name }_caption|
                text   = lv_label
                markup = lv_markup ).
    ENDIF.

    CASE lv_widget.

      WHEN `imageEdit`.
        IF lv_text IS INITIAL.
          " not bound: the image the template gives it
          DATA(lv_image) = child( node = lv_value
                                  name = `image` ).
          IF lv_image > 0.
            image( object = object
                   node   = lv_image ).
          ENDIF.
          RETURN.
        ENDIF.
        ls_element-type = zabaputil_cl_util_pdf_form=>cs_type-image.
        ls_element-name = object-name.
        ls_element-w = ls_value-w.
        ls_element-h = ls_value-h.
        " the name alone: {LOGO} is LOGO
        ls_element-source = substring( val = lv_text
                                       off = 1
                                       len = strlen( lv_text ) - 2 ).
        add( element = ls_element
             frame   = object-frame
             dx      = ls_value-x
             dy      = ls_value-y ).

      WHEN `barcode`.
        barcode( object = VALUE #( BASE object
                                   box = ls_value )
                 node   = lv_ui
                 text   = lv_text ).

      WHEN OTHERS.
        IF lv_widget = `checkButton`.
          note( |{ object-name }: a check box - its value is printed as text| ).
        ENDIF.
        " the frame of the field around its value
        add_border( border = border_of( child( node = lv_ui
                                               name = `border` ) )
                    frame  = object-frame
                    name   = |{ object-name }_border|
                    box    = ls_value ).
        " how many lines the value of a field of several lines has, only
        " a print knows: it starts at the top of its box
        DATA(ls_shown) = object-font.
        IF attribute( node = lv_ui
                      name = `multiLine` ) = `1`.
          ls_shown-valign = `top`.
        ENDIF.
        add_text( object = object
                  box    = ls_value
                  font   = ls_shown
                  name   = object-name
                  text   = lv_text ).

    ENDCASE.

  ENDMETHOD.

  METHOD barcode.

    DATA ls_element TYPE zabaputil_cl_util_pdf_form=>ty_s_element.

    IF text IS INITIAL.
      RETURN.
    ENDIF.
    ls_element-type = zabaputil_cl_util_pdf_form=>cs_type-barcode.
    ls_element-name = object-name.
    ls_element-text = text.
    ls_element-w = object-box-w.
    ls_element-h = object-box-h.

    DATA(lv_type) = to_lower( attribute( node = node
                                         name = `type` ) ).
    DATA(lv_matrix) = abap_false.
    IF lv_type = `qrcode`.
      ls_element-symbology = zabaputil_cl_util_pdf_barcode=>cs_type-qr.
      lv_matrix = abap_true.
    ELSEIF lv_type = `datamatrix`.
      ls_element-symbology = zabaputil_cl_util_pdf_barcode=>cs_type-datamatrix.
      lv_matrix = abap_true.
    ELSEIF lv_type = `ean13`.
      ls_element-symbology = zabaputil_cl_util_pdf_barcode=>cs_type-ean13.
    ELSEIF strlen( lv_type ) >= 7 AND substring( val = lv_type
                                                 len = 7 ) = `code128`.
      ls_element-symbology = zabaputil_cl_util_pdf_barcode=>cs_type-code128.
    ELSE.
      note( |{ object-name }: a barcode of the type { lv_type } is not known here - it is a Code 128| ).
      ls_element-symbology = zabaputil_cl_util_pdf_barcode=>cs_type-code128.
    ENDIF.

    IF lv_matrix = abap_true.
      " square: the smaller side of its box
      IF ls_element-h > 0 AND ( ls_element-w <= 0 OR ls_element-h < ls_element-w ).
        ls_element-w = ls_element-h.
      ENDIF.
      ls_element-h = ls_element-w.
    ELSEIF attribute( node = node
                      name = `textLocation` ) <> `none`.
      " the text below the bars
      ls_element-size = object-font-size.
    ENDIF.

    add( element = ls_element
         frame   = object-frame
         dx      = object-box-x
         dy      = object-box-y ).

  ENDMETHOD.

  METHOD add_text.

    DATA ls_element TYPE zabaputil_cl_util_pdf_form=>ty_s_element.
    DATA lv_dy      TYPE f.
    DATA lv_h       TYPE f.
    DATA lv_needed  TYPE f.

    DATA(lv_text) = printable( val  = text
                               name = name ).
    IF condense( lv_text ) = ``.
      RETURN.
    ENDIF.
    ls_element-type = zabaputil_cl_util_pdf_form=>cs_type-text.
    ls_element-name = name.
    ls_element-text = lv_text.
    ls_element-markup = markup.
    ls_element-font = font-name.
    IF font-size <> 10.
      ls_element-size = font-size.
    ENDIF.
    ls_element-color = font-color.
    ls_element-align = font-align.
    ls_element-w = box-w.

    " in the middle or at the bottom of its box: by the lines it has
    lv_dy = box-y.
    lv_h = box-h.
    lv_needed = ( count( val = lv_text
                         sub = |\n| ) + 1 ) * font-size * 5 / 4 * 254 / 720.
    IF lv_h > 0.
      CASE font-valign.
        WHEN `middle`.
          lv_dy = lv_dy + ( lv_h - lv_needed ) / 2.
        WHEN `bottom`.
          lv_dy = lv_dy + lv_h - lv_needed.
      ENDCASE.
    ENDIF.
    " a text the template lets grow pushes what is below it, one with a
    " height of its own never does - and a turned one has nothing below
    IF object-grows = abap_true AND object-frame-angle = 0.
      ls_element-h = nmax( val1 = lv_h
                           val2 = lv_needed ).
    ENDIF.

    add( element = ls_element
         frame   = object-frame
         dx      = box-x
         dy      = lv_dy ).

  ENDMETHOD.

  METHOD printable.

    " U+E000 to U+F8FF
    DATA(lv_low) = zabaputil_cl_util_pdf_font_std=>char( 57344 ).
    DATA(lv_high) = zabaputil_cl_util_pdf_font_std=>char( 63743 ).
    DATA(lv_len) = strlen( val ).
    DATA(lv_off) = 0.
    DATA(lv_from) = 0.
    DATA(lv_found) = abap_false.
    WHILE lv_off < lv_len.
      DATA(lv_char) = substring( val = val
                                 off = lv_off
                                 len = 1 ).
      IF lv_char >= lv_low AND lv_char <= lv_high.
        result = result && substring( val = val
                                      off = lv_from
                                      len = lv_off - lv_from ).
        lv_from = lv_off + 1.
        lv_found = abap_true.
      ENDIF.
      lv_off = lv_off + 1.
    ENDWHILE.
    IF lv_found = abap_false.
      result = val.
      RETURN.
    ENDIF.
    result = result && substring( val = val
                                  off = lv_from ).
    note( |{ name }: the symbols of an icon font are not taken over| ).

  ENDMETHOD.

  METHOD add_border.

    DATA ls_element TYPE zabaputil_cl_util_pdf_form=>ty_s_element.

    IF border-shown = abap_false OR box-w <= 0 OR box-h <= 0.
      RETURN.
    ENDIF.
    ls_element-type = zabaputil_cl_util_pdf_form=>cs_type-rect.
    ls_element-name = name.
    ls_element-w = box-w.
    ls_element-h = box-h.
    ls_element-fill = border-fill.
    ls_element-radius = border-radius.
    IF border-outline = abap_true.
      ls_element-size = border-width.
      ls_element-color = border-color.
    ELSE.
      " no line around it: the line has the colour of the fill
      ls_element-color = border-fill.
    ENDIF.
    add( element = ls_element
         frame   = frame
         dx      = box-x
         dy      = box-y
         index   = index ).

  ENDMETHOD.

  METHOD add.

    DATA lv_rad TYPE f.
    DATA lv_cos TYPE f.
    DATA lv_sin TYPE f.
    DATA lv_x   TYPE f.
    DATA lv_y   TYPE f.

    DATA(ls_element) = element.
    IF frame-angle = 0.
      lv_x = frame-x + dx.
      lv_y = frame-y + dy.
    ELSE.
      " the object is turned counter-clockwise around its top left corner,
      " and what is inside it with it
      lv_rad = frame-angle.
      lv_rad = lv_rad * '3.14159265358979' / 180.
      lv_cos = cos( lv_rad ).
      lv_sin = sin( lv_rad ).
      lv_x = frame-x + dx * lv_cos + dy * lv_sin.
      lv_y = frame-y - dx * lv_sin + dy * lv_cos.
      ls_element-angle = frame-angle.
    ENDIF.
    ls_element-x = lv_x.
    ls_element-y = lv_y.
    ls_element-every_page = frame-context-every_page.
    ls_element-block = frame-context-block.
    IF frame-context-hidden = abap_true.
      ls_element-hidden = abap_true.
    ENDIF.
    IF ls_element-type = zabaputil_cl_util_pdf_form=>cs_type-repeat.
      CLEAR ls_element-block.
    ENDIF.

    IF index > 0 AND index <= lines( ms_form-t_element ).
      INSERT ls_element INTO ms_form-t_element INDEX index.
    ELSE.
      INSERT ls_element INTO TABLE ms_form-t_element.
    ENDIF.

  ENDMETHOD.

  METHOD insets.

    DATA(lv_margin) = child( node = node
                             name = `margin` ).
    IF lv_margin = 0.
      RETURN.
    ENDIF.
    result-left = length( attribute( node = lv_margin
                                     name = `leftInset` ) ).
    result-top = length( attribute( node = lv_margin
                                    name = `topInset` ) ).
    result-right = length( attribute( node = lv_margin
                                      name = `rightInset` ) ).
    result-bottom = length( attribute( node = lv_margin
                                       name = `bottomInset` ) ).

  ENDMETHOD.

  METHOD font_of.

    DATA lv_family TYPE string.

    result-size = 10.
    DATA(lv_font) = child( node = node
                           name = `font` ).
    IF lv_font > 0.
      DATA(lv_size) = points( attribute( node = lv_font
                                         name = `size` ) ).
      IF lv_size > 0.
        result-size = rounded( lv_size ).
      ENDIF.
      DATA(lv_face) = attribute( node = lv_font
                                 name = `typeface` ).
      DATA(lv_low) = to_lower( lv_face ).
      IF lv_low CS `courier` OR lv_low CS `mono` OR lv_low CS `consolas`.
        lv_family = `Courier`.
      ELSEIF lv_low CS `times` OR lv_low CS `georgia` OR lv_low CS `minion` OR lv_low CS `garamond`
          OR lv_low CS `cambria`.
        lv_family = `Times`.
      ELSE.
        lv_family = `Helvetica`.
        IF lv_low IS NOT INITIAL AND NOT ( lv_low CS `arial` OR lv_low CS `helvetica` OR lv_low CS `myriad`
            OR lv_low CS `verdana` OR lv_low CS `tahoma` OR lv_low CS `calibri` OR lv_low CS `segoe`
            OR lv_low CS `sans` OR lv_low = `72` ).
          note( |the font { lv_face } is no standard font: Helvetica stands in| ).
        ENDIF.
      ENDIF.
      DATA(lv_bold) = xsdbool( attribute( node = lv_font
                                          name = `weight` ) = `bold` ).
      DATA(lv_italic) = xsdbool( attribute( node = lv_font
                                            name = `posture` ) = `italic` ).
      CASE lv_family.
        WHEN `Times`.
          IF lv_bold = abap_true AND lv_italic = abap_true.
            result-name = `Times-BoldItalic`.
          ELSEIF lv_bold = abap_true.
            result-name = `Times-Bold`.
          ELSEIF lv_italic = abap_true.
            result-name = `Times-Italic`.
          ELSE.
            result-name = `Times-Roman`.
          ENDIF.
        WHEN OTHERS.
          " plain Helvetica is the font of a form: not named
          IF lv_bold = abap_true AND lv_italic = abap_true.
            result-name = |{ lv_family }-BoldOblique|.
          ELSEIF lv_bold = abap_true.
            result-name = |{ lv_family }-Bold|.
          ELSEIF lv_italic = abap_true.
            result-name = |{ lv_family }-Oblique|.
          ELSEIF lv_family <> `Helvetica`.
            result-name = lv_family.
          ENDIF.
      ENDCASE.
      result-color = color( attribute( node = child( node = child( node = lv_font
                                                                   name = `fill` )
                                                     name = `color` )
                                       name = `value` ) ).
      IF result-color = `000000`.
        CLEAR result-color.
      ENDIF.
    ENDIF.

    DATA(lv_para) = child( node = node
                           name = `para` ).
    IF lv_para > 0.
      CASE attribute( node = lv_para
                      name = `hAlign` ).
        WHEN `center`.
          result-align = `C`.
        WHEN `right`.
          result-align = `R`.
        WHEN `justify` OR `justifyAll`.
          result-align = `J`.
      ENDCASE.
      result-valign = attribute( node = lv_para
                                 name = `vAlign` ).
    ENDIF.

  ENDMETHOD.

  METHOD border_of.

    IF node = 0.
      RETURN.
    ENDIF.
    DATA(lv_presence) = attribute( node = node
                                   name = `presence` ).
    IF lv_presence = `hidden` OR lv_presence = `invisible` OR lv_presence = `inactive`.
      RETURN.
    ENDIF.

    " the line around it: there, half a point and black, unless an edge says so
    result-outline = abap_true.
    result-width = 1.
    result-width = result-width / 2.
    DATA(lv_edge) = child( node = node
                           name = `edge` ).
    IF lv_edge > 0.
      lv_presence = attribute( node = lv_edge
                               name = `presence` ).
      IF lv_presence = `hidden` OR lv_presence = `invisible` OR lv_presence = `inactive`.
        result-outline = abap_false.
      ENDIF.
      DATA(lv_thickness) = attribute( node = lv_edge
                                      name = `thickness` ).
      IF lv_thickness IS NOT INITIAL.
        result-width = rounded( points( lv_thickness ) ).
        IF result-width <= 0.
          result-outline = abap_false.
        ENDIF.
      ENDIF.
      result-color = color( attribute( node = child( node = lv_edge
                                                     name = `color` )
                                       name = `value` ) ).
      IF result-color = `000000`.
        CLEAR result-color.
      ENDIF.
    ENDIF.

    DATA(lv_fill) = child( node = node
                           name = `fill` ).
    IF lv_fill > 0.
      lv_presence = attribute( node = lv_fill
                               name = `presence` ).
      IF lv_presence <> `hidden` AND lv_presence <> `invisible` AND lv_presence <> `inactive`.
        result-fill = color( attribute( node = child( node = lv_fill
                                                      name = `color` )
                                        name = `value` ) ).
      ENDIF.
    ENDIF.
    result-radius = length( attribute( node = child( node = node
                                                     name = `corner` )
                                       name = `radius` ) ).
    result-shown = xsdbool( result-outline = abap_true OR result-fill IS NOT INITIAL ).

  ENDMETHOD.

  METHOD bind_of.

    DATA(lv_bind) = child( node = node
                           name = `bind` ).
    DATA(lv_match) = `once`.
    IF lv_bind > 0.
      lv_match = attribute( node = lv_bind
                            name = `match` ).
    ENDIF.
    CASE lv_match.
      WHEN `none`.
        result-none = abap_true.
      WHEN `dataRef`.
        result = path_of( ref  = attribute( node = lv_bind
                                            name = `ref` )
                          base = path ).
      WHEN `global`.
        result-path = to_upper( attribute( node = node
                                           name = `name` ) ).
        result-bound = xsdbool( result-path IS NOT INITIAL ).
    ENDCASE.

  ENDMETHOD.

  METHOD path_of.

    DATA lt_part  TYPE string_table.
    DATA lv_part  TYPE string.
    DATA lv_ref   TYPE string.
    DATA lv_row   TYPE string.
    DATA lv_count TYPE i.

    lv_ref = condense( ref ).
    result-path = base.
    IF strlen( lv_ref ) >= 8 AND substring( val = lv_ref
                                            len = 8 ) = `$record.`.
      " from the top of the data
      lv_ref = substring( val = lv_ref
                          off = 8 ).
      CLEAR result-path.
    ELSEIF strlen( lv_ref ) >= 2 AND substring( val = lv_ref
                                                len = 2 ) = `$.`.
      lv_ref = substring( val = lv_ref
                          off = 2 ).
    ELSEIF lv_ref = `$` OR lv_ref = `$record`.
      CLEAR lv_ref.
    ENDIF.

    SPLIT lv_ref AT `.` INTO TABLE lt_part.
    LOOP AT lt_part INTO lv_part.
      DATA(lv_bracket) = find( val = lv_part
                               sub = `[` ).
      IF lv_bracket >= 0.
        IF find( val = lv_part
                 sub = `[*]` ) >= 0.
          result-repeat = abap_true.
        ENDIF.
        lv_part = substring( val = lv_part
                             len = lv_bracket ).
      ENDIF.
      lv_part = to_upper( condense( lv_part ) ).
      IF lv_part IS INITIAL.
        CONTINUE.
      ENDIF.
      lv_count = lv_count + 1.
      lv_row = lv_part.
      IF result-path IS INITIAL.
        result-path = lv_part.
      ELSE.
        result-path = |{ result-path }-{ lv_part }|.
      ENDIF.
    ENDLOOP.

    " the rows of a table of an interface are its DATA nodes: T_ITEMS.DATA[*]
    " is the table T_ITEMS
    IF result-repeat = abap_true AND lv_row = `DATA` AND strlen( result-path ) > 5.
      result-path = substring( val = result-path
                               len = strlen( result-path ) - 5 ).
    ENDIF.
    result-bound = xsdbool( result-path IS NOT INITIAL ).

  ENDMETHOD.

  METHOD placeholder.

    DATA(ls_bind) = bind_of( node = node
                             path = context-path ).
    IF ls_bind-none = abap_true.
      RETURN.
    ENDIF.
    IF ls_bind-bound = abap_false.
      " bound by its name
      DATA(lv_name) = attribute( node = node
                                 name = `name` ).
      IF lv_name IS INITIAL.
        RETURN.
      ENDIF.
      ls_bind = path_of( ref  = |$.{ lv_name }|
                         base = context-path ).
    ENDIF.
    IF ls_bind-path IS INITIAL.
      RETURN.
    ENDIF.
    field_add( path    = ls_bind-path
               kind    = zabaputil_cl_util_pdf_form=>cs_field_kind-value
               context = context ).
    result = |\{{ ls_bind-path }{ format_of( node ) }\}|.

  ENDMETHOD.

  METHOD format_of.

    DATA(lv_ui) = first_element( child( node = node
                                        name = `ui` ) ).
    IF lv_ui = 0.
      RETURN.
    ENDIF.
    DATA(lv_value) = first_element( child( node = node
                                           name = `value` ) ).
    DATA(lv_kind) = ``.
    IF lv_value > 0.
      lv_kind = mt_node[ lv_value ]-name.
    ENDIF.

    CASE mt_node[ lv_ui ]-name.
      WHEN `dateTimeEdit`.
        CASE lv_kind.
          WHEN `date`.
            result = `:date`.
          WHEN `time`.
            result = `:time`.
          WHEN `dateTime`.
            RETURN.
          WHEN OTHERS.
            " by the picture of its binding or its format
            DATA(lv_picture) = text_of( child( node = child( node = node
                                                             name = `bind` )
                                               name = `picture` ) ).
            IF lv_picture IS INITIAL.
              lv_picture = text_of( child( node = child( node = node
                                                         name = `format` )
                                           name = `picture` ) ).
            ENDIF.
            IF strlen( lv_picture ) >= 4 AND substring( val = lv_picture
                                                        len = 4 ) = `time`.
              result = `:time`.
            ELSE.
              result = `:date`.
            ENDIF.
        ENDCASE.
      WHEN `numericEdit`.
        CASE lv_kind.
          WHEN `integer`.
            result = `:number:0`.
          WHEN `decimal`.
            DATA(lv_digits) = attribute( node = lv_value
                                         name = `fracDigits` ).
            IF lv_digits IS INITIAL OR lv_digits CN `0123456789`.
              lv_digits = `2`.
            ENDIF.
            result = |:number:{ lv_digits }|.
          WHEN OTHERS.
            result = `:number`.
        ENDCASE.
    ENDCASE.

  ENDMETHOD.

  METHOD rich.

    mv_markup = abap_false.
    ms_rich = context.
    mv_rich_name = name.
    DATA(lv_text) = rich_node( node ).

    " without the line ends around it
    DATA(lv_feed) = |\n|.
    WHILE strlen( lv_text ) > 0 AND substring( val = lv_text
                                               len = 1 ) = lv_feed.
      lv_text = substring( val = lv_text
                           off = 1 ).
    ENDWHILE.
    WHILE strlen( lv_text ) > 0 AND substring( val = lv_text
                                               off = strlen( lv_text ) - 1 ) = lv_feed.
      lv_text = substring( val = lv_text
                           len = strlen( lv_text ) - 1 ).
    ENDWHILE.

    IF mv_markup = abap_false.
      " no markup: a < is a <
      lv_text = replace( val  = lv_text
                         sub  = `<lt>`
                         with = `<`
                         occ  = 0 ).
    ENDIF.
    result-text = lv_text.
    result-markup = mv_markup.

  ENDMETHOD.

  METHOD rich_node.

    DATA(lv_feed) = |\n|.
    DATA(lv_index) = node + 1.
    DATA(lv_last) = mt_node[ node ]-last.
    WHILE lv_index <= lv_last.
      CASE mt_node[ lv_index ]-name.
        WHEN `#text`.
          " a < of the text opens no tag of the markup
          result = result && replace( val  = blanks( printable( val  = mt_node[ lv_index ]-text
                                                                name = mv_rich_name ) )
                                      sub  = `<`
                                      with = `<lt>`
                                      occ  = 0 ).
        WHEN `br`.
          result = result && lv_feed.
        WHEN `p` OR `div`.
          " a paragraph starts a line
          IF result IS NOT INITIAL AND substring( val = result
                                                  off = strlen( result ) - 1 ) <> lv_feed.
            result = result && lv_feed.
          ENDIF.
          result = result && styled( lv_index ) && lv_feed.
        WHEN `body` OR `html`.
          result = result && rich_node( lv_index ).
        WHEN OTHERS.
          result = result && styled( lv_index ).
      ENDCASE.
      lv_index = mt_node[ lv_index ]-last + 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD styled.

    DATA lv_open  TYPE string.
    DATA lv_close TYPE string.

    " a field the text embeds: its placeholder
    DATA(lv_embed) = attribute( node = node
                                name = `xfa:embed` ).
    IF lv_embed IS NOT INITIAL.
      IF substring( val = lv_embed
                    len = 1 ) = `#`.
        DATA(lv_id) = substring( val = lv_embed
                                 off = 1 ).
        IF line_exists( mt_id[ id = lv_id ] ).
          result = placeholder( node    = mt_id[ id = lv_id ]-node
                                context = ms_rich ).
        ENDIF.
      ELSE.
        " named by its path in the data
        DATA(ls_bind) = path_of( ref  = lv_embed
                                 base = ms_rich-path ).
        IF ls_bind-path IS NOT INITIAL.
          field_add( path    = ls_bind-path
                     kind    = zabaputil_cl_util_pdf_form=>cs_field_kind-value
                     context = ms_rich ).
          result = |\{{ ls_bind-path }\}|.
        ENDIF.
      ENDIF.
      RETURN.
    ENDIF.

    DATA(lv_name) = mt_node[ node ]-name.
    DATA(lv_style) = to_lower( attribute( node = node
                                          name = `style` ) ).

    " blanks that are meant: as they are
    IF style_value( style = lv_style
                    name  = `xfa-spacerun` ) = `yes`.
      result = replace( val  = text_of( node )
                        sub  = zabaputil_cl_util_pdf_font_std=>char( 160 )
                        with = ` `
                        occ  = 0 ).
      RETURN.
    ENDIF.

    DATA(lv_inner) = rich_node( node ).
    IF lv_inner IS INITIAL.
      RETURN.
    ENDIF.

    DATA(lv_weight) = style_value( style = lv_style
                                   name  = `font-weight` ).
    IF lv_name = `b` OR lv_name = `strong` OR lv_weight = `bold` OR lv_weight = `700`.
      lv_open = lv_open && `<b>`.
      lv_close = `</b>` && lv_close.
    ENDIF.
    IF lv_name = `i` OR lv_name = `em` OR style_value( style = lv_style
                                                        name  = `font-style` ) = `italic`.
      lv_open = lv_open && `<i>`.
      lv_close = `</i>` && lv_close.
    ENDIF.
    IF lv_name = `u` OR style_value( style = lv_style
                                     name  = `text-decoration` ) CS `underline`.
      lv_open = lv_open && `<u>`.
      lv_close = `</u>` && lv_close.
    ENDIF.
    DATA(lv_color) = to_upper( style_value( style = lv_style
                                            name  = `color` ) ).
    IF strlen( lv_color ) = 7 AND substring( val = lv_color
                                             len = 1 ) = `#` AND lv_color <> `#000000`.
      lv_color = substring( val = lv_color
                            off = 1 ).
      IF lv_color CO `0123456789ABCDEF`.
        lv_open = |{ lv_open }<color={ lv_color }>|.
        lv_close = `</color>` && lv_close.
      ENDIF.
    ENDIF.
    IF lv_open IS NOT INITIAL.
      mv_markup = abap_true.
    ENDIF.
    result = lv_open && lv_inner && lv_close.

  ENDMETHOD.

  METHOD style_value.

    DATA lt_part TYPE string_table.
    DATA lv_part TYPE string.

    IF style IS INITIAL.
      RETURN.
    ENDIF.
    SPLIT style AT `;` INTO TABLE lt_part.
    LOOP AT lt_part INTO lv_part.
      DATA(lv_colon) = find( val = lv_part
                             sub = `:` ).
      IF lv_colon < 0.
        CONTINUE.
      ENDIF.
      IF condense( substring( val = lv_part
                              len = lv_colon ) ) = name.
        result = condense( substring( val = lv_part
                                      off = lv_colon + 1 ) ).
        RETURN.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD blanks.

    result = replace( val  = val
                      sub  = |\n|
                      with = ` `
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = |\r|
                      with = ` `
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = |\t|
                      with = ` `
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = zabaputil_cl_util_pdf_font_std=>char( 160 )
                      with = ` `
                      occ  = 0 ).
    WHILE find( val = result
                sub = `  ` ) >= 0.
      result = replace( val  = result
                        sub  = `  `
                        with = ` `
                        occ  = 0 ).
    ENDWHILE.

  ENDMETHOD.

  METHOD note.

    IF NOT line_exists( mt_note[ table_line = val ] ).
      INSERT val INTO TABLE mt_note.
    ENDIF.

  ENDMETHOD.

  METHOD field_add.

    DATA ls_field TYPE zabaputil_cl_util_pdf_form=>ty_s_field.

    IF path IS INITIAL.
      RETURN.
    ENDIF.
    ls_field-path = path.
    ls_field-kind = kind.
    " inside a row a value is a column of its table
    IF context-source IS NOT INITIAL AND kind <> zabaputil_cl_util_pdf_form=>cs_field_kind-table.
      ls_field-kind = zabaputil_cl_util_pdf_form=>cs_field_kind-column.
      ls_field-parent = context-source.
    ENDIF.
    IF NOT line_exists( mt_field[ path   = ls_field-path
                                  kind   = ls_field-kind
                                  parent = ls_field-parent ] ).
      INSERT ls_field INTO TABLE mt_field.
    ENDIF.

  ENDMETHOD.

  METHOD scripts.

    DATA lt_owner TYPE ty_t_id.
    DATA lv_index TYPE i.
    DATA lv_top   TYPE i.
    DATA lv_name  TYPE string.

    LOOP AT mt_node ASSIGNING FIELD-SYMBOL(<node>).
      lv_index = sy-tabix.
      " what has ended is no owner any more
      lv_top = lines( lt_owner ).
      WHILE lv_top > 0.
        IF lt_owner[ lv_top ]-node >= lv_index.
          EXIT.
        ENDIF.
        DELETE lt_owner INDEX lv_top.
        lv_top = lv_top - 1.
      ENDWHILE.
      CASE <node>-name.
        WHEN `subform` OR `field` OR `draw` OR `exclGroup` OR `area`.
          INSERT VALUE #( id   = attribute( node = lv_index
                                            name = `name` )
                          node = <node>-last ) INTO TABLE lt_owner.
        WHEN `script`.
          lv_name = condense( text_of( lv_index ) ).
          IF lv_name IS NOT INITIAL.
            CLEAR lv_name.
            lv_top = lines( lt_owner ).
            IF lv_top > 0.
              lv_name = lt_owner[ lv_top ]-id.
            ENDIF.
            note( |{ lv_name }: its script is not taken over| ).
          ENDIF.
      ENDCASE.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
