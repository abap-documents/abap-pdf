CLASS zabapdoc_cl_adoc_pdf_html DEFINITION
  PUBLIC
  FINAL
  CREATE PRIVATE.

  PUBLIC SECTION.

    " Simple HTML as the input of a document: a text that is there as HTML
    " already - a long text, a mail, what an editor of a web page wrote -
    " is flowed into a layout, with its headings, paragraphs, lists and
    " tables.
    "
    "   DATA(lv_file) = zabapdoc_cl_adoc_pdf_html=>render(
    "       `<h1>Hello</h1><p>A <b>bold</b> word.</p><ul><li>one</li><li>two</li></ul>` ).
    "
    " What is read: h1 to h6, p, div, br, hr, b / strong, i / em, u, a (its
    " text, underlined - no link), span and font with a colour, ul / ol /
    " li, table with caption, tr, th and td (the text of its cells; one
    " over several columns or rows has it in the first of them), img with a
    " data: address (PNG or JPEG in base64), as large as the room between
    " the margins at most. Of the styles: color (a name, #RRGGBB, rgb( )),
    " text-align, page-break-before: always; of the attributes: align,
    " dir="rtl", width and height of an image, alt, colspan and rowspan;
    " of the entities those of HTML 4. head, style, script and
    " comments are skipped, an unknown element is its content, and a tag
    " that is never closed ends with the block it is in. It is no browser:
    " no style sheets, no font sizes, no floats, no nested tables.
    "
    " In a tagged document (PDF/UA) the headings, paragraphs, lists,
    " tables and images with an alt text are that in the structure too.

    "! The PDF file of an HTML text
    "! @parameter val         | the HTML
    "! @parameter format      | A3, A4, A5, LETTER or LEGAL, or a size in mm as `80x62`
    "! @parameter orientation | P portrait, L landscape
    "! @parameter margin      | the margin on every side, in mm
    "! @parameter size        | the font size of the text in points; the
    "!                          headings are larger by their level
    "! @parameter font        | the bytes of a TrueType or OpenType file for
    "!                          everything; Helvetica without it - Western
    "!                          European characters only
    "! @parameter title       | the title of the document; the title
    "!                          element of the HTML without it
    "! @parameter language    | its language, `en` or `it-IT`
    "! @parameter pdfua       | a tagged PDF that is PDF/UA-1 - needs a font,
    "!                          a title and a language
    CLASS-METHODS render
      IMPORTING
        val           TYPE clike
        format        TYPE clike DEFAULT `A4`
        orientation   TYPE clike DEFAULT `P`
        margin        TYPE numeric DEFAULT 20
        size          TYPE numeric DEFAULT 10
        font          TYPE xstring OPTIONAL
        title         TYPE clike OPTIONAL
        language      TYPE clike OPTIONAL
        pdfua         TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE xstring.

    "! Flow an HTML text into a layout, where its cursor is; the margins
    "! are the layout's, and its font is the one given here afterwards
    "! @parameter pdf    | the document of the layout
    "! @parameter layout | the layout
    "! @parameter val    | the HTML
    "! @parameter font   | the font of the text; its bold and italic cuts
    "!                     are the layout's (set_font_styles), or those of
    "!                     a standard font
    "! @parameter size   | the font size of the text in points
    "! @parameter color  | the colour of the text, RRGGBB
    "! @parameter align  | L, C, R or J, where the HTML says nothing
    "! @parameter rtl    | from right to left where the HTML says nothing:
    "!                     the tables are mirrored, the text ends at the right
    CLASS-METHODS flow
      IMPORTING
        pdf    TYPE REF TO zabapdoc_cl_adoc_pdf
        layout TYPE REF TO zabapdoc_cl_adoc_pdf_layout
        val    TYPE clike
        font   TYPE REF TO zabapdoc_if_adoc_pdf_font
        size   TYPE numeric DEFAULT 10
        color  TYPE clike DEFAULT `000000`
        align  TYPE clike DEFAULT `L`
        rtl    TYPE abap_bool DEFAULT abap_false.

    "! A text as text of HTML: its ampersands and angle brackets as
    "! entities - for a value that is put into HTML and must not be read
    "! as a tag
    CLASS-METHODS html_text
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! What an HTML text says, without its tags: the text of every block
    "! on a line of its own - for a place that shows text only, a list, a
    "! preview
    CLASS-METHODS plain_text
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

  PROTECTED SECTION.

  PRIVATE SECTION.

    " an element that is open: what it changed, to put it back when it ends
    TYPES:
      BEGIN OF ty_s_open,
        name    TYPE string,
        "! a block: it ends the line before it and after it
        block   TYPE abap_bool,
        "! how many pieces of markup it opened
        markup  TYPE i,
        align   TYPE string,
        rtl     TYPE abap_bool,
        size    TYPE f,
        tag     TYPE string,
        heading TYPE abap_bool,
        "! a list: the margin it moved
        indent  TYPE f,
        "! an item of a list, open in the structure
        item    TYPE abap_bool,
      END OF ty_s_open.
    TYPES:
      BEGIN OF ty_s_list,
        ordered TYPE abap_bool,
        count   TYPE i,
        "! the body of the item that is open is open in the structure
        body    TYPE abap_bool,
        "! from right to left: the right margin is the one it moved
        right   TYPE abap_bool,
      END OF ty_s_list.

    DATA mo_pdf     TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA mo_layout  TYPE REF TO zabapdoc_cl_adoc_pdf_layout.
    DATA mo_font    TYPE REF TO zabapdoc_if_adoc_pdf_font.
    "! points per unit of the document
    DATA mv_scale   TYPE f.
    "! the font size of the text, and of the block that is open
    DATA mv_size    TYPE f.
    DATA mv_block   TYPE f.
    DATA mv_color   TYPE string.
    DATA mv_align   TYPE string.
    DATA mv_rtl     TYPE abap_bool.
    "! what the block is in the structure, and whether it is a heading
    DATA mv_tag     TYPE string.
    DATA mv_heading TYPE abap_bool.
    "! the line so far, as text with the markup of the layout
    DATA mv_inline  TYPE string.
    "! it has text; a blank is due before the next word; a line just began
    DATA mv_text    TYPE abap_bool.
    DATA mv_blank   TYPE abap_bool.
    DATA mv_fresh   TYPE abap_bool.
    "! the line feeds that are written when a text follows them
    DATA mv_breaks  TYPE i.
    "! the markup that is open, innermost last: b, i, u, color=RRGGBB
    DATA mt_markup  TYPE string_table.
    TYPES temp1_46bcd14f8d TYPE STANDARD TABLE OF ty_s_open WITH DEFAULT KEY.
DATA mt_open    TYPE temp1_46bcd14f8d.
    TYPES temp2_46bcd14f8d TYPE STANDARD TABLE OF ty_s_list WITH DEFAULT KEY.
DATA mt_list    TYPE temp2_46bcd14f8d.
    "! the number or bullet of the item that starts with the next line
    DATA mv_label   TYPE string.
    "! the space due before the next block, in points; nothing was drawn yet
    DATA mv_gap     TYPE f.
    DATA mv_drawn   TYPE abap_bool.
    "! inside head, style, script or title: how deep
    DATA mv_skip    TYPE i.
    DATA mv_in_title TYPE abap_bool.
    DATA mv_title   TYPE string.
    "! inside a table: how deep, its rows, the row and the cell that are open
    DATA mv_table       TYPE i.
    DATA mv_table_rtl   TYPE abap_bool.
    DATA mt_row         TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_text_row.
    DATA mt_title       TYPE string_table.
    DATA mt_cell        TYPE string_table.
    DATA mt_column_align TYPE string_table.
    DATA mv_cell        TYPE string.
    DATA mv_cell_open   TYPE abap_bool.
    DATA mv_row_open    TYPE abap_bool.
    DATA mv_row_head    TYPE abap_bool.
    "! the columns and rows the open cell takes; of every column, how many
    "! of the rows to come a cell above reaches down to
    DATA mv_colspan     TYPE i.
    DATA mv_rowspan     TYPE i.
    TYPES temp3_46bcd14f8d TYPE STANDARD TABLE OF i WITH DEFAULT KEY.
DATA mt_rowspan     TYPE temp3_46bcd14f8d.
    DATA mv_caption     TYPE string.
    DATA mv_in_caption  TYPE abap_bool.

    "! in mt_column_align: no cell has started in this column so far
    CONSTANTS c_no_cell TYPE string VALUE `-`.

    "! Read the HTML: its tags and the texts between them
    METHODS parse
      IMPORTING
        html TYPE string.

    METHODS open_tag
      IMPORTING
        name  TYPE string
        attrs TYPE string.

    METHODS close_tag
      IMPORTING
        name TYPE string.

    METHODS text_node
      IMPORTING
        val TYPE string.

    "! An element of a table: its rows and cells
    METHODS table_tag
      IMPORTING
        name  TYPE string
        attrs TYPE string
        close TYPE abap_bool.

    "! Write the line so far as a paragraph of the layout
    METHODS flush.

    "! A line feed inside a block
    METHODS line_break.

    "! The space that is due before a block
    METHODS gap.

    "! The innermost element that is open ends
    METHODS pop.

    "! The markup that is open, as opening and as closing tags
    METHODS openers
      RETURNING
        VALUE(result) TYPE string.

    METHODS closers
      RETURNING
        VALUE(result) TYPE string.

    "! What a block says about itself: its alignment, its direction, a
    "! page break before it
    METHODS block_attributes
      IMPORTING
        attrs TYPE string.

    METHODS image
      IMPORTING
        attrs TYPE string.

    "! The number or the bullet of the item that is open, in the margin
    METHODS item_label.

    "! An item that starts with no text - a table, an image, a list: its
    "! number or bullet, and its body in the structure
    METHODS item_body.

    "! The item of the innermost list ends where the next one starts
    METHODS item_end.

    "! Where a tag ends: its `>`, not one inside a value in quotes; -1
    "! when it does not end
    "! @parameter off | where the tag starts
    CLASS-METHODS tag_end
      IMPORTING
        html          TYPE string
        off           TYPE i
      RETURNING
        VALUE(result) TYPE i.

    "! How many columns or rows a cell takes: 1 to 1000
    CLASS-METHODS span_value
      IMPORTING
        attrs         TYPE string
        name          TYPE string
      RETURNING
        VALUE(result) TYPE i.

    METHODS cell_end.

    METHODS row_end.

    METHODS table_end.

    "! The bold cut of the font, for the header row of a table
    METHODS bold_font
      RETURNING
        VALUE(result) TYPE REF TO zabapdoc_if_adoc_pdf_font.

    "! The value of an attribute of a tag; empty when it has none
    CLASS-METHODS attribute
      IMPORTING
        attrs         TYPE string
        name          TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! The value of a property of a style attribute, in lower case
    CLASS-METHODS style_value
      IMPORTING
        style         TYPE string
        name          TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! A colour of HTML as RRGGBB; empty for one that is not known
    CLASS-METHODS color_value
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! A colour rgb( ) or rgba( ) as RRGGBB; empty for one that is none
    CLASS-METHODS color_rgb
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! The alignment a tag asks for: L, C, R, J or nothing
    CLASS-METHODS align_value
      IMPORTING
        attrs         TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! A text with its entities as the characters they stand for
    CLASS-METHODS entities
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! A text with every run of blanks, tabs and line feeds as one blank -
    "! also at its start and its end
    CLASS-METHODS collapse
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! Whether an element is a block: it starts a line of its own
    CLASS-METHODS is_block
      IMPORTING
        name          TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

