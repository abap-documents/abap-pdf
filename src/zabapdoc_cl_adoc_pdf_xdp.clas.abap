CLASS zabapdoc_cl_adoc_pdf_xdp DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE.

  PUBLIC SECTION.

    " The layout of an Adobe form as a form of this library: what the form
    " builder (transaction SFP, the Forms Service by Adobe) keeps as an XDP
    " file - the XML of the XML Forms Architecture - is read as text and
    " comes back as a form (zabapdoc_cl_adoc_pdf_form=>ty_s_form) that is
    " printed without Adobe Document Services.
    "
    "   DATA(ls_result) = zabapdoc_cl_adoc_pdf_xdp=>convert( lv_xdp ).
    "   DATA(lv_pdf) = zabapdoc_cl_adoc_pdf_form=>render( ls_result-form ).
    "
    " The form is absolute: every element stands where the template has
    " it, and what the template lets flow (a subform that lays out from
    " the top down, a table) is laid out here once with the sizes the
    " template gives.
    "
    " What is read: the size of the page and its content area (the
    " margins); what stands on the master page (on every page); subforms -
    " positioned (from the anchor point the template names), flowing down
    " or across - from the left or from the right -, tables with their
    " rows and cells over several columns;
    " texts, also formatted ones with their lists and the fields they
    " embed; fields with their
    " caption and their binding as placeholders ({KUNNR}, {HEAD-CITY}; a
    " date, a time and a number in the format of the user); rectangles,
    " lines, borders, PNG and JPEG images that are embedded, image fields
    " and barcodes; check boxes and radio buttons (a mark that is printed
    " when the field has the value they are on with), choice lists (the
    " text of the code); a row or a subform that repeats per row of the data
    " as a table or a REPEAT block; a rotation; hidden objects (hidden
    " here too).
    "
    " What is not: scripts (FormCalc, JavaScript) and everything they do,
    " further master pages, images that are linked or of another type,
    " fragments that are in another file, fonts other than the standard
    " ones (Helvetica, Times, Courier stand in), arcs, a repetition inside
    " a repetition. Of what concerns the content, t_note says so - a
    " template is a start for a form, not its copy.

    TYPES:
      BEGIN OF ty_s_result,
        "! the form
        form    TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form,
        "! what the template binds, as the form names it: the values, the
        "! tables and their columns - the attributes a data class of the
        "! form needs
        t_field TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_field,
        "! what the template has and the form has not, a line each
        t_note  TYPE string_table,
        "! with the interface of the form: the attributes of a data class
        "! that have the type the interface gives them
        t_type  TYPE zabapdoc_cl_adoc_pdf_source=>ty_t_typed,
      END OF ty_s_result.

    "! The form of a template, with what it binds and what was left out.
    "! Raises when the text has no template
    "! @parameter val       | the XDP file as text
    "! @parameter context   | the context of the form, as abapGit writes it
    "!                        (.sfpf.xml): what the template binds, and where
    "!                        the interface has it
    "! @parameter interface | the interface of the form, as abapGit writes it
    "!                        (.sfpi.xml): the types of what the form names
    "! @parameter symbols   | the characters of an icon font stay in the
    "!                        texts - a fallback_font of the form that has
    "!                        them prints them; without, they are left out
    CLASS-METHODS convert
      IMPORTING
        val           TYPE clike
        context       TYPE clike OPTIONAL
        interface     TYPE clike OPTIONAL
        symbols       TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE ty_s_result.

    "! The form of a template alone
    "! @parameter val | the XDP file as text
    CLASS-METHODS to_form
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.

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
    TYPES ty_t_node TYPE STANDARD TABLE OF ty_s_node WITH DEFAULT KEY.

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
        "! on every page: the pages it is on - FIRST, FOLLOWING, LAST
        pages      TYPE string,
        hidden     TYPE abap_bool,
        "! a script hides it when this field is empty
        condition  TYPE string,
        "! inside a group of radio buttons: what the group is bound to
        group      TYPE string,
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
        name    TYPE string,
        "! in points
        size    TYPE f,
        color   TYPE string,
        align   TYPE string,
        "! top, middle or bottom
        valign  TYPE string,
        "! the distance of the lines as a multiple of the size; 0 for 1.25
        leading TYPE f,
        "! the space above the text in mm
        above   TYPE f,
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
        "! the length of the dashes in mm; 0 for a solid line
        dash    TYPE f,
        "! the edges that show when not all four do: of T, R, B and L
        sides   TYPE string,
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
    TYPES ty_t_id TYPE STANDARD TABLE OF ty_s_id WITH DEFAULT KEY.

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

    " What the scripts of an object do, as far as a form does it too
    TYPES:
      BEGIN OF ty_s_script,
        "! its value is the number of the page
        page  TYPE abap_bool,
        "! its value is the number of pages
        pages TYPE abap_bool,
        "! it is hidden when a field is empty: $ for itself, or the name
        empty TYPE string,
        "! it is hidden from the start, and the script shows it when filled
        shows TYPE abap_bool,
        "! the script
        node  TYPE i,
      END OF ty_s_script.

    " A node of the context of a form (SFPF): what the template binds
    TYPES:
      BEGIN OF ty_s_data_node,
        id     TYPE string,
        name   TYPE string,
        parent TYPE string,
        "! the field of the interface it shows: IS_HEAD-KUNNR
        field  TYPE string,
        root   TYPE abap_bool,
      END OF ty_s_data_node.
    TYPES ty_t_data_node TYPE STANDARD TABLE OF ty_s_data_node WITH DEFAULT KEY.

    DATA mt_node     TYPE ty_t_node.
    DATA ms_form     TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_form.
    DATA mt_field    TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_field.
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
    "! where the page that is laid out starts on the canvas, and how much
    "! room it has
    DATA mv_page_top  TYPE f.
    DATA mv_page_h    TYPE f.
    DATA mv_breaks    TYPE i.
    "! the scripts the form does without
    TYPES temp13_8ad72c91e7 TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
DATA mt_script    TYPE temp13_8ad72c91e7.
    "! the characters of an icon font stay
    DATA mv_symbols   TYPE abap_bool.

    "! The nodes of the template element of the text
    "! @parameter root | another element than the template
    METHODS parse
      IMPORTING
        val  TYPE clike
        root TYPE string DEFAULT `template`.

    "! Where a tag ends: its `>`, not one inside a value in quotes; -1
    "! when it does not end
    "! @parameter off | where the tag starts
    CLASS-METHODS tag_end
      IMPORTING
        xml           TYPE string
        off           TYPE i
      RETURNING
        VALUE(result) TYPE i.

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

    "! What is hidden takes no room in a flow - what is invisible does
    METHODS takes_no_room
      IMPORTING
        node          TYPE i
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! From the point the x and y of an object are of (anchorType) to its
    "! top left corner, in left and top - turned as the object is
    METHODS anchor
      IMPORTING
        node          TYPE i
      RETURNING
        VALUE(result) TYPE ty_s_inset.

    "! How many columns of its table a cell takes (colSpan)
    "! @parameter column | the column it starts in
    "! @parameter count  | how many the table has; -1 is all that are left
    METHODS span_of
      IMPORTING
        node          TYPE i
        column        TYPE i
        count         TYPE i
      RETURNING
        VALUE(result) TYPE i.

    "! The width of some columns together; 0 when one of them has none
    CLASS-METHODS span_width
      IMPORTING
        widths        TYPE string_table
        column        TYPE i
        span          TYPE i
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
        element TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element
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

    "! The texts of the items of a field: what a choice list shows, or the
    "! values it saves for them
    "! @parameter saved | the values, when the template has them apart
    METHODS items_of
      IMPORTING
        node          TYPE i
        saved         TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE string_table.

    "! The codes of a choice list and their texts for the placeholder of its
    "! field: A=Open;B=Closed. Empty when the codes are the texts
    METHODS choices_of
      IMPORTING
        node          TYPE i
      RETURNING
        VALUE(result) TYPE string.

    "! A text of the template with nothing in it that is a placeholder: a
    "! brace that something closes gets a word joiner behind it
    CLASS-METHODS literal
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! Notes on what refers to another file
    METHODS fragments.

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

    "! A page break at a place of the canvas: what stands there and below
    "! is on the next page
    "! @parameter index | where in the form; behind the others without it
    METHODS page_break
      IMPORTING
        y       TYPE numeric
        context TYPE ty_s_context
        index   TYPE i DEFAULT 0.

    "! What the scripts of an object do that a form does too
    METHODS script_of
      IMPORTING
        node          TYPE i
      RETURNING
        VALUE(result) TYPE ty_s_script.

    "! What one script does: the number of a page, or hiding what is empty
    CLASS-METHODS script_text
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE ty_s_script.

    "! The path of the data a field is bound to; empty for none
    METHODS bound_path
      IMPORTING
        node          TYPE i
        context       TYPE ty_s_context
      RETURNING
        VALUE(result) TYPE string.

    "! A check box: its box, and a mark when its field has the value it is
    "! on with
    METHODS check_box
      IMPORTING
        object TYPE ty_s_object
        box    TYPE ty_s_box
        node   TYPE i
        text   TYPE string.

    "! The dashes of an edge in mm; 0 for a solid one
    METHODS dash_of
      IMPORTING
        node          TYPE i
      RETURNING
        VALUE(result) TYPE f.

    "! The attributes that have a type: what the form names, as the
    "! context of the form finds it in its interface
    METHODS types
      IMPORTING
        context       TYPE clike
        interface     TYPE clike
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_pdf_source=>ty_t_typed.

    "! The nodes of a context that was parsed
    METHODS data_nodes
      RETURNING
        VALUE(result) TYPE ty_t_data_node.

    "! The parameters and the global data of an interface that was parsed
    METHODS parameters
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_pdf_source=>ty_t_typed.

    "! A field of the data the form names
    METHODS field_add
      IMPORTING
        path    TYPE string
        kind    TYPE string
        context TYPE ty_s_context.

    "! The scripts of the template, each as a note
    METHODS scripts.

ENDCLASS.



CLASS zabapdoc_cl_adoc_pdf_xdp IMPLEMENTATION.

  METHOD convert.

    DATA lo_xdp TYPE REF TO zabapdoc_cl_adoc_pdf_xdp.
    CREATE OBJECT lo_xdp TYPE zabapdoc_cl_adoc_pdf_xdp.
    lo_xdp->mv_symbols = symbols.
    lo_xdp->parse( val ).
    lo_xdp->template( ).
    IF interface IS NOT INITIAL.
      result-t_type = lo_xdp->types( context   = context
                                     interface = interface ).
    ENDIF.
    result-form = lo_xdp->ms_form.
    result-t_field = lo_xdp->mt_field.
    result-t_note = lo_xdp->mt_note.

  ENDMETHOD.

  METHOD to_form.

    result = convert( val )-form.

  ENDMETHOD.

  METHOD parse.

    DATA lv_xml   TYPE string.
    TYPES temp15 TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
