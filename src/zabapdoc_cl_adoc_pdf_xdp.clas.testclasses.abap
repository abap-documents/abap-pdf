CLASS ltcl_xdp DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    DATA ms_result TYPE zabapdoc_cl_adoc_pdf_xdp=>ty_s_result.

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
    METHODS image_as_svg            FOR TESTING.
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
    METHODS value_in_its_frame      FOR TESTING.
    METHODS dashed_lines            FOR TESTING.
    METHODS border_of_some_edges    FOR TESTING.
    METHODS line_distance           FOR TESTING.
    METHODS check_boxes             FOR TESTING.
    METHODS script_hides_the_empty  FOR TESTING.
    METHODS script_of_a_subform     FOR TESTING.
    METHODS script_page_numbers     FOR TESTING.
    METHODS script_as_it_is_read    FOR TESTING.
    METHODS master_pages            FOR TESTING.
    METHODS master_page_positions   FOR TESTING.
    METHODS page_break_of_a_subform FOR TESTING.
    METHODS page_break_when_full    FOR TESTING.
    METHODS pages_are_printed       FOR TESTING.
    METHODS types_of_the_interface  FOR TESTING.
    METHODS types_without_a_context FOR TESTING.
    METHODS types_of_renamed_nodes  FOR TESTING.
    METHODS symbols_that_stay       FOR TESTING.
    METHODS no_template             FOR TESTING.
    METHODS form_alone              FOR TESTING.
    METHODS form_is_printed         FOR TESTING.
    METHODS brackets_in_attributes  FOR TESTING.
    METHODS template_of_the_configuration FOR TESTING.
    METHODS cells_over_columns      FOR TESTING.
    METHODS inactive_takes_no_room  FOR TESTING.
    METHODS anchor_of_an_object     FOR TESTING.
    METHODS caption_of_a_field      FOR TESTING.
    METHODS rich_text_lists         FOR TESTING.
    METHODS braces_of_a_text        FOR TESTING.
    METHODS flow_from_the_right     FOR TESTING.
    METHODS table_from_the_right    FOR TESTING.
    METHODS cells_from_the_right    FOR TESTING.
    METHODS choice_lists            FOR TESTING.
    METHODS radio_buttons           FOR TESTING.
    METHODS fragment_of_another_file FOR TESTING.
    METHODS script_with_no_name     FOR TESTING.

    "! A template as the form builder writes it: A4 with a content area
    "! that starts 20 mm from the left and 30 mm from the top
    "! @parameter body   | what stands below the page set
    "! @parameter master | what stands on the master page
    "! @parameter page   | the medium and the content area, when not A4
    "! @parameter set    | the master pages, when more than the one
    METHODS xdp
      IMPORTING
        body          TYPE string
        master        TYPE string OPTIONAL
        page          TYPE string OPTIONAL
        set           TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    "! Convert a template into ms_result
    METHODS convert
      IMPORTING
        body   TYPE string
        master TYPE string OPTIONAL
        page   TYPE string OPTIONAL
        set    TYPE string OPTIONAL.

    "! A master page of A4 with the content area of xdp( )
    METHODS master
      IMPORTING
        name          TYPE string
        attributes    TYPE string OPTIONAL
        content       TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE string.

    "! The context of a form as abapGit writes it: a structure IS_HEAD with
    "! the fields KUNNR and NAME1, and a value GV_DATE
    "! @parameter renamed | the name of the node of NAME1, when not NAME1
    METHODS context
      IMPORTING
        renamed       TYPE string DEFAULT `NAME1`
      RETURNING
        VALUE(result) TYPE string.

    "! Its interface: IS_HEAD TYPE KNA1, GV_DATE TYPE SYDATUM
    METHODS interface
      RETURNING
        VALUE(result) TYPE string.

    "! The element of a name; the test fails without it
    METHODS element
      IMPORTING
        name          TYPE string
      RETURNING
        VALUE(result) TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.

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
    DATA lv_page LIKE page.
    DATA lv_set LIKE set.
    lv_page = page.
    IF lv_page IS INITIAL.
      lv_page = `<contentArea x="20mm" y="30mm" w="170mm" h="237mm"/>` &&
                `<medium stock="a4" short="210mm" long="297mm"/>`.
    ENDIF.
    lv_set = set.
    IF lv_set IS INITIAL.
      lv_set = `<pageArea name="Page1" id="Page1">` && lv_page && master && `</pageArea>`.
    ENDIF.
    result = `<?xml version="1.0" encoding="UTF-8"?>` &&
             `<xdp:xdp xmlns:xdp="http://ns.adobe.com/xdp/">` &&
             `<template xmlns="http://www.xfa.org/schema/xfa-template/3.3/">` &&
             `<subform name="form1" layout="tb" locale="en_US">` &&
             `<pageSet>` && lv_set && `</pageSet>` &&
             body &&
             `</subform></template></xdp:xdp>`.
  ENDMETHOD.

  METHOD convert.
    ms_result = zabapdoc_cl_adoc_pdf_xdp=>convert( xdp( body   = body
                                                        master = master
                                                        page   = page
                                                        set    = set ) ).
  ENDMETHOD.

  METHOD master.
    result = |<pageArea name="{ name }" id="{ name }"{ attributes }>| &&
             `<contentArea x="20mm" y="30mm" w="170mm" h="237mm"/>` &&
             `<medium stock="a4" short="210mm" long="297mm"/>` && content && `</pageArea>`.
  ENDMETHOD.

  METHOD context.
    result = `<?xml version="1.0" encoding="utf-8"?>` &&
             `<abapGit version="v1.0.0" serializer="LCL_OBJECT_SFPF" serializer_version="v1.0.0">` &&
             `<asx:abap version="1.0" xmlns:asx="http://www.sap.com/abapxml"><asx:values>` &&
             `<INTERFACE>ZTEST</INTERFACE><CONTEXT href="#o2"/></asx:values>` &&
             `<asx:heap xmlns:cls="http://www.sap.com/abapxml/classes/global">` &&
             `<cls:CL_FP_CONTEXT id="o2"><CL_FP_NODE classVersion="1"><NAME>CONTEXT</NAME><PARENT/>` &&
             `<CHILD href="#o3"/></CL_FP_NODE><CL_FP_CONTEXT classVersion="1"/></cls:CL_FP_CONTEXT>` &&
             `<cls:CL_FP_STRUCTURE id="o3"><CL_FP_NODE classVersion="1"><NAME>IS_HEAD</NAME>` &&
             `<PARENT href="#o2"/><SUCCESSOR href="#o6"/><CHILD href="#o4"/></CL_FP_NODE>` &&
             `<CL_FP_STRUCTURE classVersion="1"><FIELD>IS_HEAD</FIELD></CL_FP_STRUCTURE></cls:CL_FP_STRUCTURE>` &&
             `<cls:CL_FP_DATA id="o4"><CL_FP_NODE classVersion="1"><NAME>KUNNR</NAME><PARENT href="#o3"/>` &&
             `</CL_FP_NODE><CL_FP_DATA classVersion="1"><FIELD>IS_HEAD-KUNNR</FIELD></CL_FP_DATA></cls:CL_FP_DATA>` &&
             |<cls:CL_FP_DATA id="o5"><CL_FP_NODE classVersion="1"><NAME>{ renamed }</NAME><PARENT href="#o3"/>| &&
             `</CL_FP_NODE><CL_FP_DATA classVersion="1"><FIELD>IS_HEAD-NAME1</FIELD></CL_FP_DATA></cls:CL_FP_DATA>` &&
             `<cls:CL_FP_DATA id="o6"><CL_FP_NODE classVersion="1"><NAME>GV_DATE</NAME><PARENT href="#o2"/>` &&
             `</CL_FP_NODE><CL_FP_DATA classVersion="1"><FIELD>GV_DATE</FIELD></CL_FP_DATA></cls:CL_FP_DATA>` &&
             `<cls:CL_FP_CONDITION id="o7"><CL_FP_CONDITION classVersion="1"><NODE href="#o4"/></CL_FP_CONDITION>` &&
             `</cls:CL_FP_CONDITION></asx:heap></asx:abap></abapGit>`.
  ENDMETHOD.

  METHOD interface.
    result = `<?xml version="1.0" encoding="utf-8"?>` &&
             `<abapGit version="v1.0.0" serializer="LCL_OBJECT_SFPI" serializer_version="v1.0.0">` &&
             `<asx:abap version="1.0" xmlns:asx="http://www.sap.com/abapxml"><asx:values/>` &&
             `<asx:heap xmlns:cls="http://www.sap.com/abapxml/classes/global">` &&
             `<cls:CL_FP_GLOBAL_DEFINITIONS id="o3"><CL_FP_GLOBAL_DEFINITIONS classVersion="1"><GLOBAL_DATA>` &&
             `<SFPGDATA><NAME>GV_DATE</NAME><TYPING>TYPE</TYPING><TYPENAME>SYDATUM</TYPENAME></SFPGDATA>` &&
             `<SFPGDATA><NAME>GR_REF</NAME><TYPING>TYPE REF TO</TYPING><TYPENAME>DATA</TYPENAME></SFPGDATA>` &&
             `</GLOBAL_DATA></CL_FP_GLOBAL_DEFINITIONS></cls:CL_FP_GLOBAL_DEFINITIONS>` &&
             `<cls:CL_FP_PARAMETERS id="o4"><CL_FP_PARAMETERS classVersion="1"><IMPORT_PARAMETERS>` &&
             `<SFPIOPAR><NAME>IS_HEAD</NAME><TYPING>TYPE</TYPING><TYPENAME>KNA1</TYPENAME><OPTIONAL/></SFPIOPAR>` &&
             `</IMPORT_PARAMETERS></CL_FP_PARAMETERS></cls:CL_FP_PARAMETERS>` &&
             `</asx:heap></asx:abap></abapGit>`.
  ENDMETHOD.

  METHOD element.
    DATA temp1 LIKE sy-subrc.
    FIELD-SYMBOLS <temp2> LIKE LINE OF ms_result-form-t_element.
    DATA temp3 LIKE sy-tabix.
    READ TABLE ms_result-form-t_element WITH KEY name = name TRANSPORTING NO FIELDS.
    temp1 = sy-subrc.
    IF NOT temp1 = 0.
      cl_abap_unit_assert=>fail( |no element { name }| ).
    ENDIF.
    temp3 = sy-tabix.
    READ TABLE ms_result-form-t_element WITH KEY name = name ASSIGNING <temp2>.
    sy-tabix = temp3.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    result = <temp2>.
  ENDMETHOD.

  METHOD box.
    DATA ls_element TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    ls_element = element( name ).
    result = |{ ls_element-x } { ls_element-y } { ls_element-w } { ls_element-h }|.
  ENDMETHOD.

  METHOD fields.
    DATA ls_field LIKE LINE OF ms_result-t_field.
    LOOP AT ms_result-t_field INTO ls_field.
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
    DATA lv_note LIKE LINE OF ms_result-t_note.
    result = abap_false.
    LOOP AT ms_result-t_note INTO lv_note.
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
    DATA ls_element TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    " inside the content area: 20 + 10, 30 + 5; the height of its box is
    " not the height of the element - a text with a height pushes what follows
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<draw name="Title" x="10mm" y="5mm" w="80mm" h="10mm"><value><text>Invoice</text></value></draw>` &&
             `</subform>` ).
    ls_element = element( `Title` ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>cs_type-text act = ls_element-type ).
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
    DATA ls_element TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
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
    ls_element = element( `A` ).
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
    cl_abap_unit_assert=>assert_equals( exp = `Smith & Sons <Ltd> ` && zabapdoc_cl_adoc_pdf_font_std=>char( 228 ) &&
                                              zabapdoc_cl_adoc_pdf_font_std=>char( 8364 )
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
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>cs_type-rect
                                        act = element( `NAME_border` )-type ).
    cl_abap_unit_assert=>assert_equals( exp = `60.00 50.00 60.00 8.00` act = box( `NAME_border` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `{NAME1}` act = element( `NAME` )-text ).
    " plain Helvetica is the font of a form, and not named
    cl_abap_unit_assert=>assert_initial( element( `NAME` )-font ).
    " a millimetre from the frame, at both sides
    cl_abap_unit_assert=>assert_equals( exp = `61.00 50.00 58.00 0.00` act = box( `NAME` ) ).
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
    DATA ls_element TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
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
    ls_element = element( `Rich` ).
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
    DATA ls_element TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    DATA temp1 TYPE xsdboolean.
    DATA temp2 LIKE sy-subrc.
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<draw name="Box" x="10mm" y="10mm" w="50mm" h="20mm"><value><rectangle>` &&
             `<edge thickness="1pt"><color value="0,0,255"/></edge><fill><color value="230,230,230"/></fill>` &&
             `</rectangle></value></draw>` &&
             `<draw name="Rule" x="10mm" y="40mm" w="100mm" h="0mm"><value><line><edge thickness="0.5pt"/></line></value></draw>` &&
             `<draw name="Down" x="10mm" y="50mm" w="0mm" h="30mm"><value><line><edge/></line></value></draw>` &&
             `<draw name="Up" x="20mm" y="50mm" w="30mm" h="30mm"><value><line slope="/"><edge/></line></value></draw>` &&
             `<draw name="None" x="20mm" y="90mm" w="30mm" h="0mm"><value><line><edge presence="hidden"/></line></value></draw>` &&
             `</subform>` ).
    ls_element = element( `Box` ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>cs_type-rect act = ls_element-type ).
    cl_abap_unit_assert=>assert_equals( exp = `30.00 40.00 50.00 20.00` act = box( `Box` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = ls_element-size ).
    cl_abap_unit_assert=>assert_equals( exp = `0000FF` act = ls_element-color ).
    cl_abap_unit_assert=>assert_equals( exp = `E6E6E6` act = ls_element-fill ).
    " a line lies flat, stands, or goes from the bottom left to the top right
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>cs_type-line act = element( `Rule` )-type ).
    cl_abap_unit_assert=>assert_equals( exp = `30.00 70.00 100.00 0.00` act = box( `Rule` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `30.00 80.00 0.00 30.00` act = box( `Down` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `40.00 110.00 30.00 -30.00` act = box( `Up` ) ).
    READ TABLE ms_result-form-t_element WITH KEY name = `None` TRANSPORTING NO FIELDS.
    temp2 = sy-subrc.
    temp1 = boolc( temp2 = 0 ).
    cl_abap_unit_assert=>assert_false( temp1 ).
  ENDMETHOD.

  METHOD border_of_a_subform.
    FIELD-SYMBOLS <temp4> LIKE LINE OF ms_result-form-t_element.
    DATA temp5 LIKE sy-tabix.
    " the border is behind what stands in the subform
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<subform name="Frame" x="10mm" y="10mm" w="60mm" h="30mm"><border><edge/><corner radius="2mm"/></border>` &&
             `<draw name="Inside" x="5mm" y="5mm" w="40mm" h="6mm"><value><text>a</text></value></draw>` &&
             `</subform></subform>` ).
    temp5 = sy-tabix.
    READ TABLE ms_result-form-t_element INDEX 1 ASSIGNING <temp4>.
    sy-tabix = temp5.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `Frame_border` act = <temp4>-name ).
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
    DATA ls_element TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    DATA lv_hex TYPE string.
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
    ls_element = element( `Pic` ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>cs_type-image act = ls_element-type ).
    cl_abap_unit_assert=>assert_equals( exp = `30.00 40.00 20.00 20.00` act = box( `Pic` ) ).
    lv_hex = |{ ls_element-image }|.
    cl_abap_unit_assert=>assert_equals( exp = `89504E470D0A1A0A` act = substring( val = lv_hex
                                                                                  len = 16 ) ).
    cl_abap_unit_assert=>assert_equals( exp = 70 act = xstrlen( ls_element-image ) ).
    cl_abap_unit_assert=>assert_true( has_note( `Link: the image is a link to a file` ) ).
    cl_abap_unit_assert=>assert_true( has_note( `Vector: the SVG picture cannot be read - it is not taken over` ) ).
  ENDMETHOD.

  METHOD image_as_svg.
    DATA ls_element TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    DATA lv_content TYPE string.
    DATA temp2 TYPE xsdboolean.
    DATA temp3 TYPE xsdboolean.
    " an SVG picture stays what it is: the form draws its lines and
    " fillings. Another type is not taken over
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<draw name="Logo" x="10mm" y="10mm" w="40mm" h="20mm"><value><image contentType="image/svg+xml">` &&
             `PHN2ZyB2aWV3Qm94PSIwIDAgMiAxIj48cmVjdCB3aWR0aD0iMiIgaGVpZ2h0PSIxIi8+PC9zdmc+` &&
             `</image></value></draw>` &&
             `<draw name="Scan" x="70mm" y="10mm" w="20mm" h="20mm"><value>` &&
             `<image contentType="image/tiff">SUkqAA==</image></value></draw>` &&
             `</subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( ms_result-form-t_element ) ).
    ls_element = element( `Logo` ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>cs_type-image act = ls_element-type ).
    cl_abap_unit_assert=>assert_equals( exp = `30.00 40.00 40.00 20.00` act = box( `Logo` ) ).
    cl_abap_unit_assert=>assert_true( zabapdoc_cl_adoc_pdf_svg=>is_svg( ls_element-image ) ).
    cl_abap_unit_assert=>assert_true( has_note( `Scan: an image of the type image/tiff is not taken over - PNG, JPEG and SVG are` ) ).
    lv_content = zabapdoc_cl_adoc_pdf_form=>build( ms_result-form )->page( 1 )->content( ).
    temp2 = boolc( lv_content CS ` Do` ).
    cl_abap_unit_assert=>assert_false( temp2 ).
    temp3 = boolc( lv_content CS |0 0 0 rg\n85.039 728.504 m\n198.425 728.504 l| ).
    cl_abap_unit_assert=>assert_true( temp3 ).
  ENDMETHOD.

  METHOD image_of_the_data.
    DATA ls_element TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<field name="PHOTO" x="70mm" y="10mm" w="20mm" h="20mm"><ui><imageEdit/></ui>` &&
             `<bind match="dataRef" ref="$.PHOTO"/></field>` &&
             `</subform>` ).
    ls_element = element( `PHOTO` ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>cs_type-image act = ls_element-type ).
    cl_abap_unit_assert=>assert_equals( exp = `PHOTO` act = ls_element-source ).
    cl_abap_unit_assert=>assert_equals( exp = `90.00 40.00 20.00 20.00` act = box( `PHOTO` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `PHOTO VALUE` act = fields( ) ).
  ENDMETHOD.

  METHOD barcodes.
    DATA ls_element TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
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
    ls_element = element( `CODE` ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>cs_type-barcode act = ls_element-type ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_barcode=>cs_type-code128 act = ls_element-symbology ).
    cl_abap_unit_assert=>assert_equals( exp = `{VBELN}` act = ls_element-text ).
    cl_abap_unit_assert=>assert_equals( exp = `30.00 70.00 60.00 15.00` act = box( `CODE` ) ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_barcode=>cs_type-qr act = element( `QR` )-symbology ).
    cl_abap_unit_assert=>assert_equals( exp = `100.00 70.00 20.00 20.00` act = box( `QR` ) ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_barcode=>cs_type-ean13 act = element( `EAN` )-symbology ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_barcode=>cs_type-code128 act = element( `OLD` )-symbology ).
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
    DATA ls_element TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp6> LIKE LINE OF ls_element-t_column.
    DATA temp7 LIKE sy-tabix.
    FIELD-SYMBOLS <temp1> LIKE LINE OF ls_element-t_column.
    DATA temp2 LIKE sy-tabix.
    FIELD-SYMBOLS <temp2> LIKE LINE OF ls_element-t_column.
    DATA temp3 LIKE sy-tabix.
    FIELD-SYMBOLS <temp8> LIKE LINE OF ls_element-t_column.
    DATA temp9 LIKE sy-tabix.
    FIELD-SYMBOLS <temp3> LIKE LINE OF ls_element-t_column.
    DATA temp4 LIKE sy-tabix.
    FIELD-SYMBOLS <temp4> LIKE LINE OF ls_element-t_column.
    DATA temp5 LIKE sy-tabix.
    FIELD-SYMBOLS <temp10> LIKE LINE OF ls_element-t_column.
    DATA temp11 LIKE sy-tabix.
    FIELD-SYMBOLS <temp5> LIKE LINE OF ls_element-t_column.
    DATA temp6 LIKE sy-tabix.
    FIELD-SYMBOLS <temp7> LIKE LINE OF ls_element-t_column.
    DATA temp8 LIKE sy-tabix.
    FIELD-SYMBOLS <temp9> LIKE LINE OF ls_element-t_column.
    DATA temp10 LIKE sy-tabix.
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
    ls_element = element( `Items` ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>cs_type-table act = ls_element-type ).
    cl_abap_unit_assert=>assert_equals( exp = `T_ITEMS` act = ls_element-source ).
    cl_abap_unit_assert=>assert_equals( exp = `20.00 40.00 170.00` act = |{ ls_element-x } { ls_element-y } { ls_element-w }| ).
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lines( ls_element-t_column ) ).
    temp7 = sy-tabix.
    READ TABLE ls_element-t_column INDEX 1 ASSIGNING <temp6>.
    sy-tabix = temp7.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp2 = sy-tabix.
    READ TABLE ls_element-t_column INDEX 1 ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp3 = sy-tabix.
    READ TABLE ls_element-t_column INDEX 1 ASSIGNING <temp2>.
    sy-tabix = temp3.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `POSNR Pos 30.00`
                                        act = |{ <temp6>-name } { <temp1>-title } | &&
                                              |{ <temp2>-width }| ).
    temp9 = sy-tabix.
    READ TABLE ls_element-t_column INDEX 2 ASSIGNING <temp8>.
    sy-tabix = temp9.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp4 = sy-tabix.
    READ TABLE ls_element-t_column INDEX 2 ASSIGNING <temp3>.
    sy-tabix = temp4.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp5 = sy-tabix.
    READ TABLE ls_element-t_column INDEX 2 ASSIGNING <temp4>.
    sy-tabix = temp5.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `ARKTX Text 100.00`
                                        act = |{ <temp8>-name } { <temp3>-title } | &&
                                              |{ <temp4>-width }| ).
    temp11 = sy-tabix.
    READ TABLE ls_element-t_column INDEX 3 ASSIGNING <temp10>.
    sy-tabix = temp11.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp6 = sy-tabix.
    READ TABLE ls_element-t_column INDEX 3 ASSIGNING <temp5>.
    sy-tabix = temp6.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp8 = sy-tabix.
    READ TABLE ls_element-t_column INDEX 3 ASSIGNING <temp7>.
    sy-tabix = temp8.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp10 = sy-tabix.
    READ TABLE ls_element-t_column INDEX 3 ASSIGNING <temp9>.
    sy-tabix = temp10.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `NETWR Amount 40.00 R`
                                        act = |{ <temp10>-name } { <temp5>-title } | &&
                                              |{ <temp7>-width } { <temp9>-align }| ).
    " what stands below the table follows it: a header row and one row of 7 mm
    cl_abap_unit_assert=>assert_equals( exp = `20.00 54.00 170.00 0.00` act = box( `After` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `T_ITEMS TABLE, POSNR COLUMN of T_ITEMS, ARKTX COLUMN of T_ITEMS, ` &&
                                              `NETWR COLUMN of T_ITEMS`
                                        act = fields( ) ).
    cl_abap_unit_assert=>assert_initial( ms_result-t_note ).
  ENDMETHOD.

  METHOD repeated_subform.
    DATA ls_element TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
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
    ls_element = element( `Partner` ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>cs_type-repeat act = ls_element-type ).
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
    " a script that does what a form cannot is not run and not
    " translated: a note names who has one
    convert( `<subform name="Body" layout="tb" w="170mm">` &&
             `<variables><script name="lib" contentType="application/x-javascript">function f(){}</script></variables>` &&
             `<field name="Calc" w="50mm" h="6mm"><ui><textEdit/></ui><bind match="none"/>` &&
             `<event activity="initialize"><script contentType="application/x-javascript">` &&
             `if (a &lt; b) { this.rawValue = 1; }</script></event></field>` &&
             `</subform>` ).
    cl_abap_unit_assert=>assert_true( has_note( `Body: its script is not taken over` ) ).
    cl_abap_unit_assert=>assert_true( has_note( `Calc: its script is not taken over` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( ms_result-t_note ) ).
    cl_abap_unit_assert=>assert_initial( ms_result-form-t_element ).
  ENDMETHOD.

  METHOD widgets_left_out.
    " a button is for a screen; a signature and an arc are not drawn
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<field name="Sign" x="0mm" y="20mm" w="50mm" h="10mm"><ui><signature/></ui></field>` &&
             `<field name="Push" x="0mm" y="30mm" w="50mm" h="10mm"><ui><button/></ui>` &&
             `<caption><value><text>Send</text></value></caption></field>` &&
             `<draw name="Curve" x="0mm" y="50mm" w="10mm" h="10mm"><value><arc/></value></draw>` &&
             `</subform>` ).
    cl_abap_unit_assert=>assert_initial( ms_result-form-t_element ).
    cl_abap_unit_assert=>assert_true( has_note( `Sign: a signature field is not taken over` ) ).
    cl_abap_unit_assert=>assert_true( has_note( `Curve: an arc is not taken over` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( ms_result-t_note ) ).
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

  METHOD value_in_its_frame.
    " the distance the template gives the value from its frame, at every
    " side; without a frame and without a distance the value is where the
    " field is
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<field name="Padded" x="0mm" y="0mm" w="50mm" h="8mm"><ui><textEdit><border><edge/></border>` &&
             `<margin leftInset="2mm" topInset="1.5mm" rightInset="3mm" bottomInset="0.5mm"/></textEdit></ui>` &&
             `<bind match="dataRef" ref="$.A"/></field>` &&
             `<field name="Plain" x="0mm" y="10mm" w="50mm" h="8mm"><ui><textEdit><margin/></textEdit></ui>` &&
             `<bind match="dataRef" ref="$.B"/></field>` &&
             `<field name="Hidden" x="0mm" y="20mm" w="50mm" h="8mm"><ui><textEdit><border presence="hidden"/>` &&
             `</textEdit></ui><bind match="dataRef" ref="$.C"/></field>` &&
             `</subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = `22.00 31.50 45.00 0.00` act = box( `Padded` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `20.00 40.00 50.00 0.00` act = box( `Plain` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `20.00 50.00 50.00 0.00` act = box( `Hidden` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 4 act = lines( ms_result-form-t_element ) ).
  ENDMETHOD.

  METHOD dashed_lines.
    " dashes three times as long as the line is thick, a millimetre at
    " least; dots as long as it is thick, 0.4 mm at least; a relief is solid
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<draw name="Dashed" x="0mm" y="10mm" w="80mm" h="0mm"><value><line>` &&
             `<edge stroke="dashed" thickness="2pt"/></line></value></draw>` &&
             `<draw name="Thin" x="0mm" y="20mm" w="80mm" h="0mm"><value><line>` &&
             `<edge stroke="dashDotDot"/></line></value></draw>` &&
             `<draw name="Dotted" x="0mm" y="30mm" w="80mm" h="0mm"><value><line>` &&
             `<edge stroke="dotted"/></line></value></draw>` &&
             `<draw name="Solid" x="0mm" y="40mm" w="80mm" h="0mm"><value><line>` &&
             `<edge stroke="lowered"/></line></value></draw>` &&
             `<draw name="Frame" x="0mm" y="50mm" w="80mm" h="10mm"><value><rectangle>` &&
             `<edge stroke="dashed" thickness="1pt"/></rectangle></value></draw>` &&
             `</subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = `2.12` act = |{ element( `Dashed` )-dash }| ).
    cl_abap_unit_assert=>assert_equals( exp = `1.00` act = |{ element( `Thin` )-dash }| ).
    cl_abap_unit_assert=>assert_equals( exp = `0.40` act = |{ element( `Dotted` )-dash }| ).
    cl_abap_unit_assert=>assert_equals( exp = `0.00` act = |{ element( `Solid` )-dash }| ).
    cl_abap_unit_assert=>assert_equals( exp = `1.06` act = |{ element( `Frame` )-dash }| ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>cs_type-rect
                                        act = element( `Frame` )-type ).
  ENDMETHOD.

  METHOD border_of_some_edges.
    DATA temp4 TYPE xsdboolean.
    DATA temp3 LIKE sy-subrc.
    " top, right, bottom, left: a line for each edge that shows, and a
    " rectangle without an outline for the fill; one edge stands for all
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<subform name="Rules" x="10mm" y="10mm" w="100mm" h="20mm"><border>` &&
             `<edge thickness="1pt"/><edge presence="hidden"/><edge thickness="1pt"/><edge presence="hidden"/>` &&
             `</border></subform>` &&
             `<subform name="Under" x="10mm" y="40mm" w="100mm" h="20mm"><border>` &&
             `<edge presence="hidden"/><edge presence="hidden"/><edge stroke="dashed"/><edge presence="hidden"/>` &&
             `<fill><color value="240,240,240"/></fill></border></subform>` &&
             `<subform name="Left" x="10mm" y="70mm" w="100mm" h="20mm"><border>` &&
             `<edge presence="hidden"/><edge presence="hidden"/><edge presence="hidden"/><edge/>` &&
             `</border></subform>` &&
             `<subform name="All" x="10mm" y="100mm" w="100mm" h="20mm"><border><edge/><edge/><edge/><edge/>` &&
             `</border></subform>` &&
             `<subform name="Two" x="10mm" y="130mm" w="100mm" h="20mm"><border>` &&
             `<edge/><edge presence="hidden"/></border></subform>` &&
             `</subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>cs_type-line
                                        act = element( `Rules_border_top` )-type ).
    cl_abap_unit_assert=>assert_equals( exp = `30.00 40.00 100.00 0.00` act = box( `Rules_border_top` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `30.00 60.00 100.00 0.00` act = box( `Rules_border_bottom` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `1.00` act = |{ element( `Rules_border_top` )-size }| ).
    READ TABLE ms_result-form-t_element WITH KEY name = `Rules_border` TRANSPORTING NO FIELDS.
    temp3 = sy-subrc.
    temp4 = boolc( temp3 = 0 ).
    cl_abap_unit_assert=>assert_false( temp4 ).
    " the fill, and the one edge below it
    cl_abap_unit_assert=>assert_equals( exp = `F0F0F0` act = element( `Under_border` )-fill ).
    cl_abap_unit_assert=>assert_equals( exp = `F0F0F0` act = element( `Under_border` )-color ).
    cl_abap_unit_assert=>assert_equals( exp = `30.00 90.00 100.00 0.00` act = box( `Under_border_bottom` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `1.00` act = |{ element( `Under_border_bottom` )-dash }| ).
    cl_abap_unit_assert=>assert_equals( exp = `30.00 100.00 0.00 20.00` act = box( `Left_border_left` ) ).
    " all four: the outline of a rectangle
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>cs_type-rect
                                        act = element( `All_border` )-type ).
    " two written: the second one is the right, the bottom and the left edge
    cl_abap_unit_assert=>assert_equals( exp = `30.00 160.00 100.00 0.00` act = box( `Two_border_top` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 7 act = lines( ms_result-form-t_element ) ).
  ENDMETHOD.

  METHOD line_distance.
    " lines of 10 points 15 points apart: one and a half times the size;
    " the space above a paragraph moves its text down
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<draw name="Wide" x="0mm" y="0mm" w="80mm" h="30mm"><value><text>one&#10;two</text></value>` &&
             `<font typeface="Arial" size="10pt"/><para lineHeight="15pt" vAlign="bottom"/></draw>` &&
             `<draw name="Usual" x="0mm" y="40mm" w="80mm" h="10mm"><value><text>one</text></value>` &&
             `<font typeface="Arial" size="10pt"/><para lineHeight="12.5pt" spaceAbove="2mm"/></draw>` &&
             `</subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = `1.50` act = |{ element( `Wide` )-leading }| ).
    " two lines of 5.29 mm at the bottom of 30 mm
    cl_abap_unit_assert=>assert_equals( exp = `20.00 49.42 80.00 0.00` act = box( `Wide` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `0.00` act = |{ element( `Usual` )-leading }| ).
    cl_abap_unit_assert=>assert_equals( exp = `20.00 72.00 80.00 0.00` act = box( `Usual` ) ).
  ENDMETHOD.

  METHOD check_boxes.
    DATA temp5 TYPE xsdboolean.
    DATA temp4 LIKE sy-subrc.
    " a box of ten points in the middle of the height of the field, and a
    " mark that is printed when the field it is bound to is filled; one
    " that is bound to nothing is checked or not, as the template has it
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<field name="Check" x="0mm" y="40mm" w="30mm" h="6mm"><ui><checkButton/></ui>` &&
             `<bind match="dataRef" ref="$.FLAG"/></field>` &&
             `<field name="Round" x="0mm" y="50mm" w="30mm" h="6mm"><ui><checkButton shape="round" size="4mm"/></ui>` &&
             `<bind match="none"/><value><integer>1</integer></value></field>` &&
             `<field name="Off" x="0mm" y="60mm" w="30mm" h="6mm"><ui><checkButton/></ui>` &&
             `<bind match="none"/><value><integer>0</integer></value></field>` &&
             `</subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>cs_type-rect
                                        act = element( `Check_box` )-type ).
    cl_abap_unit_assert=>assert_equals( exp = `20.00 71.24 3.53 3.53` act = box( `Check_box` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `X` act = element( `Check` )-text ).
    cl_abap_unit_assert=>assert_equals( exp = `FLAG` act = element( `Check` )-condition ).
    cl_abap_unit_assert=>assert_equals( exp = `C` act = element( `Check` )-align ).
    cl_abap_unit_assert=>assert_equals( exp = `8.00` act = |{ element( `Check` )-size }| ).
    cl_abap_unit_assert=>assert_equals( exp = `FLAG VALUE` act = fields( ) ).
    cl_abap_unit_assert=>assert_true( has_note( `Check: a check box - it is checked when FLAG is filled` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `2.00` act = |{ element( `Round_box` )-radius }| ).
    cl_abap_unit_assert=>assert_equals( exp = `20.00 81.00 4.00 4.00` act = box( `Round_box` ) ).
    cl_abap_unit_assert=>assert_initial( element( `Round` )-condition ).
    READ TABLE ms_result-form-t_element WITH KEY name = `Off` TRANSPORTING NO FIELDS.
    temp4 = sy-subrc.
    temp5 = boolc( temp4 = 0 ).
    cl_abap_unit_assert=>assert_false( temp5 ).
    cl_abap_unit_assert=>assert_equals( exp = 5 act = lines( ms_result-form-t_element ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( ms_result-t_note ) ).
  ENDMETHOD.

  METHOD script_hides_the_empty.
    " a field that hides itself when it is empty has a condition: its
    " own field - and no note, the form does it too
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<field name="Js" x="0mm" y="0mm" w="50mm" h="6mm"><ui><textEdit/></ui>` &&
             `<caption reserve="20mm"><value><text>Fax</text></value></caption>` &&
             `<bind match="dataRef" ref="$.HEAD.FAX"/>` &&
             `<event activity="initialize"><script contentType="application/x-javascript">` &&
             `if (this.rawValue == null || this.rawValue == "") { this.presence = "hidden"; }</script></event></field>` &&
             `<field name="One" x="0mm" y="10mm" w="50mm" h="6mm"><ui><textEdit/></ui>` &&
             `<bind match="dataRef" ref="$.TELEX"/>` &&
             `<event activity="initialize"><script contentType="application/x-javascript">` &&
             `if (this.rawValue == null || Limit.rawValue == 1) { this.presence = "hidden"; }` &&
             `</script></event></field>` &&
             `<field name="Calc" x="0mm" y="20mm" w="50mm" h="6mm"><ui><textEdit/></ui>` &&
             `<bind match="dataRef" ref="$.EMAIL"/>` &&
             `<event activity="form:ready"><script>if ($.isNull) then $.presence = "hidden" endif</script></event></field>` &&
             `<field name="Shown" x="0mm" y="30mm" w="50mm" h="6mm" presence="hidden"><ui><textEdit/></ui>` &&
             `<bind match="dataRef" ref="$.URL"/>` &&
             `<event activity="initialize"><script>if (HasValue($)) then $.presence = "visible" endif</script></event></field>` &&
             `<field name="Other" x="0mm" y="40mm" w="50mm" h="6mm"><ui><textEdit/></ui>` &&
             `<bind match="dataRef" ref="$.NOTE"/>` &&
             `<event activity="initialize"><script contentType="application/x-javascript">` &&
             `if (Total.rawValue == null) { this.presence = "hidden"; }</script></event></field>` &&
             `</subform>` ).
    " null or an empty text is one test - the caption goes with the value
    cl_abap_unit_assert=>assert_equals( exp = `HEAD-FAX` act = element( `Js` )-condition ).
    cl_abap_unit_assert=>assert_equals( exp = `HEAD-FAX` act = element( `Js_caption` )-condition ).
    " two tests are no single one: the script stays a note
    cl_abap_unit_assert=>assert_initial( element( `One` )-condition ).
    cl_abap_unit_assert=>assert_true( has_note( `One: its script is not taken over` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `EMAIL` act = element( `Calc` )-condition ).
    " hidden until it has a value: shown with a condition
    cl_abap_unit_assert=>assert_equals( exp = `URL` act = element( `Shown` )-condition ).
    cl_abap_unit_assert=>assert_false( element( `Shown` )-hidden ).
    " the value of another field: not this field's business
    cl_abap_unit_assert=>assert_initial( element( `Other` )-condition ).
    cl_abap_unit_assert=>assert_true( has_note( `Other: its script is not taken over` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( ms_result-t_note ) ).
  ENDMETHOD.

  METHOD script_of_a_subform.
    " a subform that hides itself when a field of it is empty: all it
    " holds has the condition, the caption and the frame too
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<subform name="Bank" x="0mm" y="0mm" w="100mm" h="20mm"><border><edge/></border>` &&
             `<bind match="dataRef" ref="$.BANK"/>` &&
             `<draw name="Label" x="0mm" y="0mm" w="30mm" h="6mm"><value><text>IBAN</text></value></draw>` &&
             `<field name="Iban" x="30mm" y="0mm" w="60mm" h="6mm"><ui><textEdit/></ui>` &&
             `<bind match="dataRef" ref="$.IBAN"/></field>` &&
             `<event activity="initialize"><script contentType="application/x-javascript">` &&
             `if (this.Iban.rawValue == null) { this.presence = "hidden"; }</script></event>` &&
             `</subform></subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = `BANK-IBAN` act = element( `Label` )-condition ).
    cl_abap_unit_assert=>assert_equals( exp = `BANK-IBAN` act = element( `Iban` )-condition ).
    cl_abap_unit_assert=>assert_equals( exp = `BANK-IBAN` act = element( `Bank_border` )-condition ).
    cl_abap_unit_assert=>assert_initial( ms_result-t_note ).
  ENDMETHOD.

  METHOD script_page_numbers.
    DATA temp6 TYPE xsdboolean.
    DATA temp5 LIKE sy-subrc.
    " a field a script fills with the number of the page, on the master
    " page: the layout knows it; in the content it does not
    convert( master = `<field name="Current" x="150mm" y="280mm" w="10mm" h="6mm"><ui><numericEdit/></ui>` &&
                      `<bind match="none"/><event activity="layout:ready"><script contentType="application/x-javascript">` &&
                      `this.rawValue = xfa.layout.page(this);</script></event></field>` &&
                      `<field name="Count" x="170mm" y="280mm" w="10mm" h="6mm"><ui><numericEdit/></ui>` &&
                      `<bind match="none"/><calculate><script>xfa.layout.pageCount()</script></calculate></field>` &&
                      `<field name="Both" x="20mm" y="280mm" w="40mm" h="6mm"><ui><textEdit/></ui><bind match="none"/>` &&
                      `<calculate><script>Concat("Page ", $layout.page($), " of ", $layout.pageCount())</script>` &&
                      `</calculate></field>`
             body   = `<subform name="Body" w="170mm" h="100mm">` &&
                      `<field name="Here" x="0mm" y="0mm" w="10mm" h="6mm"><ui><numericEdit/></ui><bind match="none"/>` &&
                      `<calculate><script>xfa.layout.page(this)</script></calculate></field>` &&
                      `</subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = `{page}` act = element( `Current` )-text ).
    cl_abap_unit_assert=>assert_true( element( `Current` )-every_page ).
    cl_abap_unit_assert=>assert_equals( exp = `{pages}` act = element( `Count` )-text ).
    cl_abap_unit_assert=>assert_equals( exp = `{page}/{pages}` act = element( `Both` )-text ).
    READ TABLE ms_result-form-t_element WITH KEY name = `Here` TRANSPORTING NO FIELDS.
    temp5 = sy-subrc.
    temp6 = boolc( temp5 = 0 ).
    cl_abap_unit_assert=>assert_false( temp6 ).
    cl_abap_unit_assert=>assert_true( has_note( `Here: the number of a page is known on a master page` ) ).
    cl_abap_unit_assert=>assert_true( has_note( `Here: its script is not taken over` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( ms_result-t_note ) ).
    cl_abap_unit_assert=>assert_initial( ms_result-t_field ).
  ENDMETHOD.

  METHOD script_as_it_is_read.
    " the page numbers in a text that embeds the fields which have them
    convert( master = `<draw name="Pages" x="150mm" y="280mm" w="40mm" h="6mm"><value>` &&
                      `<exData contentType="text/html"><body xmlns="http://www.w3.org/1999/xhtml"><p>Page ` &&
                      `<span xfa:embed="#P1" xfa:embedType="uri" xfa:embedMode="raw"/> of ` &&
                      `<span xfa:embed="#P2" xfa:embedType="uri" xfa:embedMode="raw"/></p></body></exData>` &&
                      `</value></draw>` &&
                      `<field name="P1" id="P1" presence="hidden"><ui><numericEdit/></ui><bind match="none"/>` &&
                      `<event activity="layout:ready"><script>$ = $layout.page($)</script></event></field>` &&
                      `<field name="P2" id="P2" presence="hidden"><ui><numericEdit/></ui><bind match="none"/>` &&
                      `<event activity="layout:ready"><script>$ = $layout.pageCount()</script></event></field>`
             body   = `<subform name="Body" w="170mm" h="100mm"/>` ).
    cl_abap_unit_assert=>assert_equals( exp = `Page {page} of {pages}` act = element( `Pages` )-text ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( ms_result-form-t_element ) ).
    cl_abap_unit_assert=>assert_initial( ms_result-t_note ).
  ENDMETHOD.

  METHOD master_pages.
    " a first master page that is there once and the one that follows it:
    " what they show is on the first page and on the others; a third one
    " only a page break of the template chooses
    convert( set  = master( name       = `First`
                            attributes = ` `
                            content    = `<occur max="1"/><draw name="Letterhead" x="20mm" y="10mm" w="60mm" h="8mm">` &&
                                         `<value><text>ACME Ltd.</text></value></draw>` ) &&
                    master( name    = `Next`
                            content = `<draw name="Short" x="20mm" y="10mm" w="60mm" h="8mm">` &&
                                      `<value><text>ACME</text></value></draw>` ) &&
                    master( name    = `Terms`
                            content = `<draw name="Small" x="20mm" y="10mm" w="60mm" h="8mm">` &&
                                      `<value><text>Terms</text></value></draw>` )
             body = `<subform name="Body" w="170mm" h="100mm"/>` ).
    cl_abap_unit_assert=>assert_equals( exp = `FIRST` act = element( `Letterhead` )-pages ).
    cl_abap_unit_assert=>assert_true( element( `Letterhead` )-every_page ).
    cl_abap_unit_assert=>assert_equals( exp = `FOLLOWING` act = element( `Short` )-pages ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( ms_result-form-t_element ) ).
    cl_abap_unit_assert=>assert_true( has_note( `Terms: a further master page is not taken over` ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( ms_result-t_note ) ).
  ENDMETHOD.

  METHOD master_page_positions.
    " master pages that say where they are used; without a first one
    " that is there once, the first is for every page
    convert( set  = master( name       = `A`
                            attributes = ` pagePosition="first"`
                            content    = `<draw name="One" x="20mm" y="10mm" w="60mm" h="8mm">` &&
                                         `<value><text>1</text></value></draw>` ) &&
                    master( name       = `B`
                            attributes = ` pagePosition="rest"`
                            content    = `<draw name="Two" x="20mm" y="10mm" w="60mm" h="8mm">` &&
                                         `<value><text>2</text></value></draw>` ) &&
                    master( name       = `C`
                            attributes = ` pagePosition="last"`
                            content    = `<draw name="Three" x="20mm" y="280mm" w="60mm" h="8mm">` &&
                                         `<value><text>3</text></value></draw>` ) &&
                    master( name       = `D`
                            attributes = ` pagePosition="only"`
                            content    = `<draw name="Four" x="20mm" y="10mm" w="60mm" h="8mm">` &&
                                         `<value><text>4</text></value></draw>` )
             body = `<subform name="Body" w="170mm" h="100mm"/>` ).
    cl_abap_unit_assert=>assert_equals( exp = `FIRST` act = element( `One` )-pages ).
    cl_abap_unit_assert=>assert_equals( exp = `FOLLOWING` act = element( `Two` )-pages ).
    cl_abap_unit_assert=>assert_equals( exp = `LAST` act = element( `Three` )-pages ).
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lines( ms_result-form-t_element ) ).
    cl_abap_unit_assert=>assert_true( has_note( `D: the master page of a form of one page is not taken over` ) ).

    convert( set  = master( name    = `Every`
                            content = `<draw name="One" x="20mm" y="10mm" w="60mm" h="8mm">` &&
                                      `<value><text>1</text></value></draw>` ) &&
                    master( name    = `Extra`
                            content = `<draw name="Two" x="20mm" y="10mm" w="60mm" h="8mm">` &&
                                      `<value><text>2</text></value></draw>` )
             body = `<subform name="Body" w="170mm" h="100mm"/>` ).
    cl_abap_unit_assert=>assert_initial( element( `One` )-pages ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( ms_result-form-t_element ) ).
    cl_abap_unit_assert=>assert_true( has_note( `Extra: a further master page is not taken over` ) ).
  ENDMETHOD.

  METHOD page_break_of_a_subform.
    DATA temp12 TYPE string_table.
    DATA ls_element LIKE LINE OF ms_result-form-t_element.
    " a subform that starts a page: a page break where it stands, and it
    " goes on down the canvas - the first one is at the top of a page
    " already; one that ends a page has the break below it
    convert( `<subform name="One" w="170mm" h="50mm"><breakBefore targetType="pageArea" startNew="1"/>` &&
             `<draw name="A" x="0mm" y="0mm" w="50mm" h="6mm"><value><text>a</text></value></draw></subform>` &&
             `<subform name="Two" w="170mm" h="40mm"><breakBefore targetType="pageArea" startNew="1"/>` &&
             `<draw name="B" x="0mm" y="0mm" w="50mm" h="6mm"><value><text>b</text></value></draw></subform>` &&
             `<subform name="Three" w="170mm" h="30mm"><breakAfter targetType="pageArea"/>` &&
             `<draw name="C" x="0mm" y="0mm" w="50mm" h="6mm"><value><text>c</text></value></draw></subform>` &&
             `<subform name="Four" w="170mm" h="30mm">` &&
             `<draw name="D" x="0mm" y="0mm" w="50mm" h="6mm"><value><text>d</text></value></draw></subform>` ).
    CLEAR temp12.
    LOOP AT ms_result-form-t_element INTO ls_element.
      INSERT ls_element-name INTO TABLE temp12.
    ENDLOOP.
    cl_abap_unit_assert=>assert_equals( exp = `A page_2 B C page_3 D`
                                        act = concat_lines_of( table = temp12
                                                               sep   = ` ` ) ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_form=>cs_type-page_break
                                        act = element( `page_2` )-type ).
    cl_abap_unit_assert=>assert_equals( exp = `80.00` act = |{ element( `page_2` )-y }| ).
    cl_abap_unit_assert=>assert_equals( exp = `20.00 80.00 50.00 0.00` act = box( `B` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `150.00` act = |{ element( `page_3` )-y }| ).
    cl_abap_unit_assert=>assert_equals( exp = `20.00 150.00 50.00 0.00` act = box( `D` ) ).
    cl_abap_unit_assert=>assert_initial( ms_result-t_note ).
  ENDMETHOD.

  METHOD page_break_when_full.
    DATA temp14 TYPE string_table.
    DATA ls_element LIKE LINE OF ms_result-form-t_element.
    " 237 mm of room: the third block of 100 mm does not fit the first
    " page, and the fifth not the second - inside a subform that flows
    " down as well
    convert( `<subform name="Body" layout="tb" w="170mm">` &&
             `<subform name="B1" w="170mm" h="100mm"><draw name="T1" w="50mm" h="6mm"><value><text>1</text></value></draw></subform>` &&
             `<subform name="B2" w="170mm" h="100mm"><draw name="T2" w="50mm" h="6mm"><value><text>2</text></value></draw></subform>` &&
             `<subform name="B3" w="170mm" h="100mm"><draw name="T3" w="50mm" h="6mm"><value><text>3</text></value></draw></subform>` &&
             `<subform name="B4" w="170mm" h="100mm"><draw name="T4" w="50mm" h="6mm"><value><text>4</text></value></draw></subform>` &&
             `<subform name="B5" w="170mm" h="100mm"><draw name="T5" w="50mm" h="6mm"><value><text>5</text></value></draw></subform>` &&
             `</subform>` ).
    CLEAR temp14.
    LOOP AT ms_result-form-t_element INTO ls_element.
      INSERT ls_element-name INTO TABLE temp14.
    ENDLOOP.
    cl_abap_unit_assert=>assert_equals( exp = `T1 T2 page_2 T3 T4 page_3 T5`
                                        act = concat_lines_of( table = temp14
                                                               sep   = ` ` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `230.00` act = |{ element( `page_2` )-y }| ).
    cl_abap_unit_assert=>assert_equals( exp = `430.00` act = |{ element( `page_3` )-y }| ).
    cl_abap_unit_assert=>assert_initial( ms_result-t_note ).
  ENDMETHOD.

  METHOD pages_are_printed.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_font TYPE REF TO zabapdoc_if_adoc_pdf_font.
    DATA lv_shown TYPE string.
      DATA lv_content TYPE string.
      DATA temp7 TYPE string_table.
      DATA temp9 LIKE LINE OF temp7.
      DATA temp16 LIKE temp7.
      DATA lv_text LIKE LINE OF temp16.
    " three pages: the letterhead on the first, its short form on the
    " others, the number of the page on each - and each block on its page
    convert( set  = master( name       = `First`
                            attributes = ` `
                            content    = `<occur max="1"/><draw name="Letterhead" x="20mm" y="10mm" w="60mm" h="8mm">` &&
                                         `<value><text>ACME Ltd.</text></value></draw>` ) &&
                    master( name    = `Next`
                            content = `<draw name="Short" x="20mm" y="10mm" w="60mm" h="8mm">` &&
                                      `<value><text>ACME</text></value></draw>` &&
                                      `<field name="No" x="150mm" y="10mm" w="30mm" h="8mm"><ui><textEdit/></ui>` &&
                                      `<bind match="none"/><calculate><script>` &&
                                      `Concat($layout.page($), "/", $layout.pageCount())</script></calculate></field>` )
             body = `<subform name="Body" layout="tb" w="170mm">` &&
                    `<subform name="B1" w="170mm" h="150mm"><draw name="T1" w="50mm" h="6mm"><value><text>one</text></value></draw></subform>` &&
                    `<subform name="B2" w="170mm" h="150mm"><draw name="T2" w="50mm" h="6mm"><value><text>two</text></value></draw></subform>` &&
                    `<subform name="B3" w="170mm" h="150mm"><draw name="T3" w="50mm" h="6mm"><value><text>three</text></value></draw></subform>` &&
                    `</subform>` ).
    lo_pdf = zabapdoc_cl_adoc_pdf_form=>build( ms_result-form ).
    cl_abap_unit_assert=>assert_equals( exp = 3 act = lo_pdf->page_count( ) ).
    lo_font = lo_pdf->font( `Helvetica` ).
    lv_shown = ``.
    DO 3 TIMES.
      lv_content = lo_pdf->page( sy-index )->content( ).
      CLEAR temp7.
      INSERT `ACME Ltd.` INTO TABLE temp7.
      INSERT `ACME` INTO TABLE temp7.
      temp9 = |{ sy-index }/3|.
      INSERT temp9 INTO TABLE temp7.
      INSERT `one` INTO TABLE temp7.
      INSERT `two` INTO TABLE temp7.
      INSERT `three` INTO TABLE temp7.
      temp16 = temp7.
      LOOP AT temp16
           INTO lv_text.
        lv_shown = |{ lv_shown }{ count( val = lv_content
                                         sub = |{ lo_font->encode( lv_text ) } Tj| ) }|.
      ENDLOOP.
      lv_shown = |{ lv_shown } |.
    ENDDO.
    cl_abap_unit_assert=>assert_equals( exp = `100100 011010 011001 `
                                        act = lv_shown ).
  ENDMETHOD.

  METHOD types_of_the_interface.
    " what the form names has the type the interface gives it, found
    " through the context; what the form does not name is not declared
    DATA lv_xdp TYPE string.
    FIELD-SYMBOLS <temp17> LIKE LINE OF ms_result-t_type.
    DATA temp18 LIKE sy-tabix.
    FIELD-SYMBOLS <temp19> LIKE LINE OF ms_result-t_type.
    DATA temp20 LIKE sy-tabix.
    DATA lv_class TYPE string.
    DATA temp7 TYPE xsdboolean.
    FIELD-SYMBOLS <temp21> LIKE LINE OF ms_result-t_type.
    DATA temp22 LIKE sy-tabix.
    lv_xdp = xdp( `<subform name="Body" w="170mm" h="100mm">` &&
                        `<field name="K" x="0mm" y="0mm" w="50mm" h="6mm"><ui><textEdit/></ui>` &&
                        `<bind match="dataRef" ref="$.IS_HEAD.KUNNR"/></field>` &&
                        `<field name="F" x="0mm" y="10mm" w="50mm" h="6mm"><ui><textEdit/></ui>` &&
                        `<bind match="dataRef" ref="$.FREE"/></field>` &&
                        `</subform>` ).
    ms_result = zabapdoc_cl_adoc_pdf_xdp=>convert( val       = lv_xdp
                                                   context   = context( )
                                                   interface = interface( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( ms_result-t_type ) ).
    temp18 = sy-tabix.
    READ TABLE ms_result-t_type INDEX 1 ASSIGNING <temp17>.
    sy-tabix = temp18.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `IS_HEAD` act = <temp17>-name ).
    temp20 = sy-tabix.
    READ TABLE ms_result-t_type INDEX 1 ASSIGNING <temp19>.
    sy-tabix = temp20.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `kna1` act = <temp19>-type ).
    cl_abap_unit_assert=>assert_initial( ms_result-t_note ).

    " the class of the form: the structure with its type, the rest as text
    lv_class = zabapdoc_cl_adoc_pdf_source=>class_of_form( name      = `ZCL_MY_FORM`
                                                                 interface = `zif_any`
                                                                 form      = ms_result-form
                                                                 text      = `<form></form>`
                                                                 types     = ms_result-t_type ).
    temp7 = boolc( lv_class CS |    DATA is_head TYPE kna1.\n    DATA free TYPE string.\n\n| ).
    cl_abap_unit_assert=>assert_true( temp7 ).

    " a form that names the value as well
    lv_xdp = xdp( `<subform name="Body" w="170mm" h="100mm">` &&
                  `<field name="D" x="0mm" y="0mm" w="50mm" h="6mm"><ui><dateTimeEdit/></ui>` &&
                  `<bind match="dataRef" ref="$.GV_DATE"/></field>` &&
                  `<field name="N" x="0mm" y="10mm" w="50mm" h="6mm"><ui><textEdit/></ui>` &&
                  `<bind match="dataRef" ref="$.IS_HEAD.NAME1"/></field>` &&
                  `</subform>` ).
    ms_result = zabapdoc_cl_adoc_pdf_xdp=>convert( val       = lv_xdp
                                                   context   = context( )
                                                   interface = interface( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( ms_result-t_type ) ).
    temp22 = sy-tabix.
    READ TABLE ms_result-t_type WITH KEY name = `GV_DATE` ASSIGNING <temp21>.
    sy-tabix = temp22.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `sydatum` act = <temp21>-type ).
  ENDMETHOD.

  METHOD types_without_a_context.
    " the interface alone: what the form names is what the interface has;
    " a text that is no file of abapGit gives no types, and says so
    DATA lv_xdp TYPE string.
    FIELD-SYMBOLS <temp23> LIKE LINE OF ms_result-t_type.
    DATA temp24 LIKE sy-tabix.
    lv_xdp = xdp( `<subform name="Body" w="170mm" h="100mm">` &&
                        `<field name="K" x="0mm" y="0mm" w="50mm" h="6mm"><ui><textEdit/></ui>` &&
                        `<bind match="dataRef" ref="$.IS_HEAD.KUNNR"/></field>` &&
                        `<field name="R" x="0mm" y="10mm" w="50mm" h="6mm"><ui><textEdit/></ui>` &&
                        `<bind match="dataRef" ref="$.GR_REF"/></field>` &&
                        `</subform>` ).
    ms_result = zabapdoc_cl_adoc_pdf_xdp=>convert( val       = lv_xdp
                                                   interface = interface( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( ms_result-t_type ) ).
    temp24 = sy-tabix.
    READ TABLE ms_result-t_type WITH KEY name = `IS_HEAD` ASSIGNING <temp23>.
    sy-tabix = temp24.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `kna1` act = <temp23>-type ).

    ms_result = zabapdoc_cl_adoc_pdf_xdp=>convert( val       = lv_xdp
                                                   interface = `no interface` ).
    cl_abap_unit_assert=>assert_initial( ms_result-t_type ).
    cl_abap_unit_assert=>assert_true( has_note( `the interface is no file of abapGit` ) ).
    " without an interface nothing is asked for
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_pdf_xdp=>convert( lv_xdp )-t_note ).
  ENDMETHOD.

  METHOD types_of_renamed_nodes.
    " a node of the context with another name than its field: the type
    " does not have that name, so the structure is declared as texts
    DATA lv_xdp TYPE string.
    lv_xdp = xdp( `<subform name="Body" w="170mm" h="100mm">` &&
                        `<field name="N" x="0mm" y="0mm" w="50mm" h="6mm"><ui><textEdit/></ui>` &&
                        `<bind match="dataRef" ref="$.IS_HEAD.CUSTOMER"/></field>` &&
                        `</subform>` ).
    ms_result = zabapdoc_cl_adoc_pdf_xdp=>convert( val       = lv_xdp
                                                   context   = context( `CUSTOMER` )
                                                   interface = interface( ) ).
    cl_abap_unit_assert=>assert_initial( ms_result-t_type ).
    cl_abap_unit_assert=>assert_true( has_note( `IS_HEAD: the context names what it holds differently than the type kna1` ) ).
  ENDMETHOD.

  METHOD symbols_that_stay.
    " asked for, the symbols of an icon font stay: a fallback font of the
    " form prints them
    ms_result = zabapdoc_cl_adoc_pdf_xdp=>convert(
        val     = xdp( `<subform name="Body" w="170mm" h="100mm">` &&
                       `<draw name="Icon" x="0mm" y="0mm" w="10mm" h="6mm"><value><text>&#xE000;</text></value>` &&
                       `<font typeface="SAP-icons"/></draw>` &&
                       `</subform>` )
        symbols = abap_true ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_font_std=>char( 57344 )
                                        act = element( `Icon` )-text ).
    cl_abap_unit_assert=>assert_true( has_note( `Icon: the symbols of an icon font - a fallback font` ) ).
  ENDMETHOD.

  METHOD no_template.
        DATA lx_error TYPE REF TO zabapdoc_cx_adoc_pdf_error.
        DATA temp8 TYPE xsdboolean.
        DATA temp9 TYPE xsdboolean.
    TRY.
        zabapdoc_cl_adoc_pdf_xdp=>convert( `<html><body>no form</body></html>` ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_pdf_error INTO lx_error.
        temp8 = boolc( lx_error->get_text( ) CS `no template element` ).
        cl_abap_unit_assert=>assert_true( temp8 ).
    ENDTRY.
    TRY.
        zabapdoc_cl_adoc_pdf_xdp=>convert( `<template xmlns="http://www.xfa.org/schema/xfa-template/3.3/"></template>` ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_pdf_error INTO lx_error.
        temp9 = boolc( lx_error->get_text( ) CS `no subform` ).
        cl_abap_unit_assert=>assert_true( temp9 ).
    ENDTRY.
  ENDMETHOD.

  METHOD form_alone.
    DATA lv_xdp TYPE string.
    lv_xdp = xdp( `<subform name="Body" w="170mm" h="100mm">` &&
                        `<draw name="Title" x="10mm" y="5mm" w="80mm" h="10mm"><value><text>Invoice</text></value></draw>` &&
                        `</subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = zabapdoc_cl_adoc_pdf_xdp=>convert( lv_xdp )-form
                                        act = zabapdoc_cl_adoc_pdf_xdp=>to_form( lv_xdp ) ).
  ENDMETHOD.

  METHOD form_is_printed.
    DATA lv_pdf TYPE string.
    DATA lv_box TYPE string.
    DATA temp10 TYPE xsdboolean.
    " what comes back is a form as any other: a label of its own size
    " with a text, a frame and a barcode is a PDF file
    convert( page = `<contentArea x="4mm" y="4mm" w="72mm" h="54mm"/>` &&
                    `<medium short="62mm" long="80mm" orientation="landscape"/>`
             body = `<subform name="Body" w="72mm" h="54mm"><border><edge/></border>` &&
                    `<draw name="Title" x="2mm" y="2mm" w="60mm" h="8mm"><value><text>Ticket</text></value></draw>` &&
                    `<field name="CODE" x="2mm" y="20mm" w="60mm" h="15mm"><ui><barcode type="code128"/></ui>` &&
                    `<value><text>4711</text></value><bind match="none"/></field>` &&
                    `</subform>` ).
    lv_pdf = |{ zabapdoc_cl_adoc_pdf_form=>render( ms_result-form ) }|.
    " %PDF-
    cl_abap_unit_assert=>assert_equals( exp = `255044462D` act = substring( val = lv_pdf
                                                                            len = 10 ) ).
    " 80 x 62 mm in points
    lv_box = |{ zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string( `/MediaBox [0 0 226.772 175.748]` ) }|.
    temp10 = boolc( lv_pdf CS lv_box ).
    cl_abap_unit_assert=>assert_true( temp10 ).
  ENDMETHOD.

  METHOD brackets_in_attributes.
    " a > in a value ends no tag
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<field name="A" x="1mm" y="1mm" w="30mm" h="5mm"><ui><textEdit/></ui>` &&
             `<bind match="dataRef" ref="$.IS_HEAD.A" picture="x > 0"/></field>` &&
             `<draw name="B" x="1mm" y="9mm" w="30mm" h="5mm"><value><text>b</text></value></draw></subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = 2 act = lines( ms_result-form-t_element ) ).
    cl_abap_unit_assert=>assert_equals( exp = `{IS_HEAD-A}` act = element( `A` )-text ).
    cl_abap_unit_assert=>assert_equals( exp = `b` act = element( `B` )-text ).
  ENDMETHOD.

  METHOD template_of_the_configuration.
    " the packet config stands before the form and has a template too
    ms_result = zabapdoc_cl_adoc_pdf_xdp=>convert(
        `<config><present><common><template><base>x</base></template></common></present></config>` &&
        xdp( `<subform name="Body" w="170mm" h="100mm">` &&
             `<draw name="B" x="1mm" y="9mm" w="30mm" h="5mm"><value><text>b</text></value></draw></subform>` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `b` act = element( `B` )-text ).
  ENDMETHOD.

  METHOD cells_over_columns.
    DATA lt_column TYPE zabapdoc_cl_adoc_pdf_form=>ty_t_column.
    FIELD-SYMBOLS <temp25> LIKE LINE OF lt_column.
    DATA temp26 LIKE sy-tabix.
    FIELD-SYMBOLS <temp9> LIKE LINE OF lt_column.
    DATA temp10 LIKE sy-tabix.
    FIELD-SYMBOLS <temp10> LIKE LINE OF lt_column.
    DATA temp11 LIKE sy-tabix.
    FIELD-SYMBOLS <temp11> LIKE LINE OF lt_column.
    DATA temp12 LIKE sy-tabix.
    FIELD-SYMBOLS <temp1> LIKE LINE OF lt_column.
    DATA temp2 LIKE sy-tabix.
    FIELD-SYMBOLS <temp2> LIKE LINE OF lt_column.
    DATA temp3 LIKE sy-tabix.
    " a cell over two columns is as wide as both, and the next one stands
    " behind them; -1 is all that are left
    convert( `<subform name="Body" layout="tb" w="170mm">` &&
             `<subform name="T" layout="table" columnWidths="20mm 30mm 40mm"><subform name="R1" layout="row">` &&
             `<draw name="A" h="5mm" colSpan="2"><value><text>a</text></value></draw>` &&
             `<draw name="B" h="5mm"><value><text>b</text></value></draw></subform><subform name="R2" layout="row">` &&
             `<draw name="C" h="5mm" colSpan="-1"><value><text>c</text></value></draw></subform></subform></subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = `20.00 30.00 50.00 0.00` act = box( `A` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `70.00 30.00 40.00 0.00` act = box( `B` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `20.00 35.00 90.00 0.00` act = box( `C` ) ).
    " in the rows of a table and in its titles
    convert( `<subform name="Body" layout="tb" w="170mm">` &&
             `<subform name="T" layout="table" columnWidths="20mm 30mm 40mm"><subform name="Head" layout="row">` &&
             `<draw name="H1" h="5mm" colSpan="2"><value><text>Text</text></value></draw>` &&
             `<draw name="H2" h="5mm"><value><text>Sum</text></value></draw></subform>` &&
             `<subform name="DATA" layout="row"><occur min="0" max="-1"/><bind match="dataRef" ref="$.T_ITEMS.DATA[*]"/>` &&
             `<field name="F1" h="5mm" colSpan="2"><ui><textEdit/></ui><bind match="dataRef" ref="$.F1"/></field>` &&
             `<field name="F2" h="5mm"><ui><textEdit/></ui><bind match="dataRef" ref="$.F2"/></field>` &&
             `</subform></subform></subform>` ).
    lt_column = element( `T` )-t_column.
    temp26 = sy-tabix.
    READ TABLE lt_column INDEX 1 ASSIGNING <temp25>.
    sy-tabix = temp26.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp10 = sy-tabix.
    READ TABLE lt_column INDEX 1 ASSIGNING <temp9>.
    sy-tabix = temp10.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp11 = sy-tabix.
    READ TABLE lt_column INDEX 1 ASSIGNING <temp10>.
    sy-tabix = temp11.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp12 = sy-tabix.
    READ TABLE lt_column INDEX 2 ASSIGNING <temp11>.
    sy-tabix = temp12.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp2 = sy-tabix.
    READ TABLE lt_column INDEX 2 ASSIGNING <temp1>.
    sy-tabix = temp2.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp3 = sy-tabix.
    READ TABLE lt_column INDEX 2 ASSIGNING <temp2>.
    sy-tabix = temp3.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `F1 Text 50.00, F2 Sum 40.00`
                                        act = |{ <temp25>-name } { <temp9>-title } { <temp10>-width }, | &&
                                              |{ <temp11>-name } { <temp1>-title } { <temp2>-width }| ).
  ENDMETHOD.

  METHOD inactive_takes_no_room.
    " as hidden: no room - in a flow and among the rows of a table
    convert( `<subform name="Body" layout="tb" w="170mm">` &&
             `<draw name="A" w="50mm" h="10mm" presence="inactive"><value><text>a</text></value></draw>` &&
             `<subform name="T" layout="table" columnWidths="20mm"><subform name="R1" layout="row" presence="inactive">` &&
             `<draw name="C" h="5mm"><value><text>c</text></value></draw></subform><subform name="R2" layout="row">` &&
             `<draw name="D" h="5mm"><value><text>d</text></value></draw></subform></subform></subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = `20.00 30.00 20.00 0.00` act = box( `D` ) ).
  ENDMETHOD.

  METHOD anchor_of_an_object.
    " x and y are of the point that is named; a turned object is turned
    " around it: 20 to the right of the anchor before is 20 below it after
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<draw name="A" x="50mm" y="40mm" w="20mm" h="6mm" anchorType="bottomRight"><value><text>a</text></value></draw>` &&
             `<draw name="B" x="50mm" y="40mm" w="20mm" h="6mm" anchorType="middleCenter"><value><text>b</text></value></draw>` &&
             `<draw name="C" x="50mm" y="40mm" w="20mm" h="6mm" anchorType="topRight" rotate="90">` &&
             `<value><text>c</text></value></draw></subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = `50.00 64.00` act = |{ element( `A` )-x } { element( `A` )-y }| ).
    cl_abap_unit_assert=>assert_equals( exp = `60.00 67.00` act = |{ element( `B` )-x } { element( `B` )-y }| ).
    cl_abap_unit_assert=>assert_equals( exp = `70.00 90.00` act = |{ element( `C` )-x } { element( `C` )-y }| ).
  ENDMETHOD.

  METHOD caption_of_a_field.
    " a caption with an alignment of its own is in the font of the field;
    " an invisible one keeps its room, an inactive one does not
    DATA lv_field TYPE string.
    DATA ls_caption TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    lv_field = `<ui><textEdit/></ui><font typeface="Arial" size="8pt" weight="bold"/>`.
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<field name="A" x="0mm" y="0mm" w="60mm" h="6mm">` && lv_field &&
             `<caption reserve="20mm"><para hAlign="right"/><value><text>a</text></value></caption></field>` &&
             `<field name="B" x="0mm" y="10mm" w="60mm" h="6mm">` && lv_field &&
             `<caption reserve="20mm" presence="invisible"><value><text>b</text></value></caption></field>` &&
             `<field name="C" x="0mm" y="20mm" w="60mm" h="6mm">` && lv_field &&
             `<caption reserve="20mm" presence="inactive"><value><text>c</text></value></caption></field></subform>` ).
    ls_caption = element( `A_caption` ).
    cl_abap_unit_assert=>assert_equals( exp = `Helvetica-Bold 8.00 R` act = |{ ls_caption-font } { ls_caption-size } { ls_caption-align }| ).
    cl_abap_unit_assert=>assert_equals( exp = 4 act = lines( ms_result-form-t_element ) ).
    cl_abap_unit_assert=>assert_equals( exp = `40.00 40.00` act = |{ element( `B` )-x } { element( `B` )-w }| ).
    cl_abap_unit_assert=>assert_equals( exp = `20.00 60.00` act = |{ element( `C` )-x } { element( `C` )-w }| ).
  ENDMETHOD.

  METHOD rich_text_lists.
    DATA lv_bullet TYPE string.
    " an item is a line with its bullet or its number, a tab is a blank
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<draw name="Rich" x="10mm" y="10mm" w="150mm" h="20mm"><value><exData contentType="text/html">` &&
             `<body xmlns="http://www.w3.org/1999/xhtml"><p>Intro</p><ul><li>one</li><li>two</li></ul>` &&
             `<ol><li><p>x</p></li><li>y</li></ol><p>Name<span style="xfa-tab-count:1"/>Value</p></body>` &&
             `</exData></value></draw></subform>` ).
    lv_bullet = zabapdoc_cl_adoc_pdf_font_std=>char( 8226 ).
    cl_abap_unit_assert=>assert_equals( exp = |Intro\n{ lv_bullet } one\n{ lv_bullet } two\n1. x\n2. y\nName Value|
                                        act = element( `Rich` )-text ).
  ENDMETHOD.

  METHOD braces_of_a_text.
    TYPES:
      BEGIN OF ty_s_name,
        name TYPE string,
      END OF ty_s_name.
    DATA lv_brace TYPE string.
    DATA temp27 TYPE ty_s_name.

    " {x} in a text of the template is text, not a field of the data - in
    " a draw, in a formatted text, in a caption and in a value
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<draw name="Plain" x="0mm" y="0mm" w="80mm" h="6mm"><value><text>Use {NAME} or {</text></value></draw>` &&
             `<draw name="Rich" x="0mm" y="10mm" w="80mm" h="6mm"><value><exData contentType="text/html"><body>` &&
             `<p>a {b} <b>c</b></p></body></exData></value></draw>` &&
             `<field name="Fix" x="0mm" y="20mm" w="80mm" h="6mm"><ui><textEdit/></ui><bind match="none"/>` &&
             `<caption reserve="20mm"><value><text>{cap}</text></value></caption>` &&
             `<value><text>{val}</text></value></field>` &&
             `<field name="Bound" x="0mm" y="30mm" w="80mm" h="6mm"><ui><textEdit/></ui>` &&
             `<bind match="dataRef" ref="$.NAME"/></field>` &&
             `</subform>` ).
    lv_brace = |\{{ zabapdoc_cl_adoc_pdf_font_std=>char( 8288 ) }|.
    cl_abap_unit_assert=>assert_equals( exp = |Use { lv_brace }NAME\} or \{| act = element( `Plain` )-text ).
    cl_abap_unit_assert=>assert_equals( exp = |a { lv_brace }b\} <b>c</b>| act = element( `Rich` )-text ).
    cl_abap_unit_assert=>assert_equals( exp = |{ lv_brace }cap\}| act = element( `Fix_caption` )-text ).
    cl_abap_unit_assert=>assert_equals( exp = |{ lv_brace }val\}| act = element( `Fix` )-text ).
    cl_abap_unit_assert=>assert_equals( exp = `{NAME}` act = element( `Bound` )-text ).
    CLEAR temp27.
    temp27-name = `Ada`.
    cl_abap_unit_assert=>assert_initial( zabapdoc_cl_adoc_pdf_form=>check( val  = ms_result-form
                                                                           data = temp27 ) ).
  ENDMETHOD.

  METHOD flow_from_the_right.
    " rl-tb: the first one at the right, the next one left of it, and a
    " new line that starts at the right again
    convert( `<subform name="Body" layout="rl-tb" w="100mm">` &&
             `<draw name="A" w="60mm" h="10mm"><value><text>a</text></value></draw>` &&
             `<draw name="B" w="30mm" h="8mm"><value><text>b</text></value></draw>` &&
             `<draw name="C" w="60mm" h="10mm"><value><text>c</text></value></draw>` &&
             `</subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = `60.00 30.00 60.00 0.00` act = box( `A` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `30.00 30.00 30.00 0.00` act = box( `B` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `60.00 40.00 60.00 0.00` act = box( `C` ) ).
  ENDMETHOD.

  METHOD table_from_the_right.
    DATA ls_table TYPE zabapdoc_cl_adoc_pdf_form=>ty_s_element.
    FIELD-SYMBOLS <temp28> LIKE LINE OF ls_table-t_column.
    DATA temp29 LIKE sy-tabix.
    FIELD-SYMBOLS <temp11> LIKE LINE OF ls_table-t_column.
    DATA temp12 LIKE sy-tabix.
    " rows that run from the right to the left: the first cell and the
    " first column at the right; a column without an alignment stays at
    " the left of its cell, as the template has it
    convert( `<subform name="Body" layout="tb" w="170mm">` &&
             `<subform name="Items" layout="table" columnWidths="30mm 100mm">` &&
             `<subform name="Fix" layout="rl-row">` &&
             `<draw name="F1" h="7mm"><value><text>one</text></value></draw>` &&
             `<draw name="F2" h="7mm"><value><text>two</text></value></draw>` &&
             `</subform>` &&
             `<subform name="DATA" layout="rl-row"><occur min="0" max="-1"/>` &&
             `<bind match="dataRef" ref="$.T_ITEMS.DATA[*]"/>` &&
             `<field name="POSNR" h="7mm"><ui><textEdit/></ui><bind match="dataRef" ref="$.POSNR"/></field>` &&
             `<field name="ARKTX" h="7mm"><ui><textEdit/></ui><para hAlign="center"/><bind match="dataRef" ref="$.ARKTX"/></field>` &&
             `</subform></subform>` &&
             `<subform name="Line" layout="rl-row" w="100mm">` &&
             `<draw name="L1" w="20mm" h="7mm"><value><text>one</text></value></draw>` &&
             `<draw name="L2" w="30mm" h="7mm"><value><text>two</text></value></draw>` &&
             `</subform></subform>` ).
    ls_table = element( `Items` ).
    cl_abap_unit_assert=>assert_true( ls_table-options-rtl ).
    temp29 = sy-tabix.
    READ TABLE ls_table-t_column INDEX 1 ASSIGNING <temp28>.
    sy-tabix = temp29.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    temp12 = sy-tabix.
    READ TABLE ls_table-t_column INDEX 2 ASSIGNING <temp11>.
    sy-tabix = temp12.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    cl_abap_unit_assert=>assert_equals( exp = `L C`
                                        act = |{ <temp28>-align } { <temp11>-align }| ).
    cl_abap_unit_assert=>assert_equals( exp = `100.00 70.00` act = |{ element( `L1` )-x } { element( `L2` )-x }| ).
  ENDMETHOD.

  METHOD cells_from_the_right.
    " a row that does not repeat: its cells from the right edge of the table
    convert( `<subform name="Body" layout="tb" w="170mm">` &&
             `<subform name="Items" layout="table" columnWidths="30mm 100mm">` &&
             `<subform name="Fix" layout="rl-row">` &&
             `<draw name="F1" h="7mm"><value><text>one</text></value></draw>` &&
             `<draw name="F2" h="7mm"><value><text>two</text></value></draw>` &&
             `</subform></subform>` &&
             `<subform name="Own" layout="table">` &&
             `<subform name="Fix" layout="rl-row">` &&
             `<draw name="W1" w="20mm" h="7mm"><value><text>one</text></value></draw>` &&
             `<draw name="W2" w="40mm" h="7mm"><value><text>two</text></value></draw>` &&
             `</subform></subform></subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = `120.00 30.00 30.00 0.00` act = box( `F1` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `20.00 30.00 100.00 0.00` act = box( `F2` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `60.00 37.00 20.00 0.00` act = box( `W1` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `20.00 37.00 40.00 0.00` act = box( `W2` ) ).
  ENDMETHOD.

  METHOD choice_lists.
    " a list shows the text of a code: the placeholder has the list. One
    " whose texts are the codes needs none, and one whose texts would end
    " it is said to print the code
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<field name="STATUS" x="0mm" y="0mm" w="50mm" h="6mm"><ui><choiceList/></ui>` &&
             `<items save="1" presence="hidden"><text>A</text><text>B</text></items>` &&
             `<items><text>Open</text><text>Closed</text></items></field>` &&
             `<field name="CITY" x="0mm" y="10mm" w="50mm" h="6mm"><ui><choiceList/></ui>` &&
             `<items><text>Rome</text><text>Oslo</text></items></field>` &&
             `<field name="ODD" x="0mm" y="20mm" w="50mm" h="6mm"><ui><choiceList/></ui>` &&
             `<items save="1"><text>A</text></items><items><text>a;b</text></items></field>` &&
             `<field name="Set" x="0mm" y="30mm" w="50mm" h="6mm"><ui><choiceList/></ui><bind match="none"/>` &&
             `<value><text>B</text></value><items save="1"><text>A</text><text>B</text></items>` &&
             `<items><text>Open</text><text>Closed</text></items></field>` &&
             `</subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = `{STATUS:choice:A=Open;B=Closed}` act = element( `STATUS` )-text ).
    cl_abap_unit_assert=>assert_equals( exp = `{CITY}` act = element( `CITY` )-text ).
    cl_abap_unit_assert=>assert_equals( exp = `{ODD}` act = element( `ODD` )-text ).
    cl_abap_unit_assert=>assert_equals( exp = `Closed` act = element( `Set` )-text ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( ms_result-t_note ) ).
    cl_abap_unit_assert=>assert_true( has_note( `ODD: a choice list - its code is printed, not the text of the code` ) ).
  ENDMETHOD.

  METHOD radio_buttons.
    DATA temp11 TYPE xsdboolean.
    DATA temp6 LIKE sy-subrc.
    " one of a group is checked when the field of the group has its value;
    " a check box when its field has the value it is on with
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<exclGroup name="KIND" layout="tb" w="50mm">` &&
             `<field name="One" w="50mm" h="6mm"><ui><checkButton shape="round"/></ui><items><text>1</text></items></field>` &&
             `<field name="Two" w="50mm" h="6mm"><ui><checkButton shape="round"/></ui><items><text>2</text></items></field>` &&
             `</exclGroup>` &&
             `<field name="FLAG" x="0mm" y="30mm" w="50mm" h="6mm"><ui><checkButton/></ui>` &&
             `<items><text>X</text><text/></items></field>` &&
             `<field name="Set" x="0mm" y="40mm" w="50mm" h="6mm"><ui><checkButton/></ui><bind match="none"/>` &&
             `<value><text>N</text></value><items><text>Y</text><text>N</text></items></field>` &&
             `</subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = `KIND=1` act = element( `One` )-condition ).
    cl_abap_unit_assert=>assert_equals( exp = `KIND=2` act = element( `Two` )-condition ).
    cl_abap_unit_assert=>assert_equals( exp = `FLAG=X` act = element( `FLAG` )-condition ).
    READ TABLE ms_result-form-t_element WITH KEY name = `Set` TRANSPORTING NO FIELDS.
    temp6 = sy-subrc.
    temp11 = boolc( temp6 = 0 ).
    cl_abap_unit_assert=>assert_false( temp11 ).
    cl_abap_unit_assert=>assert_equals( exp = `KIND VALUE, FLAG VALUE` act = fields( ) ).
    cl_abap_unit_assert=>assert_initial( ms_result-t_note ).
  ENDMETHOD.

  METHOD fragment_of_another_file.
    " what stands in another file is not there: it is said
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<subform name="Footer" usehref=".\Footer.xdp#som($template.#subform.Footer)"/>` &&
             `<draw name="A" usehref="" x="0mm" y="0mm" w="50mm" h="6mm"><value><text>a</text></value></draw>` &&
             `</subform>` ).
    cl_abap_unit_assert=>assert_equals( exp = 1 act = lines( ms_result-t_note ) ).
    cl_abap_unit_assert=>assert_true( has_note( `Footer: a fragment of another file (.\Footer.xdp` ) ).
  ENDMETHOD.

  METHOD script_with_no_name.
    " a script that tests nothing: a note, no dump
    convert( `<subform name="Body" w="170mm" h="100mm">` &&
             `<field name="A" x="0mm" y="0mm" w="50mm" h="6mm"><ui><textEdit/></ui>` &&
             `<event activity="initialize"><script contentType="application/x-javascript">` &&
             `if ((x) == null) { this.presence = "hidden"; }</script></event></field></subform>` ).
    cl_abap_unit_assert=>assert_initial( element( `A` )-condition ).
    cl_abap_unit_assert=>assert_true( has_note( `A: its script is not taken over` ) ).
  ENDMETHOD.

ENDCLASS.
