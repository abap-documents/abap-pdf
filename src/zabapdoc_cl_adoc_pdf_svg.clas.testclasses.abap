CLASS ltcl_svg DEFINITION FINAL
  FOR TESTING RISK LEVEL HARMLESS DURATION SHORT.

  PRIVATE SECTION.

    DATA mo_svg TYPE REF TO zabapdoc_cl_adoc_pdf_svg.

    METHODS file_is_recognised  FOR TESTING.
    METHODS size_of_the_picture FOR TESTING.
    METHODS no_picture          FOR TESTING.
    METHODS rectangle           FOR TESTING.
    METHODS rounded_rectangle   FOR TESTING.
    METHODS path_of_lines       FOR TESTING.
    METHODS path_of_curves      FOR TESTING.
    METHODS path_of_arcs        FOR TESTING.
    METHODS flags_of_an_arc     FOR TESTING.
    METHODS numbers_of_a_path   FOR TESTING.
    METHODS circle_and_ellipse  FOR TESTING.
    METHODS lines_of_points     FOR TESTING.
    METHODS groups_and_transform FOR TESTING.
    METHODS style_and_colors    FOR TESTING.
    METHODS opacity             FOR TESTING.
    METHODS texts               FOR TESTING.
    METHODS what_is_not_drawn   FOR TESTING.
    METHODS box_of_the_page     FOR TESTING.
    METHODS size_without_a_box  FOR TESTING.
    METHODS what_the_picture_says   FOR TESTING.
    METHODS line_of_dashes          FOR TESTING.
    METHODS even_odd_rule           FOR TESTING.
    METHODS opacity_of_the_parts    FOR TESTING.
    METHODS colors_by_name          FOR TESTING.
    METHODS lengths_with_units      FOR TESTING.
    METHODS text_in_lines           FOR TESTING.
    METHODS text_turned             FOR TESTING.
    METHODS visible_again           FOR TESTING.
    METHODS page_as_it_was          FOR TESTING.

    "! The content of a page of 100 by 100 points a picture of 100 by
    "! 100 units is drawn on: a unit is a point, y runs down from 100
    METHODS draw
      IMPORTING
        body          TYPE string
      RETURNING
        VALUE(result) TYPE string.

    METHODS skipped
      RETURNING
        VALUE(result) TYPE string.

ENDCLASS.

