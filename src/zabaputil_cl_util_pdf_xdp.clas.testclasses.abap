CLASS ltcl_xdp DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    DATA ms_result TYPE zabaputil_cl_util_pdf_xdp=>ty_s_result.

    METHODS page_and_margins        FOR TESTING.
    METHODS page_turned             FOR TESTING.
    METHODS page_of_its_own_size    FOR TESTING.
    METHODS master_page_every_page  FOR TESTING.
    METHODS text_at_its_place       FOR TESTING.
    METHODS units_of_a_length       FOR TESTING.
    METHODS fonts_and_alignment     FOR TESTING.
    METHODS text_in_its_box         FOR TESTING.
    METHODS entities_of_a_text      FOR TESTING.
    METHODS field_as_placeholder    FOR TESTING.
    METHODS field_formats           FOR TESTING.
    METHODS field_with_caption      FOR TESTING.
    METHODS caption_above           FOR TESTING.
    METHODS field_unbound           FOR TESTING.
    METHODS path_of_a_subform       FOR TESTING.
    METHODS hidden_object           FOR TESTING.
    METHODS rich_text               FOR TESTING.
    METHODS field_in_a_text         FOR TESTING.
    METHODS rectangle_and_lines     FOR TESTING.
    METHODS border_of_a_subform     FOR TESTING.
    METHODS turned_object           FOR TESTING.
    METHODS image_of_the_template   FOR TESTING.
    METHODS image_of_the_data       FOR TESTING.
    METHODS barcodes                FOR TESTING.
    METHODS flow_down               FOR TESTING.
    METHODS flow_across             FOR TESTING.
    METHODS table_of_rows           FOR TESTING.
    METHODS repeated_subform        FOR TESTING.
    METHODS scripts_left_out        FOR TESTING.
    METHODS widgets_left_out        FOR TESTING.
    METHODS icon_font               FOR TESTING.
    METHODS content_beyond_the_page FOR TESTING.
    METHODS no_template             FOR TESTING.
    METHODS form_alone              FOR TESTING.
    METHODS form_is_printed         FOR TESTING.

    "! A template as the form builder writes it: A4 with a content area
    "! that starts 20 mm from the left and 30 mm from the top
    "! @parameter body   | what stands below the page set
    "! @parameter master | what stands on the master page
    "! @parameter page   | the medium and the content area, when not A4
    METHODS xdp
      IMPORTING
        body          TYPE string
        master        TYPE string OPTIONAL
        page          TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    "! Convert a template into ms_result
    METHODS convert
      IMPORTING
        body   TYPE string
        master TYPE string OPTIONAL
        page   TYPE string OPTIONAL.

    "! The element of a name; the test fails without it
    METHODS element
      IMPORTING
        name          TYPE string
      RETURNING
        VALUE(result) TYPE zabaputil_cl_util_pdf_form=>ty_s_element.

    "! Where an element stands: x, y, w and h with two decimals
    METHODS box
      IMPORTING
        name          TYPE string
      RETURNING
        VALUE(result) TYPE string.

    "! The fields of the result, a line each: path, kind and parent
    METHODS fields
      RETURNING
        VALUE(result) TYPE string.

    METHODS has_note
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE abap_bool.

ENDCLASS.