ENDCLASS.



CLASS zabapdoc_cl_adoc_pdf_html IMPLEMENTATION.

  METHOD render.

    DATA lo_font TYPE REF TO zabapdoc_if_adoc_pdf_font.

    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_layout TYPE REF TO zabapdoc_cl_adoc_pdf_layout.
    DATA lo_html TYPE REF TO zabapdoc_cl_adoc_pdf_html.
    DATA temp10 TYPE string.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( unit        = `mm`
                                                 format      = format
                                                 orientation = orientation ).
    IF language IS NOT INITIAL.
      lo_pdf->set_language( language ).
    ENDIF.
    IF pdfua = abap_true.
      lo_pdf->set_pdfua( ).
    ENDIF.
    IF font IS INITIAL.
      lo_font = lo_pdf->font( `Helvetica` ).
    ELSE.
      lo_font = lo_pdf->font_ttf( font ).
    ENDIF.

    CREATE OBJECT lo_layout TYPE zabapdoc_cl_adoc_pdf_layout EXPORTING PDF = lo_pdf.
    lo_layout->set_margins( left   = margin
                            top    = margin
                            right  = margin
                            bottom = margin ).

    CREATE OBJECT lo_html TYPE zabapdoc_cl_adoc_pdf_html.
    lo_html->mo_pdf = lo_pdf.
    lo_html->mo_layout = lo_layout.
    lo_html->mo_font = lo_font.
    lo_html->mv_scale = lo_pdf->scale( ).
    lo_html->mv_size = size.
    lo_html->mv_block = size.
    lo_html->mv_color = `000000`.
    lo_html->mv_align = `L`.
    lo_html->mv_tag = `P`.
    temp10 = val.
    lo_html->parse( temp10 ).

    " the title of the document: the one asked for, or the one of the HTML
    IF title IS NOT INITIAL.
      lo_pdf->set_info( title = title ).
    ELSEIF lo_html->mv_title IS NOT INITIAL.
      lo_pdf->set_info( title = lo_html->mv_title ).
    ENDIF.

    lo_layout->page( ).
    lo_layout->finish( ).
    result = lo_pdf->render( ).

  ENDMETHOD.

  METHOD flow.

    DATA lo_html TYPE REF TO zabapdoc_cl_adoc_pdf_html.
      DATA temp11 TYPE string.
    DATA temp12 TYPE string.
    CREATE OBJECT lo_html TYPE zabapdoc_cl_adoc_pdf_html.
    lo_html->mo_pdf = pdf.
    lo_html->mo_layout = layout.
    lo_html->mo_font = font.
    lo_html->mv_scale = pdf->scale( ).
    lo_html->mv_size = size.
    IF lo_html->mv_size <= 0.
      lo_html->mv_size = 10.
    ENDIF.
    lo_html->mv_block = lo_html->mv_size.
    lo_html->mv_color = to_upper( color ).
    IF lo_html->mv_color IS INITIAL.
      lo_html->mv_color = `000000`.
    ENDIF.
    lo_html->mv_rtl = rtl.
    lo_html->mv_align = to_upper( align ).
    IF lo_html->mv_align IS INITIAL.
      IF rtl = abap_true.
        temp11 = `R`.
      ELSE.
        temp11 = `L`.
      ENDIF.
      lo_html->mv_align = temp11.
    ENDIF.
    lo_html->mv_tag = `P`.
    temp12 = val.
    lo_html->parse( temp12 ).

    " the layout as it was found: the font and the colour of the text
    layout->set_font( font = font
                      size = lo_html->mv_size ).
    layout->set_color( lo_html->mv_color ).

  ENDMETHOD.

  METHOD html_text.

    result = val.
    result = replace( val  = result
                      sub  = `&`
                      with = `&amp;`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = `<`
                      with = `&lt;`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = `>`
                      with = `&gt;`
                      occ  = 0 ).

  ENDMETHOD.

  METHOD plain_text.

    DATA lv_off   TYPE i.
    DATA lv_open  TYPE i.
    DATA lv_close TYPE i.
    DATA lv_name  TYPE string.
    DATA lv_rest  TYPE string.
    DATA lv_line  TYPE string.
    DATA lt_line  TYPE string_table.

    DATA temp13 TYPE string.
    DATA lv_html LIKE temp13.
    DATA lv_len TYPE i.
      DATA lv_first TYPE string.
      DATA lv_closing TYPE abap_bool.
      DATA temp47 TYPE xsdboolean.
    temp13 = val.
    lv_html = temp13.
    lv_len = strlen( lv_html ).
    WHILE lv_off < lv_len.
      lv_open = find( val = lv_html
                      sub = `<`
                      off = lv_off ).
      IF lv_open < 0.
        lv_open = lv_len.
      ENDIF.
      IF lv_open > lv_off.
        lv_line = lv_line && collapse( substring( val = lv_html
                                                  off = lv_off
                                                  len = lv_open - lv_off ) ).
      ENDIF.
      IF lv_open >= lv_len.
        EXIT.
      ENDIF.

      IF lv_open + 4 <= lv_len AND substring( val = lv_html
                                              off = lv_open
                                              len = 4 ) = `<!--`.
        lv_close = find( val = lv_html
                         sub = `-->`
                         off = lv_open ).
        IF lv_close < 0.
          EXIT.
        ENDIF.
        lv_off = lv_close + 3.
        CONTINUE.
      ENDIF.
      lv_close = tag_end( html = lv_html
                          off  = lv_open ).
      lv_first = ``.
      IF lv_open + 1 < lv_len.
        lv_first = to_lower( substring( val = lv_html
                                        off = lv_open + 1
                                        len = 1 ) ).
      ENDIF.
      " a `<` of the text
      IF lv_close < 0 OR lv_first IS INITIAL OR lv_first NA `abcdefghijklmnopqrstuvwxyz/!?`.
        lv_line = lv_line && `&lt;`.
        lv_off = lv_open + 1.
        CONTINUE.
      ENDIF.

      lv_name = to_lower( substring( val = lv_html
                                     off = lv_open + 1
                                     len = lv_close - lv_open - 1 ) ).
      lv_off = lv_close + 1.
      lv_name = translate( val  = lv_name
                           from = |\r\n\t|
                           to   = `   ` ).
      temp47 = boolc( lv_first = `/` ).
      lv_closing = temp47.
      IF lv_closing = abap_true.
        lv_name = substring( val = lv_name
                             off = 1 ).
      ENDIF.
      CLEAR lv_rest.
      SPLIT condense( lv_name ) AT ` ` INTO lv_name lv_rest.
      lv_name = replace( val  = lv_name
                         sub  = `/`
                         with = ``
                         occ  = 0 ).

      " what is no text of the document
      IF lv_closing = abap_false AND ( lv_name = `script` OR lv_name = `style` OR lv_name = `head` OR lv_name = `title` ).
        lv_close = find( val  = lv_html
                         sub  = |</{ lv_name }|
                         off  = lv_off
                         case = abap_false ).
        IF lv_close < 0.
          " a head that is not closed ends where the body starts
          IF lv_name = `head`.
            CONTINUE.
          ENDIF.
          EXIT.
        ENDIF.
        lv_off = lv_close.
        CONTINUE.
      ENDIF.

      " a block, a row or a line feed ends the line; a cell is a word
      IF lv_name = `br` OR lv_name = `hr` OR lv_name = `tr` OR lv_name = `table` OR is_block( lv_name ) = abap_true.
        lv_line = entities( condense( lv_line ) ).
        IF lv_line IS NOT INITIAL.
          INSERT lv_line INTO TABLE lt_line.
        ENDIF.
        CLEAR lv_line.
      ELSEIF lv_name = `td` OR lv_name = `th`.
        lv_line = lv_line && ` `.
      ENDIF.
    ENDWHILE.

    lv_line = entities( condense( lv_line ) ).
    IF lv_line IS NOT INITIAL.
      INSERT lv_line INTO TABLE lt_line.
    ENDIF.
    result = concat_lines_of( table = lt_line
                              sep   = |\n| ).

  ENDMETHOD.

  METHOD parse.

    DATA lv_off   TYPE i.
    DATA lv_open  TYPE i.
    DATA lv_close TYPE i.
    DATA lv_tag   TYPE string.
    DATA lv_name  TYPE string.
    DATA lv_attrs TYPE string.

    DATA lv_len TYPE i.
      DATA lv_first TYPE string.
    lv_len = strlen( html ).
    mv_inline = openers( ).
    mv_fresh = abap_true.

    WHILE lv_off < lv_len.
      lv_open = find( val = html
                      sub = `<`
                      off = lv_off ).
      IF lv_open < 0.
        text_node( substring( val = html
                              off = lv_off ) ).
        EXIT.
      ENDIF.
      IF lv_open > lv_off.
        text_node( substring( val = html
                              off = lv_off
                              len = lv_open - lv_off ) ).
      ENDIF.

      " a comment, whatever is in it
      IF lv_open + 4 <= lv_len AND substring( val = html
                                              off = lv_open
                                              len = 4 ) = `<!--`.
        lv_close = find( val = html
                         sub = `-->`
                         off = lv_open ).
        IF lv_close < 0.
          EXIT.
        ENDIF.
        lv_off = lv_close + 3.
        CONTINUE.
      ENDIF.

      lv_close = tag_end( html = html
                          off  = lv_open ).
      " a tag starts with a letter or a slash, a declaration with ! or ?:
      " any other `<` is one of the text
      lv_first = ``.
      IF lv_open + 1 < lv_len.
        lv_first = to_lower( substring( val = html
                                        off = lv_open + 1
                                        len = 1 ) ).
      ENDIF.
      IF lv_close < 0 OR lv_first IS INITIAL OR lv_first NA `abcdefghijklmnopqrstuvwxyz/!?`.
        text_node( `&lt;` ).
        lv_off = lv_open + 1.
        CONTINUE.
      ENDIF.

      lv_tag = substring( val = html
                          off = lv_open + 1
                          len = lv_close - lv_open - 1 ).
      lv_off = lv_close + 1.
      IF lv_first = `!` OR lv_first = `?`.
        CONTINUE.
      ENDIF.

      " the name, and the attributes on one line
      lv_tag = replace( val  = lv_tag
                        sub  = |\r|
                        with = ` `
                        occ  = 0 ).
      lv_tag = replace( val  = lv_tag
                        sub  = |\n|
                        with = ` `
                        occ  = 0 ).
      lv_tag = replace( val  = lv_tag
                        sub  = |\t|
                        with = ` `
                        occ  = 0 ).
      IF lv_first = `/`.
        close_tag( to_lower( condense( substring( val = lv_tag
                                                  off = 1 ) ) ) ).
        CONTINUE.
      ENDIF.
      CLEAR lv_name.
      CLEAR lv_attrs.
      SPLIT lv_tag AT ` ` INTO lv_name lv_attrs.
      lv_name = to_lower( lv_name ).
      " <br/>
      IF strlen( lv_name ) > 1 AND substring( val = lv_name
                                              off = strlen( lv_name ) - 1 ) = `/`.
        lv_name = substring( val = lv_name
                             len = strlen( lv_name ) - 1 ).
      ENDIF.
      open_tag( name  = lv_name
                attrs = lv_attrs ).

      " a script or a style sheet is no HTML: on to where it ends
      IF lv_name = `script` OR lv_name = `style`.
        lv_close = find( val  = html
                         sub  = |</{ lv_name }|
                         off  = lv_off
                         case = abap_false ).
        IF lv_close < 0.
          EXIT.
        ENDIF.
        lv_off = lv_close.
      ENDIF.
    ENDWHILE.

    " what was never closed ends here
    IF mv_table > 0.
      mv_table = 0.
      table_end( ).
    ENDIF.
    WHILE mt_open IS NOT INITIAL.
      pop( ).
    ENDWHILE.
    flush( ).

  ENDMETHOD.

  METHOD is_block.

    " a name between two blanks; none has a blank in it
    DATA lv_blocks TYPE string.
    DATA temp48 TYPE xsdboolean.
    lv_blocks = ` p div h1 h2 h3 h4 h5 h6 li ul ol blockquote center section article header footer main ` &&
                      `address pre dl dt dd body html `.
    IF name IS INITIAL OR name CA ` `.
      RETURN.
    ENDIF.
    temp48 = boolc( find( val = lv_blocks
sub = | { name } | ) >= 0 ).
    result = temp48.

  ENDMETHOD.

  METHOD open_tag.

    DATA ls_open TYPE ty_s_open.
        DATA temp49 TYPE xsdboolean.
      DATA temp50 TYPE xsdboolean.
    DATA temp14 TYPE ty_s_open.
    DATA temp15 TYPE zabapdoc_cl_adoc_pdf_html=>ty_s_open.
    DATA ls_last LIKE temp14.
    DATA lv_step TYPE f.
    DATA lo_struct TYPE REF TO zabapdoc_cl_adoc_pdf_struct.
        DATA temp16 TYPE i.
        DATA lv_percent LIKE temp16.
        DATA temp17 TYPE zabapdoc_cl_adoc_pdf_html=>ty_s_list.
        DATA temp51 TYPE xsdboolean.
          FIELD-SYMBOLS <list> TYPE zabapdoc_cl_adoc_pdf_html=>ty_s_list.
          DATA temp18 TYPE string.
    DATA lv_color TYPE string.
      DATA temp19 LIKE LINE OF mt_markup.
        DATA lv_from TYPE i.
        DATA lv_markup LIKE LINE OF mt_markup.

    " a head that is not closed ends where the body starts
    IF mv_skip = 1 AND mv_in_title = abap_false AND ( name = `table` OR name = `hr` OR name = `br`
        OR name = `img` OR is_block( name ) = abap_true ).
      mv_skip = 0.
    ENDIF.
    " inside head, style, script or title nothing is read
    IF mv_skip > 0.
      IF name = `head` OR name = `style` OR name = `script` OR name = `title`.
        mv_skip = mv_skip + 1.
        temp49 = boolc( name = `title` ).
        mv_in_title = temp49.
      ENDIF.
      RETURN.
    ENDIF.
    IF name = `head` OR name = `style` OR name = `script` OR name = `title`.
      mv_skip = 1.
      temp50 = boolc( name = `title` ).
      mv_in_title = temp50.
      RETURN.
    ENDIF.

    IF mv_table > 0 OR name = `table`.
      table_tag( name  = name
                 attrs = attrs
                 close = abap_false ).
      RETURN.
    ENDIF.

    " the elements without content
    CASE name.
      WHEN `br`.
        line_break( ).
        RETURN.
      WHEN `hr`.
        flush( ).
        gap( ).
        mo_layout->rule( ).
        mv_drawn = abap_true.
        RETURN.
      WHEN `img`.
        image( attrs ).
        RETURN.
      WHEN `meta` OR `link` OR `input` OR `col` OR `wbr` OR `base` OR `source`.
        RETURN.
    ENDCASE.

    " a paragraph that was not closed ends where the next one starts,
    " and so does an item of a list
    CLEAR temp14.
    READ TABLE mt_open INTO temp15 INDEX lines( mt_open ).
    IF sy-subrc = 0.
      temp14 = temp15.
    ENDIF.
    ls_last = temp14.
    IF name = `p` AND ls_last-name = name.
      pop( ).
    ENDIF.
    IF name = `li`.
      item_end( ).
    ENDIF.

    ls_open-name = name.
    ls_open-block = is_block( name ).
    ls_open-align = mv_align.
    ls_open-rtl = mv_rtl.
    ls_open-size = mv_block.
    ls_open-tag = mv_tag.
    ls_open-heading = mv_heading.

    lv_step = mv_size * 18 / 10 / mv_scale.
    lo_struct = mo_pdf->structure( ).

    IF ls_open-block = abap_true.
      flush( ).
      block_attributes( attrs ).
    ENDIF.

    CASE name.
      WHEN `b` OR `strong`.
        INSERT `b` INTO TABLE mt_markup.
        ls_open-markup = 1.
      WHEN `i` OR `em` OR `cite`.
        INSERT `i` INTO TABLE mt_markup.
        ls_open-markup = 1.
      WHEN `u` OR `ins`.
        INSERT `u` INTO TABLE mt_markup.
        ls_open-markup = 1.
      WHEN `a`.
        " what a link looks like - it leads nowhere. Without a href it is no
        " link but the target of one: text as the text around it
        IF attribute( attrs = attrs
                      name  = `href` ) IS NOT INITIAL.
          INSERT `u` INTO TABLE mt_markup.
          INSERT `color=0000CC` INTO TABLE mt_markup.
          ls_open-markup = 2.
        ENDIF.
      WHEN `h1` OR `h2` OR `h3` OR `h4` OR `h5` OR `h6`.
        " as a browser sizes them: 2, 1.5, 1.17, 1, 0.83 and 0.67 of the text
        " in a variable of its own: the 7.02 downport loses what stands
        " behind a SWITCH in a calculation
        CASE name.
          WHEN `h1`.
            temp16 = 200.
          WHEN `h2`.
            temp16 = 150.
          WHEN `h3`.
            temp16 = 117.
          WHEN `h4`.
            temp16 = 100.
          WHEN `h5`.
            temp16 = 83.
          WHEN OTHERS.
            temp16 = 67.
        ENDCASE.
        lv_percent = temp16.
        mv_block = mv_size * lv_percent / 100.
        mv_tag = to_upper( name ).
        mv_heading = abap_true.
        mv_gap = nmax( val1 = mv_gap
                       val2 = mv_block * 6 / 10 ).
      WHEN `p` OR `blockquote` OR `pre`.
        mv_gap = nmax( val1 = mv_gap
                       val2 = mv_size / 2 ).
      WHEN `ul` OR `ol`.
        mv_gap = nmax( val1 = mv_gap
                       val2 = mv_size / 2 ).
        item_body( ).
        mo_layout->indent( val   = lv_step
                           right = mv_rtl ).
        ls_open-indent = lv_step.
        CLEAR temp17.
        temp51 = boolc( name = `ol` ).
        temp17-ordered = temp51.
        temp17-right = mv_rtl.
        INSERT temp17 INTO TABLE mt_list.
        lo_struct->open( tag = `L` ).
      WHEN `li`.
        " its number or its bullet, written with its first line
        IF mt_list IS NOT INITIAL.
          READ TABLE mt_list INDEX lines( mt_list ) ASSIGNING <list>.
          <list>-count = <list>-count + 1.
          <list>-body = abap_false.
          IF <list>-ordered = abap_true.
            temp18 = |{ <list>-count }.|.
          ELSE.
            temp18 = zabapdoc_cl_adoc_pdf_font_std=>char( 8226 ).
          ENDIF.
          mv_label = temp18.
          lo_struct->open( tag = `LI` ).
          ls_open-item = abap_true.
        ENDIF.
    ENDCASE.

    " a colour of its own
    lv_color = color_value( style_value( style = attribute( attrs = attrs
                                                                  name  = `style` )
                                               name  = `color` ) ).
    IF lv_color IS INITIAL AND name = `font`.
      lv_color = color_value( attribute( attrs = attrs
                                         name  = `color` ) ).
    ENDIF.
    IF lv_color IS NOT INITIAL.
      temp19 = |color={ lv_color }|.
      INSERT temp19 INTO TABLE mt_markup.
      ls_open-markup = ls_open-markup + 1.
    ENDIF.

    " the markup this element opened, in the line that is open
    IF ls_open-markup > 0.
      IF ls_open-block = abap_true.
        mv_inline = openers( ).
      ELSE.
        " the blank that is due stands before the markup, not in it: an
        " underline starts with the word
        IF mv_blank = abap_true AND mv_fresh = abap_false.
          mv_inline = mv_inline && ` `.
          mv_blank = abap_false.
        ENDIF.
        lv_from = lines( mt_markup ) - ls_open-markup + 1.
        LOOP AT mt_markup INTO lv_markup FROM lv_from.
          mv_inline = |{ mv_inline }<{ lv_markup }>|.
        ENDLOOP.
      ENDIF.
    ENDIF.

    INSERT ls_open INTO TABLE mt_open.

  ENDMETHOD.

  METHOD close_tag.
    DATA lv_index TYPE i.
      FIELD-SYMBOLS <temp20> LIKE LINE OF mt_open.
      DATA temp21 LIKE sy-tabix.

    IF mv_skip > 0.
      IF name = `head` OR name = `style` OR name = `script` OR name = `title`.
        mv_skip = mv_skip - 1.
        mv_in_title = abap_false.
      ENDIF.
      RETURN.
    ENDIF.

    IF mv_table > 0.
      table_tag( name  = name
                 attrs = ``
                 close = abap_true ).
      RETURN.
    ENDIF.

    " the element this closes, and everything that was opened in it; a
    " closing tag without an opening one is nothing
    lv_index = lines( mt_open ).
    WHILE lv_index >= 1.
      temp21 = sy-tabix.
      READ TABLE mt_open INDEX lv_index ASSIGNING <temp20>.
      sy-tabix = temp21.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      IF <temp20>-name = name.
        EXIT.
      ENDIF.
      lv_index = lv_index - 1.
    ENDWHILE.
    IF lv_index < 1.
      " a paragraph that was closed without being opened is an empty line
      IF name = `p`.
        flush( ).
      ENDIF.
      RETURN.
    ENDIF.
    WHILE lines( mt_open ) >= lv_index.
      pop( ).
    ENDWHILE.

  ENDMETHOD.

  METHOD pop.

    DATA lv_last TYPE i.
    DATA ls_open LIKE LINE OF mt_open.
    FIELD-SYMBOLS <temp7> LIKE LINE OF mt_open.
    DATA temp8 LIKE sy-tabix.
      DATA lv_count LIKE ls_open-markup.
      DATA lv_at TYPE i.
        DATA lv_markup LIKE LINE OF mt_markup.
        FIELD-SYMBOLS <temp9> LIKE LINE OF mt_markup.
        DATA temp10 LIKE sy-tabix.
        DATA temp22 TYPE string.
          FIELD-SYMBOLS <temp23> LIKE LINE OF mt_list.
          DATA temp24 LIKE sy-tabix.
          FIELD-SYMBOLS <temp25> LIKE LINE OF mt_list.
          DATA temp26 LIKE sy-tabix.
    lv_last = lines( mt_open ).
    IF lv_last = 0.
      RETURN.
    ENDIF.
    temp8 = sy-tabix.
    READ TABLE mt_open INDEX lv_last ASSIGNING <temp7>.
    sy-tabix = temp8.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_open = <temp7>.
    DELETE mt_open INDEX lv_last.

    IF ls_open-block = abap_true.
      flush( ).
    ELSE.
      " the markup of an element in the line ends in the line
      lv_count = ls_open-markup.
      lv_at = lines( mt_markup ).
      WHILE lv_count > 0 AND lv_at >= 1.
        temp10 = sy-tabix.
        READ TABLE mt_markup INDEX lv_at ASSIGNING <temp9>.
        sy-tabix = temp10.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_markup = <temp9>.
        IF strlen( lv_markup ) > 5 AND lv_markup CP `color=*`.
          temp22 = |{ mv_inline }</color>|.
        ELSE.
          temp22 = |{ mv_inline }</{ lv_markup }>|.
        ENDIF.
        mv_inline = temp22.
        lv_at = lv_at - 1.
        lv_count = lv_count - 1.
      ENDWHILE.
    ENDIF.
    DO ls_open-markup TIMES.
      IF mt_markup IS NOT INITIAL.
        DELETE mt_markup INDEX lines( mt_markup ).
      ENDIF.
    ENDDO.
    IF ls_open-block = abap_true.
      mv_inline = openers( ).
    ENDIF.

    " a heading leaves less room below it than above it
    IF mv_heading = abap_true AND ls_open-heading = abap_false.
      mv_gap = nmax( val1 = mv_gap
                     val2 = mv_block * 3 / 10 ).
    ENDIF.
    mv_align = ls_open-align.
    mv_rtl = ls_open-rtl.
    mv_block = ls_open-size.
    mv_tag = ls_open-tag.
    mv_heading = ls_open-heading.

    CASE ls_open-name.
      WHEN `p` OR `blockquote` OR `pre`.
        mv_gap = nmax( val1 = mv_gap
                       val2 = mv_size / 2 ).
      WHEN `ul` OR `ol`.
        IF mt_list IS NOT INITIAL.
          temp24 = sy-tabix.
          READ TABLE mt_list INDEX lines( mt_list ) ASSIGNING <temp23>.
          sy-tabix = temp24.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          mo_layout->indent( val   = 0 - ls_open-indent
                             right = <temp23>-right ).
          DELETE mt_list INDEX lines( mt_list ).
        ENDIF.
        mo_pdf->structure( )->close( ).
        mv_gap = nmax( val1 = mv_gap
                       val2 = mv_size / 2 ).
      WHEN `li`.
        CLEAR mv_label.
        IF ls_open-item = abap_true.
          temp26 = sy-tabix.
          READ TABLE mt_list INDEX lines( mt_list ) ASSIGNING <temp25>.
          sy-tabix = temp26.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          IF <temp25>-body = abap_true.
            mo_pdf->structure( )->close( ).
          ENDIF.
          mo_pdf->structure( )->close( ).
        ENDIF.
    ENDCASE.

  ENDMETHOD.

  METHOD openers.

    DATA lv_markup LIKE LINE OF mt_markup.
    LOOP AT mt_markup INTO lv_markup.
      result = |{ result }<{ lv_markup }>|.
    ENDLOOP.

  ENDMETHOD.

  METHOD closers.

    DATA lv_index TYPE i.
      DATA lv_markup LIKE LINE OF mt_markup.
      FIELD-SYMBOLS <temp11> LIKE LINE OF mt_markup.
      DATA temp12 LIKE sy-tabix.
    lv_index = lines( mt_markup ).
    WHILE lv_index >= 1.
      temp12 = sy-tabix.
      READ TABLE mt_markup INDEX lv_index ASSIGNING <temp11>.
      sy-tabix = temp12.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_markup = <temp11>.
      IF strlen( lv_markup ) > 5 AND lv_markup CP `color=*`.
        result = |{ result }</color>|.
      ELSE.
        result = |{ result }</{ lv_markup }>|.
      ENDIF.
      lv_index = lv_index - 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD block_attributes.

    DATA lv_style TYPE string.
    DATA lv_align TYPE string.
    DATA lv_break TYPE string.
    lv_style = attribute( attrs = attrs
                                name  = `style` ).
    IF to_lower( attribute( attrs = attrs
                            name  = `dir` ) ) = `rtl`.
      mv_rtl = abap_true.
      mv_align = `R`.
    ENDIF.
    lv_align = align_value( attrs ).
    IF lv_align IS NOT INITIAL.
      mv_align = lv_align.
    ENDIF.
    lv_break = style_value( style = lv_style
                                  name  = `page-break-before` ).
    IF lv_break IS INITIAL.
      lv_break = style_value( style = lv_style
                              name  = `break-before` ).
    ENDIF.
    IF ( lv_break = `always` OR lv_break = `page` ) AND mv_drawn = abap_true.
      mo_layout->page_break( ).
      mv_gap = 0.
      mv_drawn = abap_false.
    ENDIF.

  ENDMETHOD.

  METHOD text_node.
    DATA temp27 LIKE sy-subrc.
    DATA temp28 LIKE sy-tabix.
      TYPES temp4 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_line TYPE temp4.
      DATA lv_line LIKE LINE OF lt_line.
        FIELD-SYMBOLS <temp29> LIKE LINE OF lt_line.
        DATA temp30 LIKE sy-tabix.
    DATA lv_text TYPE string.
    DATA lv_lead TYPE abap_bool.
    DATA temp52 TYPE xsdboolean.
    DATA lv_trail TYPE abap_bool.
    DATA temp53 TYPE xsdboolean.
        DATA temp54 TYPE xsdboolean.

    IF mv_skip > 0.
      IF mv_in_title = abap_true.
        mv_title = condense( mv_title && entities( collapse( val ) ) ).
      ENDIF.
      RETURN.
    ENDIF.

    " a preformatted text: its line feeds are kept, but the one it starts
    " with
    IF mv_table = 0 AND val CA |\n|.
      temp28 = sy-tabix.
      READ TABLE mt_open WITH KEY name = `pre` TRANSPORTING NO FIELDS.
      temp27 = sy-subrc.
      sy-tabix = temp28.
    ENDIF.
    IF mv_table = 0 AND val CA |\n| AND temp27 = 0.
      SPLIT val AT |\n| INTO TABLE lt_line.
      " SPLIT leaves out what is behind the last one when it is nothing
      IF substring( val = val
                    off = strlen( val ) - 1 ) = |\n|.
        INSERT `` INTO TABLE lt_line.
      ENDIF.
      LOOP AT lt_line INTO lv_line.
        IF sy-tabix > 1 AND NOT ( sy-tabix > 2 ) AND NOT ( mv_text = abap_true ).
          temp30 = sy-tabix.
          READ TABLE lt_line INDEX 1 ASSIGNING <temp29>.
          sy-tabix = temp30.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
        ENDIF.
        IF sy-tabix > 1 AND ( sy-tabix > 2 OR mv_text = abap_true OR <temp29> CN | \r\t| ).
          line_break( ).
        ENDIF.
        text_node( lv_line ).
      ENDLOOP.
      RETURN.
    ENDIF.

    lv_text = collapse( val ).
    IF lv_text IS INITIAL.
      RETURN.
    ENDIF.
    temp52 = boolc( substring( val = lv_text
len = 1 ) = ` ` ).
    lv_lead = temp52.
    temp53 = boolc( substring( val = lv_text
off = strlen( lv_text ) - 1 ) = ` ` ).
    lv_trail = temp53.
    lv_text = entities( condense( lv_text ) ).

    " the text of a cell of a table: plain, the layout wraps it
    IF mv_table > 0.
      IF mv_cell_open = abap_false.
        RETURN.
      ENDIF.
      IF lv_text IS INITIAL.
        temp54 = boolc( mv_cell IS NOT INITIAL ).
        mv_blank = temp54.
        RETURN.
      ENDIF.
      IF mv_cell IS NOT INITIAL AND ( lv_lead = abap_true OR mv_blank = abap_true ).
        mv_cell = mv_cell && ` `.
      ENDIF.
      mv_cell = mv_cell && lv_text.
      mv_blank = lv_trail.
      RETURN.
    ENDIF.

    " blanks alone: one blank between two words, none at the start of a line
    IF lv_text IS INITIAL.
      IF mv_text = abap_true AND mv_fresh = abap_false.
        mv_blank = abap_true.
      ENDIF.
      RETURN.
    ENDIF.
    " the line feeds that are due: the markup ends with the line and
    " starts again in the next one - the layout reads every line by itself
    IF mv_breaks > 0.
      mv_inline = |{ mv_inline }{ closers( ) }{ repeat( val = |\n|
                                                        occ = mv_breaks ) }{ openers( ) }|.
      mv_breaks = 0.
      mv_fresh = abap_true.
    ENDIF.
    IF mv_fresh = abap_false AND ( lv_lead = abap_true OR mv_blank = abap_true ).
      mv_inline = mv_inline && ` `.
    ENDIF.
    " a `<` of the text is none of the markup of the layout
    mv_inline = mv_inline && replace( val  = lv_text
                                      sub  = `<`
                                      with = `<lt>`
                                      occ  = 0 ).
    mv_text = abap_true.
    mv_fresh = abap_false.
    mv_blank = lv_trail.

  ENDMETHOD.

  METHOD line_break.

    " it is written when a text follows it: a line feed at the end of a
    " block is none, as in a browser
    mv_breaks = mv_breaks + 1.
    mv_blank = abap_false.

  ENDMETHOD.

  METHOD gap.

    " add_space( 0 ) would be a whole line
    IF mv_drawn = abap_true AND mv_gap > 0.
      mo_layout->add_space( mv_gap / mv_scale ).
    ENDIF.
    mv_gap = 0.

  ENDMETHOD.

  METHOD flush.
    DATA lv_text TYPE string.
    DATA lv_tag LIKE mv_tag.
    DATA lv_item TYPE abap_bool.
    DATA temp55 TYPE xsdboolean.
    DATA lo_struct TYPE REF TO zabapdoc_cl_adoc_pdf_struct.
    DATA lv_count TYPE i.
      FIELD-SYMBOLS <temp31> LIKE LINE OF mt_list.
      DATA temp32 LIKE sy-tabix.

    mv_breaks = 0.
    IF mv_text = abap_false.
      mv_inline = openers( ).
      mv_fresh = abap_true.
      mv_blank = abap_false.
      RETURN.
    ENDIF.

    lv_text = mv_inline && closers( ).
    IF mv_heading = abap_true.
      lv_text = |<b>{ lv_text }</b>|.
    ENDIF.
    gap( ).
    mo_layout->set_font( font = mo_font
                         size = mv_block ).
    mo_layout->set_color( mv_color ).

    lv_tag = mv_tag.
    temp55 = boolc( mv_label IS NOT INITIAL ).
    lv_item = temp55.
    IF lv_item = abap_true.
      item_label( ).
      lv_tag = `LBody`.
    ENDIF.

    lo_struct = mo_pdf->structure( ).
    lv_count = lo_struct->last_element( ).
    mo_layout->rich_text( val   = lv_text
                          align = mv_align
                          tag   = lv_tag ).
    IF lv_item = abap_true AND mt_list IS NOT INITIAL AND lo_struct->last_element( ) > lv_count.
      " what else the item has - a list in it, a paragraph - belongs to its body
      lo_struct->open( id = lo_struct->last_element( ) ).
      temp32 = sy-tabix.
      READ TABLE mt_list INDEX lines( mt_list ) ASSIGNING <temp31>.
      sy-tabix = temp32.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      <temp31>-body = abap_true.
    ENDIF.
    mv_drawn = abap_true.
    mv_text = abap_false.
    mv_fresh = abap_true.
    mv_blank = abap_false.
    mv_inline = openers( ).

  ENDMETHOD.

  METHOD item_label.

    " the number or the bullet stands in the margin the list moved, on
    " the line the item starts with
    DATA lv_step TYPE f.
    DATA lv_right LIKE abap_false.
      FIELD-SYMBOLS <temp33> LIKE LINE OF mt_list.
      DATA temp34 LIKE sy-tabix.
    DATA lv_y TYPE f.
    DATA temp35 TYPE string.
    lv_step = mv_size * 18 / 10 / mv_scale.
    lv_right = abap_false.
    IF mt_list IS NOT INITIAL.
      temp34 = sy-tabix.
      READ TABLE mt_list INDEX lines( mt_list ) ASSIGNING <temp33>.
      sy-tabix = temp34.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      lv_right = <temp33>-right.
    ENDIF.
    mo_layout->ensure_space( mv_block * 3 / 2 / mv_scale ).
    lv_y = mo_layout->y( ).
    mo_layout->indent( val   = 0 - lv_step * 7 / 10
                       right = lv_right ).
    IF lv_right = abap_true.
      temp35 = `R`.
    ELSE.
      temp35 = `L`.
    ENDIF.
    mo_layout->text( val   = mv_label
                     align = temp35
                     tag   = `Lbl` ).
    mo_layout->indent( val   = lv_step * 7 / 10
                       right = lv_right ).
    mo_layout->set_y( lv_y ).
    CLEAR mv_label.

  ENDMETHOD.

  METHOD item_body.
      FIELD-SYMBOLS <temp36> LIKE LINE OF mt_list.
      DATA temp37 LIKE sy-tabix.

    IF mv_label IS INITIAL.
      RETURN.
    ENDIF.
    gap( ).
    mo_layout->set_font( font = mo_font
                         size = mv_size ).
    mo_layout->set_color( mv_color ).
    item_label( ).
    IF mt_list IS NOT INITIAL.
      mo_pdf->structure( )->open( tag = `LBody` ).
      temp37 = sy-tabix.
      READ TABLE mt_list INDEX lines( mt_list ) ASSIGNING <temp36>.
      sy-tabix = temp37.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      <temp36>-body = abap_true.
    ENDIF.

  ENDMETHOD.

  METHOD item_end.

    " the item that is open in the innermost list, with all that is in it
    DATA lv_index TYPE i.
      FIELD-SYMBOLS <temp38> LIKE LINE OF mt_open.
      DATA temp39 LIKE sy-tabix.
    lv_index = lines( mt_open ).
    WHILE lv_index >= 1.
      temp39 = sy-tabix.
      READ TABLE mt_open INDEX lv_index ASSIGNING <temp38>.
      sy-tabix = temp39.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      CASE <temp38>-name.
        WHEN `ul` OR `ol`.
          RETURN.
        WHEN `li`.
          WHILE lines( mt_open ) >= lv_index.
            pop( ).
          ENDWHILE.
          RETURN.
      ENDCASE.
      lv_index = lv_index - 1.
    ENDWHILE.

  ENDMETHOD.

  METHOD tag_end.

    DATA lv_at    TYPE i.
    DATA lv_equal TYPE i.
    DATA lv_quote TYPE string.

    DATA lv_len TYPE i.
    DATA lv_first LIKE result.
    lv_len = strlen( html ).
    result = find( val = html
                   sub = `>`
                   off = off ).
    lv_first = result.
    lv_at = off.
    WHILE result >= 0.
      " a value in quotes follows an equals sign; a `>` in it ends no tag
      lv_equal = find( val = html
                       sub = `=`
                       off = lv_at
                       len = result - lv_at ).
      IF lv_equal < 0.
        RETURN.
      ENDIF.
      lv_at = lv_equal + 1.
      WHILE lv_at < result AND substring( val = html
                                          off = lv_at
                                          len = 1 ) CO | \t\r\n|.
        lv_at = lv_at + 1.
      ENDWHILE.
      lv_quote = substring( val = html
                            off = lv_at
                            len = 1 ).
      IF lv_quote <> `"` AND lv_quote <> `'`.
        CONTINUE.
      ENDIF.
      lv_at = find( val = html
                    sub = lv_quote
                    off = lv_at + 1 ).
      IF lv_at < 0.
        " a quote that is never closed is none
        result = lv_first.
        RETURN.
      ENDIF.
      lv_at = lv_at + 1.
      IF lv_at > result.
        IF lv_at >= lv_len.
          result = lv_first.
          RETURN.
        ENDIF.
        result = find( val = html
                       sub = `>`
                       off = lv_at ).
        IF result < 0.
          result = lv_first.
          RETURN.
        ENDIF.
      ENDIF.
    ENDWHILE.

  ENDMETHOD.

  METHOD image.

    DATA lv_w TYPE f.
    DATA lv_h TYPE f.
    DATA lv_wide TYPE f.
    DATA lv_tall TYPE f.
    DATA lo_svg TYPE REF TO zabapdoc_cl_adoc_pdf_svg.

    " an image that is in the HTML itself; nothing is fetched from anywhere
    DATA lv_src TYPE string.
    DATA lv_at TYPE i.
    DATA lv_bytes TYPE xstring.
      DATA lo_image TYPE REF TO zabapdoc_cl_adoc_pdf_image.
    DATA lv_width TYPE string.
    DATA lv_height TYPE string.
    DATA lv_room TYPE f.
    DATA lv_high TYPE f.
    DATA lo_page TYPE REF TO zabapdoc_cl_adoc_pdf_page.
    DATA lv_y TYPE f.
    DATA lv_x TYPE f.
    DATA lv_alt TYPE string.
    lv_src = attribute( attrs = attrs
                              name  = `src` ).
    lv_at = find( val = lv_src
                        sub = `base64,` ).
    IF strlen( lv_src ) < 11 OR lv_at < 0.
      RETURN.
    ENDIF.
    IF to_lower( substring( val = lv_src
                            len = 11 ) ) <> `data:image/`.
      RETURN.
    ENDIF.
    lv_bytes = zabapdoc_cl_adoc_pdf_context=>conv_decode_x_base64( substring( val = lv_src
                                                                                    off = lv_at + 7 ) ).
    IF zabapdoc_cl_adoc_pdf_svg=>is_svg( lv_bytes ) = abap_true.
      " a picture in SVG is drawn, and one of its units is a pixel
      lo_svg = zabapdoc_cl_adoc_pdf_svg=>create( zabapdoc_cl_adoc_pdf_context=>conv_get_string_by_xstring( lv_bytes ) ).
      lv_wide = lo_svg->width( ) * 3 / 4.
      lv_tall = lo_svg->height( ) * 3 / 4.
    ELSE.
      lo_image = mo_pdf->image( lv_bytes ).
      lv_wide = lo_image->width( ).
      lv_tall = lo_image->height( ).
    ENDIF.

    " its size in pixels of the screen, 96 an inch; its own without
    lv_width = attribute( attrs = attrs
                                name  = `width` ).
    lv_height = attribute( attrs = attrs
                                 name  = `height` ).
    IF lv_width IS NOT INITIAL AND lv_width CO `0123456789`.
      lv_w = lv_width.
      lv_w = lv_w * 3 / 4 / mv_scale.
    ENDIF.
    IF lv_height IS NOT INITIAL AND lv_height CO `0123456789`.
      lv_h = lv_height.
      lv_h = lv_h * 3 / 4 / mv_scale.
    ENDIF.
    IF lv_w <= 0 AND lv_h <= 0.
      lv_w = lv_wide / mv_scale.
      lv_h = lv_tall / mv_scale.
    ELSEIF lv_h <= 0.
      lv_h = lv_w * lv_tall / lv_wide.
    ELSEIF lv_w <= 0.
      lv_w = lv_h * lv_wide / lv_tall.
    ENDIF.

    flush( ).
    item_body( ).
    gap( ).
    " as large as the room between the margins at most, in its proportions
    lv_room = mo_layout->width( ).
    IF lv_w > lv_room AND lv_room > 0.
      lv_h = lv_h * lv_room / lv_w.
      lv_w = lv_room.
    ENDIF.
    lv_high = mo_layout->height( ).
    IF lv_h > lv_high AND lv_high > 0.
      lv_w = lv_w * lv_high / lv_h.
      lv_h = lv_high.
    ENDIF.
    mo_layout->ensure_space( lv_h ).
    lo_page = mo_layout->page( ).
    lv_y = mo_layout->y( ).
    lv_x = mo_layout->margin_left( ).
    CASE mv_align.
      WHEN `C`.
        lv_x = lv_x + ( lv_room - lv_w ) / 2.
      WHEN `R`.
        lv_x = lv_x + lv_room - lv_w.
    ENDCASE.
    " a figure of the structure when the HTML says what it shows
    lv_alt = entities( attribute( attrs = attrs
                                        name  = `alt` ) ).
    IF lv_alt IS NOT INITIAL.
      lo_page->tag_begin( tag = `Figure`
                          alt = lv_alt ).
    ENDIF.
    IF lo_svg IS BOUND.
      lo_svg->draw( pdf  = mo_pdf
                    page = lo_page
                    x    = lv_x
                    y    = lv_y
                    w    = lv_w
                    h    = lv_h
                    font = mo_font ).
    ELSE.
      lo_page->image( image = lo_image
                      x     = lv_x
                      y     = lv_y
                      w     = lv_w
                      h     = lv_h ).
    ENDIF.
    IF lv_alt IS NOT INITIAL.
      lo_page->tag_end( ).
    ENDIF.
    mo_layout->set_y( lv_y + lv_h ).
    mv_drawn = abap_true.
    mv_gap = mv_size / 2.

  ENDMETHOD.

  METHOD table_tag.
        DATA temp56 TYPE xsdboolean.
      FIELD-SYMBOLS <rows> TYPE i.
    FIELD-SYMBOLS <align> TYPE string.

    IF name = `table`.
      IF close = abap_true.
        mv_table = mv_table - 1.
        IF mv_table = 0.
          table_end( ).
        ENDIF.
      ELSEIF mv_table = 0.
        " a table starts: the line before it ends
        flush( ).
        mv_table = 1.
        CLEAR mt_row.
        CLEAR mt_title.
        CLEAR mt_cell.
        CLEAR mt_column_align.
        CLEAR mt_rowspan.
        CLEAR mv_caption.
        CLEAR mv_cell.
        mv_cell_open = abap_false.
        mv_row_open = abap_false.
        mv_blank = abap_false.
        temp56 = boolc( mv_rtl = abap_true OR to_lower( attribute( attrs = attrs
name = `dir` ) ) = `rtl` ).
        mv_table_rtl = temp56.
      ELSE.
        " a table in a cell is text of the cell
        mv_table = mv_table + 1.
      ENDIF.
      RETURN.
    ENDIF.

    " what is in a table inside a cell, and what is no row and no cell:
    " a blank between two words
    IF mv_table = 1 AND name = `caption`.
      cell_end( ).
      IF close = abap_false.
        mv_in_caption = abap_true.
        mv_cell_open = abap_true.
      ENDIF.
      RETURN.
    ENDIF.
    IF mv_table > 1 OR ( name <> `tr` AND name <> `td` AND name <> `th` ).
      IF mv_cell_open = abap_true AND mv_cell IS NOT INITIAL
          AND ( name = `br` OR name = `p` OR name = `div` OR name = `li` OR name = `tr` OR name = `td` OR name = `th` ).
        mv_blank = abap_true.
      ENDIF.
      RETURN.
    ENDIF.

    IF name = `tr`.
      row_end( ).
      IF close = abap_false.
        mv_row_open = abap_true.
        mv_row_head = abap_true.
      ENDIF.
      RETURN.
    ENDIF.

    cell_end( ).
    IF close = abap_true.
      RETURN.
    ENDIF.
    " a cell without a row is the first of one
    IF mv_row_open = abap_false.
      mv_row_open = abap_true.
      mv_row_head = abap_true.
    ENDIF.
    mv_cell_open = abap_true.
    mv_blank = abap_false.
    CLEAR mv_cell.
    IF name = `td`.
      mv_row_head = abap_false.
    ENDIF.
    " a cell of a row above that reaches down to this one has its column
    WHILE lines( mt_cell ) < lines( mt_rowspan ).
      READ TABLE mt_rowspan INDEX lines( mt_cell ) + 1 ASSIGNING <rows>.
      IF <rows> = 0.
        EXIT.
      ENDIF.
      <rows> = <rows> - 1.
      INSERT `` INTO TABLE mt_cell.
    ENDWHILE.
    mv_colspan = span_value( attrs = attrs
                             name  = `colspan` ).
    mv_rowspan = span_value( attrs = attrs
                             name  = `rowspan` ).
    " a column is aligned as its first cell says; one that no cell starts
    " in is none
    WHILE lines( mt_column_align ) <= lines( mt_cell ).
      INSERT c_no_cell INTO TABLE mt_column_align.
    ENDWHILE.
    READ TABLE mt_column_align INDEX lines( mt_cell ) + 1 ASSIGNING <align>.
    IF <align> = c_no_cell.
      <align> = align_value( attrs ).
    ENDIF.

  ENDMETHOD.

  METHOD span_value.
    DATA lv_text TYPE string.
      DATA temp40 TYPE i.

    result = 1.
    lv_text = condense( attribute( attrs = attrs
                                         name  = name ) ).
    IF lv_text IS NOT INITIAL AND lv_text CO `0123456789` AND strlen( lv_text ) <= 4.
      temp40 = lv_text.
      result = nmax( val1 = 1
                     val2 = nmin( val1 = 1000
                                  val2 = temp40 ) ).
    ENDIF.

  ENDMETHOD.

  METHOD cell_end.
        DATA lv_column TYPE i.
          FIELD-SYMBOLS <temp41> LIKE LINE OF mt_rowspan.
          DATA temp42 LIKE sy-tabix.

    IF mv_in_caption = abap_true.
      mv_caption = mv_cell.
      mv_in_caption = abap_false.
    ELSEIF mv_cell_open = abap_true.
      INSERT mv_cell INTO TABLE mt_cell.
      " a cell over several columns has its text in the first of them
      DO mv_colspan - 1 TIMES.
        INSERT `` INTO TABLE mt_cell.
      ENDDO.
      IF mv_rowspan > 1.
        WHILE lines( mt_rowspan ) < lines( mt_cell ).
          INSERT 0 INTO TABLE mt_rowspan.
        ENDWHILE.
        lv_column = lines( mt_cell ).
        DO mv_colspan TIMES.
          temp42 = sy-tabix.
          READ TABLE mt_rowspan INDEX lv_column ASSIGNING <temp41>.
          sy-tabix = temp42.
          IF sy-subrc <> 0.
            ASSERT 1 = 0.
          ENDIF.
          <temp41> = mv_rowspan - 1.
          lv_column = lv_column - 1.
        ENDDO.
      ENDIF.
    ENDIF.
    mv_cell_open = abap_false.
    mv_blank = abap_false.
    CLEAR mv_cell.

  ENDMETHOD.

  METHOD row_end.
      FIELD-SYMBOLS <rows> LIKE LINE OF mt_rowspan.

    cell_end( ).
    " the cells of the rows above, to the right of the last one of this row
    IF mv_row_open = abap_true.
      LOOP AT mt_rowspan ASSIGNING <rows> FROM lines( mt_cell ) + 1 WHERE table_line > 0.
        <rows> = <rows> - 1.
      ENDLOOP.
    ENDIF.
    IF mv_row_open = abap_true AND mt_cell IS NOT INITIAL.
      " a first row of header cells only is the header row of the table
      IF mv_row_head = abap_true AND mt_title IS INITIAL AND mt_row IS INITIAL.
        mt_title = mt_cell.
      ELSE.
        INSERT mt_cell INTO TABLE mt_row.
      ENDIF.
    ENDIF.
    mv_row_open = abap_false.
    CLEAR mt_cell.

  ENDMETHOD.

  METHOD table_end.

    DATA lt_column TYPE zabapdoc_cl_adoc_pdf_layout=>ty_t_column.
    DATA ls_column TYPE zabapdoc_cl_adoc_pdf_layout=>ty_s_column.
    DATA lv_index TYPE i.
      FIELD-SYMBOLS <temp43> LIKE LINE OF mt_column_align.
      DATA temp44 LIKE sy-tabix.
        FIELD-SYMBOLS <row> LIKE LINE OF mt_row.
    DATA lv_count TYPE i.
        FIELD-SYMBOLS <temp45> LIKE LINE OF mt_title.
        DATA temp46 LIKE sy-tabix.
        FIELD-SYMBOLS <temp47> LIKE LINE OF mt_column_align.
        DATA temp48 LIKE sy-tabix.
    DATA temp49 TYPE zabapdoc_cl_adoc_pdf_layout=>ty_s_table_options.

    row_end( ).
    " a column no cell starts in - of a colspan wider than the table - is none
    lv_index = lines( mt_column_align ).
    WHILE lv_index >= 1.
      temp44 = sy-tabix.
      READ TABLE mt_column_align INDEX lv_index ASSIGNING <temp43>.
      sy-tabix = temp44.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      IF <temp43> = c_no_cell.
        DELETE mt_column_align INDEX lv_index.
        DELETE mt_title INDEX lv_index.
        LOOP AT mt_row ASSIGNING <row>.
          DELETE <row> INDEX lv_index.
        ENDLOOP.
      ENDIF.
      lv_index = lv_index - 1.
    ENDWHILE.
    lv_count = lines( mt_column_align ).
    LOOP AT mt_row ASSIGNING <row>.
      DELETE <row> FROM lv_count + 1.
    ENDLOOP.
    IF lv_count > 0 OR mv_caption IS NOT INITIAL.
      item_body( ).
    ENDIF.
    IF mv_caption IS NOT INITIAL.
      " above the table, and on the page it starts on
      gap( ).
      mo_layout->set_font( font = mo_font
                           size = mv_size ).
      mo_layout->set_color( mv_color ).
      mo_layout->ensure_space( mv_size * 4 / mv_scale ).
      mo_layout->text( val   = mv_caption
                       align = `C` ).
      mv_drawn = abap_true.
      CLEAR mv_caption.
    ENDIF.
    IF lv_count = 0.
      RETURN.
    ENDIF.

    " the columns share the width; the titles are those of the header row
    DO lv_count TIMES.
      CLEAR ls_column.
      ls_column-name = |C{ sy-index }|.
      IF sy-index <= lines( mt_title ).
        temp46 = sy-tabix.
        READ TABLE mt_title INDEX sy-index ASSIGNING <temp45>.
        sy-tabix = temp46.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        ls_column-title = <temp45>.
      ENDIF.
      IF sy-index <= lines( mt_column_align ).
        temp48 = sy-tabix.
        READ TABLE mt_column_align INDEX sy-index ASSIGNING <temp47>.
        sy-tabix = temp48.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        ls_column-align = <temp47>.
      ENDIF.
      " justified is nothing a cell knows
      IF ls_column-align = `J`.
        ls_column-align = `L`.
      ENDIF.
      INSERT ls_column INTO TABLE lt_column.
    ENDDO.

    gap( ).
    mo_layout->set_font( font = mo_font
                         size = mv_size ).
    mo_layout->set_color( mv_color ).
    CLEAR temp49.
    temp49-rtl = mv_table_rtl.
    mo_layout->table_text( columns     = lt_column
                           rows        = mt_row
                           header_font = bold_font( )
                           options     = temp49 ).
    mv_drawn = abap_true.
    mv_gap = mv_size / 2.
    mv_inline = openers( ).
    mv_text = abap_false.
    mv_fresh = abap_true.
    mv_blank = abap_false.
    CLEAR mt_row.
    CLEAR mt_title.
    CLEAR mt_column_align.

  ENDMETHOD.

  METHOD bold_font.

    DATA lo_std TYPE REF TO zabapdoc_cl_adoc_pdf_font_std.

    " a standard font has a bold cut; an embedded one is what it is
    result = mo_font.
    TRY.
        lo_std ?= mo_font.
        result = mo_pdf->font( zabapdoc_cl_adoc_pdf_font_std=>styled( name   = lo_std->name( )
                                                                      bold   = abap_true
                                                                      italic = abap_false ) ).
      CATCH cx_sy_move_cast_error ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD attribute.

    DATA lv_off  TYPE i.
    DATA lv_at   TYPE i.
    DATA lv_end  TYPE i.
    DATA lv_rest TYPE string.

    DATA lv_low TYPE string.
    DATA lv_len TYPE i.
      DATA lv_quote TYPE string.
    lv_low = to_lower( attrs ).
    lv_len = strlen( lv_low ).
    WHILE lv_off < lv_len.
      lv_at = find( val = lv_low
                    sub = name
                    off = lv_off ).
      IF lv_at < 0.
        RETURN.
      ENDIF.
      lv_end = lv_at + strlen( name ).
      lv_off = lv_end.
      " a name of its own: a blank or nothing before it, a = behind it
      IF lv_at > 0 AND substring( val = lv_low
                                  off = lv_at - 1
                                  len = 1 ) <> ` `.
        CONTINUE.
      ENDIF.
      lv_rest = shift_left( val = substring( val = attrs
                                             off = lv_end )
                            sub = ` ` ).
      IF lv_rest IS INITIAL.
        RETURN.
      ENDIF.
      IF substring( val = lv_rest
                    len = 1 ) <> `=`.
        CONTINUE.
      ENDIF.
      lv_rest = shift_left( val = substring( val = lv_rest
                                             off = 1 )
                            sub = ` ` ).
      IF lv_rest IS INITIAL.
        RETURN.
      ENDIF.
      " in quotes of either kind, or up to the next blank
      lv_quote = substring( val = lv_rest
                                  len = 1 ).
      IF lv_quote = `"` OR lv_quote = `'`.
        lv_rest = substring( val = lv_rest
                             off = 1 ).
        lv_at = find( val = lv_rest
                      sub = lv_quote ).
      ELSE.
        lv_at = find( val = lv_rest
                      sub = ` ` ).
      ENDIF.
      IF lv_at < 0.
        result = lv_rest.
      ELSE.
        result = substring( val = lv_rest
                            len = lv_at ).
      ENDIF.
      " a slash that closes the tag is no part of the value
      IF lv_quote <> `"` AND lv_quote <> `'` AND strlen( result ) > 1 AND substring( val = result
                                                                                     off = strlen( result ) - 1 ) = `/`.
        result = substring( val = result
                            len = strlen( result ) - 1 ).
      ENDIF.
      RETURN.
    ENDWHILE.

  ENDMETHOD.

  METHOD style_value.

    DATA lv_key   TYPE string.
    DATA lv_value TYPE string.

    TYPES temp5 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_part TYPE temp5.
    DATA lv_part LIKE LINE OF lt_part.
    SPLIT style AT `;` INTO TABLE lt_part.
    LOOP AT lt_part INTO lv_part.
      CLEAR lv_key.
      CLEAR lv_value.
      SPLIT lv_part AT `:` INTO lv_key lv_value.
      IF to_lower( condense( lv_key ) ) = name.
        result = to_lower( condense( lv_value ) ).
        " red !important
        IF result CA `!`.
          result = condense( substring_before( val = result
                                               sub = `!` ) ).
        ENDIF.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD color_value.

    DATA lv_value TYPE string.
    DATA temp50 TYPE string.
    lv_value = to_upper( condense( val ) ).
    IF lv_value IS INITIAL.
      RETURN.
    ENDIF.
    IF substring( val = lv_value
                  len = 1 ) = `#`.
      lv_value = substring( val = lv_value
                            off = 1 ).
      " #RGB is #RRGGBB
      IF strlen( lv_value ) = 3.
        lv_value = |{ lv_value(1) }{ lv_value(1) }{ lv_value+1(1) }{ lv_value+1(1) }{ lv_value+2(1) }{ lv_value+2(1) }|.
      ENDIF.
      IF strlen( lv_value ) = 6 AND lv_value CO `0123456789ABCDEF`.
        result = lv_value.
      ENDIF.
      RETURN.
    ENDIF.
    IF strlen( lv_value ) > 4 AND substring( val = lv_value
                                             len = 3 ) = `RGB`.
      result = color_rgb( lv_value ).
      RETURN.
    ENDIF.
    CASE lv_value.
      WHEN `AQUA`.
        temp50 = `00FFFF`.
      WHEN `CYAN`.
        temp50 = `00FFFF`.
      WHEN `FUCHSIA`.
        temp50 = `FF00FF`.
      WHEN `MAGENTA`.
        temp50 = `FF00FF`.
      WHEN `LIME`.
        temp50 = `00FF00`.
      WHEN `OLIVE`.
        temp50 = `808000`.
      WHEN `BLACK`.
        temp50 = `000000`.
      WHEN `WHITE`.
        temp50 = `FFFFFF`.
      WHEN `RED`.
        temp50 = `FF0000`.
      WHEN `GREEN`.
        temp50 = `008000`.
      WHEN `BLUE`.
        temp50 = `0000FF`.
      WHEN `GRAY`.
        temp50 = `808080`.
      WHEN `GREY`.
        temp50 = `808080`.
      WHEN `SILVER`.
        temp50 = `C0C0C0`.
      WHEN `YELLOW`.
        temp50 = `FFFF00`.
      WHEN `ORANGE`.
        temp50 = `FFA500`.
      WHEN `NAVY`.
        temp50 = `000080`.
      WHEN `MAROON`.
        temp50 = `800000`.
      WHEN `PURPLE`.
        temp50 = `800080`.
      WHEN `TEAL`.
        temp50 = `008080`.
      WHEN OTHERS.
        temp50 = ``.
    ENDCASE.
    result = temp50.

  ENDMETHOD.

  METHOD color_rgb.

    DATA lt_part  TYPE string_table.
    DATA lv_part  TYPE string.
    DATA lv_value TYPE f.
    DATA lv_code  TYPE i.
    DATA lv_x     TYPE x LENGTH 1.
    DATA lv_hex   TYPE string.

    " rgb(255, 0, 0), rgba(255, 0, 0, 0.5), rgb(100% 0% 0% / 50%): the
    " first three; how much shows through is left out
    DATA lv_text TYPE string.
      DATA lv_percent TYPE abap_bool.
      DATA temp57 TYPE xsdboolean.
    lv_text = translate( val  = substring_after( val = val
                                                       sub = `(` )
                               from = `,/)`
                               to   = `   ` ).
    SPLIT condense( lv_text ) AT ` ` INTO TABLE lt_part.
    IF lines( lt_part ) < 3.
      RETURN.
    ENDIF.
    LOOP AT lt_part INTO lv_part TO 3.
      temp57 = boolc( lv_part CS `%` ).
      lv_percent = temp57.
      lv_part = replace( val  = lv_part
                         sub  = `%`
                         with = `` ).
      IF lv_part IS INITIAL OR lv_part CN `0123456789.` OR lv_part NA `0123456789` OR strlen( lv_part ) > 9
          OR count( val = lv_part
                    sub = `.` ) > 1.
        CLEAR result.
        RETURN.
      ENDIF.
      " `.5` is a number of a style sheet
      lv_value = |0{ lv_part }|.
      IF lv_percent = abap_true.
        lv_value = lv_value * 255 / 100.
      ENDIF.
      IF lv_value > 255.
        lv_value = 255.
      ENDIF.
      lv_code = lv_value.
      lv_x = lv_code.
      lv_hex = lv_x.
      result = result && lv_hex.
    ENDLOOP.

  ENDMETHOD.

  METHOD align_value.

    DATA lv_align TYPE string.
    DATA temp51 TYPE string.
    lv_align = style_value( style = attribute( attrs = attrs
                                                     name  = `style` )
                                  name  = `text-align` ).
    IF lv_align IS INITIAL.
      lv_align = to_lower( attribute( attrs = attrs
                                      name  = `align` ) ).
    ENDIF.
    CASE lv_align.
      WHEN `left`.
        temp51 = `L`.
      WHEN `center`.
        temp51 = `C`.
      WHEN `right`.
        temp51 = `R`.
      WHEN `justify`.
        temp51 = `J`.
      WHEN OTHERS.
        temp51 = ``.
    ENDCASE.
    result = temp51.

  ENDMETHOD.

  METHOD collapse.

    result = replace( val  = val
                      sub  = |\r|
                      with = ` `
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = |\n|
                      with = ` `
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = |\t|
                      with = ` `
                      occ  = 0 ).
    IF result IS INITIAL OR result NA ` `.
      RETURN.
    ENDIF.
    " between two marks the blanks at both ends are kept, as one each
    result = condense( |x{ result }x| ).
    result = substring( val = result
                        off = 1
                        len = strlen( result ) - 2 ).

  ENDMETHOD.

  METHOD entities.

    DATA lv_off  TYPE i.
    DATA lv_amp  TYPE i.
    DATA lv_semi TYPE i.
    DATA lv_name TYPE string.
    DATA lv_code TYPE i.
    DATA lv_x    TYPE x LENGTH 4.
    DATA lv_named TYPE string.
    TYPES temp6 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_windows TYPE temp6.
    DATA lv_len TYPE i.
          DATA lv_hex TYPE string.
          DATA lv_digits TYPE string.
          DATA lv_at TYPE i.
            DATA lv_value TYPE string.
        FIELD-SYMBOLS <temp52> LIKE LINE OF lt_windows.
        DATA temp53 LIKE sy-tabix.

    IF val NA `&`.
      result = val.
      RETURN.
    ENDIF.

    " the entities of HTML 4; any other stays as it is written
    lv_named = ` apos=39 quot=34 amp=38 lt=60 gt=62 nbsp=160 iexcl=161 cent=162 pound=163 curren=164 yen=165 ` &&
                     `brvbar=166 sect=167 uml=168 copy=169 ordf=170 laquo=171 not=172 shy=173 reg=174 macr=175 ` &&
                     `deg=176 plusmn=177 sup2=178 sup3=179 acute=180 micro=181 para=182 middot=183 cedil=184 ` &&
                     `sup1=185 ordm=186 raquo=187 frac14=188 frac12=189 frac34=190 iquest=191 Agrave=192 Aacute=193 ` &&
                     `Acirc=194 Atilde=195 Auml=196 Aring=197 AElig=198 Ccedil=199 Egrave=200 Eacute=201 Ecirc=202 ` &&
                     `Euml=203 Igrave=204 Iacute=205 Icirc=206 Iuml=207 ETH=208 Ntilde=209 Ograve=210 Oacute=211 ` &&
                     `Ocirc=212 Otilde=213 Ouml=214 times=215 Oslash=216 Ugrave=217 Uacute=218 Ucirc=219 Uuml=220 ` &&
                     `Yacute=221 THORN=222 szlig=223 agrave=224 aacute=225 acirc=226 atilde=227 auml=228 aring=229 ` &&
                     `aelig=230 ccedil=231 egrave=232 eacute=233 ecirc=234 euml=235 igrave=236 iacute=237 icirc=238 ` &&
                     `iuml=239 eth=240 ntilde=241 ograve=242 oacute=243 ocirc=244 otilde=245 ouml=246 divide=247 ` &&
                     `oslash=248 ugrave=249 uacute=250 ucirc=251 uuml=252 yacute=253 thorn=254 yuml=255 OElig=338 ` &&
                     `oelig=339 Scaron=352 scaron=353 Yuml=376 fnof=402 circ=710 tilde=732 Alpha=913 Beta=914 ` &&
                     `Gamma=915 Delta=916 Epsilon=917 Zeta=918 Eta=919 Theta=920 Iota=921 Kappa=922 Lambda=923 ` &&
                     `Mu=924 Nu=925 Xi=926 Omicron=927 Pi=928 Rho=929 Sigma=931 Tau=932 Upsilon=933 Phi=934 Chi=935 ` &&
                     `Psi=936 Omega=937 alpha=945 beta=946 gamma=947 delta=948 epsilon=949 zeta=950 eta=951 ` &&
                     `theta=952 iota=953 kappa=954 lambda=955 mu=956 nu=957 xi=958 omicron=959 pi=960 rho=961 ` &&
                     `sigmaf=962 sigma=963 tau=964 upsilon=965 phi=966 chi=967 psi=968 omega=969 thetasym=977 ` &&
                     `upsih=978 piv=982 ensp=8194 emsp=8195 thinsp=8201 zwnj=8204 zwj=8205 lrm=8206 rlm=8207 ` &&
                     `ndash=8211 mdash=8212 lsquo=8216 rsquo=8217 sbquo=8218 ldquo=8220 rdquo=8221 bdquo=8222 ` &&
                     `dagger=8224 Dagger=8225 bull=8226 hellip=8230 permil=8240 prime=8242 Prime=8243 lsaquo=8249 ` &&
                     `rsaquo=8250 oline=8254 frasl=8260 euro=8364 image=8465 weierp=8472 real=8476 trade=8482 ` &&
                     `alefsym=8501 larr=8592 uarr=8593 rarr=8594 darr=8595 harr=8596 crarr=8629 lArr=8656 uArr=8657 ` &&
                     `rArr=8658 dArr=8659 hArr=8660 forall=8704 part=8706 exist=8707 empty=8709 nabla=8711 isin=8712 ` &&
                     `notin=8713 ni=8715 prod=8719 sum=8721 minus=8722 lowast=8727 radic=8730 prop=8733 infin=8734 ` &&
                     `ang=8736 and=8743 or=8744 cap=8745 cup=8746 int=8747 there4=8756 sim=8764 cong=8773 asymp=8776 ` &&
                     `ne=8800 equiv=8801 le=8804 ge=8805 sub=8834 sup=8835 nsub=8836 sube=8838 supe=8839 oplus=8853 ` &&
                     `otimes=8855 perp=8869 sdot=8901 lceil=8968 rceil=8969 lfloor=8970 rfloor=8971 lang=9001 ` &&
                     `rang=9002 loz=9674 spades=9824 clubs=9827 hearts=9829 diams=9830 `.

    SPLIT `8364 129 8218 402 8222 8230 8224 8225 710 8240 352 8249 338 141 381 143 144 8216 8217 ` &&
          `8220 8221 8226 8211 8212 732 8482 353 8250 339 157 382 376` AT ` ` INTO TABLE lt_windows.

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
      lv_code = 0.
      IF lv_semi > lv_amp + 1 AND lv_semi - lv_amp <= 10.
        lv_name = substring( val = val
                             off = lv_amp + 1
                             len = lv_semi - lv_amp - 1 ).
        IF strlen( lv_name ) > 2 AND to_lower( substring( val = lv_name
                                                          len = 2 ) ) = `#x`.
          " in hex, up to six digits (U+10FFFF), padded to the four bytes of lv_x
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
        ELSE.
          lv_at = find( val  = lv_named
                              sub  = | { lv_name }=|
                              case = abap_true ).
          IF lv_at >= 0 AND lv_name CO `abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789`.
            lv_value = substring( val = lv_named
                                        off = lv_at + strlen( lv_name ) + 2 ).
            lv_value = substring_before( val = lv_value
                                         sub = ` ` ).
            lv_code = lv_value.
          ENDIF.
        ENDIF.
      ENDIF.
      " 80 to 9F are the characters of Windows-1252, as a browser reads
      " them; a control character and half of a pair are none
      IF lv_code >= 128 AND lv_code <= 159.
        temp53 = sy-tabix.
        READ TABLE lt_windows INDEX lv_code - 127 ASSIGNING <temp52>.
        sy-tabix = temp53.
        IF sy-subrc <> 0.
          ASSERT 1 = 0.
        ENDIF.
        lv_code = <temp52>.
      ELSEIF ( lv_code < 32 AND lv_code <> 9 AND lv_code <> 10 AND lv_code <> 13 )
          OR ( lv_code >= 55296 AND lv_code <= 57343 ).
        lv_code = 0.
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

ENDCLASS.