DATA lt_open  TYPE temp15.
    DATA ls_node  TYPE ty_s_node.
    DATA lv_pos   TYPE i.
    DATA lv_end   TYPE i.
    DATA lv_open  TYPE i.
    DATA lv_close TYPE i.
    DATA lv_tag   TYPE string.
    DATA lv_top   TYPE i.
    DATA lv_blank TYPE i.
    DATA lv_self  TYPE abap_bool.
          DATA lv_ended LIKE LINE OF lt_open.
          FIELD-SYMBOLS <temp13> LIKE LINE OF lt_open.
          DATA temp14 LIKE sy-tabix.
          FIELD-SYMBOLS <temp30> LIKE LINE OF mt_node.
          DATA temp31 LIKE sy-tabix.
      DATA lv_colon TYPE i.
      DATA lv_index TYPE i.
      FIELD-SYMBOLS <temp32> LIKE LINE OF mt_node.
      DATA temp33 LIKE sy-tabix.
          DATA lv_id TYPE string.
            DATA temp34 TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_id.
          DATA lv_embed TYPE string.
            DATA temp1 TYPE string.
      FIELD-SYMBOLS <temp35> LIKE LINE OF mt_node.
      DATA temp36 LIKE sy-tabix.

    lv_xml = val.
    lv_pos = find( val = lv_xml
                   sub = |<{ root }| ).
    " the configuration has an element of that name too (common, template,
    " base) - the template of the form is the one with a subform
    WHILE root = `template` AND lv_pos >= 0.
      lv_end = find( val = lv_xml
                     sub = |</{ root }>|
                     off = lv_pos ).
      lv_open = find( val = lv_xml
                      sub = `<subform`
                      off = lv_pos ).
      IF lv_end < 0 OR ( lv_open >= 0 AND lv_open < lv_end ).
        EXIT.
      ENDIF.
      lv_open = find( val = lv_xml
                      sub = |<{ root }|
                      off = lv_end ).
      IF lv_open < 0.
        EXIT.
      ENDIF.
      lv_pos = lv_open.
    ENDWHILE.
    IF lv_pos < 0.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
        EXPORTING
          val = |XDP: the text has no { root } element - it is no Adobe form|.
    ENDIF.
    lv_end = find( val = lv_xml
                   sub = |</{ root }>|
                   off = lv_pos ).
    IF lv_end < 0.
      lv_end = strlen( lv_xml ).
    ELSE.
      lv_end = lv_end + strlen( root ) + 3.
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

      lv_close = tag_end( xml = lv_xml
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
          temp14 = sy-tabix.
          READ TABLE lt_open INDEX lv_top ASSIGNING <temp13>.
          sy-tabix = temp14.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          lv_ended = <temp13>.
          temp31 = sy-tabix.
          READ TABLE mt_node INDEX lv_ended ASSIGNING <temp30>.
          sy-tabix = temp31.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          <temp30>-last = lines( mt_node ).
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
      lv_colon = find( val = ls_node-name
                             sub = `:` ).
      IF lv_colon >= 0.
        ls_node-name = substring( val = ls_node-name
                                  off = lv_colon + 1 ).
      ENDIF.
      INSERT ls_node INTO TABLE mt_node.
      lv_index = lines( mt_node ).
      temp33 = sy-tabix.
      READ TABLE mt_node INDEX lv_index ASSIGNING <temp32>.
      sy-tabix = temp33.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      <temp32>-last = lv_index.
      IF lv_self = abap_false.
        INSERT lv_index INTO TABLE lt_open.
      ENDIF.

      " a field with an id may be embedded in a text; a span that embeds
      " one names it
      CASE ls_node-name.
        WHEN `field`.
          lv_id = attribute( node = lv_index
                                   name = `id` ).
          IF lv_id IS NOT INITIAL.
            CLEAR temp34.
            temp34-id = lv_id.
            temp34-node = lv_index.
            INSERT temp34 INTO TABLE mt_id.
          ENDIF.
        WHEN `span`.
          lv_embed = attribute( node = lv_index
                                      name = `xfa:embed` ).
          IF strlen( lv_embed ) > 1 AND substring( val = lv_embed
                                                   len = 1 ) = `#`.
            temp1 = substring( val = lv_embed off = 1 ).
            INSERT temp1 INTO TABLE mt_floating.
          ENDIF.
      ENDCASE.

    ENDWHILE.

    " what was never closed ends with the text
    LOOP AT lt_open INTO lv_top.
      temp36 = sy-tabix.
      READ TABLE mt_node INDEX lv_top ASSIGNING <temp35>.
      sy-tabix = temp36.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      <temp35>-last = lines( mt_node ).
    ENDLOOP.

  ENDMETHOD.

  METHOD tag_end.

    DATA lv_at     TYPE i.
    DATA lv_double TYPE i.
    DATA lv_single TYPE i.
    DATA lv_quote  TYPE string.
    DATA lv_first LIKE result.

    result = find( val = xml
                   sub = `>`
                   off = off ).
    lv_first = result.
    lv_at = off.
    WHILE result >= 0.
      " the first quote in front of it opens a value: on to where that ends
      lv_double = find( val = xml
                        sub = `"`
                        off = lv_at
                        len = result - lv_at ).
      lv_single = find( val = xml
                        sub = `'`
                        off = lv_at
                        len = result - lv_at ).
      IF lv_double < 0 AND lv_single < 0.
        RETURN.
      ENDIF.
      lv_quote = `"`.
      lv_at = lv_double.
      IF lv_double < 0 OR ( lv_single >= 0 AND lv_single < lv_double ).
        lv_quote = `'`.
        lv_at = lv_single.
      ENDIF.
      lv_at = find( val = xml
                    sub = lv_quote
                    off = lv_at + 1 ).
      IF lv_at < 0.
        " a quote that is never closed: no XML - the tag as it looks
        result = lv_first.
        RETURN.
      ENDIF.
      lv_at = lv_at + 1.
      IF lv_at >= strlen( xml ).
        result = -1.
      ELSEIF lv_at > result.
        result = find( val = xml
                       sub = `>`
                       off = lv_at ).
      ENDIF.
    ENDWHILE.

  ENDMETHOD.

  METHOD text_node.

    DATA ls_node TYPE ty_s_node.
      DATA lv_plain TYPE string.
    DATA lv_index TYPE i.
    FIELD-SYMBOLS <temp37> LIKE LINE OF mt_node.
    DATA temp38 LIKE sy-tabix.

    " the line ends and the indentation between two elements are no text;
    " blanks alone are - a formatted text has them between two spans
    IF raw = abap_false.
      lv_plain = replace( val  = val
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
    lv_index = lines( mt_node ).
    temp38 = sy-tabix.
    READ TABLE mt_node INDEX lv_index ASSIGNING <temp37>.
    sy-tabix = temp38.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    <temp37>-last = lv_index.

  ENDMETHOD.

  METHOD decode.

    DATA lv_off  TYPE i.
    DATA lv_amp  TYPE i.
    DATA lv_semi TYPE i.
    DATA lv_code TYPE i.
    DATA lv_x    TYPE x LENGTH 4.
    DATA lv_name TYPE string.
    DATA lv_len TYPE i.
              DATA lv_hex TYPE string.
              DATA lv_digits TYPE string.

    IF find( val = val
             sub = `&` ) < 0.
      result = val.
      RETURN.
    ENDIF.

    lv_len = strlen( val ).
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
              lv_hex = to_upper( substring( val = lv_name
                                                  off = 2 ) ).
              IF lv_hex CO `0123456789ABCDEF` AND strlen( lv_hex ) <= 6.
                lv_hex = repeat( val = `0`
                                 occ = 8 - strlen( lv_hex ) ) && lv_hex.
                lv_x = lv_hex.
                lv_code = lv_x.
              ENDIF.
            ELSEIF strlen( lv_name ) > 1 AND substring( val = lv_name
                                                        len = 1 ) = `#`.
              lv_digits = substring( val = lv_name
                                           off = 1 ).
              IF lv_digits CO `0123456789` AND strlen( lv_digits ) <= 7.
                lv_code = lv_digits.
              ENDIF.
            ENDIF.
        ENDCASE.
      ENDIF.
      IF lv_code > 0 AND lv_code <= 1114111.
        result = result && zabapdoc_cl_adoc_pdf_font_std=>char( lv_code ).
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
    DATA lv_attrs TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_node-attrs.
    FIELD-SYMBOLS <temp15> LIKE LINE OF mt_node.
    DATA temp16 LIKE sy-tabix.

    IF node < 1 OR node > lines( mt_node ).
      RETURN.
    ENDIF.
    lv_name = name.
    temp16 = sy-tabix.
    READ TABLE mt_node INDEX node ASSIGNING <temp15>.
    sy-tabix = temp16.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_attrs = <temp15>-attrs.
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
    DATA lv_index TYPE i.
    DATA lv_last TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_node-last.
    FIELD-SYMBOLS <temp17> LIKE LINE OF mt_node.
    DATA temp18 LIKE sy-tabix.
      FIELD-SYMBOLS <temp39> LIKE LINE OF mt_node.
      DATA temp40 LIKE sy-tabix.
      FIELD-SYMBOLS <temp41> LIKE LINE OF mt_node.
      DATA temp42 LIKE sy-tabix.

    IF node < 1 OR node > lines( mt_node ).
      RETURN.
    ENDIF.
    lv_name = name.
    lv_index = node + 1.
    temp18 = sy-tabix.
    READ TABLE mt_node INDEX node ASSIGNING <temp17>.
    sy-tabix = temp18.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_last = <temp17>-last.
    WHILE lv_index <= lv_last.
      temp40 = sy-tabix.
      READ TABLE mt_node INDEX lv_index ASSIGNING <temp39>.
      sy-tabix = temp40.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      IF <temp39>-name = lv_name.
        result = lv_index.
        RETURN.
      ENDIF.
      temp42 = sy-tabix.
      READ TABLE mt_node INDEX lv_index ASSIGNING <temp41>.
      sy-tabix = temp42.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_index = <temp41>-last + 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD first_element.
    DATA lv_index TYPE i.
    DATA lv_last TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_node-last.
    FIELD-SYMBOLS <temp19> LIKE LINE OF mt_node.
    DATA temp20 LIKE sy-tabix.
      FIELD-SYMBOLS <temp43> LIKE LINE OF mt_node.
      DATA temp44 LIKE sy-tabix.
      FIELD-SYMBOLS <temp45> LIKE LINE OF mt_node.
      DATA temp46 LIKE sy-tabix.

    IF node < 1 OR node > lines( mt_node ).
      RETURN.
    ENDIF.
    lv_index = node + 1.
    temp20 = sy-tabix.
    READ TABLE mt_node INDEX node ASSIGNING <temp19>.
    sy-tabix = temp20.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_last = <temp19>-last.
    WHILE lv_index <= lv_last.
      temp44 = sy-tabix.
      READ TABLE mt_node INDEX lv_index ASSIGNING <temp43>.
      sy-tabix = temp44.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      IF <temp43>-name <> `#text`.
        result = lv_index.
        RETURN.
      ENDIF.
      temp46 = sy-tabix.
      READ TABLE mt_node INDEX lv_index ASSIGNING <temp45>.
      sy-tabix = temp46.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_index = <temp45>-last + 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD text_of.
    DATA lv_index LIKE node.
    DATA lv_last TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_node-last.
    FIELD-SYMBOLS <temp21> LIKE LINE OF mt_node.
    DATA temp22 LIKE sy-tabix.
      FIELD-SYMBOLS <temp47> LIKE LINE OF mt_node.
      DATA temp48 LIKE sy-tabix.
        FIELD-SYMBOLS <temp49> LIKE LINE OF mt_node.
        DATA temp50 LIKE sy-tabix.

    IF node < 1 OR node > lines( mt_node ).
      RETURN.
    ENDIF.
    lv_index = node.
    temp22 = sy-tabix.
    READ TABLE mt_node INDEX node ASSIGNING <temp21>.
    sy-tabix = temp22.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_last = <temp21>-last.
    WHILE lv_index <= lv_last.
      temp48 = sy-tabix.
      READ TABLE mt_node INDEX lv_index ASSIGNING <temp47>.
      sy-tabix = temp48.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      IF <temp47>-name = `#text`.
        temp50 = sy-tabix.
        READ TABLE mt_node INDEX lv_index ASSIGNING <temp49>.
        sy-tabix = temp50.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        result = result && <temp49>-text.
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
    DATA lv_len TYPE i.

    lv_text = val.
    lv_text = to_lower( condense( lv_text ) ).
    lv_len = strlen( lv_text ).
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
    DATA lv_digits TYPE string.

    lv_text = val.
    IF lv_text IS INITIAL.
      RETURN.
    ENDIF.
    SPLIT lv_text AT `,` INTO TABLE lt_part.
    IF lines( lt_part ) <> 3.
      RETURN.
    ENDIF.
    lv_digits = `0123456789ABCDEF`.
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

    DATA lv_packed TYPE zabapdoc_cl_adoc_pdf_form=>ty_length.

    lv_packed = val.
    result = lv_packed.

  ENDMETHOD.

  METHOD number_text.

    DATA lv_packed TYPE zabapdoc_cl_adoc_pdf_form=>ty_length.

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
    DATA lv_number  TYPE i.
    DATA lv_once    TYPE abap_bool.
    DATA lv_root TYPE i.
    DATA lv_locale TYPE string.
    DATA lv_area TYPE i.
    DATA lv_content TYPE i.
      DATA lv_medium TYPE i.
        DATA lv_short TYPE f.
        DATA lv_long TYPE f.
    DATA lv_set TYPE i.
      DATA lv_index TYPE i.
        FIELD-SYMBOLS <temp23> LIKE LINE OF mt_node.
        DATA temp24 LIKE sy-tabix.
        FIELD-SYMBOLS <temp51> LIKE LINE OF mt_node.
        DATA temp52 LIKE sy-tabix.
        FIELD-SYMBOLS <temp53> LIKE LINE OF mt_node.
        DATA temp54 LIKE sy-tabix.
        FIELD-SYMBOLS <temp25> LIKE LINE OF mt_node.
        DATA temp26 LIKE sy-tabix.
        FIELD-SYMBOLS <temp55> LIKE LINE OF mt_node.
        DATA temp56 LIKE sy-tabix.
          FIELD-SYMBOLS <temp57> LIKE LINE OF mt_node.
          DATA temp58 LIKE sy-tabix.
        DATA lv_master TYPE string.
        DATA lv_taken LIKE abap_true.
              DATA lv_max TYPE string.
          DATA lv_other TYPE i.
        FIELD-SYMBOLS <temp59> LIKE LINE OF mt_node.
        DATA temp60 LIKE sy-tabix.

    ms_form = zabapdoc_cl_adoc_pdf_form=>new_form( ).
    ms_form-absolute = abap_true.

    lv_root = child( node = 1
                           name = `subform` ).
    IF lv_root = 0.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
        EXPORTING
          val = `XDP: the template has no subform`.
    ENDIF.
    ms_form-name = attribute( node = lv_root
                              name = `name` ).
    lv_locale = attribute( node = lv_root
                                 name = `locale` ).
    IF lv_locale IS NOT INITIAL AND lv_locale <> `ambient`.
      ms_form-language = replace( val  = lv_locale
                                  sub  = `_`
                                  with = `-` ).
    ENDIF.

    " the page: a letter with the content all over it, when nothing says so
    lv_w = '215.9'.
    lv_h = '279.4'.
    lv_area = child( node = child( node = lv_root
                                         name = `pageSet` )
                           name = `pageArea` ).
    lv_content = 0.
    IF lv_area > 0.
      lv_medium = child( node = lv_area
                               name = `medium` ).
      IF lv_medium > 0.
        lv_short = length( attribute( node = lv_medium
                                            name = `short` ) ).
        lv_long = length( attribute( node = lv_medium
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

    " what a master page shows is on every page, or on those it is for
    lv_set = child( node = lv_root
                          name = `pageSet` ).
    IF lv_set > 0.
      lv_index = lv_set + 1.
      DO.
        temp24 = sy-tabix.
        READ TABLE mt_node INDEX lv_set ASSIGNING <temp23>.
        sy-tabix = temp24.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        IF lv_index <= <temp23>-last.
        ELSE.
          EXIT.
        ENDIF.
        temp52 = sy-tabix.
        READ TABLE mt_node INDEX lv_index ASSIGNING <temp51>.
        sy-tabix = temp52.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        IF <temp51>-name = `pageArea`.
          lv_pages = lv_pages + 1.
        ENDIF.
        temp54 = sy-tabix.
        READ TABLE mt_node INDEX lv_index ASSIGNING <temp53>.
        sy-tabix = temp54.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_index = <temp53>-last + 1.
      ENDDO.
      lv_index = lv_set + 1.
      DO.
        temp26 = sy-tabix.
        READ TABLE mt_node INDEX lv_set ASSIGNING <temp25>.
        sy-tabix = temp26.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        IF lv_index <= <temp25>-last.
        ELSE.
          EXIT.
        ENDIF.
        temp56 = sy-tabix.
        READ TABLE mt_node INDEX lv_index ASSIGNING <temp55>.
        sy-tabix = temp56.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        IF <temp55>-name <> `pageArea`.
          temp58 = sy-tabix.
          READ TABLE mt_node INDEX lv_index ASSIGNING <temp57>.
          sy-tabix = temp58.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          lv_index = <temp57>-last + 1.
          CONTINUE.
        ENDIF.
        lv_number = lv_number + 1.
        lv_master = attribute( node = lv_index
                                     name = `name` ).
        CLEAR ls_context.
        ls_context-every_page = abap_true.
        lv_taken = abap_true.
        CASE attribute( node = lv_index
                        name = `pagePosition` ).
          WHEN `first`.
            ls_context-pages = `FIRST`.
          WHEN `rest`.
            ls_context-pages = `FOLLOWING`.
          WHEN `last`.
            ls_context-pages = `LAST`.
          WHEN `only`.
            lv_taken = abap_false.
            note( |{ lv_master }: the master page of a form of one page is not taken over| ).
          WHEN OTHERS.
            " one after the other: a first page that is there once, and
            " the pages that follow it
            IF lv_pages > 1.
              lv_max = attribute( node = child( node = lv_index
                                                      name = `occur` )
                                        name = `max` ).
              IF lv_number = 1.
                IF lv_max IS NOT INITIAL AND number( lv_max ) = 1.
                  ls_context-pages = `FIRST`.
                  lv_once = abap_true.
                ENDIF.
              ELSEIF lv_number = 2 AND lv_once = abap_true.
                ls_context-pages = `FOLLOWING`.
              ELSE.
                lv_taken = abap_false.
                note( |{ lv_master }: a further master page is not taken over - a page break of the template chooses it| ).
              ENDIF.
            ENDIF.
        ENDCASE.
        IF lv_taken = abap_true.
          container( node    = lv_index
                     x       = 0
                     y       = 0
                     width   = lv_w
                     context = ls_context ).
          " the form has one set of margins
          lv_other = child( node = lv_index
                                  name = `contentArea` ).
          IF lv_number > 1 AND lv_other > 0 AND lv_content > 0
              AND ( abs( length( attribute( node = lv_other
                                            name = `y` ) ) - lv_y ) > 1
                 OR abs( length( attribute( node = lv_other
                                            name = `h` ) ) - lv_ch ) > 1 ).
            note( |{ lv_master }: its content area is another one - the form has the margins of the first master page| ).
          ENDIF.
        ENDIF.
        temp60 = sy-tabix.
        READ TABLE mt_node INDEX lv_index ASSIGNING <temp59>.
        sy-tabix = temp60.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_index = <temp59>-last + 1.
      ENDDO.
    ENDIF.

    " the content: laid out down the canvas, a page break where a page is full
    CLEAR ls_context.
    mv_page_top = lv_y.
    mv_page_h = lv_ch.
    lv_height = container( node    = lv_root
                           x       = lv_x
                           y       = lv_y
                           w       = lv_cw
                           width   = lv_cw
                           context = ls_context ).
    IF mv_breaks = 0 AND lv_height > lv_ch + 1.
      note( |the content is { number_text( lv_height ) } mm high and a page has room for { number_text( lv_ch )
            } mm: nothing in it says where a page ends - what stands below is not on the page| ).
    ENDIF.

    fragments( ).
    scripts( ).

  ENDMETHOD.

  METHOD page_format.

    DATA lv_format TYPE string.
    DATA lv_fw     TYPE f.
    DATA lv_fh     TYPE f.

    " A3 A4 A5 LETTER LEGAL, each with its width and height in tenths of a mm
    DATA temp61 TYPE string_table.
    DATA lt_format LIKE temp61.
      DATA lv_name TYPE string.
      DATA lv_width TYPE string.
      DATA lv_height TYPE string.
    CLEAR temp61.
    INSERT `A3 2970 4200` INTO TABLE temp61.
    INSERT `A4 2100 2970` INTO TABLE temp61.
    INSERT `A5 1480 2100` INTO TABLE temp61.
    INSERT `LETTER 2159 2794` INTO TABLE temp61.
    INSERT `LEGAL 2159 3556` INTO TABLE temp61.
    lt_format = temp61.
    LOOP AT lt_format INTO lv_format.
      SPLIT lv_format AT ` ` INTO lv_name lv_width lv_height.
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
    DATA lv_right  TYPE f.

    DATA lv_layout TYPE string.
    DATA ls_inset TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_inset.
    DATA lv_first TYPE i.
      DATA lv_index TYPE i.
      DATA lv_last TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_node-last.
      FIELD-SYMBOLS <temp27> LIKE LINE OF mt_node.
      DATA temp28 LIKE sy-tabix.
        DATA lv_name TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_node-name.
        FIELD-SYMBOLS <temp29> LIKE LINE OF mt_node.
        DATA temp30 LIKE sy-tabix.
          DATA lv_hidden TYPE abap_bool.
              DATA lv_at TYPE i.
              DATA ls_anchor TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_inset.
              DATA lv_dy TYPE f.
        FIELD-SYMBOLS <temp63> LIKE LINE OF mt_node.
        DATA temp64 LIKE sy-tabix.
      DATA lv_min TYPE f.
    DATA ls_border TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_border.
    lv_layout = attribute( node = node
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
    ls_inset = insets( node ).
    lv_room = lv_w - ls_inset-left - ls_inset-right.
    IF lv_room < 0.
      lv_room = 0.
    ENDIF.

    " a border goes behind what the container holds
    lv_first = lines( ms_form-t_element ) + 1.

    IF lv_layout = `table`.
      lv_extent = table( node    = node
                         x       = x + ls_inset-left
                         y       = y + ls_inset-top
                         context = context ).
    ELSE.
      lv_index = node + 1.
      temp28 = sy-tabix.
      READ TABLE mt_node INDEX node ASSIGNING <temp27>.
      sy-tabix = temp28.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_last = <temp27>-last.
      WHILE lv_index <= lv_last.
        temp30 = sy-tabix.
        READ TABLE mt_node INDEX lv_index ASSIGNING <temp29>.
        sy-tabix = temp30.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_name = <temp29>-name.
        IF lv_name = `subform` OR lv_name = `area` OR lv_name = `exclGroup` OR lv_name = `subformSet`
            OR lv_name = `draw` OR lv_name = `field`.
          " what is hidden takes no room in a flow
          lv_hidden = takes_no_room( lv_index ).
          CASE lv_layout.
            WHEN `tb`.
              lv_cx = x + ls_inset-left.
              lv_cy = y + ls_inset-top + lv_cursor.
              lv_at = lines( ms_form-t_element ) + 1.
              lv_child = place( node    = lv_index
                                x       = lv_cx
                                y       = lv_cy
                                width   = lv_room
                                context = context ).
              IF lv_hidden = abap_false.
                " what does not fit the rest of the page and fits a page
                " starts the next one - what is higher broke inside
                IF context-every_page = abap_false AND context-block IS INITIAL AND mv_page_h > 0
                    AND lv_cy + lv_child > mv_page_top + mv_page_h + '0.01' AND lv_cy > mv_page_top + '0.01'
                    AND lv_child <= mv_page_h + '0.01'.
                  page_break( y       = lv_cy
                              context = context
                              index   = lv_at ).
                ENDIF.
                lv_cursor = lv_cursor + lv_child.
              ENDIF.
              lv_extent = lv_cursor.
            WHEN `lr-tb` OR `rl-tb` OR `row` OR `rl-row`.
              lv_cw = length( attribute( node = lv_index
                                         name = `w` ) ).
              IF lv_cw <= 0.
                lv_cw = length( attribute( node = lv_index
                                           name = `minW` ) ).
              ENDIF.
              " across until the room is used up, then the next line
              IF lv_layout <> `row` AND lv_layout <> `rl-row` AND lv_across > 0 AND lv_room > 0 AND lv_across + lv_cw > lv_room + '0.01'.
                lv_cursor = lv_cursor + lv_line.
                lv_across = 0.
                lv_line = 0.
              ENDIF.
              lv_cx = x + ls_inset-left + lv_across.
              IF lv_layout = `rl-tb` OR lv_layout = `rl-row`.
                " from the right edge to the left
                lv_right = lv_room - lv_across - lv_cw.
                IF lv_right > 0.
                  lv_cx = x + ls_inset-left + lv_right.
                ELSE.
                  lv_cx = x + ls_inset-left.
                ENDIF.
              ENDIF.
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
              ls_anchor = anchor( lv_index ).
              lv_dy = length( attribute( node = lv_index
                                               name = `y` ) ) + ls_anchor-top.
              lv_cx = x + ls_inset-left + ls_anchor-left + length( attribute( node = lv_index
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
        temp64 = sy-tabix.
        READ TABLE mt_node INDEX lv_index ASSIGNING <temp63>.
        sy-tabix = temp64.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_index = <temp63>-last + 1.
      ENDWHILE.
    ENDIF.

    result = lv_h.
    IF result <= 0.
      result = lv_extent + ls_inset-top + ls_inset-bottom.
      lv_min = length( attribute( node = node
                                        name = `minH` ) ).
      IF result < lv_min.
        result = lv_min.
      ENDIF.
    ENDIF.

    ls_border = border_of( child( node = node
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

  METHOD takes_no_room.

    DATA lv_presence TYPE string.
    DATA temp4 TYPE xsdboolean.
    lv_presence = attribute( node = node
                                   name = `presence` ).
    temp4 = boolc( lv_presence = `hidden` OR lv_presence = `inactive` ).
    result = temp4.

  ENDMETHOD.

  METHOD anchor.

    DATA lv_w   TYPE f.
    DATA lv_h   TYPE f.
    DATA lv_rad TYPE f.
    DATA lv_cos TYPE f.
    DATA lv_sin TYPE f.

    DATA lv_type TYPE string.
    FIELD-SYMBOLS <temp65> LIKE LINE OF mt_node.
    DATA temp66 LIKE sy-tabix.
    FIELD-SYMBOLS <temp31> LIKE LINE OF mt_node.
    DATA temp32 LIKE sy-tabix.
      DATA ls_inset TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_inset.
      DATA ls_font TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_font.
    lv_type = attribute( node = node
                               name = `anchorType` ).
    IF lv_type IS INITIAL OR lv_type = `topLeft`.
      RETURN.
    ENDIF.

    " the size of the object, as object( ) takes it
    lv_w = length( attribute( node = node
                              name = `w` ) ).
    IF lv_w <= 0.
      lv_w = length( attribute( node = node
                                name = `minW` ) ).
    ENDIF.
    lv_h = length( attribute( node = node
                              name = `h` ) ).
    IF lv_h <= 0.
      lv_h = length( attribute( node = node
                                name = `minH` ) ).
    ENDIF.
    IF lv_h <= 0.
      temp66 = sy-tabix.
      READ TABLE mt_node INDEX node ASSIGNING <temp65>.
      sy-tabix = temp66.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
    ENDIF.
    IF lv_h <= 0 AND NOT ( <temp65>-name = `draw` ).
      temp32 = sy-tabix.
      READ TABLE mt_node INDEX node ASSIGNING <temp31>.
      sy-tabix = temp32.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
    ENDIF.
    IF lv_h <= 0 AND ( <temp65>-name = `draw` OR <temp31>-name = `field` ).
      ls_inset = insets( node ).
      ls_font = font_of( node ).
      lv_h = ls_font-size * 5 / 4 * 254 / 720 + ls_inset-top + ls_inset-bottom + ls_font-above.
    ENDIF.

    " from the point that is named to the top left corner
    IF lv_type CS `Right`.
      result-left = 0 - lv_w.
    ELSEIF lv_type CS `Center`.
      result-left = 0 - lv_w / 2.
    ENDIF.
    IF lv_type CS `bottom`.
      result-top = 0 - lv_h.
    ELSEIF lv_type CS `middle`.
      result-top = 0 - lv_h / 2.
    ENDIF.

    " it is turned around that point
    lv_rad = number( attribute( node = node
                                name = `rotate` ) ).
    IF lv_rad <> 0.
      lv_rad = lv_rad * '3.14159265358979' / 180.
      lv_cos = cos( lv_rad ).
      lv_sin = sin( lv_rad ).
      lv_w = result-left.
      lv_h = result-top.
      result-left = lv_w * lv_cos + lv_h * lv_sin.
      result-top = lv_h * lv_cos - lv_w * lv_sin.
    ENDIF.

  ENDMETHOD.

  METHOD place.

    FIELD-SYMBOLS <temp67> LIKE LINE OF mt_node.
    DATA temp68 LIKE sy-tabix.
    temp68 = sy-tabix.
    READ TABLE mt_node INDEX node ASSIGNING <temp67>.
    sy-tabix = temp68.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    CASE <temp67>-name.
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

  METHOD span_of.

    result = number( attribute( node = node
                                name = `colSpan` ) ).
    IF result < 0.
      result = count - column + 1.
    ENDIF.
    IF result < 1.
      result = 1.
    ELSEIF result > 1000.
      result = 1000.
    ENDIF.

  ENDMETHOD.

  METHOD span_width.

    DATA lv_index LIKE column.
      DATA lv_width TYPE f.
      FIELD-SYMBOLS <temp33> LIKE LINE OF widths.
      DATA temp34 LIKE sy-tabix.
    lv_index = column.
    WHILE lv_index < column + span.
      IF lv_index > lines( widths ).
        CLEAR result.
        RETURN.
      ENDIF.
      temp34 = sy-tabix.
      READ TABLE widths INDEX lv_index ASSIGNING <temp33>.
      sy-tabix = temp34.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_width = length( <temp33> ).
      IF lv_width <= 0.
        CLEAR result.
        RETURN.
      ENDIF.
      result = result + lv_width.
      lv_index = lv_index + 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD repeats.

    DATA lv_occur TYPE i.
    DATA lv_max TYPE string.
    DATA temp5 TYPE xsdboolean.
    lv_occur = child( node = node
                            name = `occur` ).
    IF lv_occur = 0.
      RETURN.
    ENDIF.
    lv_max = attribute( node = lv_occur
                              name = `max` ).
    IF lv_max IS INITIAL.
      RETURN.
    ENDIF.
    temp5 = boolc( number( lv_max ) < 0 OR number( lv_max ) > 1 ).
    result = temp5.

  ENDMETHOD.

  METHOD subform.

    DATA ls_element TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    DATA ls_frame   TYPE ty_s_frame.

    DATA ls_context LIKE context.
    DATA lv_name TYPE string.
    DATA lv_presence TYPE string.
    DATA lv_break TYPE i.
    DATA lv_after LIKE abap_false.
      DATA lv_target TYPE string.
      FIELD-SYMBOLS <temp69> LIKE LINE OF mt_node.
      DATA temp70 LIKE sy-tabix.
      DATA temp6 TYPE xsdboolean.
    DATA lv_breaks TYPE abap_bool.
    DATA temp7 TYPE xsdboolean.
    FIELD-SYMBOLS <temp71> LIKE LINE OF mt_node.
    DATA temp72 LIKE sy-tabix.
    FIELD-SYMBOLS <temp73> LIKE LINE OF mt_node.
    DATA temp74 LIKE sy-tabix.
    DATA ls_bind TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_bind.
    DATA lv_repeat LIKE ls_bind-repeat.
        DATA lv_count TYPE i.
        DATA lv_unique LIKE ls_element-name.
          DATA temp35 LIKE sy-subrc.
          DATA temp36 LIKE sy-subrc.
          DATA temp37 LIKE sy-tabix.
        DATA lv_at TYPE i.
        FIELD-SYMBOLS <temp75> LIKE LINE OF ms_form-t_element.
        DATA temp76 LIKE sy-tabix.
    DATA ls_script TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_script.
      DATA lv_index TYPE i.
        FIELD-SYMBOLS <temp38> LIKE LINE OF mt_node.
        DATA temp39 LIKE sy-tabix.
        FIELD-SYMBOLS <temp77> LIKE LINE OF mt_node.
        DATA temp78 LIKE sy-tabix.
          DATA lv_condition TYPE string.
    ls_context = context.
    lv_name = attribute( node = node
                               name = `name` ).
    lv_presence = attribute( node = node
                                   name = `presence` ).
    IF lv_presence = `hidden` OR lv_presence = `invisible` OR lv_presence = `inactive`.
      ls_context-hidden = abap_true.
    ENDIF.

    " where the template starts a page, the form goes on
    lv_break = child( node = node
                            name = `breakBefore` ).
    IF lv_break = 0.
      lv_break = child( node = node
                        name = `breakAfter` ).
    ENDIF.
    lv_after = abap_false.
    IF lv_break > 0.
      lv_target = attribute( node = lv_break
                                   name = `targetType` ).
      temp70 = sy-tabix.
      READ TABLE mt_node INDEX lv_break ASSIGNING <temp69>.
      sy-tabix = temp70.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      temp6 = boolc( <temp69>-name = `breakAfter` ).
      lv_after = temp6.
    ELSE.
      lv_break = child( node = node
                        name = `break` ).
      IF lv_break > 0.
        lv_target = attribute( node = lv_break
                               name = `before` ).
        IF lv_target IS INITIAL OR lv_target = `auto`.
          lv_target = attribute( node = lv_break
                                 name = `after` ).
          lv_after = abap_true.
        ENDIF.
      ENDIF.
    ENDIF.
    temp7 = boolc( lv_target = `pageArea` OR lv_target = `contentArea` OR lv_target = `pageEven`
OR lv_target = `pageOdd` ).
    lv_breaks = temp7.
    IF lv_breaks = abap_true AND ( ls_context-every_page = abap_true OR ls_context-block IS NOT INITIAL ).
      note( |{ lv_name }: its page break is not taken over| ).
      lv_breaks = abap_false.
    ENDIF.
    " a new page, unless the subform is at the top of one
    IF lv_breaks = abap_true AND lv_after = abap_false AND y > mv_page_top + '0.01'.
      page_break( y       = y
                  context = ls_context ).
    ENDIF.
    temp72 = sy-tabix.
    READ TABLE mt_node INDEX node ASSIGNING <temp71>.
    sy-tabix = temp72.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    IF <temp71>-name = `subformSet`.
      note( |{ lv_name }: a set of subforms - they are taken over one below the other| ).
    ENDIF.

    " a group of radio buttons is a field: its value names the one that is on
    CLEAR ls_context-group.
    temp74 = sy-tabix.
    READ TABLE mt_node INDEX node ASSIGNING <temp73>.
    sy-tabix = temp74.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    IF <temp73>-name = `exclGroup`.
      ls_context-group = bound_path( node    = node
                                     context = ls_context ).
      IF ls_context-group IS NOT INITIAL.
        result = container( node    = node
                            x       = x
                            y       = y
                            w       = w
                            h       = h
                            width   = width
                            context = ls_context ).
        RETURN.
      ENDIF.
    ENDIF.

    ls_bind = bind_of( node = node
                             path = ls_context-path ).
    lv_repeat = ls_bind-repeat.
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
        ls_element-type = zabapdoc_cl_adoc_pdf_form=>cs_type-repeat.
        ls_element-name = lv_name.
        IF ls_element-name IS INITIAL.
          ls_element-name = `BLOCK`.
        ENDIF.
        lv_count = 1.
        lv_unique = ls_element-name.
        DO.
          temp36 = sy-subrc.
          temp37 = sy-tabix.
          READ TABLE ms_form-t_element WITH KEY type = zabapdoc_cl_adoc_pdf_form=>cs_type-repeat name = lv_unique TRANSPORTING NO FIELDS.
          temp35 = sy-subrc.
          sy-subrc = temp36.
          sy-tabix = temp37.
          IF temp35 = 0.
          ELSE.
            EXIT.
          ENDIF.
          lv_count = lv_count + 1.
          lv_unique = |{ ls_element-name }_{ lv_count }|.
        ENDDO.
        ls_element-name = lv_unique.
        ls_element-source = ls_bind-path.
        ls_frame-x = x.
        ls_frame-y = y.
        ls_frame-context = ls_context.
        add( element = ls_element
             frame   = ls_frame
             dx      = 0
             dy      = 0 ).
        lv_at = lines( ms_form-t_element ).
        field_add( path    = ls_bind-path
                   kind    = zabapdoc_cl_adoc_pdf_form=>cs_field_kind-table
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
        temp76 = sy-tabix.
        READ TABLE ms_form-t_element INDEX lv_at ASSIGNING <temp75>.
        sy-tabix = temp76.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        <temp75>-h = result.
        IF lv_breaks = abap_true.
          note( |{ lv_name }: its page break is not taken over| ).
        ENDIF.
        RETURN.
      ENDIF.
    ELSEIF ls_bind-bound = abap_true.
      ls_context-path = ls_bind-path.
    ENDIF.

    " a script that hides the subform when a field of it is empty: a condition
    ls_script = script_of( node ).
    IF ls_script-empty IS NOT INITIAL AND ls_script-empty <> `$`
        AND ( ls_script-shows = abap_false OR ls_context-hidden = abap_true ).
      lv_index = node + 1.
      DO.
        temp39 = sy-tabix.
        READ TABLE mt_node INDEX node ASSIGNING <temp38>.
        sy-tabix = temp39.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        IF lv_index <= <temp38>-last.
        ELSE.
          EXIT.
        ENDIF.
        temp78 = sy-tabix.
        READ TABLE mt_node INDEX lv_index ASSIGNING <temp77>.
        sy-tabix = temp78.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        IF <temp77>-name = `field` AND to_lower( attribute( node = lv_index
                                                                       name = `name` ) ) = ls_script-empty.
          lv_condition = bound_path( node    = lv_index
                                           context = ls_context ).
          EXIT.
        ENDIF.
        lv_index = lv_index + 1.
      ENDDO.
      IF lv_condition IS NOT INITIAL.
        ls_context-condition = lv_condition.
        IF ls_script-shows = abap_true.
          ls_context-hidden = context-hidden.
        ENDIF.
        INSERT ls_script-node INTO TABLE mt_script.
      ENDIF.
    ENDIF.

    result = container( node    = node
                        x       = x
                        y       = y
                        w       = w
                        h       = h
                        width   = width
                        context = ls_context ).
    IF lv_breaks = abap_true AND lv_after = abap_true.
      page_break( y       = y + result
                  context = ls_context ).
    ENDIF.

  ENDMETHOD.

  METHOD row_height.
    DATA lv_index TYPE i.
    DATA lv_last TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_node-last.
    FIELD-SYMBOLS <temp40> LIKE LINE OF mt_node.
    DATA temp41 LIKE sy-tabix.
      DATA lv_name TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_node-name.
      FIELD-SYMBOLS <temp42> LIKE LINE OF mt_node.
      DATA temp43 LIKE sy-tabix.
        DATA lv_h TYPE f.
      FIELD-SYMBOLS <temp79> LIKE LINE OF mt_node.
      DATA temp80 LIKE sy-tabix.

    result = length( attribute( node = node
                                name = `h` ) ).
    IF result > 0.
      RETURN.
    ENDIF.
    result = length( attribute( node = node
                                name = `minH` ) ).
    lv_index = node + 1.
    temp41 = sy-tabix.
    READ TABLE mt_node INDEX node ASSIGNING <temp40>.
    sy-tabix = temp41.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_last = <temp40>-last.
    WHILE lv_index <= lv_last.
      temp43 = sy-tabix.
      READ TABLE mt_node INDEX lv_index ASSIGNING <temp42>.
      sy-tabix = temp43.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_name = <temp42>-name.
      IF lv_name = `draw` OR lv_name = `field` OR lv_name = `subform`.
        lv_h = length( attribute( node = lv_index
                                        name = `h` ) ).
        IF lv_h <= 0.
          lv_h = length( attribute( node = lv_index
                                    name = `minH` ) ).
        ENDIF.
        IF lv_h > result.
          result = lv_h.
        ENDIF.
      ENDIF.
      temp80 = sy-tabix.
      READ TABLE mt_node INDEX lv_index ASSIGNING <temp79>.
      sy-tabix = temp80.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_index = <temp79>-last + 1.
    ENDWHILE.
    IF result <= 0.
      " a line of text
      result = 6.
    ENDIF.

  ENDMETHOD.

  METHOD table.

    DATA lt_width  TYPE string_table.
    TYPES temp16 TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
DATA lt_row    TYPE temp16.
    DATA lv_row    TYPE i.
    DATA lv_cursor TYPE f.
    DATA lv_across TYPE f.
    DATA lv_total  TYPE f.
    DATA lv_x      TYPE f.
    DATA lv_w      TYPE f.
    DATA lv_h      TYPE f.
    DATA lv_cell   TYPE i.
    DATA lv_header TYPE i.
    DATA lv_static TYPE abap_bool.

    DATA lv_name TYPE string.
    DATA lv_widths TYPE string.
    DATA lv_index TYPE i.
    DATA lv_last TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_node-last.
    FIELD-SYMBOLS <temp44> LIKE LINE OF mt_node.
    DATA temp45 LIKE sy-tabix.
      FIELD-SYMBOLS <temp81> LIKE LINE OF mt_node.
      DATA temp82 LIKE sy-tabix.
      FIELD-SYMBOLS <temp83> LIKE LINE OF mt_node.
      DATA temp84 LIKE sy-tabix.
      DATA lv_tabix LIKE sy-tabix.
      DATA lv_hidden TYPE abap_bool.
      DATA ls_context LIKE context.
      DATA ls_bind TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_bind.
      DATA lv_repeat LIKE ls_bind-repeat.
          DATA lv_row_name TYPE string.
          FIELD-SYMBOLS <temp85> LIKE LINE OF lt_row.
          DATA temp86 LIKE sy-tabix.
        DATA lv_next LIKE LINE OF lt_row.
        FIELD-SYMBOLS <temp46> LIKE LINE OF lt_row.
        DATA temp47 LIKE sy-tabix.
        DATA ls_next TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_bind.
            FIELD-SYMBOLS <temp48> LIKE LINE OF mt_node.
            DATA temp49 LIKE sy-tabix.
            FIELD-SYMBOLS <temp87> LIKE LINE OF mt_node.
            DATA temp88 LIKE sy-tabix.
        FIELD-SYMBOLS <temp50> LIKE LINE OF mt_node.
        DATA temp51 LIKE sy-tabix.
        DATA lv_kind TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_node-name.
        FIELD-SYMBOLS <temp52> LIKE LINE OF mt_node.
        DATA temp53 LIKE sy-tabix.
          DATA lv_span TYPE i.
        FIELD-SYMBOLS <temp89> LIKE LINE OF mt_node.
        DATA temp90 LIKE sy-tabix.
    lv_name = attribute( node = node
                               name = `name` ).
    lv_widths = condense( attribute( node = node
                                           name = `columnWidths` ) ).
    IF lv_widths IS NOT INITIAL.
      SPLIT lv_widths AT ` ` INTO TABLE lt_width.
    ENDIF.

    " the rows, in their order
    lv_index = node + 1.
    temp45 = sy-tabix.
    READ TABLE mt_node INDEX node ASSIGNING <temp44>.
    sy-tabix = temp45.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_last = <temp44>-last.
    WHILE lv_index <= lv_last.
      temp82 = sy-tabix.
      READ TABLE mt_node INDEX lv_index ASSIGNING <temp81>.
      sy-tabix = temp82.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      IF <temp81>-name = `subform`.
        INSERT lv_index INTO TABLE lt_row.
      ENDIF.
      temp84 = sy-tabix.
      READ TABLE mt_node INDEX lv_index ASSIGNING <temp83>.
      sy-tabix = temp84.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_index = <temp83>-last + 1.
    ENDWHILE.

    LOOP AT lt_row INTO lv_row.
      lv_tabix = sy-tabix.
      lv_hidden = takes_no_room( lv_row ).
      ls_context = context.
      ls_bind = bind_of( node = lv_row
                               path = context-path ).
      lv_repeat = ls_bind-repeat.
      IF lv_repeat = abap_false AND ls_bind-none = abap_false AND repeats( lv_row ) = abap_true.
        lv_repeat = abap_true.
        IF ls_bind-bound = abap_false.
          lv_row_name = attribute( node = lv_row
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
          temp86 = sy-tabix.
          READ TABLE lt_row INDEX lv_tabix - 1 ASSIGNING <temp85>.
          sy-tabix = temp86.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          lv_header = <temp85>.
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
        temp47 = sy-tabix.
        READ TABLE lt_row INDEX lv_tabix + 1 ASSIGNING <temp46>.
        sy-tabix = temp47.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_next = <temp46>.
        ls_next = bind_of( node = lv_next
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
      " a row that runs from the right to the left starts at the right edge
      " of the table
      lv_total = 0.
      IF attribute( node = lv_row
                    name = `layout` ) = `rl-row`.
        lv_total = span_width( widths = lt_width
                               column = 1
                               span   = lines( lt_width ) ).
        IF lv_total <= 0.
          lv_index = lv_row + 1.
          DO.
            temp49 = sy-tabix.
            READ TABLE mt_node INDEX lv_row ASSIGNING <temp48>.
            sy-tabix = temp49.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            IF lv_index <= <temp48>-last.
            ELSE.
              EXIT.
            ENDIF.
            lv_total = lv_total + length( attribute( node = lv_index
                                                     name = `w` ) ).
            temp88 = sy-tabix.
            READ TABLE mt_node INDEX lv_index ASSIGNING <temp87>.
            sy-tabix = temp88.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            lv_index = <temp87>-last + 1.
          ENDDO.
        ENDIF.
      ENDIF.
      lv_across = 0.
      lv_cell = 1.
      lv_index = lv_row + 1.
      DO.
        temp51 = sy-tabix.
        READ TABLE mt_node INDEX lv_row ASSIGNING <temp50>.
        sy-tabix = temp51.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        IF lv_index <= <temp50>-last.
        ELSE.
          EXIT.
        ENDIF.
        temp53 = sy-tabix.
        READ TABLE mt_node INDEX lv_index ASSIGNING <temp52>.
        sy-tabix = temp53.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_kind = <temp52>-name.
        IF lv_kind = `draw` OR lv_kind = `field` OR lv_kind = `subform`.
          lv_span = span_of( node   = lv_index
                                   column = lv_cell
                                   count  = lines( lt_width ) ).
          lv_w = span_width( widths = lt_width
                             column = lv_cell
                             span   = lv_span ).
          lv_cell = lv_cell + lv_span.
          IF lv_w <= 0.
            lv_w = length( attribute( node = lv_index
                                      name = `w` ) ).
          ENDIF.
          lv_x = x + lv_across.
          IF lv_total > 0.
            lv_x = x + lv_total - lv_across - lv_w.
          ENDIF.
          place( node    = lv_index
                 x       = lv_x
                 y       = y + lv_cursor
                 w       = lv_w
                 h       = lv_h
                 context = ls_context ).
          lv_across = lv_across + lv_w.
        ENDIF.
        temp90 = sy-tabix.
        READ TABLE mt_node INDEX lv_index ASSIGNING <temp89>.
        sy-tabix = temp90.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_index = <temp89>-last + 1.
      ENDDO.
      IF lv_hidden = abap_false.
        lv_cursor = lv_cursor + lv_h.
      ENDIF.
    ENDLOOP.

    result = lv_cursor.

  ENDMETHOD.

  METHOD table_element.

    DATA ls_element TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    DATA ls_column  TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_column.
    DATA ls_frame   TYPE ty_s_frame.
    DATA ls_context TYPE ty_s_context.
    DATA lt_title   TYPE string_table.
    DATA lv_cell    TYPE i.
    DATA lv_column  TYPE i VALUE 1.
    DATA lv_total   TYPE f.
    DATA lv_w       TYPE f.
    DATA lv_fonts   TYPE abap_bool.
    DATA lv_lines   TYPE abap_bool.
      DATA lv_index TYPE i.
        FIELD-SYMBOLS <temp54> LIKE LINE OF mt_node.
        DATA temp55 LIKE sy-tabix.
        FIELD-SYMBOLS <temp91> LIKE LINE OF mt_node.
        DATA temp92 LIKE sy-tabix.
          DATA lv_value TYPE i.
          DATA lv_title TYPE string.
          DATA temp12 TYPE string.
        FIELD-SYMBOLS <temp93> LIKE LINE OF mt_node.
        DATA temp94 LIKE sy-tabix.
    DATA temp8 TYPE xsdboolean.
      FIELD-SYMBOLS <temp56> LIKE LINE OF mt_node.
      DATA temp57 LIKE sy-tabix.
      DATA lv_kind TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_node-name.
      FIELD-SYMBOLS <temp58> LIKE LINE OF mt_node.
      DATA temp59 LIKE sy-tabix.
          DATA ls_bind TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_bind.
          DATA lv_code TYPE i.
            DATA lv_type TYPE string.
          FIELD-SYMBOLS <temp95> LIKE LINE OF lt_title.
          DATA temp96 LIKE sy-tabix.
        DATA lv_span TYPE i.
        DATA ls_font TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_font.
      FIELD-SYMBOLS <temp97> LIKE LINE OF mt_node.
      DATA temp98 LIKE sy-tabix.

    ls_element-type = zabapdoc_cl_adoc_pdf_form=>cs_type-table.
    ls_element-name = name.
    IF ls_element-name IS INITIAL.
      ls_element-name = attribute( node = node
                                   name = `name` ).
    ENDIF.
    ls_element-source = source.
    field_add( path    = source
               kind    = zabapdoc_cl_adoc_pdf_form=>cs_field_kind-table
               context = context ).

    " the titles: the texts of the cells of the row above
    IF header > 0.
      lv_index = header + 1.
      DO.
        temp55 = sy-tabix.
        READ TABLE mt_node INDEX header ASSIGNING <temp54>.
        sy-tabix = temp55.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        IF lv_index <= <temp54>-last.
        ELSE.
          EXIT.
        ENDIF.
        temp92 = sy-tabix.
        READ TABLE mt_node INDEX lv_index ASSIGNING <temp91>.
        sy-tabix = temp92.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        IF <temp91>-name = `draw`.
          lv_value = child( node = lv_index
                                  name = `value` ).
          lv_title = blanks( text_of( lv_value ) ).
          temp12 = condense( lv_title ).
          INSERT temp12 INTO TABLE lt_title.
          " a title over several columns stands above the first of them
          DO span_of( node   = lv_index
                      column = lines( lt_title )
                      count  = lines( widths ) ) - 1 TIMES.
            INSERT `` INTO TABLE lt_title.
          ENDDO.
          " a header row with a fill gives the table its header colour
          IF ls_element-options-header_fill IS INITIAL.
            ls_element-options-header_fill = border_of( child( node = lv_index
                                                               name = `border` ) )-fill.
          ENDIF.
        ENDIF.
        temp94 = sy-tabix.
        READ TABLE mt_node INDEX lv_index ASSIGNING <temp93>.
        sy-tabix = temp94.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_index = <temp93>-last + 1.
      ENDDO.
    ENDIF.

    " the cells of the row are the columns; inside the row a binding
    " names a component of it
    ls_context-source = source.
    temp8 = boolc( attribute( node = node
name = `layout` ) = `rl-row` ).
    ls_element-options-rtl = temp8.
    lv_index = node + 1.
    DO.
      temp57 = sy-tabix.
      READ TABLE mt_node INDEX node ASSIGNING <temp56>.
      sy-tabix = temp57.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      IF lv_index <= <temp56>-last.
      ELSE.
        EXIT.
      ENDIF.
      temp59 = sy-tabix.
      READ TABLE mt_node INDEX lv_index ASSIGNING <temp58>.
      sy-tabix = temp59.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_kind = <temp58>-name.
      IF lv_kind = `draw` OR lv_kind = `field` OR lv_kind = `subform`.
        lv_cell = lv_cell + 1.
        CLEAR ls_column.
        IF lv_kind = `field`.
          ls_bind = bind_of( node = lv_index
                                   path = `` ).
          ls_column-name = ls_bind-path.
          IF ls_column-name IS NOT INITIAL.
            field_add( path    = ls_column-name
                       kind    = zabapdoc_cl_adoc_pdf_form=>cs_field_kind-column
                       context = ls_context ).
            IF format_of( lv_index ) CS `:choice`.
              note( |{ ls_element-name }: column { lv_cell } is a choice list - its code is printed, not the text of the code| ).
            ENDIF.
          ENDIF.
          lv_code = child( node = child( node = lv_index
                                               name = `ui` )
                                 name = `barcode` ).
          IF lv_code > 0.
            lv_type = to_lower( attribute( node = lv_code
                                                 name = `type` ) ).
            CASE lv_type.
              WHEN `qrcode`.
                ls_column-symbology = zabapdoc_cl_adoc_pdf_barcode=>cs_type-qr.
              WHEN `datamatrix`.
                ls_column-symbology = zabapdoc_cl_adoc_pdf_barcode=>cs_type-datamatrix.
              WHEN `ean13`.
                ls_column-symbology = zabapdoc_cl_adoc_pdf_barcode=>cs_type-ean13.
              WHEN OTHERS.
                ls_column-symbology = zabapdoc_cl_adoc_pdf_barcode=>cs_type-code128.
            ENDCASE.
          ENDIF.
        ELSE.
          note( |{ ls_element-name }: column { lv_cell } is no field - its content is not taken over| ).
        ENDIF.
        IF lv_column <= lines( lt_title ).
          temp96 = sy-tabix.
          READ TABLE lt_title INDEX lv_column ASSIGNING <temp95>.
          sy-tabix = temp96.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          ls_column-title = <temp95>.
        ENDIF.
        lv_span = span_of( node   = lv_index
                                 column = lv_column
                                 count  = lines( widths ) ).
        lv_w = span_width( widths = widths
                           column = lv_column
                           span   = lv_span ).
        lv_column = lv_column + lv_span.
        IF lv_w <= 0.
          lv_w = length( attribute( node = lv_index
                                    name = `w` ) ).
        ENDIF.
        ls_column-width = lv_w.
        lv_total = lv_total + lv_w.
        ls_font = font_of( lv_index ).
        ls_column-align = ls_font-align.
        " a table of this library that runs from the right has its texts at
        " the right too, one of the template where it says
        IF ls_element-options-rtl = abap_true AND ls_column-align IS INITIAL.
          ls_column-align = `L`.
        ENDIF.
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
      temp98 = sy-tabix.
      READ TABLE mt_node INDEX lv_index ASSIGNING <temp97>.
      sy-tabix = temp98.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_index = <temp97>-last + 1.
    ENDDO.
    IF lv_lines = abap_false.
      ls_element-options-border = zabapdoc_cl_adoc_pdf_layout=>cs_border-none.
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
    DATA lv_kind TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_node-name.
    FIELD-SYMBOLS <temp60> LIKE LINE OF mt_node.
    DATA temp61 LIKE sy-tabix.
      DATA lv_id TYPE string.
      DATA temp99 LIKE sy-subrc.
    DATA lv_presence TYPE string.
      DATA ls_script TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_script.
        DATA lv_condition TYPE string.
    DATA ls_inset TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_inset.

    ls_object-node = node.
    ls_object-name = attribute( node = node
                                name = `name` ).
    temp61 = sy-tabix.
    READ TABLE mt_node INDEX node ASSIGNING <temp60>.
    sy-tabix = temp61.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_kind = <temp60>-name.

    " a field a text embeds is printed in that text
    IF lv_kind = `field`.
      lv_id = attribute( node = node
                               name = `id` ).
      IF lv_id IS NOT INITIAL.
        READ TABLE mt_floating WITH KEY table_line = lv_id TRANSPORTING NO FIELDS.
        temp99 = sy-subrc.
      ENDIF.
      IF lv_id IS NOT INITIAL AND temp99 = 0.
        RETURN.
      ENDIF.
    ENDIF.

    ls_object-frame-x = x.
    ls_object-frame-y = y.
    ls_object-frame-context = context.
    ls_object-frame-angle = number( attribute( node = node
                                               name = `rotate` ) ).
    lv_presence = attribute( node = node
                                   name = `presence` ).
    IF lv_presence = `hidden` OR lv_presence = `invisible` OR lv_presence = `inactive`.
      ls_object-frame-context-hidden = abap_true.
    ENDIF.
    " a script that hides the field when it is empty: a condition
    IF lv_kind = `field`.
      ls_script = script_of( node ).
      IF ls_script-empty = `$` AND ( ls_script-shows = abap_false OR ls_object-frame-context-hidden = abap_true ).
        lv_condition = bound_path( node    = node
                                         context = context ).
        IF lv_condition IS NOT INITIAL.
          ls_object-frame-context-condition = lv_condition.
          IF ls_script-shows = abap_true.
            ls_object-frame-context-hidden = context-hidden.
          ENDIF.
          INSERT ls_script-node INTO TABLE mt_script.
        ENDIF.
      ENDIF.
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
    ls_inset = insets( node ).
    ls_object-font = font_of( node ).
    IF ls_object-h <= 0.
      " a line of its text
      ls_object-h = ls_object-font-size * 5 / 4 * 254 / 720 + ls_inset-top + ls_inset-bottom + ls_object-font-above.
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

    DATA ls_element TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.

    DATA lv_content TYPE i.
    FIELD-SYMBOLS <temp100> LIKE LINE OF mt_node.
    DATA temp101 LIKE sy-tabix.
        DATA ls_rich TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_rich.
        DATA ls_border TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_border.
          DATA temp102 TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_box.
        DATA lv_edge TYPE i.
          DATA lv_drop LIKE ls_element-h.
    lv_content = first_element( child( node = object-node
                                             name = `value` ) ).
    IF lv_content = 0.
      RETURN.
    ENDIF.

    temp101 = sy-tabix.
    READ TABLE mt_node INDEX lv_content ASSIGNING <temp100>.
    sy-tabix = temp101.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    CASE <temp100>-name.

      WHEN `exData`.
        ls_rich = rich( node    = lv_content
                              name    = object-name
                              context = object-frame-context ).
        add_text( object = object
                  box    = object-box
                  font   = object-font
                  name   = object-name
                  text   = ls_rich-text
                  markup = ls_rich-markup ).

      WHEN `rectangle`.
        ls_border = border_of( lv_content ).
        IF ls_border-shown = abap_true.
          CLEAR temp102.
          temp102-w = object-w.
          temp102-h = object-h.
          add_border( border = ls_border
                      frame  = object-frame
                      name   = object-name
                      box    = temp102 ).
        ENDIF.

      WHEN `line`.
        lv_edge = child( node = lv_content
                               name = `edge` ).
        IF attribute( node = lv_edge
                      name = `presence` ) = `hidden`.
          RETURN.
        ENDIF.
        ls_element-type = zabapdoc_cl_adoc_pdf_form=>cs_type-line.
        ls_element-name = object-name.
        ls_element-w = object-w.
        " a line without a height lies flat - it has no text to be as high as
        IF object-grows = abap_false.
          ls_element-h = object-h.
        ENDIF.
        ls_element-size = points( attribute( node = lv_edge
                                             name = `thickness` ) ).
        ls_element-dash = rounded( dash_of( lv_edge ) ).
        ls_element-color = color( attribute( node = child( node = lv_edge
                                                           name = `color` )
                                             name = `value` ) ).
        IF ls_element-color = `000000`.
          CLEAR ls_element-color.
        ENDIF.
        " from the bottom left to the top right
        IF attribute( node = lv_content
                      name = `slope` ) = `/` AND object-w > 0 AND ls_element-h > 0.
          lv_drop = ls_element-h.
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
                  text   = literal( text_of( lv_content ) ) ).

    ENDCASE.

  ENDMETHOD.

  METHOD image.

    DATA ls_element TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.

    DATA lv_type TYPE string.
    DATA lv_data TYPE string.
    DATA lv_bytes TYPE xstring.
    lv_type = to_lower( attribute( node = node
                                         name = `contentType` ) ).
    lv_data = text_of( node ).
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
    lv_bytes = zabapdoc_cl_adoc_pdf_context=>conv_decode_x_base64( lv_data ).
    IF find( val = lv_type
             sub = `svg` ) >= 0.
      " a picture the form draws - when it is one
      TRY.
          zabapdoc_cl_adoc_pdf_svg=>create( zabapdoc_cl_adoc_pdf_context=>conv_get_string_by_xstring( lv_bytes ) ).
        CATCH zabapdoc_cx_adoc_pdf_error.
          note( |{ object-name }: the SVG picture cannot be read - it is not taken over| ).
          RETURN.
      ENDTRY.
    ELSEIF find( val = lv_type
                 sub = `png` ) < 0 AND find( val = lv_type
                                             sub = `jpeg` ) < 0 AND find( val = lv_type
                                                                          sub = `jpg` ) < 0.
      note( |{ object-name }: an image of the type { lv_type } is not taken over - PNG, JPEG and SVG are| ).
      RETURN.
    ENDIF.

    ls_element-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
    ls_element-name = object-name.
    ls_element-w = object-box-w.
    ls_element-h = object-box-h.
    ls_element-image = lv_bytes.
    add( element = ls_element
         frame   = object-frame
         dx      = object-box-x
         dy      = object-box-y ).

  ENDMETHOD.

  METHOD field.

    DATA ls_element TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    DATA ls_value   TYPE ty_s_box.
    DATA ls_caption TYPE ty_s_box.
    DATA lv_reserve TYPE f.
    DATA lv_text    TYPE string.
    DATA lv_label   TYPE string.
    DATA lv_markup  TYPE abap_bool.

    DATA lv_ui TYPE i.
    DATA lv_widget TYPE string.
      FIELD-SYMBOLS <temp103> LIKE LINE OF mt_node.
      DATA temp104 LIKE sy-tabix.
    DATA lv_value TYPE i.
        DATA lt_code TYPE string_table.
        DATA lt_shown TYPE string_table.
        DATA temp105 TYPE string.
        DATA lv_code TYPE i.
        DATA temp12 LIKE sy-subrc.
        DATA temp13 LIKE sy-subrc.
        DATA temp14 LIKE sy-tabix.
          FIELD-SYMBOLS <temp106> LIKE LINE OF lt_shown.
          DATA temp107 LIKE sy-tabix.
    DATA lv_caption TYPE i.
    DATA ls_font LIKE object-font.
      DATA lv_content TYPE i.
      FIELD-SYMBOLS <temp108> LIKE LINE OF mt_node.
      DATA temp109 LIKE sy-tabix.
        DATA ls_rich TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_rich.
      DATA lv_placement TYPE string.
          DATA lv_image TYPE i.
        DATA temp110 TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_object.
        DATA ls_border TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_border.
        DATA ls_pad TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_inset.
        DATA ls_shown LIKE object-font.
    lv_ui = first_element( child( node = object-node
                                        name = `ui` ) ).
    lv_widget = `textEdit`.
    IF lv_ui > 0.
      temp104 = sy-tabix.
      READ TABLE mt_node INDEX lv_ui ASSIGNING <temp103>.
      sy-tabix = temp104.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_widget = <temp103>-name.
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
    lv_value = child( node = object-node
                            name = `value` ).
    lv_text = placeholder( node    = object-node
                           context = object-frame-context ).
    IF lv_text IS INITIAL AND lv_widget <> `imageEdit`.
      lv_text = text_of( lv_value ).
      " of a choice list the text of its code
      IF lv_widget = `choiceList` AND lv_text IS NOT INITIAL.
        lt_code = items_of( node  = object-node
                                  saved = abap_true ).
        lt_shown = items_of( object-node ).
        temp105 = condense( lv_text ).
        temp13 = sy-subrc.
        temp14 = sy-tabix.
        READ TABLE lt_code WITH KEY table_line = temp105 TRANSPORTING NO FIELDS.
        IF sy-subrc = 0.
          temp12 = sy-tabix.
        ELSE.
          temp12 = 0.
        ENDIF.
        sy-subrc = temp13.
        sy-tabix = temp14.
        lv_code = temp12.
        IF lv_code > 0 AND lv_code <= lines( lt_shown ).
          temp107 = sy-tabix.
          READ TABLE lt_shown INDEX lv_code ASSIGNING <temp106>.
          sy-tabix = temp107.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          lv_text = <temp106>.
        ENDIF.
      ENDIF.
      " a barcode has the characters of its value, and nothing else
      IF lv_widget <> `barcode`.
        lv_text = literal( lv_text ).
      ENDIF.
    ENDIF.

    " the caption takes its share of the box
    ls_value = object-box.
    lv_caption = child( node = object-node
                              name = `caption` ).
    ls_font = object-font.
    IF lv_caption > 0 AND takes_no_room( lv_caption ) = abap_false.
      lv_content = first_element( child( node = lv_caption
                                               name = `value` ) ).
      IF lv_content > 0.
        temp109 = sy-tabix.
        READ TABLE mt_node INDEX lv_content ASSIGNING <temp108>.
        sy-tabix = temp109.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
      ENDIF.
      IF lv_content > 0 AND <temp108>-name = `exData`.
        ls_rich = rich( node    = lv_content
                              name    = object-name
                              context = object-frame-context ).
        lv_label = ls_rich-text.
        lv_markup = ls_rich-markup.
      ELSEIF lv_content > 0.
        lv_label = literal( text_of( lv_content ) ).
      ENDIF.
      IF child( node = lv_caption
                name = `font` ) > 0 OR child( node = lv_caption
                                              name = `para` ) > 0.
        ls_font = font_of( lv_caption ).
        IF child( node = lv_caption
                  name = `font` ) = 0.
          " aligned in its own way, in the font of the field
          ls_font-name = object-font-name.
          ls_font-size = object-font-size.
          ls_font-color = object-font-color.
        ENDIF.
      ENDIF.
    ENDIF.
    IF lv_label IS NOT INITIAL.
      lv_reserve = length( attribute( node = lv_caption
                                      name = `reserve` ) ).
      lv_placement = attribute( node = lv_caption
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
      " an invisible one keeps its room
      IF attribute( node = lv_caption
                    name = `presence` ) <> `invisible`.
        add_text( object = object
                  box    = ls_caption
                  font   = ls_font
                  name   = |{ object-name }_caption|
                  text   = lv_label
                  markup = lv_markup ).
      ENDIF.
    ENDIF.

    CASE lv_widget.

      WHEN `imageEdit`.
        IF lv_text IS INITIAL.
          " not bound: the image the template gives it
          lv_image = child( node = lv_value
                                  name = `image` ).
          IF lv_image > 0.
            image( object = object
                   node   = lv_image ).
          ENDIF.
          RETURN.
        ENDIF.
        ls_element-type = zabapdoc_cl_adoc_pdf_form=>cs_type-image.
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
        CLEAR temp110.
        temp110 = object.
        temp110-box = ls_value.
        barcode( object = temp110
                 node   = lv_ui
                 text   = lv_text ).

      WHEN `checkButton`.
        check_box( object = object
                   box    = ls_value
                   node   = lv_ui
                   text   = lv_text ).

      WHEN OTHERS.
        " the frame of the field around its value
        ls_border = border_of( child( node = lv_ui
                                            name = `border` ) ).
        add_border( border = ls_border
                    frame  = object-frame
                    name   = |{ object-name }_border|
                    box    = ls_value ).
        " the value keeps its distance from the frame: what the template
        " says, a millimetre at the sides when it says nothing
        ls_pad = insets( lv_ui ).
        IF ls_border-shown = abap_true AND ls_border-outline = abap_true.
          IF ls_pad-left <= 0.
            ls_pad-left = 1.
          ENDIF.
          IF ls_pad-right <= 0.
            ls_pad-right = 1.
          ENDIF.
        ENDIF.
        ls_value-x = ls_value-x + ls_pad-left.
        ls_value-y = ls_value-y + ls_pad-top.
        ls_value-w = nmax( val1 = 0
                           val2 = ls_value-w - ls_pad-left - ls_pad-right ).
        ls_value-h = nmax( val1 = 0
                           val2 = ls_value-h - ls_pad-top - ls_pad-bottom ).
        " how many lines the value of a field of several lines has, only
        " a print knows: it starts at the top of its box
        ls_shown = object-font.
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

    DATA ls_element TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    DATA lv_type TYPE string.
    DATA lv_matrix LIKE abap_false.

    IF text IS INITIAL.
      RETURN.
    ENDIF.
    ls_element-type = zabapdoc_cl_adoc_pdf_form=>cs_type-barcode.
    ls_element-name = object-name.
    ls_element-text = text.
    ls_element-w = object-box-w.
    ls_element-h = object-box-h.

    lv_type = to_lower( attribute( node = node
                                         name = `type` ) ).
    lv_matrix = abap_false.
    IF lv_type = `qrcode`.
      ls_element-symbology = zabapdoc_cl_adoc_pdf_barcode=>cs_type-qr.
      lv_matrix = abap_true.
    ELSEIF lv_type = `datamatrix`.
      ls_element-symbology = zabapdoc_cl_adoc_pdf_barcode=>cs_type-datamatrix.
      lv_matrix = abap_true.
    ELSEIF lv_type = `ean13`.
      ls_element-symbology = zabapdoc_cl_adoc_pdf_barcode=>cs_type-ean13.
    ELSEIF strlen( lv_type ) >= 7 AND substring( val = lv_type
                                                 len = 7 ) = `code128`.
      ls_element-symbology = zabapdoc_cl_adoc_pdf_barcode=>cs_type-code128.
    ELSE.
      note( |{ object-name }: a barcode of the type { lv_type } is not known here - it is a Code 128| ).
      ls_element-symbology = zabapdoc_cl_adoc_pdf_barcode=>cs_type-code128.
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

    DATA ls_element TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    DATA lv_dy      TYPE f.
    DATA lv_h       TYPE f.
    DATA lv_needed  TYPE f.
    DATA lv_leading TYPE f.

    DATA lv_text TYPE string.
    DATA temp111 TYPE f.
    lv_text = printable( val  = text
                               name = name ).
    IF condense( lv_text ) = ``.
      RETURN.
    ENDIF.
    ls_element-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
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
    lv_leading = 5.
    lv_leading = lv_leading / 4.
    temp111 = '0.01'.
    IF font-leading > 0 AND abs( font-leading - lv_leading ) > temp111.
      lv_leading = font-leading.
      ls_element-leading = rounded( font-leading ).
    ENDIF.

    " in the middle or at the bottom of its box: by the lines it has
    lv_dy = box-y.
    lv_h = box-h.
    lv_needed = ( count( val = lv_text
                         sub = |\n| ) + 1 ) * font-size * lv_leading * 254 / 720.
    IF lv_h > 0.
      CASE font-valign.
        WHEN `middle`.
          lv_dy = lv_dy + ( lv_h - lv_needed ) / 2.
        WHEN `bottom`.
          lv_dy = lv_dy + lv_h - lv_needed.
        WHEN OTHERS.
          lv_dy = lv_dy + font-above.
      ENDCASE.
    ELSE.
      lv_dy = lv_dy + font-above.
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
    DATA lv_low TYPE string.
    DATA lv_high TYPE string.
    DATA lv_len TYPE i.
    DATA lv_off TYPE i.
    DATA lv_from TYPE i.
    DATA lv_found LIKE abap_false.
      DATA lv_char TYPE string.
    lv_low = zabapdoc_cl_adoc_pdf_font_std=>char( 57344 ).
    lv_high = zabapdoc_cl_adoc_pdf_font_std=>char( 63743 ).
    lv_len = strlen( val ).
    lv_off = 0.
    lv_from = 0.
    lv_found = abap_false.
    WHILE lv_off < lv_len.
      lv_char = substring( val = val
                                 off = lv_off
                                 len = 1 ).
      IF lv_char >= lv_low AND lv_char <= lv_high AND mv_symbols = abap_true.
        lv_found = abap_true.
      ELSEIF lv_char >= lv_low AND lv_char <= lv_high.
        result = result && substring( val = val
                                      off = lv_from
                                      len = lv_off - lv_from ).
        lv_from = lv_off + 1.
        lv_found = abap_true.
      ENDIF.
      lv_off = lv_off + 1.
    ENDWHILE.
    IF lv_found = abap_false OR mv_symbols = abap_true.
      result = val.
      IF lv_found = abap_true.
        note( |{ name }: the symbols of an icon font - a fallback font of the form that has them prints them| ).
      ENDIF.
      RETURN.
    ENDIF.
    result = result && substring( val = val
                                  off = lv_from ).
    note( |{ name }: the symbols of an icon font are not taken over| ).

  ENDMETHOD.

  METHOD add_border.

    DATA ls_element TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    DATA lv_side TYPE i.
      DATA temp1 TYPE string.

    IF border-shown = abap_false OR box-w <= 0 OR box-h <= 0.
      RETURN.
    ENDIF.

    IF border-sides IS INITIAL OR border-fill IS NOT INITIAL.
      ls_element-type = zabapdoc_cl_adoc_pdf_form=>cs_type-rect.
      ls_element-name = name.
      ls_element-w = box-w.
      ls_element-h = box-h.
      ls_element-fill = border-fill.
      ls_element-radius = border-radius.
      IF border-outline = abap_true.
        ls_element-size = border-width.
        ls_element-color = border-color.
        ls_element-dash = rounded( border-dash ).
      ELSE.
        " no line around it: the line has the colour of the fill
        ls_element-color = border-fill.
      ENDIF.
      add( element = ls_element
           frame   = frame
           dx      = box-x
           dy      = box-y
           index   = index ).
    ENDIF.

    " not all four edges: a line for each that shows
    lv_side = 0.
    WHILE lv_side < strlen( border-sides ).
      CLEAR ls_element.
      ls_element-type = zabapdoc_cl_adoc_pdf_form=>cs_type-line.
      ls_element-size = border-width.
      ls_element-color = border-color.
      ls_element-dash = rounded( border-dash ).
      temp1 = substring( val = border-sides off = lv_side len = 1 ).
      CASE temp1.
        WHEN `T`.
          ls_element-name = |{ name }_top|.
          ls_element-w = box-w.
          add( element = ls_element
               frame   = frame
               dx      = box-x
               dy      = box-y
               index   = index ).
        WHEN `B`.
          ls_element-name = |{ name }_bottom|.
          ls_element-w = box-w.
          add( element = ls_element
               frame   = frame
               dx      = box-x
               dy      = box-y + box-h
               index   = index ).
        WHEN `L`.
          ls_element-name = |{ name }_left|.
          ls_element-h = box-h.
          add( element = ls_element
               frame   = frame
               dx      = box-x
               dy      = box-y
               index   = index ).
        WHEN `R`.
          ls_element-name = |{ name }_right|.
          ls_element-h = box-h.
          add( element = ls_element
               frame   = frame
               dx      = box-x + box-w
               dy      = box-y
               index   = index ).
      ENDCASE.
      lv_side = lv_side + 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD add.

    DATA lv_rad TYPE f.
    DATA lv_cos TYPE f.
    DATA lv_sin TYPE f.
    DATA lv_x   TYPE f.
    DATA lv_y   TYPE f.

    DATA ls_element LIKE element.
    ls_element = element.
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
    IF frame-context-every_page = abap_true.
      ls_element-pages = frame-context-pages.
    ENDIF.
    IF ls_element-condition IS INITIAL.
      ls_element-condition = frame-context-condition.
    ENDIF.
    ls_element-block = frame-context-block.
    IF frame-context-hidden = abap_true.
      ls_element-hidden = abap_true.
    ENDIF.
    IF ls_element-type = zabapdoc_cl_adoc_pdf_form=>cs_type-repeat.
      CLEAR ls_element-block.
    ENDIF.

    IF index > 0 AND index <= lines( ms_form-t_element ).
      INSERT ls_element INTO ms_form-t_element INDEX index.
    ELSE.
      INSERT ls_element INTO TABLE ms_form-t_element.
    ENDIF.

  ENDMETHOD.

  METHOD insets.

    DATA lv_margin TYPE i.
    lv_margin = child( node = node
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
    DATA lv_font TYPE i.
      DATA lv_size TYPE f.
      DATA lv_face TYPE string.
      DATA lv_low TYPE string.
      DATA lv_bold TYPE abap_bool.
      DATA temp9 TYPE xsdboolean.
      DATA lv_italic TYPE abap_bool.
      DATA temp10 TYPE xsdboolean.
    DATA lv_para TYPE i.
      DATA lv_line TYPE f.

    result-size = 10.
    lv_font = child( node = node
                           name = `font` ).
    IF lv_font > 0.
      lv_size = points( attribute( node = lv_font
                                         name = `size` ) ).
      IF lv_size > 0.
        result-size = rounded( lv_size ).
      ENDIF.
      lv_face = attribute( node = lv_font
                                 name = `typeface` ).
      lv_low = to_lower( lv_face ).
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
      temp9 = boolc( attribute( node = lv_font
name = `weight` ) = `bold` ).
      lv_bold = temp9.
      temp10 = boolc( attribute( node = lv_font
name = `posture` ) = `italic` ).
      lv_italic = temp10.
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

    lv_para = child( node = node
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
      lv_line = points( attribute( node = lv_para
                                         name = `lineHeight` ) ).
      IF lv_line > 0 AND result-size > 0.
        result-leading = lv_line / result-size.
      ENDIF.
      result-above = length( attribute( node = lv_para
                                        name = `spaceAbove` ) ).
    ENDIF.

  ENDMETHOD.

  METHOD border_of.

    TYPES temp17 TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
DATA lt_edge  TYPE temp17.
    DATA lv_edge  TYPE i.
    DATA lv_shown TYPE i.
    DATA lv_first TYPE i.
    DATA lv_presence TYPE string.
    DATA lv_index TYPE i.
      FIELD-SYMBOLS <temp62> LIKE LINE OF mt_node.
      DATA temp63 LIKE sy-tabix.
      FIELD-SYMBOLS <temp112> LIKE LINE OF mt_node.
      DATA temp113 LIKE sy-tabix.
      FIELD-SYMBOLS <temp114> LIKE LINE OF mt_node.
      DATA temp115 LIKE sy-tabix.
        FIELD-SYMBOLS <temp116> LIKE LINE OF lt_edge.
        DATA temp117 LIKE sy-tabix.
        DATA lv_side TYPE i.
        DATA lv_thickness TYPE string.
    DATA lv_fill TYPE i.
    DATA temp11 TYPE xsdboolean.

    IF node = 0.
      RETURN.
    ENDIF.
    lv_presence = attribute( node = node
                                   name = `presence` ).
    IF lv_presence = `hidden` OR lv_presence = `invisible` OR lv_presence = `inactive`.
      RETURN.
    ENDIF.

    " the edges: top, right, bottom and left - the last one that is
    " written stands for those that are not
    lv_index = node + 1.
    DO.
      temp63 = sy-tabix.
      READ TABLE mt_node INDEX node ASSIGNING <temp62>.
      sy-tabix = temp63.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      IF lv_index <= <temp62>-last.
      ELSE.
        EXIT.
      ENDIF.
      temp113 = sy-tabix.
      READ TABLE mt_node INDEX lv_index ASSIGNING <temp112>.
      sy-tabix = temp113.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      IF <temp112>-name = `edge` AND lines( lt_edge ) < 4.
        INSERT lv_index INTO TABLE lt_edge.
      ENDIF.
      temp115 = sy-tabix.
      READ TABLE mt_node INDEX lv_index ASSIGNING <temp114>.
      sy-tabix = temp115.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_index = <temp114>-last + 1.
    ENDDO.

    " the line around it: there, half a point and black, unless an edge says so
    result-outline = abap_true.
    result-width = 1.
    result-width = result-width / 2.
    IF lt_edge IS NOT INITIAL.
      WHILE lines( lt_edge ) < 4.
        temp117 = sy-tabix.
        READ TABLE lt_edge INDEX lines( lt_edge ) ASSIGNING <temp116>.
        sy-tabix = temp117.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        INSERT <temp116> INTO TABLE lt_edge.
      ENDWHILE.
      LOOP AT lt_edge INTO lv_edge.
        lv_side = sy-tabix - 1.
        lv_presence = attribute( node = lv_edge
                                 name = `presence` ).
        lv_thickness = attribute( node = lv_edge
                                        name = `thickness` ).
        IF lv_presence = `hidden` OR lv_presence = `invisible` OR lv_presence = `inactive`
            OR ( lv_thickness IS NOT INITIAL AND rounded( points( lv_thickness ) ) <= 0 ).
          CONTINUE.
        ENDIF.
        lv_shown = lv_shown + 1.
        IF lv_first = 0.
          lv_first = lv_edge.
        ENDIF.
        result-sides = result-sides && substring( val = `TRBL`
                                                  off = lv_side
                                                  len = 1 ).
      ENDLOOP.
      IF lv_shown = 0.
        result-outline = abap_false.
        CLEAR result-sides.
      ELSE.
        IF lv_shown = 4.
          CLEAR result-sides.
        ELSE.
          " some of them: lines, no outline
          result-outline = abap_false.
        ENDIF.
        lv_thickness = attribute( node = lv_first
                                  name = `thickness` ).
        IF lv_thickness IS NOT INITIAL.
          result-width = rounded( points( lv_thickness ) ).
        ENDIF.
        result-color = color( attribute( node = child( node = lv_first
                                                       name = `color` )
                                         name = `value` ) ).
        IF result-color = `000000`.
          CLEAR result-color.
        ENDIF.
        result-dash = dash_of( lv_first ).
      ENDIF.
    ENDIF.

    lv_fill = child( node = node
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
    temp11 = boolc( result-outline = abap_true OR result-fill IS NOT INITIAL OR result-sides IS NOT INITIAL ).
    result-shown = temp11.

  ENDMETHOD.

  METHOD bind_of.

    DATA lv_bind TYPE i.
    DATA lv_match TYPE string.
        DATA temp12 TYPE xsdboolean.
    lv_bind = child( node = node
                           name = `bind` ).
    lv_match = `once`.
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
        temp12 = boolc( result-path IS NOT INITIAL ).
        result-bound = temp12.
    ENDCASE.

  ENDMETHOD.

  METHOD path_of.

    DATA lt_part  TYPE string_table.
    DATA lv_part  TYPE string.
    DATA lv_ref   TYPE string.
    DATA lv_row   TYPE string.
    DATA lv_count TYPE i.
      DATA lv_bracket TYPE i.
    DATA temp13 TYPE xsdboolean.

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
      lv_bracket = find( val = lv_part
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
    temp13 = boolc( result-path IS NOT INITIAL ).
    result-bound = temp13.

  ENDMETHOD.

  METHOD placeholder.

    " a field a script fills with the number of the page: the layout
    " knows it, for what is on every page
    DATA ls_script TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_script.
    DATA lv_path TYPE string.
    ls_script = script_of( node ).
    IF ls_script-page = abap_true OR ls_script-pages = abap_true.
      IF context-every_page = abap_false.
        note( |{ attribute( node = node
                            name = `name` ) }: the number of a page is known on a master page - here it is not taken over| ).
        RETURN.
      ENDIF.
      INSERT ls_script-node INTO TABLE mt_script.
      IF ls_script-page = abap_true AND ls_script-pages = abap_true.
        result = `{page}/{pages}`.
      ELSEIF ls_script-page = abap_true.
        result = `{page}`.
      ELSE.
        result = `{pages}`.
      ENDIF.
      RETURN.
    ENDIF.

    " a radio button has the field of its group, unless it has its own
    IF context-group IS NOT INITIAL AND bind_of( node = node
                                                 path = context-path )-bound = abap_false.
      field_add( path    = context-group
                 kind    = zabapdoc_cl_adoc_pdf_form=>cs_field_kind-value
                 context = context ).
      result = |\{{ context-group }\}|.
      RETURN.
    ENDIF.

    lv_path = bound_path( node    = node
                                context = context ).
    IF lv_path IS INITIAL.
      RETURN.
    ENDIF.
    field_add( path    = lv_path
               kind    = zabapdoc_cl_adoc_pdf_form=>cs_field_kind-value
               context = context ).
    result = |\{{ lv_path }{ format_of( node ) }\}|.

  ENDMETHOD.

  METHOD bound_path.

    DATA ls_bind TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_bind.
      DATA lv_name TYPE string.
    ls_bind = bind_of( node = node
                             path = context-path ).
    IF ls_bind-none = abap_true.
      RETURN.
    ENDIF.
    IF ls_bind-bound = abap_false.
      " bound by its name
      lv_name = attribute( node = node
                                 name = `name` ).
      IF lv_name IS INITIAL.
        RETURN.
      ENDIF.
      ls_bind = path_of( ref  = |$.{ lv_name }|
                         base = context-path ).
    ENDIF.
    result = ls_bind-path.

  ENDMETHOD.

  METHOD format_of.

    DATA lv_ui TYPE i.
    DATA lv_value TYPE i.
    DATA lv_kind TYPE string.
      FIELD-SYMBOLS <temp118> LIKE LINE OF mt_node.
      DATA temp119 LIKE sy-tabix.
    FIELD-SYMBOLS <temp120> LIKE LINE OF mt_node.
    DATA temp121 LIKE sy-tabix.
        DATA lv_choices TYPE string.
            DATA lv_picture TYPE string.
            DATA lv_digits TYPE string.
    lv_ui = first_element( child( node = node
                                        name = `ui` ) ).
    IF lv_ui = 0.
      RETURN.
    ENDIF.
    lv_value = first_element( child( node = node
                                           name = `value` ) ).
    lv_kind = ``.
    IF lv_value > 0.
      temp119 = sy-tabix.
      READ TABLE mt_node INDEX lv_value ASSIGNING <temp118>.
      sy-tabix = temp119.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_kind = <temp118>-name.
    ENDIF.

    temp121 = sy-tabix.
    READ TABLE mt_node INDEX lv_ui ASSIGNING <temp120>.
    sy-tabix = temp121.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    CASE <temp120>-name.
      WHEN `choiceList`.
        lv_choices = choices_of( node ).
        IF lv_choices IS NOT INITIAL.
          result = |:choice:{ lv_choices }|.
        ENDIF.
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
            lv_picture = text_of( child( node = child( node = node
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
            lv_digits = attribute( node = lv_value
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

  METHOD items_of.

    DATA lv_index TYPE i.
    DATA lv_list TYPE i.
      FIELD-SYMBOLS <temp64> LIKE LINE OF mt_node.
      DATA temp65 LIKE sy-tabix.
      FIELD-SYMBOLS <temp122> LIKE LINE OF mt_node.
      DATA temp123 LIKE sy-tabix.
      DATA temp14 TYPE xsdboolean.
      FIELD-SYMBOLS <temp124> LIKE LINE OF mt_node.
      DATA temp125 LIKE sy-tabix.
      FIELD-SYMBOLS <temp66> LIKE LINE OF mt_node.
      DATA temp67 LIKE sy-tabix.
      FIELD-SYMBOLS <temp126> LIKE LINE OF mt_node.
      DATA temp127 LIKE sy-tabix.
        DATA temp7 TYPE string.
      FIELD-SYMBOLS <temp128> LIKE LINE OF mt_node.
      DATA temp129 LIKE sy-tabix.
    lv_index = node + 1.
    lv_list = 0.
    DO.
      temp65 = sy-tabix.
      READ TABLE mt_node INDEX node ASSIGNING <temp64>.
      sy-tabix = temp65.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      IF lv_index <= <temp64>-last.
      ELSE.
        EXIT.
      ENDIF.
      temp123 = sy-tabix.
      READ TABLE mt_node INDEX lv_index ASSIGNING <temp122>.
      sy-tabix = temp123.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      temp14 = boolc( attribute( node = lv_index
name = `save` ) = `1` ).
      IF <temp122>-name = `items`
          AND temp14 = saved.
        lv_list = lv_index.
        EXIT.
      ENDIF.
      temp125 = sy-tabix.
      READ TABLE mt_node INDEX lv_index ASSIGNING <temp124>.
      sy-tabix = temp125.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_index = <temp124>-last + 1.
    ENDDO.
    IF lv_list = 0.
      RETURN.
    ENDIF.
    lv_index = lv_list + 1.
    DO.
      temp67 = sy-tabix.
      READ TABLE mt_node INDEX lv_list ASSIGNING <temp66>.
      sy-tabix = temp67.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      IF lv_index <= <temp66>-last.
      ELSE.
        EXIT.
      ENDIF.
      temp127 = sy-tabix.
      READ TABLE mt_node INDEX lv_index ASSIGNING <temp126>.
      sy-tabix = temp127.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      IF <temp126>-name <> `#text`.
        temp7 = condense( text_of( lv_index ) ).
        INSERT temp7 INTO TABLE result.
      ENDIF.
      temp129 = sy-tabix.
      READ TABLE mt_node INDEX lv_index ASSIGNING <temp128>.
      sy-tabix = temp129.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_index = <temp128>-last + 1.
    ENDDO.

  ENDMETHOD.

  METHOD choices_of.

    DATA lt_text TYPE string_table.
    DATA lt_code TYPE string_table.
    DATA lv_code LIKE LINE OF lt_code.
      DATA lv_text LIKE LINE OF lt_text.
      FIELD-SYMBOLS <temp68> LIKE LINE OF lt_text.
      DATA temp69 LIKE sy-tabix.
    lt_text = items_of( node ).
    lt_code = items_of( node  = node
                              saved = abap_true ).
    IF lt_code IS INITIAL OR lines( lt_code ) <> lines( lt_text ) OR lt_code = lt_text.
      RETURN.
    ENDIF.
    LOOP AT lt_code INTO lv_code.
      temp69 = sy-tabix.
      READ TABLE lt_text INDEX sy-tabix ASSIGNING <temp68>.
      sy-tabix = temp69.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_text = <temp68>.
      " what the list of a placeholder is written with
      IF lv_code CA `=;{}` OR lv_text CA `;{}`.
        note( |{ attribute( node = node
                            name = `name` ) }: a choice list - its code is printed, not the text of the code| ).
        CLEAR result.
        RETURN.
      ENDIF.
      IF result IS NOT INITIAL.
        result = result && `;`.
      ENDIF.
      result = |{ result }{ lv_code }={ lv_text }|.
    ENDLOOP.

  ENDMETHOD.

  METHOD literal.

    DATA lv_from TYPE i.

    DATA lv_joiner TYPE string.
    DATA lv_close TYPE i.
      DATA lv_open TYPE i.
    lv_joiner = zabapdoc_cl_adoc_pdf_font_std=>char( 8288 ).
    lv_close = find( val = val
                           sub = `}`
                           occ = -1 ).
    WHILE lv_from < lv_close.
      lv_open = find( val = val
                            sub = `{`
                            off = lv_from ).
      IF lv_open < 0 OR lv_open > lv_close.
        EXIT.
      ENDIF.
      result = result && substring( val = val
                                    off = lv_from
                                    len = lv_open - lv_from + 1 ) && lv_joiner.
      lv_from = lv_open + 1.
    ENDWHILE.
    result = result && substring( val = val
                                  off = lv_from ).

  ENDMETHOD.

  METHOD fragments.

    DATA lv_index TYPE i.
      DATA lv_href TYPE string.
    lv_index = 0.
    WHILE lv_index < lines( mt_node ).
      lv_index = lv_index + 1.
      lv_href = attribute( node = lv_index
                                 name = `usehref` ).
      IF lv_href IS NOT INITIAL.
        note( |{ attribute( node = lv_index
                            name = `name` ) }: a fragment of another file ({ lv_href }) - it is not taken over| ).
      ENDIF.
    ENDWHILE.

  ENDMETHOD.

  METHOD rich.
    DATA lv_text TYPE string.
    DATA lv_feed TYPE string.

    mv_markup = abap_false.
    ms_rich = context.
    mv_rich_name = name.
    lv_text = rich_node( node ).

    " without the line ends around it
    lv_feed = |\n|.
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

    DATA lv_item TYPE i.

    DATA lv_feed TYPE string.
    DATA lv_index TYPE i.
    DATA lv_last TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_node-last.
    FIELD-SYMBOLS <temp70> LIKE LINE OF mt_node.
    DATA temp71 LIKE sy-tabix.
      FIELD-SYMBOLS <temp130> LIKE LINE OF mt_node.
      DATA temp131 LIKE sy-tabix.
          FIELD-SYMBOLS <temp132> LIKE LINE OF mt_node.
          DATA temp133 LIKE sy-tabix.
          FIELD-SYMBOLS <temp134> LIKE LINE OF mt_node.
          DATA temp135 LIKE sy-tabix.
            DATA temp136 TYPE string.
            FIELD-SYMBOLS <temp72> LIKE LINE OF mt_node.
            DATA temp73 LIKE sy-tabix.
          FIELD-SYMBOLS <temp137> LIKE LINE OF mt_node.
          DATA temp138 LIKE sy-tabix.
          FIELD-SYMBOLS <temp74> LIKE LINE OF mt_node.
          DATA temp75 LIKE sy-tabix.
      FIELD-SYMBOLS <temp139> LIKE LINE OF mt_node.
      DATA temp140 LIKE sy-tabix.
    lv_feed = |\n|.
    lv_index = node + 1.
    temp71 = sy-tabix.
    READ TABLE mt_node INDEX node ASSIGNING <temp70>.
    sy-tabix = temp71.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_last = <temp70>-last.
    WHILE lv_index <= lv_last.
      temp131 = sy-tabix.
      READ TABLE mt_node INDEX lv_index ASSIGNING <temp130>.
      sy-tabix = temp131.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      CASE <temp130>-name.
        WHEN `#text`.
          " a < of the text opens no tag of the markup
          temp133 = sy-tabix.
          READ TABLE mt_node INDEX lv_index ASSIGNING <temp132>.
          sy-tabix = temp133.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          result = result && replace( val  = literal( blanks( printable( val  = <temp132>-text
                                                                         name = mv_rich_name ) ) )
                                      sub  = `<`
                                      with = `<lt>`
                                      occ  = 0 ).
        WHEN `br`.
          result = result && lv_feed.
        WHEN `p` OR `div` OR `ul` OR `ol` OR `li`.
          " a paragraph starts a line, and so does a list and its items
          IF result IS NOT INITIAL AND substring( val = result
                                                  off = strlen( result ) - 1 ) <> lv_feed.
            result = result && lv_feed.
          ENDIF.
          temp135 = sy-tabix.
          READ TABLE mt_node INDEX lv_index ASSIGNING <temp134>.
          sy-tabix = temp135.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          IF <temp134>-name = `li`.
            lv_item = lv_item + 1.
            temp73 = sy-tabix.
            READ TABLE mt_node INDEX node ASSIGNING <temp72>.
            sy-tabix = temp73.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
            IF <temp72>-name = `ol`.
              temp136 = |{ lv_item }. |.
            ELSE.
              temp136 = |{ zabapdoc_cl_adoc_pdf_font_std=>char( 8226 ) } |.
            ENDIF.
            result = result && temp136.
          ENDIF.
          result = result && styled( lv_index ).
          IF NOT ( result IS INITIAL ) AND NOT ( substring( val = result off = strlen( result ) - 1 ) <> lv_feed ).
            temp138 = sy-tabix.
            READ TABLE mt_node INDEX lv_index ASSIGNING <temp137>.
            sy-tabix = temp138.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
          ENDIF.
          IF NOT ( result IS INITIAL ) AND NOT ( substring( val = result off = strlen( result ) - 1 ) <> lv_feed ) AND NOT ( <temp137>-name = `p` ).
            temp75 = sy-tabix.
            READ TABLE mt_node INDEX lv_index ASSIGNING <temp74>.
            sy-tabix = temp75.
            IF sy-subrc <> 0.
              ASSERT 1 = 0.
            ENDIF.
          ENDIF.
          IF result IS INITIAL OR substring( val = result
                                             off = strlen( result ) - 1 ) <> lv_feed
              OR <temp137>-name = `p` OR <temp74>-name = `div`.
            result = result && lv_feed.
          ENDIF.
        WHEN `body` OR `html`.
          result = result && rich_node( lv_index ).
        WHEN OTHERS.
          result = result && styled( lv_index ).
      ENDCASE.
      temp140 = sy-tabix.
      READ TABLE mt_node INDEX lv_index ASSIGNING <temp139>.
      sy-tabix = temp140.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_index = <temp139>-last + 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD styled.

    DATA lv_open  TYPE string.
    DATA lv_close TYPE string.

    " a field the text embeds: its placeholder
    DATA lv_embed TYPE string.
        DATA lv_id TYPE string.
        DATA temp141 LIKE sy-subrc.
          FIELD-SYMBOLS <temp142> LIKE LINE OF mt_id.
          DATA temp143 LIKE sy-tabix.
        DATA ls_bind TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_bind.
    DATA lv_name TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_node-name.
    FIELD-SYMBOLS <temp76> LIKE LINE OF mt_node.
    DATA temp77 LIKE sy-tabix.
    DATA lv_style TYPE string.
    DATA lv_inner TYPE string.
    DATA lv_weight TYPE string.
    DATA lv_color TYPE string.
    lv_embed = attribute( node = node
                                name = `xfa:embed` ).
    IF lv_embed IS NOT INITIAL.
      IF substring( val = lv_embed
                    len = 1 ) = `#`.
        lv_id = substring( val = lv_embed
                                 off = 1 ).
        READ TABLE mt_id WITH KEY id = lv_id TRANSPORTING NO FIELDS.
        temp141 = sy-subrc.
        IF temp141 = 0.
          temp143 = sy-tabix.
          READ TABLE mt_id WITH KEY id = lv_id ASSIGNING <temp142>.
          sy-tabix = temp143.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          result = placeholder( node    = <temp142>-node
                                context = ms_rich ).
        ENDIF.
      ELSE.
        " named by its path in the data
        ls_bind = path_of( ref  = lv_embed
                                 base = ms_rich-path ).
        IF ls_bind-path IS NOT INITIAL.
          field_add( path    = ls_bind-path
                     kind    = zabapdoc_cl_adoc_pdf_form=>cs_field_kind-value
                     context = ms_rich ).
          result = |\{{ ls_bind-path }\}|.
        ENDIF.
      ENDIF.
      RETURN.
    ENDIF.

    temp77 = sy-tabix.
    READ TABLE mt_node INDEX node ASSIGNING <temp76>.
    sy-tabix = temp77.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    lv_name = <temp76>-name.
    lv_style = to_lower( attribute( node = node
                                          name = `style` ) ).

    " blanks that are meant: as they are
    IF style_value( style = lv_style
                    name  = `xfa-spacerun` ) = `yes`.
      result = replace( val  = literal( text_of( node ) )
                        sub  = zabapdoc_cl_adoc_pdf_font_std=>char( 160 )
                        with = ` `
                        occ  = 0 ).
      RETURN.
    ENDIF.

    " a tab: there are no tab stops, and the words do not run together
    IF style_value( style = lv_style
                    name  = `xfa-tab-count` ) IS NOT INITIAL.
      result = ` `.
      RETURN.
    ENDIF.

    lv_inner = rich_node( node ).
    IF lv_inner IS INITIAL.
      RETURN.
    ENDIF.

    lv_weight = style_value( style = lv_style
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
    lv_color = to_upper( style_value( style = lv_style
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
      DATA lv_colon TYPE i.

    IF style IS INITIAL.
      RETURN.
    ENDIF.
    SPLIT style AT `;` INTO TABLE lt_part.
    LOOP AT lt_part INTO lv_part.
      lv_colon = find( val = lv_part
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
                      sub  = zabapdoc_cl_adoc_pdf_font_std=>char( 160 )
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

    DATA temp144 LIKE sy-subrc.
    READ TABLE mt_note WITH KEY table_line = val TRANSPORTING NO FIELDS.
    temp144 = sy-subrc.
    IF NOT temp144 = 0.
      INSERT val INTO TABLE mt_note.
    ENDIF.

  ENDMETHOD.

  METHOD page_break.

    DATA ls_element TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.

    mv_breaks = mv_breaks + 1.
    ls_element-type = zabapdoc_cl_adoc_pdf_form=>cs_type-page_break.
    ls_element-name = |page_{ mv_breaks + 1 }|.
    ls_element-y = y.
    ls_element-hidden = context-hidden.
    IF index > 0 AND index <= lines( ms_form-t_element ).
      INSERT ls_element INTO ms_form-t_element INDEX index.
    ELSE.
      INSERT ls_element INTO TABLE ms_form-t_element.
    ENDIF.
    mv_page_top = y.

  ENDMETHOD.

  METHOD script_of.

    DATA lv_index TYPE i.
      FIELD-SYMBOLS <temp78> LIKE LINE OF mt_node.
      DATA temp79 LIKE sy-tabix.
      FIELD-SYMBOLS <temp145> LIKE LINE OF mt_node.
      DATA temp146 LIKE sy-tabix.
      FIELD-SYMBOLS <temp80> LIKE LINE OF mt_node.
      DATA temp81 LIKE sy-tabix.
        DATA lv_script TYPE i.
          DATA ls_found TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_script.
      FIELD-SYMBOLS <temp147> LIKE LINE OF mt_node.
      DATA temp148 LIKE sy-tabix.
    lv_index = node + 1.
    DO.
      temp79 = sy-tabix.
      READ TABLE mt_node INDEX node ASSIGNING <temp78>.
      sy-tabix = temp79.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      IF lv_index <= <temp78>-last.
      ELSE.
        EXIT.
      ENDIF.
      temp146 = sy-tabix.
      READ TABLE mt_node INDEX lv_index ASSIGNING <temp145>.
      sy-tabix = temp146.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      IF NOT ( <temp145>-name = `event` ).
        temp81 = sy-tabix.
        READ TABLE mt_node INDEX lv_index ASSIGNING <temp80>.
        sy-tabix = temp81.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
      ENDIF.
      IF <temp145>-name = `event` OR <temp80>-name = `calculate`.
        lv_script = child( node = lv_index
                                 name = `script` ).
        IF lv_script > 0.
          ls_found = script_text( text_of( lv_script ) ).
          IF ls_found IS NOT INITIAL.
            result = ls_found.
            result-node = lv_script.
            RETURN.
          ENDIF.
        ENDIF.
      ENDIF.
      temp148 = sy-tabix.
      READ TABLE mt_node INDEX lv_index ASSIGNING <temp147>.
      sy-tabix = temp148.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_index = <temp147>-last + 1.
    ENDDO.

  ENDMETHOD.

  METHOD script_text.

    TYPES:
      BEGIN OF ty_s_test,
        sub   TYPE string,
        empty TYPE abap_bool,
      END OF ty_s_test.

    TYPES temp18 TYPE STANDARD TABLE OF ty_s_test WITH DEFAULT KEY.
DATA lt_test  TYPE temp18.
    DATA ls_test  TYPE ty_s_test.
    DATA ls_first TYPE ty_s_test.
    DATA lv_at    TYPE i.
    DATA lv_pos   TYPE i.
    DATA lv_start TYPE i.
    DATA lv_token TYPE string.
    DATA lv_empty TYPE abap_bool.

    " as one line, in lower case, with this for $ and one kind of quote
    DATA lv_text TYPE string.
    DATA temp15 TYPE xsdboolean.
    DATA temp16 TYPE xsdboolean.
    DATA temp82 TYPE string_table.
    DATA temp149 LIKE temp82.
    DATA lv_twice LIKE LINE OF temp149.
    DATA temp150 LIKE lt_test.
    DATA temp151 LIKE LINE OF temp150.
      DATA temp17 TYPE xsdboolean.
    DATA lv_hidden TYPE i.
    DATA lv_visible TYPE i.
    lv_text = to_lower( val ).
    lv_text = replace( val  = lv_text
                       sub  = ` `
                       with = ``
                       occ  = 0 ).
    lv_text = replace( val  = lv_text
                       sub  = |\n|
                       with = ``
                       occ  = 0 ).
    lv_text = replace( val  = lv_text
                       sub  = |\r|
                       with = ``
                       occ  = 0 ).
    lv_text = replace( val  = lv_text
                       sub  = |\t|
                       with = ``
                       occ  = 0 ).
    lv_text = replace( val  = lv_text
                       sub  = `'`
                       with = `"`
                       occ  = 0 ).
    lv_text = replace( val  = lv_text
                       sub  = `$`
                       with = `this`
                       occ  = 0 ).
    lv_text = replace( val  = lv_text
                       sub  = `"invisible"`
                       with = `"hidden"`
                       occ  = 0 ).
    lv_text = replace( val  = lv_text
                       sub  = `"inactive"`
                       with = `"hidden"`
                       occ  = 0 ).

    " the numbers of the pages
    temp15 = boolc( find( val = lv_text
sub = `pagecount(` ) >= 0 OR find( val = lv_text
sub = `numpages` ) >= 0 ).
    result-pages = temp15.
    temp16 = boolc( find( val = lv_text
sub = `.page(` ) >= 0 OR find( val = lv_text
sub = `currentpage` ) >= 0
OR find( val = lv_text
sub = `abspage(` ) >= 0 ).
    result-page = temp16.
    IF result-page = abap_true OR result-pages = abap_true.
      RETURN.
    ENDIF.

    " it hides itself by one test of a value: empty, or filled - null or
    " an empty text is one test, said twice
    CLEAR temp82.
    INSERT `||this.rawvalue==""` INTO TABLE temp82.
    INSERT `||this.rawvalue===""` INTO TABLE temp82.
    INSERT `||this.rawvalue.length==0` INTO TABLE temp82.
    INSERT `&&this.rawvalue!=""` INTO TABLE temp82.
    INSERT `&&this.rawvalue!==""` INTO TABLE temp82.
    INSERT `&&this.rawvalue.length>0` INTO TABLE temp82.
    temp149 = temp82.
    LOOP AT temp149
         INTO lv_twice.
      lv_text = replace( val  = lv_text
                         sub  = lv_twice
                         with = ``
                         occ  = 0 ).
    ENDLOOP.
    IF find( val = lv_text
             sub = `&&` ) >= 0 OR find( val = lv_text
                                        sub = `||` ) >= 0.
      RETURN.
    ENDIF.
    CLEAR temp150.
    CLEAR temp151.
    temp151-sub = `.rawvalue==null`.
    temp151-empty = abap_true.
    INSERT temp151 INTO TABLE temp150.
    CLEAR temp151.
    temp151-sub = `.rawvalue===null`.
    temp151-empty = abap_true.
    INSERT temp151 INTO TABLE temp150.
    CLEAR temp151.
    temp151-sub = `.rawvalue==""`.
    temp151-empty = abap_true.
    INSERT temp151 INTO TABLE temp150.
    CLEAR temp151.
    temp151-sub = `.rawvalue===""`.
    temp151-empty = abap_true.
    INSERT temp151 INTO TABLE temp150.
    CLEAR temp151.
    temp151-sub = `.isnull`.
    temp151-empty = abap_true.
    INSERT temp151 INTO TABLE temp150.
    CLEAR temp151.
    temp151-sub = `==null`.
    temp151-empty = abap_true.
    INSERT temp151 INTO TABLE temp150.
    CLEAR temp151.
    temp151-sub = `===null`.
    temp151-empty = abap_true.
    INSERT temp151 INTO TABLE temp150.
    CLEAR temp151.
    temp151-sub = `==""`.
    temp151-empty = abap_true.
    INSERT temp151 INTO TABLE temp150.
    CLEAR temp151.
    temp151-sub = `.rawvalue!=null`.
    INSERT temp151 INTO TABLE temp150.
    CLEAR temp151.
    temp151-sub = `.rawvalue!==null`.
    INSERT temp151 INTO TABLE temp150.
    CLEAR temp151.
    temp151-sub = `.rawvalue!=""`.
    INSERT temp151 INTO TABLE temp150.
    CLEAR temp151.
    temp151-sub = `.rawvalue!==""`.
    INSERT temp151 INTO TABLE temp150.
    CLEAR temp151.
    temp151-sub = `.rawvalue<>null`.
    INSERT temp151 INTO TABLE temp150.
    CLEAR temp151.
    temp151-sub = `.rawvalue<>""`.
    INSERT temp151 INTO TABLE temp150.
    CLEAR temp151.
    temp151-sub = `!=null`.
    INSERT temp151 INTO TABLE temp150.
    CLEAR temp151.
    temp151-sub = `!==null`.
    INSERT temp151 INTO TABLE temp150.
    CLEAR temp151.
    temp151-sub = `<>null`.
    INSERT temp151 INTO TABLE temp150.
    CLEAR temp151.
    temp151-sub = `!=""`.
    INSERT temp151 INTO TABLE temp150.
    CLEAR temp151.
    temp151-sub = `<>""`.
    INSERT temp151 INTO TABLE temp150.
    CLEAR temp151.
    temp151-sub = `hasvalue(`.
    INSERT temp151 INTO TABLE temp150.
    lt_test = temp150.
    lv_at = -1.
    LOOP AT lt_test INTO ls_test.
      lv_pos = find( val = lv_text
                     sub = ls_test-sub ).
      IF lv_pos >= 0 AND ( lv_at < 0 OR lv_pos < lv_at ).
        lv_at = lv_pos.
        ls_first = ls_test.
      ENDIF.
    ENDLOOP.
    IF lv_at < 0.
      RETURN.
    ENDIF.
    lv_empty = ls_first-empty.

    " whose value: what is written in front of the test, or in the brackets
    lv_start = lv_at.
    IF ls_first-sub = `hasvalue(`.
      lv_pos = find( val = lv_text
                     sub = `)`
                     off = lv_at ).
      IF lv_pos < 0.
        RETURN.
      ENDIF.
      lv_token = substring( val = lv_text
                            off = lv_at + 9
                            len = lv_pos - lv_at - 9 ).
      " ... == 0: it has none
      IF strlen( lv_text ) >= lv_pos + 4 AND substring( val = lv_text
                                                        off = lv_pos + 1
                                                        len = 3 ) = `==0`.
        lv_empty = abap_true.
      ENDIF.
    ELSE.
      WHILE lv_start > 0 AND contains( val = `abcdefghijklmnopqrstuvwxyz0123456789_.`
                                       sub = substring( val = lv_text
                                                        off = lv_start - 1
                                                        len = 1 ) ).
        lv_start = lv_start - 1.
      ENDWHILE.
      lv_token = substring( val = lv_text
                            off = lv_start
                            len = lv_at - lv_start ).
    ENDIF.
    " not ..., !...: the other way round
    IF ( lv_start >= 1 AND substring( val = lv_text
                                      off = lv_start - 1
                                      len = 1 ) = `!` )
        OR ( lv_start >= 3 AND substring( val = lv_text
                                          off = lv_start - 3
                                          len = 3 ) = `not` ).
      temp17 = boolc( lv_empty = abap_false ).
      lv_empty = temp17.
    ENDIF.
    IF strlen( lv_token ) > 9 AND substring( val = lv_token
                                             off = strlen( lv_token ) - 9 ) = `.rawvalue`.
      lv_token = substring( val = lv_token
                            len = strlen( lv_token ) - 9 ).
    ENDIF.
    IF lv_token = `this` OR lv_token = `this.rawvalue`.
      lv_token = `$`.
    ELSEIF lv_token IS INITIAL.
      " what a call returns
      RETURN.
    ELSE.
      " this.NAME, form1.page1.NAME: the name
      lv_token = segment( val   = lv_token
                          index = -1
                          sep   = `.` ).
      IF lv_token IS INITIAL OR lv_token = `this` OR lv_token CN `abcdefghijklmnopqrstuvwxyz0123456789_`.
        RETURN.
      ENDIF.
    ENDIF.

    " what follows the test: hidden when empty - or shown when filled
    lv_hidden = find( val = lv_text
                            sub = `this.presence="hidden"`
                            off = lv_at ).
    lv_visible = find( val = lv_text
                             sub = `this.presence="visible"`
                             off = lv_at ).
    IF lv_empty = abap_true.
      IF lv_hidden >= 0 AND ( lv_visible < 0 OR lv_hidden < lv_visible ).
        result-empty = lv_token.
      ENDIF.
    ELSEIF lv_visible >= 0 AND lv_hidden > lv_visible.
      result-empty = lv_token.
    ELSEIF lv_visible >= 0 AND lv_hidden < 0.
      result-empty = lv_token.
      result-shows = abap_true.
    ENDIF.

  ENDMETHOD.

  METHOD dash_of.

    DATA lv_width TYPE f.

    IF node = 0.
      RETURN.
    ENDIF.
    " the thickness in mm, half a point without one
    lv_width = points( attribute( node = node
                                  name = `thickness` ) ).
    IF lv_width <= 0.
      lv_width = 1.
      lv_width = lv_width / 2.
    ENDIF.
    lv_width = lv_width * 254 / 720.
    CASE attribute( node = node
                    name = `stroke` ).
      WHEN `dashed` OR `dashDot` OR `dashDotDot`.
        result = nmax( val1 = 1
                       val2 = lv_width * 3 ).
      WHEN `dotted`.
        result = nmax( val1 = '0.4'
                       val2 = lv_width ).
    ENDCASE.

  ENDMETHOD.

  METHOD check_box.

    DATA ls_element TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    DATA lv_side    TYPE f.
    DATA lv_y       TYPE f.
    DATA lv_size    TYPE f.
    DATA lv_text TYPE string.
    DATA lt_item TYPE string_table.
    DATA lv_on TYPE string.
      FIELD-SYMBOLS <temp152> LIKE LINE OF lt_item.
      DATA temp153 LIKE sy-tabix.

    " the box: ten points when the template gives no size, in the middle
    " of the height of the field
    lv_side = length( attribute( node = node
                                 name = `size` ) ).
    IF lv_side <= 0.
      lv_side = length( `10pt` ).
    ENDIF.
    IF box-h > 0 AND lv_side > box-h.
      lv_side = box-h.
    ENDIF.
    lv_y = box-y.
    IF box-h > lv_side.
      lv_y = lv_y + ( box-h - lv_side ) / 2.
    ENDIF.
    ls_element-type = zabapdoc_cl_adoc_pdf_form=>cs_type-rect.
    ls_element-name = |{ object-name }_box|.
    ls_element-w = lv_side.
    ls_element-h = lv_side.
    IF attribute( node = node
                  name = `shape` ) = `round`.
      ls_element-radius = lv_side / 2.
    ENDIF.
    add( element = ls_element
         frame   = object-frame
         dx      = box-x
         dy      = lv_y ).

    " the mark: when the field it is bound to has the value the box is on
    " with - filled, when the template names no value; of one that is bound
    " to nothing, when the template checks it
    lv_text = condense( text ).
    lt_item = items_of( object-node ).
    lv_on = ``.
    IF lt_item IS NOT INITIAL.
      temp153 = sy-tabix.
      READ TABLE lt_item INDEX 1 ASSIGNING <temp152>.
      sy-tabix = temp153.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_on = <temp152>.
    ENDIF.
    CLEAR ls_element.
    IF strlen( lv_text ) > 2 AND substring( val = lv_text
                                            len = 1 ) = `{`.
      ls_element-condition = segment( val   = substring( val = lv_text
                                                         off = 1
                                                         len = strlen( lv_text ) - 2 )
                                      index = 1
                                      sep   = `:` ).
      IF lv_on IS INITIAL.
        note( |{ object-name }: a check box - it is checked when { ls_element-condition } is filled| ).
      ELSE.
        ls_element-condition = |{ ls_element-condition }={ lv_on }|.
      ENDIF.
    ELSEIF lv_text IS INITIAL OR ( lv_on IS INITIAL AND lv_text = `0` ) OR ( lv_on IS NOT INITIAL AND lv_text <> lv_on ).
      RETURN.
    ENDIF.
    lv_size = lv_side * 720 / 254 * 4 / 5.
    ls_element-type = zabapdoc_cl_adoc_pdf_form=>cs_type-text.
    ls_element-name = object-name.
    ls_element-text = `X`.
    ls_element-font = `Helvetica-Bold`.
    ls_element-size = rounded( lv_size ).
    ls_element-align = `C`.
    ls_element-w = lv_side.
    add( element = ls_element
         frame   = object-frame
         dx      = box-x
         dy      = lv_y + ( lv_side - lv_size * 5 / 4 * 254 / 720 ) / 2 ).

  ENDMETHOD.

  METHOD parameters.
      DATA lv_index LIKE sy-tabix.
      DATA lv_name TYPE string.
      DATA lv_type TYPE string.
      DATA temp154 LIKE sy-subrc.
      DATA temp155 LIKE sy-tabix.
        DATA temp156 TYPE zabapdoc_cl_adoc_pdf_source=>ty_s_typed.

    LOOP AT mt_node TRANSPORTING NO FIELDS WHERE name = `SFPIOPAR` OR name = `SFPGDATA`.
      lv_index = sy-tabix.
      lv_name = to_upper( condense( text_of( child( node = lv_index
                                                          name = `NAME` ) ) ) ).
      lv_type = to_lower( condense( text_of( child( node = lv_index
                                                          name = `TYPENAME` ) ) ) ).
      " a type: no reference, no LIKE
      IF lv_name IS INITIAL OR lv_type IS INITIAL
          OR to_upper( condense( text_of( child( node = lv_index
                                                 name = `TYPING` ) ) ) ) <> `TYPE`.
        CONTINUE.
      ENDIF.
      temp155 = sy-tabix.
      READ TABLE result WITH KEY name = lv_name TRANSPORTING NO FIELDS.
      temp154 = sy-subrc.
      sy-tabix = temp155.
      IF NOT temp154 = 0.
        CLEAR temp156.
        temp156-name = lv_name.
        temp156-type = lv_type.
        INSERT temp156 INTO TABLE result.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD data_nodes.

    DATA ls_node TYPE ty_s_data_node.

    " the objects of the heap: each has an id and, as a node of the
    " context, the part CL_FP_NODE with its name and its parent
    FIELD-SYMBOLS <node> LIKE LINE OF mt_node.
      DATA lv_index LIKE sy-tabix.
      DATA lv_base TYPE i.
      DATA temp18 TYPE xsdboolean.
      DATA lv_inner TYPE i.
        FIELD-SYMBOLS <temp157> LIKE LINE OF mt_node.
        DATA temp158 LIKE sy-tabix.
    LOOP AT mt_node ASSIGNING <node>.
      lv_index = sy-tabix.
      lv_base = child( node = lv_index
                             name = `CL_FP_NODE` ).
      IF lv_base = 0.
        CONTINUE.
      ENDIF.
      CLEAR ls_node.
      ls_node-id = attribute( node = lv_index
                              name = `id` ).
      ls_node-name = to_upper( condense( text_of( child( node = lv_base
                                                         name = `NAME` ) ) ) ).
      ls_node-parent = replace( val  = attribute( node = child( node = lv_base
                                                                name = `PARENT` )
                                                  name = `href` )
                                sub  = `#`
                                with = `` ).
      temp18 = boolc( <node>-name = `CL_FP_CONTEXT` ).
      ls_node-root = temp18.
      lv_inner = lv_index + 1.
      WHILE lv_inner <= <node>-last.
        temp158 = sy-tabix.
        READ TABLE mt_node INDEX lv_inner ASSIGNING <temp157>.
        sy-tabix = temp158.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        IF <temp157>-name = `FIELD`.
          ls_node-field = to_upper( condense( text_of( lv_inner ) ) ).
          EXIT.
        ENDIF.
        lv_inner = lv_inner + 1.
      ENDWHILE.
      INSERT ls_node INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD types.

    DATA lt_name   TYPE string_table.
    DATA lt_inside TYPE string_table.
    DATA lv_name   TYPE string.
    DATA lv_plain  TYPE abap_bool.
    DATA lv_more   TYPE abap_bool.

    " what the form names: the first name of every path
    FIELD-SYMBOLS <field> LIKE LINE OF mt_field.
      DATA temp159 LIKE sy-subrc.
    DATA temp160 TYPE string.
    DATA lv_interface LIKE temp160.
    DATA lo_interface TYPE REF TO zabapdoc_cl_adoc_pdf_xdp.
    DATA lt_parameter TYPE zabapdoc_cl_adoc_pdf_source=>ty_t_typed.
    DATA temp161 TYPE string.
    DATA lv_context LIKE temp161.
        DATA temp162 LIKE sy-subrc.
          FIELD-SYMBOLS <temp163> LIKE LINE OF lt_parameter.
          DATA temp164 LIKE sy-tabix.
    DATA lo_context TYPE REF TO zabapdoc_cl_adoc_pdf_xdp.
    DATA lt_node TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_t_data_node.
    FIELD-SYMBOLS <root> LIKE LINE OF lt_node.
    FIELD-SYMBOLS <top> LIKE LINE OF lt_node.
      DATA temp165 LIKE sy-subrc.
      DATA temp84 LIKE sy-subrc.
      DATA temp85 LIKE sy-subrc.
      DATA lv_parameter TYPE string.
      DATA temp166 LIKE sy-subrc.
      DATA lv_type TYPE zabapdoc_cl_adoc_pdf_source=>ty_s_typed-type.
      FIELD-SYMBOLS <temp86> LIKE LINE OF lt_parameter.
      DATA temp87 LIKE sy-tabix.
        FIELD-SYMBOLS <inner> LIKE LINE OF lt_node.
          DATA temp167 LIKE sy-subrc.
          DATA temp88 LIKE sy-subrc.
          DATA temp89 LIKE sy-subrc.
          DATA lv_parent TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_data_node-field.
          FIELD-SYMBOLS <temp90> LIKE LINE OF lt_node.
          DATA temp91 LIKE sy-tabix.
      DATA temp168 TYPE zabapdoc_cl_adoc_pdf_source=>ty_s_typed.
    LOOP AT mt_field ASSIGNING <field> WHERE parent IS INITIAL.
      lv_name = segment( val   = <field>-path
                         index = 1
                         sep   = `-` ).
      READ TABLE lt_name WITH KEY table_line = lv_name TRANSPORTING NO FIELDS.
      temp159 = sy-subrc.
      IF NOT temp159 = 0.
        INSERT lv_name INTO TABLE lt_name.
      ENDIF.
    ENDLOOP.

    temp160 = interface.
    lv_interface = temp160.
    IF find( val = lv_interface
             sub = `<abapGit` ) < 0.
      note( `the interface is no file of abapGit (.sfpi.xml): the form has no types` ).
      RETURN.
    ENDIF.
    CREATE OBJECT lo_interface TYPE zabapdoc_cl_adoc_pdf_xdp.
    lo_interface->parse( val  = lv_interface
                         root = `abapGit` ).
    lt_parameter = lo_interface->parameters( ).

    " without a context: what the form names is what the interface has
    temp161 = context.
    lv_context = temp161.
    IF find( val = lv_context
             sub = `<abapGit` ) < 0.
      LOOP AT lt_name INTO lv_name.
        READ TABLE lt_parameter WITH KEY name = lv_name TRANSPORTING NO FIELDS.
        temp162 = sy-subrc.
        IF temp162 = 0.
          temp164 = sy-tabix.
          READ TABLE lt_parameter WITH KEY name = lv_name ASSIGNING <temp163>.
          sy-tabix = temp164.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          INSERT <temp163> INTO TABLE result.
        ENDIF.
      ENDLOOP.
      RETURN.
    ENDIF.

    CREATE OBJECT lo_context TYPE zabapdoc_cl_adoc_pdf_xdp.
    lo_context->parse( val  = lv_context
                       root = `abapGit` ).
    lt_node = lo_context->data_nodes( ).
    LOOP AT lt_node ASSIGNING <root> WHERE root = abap_true.
      EXIT.
    ENDLOOP.
    IF <root> IS NOT ASSIGNED.
      RETURN.
    ENDIF.

    LOOP AT lt_node ASSIGNING <top> WHERE parent = <root>-id AND field IS NOT INITIAL.
      READ TABLE lt_name WITH KEY table_line = <top>-name TRANSPORTING NO FIELDS.
      temp165 = sy-subrc.
      IF NOT ( NOT temp165 = 0 ).
        temp85 = sy-subrc.
        READ TABLE result WITH KEY name = <top>-name TRANSPORTING NO FIELDS.
        temp84 = sy-subrc.
        sy-subrc = temp85.
      ENDIF.
      IF NOT temp165 = 0 OR temp84 = 0.
        CONTINUE.
      ENDIF.
      " the field of the interface: a parameter, or a component of one
      lv_parameter = segment( val   = <top>-field
                                    index = 1
                                    sep   = `-` ).
      READ TABLE lt_parameter WITH KEY name = lv_parameter TRANSPORTING NO FIELDS.
      temp166 = sy-subrc.
      IF NOT temp166 = 0.
        CONTINUE.
      ENDIF.
      temp87 = sy-tabix.
      READ TABLE lt_parameter WITH KEY name = lv_parameter ASSIGNING <temp86>.
      sy-tabix = temp87.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_type = <temp86>-type.
      IF strlen( <top>-field ) > strlen( lv_parameter ).
        lv_type = lv_type && to_lower( substring( val = <top>-field
                                                  off = strlen( lv_parameter ) ) ).
      ENDIF.

      " what it holds has the names of its type, or the type is no help:
      " a node that is renamed is a name the type does not have
      lv_plain = abap_true.
      CLEAR lt_inside.
      INSERT <top>-id INTO TABLE lt_inside.
      lv_more = abap_true.
      WHILE lv_more = abap_true.
        lv_more = abap_false.
        LOOP AT lt_node ASSIGNING <inner> WHERE field IS NOT INITIAL.
          READ TABLE lt_inside WITH KEY table_line = <inner>-id TRANSPORTING NO FIELDS.
          temp167 = sy-subrc.
          IF NOT ( temp167 = 0 ).
            temp89 = sy-subrc.
            READ TABLE lt_inside WITH KEY table_line = <inner>-parent TRANSPORTING NO FIELDS.
            temp88 = sy-subrc.
            sy-subrc = temp89.
          ENDIF.
          IF temp167 = 0 OR NOT temp88 = 0.
            CONTINUE.
          ENDIF.
          INSERT <inner>-id INTO TABLE lt_inside.
          lv_more = abap_true.
          temp91 = sy-tabix.
          READ TABLE lt_node WITH KEY id = <inner>-parent ASSIGNING <temp90>.
          sy-tabix = temp91.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          lv_parent = <temp90>-field.
          IF lv_parent IS NOT INITIAL AND <inner>-field <> |{ lv_parent }-{ <inner>-name }|.
            lv_plain = abap_false.
          ENDIF.
        ENDLOOP.
      ENDWHILE.
      IF lv_plain = abap_false.
        note( |{ <top>-name }: the context names what it holds differently than the type { lv_type
              } does - it is declared as texts| ).
        CONTINUE.
      ENDIF.
      CLEAR temp168.
      temp168-name = <top>-name.
      temp168-type = lv_type.
      INSERT temp168 INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD field_add.

    DATA ls_field TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_field.
    DATA temp169 LIKE sy-subrc.

    IF path IS INITIAL.
      RETURN.
    ENDIF.
    ls_field-path = path.
    ls_field-kind = kind.
    " inside a row a value is a column of its table
    IF context-source IS NOT INITIAL AND kind <> zabapdoc_cl_adoc_pdf_form=>cs_field_kind-table.
      ls_field-kind = zabapdoc_cl_adoc_pdf_form=>cs_field_kind-column.
      ls_field-parent = context-source.
    ENDIF.
    READ TABLE mt_field WITH KEY path = ls_field-path kind = ls_field-kind parent = ls_field-parent TRANSPORTING NO FIELDS.
    temp169 = sy-subrc.
    IF NOT temp169 = 0.
      INSERT ls_field INTO TABLE mt_field.
    ENDIF.

  ENDMETHOD.

  METHOD scripts.

    DATA lt_owner TYPE ty_t_id.
    DATA lv_index TYPE i.
    DATA lv_top   TYPE i.
    DATA lv_name  TYPE string.

    FIELD-SYMBOLS <node> LIKE LINE OF mt_node.
        FIELD-SYMBOLS <temp170> LIKE LINE OF lt_owner.
        DATA temp171 LIKE sy-tabix.
          DATA temp172 TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_id.
          DATA temp173 LIKE sy-subrc.
          DATA temp174 LIKE sy-tabix.
              FIELD-SYMBOLS <temp175> LIKE LINE OF lt_owner.
              DATA temp176 LIKE sy-tabix.
    LOOP AT mt_node ASSIGNING <node>.
      lv_index = sy-tabix.
      " what has ended is no owner any more
      lv_top = lines( lt_owner ).
      WHILE lv_top > 0.
        temp171 = sy-tabix.
        READ TABLE lt_owner INDEX lv_top ASSIGNING <temp170>.
        sy-tabix = temp171.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        IF <temp170>-node >= lv_index.
          EXIT.
        ENDIF.
        DELETE lt_owner INDEX lv_top.
        lv_top = lv_top - 1.
      ENDWHILE.
      CASE <node>-name.
        WHEN `subform` OR `field` OR `draw` OR `exclGroup` OR `area`.
          CLEAR temp172.
          temp172-id = attribute( node = lv_index name = `name` ).
          temp172-node = <node>-last.
          INSERT temp172 INTO TABLE lt_owner.
        WHEN `script`.
          lv_name = condense( text_of( lv_index ) ).
          IF lv_name IS NOT INITIAL.
            temp174 = sy-tabix.
            READ TABLE mt_script WITH KEY table_line = lv_index TRANSPORTING NO FIELDS.
            temp173 = sy-subrc.
            sy-tabix = temp174.
          ENDIF.
          IF lv_name IS NOT INITIAL AND NOT temp173 = 0.
            CLEAR lv_name.
            lv_top = lines( lt_owner ).
            IF lv_top > 0.
              temp176 = sy-tabix.
              READ TABLE lt_owner INDEX lv_top ASSIGNING <temp175>.
              sy-tabix = temp176.
              IF sy-subrc <> 0.
                ASSERT 1 = 0.
              ENDIF.
              lv_name = <temp175>-id.
            ENDIF.
            note( |{ lv_name }: its script is not taken over| ).
          ENDIF.
      ENDCASE.
    ENDLOOP.

  ENDMETHOD.

ENDCLASS.