CLASS ltcl_xdp IMPLEMENTATION.

  METHOD xdp.
    DATA(lv_page) = page.
    IF lv_page IS INITIAL.
      lv_page = `<contentArea x="20mm" y="30mm" w="170mm" h="237mm"/>` &&
                `<medium stock="a4" short="210mm" long="297mm"/>`.
    ENDIF.
    result = `<?xml version="1.0" encoding="UTF-8"?>` &&
             `<xdp:xdp xmlns:xdp="http://ns.adobe.com/xdp/">` &&
             `<template xmlns="http://www.xfa.org/schema/xfa-template/3.3/">` &&
             `<subform name="form1" layout="tb" locale="en_US">` &&
             `<pageSet><pageArea name="Page1" id="Page1">` && lv_page && master && `</pageArea></pageSet>` &&
             body &&
             `</subform></template></xdp:xdp>`.
  ENDMETHOD.

  METHOD convert.
    ms_result = zabaputil_cl_util_pdf_xdp=>convert( xdp( body   = body
                                                         master = master
                                                         page   = page ) ).
  ENDMETHOD.

  METHOD element.
    IF NOT line_exists( ms_result-form-t_element[ name = name ] ).
      cl_abap_unit_assert=>fail( |no element { name }| ).
    ENDIF.
    result = ms_result-form-t_element[ name = name ].
  ENDMETHOD.

  METHOD box.
    DATA(ls_element) = element( name ).
    result = |{ ls_element-x } { ls_element-y } { ls_element-w } { ls_element-h }|.
  ENDMETHOD.

  METHOD fields.
    LOOP AT ms_result-t_field INTO DATA(ls_field).
      IF result IS NOT INITIAL.
        result = result && `, `.
      ENDIF.
      result = result && ls_field-path && ` ` && ls_field-kind.
      IF ls_field-parent IS NOT INITIAL.
        result = result && ` of ` && ls_field-parent.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD has_note.
    result = abap_false.
    LOOP AT ms_result-t_note INTO DATA(lv_note).
      IF lv_note CS val.
        result = abap_true.
      ENDIF.
    ENDLOOP.
  ENDMETHOD.

  METHOD page_and_margins.
    convert( `<subform name="Body" w="170mm" h="100mm"/>` ).
    cl_abap_unit_assert=>assert_equals( exp = `form1` act = ms_result-form-name ).
    cl_abap_unit_assert=>assert_equals( exp = `A4` act = ms_result-form-format ).
    cl_abap_unit_assert=>assert_equals( exp = `P` act = ms_result-form-orientation ).
    cl_abap_unit_assert=>assert_true( ms_result-form-absolute ).
    " the content area of 170 x 237 mm at 20, 30 on a page of 210 x 297 mm
    cl_abap_unit_assert=>assert_equals( exp = `20.00 30.00 20.00 30.00`
                                        act = |{ ms_result-form-margin_left } { ms_result-form-margin_top } | &&
                                              |{ ms_result-form-margin_right } { ms_result-form-margin_bottom }| ).
    cl_abap_unit_assert=>assert_initial( ms_result-form-t_element ).
    cl_abap_unit_assert=>assert_initial( ms_result-t_note ).
  ENDMETHOD.

  METHOD page_turned.
    convert( page = `<contentArea x="5mm" y="5mm" w="287mm" h="200mm"/>` &&
                    `<medium stock="a4" short="210mm" long="297mm" orientation="landscape"/>`
             body = `<subform name="Body" w="287mm" h="100mm"/>` ).
    cl_abap_unit_assert=>assert_equals( exp = `A4` act = ms_result-form-format ).
    cl_abap_unit_assert=>assert_equals( exp = `L` act = ms_result-form-orientation ).
    cl_abap_unit_assert=>assert_equals( exp = `5.00 5.00`
                                        act = |{ ms_result-form-margin_right } { ms_result-form-margin_bottom }| ).
  ENDMETHOD.

  METHOD page_of_its_own_size.
    " a label of 80 x 62 mm: no format has that size
    convert( page = `<contentArea x="4mm" y="4mm" w="72mm" h="54mm"/>` &&
                    `<medium short="62mm" long="80mm" orientation="landscape"/>`
             body = `<subform name="Body" w="72mm" h="54mm"/>` ).
    cl_abap_unit_assert=>assert_equals( exp = `80x62` act = ms_result-form-format ).
    cl_abap_unit_assert=>assert_equals( exp = `P` act = ms_result-form-orientation ).
  ENDMETHOD.

  METHOD master_page_every_page.
    " what the master page has is on every page, at its place on the page
    convert( master = `<draw name="Logo" x="20mm" y="10mm" w="60mm" h="8mm"><value><text>ACME</text></value></draw>`
             body   = `<subform name="Body" w="170mm" h="100mm">` &&
                      `<draw name="Title" x="10mm" y="5mm" w="80mm" h="10mm"><value><text>Invoice</text></value></draw>` &&
                      `</subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( ms_result-form-t_element ) ).
    cl_abap_unit_assert=>assert_true( element( `Logo` )-every_page ).
    cl_abap_unit_assert=>assert_equals( exp = `20.00 10.00 60.00 0.00` act = box( `Logo` ) ).
    cl_abap_unit_assert=>assert_false( element( `Title` )-every_page ).
  ENDMETHOD.

  METHOD text_at_its_place.
    " inside the content area: 20 + 10, 30 + 5; the height of its box is
    " not the height of the element - a text with a height pushes what follows
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<draw name="Title" x="10mm" y="5mm" w="80mm" h="10mm"><value><text>Invoice</text></value></draw>` &&
             `</subform>` ).
    DATA(ls_element) = element( `Title` ).
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_pdf_form=>cs_type-text act = ls_element-type ).
    cl_abap_unit_assert=>assert_equals( exp = `Invoice` act = ls_element-text ).
    cl_abap_unit_assert=>assert_equals( exp = `30.00 35.00 80.00 0.00` act = box( `Title` ) ).
    cl_abap_unit_assert=>assert_false( ls_element-markup ).
  ENDMETHOD.

  METHOD units_of_a_length.
    " an inch, 72 points and 2.54 cm are 25.4 mm; a text without a height
    " grows, and is a line of 10 points high for a start
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<draw name="Grows" x="1in" y="72pt" w="2.54cm"><value><text>a</text></value></draw>` &&
             `</subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = `45.40 55.40 25.40 4.41` act = box( `Grows` ) ).
  ENDMETHOD.

  METHOD fonts_and_alignment.
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<draw name="A" x="0mm" y="0mm" w="80mm" h="10mm"><value><text>a</text></value>` &&
             `<font typeface="Arial" size="14pt" weight="bold"/><para hAlign="center"/></draw>` &&
             `<draw name="B" x="0mm" y="10mm" w="80mm" h="10mm"><value><text>b</text></value>` &&
             `<font typeface="Times New Roman" size="12pt" posture="italic"><fill><color value="255,0,0"/></fill></font>` &&
             `<para hAlign="right"/></draw>` &&
             `<draw name="C" x="0mm" y="20mm" w="80mm" h="10mm"><value><text>c</text></value>` &&
             `<font typeface="Courier New" weight="bold" posture="italic"/><para hAlign="justify"/></draw>` &&
             `<draw name="D" x="0mm" y="30mm" w="80mm" h="10mm"><value><text>d</text></value>` &&
             `<font typeface="Wingdings"/></draw>` &&
             `</subform>` ).
    DATA(ls_element) = element( `A` ).
    cl_abap_unit_assert=>assert_equals( exp = `Helvetica-Bold` act = ls_element-font ).
    cl_abap_unit_assert=>assert_equals( exp = 14 act = ls_element-size ).
    cl_abap_unit_assert=>assert_equals( exp = `C` act = ls_element-align ).
    ls_element = element( `B` ).
    cl_abap_unit_assert=>assert_equals( exp = `Times-Italic` act = ls_element-font ).
    cl_abap_unit_assert=>assert_equals( exp = `FF0000` act = ls_element-color ).
    cl_abap_unit_assert=>assert_equals( exp = `R` act = ls_element-align ).
    ls_element = element( `C` ).
    cl_abap_unit_assert=>assert_equals( exp = `Courier-BoldOblique` act = ls_element-font ).
    cl_abap_unit_assert=>assert_equals( exp = `J` act = ls_element-align ).
    " a font this library does not have: the font of the form, Helvetica
    cl_abap_unit_assert=>assert_initial( element( `D` )-font ).
    cl_abap_unit_assert=>assert_true( has_note( `the font Wingdings is no standard font` ) ).
  ENDMETHOD.

  METHOD text_in_its_box.
    " the subform at 20, 30 has insets of 2 and 3; a line of 10 points is
    " 4.41 mm high: in the middle of 20 mm it starts 7.8 mm down, at the
    " bottom 15.59 mm
    convert( `<subform name="Body" w="170mm" h="100mm"><margin leftInset="2mm" topInset="3mm"/>` &&
             `<draw name="Mid" x="0mm" y="0mm" w="40mm" h="20mm"><value><text>a</text></value>` &&
             `<para vAlign="middle"/><margin leftInset="1mm"/></draw>` &&
             `<draw name="Low" x="0mm" y="20mm" w="40mm" h="20mm"><value><text>b</text></value>` &&
             `<para vAlign="bottom"/></draw>` &&
             `</subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = `23.00 40.80 39.00 0.00` act = box( `Mid` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `22.00 68.59 40.00 0.00` act = box( `Low` ) ).
  ENDMETHOD.

  METHOD entities_of_a_text.
    " a brace would start a placeholder of the form - and there is none here
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<draw name="A" x="0mm" y="0mm" w="80mm" h="10mm">` &&
             `<value><text>Smith &amp; Sons &lt;Ltd&gt; &#228;&#x20AC;</text></value></draw>` &&
             `<draw name="B" x="0mm" y="10mm" w="80mm" h="10mm"><!-- a comment -->` &&
             `<value><text><![CDATA[1 < 2]]></text></value></draw>` &&
             `</subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = `Smith & Sons <Ltd> ` && zabaputil_cl_util_pdf_font_std=>char( 228 ) &&
                                              zabaputil_cl_util_pdf_font_std=>char( 8364 )
                                        act = element( `A` )-text ).
    cl_abap_unit_assert=>assert_equals( exp = `1 < 2` act = element( `B` )-text ).
  ENDMETHOD.

  METHOD field_as_placeholder.
    " what a field is bound to is the placeholder; without a binding its name is
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<field name="NAME" x="10mm" y="20mm" w="90mm" h="8mm"><ui><textEdit/></ui>` &&
             `<bind match="dataRef" ref="$.HEAD.NAME1"/></field>` &&
             `<field name="CITY" x="10mm" y="30mm" w="90mm" h="8mm"><ui><textEdit/></ui>` &&
             `<bind match="dataRef" ref="$record.HEAD.CITY"/></field>` &&
             `<field name="KUNNR" x="10mm" y="40mm" w="90mm" h="8mm"><ui><textEdit/></ui></field>` &&
             `<field name="Sum" x="10mm" y="50mm" w="90mm" h="8mm"><ui><textEdit/></ui><bind match="global"/></field>` &&
             `</subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = `{HEAD-NAME1}` act = element( `NAME` )-text ).
    cl_abap_unit_assert=>assert_equals( exp = `30.00 50.00 90.00 0.00` act = box( `NAME` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `{HEAD-CITY}` act = element( `CITY` )-text ).
    cl_abap_unit_assert=>assert_equals( exp = `{KUNNR}` act = element( `KUNNR` )-text ).
    cl_abap_unit_assert=>assert_equals( exp = `{SUM}` act = element( `Sum` )-text ).
    cl_abap_unit_assert=>assert_equals( exp = `HEAD-NAME1 VALUE, HEAD-CITY VALUE, KUNNR VALUE, SUM VALUE`
                                        act = fields( ) ).
  ENDMETHOD.

  METHOD field_formats.
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<field name="DATE" x="0mm" y="0mm" w="50mm" h="8mm"><ui><dateTimeEdit/></ui>` &&
             `<bind match="dataRef" ref="$.ERDAT"/></field>` &&
             `<field name="AMOUNT" x="0mm" y="10mm" w="50mm" h="8mm"><ui><numericEdit/></ui>` &&
             `<value><decimal fracDigits="2"/></value><bind match="dataRef" ref="$.NETWR"/></field>` &&
             `</subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = `{ERDAT:date}` act = element( `DATE` )-text ).
    cl_abap_unit_assert=>assert_equals( exp = `{NETWR:number:2}` act = element( `AMOUNT` )-text ).
    " the field is the component, not its format
    cl_abap_unit_assert=>assert_equals( exp = `ERDAT VALUE, NETWR VALUE` act = fields( ) ).
  ENDMETHOD.

  METHOD field_with_caption.
    " the caption takes 30 mm of the 90, the frame of the widget is around the value
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<field name="NAME" x="10mm" y="20mm" w="90mm" h="8mm">` &&
             `<ui><textEdit><border><edge/></border></textEdit></ui><font typeface="Arial" size="10pt"/>` &&
             `<caption reserve="30mm"><value><text>Name</text></value>` &&
             `<font typeface="Arial" size="10pt" weight="bold"/></caption>` &&
             `<bind match="dataRef" ref="$.NAME1"/></field>` &&
             `</subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lines( ms_result-form-t_element ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Name` act = element( `NAME_caption` )-text ).
    cl_abap_unit_assert=>assert_equals( exp = `Helvetica-Bold` act = element( `NAME_caption` )-font ).
    cl_abap_unit_assert=>assert_equals( exp = `30.00 50.00 30.00 0.00` act = box( `NAME_caption` ) ).
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_pdf_form=>cs_type-rect
                                        act = element( `NAME_border` )-type ).
    cl_abap_unit_assert=>assert_equals( exp = `60.00 50.00 60.00 8.00` act = box( `NAME_border` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `{NAME1}` act = element( `NAME` )-text ).
    " plain Helvetica is the font of a form, and not named
    cl_abap_unit_assert=>assert_initial( element( `NAME` )-font ).
    cl_abap_unit_assert=>assert_equals( exp = `60.00 50.00 60.00 0.00` act = box( `NAME` ) ).
  ENDMETHOD.

  METHOD caption_above.
    " 5 mm for the caption, its line of 4.41 mm in the middle of them; the
    " value of a field of several lines starts at the top of what is left
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<field name="Top" x="0mm" y="40mm" w="50mm" h="12mm"><ui><textEdit multiLine="1"/></ui>` &&
             `<caption placement="top" reserve="5mm"><value><text>Remark</text></value></caption>` &&
             `<bind match="dataRef" ref="$.REMARK"/><para vAlign="middle"/></field>` &&
             `</subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = `20.00 70.30 50.00 0.00` act = box( `Top_caption` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `20.00 75.00 50.00 0.00` act = box( `Top` ) ).
  ENDMETHOD.

  METHOD field_unbound.
    " bound to nothing: the text the template gives it - and no element without one
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<field name="Free" x="0mm" y="0mm" w="50mm" h="8mm"><ui><textEdit/></ui><bind match="none"/>` &&
             `<value><text>fixed</text></value></field>` &&
             `<field name="Empty" x="0mm" y="10mm" w="50mm" h="8mm"><ui><textEdit/></ui><bind match="none"/></field>` &&
             `</subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( ms_result-form-t_element ) ).
    cl_abap_unit_assert=>assert_equals( exp = `fixed` act = element( `Free` )-text ).
    cl_abap_unit_assert=>assert_initial( ms_result-t_field ).
  ENDMETHOD.

  METHOD path_of_a_subform.
    " a subform that is bound is a part of the path of what stands in it
    convert( `<subform name="Body" layout="tb" w="170mm">` &&
             `<subform name="Address" w="170mm" h="20mm"><bind match="dataRef" ref="$.HEAD"/>` &&
             `<field name="CITY" x="0mm" y="0mm" w="50mm" h="6mm"><ui><textEdit/></ui>` &&
             `<bind match="dataRef" ref="$.CITY"/></field>` &&
             `</subform></subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = `{HEAD-CITY}` act = element( `CITY` )-text ).
    cl_abap_unit_assert=>assert_equals( exp = `HEAD-CITY VALUE` act = fields( ) ).
  ENDMETHOD.

  METHOD hidden_object.
    " hidden in the template, hidden in the form - an editor shows it again
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<field name="Gone" x="0mm" y="0mm" w="50mm" h="8mm" presence="hidden"><ui><textEdit/></ui>` &&
             `<bind match="dataRef" ref="$.GONE"/></field>` &&
             `<subform name="Part" x="0mm" y="10mm" w="50mm" h="10mm" presence="hidden">` &&
             `<draw name="Inside" x="0mm" y="0mm" w="50mm" h="8mm"><value><text>a</text></value></draw></subform>` &&
             `<draw name="Shown" x="0mm" y="30mm" w="50mm" h="8mm"><value><text>b</text></value></draw>` &&
             `</subform>` ).
    cl_abap_unit_assert=>assert_true( element( `Gone` )-hidden ).
    cl_abap_unit_assert=>assert_true( element( `Inside` )-hidden ).
    cl_abap_unit_assert=>assert_false( element( `Shown` )-hidden ).
  ENDMETHOD.

  METHOD rich_text.
    " a paragraph a line, what is bold, italic, underlined or coloured as
    " the markup of the form, and a less-than sign as the markup has it
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<draw name="Rich" x="10mm" y="10mm" w="150mm" h="20mm"><value><exData contentType="text/html">` &&
             `<body xmlns="http://www.w3.org/1999/xhtml">` &&
             `<p>Dear <b>customer</b>,</p>` &&
             `<p><span style="font-style:italic;color:#cc0000">a &lt; b</span></p>` &&
             `<p style="font-weight:bold;text-decoration:underline">c<span style="xfa-spacerun:yes">&#160;&#160; </span>d<br/>e</p>` &&
             `</body></exData></value></draw>` &&
             `</subform>` ).
    DATA(ls_element) = element( `Rich` ).
    cl_abap_unit_assert=>assert_true( ls_element-markup ).
    cl_abap_unit_assert=>assert_equals( exp = |Dear <b>customer</b>,\n<i><color=CC0000>a <lt> b</color></i>\n<b><u>c   d\ne</u></b>|
                                        act = ls_element-text ).
  ENDMETHOD.

  METHOD field_in_a_text.
    " a field a text embeds is printed in that text, and not at its own place
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<draw name="Rich" x="10mm" y="10mm" w="150mm" h="20mm"><value><exData contentType="text/html">` &&
             `<body xmlns="http://www.w3.org/1999/xhtml" xmlns:xfa="http://www.xfa.org/schema/xfa-data/1.0/">` &&
             `<p>Greetings to <span xfa:embed="#ref1" xfa:embedType="uri" xfa:embedMode="raw"/>!</p>` &&
             `</body></exData></value></draw>` &&
             `<field name="CITY" id="ref1" x="0mm" y="0mm" w="20mm" h="5mm"><ui><textEdit/></ui>` &&
             `<bind match="dataRef" ref="$.HEAD.CITY"/></field>` &&
             `</subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( ms_result-form-t_element ) ).
    cl_abap_unit_assert=>assert_equals( exp = `Greetings to {HEAD-CITY}!` act = element( `Rich` )-text ).
    cl_abap_unit_assert=>assert_equals( exp = `HEAD-CITY VALUE` act = fields( ) ).
  ENDMETHOD.

  METHOD rectangle_and_lines.
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<draw name="Box" x="10mm" y="10mm" w="50mm" h="20mm"><value><rectangle>` &&
             `<edge thickness="1pt"><color value="0,0,255"/></edge><fill><color value="230,230,230"/></fill>` &&
             `</rectangle></value></draw>` &&
             `<draw name="Rule" x="10mm" y="40mm" w="100mm" h="0mm"><value><line><edge thickness="0.5pt"/></line></value></draw>` &&
             `<draw name="Down" x="10mm" y="50mm" w="0mm" h="30mm"><value><line><edge/></line></value></draw>` &&
             `<draw name="Up" x="20mm" y="50mm" w="30mm" h="30mm"><value><line slope="/"><edge/></line></value></draw>` &&
             `<draw name="None" x="20mm" y="90mm" w="30mm" h="0mm"><value><line><edge presence="hidden"/></line></value></draw>` &&
             `</subform>` ).
    DATA(ls_element) = element( `Box` ).
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_pdf_form=>cs_type-rect act = ls_element-type ).
    cl_abap_unit_assert=>assert_equals( exp = `30.00 40.00 50.00 20.00` act = box( `Box` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = ls_element-size ).
    cl_abap_unit_assert=>assert_equals( exp = `0000FF` act = ls_element-color ).
    cl_abap_unit_assert=>assert_equals( exp = `E6E6E6` act = ls_element-fill ).
    " a line lies flat, stands, or goes from the bottom left to the top right
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_pdf_form=>cs_type-line act = element( `Rule` )-type ).
    cl_abap_unit_assert=>assert_equals( exp = `30.00 70.00 100.00 0.00` act = box( `Rule` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `30.00 80.00 0.00 30.00` act = box( `Down` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `40.00 110.00 30.00 -30.00` act = box( `Up` ) ).
    cl_abap_unit_assert=>assert_false( xsdbool( line_exists( ms_result-form-t_element[ name = `None` ] ) ) ).
  ENDMETHOD.

  METHOD border_of_a_subform.
    " the border is behind what stands in the subform
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<subform name="Frame" x="10mm" y="10mm" w="60mm" h="30mm"><border><edge/><corner radius="2mm"/></border>` &&
             `<draw name="Inside" x="5mm" y="5mm" w="40mm" h="6mm"><value><text>a</text></value></draw>` &&
             `</subform></subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = `Frame_border` act = ms_result-form-t_element[ 1 ]-name ).
    cl_abap_unit_assert=>assert_equals( exp = `30.00 40.00 60.00 30.00` act = box( `Frame_border` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = element( `Frame_border` )-radius ).
    cl_abap_unit_assert=>assert_equals( exp = `35.00 45.00 40.00 0.00` act = box( `Inside` ) ).
  ENDMETHOD.

  METHOD turned_object.
    " turned by 90 degrees around its top left corner: what was 2 mm to
    " the right in it is 2 mm up on the page
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<draw name="Stub" x="120mm" y="60mm" w="40mm" h="6mm" rotate="90"><value><text>a</text></value>` &&
             `<margin leftInset="2mm"/></draw>` &&
             `</subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = 90 act = element( `Stub` )-angle ).
    cl_abap_unit_assert=>assert_equals( exp = `140.00 88.00 38.00 0.00` act = box( `Stub` ) ).
  ENDMETHOD.

  METHOD image_of_the_template.
    " a PNG file of one pixel, as base64
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<draw name="Pic" x="10mm" y="10mm" w="20mm" h="20mm"><value><image contentType="image/png">` &&
             `iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNkYPhfDwAChwGA60e6kgAAAABJRU5ErkJggg==` &&
             `</image></value></draw>` &&
             `<draw name="Link" x="40mm" y="10mm" w="20mm" h="20mm"><value><image href="http://example.org/a.png"/></value></draw>` &&
             `<draw name="Vector" x="70mm" y="10mm" w="20mm" h="20mm"><value>` &&
             `<image contentType="image/svg+xml">PHN2Zy8+</image></value></draw>` &&
             `</subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( ms_result-form-t_element ) ).
    DATA(ls_element) = element( `Pic` ).
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_pdf_form=>cs_type-image act = ls_element-type ).
    cl_abap_unit_assert=>assert_equals( exp = `30.00 40.00 20.00 20.00` act = box( `Pic` ) ).
    DATA(lv_hex) = |{ ls_element-image }|.
    cl_abap_unit_assert=>assert_equals( exp = `89504E470D0A1A0A` act = substring( val = lv_hex
                                                                                 len = 16 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 70 act = xstrlen( ls_element-image ) ).
    cl_abap_unit_assert=>assert_true( has_note( `Link: the image is a link to a file` ) ).
    cl_abap_unit_assert=>assert_true( has_note( `Vector: an image of the type image/svg+xml is not taken over` ) ).
  ENDMETHOD.

  METHOD image_of_the_data.
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<field name="PHOTO" x="70mm" y="10mm" w="20mm" h="20mm"><ui><imageEdit/></ui>` &&
             `<bind match="dataRef" ref="$.PHOTO"/></field>` &&
             `</subform>` ).
    DATA(ls_element) = element( `PHOTO` ).
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_pdf_form=>cs_type-image act = ls_element-type ).
    cl_abap_unit_assert=>assert_equals( exp = `PHOTO` act = ls_element-source ).
    cl_abap_unit_assert=>assert_equals( exp = `90.00 40.00 20.00 20.00` act = box( `PHOTO` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `PHOTO VALUE` act = fields( ) ).
  ENDMETHOD.

  METHOD barcodes.
    " a matrix code is a square of the smaller side; a symbology this
    " library does not have is a Code 128, and said so
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<field name="CODE" x="10mm" y="40mm" w="60mm" h="15mm"><ui><barcode type="code128B"/></ui>` &&
             `<bind match="dataRef" ref="$.VBELN"/></field>` &&
             `<field name="QR" x="80mm" y="40mm" w="30mm" h="20mm"><ui><barcode type="QRCode"/></ui>` &&
             `<bind match="dataRef" ref="$.URL"/></field>` &&
             `<field name="EAN" x="10mm" y="70mm" w="40mm" h="15mm"><ui><barcode type="ean13"/></ui>` &&
             `<bind match="dataRef" ref="$.EAN11"/></field>` &&
             `<field name="OLD" x="80mm" y="70mm" w="40mm" h="15mm"><ui><barcode type="code39"/></ui>` &&
             `<bind match="dataRef" ref="$.OLD"/></field>` &&
             `</subform>` ).
    DATA(ls_element) = element( `CODE` ).
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_pdf_form=>cs_type-barcode act = ls_element-type ).
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_pdf_barcode=>cs_type-code128 act = ls_element-symbology ).
    cl_abap_unit_assert=>assert_equals( exp = `{VBELN}` act = ls_element-text ).
    cl_abap_unit_assert=>assert_equals( exp = `30.00 70.00 60.00 15.00` act = box( `CODE` ) ).
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_pdf_barcode=>cs_type-qr act = element( `QR` )-symbology ).
    cl_abap_unit_assert=>assert_equals( exp = `100.00 70.00 20.00 20.00` act = box( `QR` ) ).
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_pdf_barcode=>cs_type-ean13 act = element( `EAN` )-symbology ).
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_pdf_barcode=>cs_type-code128 act = element( `OLD` )-symbology ).
    cl_abap_unit_assert=>assert_true( has_note( `OLD: a barcode of the type code39 is not known here` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( ms_result-t_note ) ).
  ENDMETHOD.

  METHOD flow_down.
    " what flows from the top down is laid out once, with the heights the template gives
    convert( `<subform name="Body" layout="tb" w="170mm">` &&
             `<draw name="A" w="170mm" h="10mm"><value><text>a</text></value></draw>` &&
             `<subform name="Part" w="170mm" h="20mm">` &&
             `<draw name="B" x="5mm" y="5mm" w="50mm" h="6mm"><value><text>b</text></value></draw></subform>` &&
             `<draw name="C" w="170mm" h="10mm"><value><text>c</text></value></draw>` &&
             `</subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = `20.00 30.00 170.00 0.00` act = box( `A` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `25.00 45.00 50.00 0.00` act = box( `B` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `20.00 60.00 170.00 0.00` act = box( `C` ) ).
  ENDMETHOD.

  METHOD flow_across.
    " from the left to the right, and a new line when the width is used up:
    " 60 + 30 fit into 100 mm, the third one does not
    convert( `<subform name="Body" layout="lr-tb" w="100mm">` &&
             `<draw name="A" w="60mm" h="10mm"><value><text>a</text></value></draw>` &&
             `<draw name="B" w="30mm" h="8mm"><value><text>b</text></value></draw>` &&
             `<draw name="C" w="60mm" h="10mm"><value><text>c</text></value></draw>` &&
             `</subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = `20.00 30.00 60.00 0.00` act = box( `A` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `80.00 30.00 30.00 0.00` act = box( `B` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `20.00 40.00 60.00 0.00` act = box( `C` ) ).
  ENDMETHOD.

  METHOD table_of_rows.
    " a row that repeats per row of the data is a table: its columns are
    " the fields of the row, their titles the row above it. The rows of a
    " table of an interface are T_ITEMS.DATA - the table is T_ITEMS
    convert( `<subform name="Body" layout="tb" w="170mm">` &&
             `<draw name="Intro" w="170mm" h="10mm"><value><text>Items</text></value></draw>` &&
             `<subform name="Items" layout="table" columnWidths="30mm 100mm 40mm">` &&
             `<subform name="Head" layout="row">` &&
             `<draw name="H1" h="7mm"><value><text>Pos</text></value><border><edge/></border></draw>` &&
             `<draw name="H2" h="7mm"><value><text>Text</text></value><border><edge/></border></draw>` &&
             `<draw name="H3" h="7mm"><value><text>Amount</text></value><border><edge/></border></draw>` &&
             `</subform>` &&
             `<subform name="DATA" layout="row"><occur min="0" max="-1"/>` &&
             `<bind match="dataRef" ref="$.T_ITEMS.DATA[*]"/>` &&
             `<field name="POSNR" h="7mm"><ui><textEdit/></ui><border><edge/></border>` &&
             `<bind match="dataRef" ref="$.POSNR"/></field>` &&
             `<field name="ARKTX" h="7mm"><ui><textEdit/></ui><border><edge/></border>` &&
             `<bind match="dataRef" ref="$.ARKTX"/></field>` &&
             `<field name="NETWR" h="7mm"><ui><numericEdit/></ui><border><edge/></border><para hAlign="right"/>` &&
             `<bind match="dataRef" ref="$.NETWR"/></field>` &&
             `</subform></subform>` &&
             `<draw name="After" w="170mm" h="10mm"><value><text>Thank you</text></value></draw>` &&
             `</subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lines( ms_result-form-t_element ) ).
    DATA(ls_element) = element( `Items` ).
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_pdf_form=>cs_type-table act = ls_element-type ).
    cl_abap_unit_assert=>assert_equals( exp = `T_ITEMS` act = ls_element-source ).
    cl_abap_unit_assert=>assert_equals( exp = `20.00 40.00 170.00` act = |{ ls_element-x } { ls_element-y } { ls_element-w }| ).
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lines( ls_element-t_column ) ).
    cl_abap_unit_assert=>assert_equals( exp = `POSNR Pos 30.00`
                                        act = |{ ls_element-t_column[ 1 ]-name } { ls_element-t_column[ 1 ]-title } | &&
                                              |{ ls_element-t_column[ 1 ]-width }| ).
    cl_abap_unit_assert=>assert_equals( exp = `ARKTX Text 100.00`
                                        act = |{ ls_element-t_column[ 2 ]-name } { ls_element-t_column[ 2 ]-title } | &&
                                              |{ ls_element-t_column[ 2 ]-width }| ).
    cl_abap_unit_assert=>assert_equals( exp = `NETWR Amount 40.00 R`
                                        act = |{ ls_element-t_column[ 3 ]-name } { ls_element-t_column[ 3 ]-title } | &&
                                              |{ ls_element-t_column[ 3 ]-width } { ls_element-t_column[ 3 ]-align }| ).
    " what stands below the table follows it: a header row and one row of 7 mm
    cl_abap_unit_assert=>assert_equals( exp = `20.00 54.00 170.00 0.00` act = box( `After` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `T_ITEMS TABLE, POSNR COLUMN of T_ITEMS, ARKTX COLUMN of T_ITEMS, ` &&
                                              `NETWR COLUMN of T_ITEMS`
                                        act = fields( ) ).
    cl_abap_unit_assert=>assert_initial( ms_result-t_note ).
  ENDMETHOD.

  METHOD repeated_subform.
    " a subform that repeats per row is a REPEAT block: what stands in it
    " belongs to the block, and its y is from the top of the block
    convert( `<subform name="Body" layout="tb" w="170mm">` &&
             `<subform name="Partner" w="170mm" h="20mm"><occur min="0" max="-1"/>` &&
             `<bind match="dataRef" ref="$.T_PARTNER.DATA[*]"/>` &&
             `<draw name="Label" x="0mm" y="2mm" w="30mm" h="6mm"><value><text>Partner</text></value></draw>` &&
             `<field name="NAME1" x="30mm" y="2mm" w="100mm" h="6mm"><ui><textEdit/></ui>` &&
             `<bind match="dataRef" ref="$.NAME1"/></field>` &&
             `<field name="ORT01" x="30mm" y="10mm" w="100mm" h="6mm"><ui><textEdit/></ui>` &&
             `<bind match="dataRef" ref="$.ORT01"/></field>` &&
             `</subform>` &&
             `<draw name="After" w="170mm" h="10mm"><value><text>End</text></value></draw>` &&
             `</subform>` ).
    DATA(ls_element) = element( `Partner` ).
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_pdf_form=>cs_type-repeat act = ls_element-type ).
    cl_abap_unit_assert=>assert_equals( exp = `T_PARTNER` act = ls_element-source ).
    cl_abap_unit_assert=>assert_equals( exp = `20.00 30.00 0.00 20.00` act = box( `Partner` ) ).
    cl_abap_unit_assert=>assert_initial( ls_element-block ).
    cl_abap_unit_assert=>assert_equals( exp = `Partner` act = element( `Label` )-block ).
    cl_abap_unit_assert=>assert_equals( exp = `20.00 2.00 30.00 0.00` act = box( `Label` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `{NAME1}` act = element( `NAME1` )-text ).
    cl_abap_unit_assert=>assert_equals( exp = `50.00 10.00 100.00 0.00` act = box( `ORT01` ) ).
    cl_abap_unit_assert=>assert_initial( element( `After` )-block ).
    cl_abap_unit_assert=>assert_equals( exp = `20.00 50.00 170.00 0.00` act = box( `After` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `T_PARTNER TABLE, NAME1 COLUMN of T_PARTNER, ORT01 COLUMN of T_PARTNER`
                                        act = fields( ) ).
  ENDMETHOD.

  METHOD scripts_left_out.
    " a script is not run and not translated: a note names who has one
    convert( `<subform name="Body" layout="tb" w="170mm">` &&
             `<variables><script name="lib" contentType="application/x-javascript">function f(){}</script></variables>` &&
             `<field name="Calc" w="50mm" h="6mm"><ui><textEdit/></ui><bind match="none"/>` &&
             `<event activity="initialize"><script contentType="application/x-javascript">` &&
             `if (a &lt; b) { this.rawValue = 1; }</script></event></field>` &&
             `<subform name="Next" w="170mm" h="20mm"><breakBefore targetType="pageArea"/></subform>` &&
             `</subform>` ).
    cl_abap_unit_assert=>assert_true( has_note( `Body: its script is not taken over` ) ).
    cl_abap_unit_assert=>assert_true( has_note( `Calc: its script is not taken over` ) ).
    cl_abap_unit_assert=>assert_true( has_note( `Next: its page break is not taken over` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lines( ms_result-t_note ) ).
    cl_abap_unit_assert=>assert_initial( ms_result-form-t_element ).
  ENDMETHOD.

  METHOD widgets_left_out.
    " a button is for a screen; a check box prints its value
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<field name="Sign" x="0mm" y="20mm" w="50mm" h="10mm"><ui><signature/></ui></field>` &&
             `<field name="Push" x="0mm" y="30mm" w="50mm" h="10mm"><ui><button/></ui>` &&
             `<caption><value><text>Send</text></value></caption></field>` &&
             `<field name="Check" x="0mm" y="40mm" w="30mm" h="6mm"><ui><checkButton/></ui>` &&
             `<bind match="dataRef" ref="$.FLAG"/></field>` &&
             `<draw name="Curve" x="0mm" y="50mm" w="10mm" h="10mm"><value><arc/></value></draw>` &&
             `</subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( ms_result-form-t_element ) ).
    cl_abap_unit_assert=>assert_equals( exp = `{FLAG}` act = element( `Check` )-text ).
    cl_abap_unit_assert=>assert_true( has_note( `Sign: a signature field is not taken over` ) ).
    cl_abap_unit_assert=>assert_true( has_note( `Check: a check box - its value is printed as text` ) ).
    cl_abap_unit_assert=>assert_true( has_note( `Curve: an arc is not taken over` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lines( ms_result-t_note ) ).
  ENDMETHOD.

  METHOD icon_font.
    " a symbol of an icon font is in the private use area: no standard
    " font has it, and a question mark is no stand-in
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<draw name="Icon" x="0mm" y="0mm" w="10mm" h="6mm"><value><text>&#xE000;</text></value>` &&
             `<font typeface="SAP-icons"/></draw>` &&
             `</subform>` ).
    cl_abap_unit_assert=>assert_initial( ms_result-form-t_element ).
    cl_abap_unit_assert=>assert_true( has_note( `Icon: the symbols of an icon font are not taken over` ) ).
  ENDMETHOD.

  METHOD content_beyond_the_page.
    convert( `<subform name="Body" layout="tb" w="170mm">` &&
             `<subform name="Tall" w="170mm" h="250mm">` &&
             `<draw name="Far" x="0mm" y="240mm" w="50mm" h="6mm"><value><text>a</text></value></draw>` &&
             `</subform></subform>` ).
    cl_abap_unit_assert=>assert_true( has_note( `the content is 250 mm high and a page has room for 237 mm` ) ).
  ENDMETHOD.

  METHOD no_template.
    TRY.
        zabaputil_cl_util_pdf_xdp=>convert( `<html><body>no form</body></html>` ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabaputil_cx_util_pdf_error INTO DATA(lx_error).
        cl_abap_unit_assert=>assert_true( xsdbool( lx_error->get_text( ) CS `no template element` ) ).
    ENDTRY.
    TRY.
        zabaputil_cl_util_pdf_xdp=>convert( `<template xmlns="http://www.xfa.org/schema/xfa-template/3.3/"></template>` ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabaputil_cx_util_pdf_error INTO lx_error.
        cl_abap_unit_assert=>assert_true( xsdbool( lx_error->get_text( ) CS `no subform` ) ).
    ENDTRY.
  ENDMETHOD.

  METHOD form_alone.
    DATA(lv_xdp) = xdp( `<subform name="Body" w="170mm" h="100mm">` &&
                        `<draw name="Title" x="10mm" y="5mm" w="80mm" h="10mm"><value><text>Invoice</text></value></draw>` &&
                        `</subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = zabaputil_cl_util_pdf_xdp=>convert( lv_xdp )-form
                                        act = zabaputil_cl_util_pdf_xdp=>to_form( lv_xdp ) ).
  ENDMETHOD.

  METHOD form_is_printed.
    " what comes back is a form as any other: a label of its own size
    " with a text, a frame and a barcode is a PDF file
    convert( page = `<contentArea x="4mm" y="4mm" w="72mm" h="54mm"/>` &&
                    `<medium short="62mm" long="80mm" orientation="landscape"/>`
             body = `<subform name="Body" w="72mm" h="54mm"><border><edge/></border>` &&
                    `<draw name="Title" x="2mm" y="2mm" w="60mm" h="8mm"><value><text>Ticket</text></value></draw>` &&
                    `<field name="CODE" x="2mm" y="20mm" w="60mm" h="15mm"><ui><barcode type="code128"/></ui>` &&
                    `<value><text>4711</text></value><bind match="none"/></field>` &&
                    `</subform>` ).
    DATA(lv_pdf) = |{ zabaputil_cl_util_pdf_form=>render( ms_result-form ) }|.
    " %PDF-
    cl_abap_unit_assert=>assert_equals( exp = `255044462D` act = substring( val = lv_pdf
                                                                           len = 10 ) ).
    " 80 x 62 mm in points
    DATA(lv_box) = |{ zabaputil_cl_util_pdf_context=>conv_get_xstring_by_string( `/MediaBox [0 0 226.772 175.748]` ) }|.
    cl_abap_unit_assert=>assert_true( xsdbool( lv_pdf CS lv_box ) ).
  ENDMETHOD.

ENDCLASS.