CLASS ltcl_svg IMPLEMENTATION.

  METHOD draw.
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_page TYPE REF TO zabapdoc_cl_adoc_pdf_page.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( unit = `pt` ).
    lo_page = lo_pdf->add_page( width  = 100
                                      height = 100 ).
    mo_svg = zabapdoc_cl_adoc_pdf_svg=>create(
                 `<?xml version="1.0"?><!-- a picture --><svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 100 100">` &&
                 body && `</svg>` ).
    mo_svg->draw( pdf  = lo_pdf
                  page = lo_page
                  x    = 0
                  y    = 0
                  w    = 100
                  h    = 100 ).
    " in a graphics state of its own, which is not said in every test
    result = replace( val  = lo_page->content( )
                      sub  = |q\n4 M\n|
                      with = `` ).
    result = replace( val  = result
                      sub  = |\nQ|
                      with = ``
                      occ  = -1 ).
    IF result = `Q`.
      CLEAR result.
    ENDIF.
  ENDMETHOD.

  METHOD skipped.
    result = concat_lines_of( table = mo_svg->skipped( )
                              sep   = ` ` ).
  ENDMETHOD.

  METHOD file_is_recognised.
    DATA lv_svg TYPE xstring.
    DATA lv_png TYPE xstring.
    lv_svg = zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string( |<?xml version="1.0"?>\n<SVG width="1" height="1"/>| ).
    cl_abap_unit_assert=>assert_true( zabapdoc_cl_adoc_pdf_svg=>is_svg( lv_svg ) ).
    " a byte order mark and blanks in front
    lv_svg = 'EFBBBF200A3C7376672F3E'.
    cl_abap_unit_assert=>assert_true( zabapdoc_cl_adoc_pdf_svg=>is_svg( lv_svg ) ).
    " another XML file, a PNG file, nothing
    cl_abap_unit_assert=>assert_false( zabapdoc_cl_adoc_pdf_svg=>is_svg(
        zabapdoc_cl_adoc_pdf_context=>conv_get_xstring_by_string( `<html><body/></html>` ) ) ).
    lv_png = '89504E470D0A1A0A'.
    cl_abap_unit_assert=>assert_false( zabapdoc_cl_adoc_pdf_svg=>is_svg( lv_png ) ).
    CLEAR lv_png.
    cl_abap_unit_assert=>assert_false( zabapdoc_cl_adoc_pdf_svg=>is_svg( lv_png ) ).
  ENDMETHOD.

  METHOD size_of_the_picture.
    " the viewBox goes before the width and the height
    DATA lo_svg TYPE REF TO zabapdoc_cl_adoc_pdf_svg.
    lo_svg = zabapdoc_cl_adoc_pdf_svg=>create( `<svg width="10" height="20" viewBox="5 5 200 100"/>` ).
    cl_abap_unit_assert=>assert_equals( exp = 200 act = lo_svg->width( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 100 act = lo_svg->height( ) ).
    lo_svg = zabapdoc_cl_adoc_pdf_svg=>create( `<svg:svg width="30px" height="15px"></svg:svg>` ).
    cl_abap_unit_assert=>assert_equals( exp = 30 act = lo_svg->width( ) ).
    cl_abap_unit_assert=>assert_equals( exp = 15 act = lo_svg->height( ) ).
  ENDMETHOD.

  METHOD no_picture.
        DATA lx_error TYPE REF TO zabapdoc_cx_adoc_pdf_error.
        DATA temp1 TYPE xsdboolean.
    TRY.
        zabapdoc_cl_adoc_pdf_svg=>create( `<html/>` ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_pdf_error INTO lx_error.
        cl_abap_unit_assert=>assert_equals( exp = `SVG: the text has no svg element` act = lx_error->get_text( ) ).
    ENDTRY.
    TRY.
        zabapdoc_cl_adoc_pdf_svg=>create( `<svg width="10"/>` ).
        cl_abap_unit_assert=>fail( ).
      CATCH zabapdoc_cx_adoc_pdf_error INTO lx_error.
        temp1 = boolc( lx_error->get_text( ) CS `the picture has no size` ).
        cl_abap_unit_assert=>assert_true( temp1 ).
    ENDTRY.
  ENDMETHOD.

  METHOD rectangle.
    DATA temp2 TYPE xsdboolean.
    " filled black when nothing is said; the top of the picture is the
    " top of the page
    cl_abap_unit_assert=>assert_equals(
        exp = |1 0 0 rg\n10 80 m\n40 80 l\n40 40 l\n10 40 l\nh\nf|
        act = draw( `<rect x="10" y="20" width="30" height="40" fill="#ff0000"/>` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = |0 0 0 rg\n0 100 m\n3 100 l\n3 97 l\n0 97 l\nh\nf|
        act = draw( `<rect width="3" height="3"/>` ) ).
    " filled and outlined
    temp2 = boolc( draw( `<rect width="3" height="3" fill="#fff" stroke="#000"/>` ) CS |1 1 1 rg\n0 0 0 RG\n1 w\n| ).
    cl_abap_unit_assert=>assert_true( temp2 ).
    " nothing to see of it
    cl_abap_unit_assert=>assert_initial( draw( `<rect width="5" height="5" fill="none"/>` ) ).
  ENDMETHOD.

  METHOD rounded_rectangle.
    DATA lv_content TYPE string.
    DATA temp3 TYPE xsdboolean.
    DATA temp4 TYPE xsdboolean.
    lv_content = draw( `<rect x="0" y="0" width="40" height="20" rx="5"/>` ).
    temp3 = boolc( lv_content CS |5 100 m\n35 100 l\n37.761 100 40 97.761 40 95 c\n40 85 l\n| ).
    cl_abap_unit_assert=>assert_true( temp3 ).
    temp4 = boolc( lv_content CS |2.239 100 5 100 c\nh\nf| ).
    cl_abap_unit_assert=>assert_true( temp4 ).
  ENDMETHOD.

  METHOD path_of_lines.
    " absolute and relative, across and down, closed
    cl_abap_unit_assert=>assert_equals(
        exp = |0 0 1 RG\n2 w\n10 90 m\n20 90 l\n20 80 l\n10 80 l\n10 85 l\nh\nS|
        act = draw( `<path d="M10 10 L20 10 l0 10 H10 v-5 z" fill="none" stroke="blue" stroke-width="2"/>` ) ).
  ENDMETHOD.

  METHOD path_of_curves.
    " S and T mirror the last control point; a quadratic curve is drawn
    " as a cubic one
    cl_abap_unit_assert=>assert_equals(
        exp = |0 0 0 RG\n1 w\n0 100 m\n10 100 20 90 20 80 c\n20 70 30 60 40 60 c\n| &&
              |46.667 60 50 56.667 50 50 c\n50 43.333 53.333 40 60 40 c\nS|
        act = draw( `<path d="M0,0 C10,0 20,10 20,20 S30,40 40,40 Q50,40 50,50 T60,60" style="fill:none;stroke:#000"/>` ) ).
  ENDMETHOD.

  METHOD path_of_arcs.
    " half a circle, as two curves; clockwise on the screen
    cl_abap_unit_assert=>assert_equals(
        exp = |0 0 0 RG\n1 w\n10 50 m\n10 72.091 27.909 90 50 90 c\n72.091 90 90 72.091 90 50 c\nS|
        act = draw( `<path d="M10 50 A40 40 0 0 1 90 50" fill="none" stroke="black"/>` ) ).
    " the other way round, relative
    cl_abap_unit_assert=>assert_equals(
        exp = |0 0 0 rg\n10 50 m\n10 27.909 27.909 10 50 10 c\n72.091 10 90 27.909 90 50 c\nh\nf|
        act = draw( `<path d="m 10,50 a 40,40 0 1 0 80,0 z"/>` ) ).
  ENDMETHOD.

  METHOD flags_of_an_arc.
    " a flag is one digit: the next number may stand right behind it, as
    " the tools that make SVG files small write it
    cl_abap_unit_assert=>assert_equals(
        exp = draw( `<path d="M10 50 a 40 40 0 0 1 80 0 a 40 40 0 1 0 -80 .5 z"/>` )
        act = draw( `<path d="M10 50a40 40 0 0180 0 40 40 0 10-80 .5z"/>` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = draw( `<path d="M10,50 A 4e1,40 0 0 1 .9e2,50 A 5 5 0 1 1 0.5 0.5 L 7 7"/>` )
        act = draw( `<path d="M10,50A4e1,40,0,0,1.9e2,50A5 5 0 11.5.5L7 7"/>` ) ).
  ENDMETHOD.

  METHOD numbers_of_a_path.
    " no blank is needed where a sign or a point starts the next number;
    " an exponent; a command that is not written again
    cl_abap_unit_assert=>assert_equals(
        exp = |0 0 0 rg\n0.5 99.5 m\n10.5 102 l\n15.5 96.5 l\n14.5 97.5 l\nf|
        act = draw( `<path d="M.5.5l1e1-2.5E0 5,5.5-1-1"/>` ) ).
  ENDMETHOD.

  METHOD circle_and_ellipse.
    DATA temp5 TYPE xsdboolean.
    cl_abap_unit_assert=>assert_equals(
        exp = |1 0 0 RG\n1 w\n60 50 m\n60 44.477 55.523 40 50 40 c\n44.477 40 40 44.477 40 50 c\n| &&
              |40 55.523 44.477 60 50 60 c\n55.523 60 60 55.523 60 50 c\nh\nS|
        act = draw( `<circle cx="50" cy="50" r="10" fill="none" stroke="red"/>` ) ).
    temp5 = boolc( draw( `<ellipse cx="50" cy="50" rx="20" ry="10"/>` ) CS |70 50 m\n70 44.477 61.046 40 50 40 c\n| ).
    cl_abap_unit_assert=>assert_true( temp5 ).
  ENDMETHOD.

  METHOD lines_of_points.
    " a line has no filling, whatever it says
    cl_abap_unit_assert=>assert_equals(
        exp = |0 0 0 RG\n1 w\n0 100 m\n100 0 l\nS|
        act = draw( `<line x1="0" y1="0" x2="100" y2="100" stroke="#000" fill="red"/>` ) ).
    cl_abap_unit_assert=>assert_equals(
        exp = |0 0 0 RG\n1 w\n0 100 m\n10 90 l\n20 100 l\nS\n0 0 0 rg\n50 50 m\n60 40 l\n70 50 l\nh\nf|
        act = draw( `<polyline points="0,0 10,10 20,0" fill="none" stroke="black"/><polygon points="50,50 60,60 70,50"/>` ) ).
  ENDMETHOD.

  METHOD groups_and_transform.
    DATA temp6 TYPE xsdboolean.
    DATA temp7 TYPE xsdboolean.
    " a group hands down its colour and its transform; the inner one is
    " applied first
    cl_abap_unit_assert=>assert_equals(
        exp = |0.667 0.733 0.8 rg\n10 80 m\n20 80 l\n20 70 l\n10 70 l\nh\nf\n| &&
              |0 0.502 0 rg\n10 80 m\n10 70 l\n0 70 l\n0 80 l\nh\nf|
        act = draw( `<g transform="translate(10,20) scale(2)" fill="#abc"><rect width="5" height="5"/>` &&
                    `<g transform="rotate(90)"><rect width="5" height="5" fill="green"/></g></g>` ) ).
    " after the group its transform is gone
    temp6 = boolc( draw( `<g transform="matrix(1 0 0 1 50 50)"></g><rect width="1" height="1"/>` ) CS |0 100 m\n1 100 l| ).
    cl_abap_unit_assert=>assert_true( temp6 ).
    " the width of a line grows with the picture
    temp7 = boolc( draw( `<g transform="scale(3)"><line x2="5" stroke="black" stroke-width="2"/></g>` ) CS |6 w\n0 100 m\n15 100 l| ).
    cl_abap_unit_assert=>assert_true( temp7 ).
  ENDMETHOD.

  METHOD style_and_colors.
    " a style goes before an attribute; colours as a name, three or six
    " digits and rgb( )
    DATA temp8 TYPE xsdboolean.
    DATA temp9 TYPE xsdboolean.
    DATA temp10 TYPE xsdboolean.
    DATA temp11 TYPE xsdboolean.
    temp8 = boolc( draw( `<rect width="1" height="1" fill="red" style="fill: #00F; stroke:none"/>` ) CS |0 0 1 rg\n| ).
    cl_abap_unit_assert=>assert_true( temp8 ).
    temp9 = boolc( draw( `<rect width="1" height="1" fill="rgb(255, 0, 0)"/>` ) CS |1 0 0 rg\n| ).
    cl_abap_unit_assert=>assert_true( temp9 ).
    temp10 = boolc( draw( `<rect width="1" height="1" fill="white"/>` ) CS |1 1 1 rg\n| ).
    cl_abap_unit_assert=>assert_true( temp10 ).
    " four digits: the last one is the opacity
    temp11 = boolc( draw( `<rect width="1" height="1" fill="#0f0c"/>` ) CS |0 1 0 rg\n| ).
    cl_abap_unit_assert=>assert_true( temp11 ).
    " blanks around the = of an attribute
    cl_abap_unit_assert=>assert_equals( exp = draw( `<rect width="9" height="8" fill="red"/>` )
                                        act = draw( |<rect width = "9" height= '8' fill\n="red"/>| ) ).
  ENDMETHOD.

  METHOD opacity.
    DATA temp12 TYPE xsdboolean.
    cl_abap_unit_assert=>assert_equals(
        exp = |q\n/GS500_500 gs\n0 0 0 rg\n0 100 m\n10 100 l\n10 90 l\n0 90 l\nh\nf\nQ|
        act = draw( `<rect width="10" height="10" opacity="0.5"/>` ) ).
    temp12 = boolc( draw( `<rect width="10" height="10" style="fill-opacity:0.25;fill:#00f"/>` ) CS |/GS250_1000 gs\n0 0 1 rg| ).
    cl_abap_unit_assert=>assert_true( temp12 ).
  ENDMETHOD.

  METHOD texts.
    DATA temp13 TYPE xsdboolean.
    DATA temp14 TYPE xsdboolean.
    " a text starts at its base line; a tspan goes on where the text
    " before it ends, in its own cut
    cl_abap_unit_assert=>assert_equals(
        exp = |q 0 0 1 rg BT /F1 10 Tf 10 80 Td <4869> Tj ET Q\nq 0 0 1 rg BT /F2 10 Tf 19.44 80 Td <207468657265> Tj ET Q|
        act = draw( `<text x="10" y="20" font-size="10" fill="blue">Hi <tspan font-weight="bold">there</tspan></text>` ) ).
    " around its middle
    cl_abap_unit_assert=>assert_equals(
        exp = `BT /F1 8 Tf 43.556 50 Td <4D6964> Tj ET`
        act = draw( `<text x="50" y="50" text-anchor="middle" style="font-size:8px">Mid</text>` ) ).
    " what a text may not hold as it is
    temp13 = boolc( draw( `<text x="0" y="10" font-size="10">a &amp; b</text>` ) CS `<6120262062>` ).
    cl_abap_unit_assert=>assert_true( temp13 ).
    " a character as a number, decimal and in hex; one that is escaped is not
    temp14 = boolc( draw( `<text x="0" y="10" font-size="10">&#65;&#x42;&#233; &amp;lt;</text>` ) CS `<4142E920266C743B>` ).
    cl_abap_unit_assert=>assert_true( temp14 ).
  ENDMETHOD.

  METHOD what_is_not_drawn.
    " definitions, what is not displayed, and what the page has not -
    " said once each
    cl_abap_unit_assert=>assert_initial(
        draw( `<defs><rect width="1" height="1"/></defs><g display="none"><rect width="2" height="2"/></g>` &&
              `<rect width="3" height="3" fill="url(#g)"/><rect width="3" height="3" fill="url(#h)"/>` &&
              `<clipPath id="c"><rect width="4" height="4"/></clipPath><image href="x.png"/>` ) ).
    cl_abap_unit_assert=>assert_equals( exp = `gradient clippath image` act = skipped( ) ).
    draw( `<rect width="3" height="3"/>` ).
    cl_abap_unit_assert=>assert_initial( skipped( ) ).
    " it is known of a picture that was not drawn yet, too
    mo_svg = zabapdoc_cl_adoc_pdf_svg=>create( `<svg width="9" height="9"><mask id="m"/><use href="#m"/></svg>` ).
    cl_abap_unit_assert=>assert_equals( exp = `mask use` act = skipped( ) ).
  ENDMETHOD.

  METHOD box_of_the_page.
    " a picture of 200 by 100 units from 10, 10 in a box 50 wide at 20, 30:
    " a unit is a quarter of a point, and the box 25 high
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_page TYPE REF TO zabapdoc_cl_adoc_pdf_page.
    DATA lo_svg TYPE REF TO zabapdoc_cl_adoc_pdf_svg.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( unit = `pt` ).
    lo_page = lo_pdf->add_page( width  = 100
                                      height = 100 ).
    lo_svg = zabapdoc_cl_adoc_pdf_svg=>create(
                       `<svg viewBox="10 10 200 100"><rect x="10" y="10" width="200" height="100"/></svg>` ).
    lo_svg->draw( pdf  = lo_pdf
                  page = lo_page
                  x    = 20
                  y    = 30
                  w    = 50 ).
    cl_abap_unit_assert=>assert_equals( exp = |q\n4 M\n0 0 0 rg\n20 70 m\n70 70 l\n70 45 l\n20 45 l\nh\nf\nQ|
                                        act = lo_page->content( ) ).
  ENDMETHOD.

  METHOD size_without_a_box.
    " a unit is 1/96 inch: 96 units are 72 points
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_page TYPE REF TO zabapdoc_cl_adoc_pdf_page.
    DATA lo_svg TYPE REF TO zabapdoc_cl_adoc_pdf_svg.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( unit = `pt` ).
    lo_page = lo_pdf->add_page( width  = 100
                                      height = 100 ).
    lo_svg = zabapdoc_cl_adoc_pdf_svg=>create( `<svg width="96" height="48"><rect width="96" height="48"/></svg>` ).
    lo_svg->draw( pdf  = lo_pdf
                  page = lo_page
                  x    = 0
                  y    = 0 ).
    cl_abap_unit_assert=>assert_equals( exp = |q\n4 M\n0 0 0 rg\n0 100 m\n72 100 l\n72 64 l\n0 64 l\nh\nf\nQ|
                                        act = lo_page->content( ) ).
  ENDMETHOD.

  METHOD what_the_picture_says.
    " an icon as most sets of icons write it: its colours at the svg
    " element, the line in the current colour with round ends
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_page TYPE REF TO zabapdoc_cl_adoc_pdf_page.
    DATA temp15 TYPE xsdboolean.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( unit = `pt` ).
    lo_page = lo_pdf->add_page( width  = 24
                                      height = 24 ).
    zabapdoc_cl_adoc_pdf_svg=>create(
        `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" stroke-linecap="round" ` &&
        `stroke-linejoin="round" color="#ff0000"><path d="M4 4h16v16"/></svg>` )->draw( pdf  = lo_pdf
                                                                                        page = lo_page
                                                                                        x    = 0
                                                                                        y    = 0
                                                                                        w    = 24 ).
    cl_abap_unit_assert=>assert_equals(
        exp = |q\n4 M\nq\n1 J\n1 j\n1 0 0 RG\n2 w\n4 20 m\n20 20 l\n20 4 l\nS\nQ\nQ|
        act = lo_page->content( ) ).
    " currentColor is black when nothing says a colour
    temp15 = boolc( draw( `<path d="M0 0h9" fill="none" stroke="currentColor"/>` ) CS |0 0 0 RG\n1 w\n0 100 m| ).
    cl_abap_unit_assert=>assert_true( temp15 ).
  ENDMETHOD.

  METHOD line_of_dashes.
    DATA temp16 TYPE xsdboolean.
    DATA temp17 TYPE xsdboolean.
    cl_abap_unit_assert=>assert_equals(
        exp = |q\n2 J\n8 M\n[10 4] 6 d\n0 0 0 RG\n2 w\n0 100 m\n20 100 l\nS\nQ|
        act = draw( `<g transform="scale(2)"><line x2="10" stroke="#000" stroke-dasharray="5, 2" stroke-dashoffset="3" ` &&
                    `stroke-linecap="square" stroke-miterlimit="8"/></g>` ) ).
    " no dashes: nothing but zeros, and none in a group that has them
    temp16 = boolc( draw( `<line x2="10" stroke="#000" stroke-dasharray="0,0"/>` ) CS ` d` ).
    cl_abap_unit_assert=>assert_false( temp16 ).
    temp17 = boolc( draw( `<g stroke-dasharray="4"><line x2="10" stroke="#000" stroke-dasharray="none"/></g>` ) CS ` d` ).
    cl_abap_unit_assert=>assert_false( temp17 ).
  ENDMETHOD.

  METHOD even_odd_rule.
    DATA temp18 TYPE xsdboolean.
    DATA temp19 TYPE xsdboolean.
    temp18 = boolc( draw( `<path fill-rule="evenodd" d="M0 0h9v9z"/>` ) CP |*h\nf#*| ).
    cl_abap_unit_assert=>assert_true( temp18 ).
    temp19 = boolc( draw( `<g fill-rule="evenodd"><path stroke="red" d="M0 0h9v9z"/></g>` ) CP |*h\nB#*| ).
    cl_abap_unit_assert=>assert_true( temp19 ).
    cl_abap_unit_assert=>assert_initial( skipped( ) ).
  ENDMETHOD.

  METHOD opacity_of_the_parts.
    DATA temp20 TYPE xsdboolean.
    DATA temp21 TYPE xsdboolean.
    DATA temp22 TYPE xsdboolean.
    DATA temp23 TYPE xsdboolean.
    DATA temp24 TYPE xsdboolean.
    DATA temp25 TYPE xsdboolean.
    " the outline of a filling nobody sees
    cl_abap_unit_assert=>assert_equals(
        exp = |q\n/GS0_1000 gs\n0 0 0 RG\n1 w\n0 100 m\n9 100 l\n9 91 l\n0 91 l\nh\nS\nQ|
        act = draw( `<rect width="9" height="9" style="fill:#f00;fill-opacity:0;stroke:#000;stroke-opacity:1"/>` ) ).
    " handed down it is the last one said, not the product; a group
    " counts for all in it
    temp20 = boolc( draw( `<g fill-opacity="0.5"><rect width="9" height="9" fill-opacity="0.5"/></g>` ) CS |/GS500_1000 gs| ).
    cl_abap_unit_assert=>assert_true( temp20 ).
    temp21 = boolc( draw( `<g opacity="50%"><rect width="9" height="9" opacity="0.5"/></g>` ) CS |/GS250_250 gs| ).
    cl_abap_unit_assert=>assert_true( temp21 ).
    " in the colour itself
    temp22 = boolc( draw( `<rect width="9" height="9" fill="rgba(255,0,0,.4)"/>` ) CS |/GS400_1000 gs\n1 0 0 rg| ).
    cl_abap_unit_assert=>assert_true( temp22 ).
    temp23 = boolc( draw( `<rect width="9" height="9" fill="rgb(100% 0% 0% / 40%)"/>` ) CS |/GS400_1000 gs\n1 0 0 rg| ).
    cl_abap_unit_assert=>assert_true( temp23 ).
    temp24 = boolc( draw( `<rect width="9" height="9" fill="#00FF0033"/>` ) CS |/GS200_1000 gs\n0 1 0 rg| ).
    cl_abap_unit_assert=>assert_true( temp24 ).
    cl_abap_unit_assert=>assert_initial( draw( `<rect width="9" height="9" fill="#0000"/>` ) ).
    " a text as well
    temp25 = boolc( draw( `<text y="9" opacity=".5">A</text>` ) CP |q\n/GS500_500 gs\nBT *ET\nQ| ).
    cl_abap_unit_assert=>assert_true( temp25 ).
    cl_abap_unit_assert=>assert_initial( draw( `<text y="9" opacity="0">A</text>` ) ).
  ENDMETHOD.

  METHOD colors_by_name.
    DATA temp26 TYPE xsdboolean.
    DATA temp27 TYPE xsdboolean.
    DATA temp28 TYPE xsdboolean.
    temp26 = boolc( draw( `<rect width="9" height="9" fill="Tomato"/>` ) CS |1 0.388 0.278 rg| ).
    cl_abap_unit_assert=>assert_true( temp26 ).
    temp27 = boolc( draw( `<rect width="9" height="9" fill="aliceblue"/><rect width="9" height="9" fill="yellowgreen"/>` )
CS |0.604 0.804 0.196 rg| ).
    cl_abap_unit_assert=>assert_true( temp27 ).
    cl_abap_unit_assert=>assert_initial( skipped( ) ).
    " one there is not: what is around it, and it is said
    temp28 = boolc( draw( `<g fill="red"><rect width="9" height="9" fill="reddish"/></g>` ) CS |1 0 0 rg| ).
    cl_abap_unit_assert=>assert_true( temp28 ).
    cl_abap_unit_assert=>assert_equals( exp = `reddish` act = skipped( ) ).
  ENDMETHOD.

  METHOD lengths_with_units.
    DATA lo_svg TYPE REF TO zabapdoc_cl_adoc_pdf_svg.
    " a percentage is of the picture, an inch 96 units
    cl_abap_unit_assert=>assert_equals( exp = draw( `<rect width="100" height="50" x="25.4"/>` )
                                        act = draw( `<rect width="100%" height="50%" x="6.7204mm"/>` ) ).
    cl_abap_unit_assert=>assert_equals( exp = draw( `<g font-size="20"><rect width="96" height="16" x="40" rx="4"/></g>` )
                                        act = draw( `<g font-size="20"><rect width="1in" height="12pt" x="2em" rx="4px"/></g>` ) ).
    " a page of A4 without a viewBox
    lo_svg = zabapdoc_cl_adoc_pdf_svg=>create( `<svg width="25.4mm" height="2.54cm"/>` ).
    cl_abap_unit_assert=>assert_equals( exp = `96` act = zabapdoc_cl_adoc_pdf_writer=>num( lo_svg->width( ) ) ).
    cl_abap_unit_assert=>assert_equals( exp = `96` act = zabapdoc_cl_adoc_pdf_writer=>num( lo_svg->height( ) ) ).
    " an exponent no number has: no endless loop, no overflow
    cl_abap_unit_assert=>assert_not_initial( draw( `<path d="M1e999999999 1e-999999999 L 1e400 5 l 1e40 1e39"/>` ) ).
  ENDMETHOD.

  METHOD text_in_lines.
    " a tspan for every line; the blank of the file in front of a part is
    " one of the text, the one in front of a line is not
    cl_abap_unit_assert=>assert_equals(
        exp = |BT /F1 10 Tf 5 80 Td <4F6E65> Tj ET\nBT /F1 10 Tf 5 68 Td <54776F> Tj ET\nBT /F1 10 Tf 23.89 68 Td <203321> Tj ET|
        act = draw( |<text x="5" y="20" font-size="10">\n<tspan>One</tspan>\n<tspan x="5" dy="1.2em">Two</tspan>\n<tspan>3!</tspan></text>| ) ).
    " no blank where the file has none, and a way to the right
    cl_abap_unit_assert=>assert_equals(
        exp = |BT /F1 10 Tf 0 80 Td <41> Tj ET\nBT /F1 10 Tf 9.67 80 Td <42> Tj ET|
        act = draw( `<text y="20" font-size="10">A<tspan dx="3">B</tspan></text>` ) ).
    " around its middle as one, whatever its parts are
    cl_abap_unit_assert=>assert_equals(
        exp = |BT /F1 10 Tf 43.33 80 Td <41> Tj ET\nBT /F1 10 Tf 50 80 Td <42> Tj ET|
        act = draw( `<text x="50" y="20" font-size="10" text-anchor="middle">A<tspan>B</tspan></text>` ) ).
  ENDMETHOD.

  METHOD text_turned.
    " along an axis: turned to the left, it runs upwards
    cl_abap_unit_assert=>assert_equals(
        exp = `BT /F1 10 Tf 0 1 -1 0 20 40 Tm <41> Tj ET`
        act = draw( `<text transform="translate(20 60) rotate(-90)" font-size="10">A</text>` ) ).
  ENDMETHOD.

  METHOD visible_again.
    cl_abap_unit_assert=>assert_equals(
        exp = draw( `<rect width="2" height="2"/>` )
        act = draw( `<g visibility="hidden"><rect width="3" height="3"/><text>A</text>` &&
                    `<rect width="2" height="2" visibility="visible"/></g>` ) ).
    " what is not displayed is not, whatever is said inside
    cl_abap_unit_assert=>assert_initial(
        draw( `<g style="display:none"><rect width="2" height="2" style="display:inline;visibility:visible"/></g>` ) ).
  ENDMETHOD.

  METHOD page_as_it_was.
    " colours, line and font of the page are those of before
    DATA lo_pdf TYPE REF TO zabapdoc_cl_adoc_pdf.
    DATA lo_page TYPE REF TO zabapdoc_cl_adoc_pdf_page.
    DATA lo_svg TYPE REF TO zabapdoc_cl_adoc_pdf_svg.
    DATA temp29 TYPE xsdboolean.
    lo_pdf = zabapdoc_cl_adoc_pdf=>create( unit = `pt` ).
    lo_page = lo_pdf->add_page( width  = 100
                                      height = 100 ).
    lo_page->set_font( font = lo_pdf->font( `Courier` )
                       size = 7 ).
    lo_page->set_text_color( `00FF00` ).
    lo_svg = zabapdoc_cl_adoc_pdf_svg=>create( `<svg width="9" height="9"><text fill="red">A</text></svg>` ).
    lo_svg->draw( pdf  = lo_pdf
                  page = lo_page
                  x    = 0
                  y    = 0 ).
    lo_page->text( x   = 5
                   y   = 10
                   val = `B` ).
    temp29 = boolc( lo_page->content( ) CP |*\nQ\nq 0 1 0 rg BT /F1 7 Tf 5 90 Td <42> Tj ET Q| ).
    cl_abap_unit_assert=>assert_true( temp29 ).
  ENDMETHOD.

ENDCLASS.
