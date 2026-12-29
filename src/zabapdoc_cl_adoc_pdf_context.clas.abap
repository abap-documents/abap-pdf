CLASS zabapdoc_cl_adoc_pdf_context DEFINITION
  PUBLIC
  CREATE PUBLIC.

  PUBLIC SECTION.

    " abap-util - a wrapper around the SAP environment for ABAP Cloud & Standard ABAP
    " origin: https://github.com/abap-util/technical-api
    " license: MIT.

    CONSTANTS:
      BEGIN OF cs_ui5_msg_type,
        e TYPE string VALUE `Error` ##NO_TEXT,
        s TYPE string VALUE `Success` ##NO_TEXT,
        w TYPE string VALUE `Warning` ##NO_TEXT,
        i TYPE string VALUE `Information` ##NO_TEXT,
      END OF cs_ui5_msg_type.

    " Environment-abstracted character/format constants. Callers must read
    " these from this class instead of referencing cl_abap_char_utilities /
    " cl_abap_format directly, so the dependency on those SAP standard classes
    " lives in exactly one place (this class' class_constructor) and can be
    " ported once for non-ABAP runtimes (e.g. transpiled JS).
    CLASS-DATA cv_char_util_newline        TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_char_util_cr_lf          TYPE c LENGTH 2 READ-ONLY.
    CLASS-DATA cv_char_util_horizontal_tab TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_char_util_charsize       TYPE i          READ-ONLY.
    CLASS-DATA cv_format_e_xml_attr             TYPE i          READ-ONLY.

    " RTTI type-kind / kind / visibility constants, so callers can branch on
    " stored type_kind/kind fields without referencing cl_abap_typedescr /
    " cl_abap_objectdescr directly.
    CLASS-DATA cv_typedescr_typekind_table   TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_dref    TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_oref    TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_struct1 TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_struct2 TYPE c LENGTH 1 READ-ONLY.

    " the three elementary kinds whose JSON form is not their ABAP form
    " (ISO date/time strings, ISO timestamps) - what a caller converting a
    " scalar between the two representations has to branch on
    CLASS-DATA cv_typedescr_typekind_date    TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_time    TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_packed  TYPE c LENGTH 1 READ-ONLY.

    " a float, which a JSON writer never quotes (it IS a double, see
    " rtti_check_wide_number)
    CLASS-DATA cv_typedescr_typekind_float   TYPE c LENGTH 1 READ-ONLY.

    " the elementary kinds a caller has to tell apart to write a value into
    " a file and to read it back (the XLSX reader and writer): text, a
    " NUMC with its leading zeros, bytes
    CLASS-DATA cv_typedescr_typekind_char    TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_num     TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_string  TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_hex     TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_typekind_xstring TYPE c LENGTH 1 READ-ONLY.

    CLASS-DATA cv_typedescr_kind_struct      TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_kind_elem        TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_typedescr_kind_ref         TYPE c LENGTH 1 READ-ONLY.
    CLASS-DATA cv_objectdescr_public         TYPE c LENGTH 1 READ-ONLY.

    "! Fills the class data with the constants of cl_abap_char_utilities,
    "! cl_abap_typedescr and the other SAP classes the methods read
    CLASS-METHODS class_constructor.

    TYPES:
      BEGIN OF ty_s_name_value,
        n TYPE string,
        v TYPE string,
      END OF ty_s_name_value.
    TYPES ty_t_name_value TYPE STANDARD TABLE OF ty_s_name_value WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_s_msg,
        text       TYPE string,
        id         TYPE string,
        no         TYPE string,
        type       TYPE string,
        v1         TYPE string,
        v2         TYPE string,
        v3         TYPE string,
        v4         TYPE string,
        timestampl TYPE timestampl,
        t_meta     TYPE ty_t_name_value,
      END OF ty_s_msg,
      ty_t_msg TYPE STANDARD TABLE OF ty_s_msg WITH DEFAULT KEY.

    TYPES:
      BEGIN OF ty_s_msg_box,
        text    TYPE string,
        type    TYPE string,
        title   TYPE string,
        details TYPE string,
        skip    TYPE abap_bool,
      END OF ty_s_msg_box.

    "! Maps a SAP message type (E, A, X, W, S, I) to the UI5 message type
    "! @parameter val    | the SAP message type, upper or lower case, blanks around it ignored
    "! @parameter result | the UI5 type: Error for E, A and X, Warning for W, Success for S, Information for I and for anything else
    CLASS-METHODS ui5_get_msg_type
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! Renders messages of any kind as type, title and text of a message box; skip if none is a message.
    "! Type and title come from the most severe message. One message is
    "! the text; several give the headline `N Messages found:` as text
    "! and an HTML list of all texts as details. A plain text counts as
    "! one message of type information. Messages without a text are
    "! dropped.
    "! @parameter val    | any data msg_get_t reads: an exception, a message structure or table, a log object, a plain text
    "! @parameter result | type error, warning, success or information, title the same capitalized; with skip = abap_true all other fields are empty
    CLASS-METHODS ui5_msg_box_format
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE ty_s_msg_box.

    "! Everything a message box can be built from that is NOT a message.
    "! ui5_msg_box_format( ) is asked first and answers `skip` when nothing
    "! it was handed is a message - this is what runs then, so that a box
    "! the caller asked for always has something to show: a character value
    "! (its own text, markup moved into the details), a number, a table, a
    "! nested structure or tree, an object, a data reference. `text` gets a
    "! one-line headline, `details` the data itself rendered as HTML.
    "! Complex data that is initial answers `skip` - a call over an empty
    "! table stays as silent as it is over an empty message table.
    "! A character value never answers skip, not even an empty one - text
    "! is then empty. type and title are left to the caller.
    "! @parameter val    | any data: a text, a number, a structure, a table, an object or a data reference
    "! @parameter result | text and details filled, type and title always empty; skip = abap_true when there is nothing to show
    CLASS-METHODS ui5_data_box_format
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE ty_s_msg_box.

    "! Reads the messages out of any data (exception, BAPIRET, SYMSG, BAL, T100, tables of them) as one table.
    "! A plain text becomes one message with that text and no type. A
    "! filled structure always gives one row, also when it has no message
    "! component - its text is then empty. A table of structures without
    "! any message component gives no row at all: its rows are data, not
    "! messages, and none of them is read. A message with class and
    "! number but no text gets its text from the message class.
    "! @parameter val    | an exception, a message structure (BAPIRET2, SYMSG, ...), a table of them, a log object or a plain text
    "! @parameter val2   | fallback, read only when val gives no message - e.g. a default text
    "! @parameter result | one row per message; empty for initial data, numbers, data references, object references that are not bound and a table whose rows have no message component
    CLASS-METHODS msg_get_t
      IMPORTING
        !val          TYPE any
        !val2         TYPE any OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_t_msg.

    "! Is the data object behind the reference a STANDARD table - false for
    "! a sorted or hashed table, for anything that is no table, and for a
    "! reference RTTI cannot describe.
    "! Never raises.
    "! @parameter val    | the data reference; an unbound one answers abap_false
    "! @parameter result | abap_true only for a standard table; abap_false in every other case
    CLASS-METHODS rtti_check_table_standard
      IMPORTING
        val           TYPE REF TO data
      RETURNING
        VALUE(result) TYPE abap_bool.

    " one component of a flat structure, with the one fact a JSON writer
    " decides by: json_kind is B for a boolean (abap_bool and its DDIC
    " twins, by type name - as ajson tells them apart), N for a number
    " (every numeric kind but a wide one), P for a WIDE number - one that
    " can carry more digits than a double keeps (rtti_check_wide_number) -
    " which ajson writes as a number like N, and a writer whose reader
    " parses into doubles quotes when its text needs the digits, S for a
    " string (character, numeric text, string
    " and binary - all of which |{ }| renders as ajson does), D for a date
    " and T for a time (which ajson writes as ISO text, YYYY-MM-DD and
    " HH:MM:SS, and empty when initial), U for a packed field TYPED
    " timestamp and L for one typed timestampl (by type name as well -
    " ajson writes both as an ISO instant in UTC, time_get_iso_by_stamp
    " and time_get_iso_by_stampl), and empty for a kind no such writer
    " should take on - utclong and an enumeration
    TYPES:
      BEGIN OF ty_s_flat_comp,
        name      TYPE string,
        json_kind TYPE c LENGTH 1,
      END OF ty_s_flat_comp.
    TYPES ty_t_flat_comp TYPE STANDARD TABLE OF ty_s_flat_comp WITH DEFAULT KEY.

    "! The components of the FLAT structure behind a data reference - the
    "! structure itself, or the line of the table it points to -
    "! each with its json_kind (see the type). The components of an include
    "! are listed in its place, under the names the structure addresses
    "! them by (a RENAMING WITH SUFFIX applied, an include of an include
    "! resolved): the included view of the structure, which is what ajson
    "! walks. A table of any kind is asked for its row type - standard,
    "! sorted or hashed; the answer does not say which (see
    "! rtti_check_table_standard). Empty when the reference points to
    "! anything else (a scalar, a table of scalars), when any component - an
    "! included one too - is no elementary one (a nested structure, a
    "! table, a reference), or when a component has no json_kind - so a
    "! caller that gets rows can write every cell of every row as a scalar,
    "! and one that gets none takes the general road.
    "! Never raises.
    "! @parameter val    | a data reference to a structure or to a table of structures of any table kind; an unbound one gives an empty result
    "! @parameter result | one row per component in the order of the structure: its name and its json_kind - B, N, P, S, D, T, U or L
    CLASS-METHODS rtti_get_flat_components
      IMPORTING
        val           TYPE REF TO data
      RETURNING
        VALUE(result) TYPE ty_t_flat_comp.

    "! Components of a structure with its includes resolved - the included
    "! view of the structure (cl_abap_structdescr->get_included_view), which
    "! is what rtti_get_flat_components and ajson read: every component
    "! under the name the structure addresses it by, the RENAMING suffix of
    "! an include added, an include of an include resolved.
    "! Raises when the type is no structure.
    "! @parameter type   | the description of a structure - of the include (the type of a component whose as_include is abap_true) or of the structure that has includes
    "! @parameter result | one row per component, name and type; no row is an include (as_include and suffix are initial)
    CLASS-METHODS rtti_get_t_attri_by_include
      IMPORTING
        !type         TYPE REF TO cl_abap_datadescr
      RETURNING
        VALUE(result) TYPE abap_component_tab.

    "! Dereferences a reference to a data reference; initial if it is not bound
    "! @parameter val    | a data reference that points to another data reference
    "! @parameter result | the data reference val points to - a reference, not a copy of a value; initial when val is not bound
    CLASS-METHODS unassign_data
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE REF TO data.

    "! Class name of an object reference.
    "! Never raises.
    "! @parameter val    | the object reference; an unbound one gives an empty name
    "! @parameter result | the class name without the CLASS= prefix of the absolute name
    CLASS-METHODS rtti_get_classname_by_ref
      IMPORTING
        val           TYPE REF TO object
      RETURNING
        VALUE(result) TYPE string.

    "! Raises zabapdoc_cx_adoc_pdf_error with the given text
    "! @parameter v | the text of the exception; default CX_SY_SUBRC
    CLASS-METHODS x_raise
      IMPORTING
        v TYPE clike DEFAULT `CX_SY_SUBRC`.

    "! Current UTC timestamp, long form
    "! @parameter result | the current moment in UTC, as YYYYMMDDhhmmss with seven decimals
    CLASS-METHODS time_get_timestampl
      RETURNING
        VALUE(result) TYPE timestampl.

    "! The current time stamp in whole seconds, as GET TIME STAMP fills a
    "! TIMESTAMP: truncated. time_get_timestampl assigned to a TIMESTAMP
    "! field rounds instead, and can land a second in the future.
    "! @parameter result | the current moment in UTC, as YYYYMMDDhhmmss
    CLASS-METHODS time_get_timestamp
      RETURNING
        VALUE(result) TYPE timestamp.

    "! Removes leading and trailing blanks and tabs - line breaks stay
    "! @parameter val    | the text, or any value that converts to a string; a string keeps its trailing blanks until here
    "! @parameter result | val without the blanks and tabs at both ends; the ones inside stay, a line break stays too
    CLASS-METHODS c_trim
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    "! All attributes of an object, public or not, with their type descriptions.
    "! Raises for a reference that is not bound.
    "! @parameter val    | a bound object reference
    "! @parameter result | the attributes table of the class description as RTTI holds it, not filtered by visibility here
    CLASS-METHODS rtti_get_t_attri_by_oref
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE abap_attrdescr_tab.

    "! Components of a structure, a table line or a reference to one, includes resolved.
    "! Raises for a reference that is not bound, for includes nested
    "! more than 16 levels deep and for a value that is no structure and
    "! no table of structures - an elementary value, a table of them.
    "! The result is cached per type.
    "! @parameter val    | a structure, an internal table with a structured line, or a bound data reference to one of the two
    "! @parameter result | the components, each include replaced by its components with the RENAMING suffix added to the names
    CLASS-METHODS rtti_get_t_attri_by_any
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE cl_abap_structdescr=>component_table.

    " A type as a table of nodes, for a caller that reads or builds a type
    " without RTTI: the type itself is the node with parent 0, every other
    " node names the one it belongs to - a component its structure, the row
    " its table
    TYPES:
      BEGIN OF ty_s_type_node,
        "! 1, 2, 3 ... - the type itself has the first
        id       TYPE i,
        "! the structure or table the node belongs to; 0 for the type itself
        parent   TYPE i,
        "! the name of a component; empty for the type itself and a row
        name     TYPE string,
        "! S a structure, T a table, E an elementary type - and, for
        "! rtti_create_data_by_nodes, D a type of the dictionary by its name
        "! in type
        kind     TYPE string,
        "! of an elementary type its type of the language: C N D T P F I
        "! INT1 INT2 INT8 X STRING XSTRING DECFLOAT16 DECFLOAT34 UTCLONG -
        "! empty for one of another kind
        type     TYPE string,
        "! characters of C and N, bytes of P and X
        length   TYPE i,
        decimals TYPE i,
      END OF ty_s_type_node.
    TYPES ty_t_type_node TYPE STANDARD TABLE OF ty_s_type_node WITH DEFAULT KEY.

    "! A type of the dictionary - a data element, a structure, a table type
    "! - or of a class (ZCL_X=>TY_S_ROW) as nodes. The components of an
    "! include are components of the structure; a reference is left out.
    "! Empty where the system has no such data type, as a runtime without a
    "! dictionary has none.
    "! Never raises.
    "! @parameter val    | the name of the type
    "! @parameter depth  | the levels of structures and tables read below the
    "! type itself
    "! @parameter result | the nodes, the type itself first with id 1 and parent 0; empty for an empty or unknown name and for a class or an interface
    CLASS-METHODS rtti_get_t_type_node_by_name
      IMPORTING
        val           TYPE clike
        depth         TYPE i DEFAULT 4
      RETURNING
        VALUE(result) TYPE ty_t_type_node.

    "! Data of a type given as nodes, as rtti_get_t_type_node_by_name reads
    "! them or a caller builds them: a structure of its components, a table
    "! of its row, an elementary type of its type, length and decimals - a
    "! type without a length gets the default of the language, P 8 with its
    "! decimals. A structure without a component, a D the system does not
    "! know and an elementary type it cannot create are a STRING. Unbound
    "! without a node of parent 0.
    "! A component without a name or with a name used before is left out,
    "! a table without a row node is a table of strings.
    "! cx_sy_struct_creation and cx_sy_table_creation reach the caller.
    "! @parameter val    | the nodes; a kind other than S, T and D is read as elementary; DECFLOAT16 becomes a STRING, and where the system does not know them, INT1, INT2 and INT8 become I and UTCLONG a STRING
    "! @parameter result | a reference to new, initial data of the type; unbound when no node has parent 0 or that node has id 0
    CLASS-METHODS rtti_create_data_by_nodes
      IMPORTING
        val           TYPE ty_t_type_node
      RETURNING
        VALUE(result) TYPE REF TO data.

    "! Type kind of a data object (cl_abap_typedescr=>typekind_*)
    "! @parameter val    | any data object; only its type is looked at, a reference is not followed
    "! @parameter result | the type kind as cl_abap_datadescr - get_data_type_kind gives it for val
    CLASS-METHODS rtti_get_type_kind
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    "! True if the data object is character-like
    "! @parameter val    | any data object; only its type is looked at
    "! @parameter result | abap_true for the type kinds c, string, n, d and t; abap_false for every other kind
    CLASS-METHODS rtti_check_clike
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! whether a type kind is a number: i, int1, int2, int8, p, f,
    "! decfloat16, decfloat34 - the one list the number checks share. int8
    "! by its value `8`, a constant lower releases do not have. Public for
    "! a caller that holds the type kind of a component, not its value
    "! @parameter val    | the type kind, as rtti_get_type_kind or the type_kind of a type description gives it
    "! @parameter result | abap_false for every other kind - numeric text (n) and the generic decfloat kind are no numbers here
    CLASS-METHODS rtti_check_typekind_number
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.

    " ========== String Extras ==========

    "! Fills a text on the left up to a length (default pad character 0)
    "! @parameter val    | the text; one that is already len characters or longer comes back as it is, not cut
    "! @parameter len    | the length of the result in characters
    "! @parameter pad    | the fill; a blank fills with blanks, several characters are repeated and cut to the missing length
    "! @parameter result | val with the fill in front of it
    CLASS-METHODS c_pad_left
      IMPORTING
        val           TYPE clike
        len           TYPE i
        pad           TYPE c DEFAULT '0'
      RETURNING
        VALUE(result) TYPE string.

    "! Fills a text on the right up to a length
    "! @parameter val    | the text; one that is already len characters or longer comes back as it is, not cut
    "! @parameter len    | the length of the result in characters
    "! @parameter pad    | the fill, default a blank; several characters are repeated and cut to the missing length
    "! @parameter result | val with the fill behind it
    CLASS-METHODS c_pad_right
      IMPORTING
        val           TYPE clike
        len           TYPE i
        pad           TYPE c DEFAULT ' '
      RETURNING
        VALUE(result) TYPE string.

    "! Cuts a text to a maximum length and ends it with an ellipsis
    "! @parameter val      | the text; one of at most max characters comes back unchanged
    "! @parameter max      | the length of the result in characters, the ellipsis included; 0 or less gives an empty text
    "! @parameter ellipsis | put at the end of a text that was cut; left out when max is not longer than the ellipsis itself
    "! @parameter result   | never longer than max
    CLASS-METHODS c_truncate
      IMPORTING
        val           TYPE clike
        max           TYPE i
        ellipsis      TYPE string DEFAULT `...`
      RETURNING
        VALUE(result) TYPE string.

    " ========== Barcodes (GS1) ==========

    TYPES:
      "! one element string of a GS1 barcode (GS1-128, GS1 DataMatrix, GS1 QR)
      BEGIN OF ty_s_gs1,
        "! application identifier, e.g. `01`, `10`, `3103`
        ai       TYPE string,
        "! GS1 data title, e.g. `GTIN`, `BATCH/LOT`, `NET WEIGHT (kg)`
        title    TYPE string,
        "! the data field as scanned, without AI and separator
        value    TYPE string,
        "! implied decimal places of a measure or amount AI (31nn-36nn, 39nn)
        decimals TYPE i,
        "! the value as a date for the date AIs (11, 12, 13, 15, 16, 17, 4326, 7006)
        date     TYPE d,
      END OF ty_s_gs1.
    TYPES ty_t_gs1 TYPE STANDARD TABLE OF ty_s_gs1 WITH DEFAULT KEY.

    "! Splits a GS1 barcode into its element strings. Accepts the raw scanner
    "! output (optional symbology identifier such as `]C1`/`]d2`/`]Q3`,
    "! variable-length fields terminated by the group separator GS, ASCII 29)
    "! and the human-readable form `(01)09506000134352(10)ABC123`.
    "! Raises zabapdoc_cx_adoc_pdf_error for an unknown AI, a field that is too
    "! short or too long, non-digits in a numeric field, an invalid date or
    "! (check_digit = abap_true) a wrong check digit in a GS1 key (SSCC, GTIN,
    "! GLN, GSIN, GSRN, GDTI, GCN, GRAI, ITIP).
    "! Also raises for an AI without a value and, in the form with
    "! brackets, for a missing closing bracket. A date with day 00 comes
    "! back as the last day of its month.
    "! @parameter val         | the scan as received, or the form with the AIs in brackets; CR/LF and blanks around it are dropped
    "! @parameter separator   | additional group separator a scanner sends
    "! instead of GS, e.g. `|` or `~`
    "! @parameter check_digit | abap_false accepts a wrong check digit in the GS1 keys
    "! @parameter ref_date    | reference date for the century of YYMMDD dates
    "! (GS1 sliding window), default today
    "! @parameter result      | one row per element string, in the order of the barcode; empty for an empty val
    CLASS-METHODS barcode_gs1_parse
      IMPORTING
        val           TYPE clike
        separator     TYPE clike     OPTIONAL
        check_digit   TYPE abap_bool DEFAULT abap_true
        ref_date      TYPE d         OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_t_gs1.

    "! Builds a GS1 element string from AI/value pairs - the inverse of
    "! barcode_gs1_parse. A group separator is inserted after every field
    "! that is followed by another one, except for the AIs whose length every
    "! reader knows (00-04, 11-20, 31-36, 41).
    "! Raises for an unknown AI - except with human_readable = abap_true,
    "! where every AI is written as given. The values are not checked,
    "! neither their length nor their characters.
    "! @parameter t_gs1          | the elements in the order to write them; only ai and value are read
    "! @parameter separator      | separator instead of GS (ASCII 29)
    "! @parameter human_readable | abap_true: `(01)...(10)...` for the label text
    "! @parameter check_digit    | abap_true: the value of a GS1 key that ends
    "! with a check digit (SSCC, GTIN, GLN, GSIN, GSRN, GDTI, GCN, GRAI),
    "! given as its digits one short, gets the check
    "! digit; a value of the full length stays as it is
    "! @parameter result         | the element string; empty for an empty table
    CLASS-METHODS barcode_gs1_build
      IMPORTING
        t_gs1          TYPE ty_t_gs1
        separator      TYPE clike     OPTIONAL
        human_readable TYPE abap_bool DEFAULT abap_false
        check_digit    TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result)  TYPE string.

    "! The GS1 check digit (modulo 10, weights 3-1 from the right) for the
    "! digits of a GTIN-8/12/13/14, GLN, SSCC etc. without the check digit.
    "! Raises for an empty value and for one that holds anything but
    "! digits.
    "! @parameter val    | the digits without the check digit; blanks around them are dropped, the number of digits is not checked
    "! @parameter result | the check digit, one character 0 to 9
    CLASS-METHODS barcode_gs1_calc_check_digit
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! abap_true if the last digit of val is the correct GS1 check digit.
    "! Never raises: a text of fewer than two characters or with anything
    "! but digits is abap_false.
    "! @parameter val    | the whole number with its check digit at the end (GTIN, GLN, SSCC); blanks and tabs around it are ignored
    "! @parameter result | abap_false for a wrong check digit
    CLASS-METHODS check_is_gs1_check_digit
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.

    " ========== Binary tables ==========

    "! The bytes of a binary table (SOLIX, BAPICONTEN, W3MIME, TLINE holding
    "! raw bytes, ...) as one xstring - the inverse of conv_get_bintab_by_xstring.
    "! @parameter val    | the internal table with the raw bytes; every line is taken in its full width
    "! @parameter length | number of bytes to keep, default all lines in full
    "! @parameter result | all bytes in one piece; empty for an empty table
    CLASS-METHODS conv_get_xstring_by_bintab
      IMPORTING
        val           TYPE STANDARD TABLE
        length        TYPE i OPTIONAL
      RETURNING
        VALUE(result) TYPE xstring.

    "! True if the system is ABAP Cloud - decided once by whether the classic DDIC can be described.
    "! Never raises.
    "! @parameter result | abap_true on ABAP Cloud, abap_false on a system with the classic DDIC
    CLASS-METHODS check_abap_cloud
      RETURNING
        VALUE(result) TYPE abap_bool.

    " the system fields sy_get hands out, in the types SYST gives them
    TYPES:
      BEGIN OF ty_s_sy,
        datum TYPE d,
        uzeit TYPE t,
        uname TYPE c LENGTH 12,
        sysid TYPE c LENGTH 8,
        saprl TYPE c LENGTH 4,
      END OF ty_s_sy.

    " THE one place that reads a system field for its VALUE - date, time,
    " user, system id, release. Every other class asks here
    " (sy_get( )-uname), for two reasons: ABAP for Cloud Development reports
    " the old system fields on every statement that names one ("The old
    " variant of SY-DATUM should not be used ..."), so one reader is one
    " finding per field instead of one per use; and the day one of them
    " has to come from another API, it changes here and nowhere else.
    " Not meant: sy-subrc, sy-tabix and sy-index - those are the result of
    " the statement before them and have to be read where it stands
    "! Date, time, user, system id and release of the current session.
    "! Never raises.
    "! @parameter result | datum, uzeit, uname, sysid and saprl as sy has them at the call
    CLASS-METHODS sy_get
      RETURNING
        VALUE(result) TYPE ty_s_sy.

    "! Creates a UUID, 32 characters (cl_system_uuid, then GUID_CREATE).
    "! Raises when neither CL_SYSTEM_UUID nor GUID_CREATE gives a UUID.
    "! @parameter result | the UUID as 32 characters without hyphens
    CLASS-METHODS uuid_get_c32
      RETURNING
        VALUE(result) TYPE string.

    "! Decodes base64 text to binary.
    "! Never raises: where the system has no base64 class the text is
    "! decoded in plain ABAP, up to the first character that is no
    "! base64.
    "! @parameter val    | the base64 text; line breaks and blanks in it are ignored
    "! @parameter result | the decoded bytes
    CLASS-METHODS conv_decode_x_base64
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE xstring.

    "! Encodes binary as base64 text.
    "! Never raises: where the system has no base64 class the text is
    "! built in plain ABAP.
    "! @parameter val    | the bytes to encode; no bytes give an empty text
    "! @parameter result | the base64 text, filled with = to full groups of four characters
    CLASS-METHODS conv_encode_x_base64
      IMPORTING
        val           TYPE xstring
      RETURNING
        VALUE(result) TYPE string.

    "! Converts UTF-8 binary to text.
    "! Raises when the bytes are no valid UTF-8 (INVALID_UTF8) and when
    "! the system has no code page conversion class
    "! (UNSUPPORTED_CODEPAGE_API).
    "! @parameter val    | the bytes of a text in UTF-8
    "! @parameter result | the text the bytes stand for; empty for no bytes
    CLASS-METHODS conv_get_string_by_xstring
      IMPORTING
        val           TYPE xstring
      RETURNING
        VALUE(result) TYPE string.

    "! Converts text to UTF-8 binary.
    "! Raises only when neither CL_ABAP_CONV_CODEPAGE nor
    "! CL_ABAP_CONV_OUT_CE can convert on the system
    "! (UNSUPPORTED_CODEPAGE_API).
    "! @parameter val    | the text; an empty text gives no bytes
    "! @parameter result | the bytes of the text in UTF-8, without a byte order mark
    CLASS-METHODS conv_get_xstring_by_string
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE xstring.

    "! Cut an XSTRING into the lines of a binary table, as
    "! SCMS_XSTRING_TO_BINARY does - without the function module, so it
    "! runs on ABAP Cloud too. The line length comes from the table: a line
    "! of one byte field (x255, SOLIX) or a structure whose first component
    "! is one (BAPICONTEN-LINE, x1022). The last line is padded with zero
    "! bytes; xstrlen( val ) is the real length.
    "! The table is cleared first and stays empty when val is empty.
    "! @parameter val    | the bytes
    "! @parameter result | the binary table, any of the two line shapes
    CLASS-METHODS conv_get_bintab_by_xstring
      IMPORTING
        val    TYPE xstring
      EXPORTING
        result TYPE STANDARD TABLE.

    " abap_true for values that can be rendered into a text without a
    " conversion dump - the elementary types. Anything structured (struct,
    " table, reference) must be excluded before a generic `|{ val }|`.
    "! True if the value can go into a string template - character-like, byte-like or numeric.
    "! Never raises.
    "! @parameter val    | any data object; only its type is looked at, not its content
    "! @parameter result | abap_true for c, n, d, t, string, x, xstring and the numeric types; abap_false for structures, tables and references
    CLASS-METHODS rtti_check_printable
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE abap_bool.

    " The source-code position an exception was raised at, as
    " `<program> / <include> / line <n>`; empty when the runtime supplies
    " none. Wraps cx_root->get_source_position so the dependency on the SAP
    " standard exception API stays inside this class. This is what identifies
    " the failing method for exceptions that carry no text of their own -
    " a CX_SY_MOVE_CAST_ERROR only says which types did not match, the
    " position says where.
    "! Program, include and line where an exception was raised.
    "! Never raises: the result is empty for a reference that is not
    "! bound, when the runtime supplies no position and in the transpiled
    "! runtime (sy-saprl OPEN).
    "! @parameter val    | the exception; a reference that is not bound gives an empty result
    "! @parameter result | program / include / line n - the include only when it differs from the program; empty when no position is known
    CLASS-METHODS error_get_source_position
      IMPORTING
        val           TYPE REF TO cx_root
      RETURNING
        VALUE(result) TYPE string.

    " Every public, non-static, non-constant attribute of an exception that
    " has a printable value - the class-specific payload the text alone does
    " not carry (source/target type of a cast error, the offending value of a
    " conversion error, DB object of an SQL error, ...). The general cx_root
    " attributes (PREVIOUS, TEXTID, IS_RESUMABLE, KERNEL_ERRID) are skipped -
    " the caller renders them itself or they carry no information.
    "! Public attributes of an exception object as name / value rows.
    "! Lists only instance attributes with a non-initial character-like,
    "! numeric or hex value; PREVIOUS, TEXTID, IS_RESUMABLE and
    "! KERNEL_ERRID are left out. Never raises: the result is empty for a
    "! reference that is not bound and for a class that cannot be
    "! described.
    "! @parameter val    | the exception; a reference that is not bound gives an empty result
    "! @parameter result | n the attribute name, v its value as trimmed text; empty when no attribute has a value
    CLASS-METHODS error_get_attributes
      IMPORTING
        val           TYPE REF TO cx_root
      RETURNING
        VALUE(result) TYPE ty_t_name_value.

    "! The rank of a message type, the worse the higher: E, A and X 4, W 3,
    "! S 2, I 1, anything else 0
    "! @parameter val    | the message type, upper or lower case, blanks around it ignored
    "! @parameter result | the rank, 0 to 4; 0 also for an empty value
    CLASS-METHODS msg_get_type_rank
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE i.

    "! Sets one message component (id, no, type, text, v1..4, ...) by its name in a ty_s_msg message.
    "! Also maps ARBGB, TXTNR, NO, M_SEVERITY and TIME_STMP. Never
    "! raises: a TIME_STMP value that is no number leaves the timestamp
    "! empty.
    "! @parameter name   | the component name in upper case: ID, MSGID, NUMBER, MSGNO, TYPE, MSGTY, MESSAGE, TEXT, MESSAGE_V1, MSGV1, V1 and the like
    "! @parameter val    | the value of that component; a table, a structure or a reference is ignored
    "! @parameter msg    | the message built so far; it comes back with the one component set
    "! @parameter result | msg with the component set; msg unchanged for a name that is no message component
    CLASS-METHODS msg_map
      IMPORTING
        name          TYPE clike
        val           TYPE data
        msg           TYPE ty_s_msg
      RETURNING
        VALUE(result) TYPE ty_s_msg.

    "! DEFLATE (RFC 1951) of bytes, without any header - what CL_ABAP_GZIP
    "! writes. The class is released on ABAP Cloud and there on every
    "! release down to 7.02.
    "! Raises when CL_ABAP_GZIP is missing or fails.
    "! @parameter val    | the bytes to compress
    "! @parameter result | the raw DEFLATE data, without header and checksum - for a zlib stream see zlib_compress
    CLASS-METHODS gzip_compress
      IMPORTING
        val           TYPE xstring
      RETURNING
        VALUE(result) TYPE xstring.

    "! The bytes of a DEFLATE stream (RFC 1951, no header).
    "! Raises when CL_ABAP_GZIP is missing or cannot decompress the
    "! bytes.
    "! @parameter val    | raw DEFLATE data without header and checksum - for a zlib stream see zlib_decompress
    "! @parameter result | the decompressed bytes
    CLASS-METHODS gzip_decompress
      IMPORTING
        val           TYPE xstring
      RETURNING
        VALUE(result) TYPE xstring.

    "! A zlib stream (RFC 1950): the two header bytes 78 9C, the DEFLATE
    "! data and the Adler-32 of the input. This is what a PDF stream with
    "! the filter FlateDecode and the IDAT chunks of a PNG hold.
    "! Raises when CL_ABAP_GZIP is missing or fails, as gzip_compress
    "! does.
    "! @parameter val    | the bytes to compress
    "! @parameter result | the zlib stream
    CLASS-METHODS zlib_compress
      IMPORTING
        val           TYPE xstring
      RETURNING
        VALUE(result) TYPE xstring.

    "! The bytes of a zlib stream (RFC 1950). The checksum at its end is
    "! not verified.
    "! Raises for fewer than 6 bytes, for a header that is no zlib header
    "! and for DEFLATE data that cannot be decompressed. A preset
    "! dictionary id in the header is skipped, the dictionary itself is
    "! not used.
    "! @parameter val    | the whole stream: the two header bytes, the DEFLATE data and the four bytes of the checksum
    "! @parameter result | the decompressed bytes; empty when the stream holds no data between header and checksum
    CLASS-METHODS zlib_decompress
      IMPORTING
        val           TYPE xstring
      RETURNING
        VALUE(result) TYPE xstring.

    "! Adler-32 of bytes, as four bytes in network byte order - the
    "! checksum that ends a zlib stream. Plain ABAP.
    "! Never raises.
    "! @parameter val    | the bytes; may be empty
    "! @parameter result | four bytes; 00000001 for no bytes
    CLASS-METHODS hash_adler32
      IMPORTING
        val           TYPE xstring
      RETURNING
        VALUE(result) TYPE xstring.

    TYPES ty_t_codepoint TYPE STANDARD TABLE OF i WITH DEFAULT KEY.

    "! The Unicode code points of a text, one row per character. A
    "! character outside the Basic Multilingual Plane, which a string
    "! holds as two UTF-16 code units, is one row.
    "! Raises when the system has neither of the two classes that convert
    "! a text to UTF-8.
    "! @parameter val    | the text
    "! @parameter result | the code points as numbers (`A` is 65), in the order of the characters; empty for an empty text
    CLASS-METHODS c_get_codepoints
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE ty_t_codepoint.

    "! Escapes a text for HTML.
    "! Escapes the ampersand, both angle brackets, the double quote and
    "! the single quote - as the entities amp, lt, gt and quot and the
    "! character reference #39. Never raises.
    "! @parameter val    | the text
    "! @parameter result | the text with the five characters escaped; a line break and every other character stay as they are
    CLASS-METHODS c_escape_html
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! Escape a text for an XML attribute value: `&`, `<`, `>`, `"` as
    "! entities, LF, CR and TAB as character references (attribute-value
    "! normalization would turn them into blanks), and the control
    "! characters XML 1.0 forbids outright dropped. Degrades when the
    "! codepage API is missing - see the method.
    "! The two non-characters U+FFFE and U+FFFF are dropped as well.
    "! Never raises: on a system without a codepage API the forbidden
    "! characters are not dropped, everything else is escaped all the
    "! same.
    "! @parameter val    | the text
    "! @parameter result | the escaped value, without quotes around it; the apostrophe stays as it is
    CLASS-METHODS c_escape_xml
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! Rounds a number to a number of decimals (half up by default).
    "! Never raises. UP rounds away from zero and DOWN toward zero;
    "! HALF_UP and HALF_DOWN decide the tie by the absolute value, so
    "! -2.5 gives -3 and -2.
    "! @parameter val      | the number to round
    "! @parameter decimals | the decimals to keep; 0 and any negative value round to a whole number
    "! @parameter mode     | one of HALF_UP, HALF_DOWN, HALF_EVEN, UP, DOWN, CEILING, FLOOR, upper or lower case; any other name rounds half up
    "! @parameter result   | the rounded number; 0 without a sign when it rounds to zero
    CLASS-METHODS num_round
      IMPORTING
        val           TYPE decfloat34
        decimals      TYPE i DEFAULT 0
        mode          TYPE clike DEFAULT `HALF_UP`
      RETURNING
        VALUE(result) TYPE decfloat34.

    "! Number of decimals of a currency.
    "! Never raises: 2 for a currency without an entry and for an empty
    "! key. The answer of currency_get_decimals - where the table cannot
    "! be read, the decimals of its built-in ISO 4217 list.
    "! @parameter val    | the currency key, upper or lower case
    "! @parameter result | the decimals of TCURX, of I_Currency on ABAP Cloud; 2 when the currency has no entry
    CLASS-METHODS cur_get_decimals
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE i.

    "! Converts an amount from the internal two-decimal form to the decimals of its currency.
    "! Never raises: a currency the system does not list counts as two
    "! decimals and leaves the amount unchanged.
    "! @parameter val      | the amount as the database keeps it, with two decimals
    "! @parameter currency | the currency key; read for its decimals only when decimals is negative; empty counts as two decimals
    "! @parameter decimals | the decimals of the currency when the caller knows them; negative (default -1) reads them with cur_get_decimals
    "! @parameter result   | val times 10 to the power of (2 - decimals); val unchanged for a currency with two decimals
    CLASS-METHODS cur_amount_to_external
      IMPORTING
        val           TYPE decfloat34
        currency      TYPE clike OPTIONAL
        decimals      TYPE i DEFAULT -1
      RETURNING
        VALUE(result) TYPE decfloat34.

    "! A value as the current user reads it: a date or a time in the
    "! user's format (DATE = USER, TIME = USER), a number with the user's
    "! separators (NUMBER = USER). With a currency the value is an amount
    "! as the database keeps it (two decimals, cur_amount_to_external) and
    "! is shown with the currency's decimals; with a unit a quantity is
    "! shown with the unit's decimals, or without the zeros at its end
    "! when the unit is not known. decimals overrides both. A text, or a
    "! number of a type that is no number, comes back as it is, and so
    "! does a number of more than 31 digits with its decimals.
    "! Never raises. With a currency or a unit it reads their decimals
    "! from the database (TCURX, else I_CURRENCY; T006, or
    "! I_UNITOFMEASURE on ABAP Cloud).
    "! @parameter val      | a date, a time, a number or a text holding a number; an initial date, an empty text or a text of blanks gives an empty result
    "! @parameter currency | the currency key, upper or lower case; a currency the system does not list counts as two decimals
    "! @parameter unit     | the unit of measure, upper or lower case; only used when no currency is given
    "! @parameter decimals | the decimals to show, at most 14; negative (default -1): by the currency, by the unit, else as the value has
    "! @parameter result   | the text; empty for an initial date, for an empty text and for a text of blanks
    CLASS-METHODS conv_get_text_by_user
      IMPORTING
        val           TYPE any
        currency      TYPE clike OPTIONAL
        unit          TYPE clike OPTIONAL
        decimals      TYPE i DEFAULT -1
      RETURNING
        VALUE(result) TYPE string.

    "! Hash of a text as hex (SHA-256 by default).
    "! Raises HASH_CALCULATION_FAILED for an algorithm the class does not
    "! know and where the class is missing.
    "! @parameter val       | the text, hashed as characters (CALCULATE_HASH_FOR_CHAR) - for the hash of bytes see hash_calculate_raw
    "! @parameter algorithm | the name as CL_ABAP_MESSAGE_DIGEST knows it - MD5, SHA1, SHA256, ... - upper or lower case
    "! @parameter result    | the hash in hex digits
    CLASS-METHODS hash_calculate
      IMPORTING
        val           TYPE clike
        algorithm     TYPE clike DEFAULT `SHA256`
      RETURNING
        VALUE(result) TYPE string.

    "! The hash of bytes, as bytes - MD5, SHA1, SHA256, ... as
    "! CL_ABAP_MESSAGE_DIGEST knows them; raises HASH_CALCULATION_FAILED.
    "! It raises for an algorithm the class does not know and where the
    "! class is missing.
    "! @parameter val       | the bytes to hash
    "! @parameter algorithm | the name as CL_ABAP_MESSAGE_DIGEST knows it, upper or lower case
    "! @parameter result    | the digest as bytes: 16 for MD5, 20 for SHA1, 32 for SHA256
    CLASS-METHODS hash_calculate_raw
      IMPORTING
        val           TYPE xstring
        algorithm     TYPE clike DEFAULT `SHA256`
      RETURNING
        VALUE(result) TYPE xstring.

    " abap_true when the class exists AND implements the interface. The
    " question to ask before a CREATE OBJECT ... TYPE (name) whose name came
    " from outside (a URL parameter, a hash route, a typed-in class name):
    " answered from the class descriptor, which loads and instantiates
    " nothing, so a class that is no app is refused before its class pool
    " is ever touched. The descriptor's list carries the interfaces a
    " superclass implements as well, so an app that inherits its
    " z2ui5_if_app passes. abap_false for a name that is not a class at all
    " (an interface, a data type, nothing)
    "! True if the class implements the interface.
    "! Never raises: abap_false for a name that is not a class - an
    "! interface, a data type, nothing - and for a class that cannot be
    "! loaded; rtti_get_class_load_error says why. Loads and instantiates
    "! nothing; the answer is cached per class and interface.
    "! @parameter class  | the name of the class, upper or lower case
    "! @parameter intf   | the name of the interface, upper or lower case
    "! @parameter result | abap_true also for an interface a superclass implements; abap_false for a name that is no class or a class that cannot be loaded
    CLASS-METHODS rtti_check_class_impl_intf
      IMPORTING
        class         TYPE clike
        intf          TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.

    " why a class cannot be described - the exception describe_by_name
    " raised for a class that exists but cannot be loaded (a syntax error in
    " it, a missing dependency); unbound when the class describes fine or
    " does not exist at all. The follow-up question to a "no" of
    " rtti_check_class_impl_intf, so a caller can say "broken" instead of
    " "does not exist". Not cached: it is asked once, after a failure
    "! The exception that loading a class raises; initial if it loads or does not exist.
    "! Never raises: the exception is returned, not raised.
    "! @parameter class  | the name of the class, upper or lower case
    "! @parameter result | the exception caught while the class was described; unbound when it describes fine or no type of that name exists
    CLASS-METHODS rtti_get_class_load_error
      IMPORTING
        class         TYPE clike
      RETURNING
        VALUE(result) TYPE REF TO cx_root.

    " the name of the class or interface an UNBOUND object reference
    " variable is typed with, upper case: `DATA li TYPE REF TO zif_any.`
    " answers `ZIF_ANY`. The way to hand an object name to a dynamic lookup
    " without spelling it as a string literal - the declaration is a
    " reference the compiler, abaplint and a namespace rename (`abaplint
    " --rename`) all see and rewrite, a literal is none of the three. Pass
    " the variable unbound: the transpiled runtime describes a bound one by
    " the class of the object it points to
    "! Name of the type a reference variable is typed with.
    "! Raises when val is not a reference variable.
    "! @parameter val    | a reference variable, passed unbound - typed with a class, an interface or a data type (DATA li TYPE REF TO zif_any)
    "! @parameter result | the relative name of the referenced type in upper case, e.g. ZIF_ANY
    CLASS-METHODS rtti_get_ref_type_name
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    "! A UTC time stamp as an ISO 8601 instant, `YYYY-MM-DDTHH:MM:SSZ` -
    "! `0000-00-00T00:00:00Z` for an initial one and for one that is no
    "! valid point in time. Statement for statement what
    "! ajson's lcl_abap_to_json=>format_timestamp (zabaputil_cl_util_ajs)
    "! does, because a caller writes it into a document next to what ajson
    "! wrote (abap2UI5's z2ui5_cl_ui5_srv_model=>json_row): the two must not differ in a
    "! single character, whatever the platform makes of an odd value.
    "! Never raises: the return code of the conversion is not checked.
    "! @parameter val    | the UTC time stamp in whole seconds, YYYYMMDDhhmmss
    "! @parameter result | always 20 characters, e.g. 2026-11-23T14:05:09Z
    CLASS-METHODS time_get_iso_by_stamp
      IMPORTING
        val           TYPE timestamp
      RETURNING
        VALUE(result) TYPE string.

    "! The same for a long time stamp, with its fraction -
    "! `YYYY-MM-DDTHH:MM:SS.fZ`, the trailing zeros of the fraction dropped
    "! and a single 0 left of an empty one (format_timestampl of ajson).
    "! Never raises: the return code of the conversion is not checked.
    "! @parameter val    | the UTC time stamp with its seven decimals, e.g. of time_get_timestampl
    "! @parameter result | e.g. 2026-11-23T14:05:09.1234567Z, 2026-11-23T14:05:09.0Z without a fraction, 0000-00-00T00:00:00.0Z for an initial one
    CLASS-METHODS time_get_iso_by_stampl
      IMPORTING
        val           TYPE timestampl
      RETURNING
        VALUE(result) TYPE string.

    "! The decimals of a currency: TCURX on premise, I_Currency on ABAP
    "! Cloud - 2 for one the system does not list (SAP's rule: a currency
    "! without an entry has two).
    "! Never raises. Where the table cannot be read the decimals come
    "! from a built-in ISO 4217 list: 0 for JPY, KRW and the like, 3 for
    "! BHD, KWD and the like, else 2.
    "! @parameter currency | the currency key, upper or lower case; an empty key gives 2
    "! @parameter result   | the decimals; 2 when the currency has no entry
    CLASS-METHODS currency_get_decimals
      IMPORTING
        currency      TYPE clike
      RETURNING
        VALUE(result) TYPE i.

    "! The decimals a unit of measure is shown with: T006-DECAN on premise,
    "! I_UnitOfMeasure on ABAP Cloud - -1 for a unit the system does not
    "! list, or that cannot be read.
    "! Never raises.
    "! @parameter unit   | the internal unit key, upper or lower case; an empty key gives -1
    "! @parameter result | the decimals for display; -1 when the unit is not known
    CLASS-METHODS unit_get_decimals
      IMPORTING
        unit          TYPE clike
      RETURNING
        VALUE(result) TYPE i.

  PROTECTED SECTION.

    " Whether an elementary type can carry more significant digits than the
    " 15 a double keeps - a packed number longer than 8 bytes (more than 15
    " digits: TZNTSTMPL, DEC 21), an int8 and both decfloats. A JSON reader
    " that parses numbers into doubles (every browser) rounds such a value;
    " a JSON writer quotes it when its text needs the digits. A float is no
    " wide number - it IS a double - and a timestamp is not asked: it
    " travels as ISO text (json_kind U / L)
    CLASS-METHODS rtti_check_wide_number
      IMPORTING
        val           TYPE REF TO cl_abap_datadescr
      RETURNING
        VALUE(result) TYPE abap_bool.

    " the one call of cl_abap_typedescr=>describe_by_data_ref: the
    " description of the data object behind a data reference, unbound for a
    " reference that is not bound. REFERENCE_IS_INITIAL is a classic
    " exception - a functional call ends in a runtime error no CATCH
    " reaches - so the call is written with EXCEPTIONS, and written once:
    " every method that describes a reference asks here and decides itself
    " what an unbound answer means (an empty result, or its own exception)
    CLASS-METHODS rtti_describe_by_data_ref
      IMPORTING
        val           TYPE REF TO data
      RETURNING
        VALUE(result) TYPE REF TO cl_abap_typedescr.

    CLASS-METHODS msg_get_internal
      IMPORTING
        val           TYPE any
        " the RAP-shape check of a structure is a property of its TYPE - a
        " table decides it once for its rows (msg_get_internal_tab) and hands
        " the answer down, instead of asking for every row
        iv_check_rap  TYPE abap_bool DEFAULT abap_true
      RETURNING
        VALUE(result) TYPE ty_t_msg.

    CLASS-METHODS msg_get_by_oref
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE ty_t_msg.

    CLASS-METHODS check_is_rap_struct
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE abap_bool.

    CLASS-METHODS msg_get_rap
      IMPORTING
        val           TYPE any
        entity_name   TYPE string OPTIONAL
      RETURNING
        VALUE(result) TYPE ty_t_msg.

    CLASS-METHODS msg_get_rap_row
      IMPORTING
        val         TYPE any
        entity_name TYPE string OPTIONAL
      EXPORTING
        messages    TYPE ty_t_msg
        is_row      TYPE abap_bool.

    CLASS-METHODS msg_get_rap_element
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS msg_get_rap_state_area
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS msg_get_rap_action
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS msg_get_rap_pid
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS msg_get_rap_cid
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS msg_get_rap_tky
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS msg_get_rap_flatten
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS get_comp_str
      IMPORTING
        val           TYPE any
        comp          TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS scan_flag_prefix
      IMPORTING
        val           TYPE any
        prefix        TYPE clike
      RETURNING
        VALUE(result) TYPE string_table.

    CLASS-METHODS msg_get_rap_meta
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE ty_t_name_value.

    CLASS-METHODS msg_get_rap_fail_text
      IMPORTING
        cause         TYPE i
      RETURNING
        VALUE(result) TYPE string.

    " The base value of an IF_ABAP_BEHV=>T_FAIL_CAUSE value, from its name;
    " -1 for a name this release does not know.
    CLASS-METHODS msg_get_rap_cause_value
      IMPORTING
        name          TYPE clike
      RETURNING
        VALUE(result) TYPE i.

    " What a rendered box stays inside. A data dump is a diagnostic, not a
    " report: a message box that carries 10.000 rows or follows a reference
    " graph until it runs out of stack helps nobody, and the roundtrip pays
    " for every character of it. Both limits are announced in the output
    " rather than applied silently.
    CONSTANTS cv_data_max_rows  TYPE i VALUE 100.
    CONSTANTS cv_data_max_depth TYPE i VALUE 5.
    " the headline is one line of a message box - what does not fit there is
    " in the details anyway
    CONSTANTS cv_data_max_text  TYPE i VALUE 200.

    "! Render any value into the HTML fragment the box details show. Depth
    "! is the recursion level, checked against cv_data_max_depth.
    CLASS-METHODS data_render
      IMPORTING
        val           TYPE any
        depth         TYPE i
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS data_render_tab
      IMPORTING
        val           TYPE any
        depth         TYPE i
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS data_render_struc
      IMPORTING
        val           TYPE any
        depth         TYPE i
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS data_render_oref
      IMPORTING
        val           TYPE any
        depth         TYPE i
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS data_render_dref
      IMPORTING
        val           TYPE any
        depth         TYPE i
      RETURNING
        VALUE(result) TYPE string.

    "! One named value as a list item - the shape a component of a
    "! structure and an attribute of an object both take.
    CLASS-METHODS data_render_item
      IMPORTING
        name          TYPE clike
        val           TYPE any
        depth         TYPE i
      RETURNING
        VALUE(result) TYPE string.

    "! The one line the box shows without the details being opened.
    CLASS-METHODS data_get_headline
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    "! Any elementary value as its text, and never an exception.
    CLASS-METHODS data_get_string
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE string.

    "! The text of an exception object, empty for every other object.
    CLASS-METHODS data_get_exc_text
      IMPORTING
        val           TYPE REF TO object
      RETURNING
        VALUE(result) TYPE string.

    CLASS-METHODS html_get_list
      IMPORTING
        items         TYPE string_table
        ordered       TYPE abap_bool DEFAULT abap_false
      RETURNING
        VALUE(result) TYPE string.

    "! Does this text carry HTML markup?
    CLASS-METHODS html_check
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! HTML as the plain text behind it, capped at cv_data_max_text.
    CLASS-METHODS html_get_plain
      IMPORTING
        val           TYPE clike
      RETURNING
        VALUE(result) TYPE string.

  PRIVATE SECTION.

    CLASS-METHODS conv_decode_x_base64_abap
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE xstring.

    CLASS-METHODS conv_encode_x_base64_abap
      IMPORTING
        val           TYPE xstring
      RETURNING
        VALUE(result) TYPE string.

    " a type and what it is made of as nodes, behind the nodes there are
    CLASS-METHODS rtti_type_node_add
      IMPORTING
        type   TYPE REF TO cl_abap_datadescr
        parent TYPE i
        name   TYPE string
        depth  TYPE i
      CHANGING
        result TYPE ty_t_type_node.

    " the components of a structure as nodes of the parent - those of an
    " include too
    CLASS-METHODS rtti_type_node_comps
      IMPORTING
        type   TYPE REF TO cl_abap_structdescr
        parent TYPE i
        depth  TYPE i
      CHANGING
        result TYPE ty_t_type_node.

    " the run time type of a node and of the nodes below it
    CLASS-METHODS rtti_type_node_descr
      IMPORTING
        val           TYPE ty_t_type_node
        id            TYPE i
      RETURNING
        VALUE(result) TYPE REF TO cl_abap_datadescr.

    " barcode_gs1_*: one row per application identifier (or per three-digit
    " prefix of the four-digit measure/amount AIs)
    TYPES:
      BEGIN OF ty_s_gs1_rule,
        prefix   TYPE string,
        ai_len   TYPE i,
        " fixed length of the data field, or its maximum when var = abap_true
        len      TYPE i,
        var      TYPE abap_bool,
        numeric  TYPE abap_bool,
        title    TYPE string,
        is_date  TYPE abap_bool,
        " the fourth AI digit is the number of implied decimal places
        decimals TYPE abap_bool,
        " the data field is a GS1 key ending with a check digit
        check    TYPE abap_bool,
        " length of that key where more data follows it, else 0
        key_len  TYPE i,
        " shortest data field of an AI with var = abap_true, 0 = one character
        min      TYPE i,
      END OF ty_s_gs1_rule.
    TYPES ty_t_gs1_rule TYPE STANDARD TABLE OF ty_s_gs1_rule WITH DEFAULT KEY.

    CLASS-DATA gt_gs1_rule TYPE ty_t_gs1_rule.

    CLASS-METHODS barcode_gs1_get_rules
      RETURNING
        VALUE(result) TYPE ty_t_gs1_rule.

    " the rule of the AI val starts with, initial if there is none
    CLASS-METHODS barcode_gs1_find_rule
      IMPORTING
        val           TYPE string
      RETURNING
        VALUE(result) TYPE ty_s_gs1_rule.

    CLASS-METHODS barcode_gs1_get_element
      IMPORTING
        rule          TYPE ty_s_gs1_rule
        ai            TYPE string
        value         TYPE string
        check_digit   TYPE abap_bool
        ref_date      TYPE d
      RETURNING
        VALUE(result) TYPE ty_s_gs1.

    " YYMMDD to a date: century by the GS1 sliding window, day 00 = last day
    CLASS-METHODS barcode_gs1_get_date
      IMPORTING
        val           TYPE string
        ref_date      TYPE d
      RETURNING
        VALUE(result) TYPE d.

    " rtti_check_class_impl_intf, cached per class and interface the way
    " the existence check is: it is asked on every app start, and each
    " answer was TWO describes of the same class (the existence check and
    " its own) - one describe now, and none on the next start of the same
    " app in this roll area
    TYPES:
      BEGIN OF ty_s_class_impl_intf,
        name   TYPE string,
        intf   TYPE string,
        result TYPE abap_bool,
      END OF ty_s_class_impl_intf.
    CLASS-DATA gt_class_impl_intf TYPE HASHED TABLE OF ty_s_class_impl_intf WITH UNIQUE KEY name intf.

    " the json_kind of one elementary type (see ty_s_flat_comp)
    CLASS-METHODS rtti_get_json_kind
      IMPORTING
        val           TYPE REF TO cl_abap_datadescr
      RETURNING
        VALUE(result) TYPE ty_s_flat_comp-json_kind.

    " the character set c_escape_xml guards against, concatenated once per
    " roll area instead of once per attribute value. Lazily filled on first
    " use - a public class_constructor is the alternative and a known trap
    CLASS-DATA gv_xml_escape_specials TYPE string.
    CLASS-DATA gv_xml_escape_controls TYPE string.

    TYPES:
      BEGIN OF ty_s_attri_cache,
        absolute_name TYPE string,
        o_struct      TYPE REF TO cl_abap_structdescr,
        t_attri       TYPE cl_abap_structdescr=>component_table,
      END OF ty_s_attri_cache.

    CLASS-DATA mt_attri_cache TYPE HASHED TABLE OF ty_s_attri_cache WITH UNIQUE KEY absolute_name.

    CLASS-DATA gv_check_cloud TYPE abap_bool.
    CLASS-DATA gv_check_cloud_cached TYPE abap_bool.

    " Guards uuid_get_c32 against re-entering itself through the exception it
    " raises (zabapdoc_cx_adoc_pdf_error reads a uuid for its full report).
    CLASS-DATA gv_uuid_failed TYPE abap_bool.

    CLASS-METHODS check_msg_container
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE abap_bool.

    "! the public attributes of an object that carry a message part (TEXT,
    "! TYPE, MSGV1 ...), mapped over is_msg - see msg_map
    CLASS-METHODS msg_get_by_oref_attri
      IMPORTING
        io_obj        TYPE REF TO object
        is_msg        TYPE ty_s_msg
      RETURNING
        VALUE(result) TYPE ty_s_msg.

    "! the rows of a table. Two things are properties of the row type and
    "! decided on the first structured row: the RAP shape, and whether a row
    "! can carry a message at all (msg_check_struct) - a table whose rows
    "! cannot has no messages, and no row of it is mapped
    CLASS-METHODS msg_get_internal_tab
      IMPORTING
        it_tab        TYPE ANY TABLE
      RETURNING
        VALUE(result) TYPE ty_t_msg.

    "! the component of ty_s_msg a component name is mapped to (ID for ID,
    "! MSGID and ARBGB, V1 for MESSAGE_V1, MSGV1 and V1 ...) - empty for a
    "! name that is no message component. The one list of these names:
    "! msg_map sets by it, msg_check_struct asks it
    CLASS-METHODS msg_map_target
      IMPORTING
        name          TYPE clike
      RETURNING
        VALUE(result) TYPE string.

    "! whether a structure of this type can carry a message: it has a
    "! component msg_map maps (by name, and of a kind that is mapped - not a
    "! table, a structure or a reference) or an ITEM that holds messages
    "! (msg_get_internal). The RAP shape is asked by check_is_rap_struct
    CLASS-METHODS msg_check_struct
      IMPORTING
        val           TYPE any
      RETURNING
        VALUE(result) TYPE abap_bool.

    " the decimals of a currency by ISO 4217 - for a system whose currency
    " table cannot be read
    CLASS-METHODS currency_iso_decimals
      IMPORTING
        currency      TYPE string
      RETURNING
        VALUE(result) TYPE i.

    " codepage: the IANA name CL_ABAP_CONV_CODEPAGE takes; encoding: the
    " name or SAP code page number CL_ABAP_CONV_IN_CE takes. invalid is set
    " when a converter ran and rejected the bytes; no converter at all
    " raises UNSUPPORTED_CODEPAGE_API.
    CLASS-METHODS conv_get_string_by_xstring_cp
      IMPORTING
        val      TYPE xstring
        codepage TYPE string
        encoding TYPE string
      EXPORTING
        result   TYPE string
        invalid  TYPE abap_bool.

ENDCLASS.

CLASS zabapdoc_cl_adoc_pdf_context IMPLEMENTATION.

  METHOD class_constructor.

    cv_char_util_newline        = cl_abap_char_utilities=>newline.
    cv_char_util_cr_lf          = cl_abap_char_utilities=>cr_lf.
    cv_char_util_horizontal_tab = cl_abap_char_utilities=>horizontal_tab.
    cv_char_util_charsize       = cl_abap_char_utilities=>charsize.
    cv_format_e_xml_attr        = cl_abap_format=>e_xml_attr.

    cv_typedescr_typekind_table      = cl_abap_typedescr=>typekind_table.
    cv_typedescr_typekind_dref       = cl_abap_typedescr=>typekind_dref.
    cv_typedescr_typekind_oref       = cl_abap_typedescr=>typekind_oref.
    cv_typedescr_typekind_struct1    = cl_abap_typedescr=>typekind_struct1.
    cv_typedescr_typekind_struct2    = cl_abap_typedescr=>typekind_struct2.
    cv_typedescr_typekind_date       = cl_abap_typedescr=>typekind_date.
    cv_typedescr_typekind_time       = cl_abap_typedescr=>typekind_time.
    cv_typedescr_typekind_packed     = cl_abap_typedescr=>typekind_packed.
    cv_typedescr_typekind_float      = cl_abap_typedescr=>typekind_float.
    cv_typedescr_typekind_char       = cl_abap_typedescr=>typekind_char.
    cv_typedescr_typekind_num        = cl_abap_typedescr=>typekind_num.
    cv_typedescr_typekind_string     = cl_abap_typedescr=>typekind_string.
    cv_typedescr_typekind_hex        = cl_abap_typedescr=>typekind_hex.
    cv_typedescr_typekind_xstring    = cl_abap_typedescr=>typekind_xstring.
    cv_typedescr_kind_struct         = cl_abap_typedescr=>kind_struct.
    cv_typedescr_kind_elem           = cl_abap_typedescr=>kind_elem.
    cv_typedescr_kind_ref            = cl_abap_typedescr=>kind_ref.
    cv_objectdescr_public            = cl_abap_objectdescr=>public.

  ENDMETHOD.

  METHOD c_trim.
      DATA lv_before LIKE result.

    result = val.
    " spaces and tabs alternate at either end (`\t \tx`) - one pass of each
    " leaves the inner layer standing, so strip until nothing changes. No
    " fixed number of passes: ten left the eleventh layer of a padded value
    " standing. Every pass that changes something shortens the string, so
    " the loop ends
    DO.
      lv_before = result.
      result = shift_left( shift_right( result ) ).
      result = shift_right( val = result
                            sub = cv_char_util_horizontal_tab ).
      result = shift_left( val = result
                           sub = cv_char_util_horizontal_tab ).
      IF result = lv_before.
        EXIT.
      ENDIF.
    ENDDO.

  ENDMETHOD.

  METHOD rtti_get_classname_by_ref.

    " an unbound reference has no class - answer with an empty name instead
    " of letting the RTTI call fail. Callers ask this while rendering (error
    " context, response header), where a half-built object graph is normal
    IF val IS NOT BOUND.
      RETURN.
    ENDIF.

    result = substring_after( val = cl_abap_classdescr=>get_class_name( val )
                              sub = `\CLASS=` ).

  ENDMETHOD.

  METHOD rtti_get_type_kind.

    result = cl_abap_datadescr=>get_data_type_kind( val ).

  ENDMETHOD.

  METHOD rtti_get_t_attri_by_include.

    " the included view, not a walk of get_components( ) of its own: the
    " view is the one place that resolves an include - its suffix, the
    " include inside it - and the one rtti_get_flat_components, the
    " namespace and wide number checks and ajson read. Two resolutions of
    " the same structure are two chances to name a component differently
    DATA sdescr TYPE REF TO cl_abap_structdescr.
        DATA lx_cast TYPE REF TO cx_sy_move_cast_error.
    DATA temp1 TYPE abap_component_view_tab.
    DATA temp3 LIKE LINE OF temp1.
    DATA lr_view LIKE REF TO temp3.
      DATA temp2 TYPE abap_componentdescr.
    TRY.
        sdescr ?= type.
      CATCH cx_sy_move_cast_error INTO lx_cast.
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
          EXPORTING
            val      = |Include type '{ type->absolute_name }' is not a structure|
            previous = lx_cast.
    ENDTRY.
    temp1 = sdescr->get_included_view( ).
    LOOP AT temp1 REFERENCE INTO lr_view.
      CLEAR temp2.
      temp2-name = lr_view->name.
      temp2-type = lr_view->type.
      INSERT temp2 INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD rtti_get_t_attri_by_oref.

    DATA lo_descr TYPE REF TO cl_abap_typedescr.
    DATA temp3 TYPE REF TO cl_abap_classdescr.

    " describe_by_object_ref raises the classic exception REFERENCE_IS_INITIAL
    " for an initial reference - called functionally that is a runtime error no
    " CATCH reaches
    cl_abap_objectdescr=>describe_by_object_ref( EXPORTING  p_object_ref         = val
                                                 RECEIVING p_descr_ref           = lo_descr
                                                 EXCEPTIONS reference_is_initial = 1
                                                            OTHERS               = 2 ).
    IF sy-subrc <> 0.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
        EXPORTING
          val = `RTTI_REFERENCE_IS_INITIAL`.
    ENDIF.
    temp3 ?= lo_descr.
    result = temp3->attributes.

  ENDMETHOD.

  METHOD rtti_get_t_attri_by_any.

    DATA lo_struct        TYPE REF TO cl_abap_structdescr.
    DATA lo_type          TYPE REF TO cl_abap_typedescr.
    " declared, not CONV string( ) - see error_get_attributes
    DATA lv_absolute_name TYPE string.
            DATA temp4 TYPE REF TO cl_abap_structdescr.
            DATA temp5 TYPE REF TO cl_abap_structdescr.
            DATA temp7 TYPE REF TO cl_abap_tabledescr.
        DATA lx_cast TYPE REF TO cx_sy_move_cast_error.
    FIELD-SYMBOLS <ls_attri_cache> TYPE zabapdoc_cl_adoc_pdf_context=>ty_s_attri_cache.
      DATA temp6 TYPE zabapdoc_cl_adoc_pdf_context=>ty_s_attri_cache.

    " describe_by_data never fails for a data object, and the reference case
    " is the one branch. The fallback chain that used to sit here - a second
    " describe_by_data_ref, then describe_by_name( val ) - could rescue no
    " input: the first only re-raised what the branch above had raised, and
    " a data object is no type name
    lo_type = cl_abap_typedescr=>describe_by_data( val ).
    IF lo_type->kind = cl_abap_typedescr=>kind_ref.
      lo_type = rtti_describe_by_data_ref( val ).
      IF lo_type IS NOT BOUND.
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
          EXPORTING
            val = `RTTI_REFERENCE_IS_INITIAL`.
      ENDIF.
    ENDIF.

    " a scalar, a table of scalars and a reference to one have no
    " components: the failing cast leaves as the exception of this catalog,
    " not as CX_SY_MOVE_CAST_ERROR
    TRY.
        CASE lo_type->kind.
          WHEN cl_abap_typedescr=>kind_struct.
            temp4 ?= lo_type.
            lo_struct = temp4.
          WHEN cl_abap_typedescr=>kind_table.
            temp7 ?= lo_type.
            temp5 ?= temp7->get_table_line_type( ).
            lo_struct = temp5.
          WHEN OTHERS.
            lo_struct ?= lo_type.
        ENDCASE.
      CATCH cx_sy_move_cast_error INTO lx_cast.
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
          EXPORTING
            val      = `RTTI_GET_T_ATTRI_BY_ANY: val is no structure and no table of structures`
            previous = lx_cast.
    ENDTRY.

    " descriptor instances are singletons per type, so the identity check
    " guards against absolute names reused by other (local/anonymous) types
    lv_absolute_name = lo_struct->absolute_name.
    READ TABLE mt_attri_cache WITH KEY absolute_name = lv_absolute_name ASSIGNING <ls_attri_cache>.
    IF <ls_attri_cache> IS ASSIGNED AND <ls_attri_cache>-o_struct = lo_struct.
      result = <ls_attri_cache>-t_attri.
      RETURN.
    ENDIF.

    result = rtti_get_t_attri_by_include( lo_struct ).

    IF <ls_attri_cache> IS ASSIGNED.
      <ls_attri_cache>-o_struct = lo_struct.
      <ls_attri_cache>-t_attri  = result.
    ELSE.
      CLEAR temp6.
      temp6-absolute_name = lv_absolute_name.
      temp6-o_struct = lo_struct.
      temp6-t_attri = result.
      INSERT temp6 INTO TABLE mt_attri_cache.
    ENDIF.

  ENDMETHOD.

  METHOD time_get_timestamp.
    GET TIME STAMP FIELD result.
  ENDMETHOD.

  METHOD time_get_timestampl.
    GET TIME STAMP FIELD result.
  ENDMETHOD.

  METHOD unassign_data.

    FIELD-SYMBOLS <unassign> TYPE any.

    " IS ASSIGNED, not sy-subrc: on some runtimes ASSIGN ref->* of an
    " unbound reference leaves sy-subrc untouched, so a stale value from an
    " earlier statement decided the answer - a stale 4 read as "not
    " assigned" and a stale 0 let the initial field symbol through. The
    " symbol is declared fresh in this method and assigned exactly once, so
    " no UNASSIGN is needed before the test
    ASSIGN val->* TO <unassign>.
    IF <unassign> IS NOT ASSIGNED.
      RETURN.
    ENDIF.
    result = <unassign>.

  ENDMETHOD.

  METHOD x_raise.

    RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
      EXPORTING
        val = v.

  ENDMETHOD.

  METHOD msg_get_t.

    result = msg_get_internal( val ).
    IF result IS INITIAL AND val2 IS NOT INITIAL.
      result = msg_get_internal( val2 ).
    ENDIF.

  ENDMETHOD.

  METHOD rtti_check_clike.

    CASE rtti_get_type_kind( val ).
      " typekind_clike/_csequence are generic kinds of formal parameters and
      " can never be returned for a concrete data object - list the concrete
      " character-like kinds (c, string, n, d, t) instead
      WHEN cl_abap_datadescr=>typekind_char OR
          cl_abap_datadescr=>typekind_string OR
          cl_abap_datadescr=>typekind_num OR
          cl_abap_datadescr=>typekind_date OR
          cl_abap_datadescr=>typekind_time.
        result = abap_true.
    ENDCASE.

  ENDMETHOD.

  METHOD rtti_check_printable.
    DATA lv_type_kind TYPE string.
    DATA temp1 TYPE xsdboolean.

    IF rtti_check_clike( val ) = abap_true.
      result = abap_true.
      RETURN.
    ENDIF.

    lv_type_kind = rtti_get_type_kind( val ).
    " both byte-like kinds: an xstring renders as its hex digits exactly
    " like a fixed-length x does
    temp1 = boolc( lv_type_kind = cl_abap_datadescr=>typekind_hex
OR lv_type_kind = cl_abap_datadescr=>typekind_xstring
OR rtti_check_typekind_number( lv_type_kind ) = abap_true ).
    result = temp1.

  ENDMETHOD.

  METHOD error_get_source_position.

    " typed like the EXPORTING parameters of get_source_position (syrepid is
    " CHAR40) - they are passed by reference, so a string would not be
    " type-compatible here
    DATA lv_program TYPE c LENGTH 40.
    DATA lv_include TYPE c LENGTH 40.
    DATA lv_line    TYPE i.

    IF val IS NOT BOUND.
      RETURN.
    ENDIF.

    " open-abap - the transpiled JS runtime behind the node tests - implements
    " get_source_position by reading a field that only the RAISE statement
    " writes, and fails with a JS TypeError for every other exception (a
    " runtime-thrown one, or one built with NEW). That error is not an ABAP
    " exception, so the TRY below cannot intercept it and the caller would go
    " down instead of reporting the error it was diagnosing. sy-saprl is
    " `OPEN` on that runtime and a real release everywhere else.
    IF sy_get( )-saprl = `OPEN`.
      RETURN.
    ENDIF.

    TRY.
        val->get_source_position( IMPORTING program_name = lv_program
                                            include_name = lv_include
                                            source_line  = lv_line ).
      CATCH cx_root ##NO_HANDLER.
        " never let the diagnostic be the reason a caller fails
    ENDTRY.

    IF lv_program IS INITIAL AND lv_line IS INITIAL.
      RETURN.
    ENDIF.

    result = c_trim( lv_program ).
    " the include is the interesting part for a class (...CM001 = the method
    " that raised); repeating it when it equals the program adds nothing
    IF lv_include IS NOT INITIAL AND lv_include <> lv_program.
      result = |{ result } / { c_trim( lv_include ) }|.
    ENDIF.
    IF lv_line IS NOT INITIAL.
      result = |{ result } / line { lv_line }|.
    ENDIF.

  ENDMETHOD.

  METHOD error_get_attributes.

    " declared, NOT `DATA(lv_name) = CONV string( lr_attri->name )`: a CONV
    " that is the whole right-hand side of an assignment is "Redundant
    " conversion for type STRING" in SLIN - the assignment converts by
    " itself. The variable stays a string on purpose: the RTTI name is a
    " CHAR field whose trailing blanks have no business in the rendered name
    DATA lv_name TYPE string.

    FIELD-SYMBOLS <comp> TYPE any.
        DATA lt_attri TYPE abap_attrdescr_tab.
    DATA temp7 LIKE LINE OF lt_attri.
    DATA lr_attri LIKE REF TO temp7.
      DATA temp8 TYPE zabapdoc_cl_adoc_pdf_context=>ty_s_name_value.

    IF val IS NOT BOUND.
      RETURN.
    ENDIF.

    TRY.
        lt_attri = rtti_get_t_attri_by_oref( val ).
      CATCH cx_root.
        RETURN.
    ENDTRY.

    LOOP AT lt_attri REFERENCE INTO lr_attri      "#EC CI_SORTSEQ
         WHERE visibility  = cv_objectdescr_public
           AND is_constant = abap_false
           AND is_class    = abap_false.

      CASE lr_attri->name.
          " rendered by the caller (PREVIOUS as the next chain entry,
          " KERNEL_ERRID as its own line) or without information value
        WHEN `PREVIOUS` OR `TEXTID` OR `IS_RESUMABLE` OR `KERNEL_ERRID`.
          CONTINUE.
      ENDCASE.

      lv_name = lr_attri->name.
      " UNASSIGN + IS ASSIGNED, not sy-subrc - see unassign_data for the
      " release behaviour (#1937). INSIDE A LOOP the stale-subrc reading is
      " not just "skipped one attribute": a failed ASSIGN leaves the symbol
      " on the PREVIOUS iteration's attribute, so a stale 0 renders that
      " value under this attribute's name - a wrong value in the error dump,
      " which is the one place a reader has nothing else to go by
      UNASSIGN <comp>.
      ASSIGN val->(lv_name) TO <comp>.
      IF <comp> IS NOT ASSIGNED.
        CONTINUE.
      ENDIF.
      IF rtti_check_printable( <comp> ) = abap_false OR <comp> IS INITIAL.
        CONTINUE.
      ENDIF.

      CLEAR temp8.
      temp8-n = lv_name.
      temp8-v = c_trim( |{ <comp> }| ).
      INSERT temp8 INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD ui5_get_msg_type.

    " A (abort) and X (exit) are the two SAP message types above E - a
    " BAPIRET2 or SYMSG row of either is an error, never an information.
    " Upper-cased and trimmed as msg_get_type_rank does: a lower case `e`
    " was an information
    DATA temp9 TYPE string.
    DATA temp1 TYPE string.
    temp9 = val.
    temp1 = to_upper( c_trim( temp9 ) ).
    CASE temp1.
      WHEN `E` OR `A` OR `X`.
        result = cs_ui5_msg_type-e.
      WHEN `S`.
        result = cs_ui5_msg_type-s.
      WHEN `W`.
        result = cs_ui5_msg_type-w.
      WHEN OTHERS.
        result = cs_ui5_msg_type-i.
    ENDCASE.

  ENDMETHOD.

  METHOD rtti_get_t_type_node_by_name.

    DATA lv_name TYPE string.
    DATA lo_type TYPE REF TO cl_abap_typedescr.
    DATA lo_data TYPE REF TO cl_abap_datadescr.

    lv_name = to_upper( condense( val ) ).
    IF lv_name IS INITIAL.
      RETURN.
    ENDIF.
    " the non-functional form: an unknown name comes back as sy-subrc
    cl_abap_typedescr=>describe_by_name( EXPORTING  p_name         = lv_name
                                         RECEIVING  p_descr_ref    = lo_type
                                         EXCEPTIONS type_not_found = 1
                                                    OTHERS         = 2 ).
    IF sy-subrc <> 0 OR lo_type IS NOT BOUND.
      RETURN.
    ENDIF.
    IF    lo_type->kind <> cl_abap_typedescr=>kind_elem
        AND lo_type->kind <> cl_abap_typedescr=>kind_struct
        AND lo_type->kind <> cl_abap_typedescr=>kind_table.
      RETURN.
    ENDIF.
    lo_data ?= lo_type.
    rtti_type_node_add( EXPORTING type   = lo_data
                                  parent = 0
                                  name   = ``
                                  depth  = depth
                        CHANGING  result = result ).

  ENDMETHOD.

  METHOD rtti_type_node_add.

    DATA ls_node      TYPE ty_s_type_node.
    DATA lo_structure TYPE REF TO cl_abap_structdescr.
    DATA lo_table     TYPE REF TO cl_abap_tabledescr.
    DATA lo_element   TYPE REF TO cl_abap_elemdescr.

    CASE type->kind.

      WHEN cl_abap_typedescr=>kind_struct.
        ls_node-id     = lines( result ) + 1.
        ls_node-parent = parent.
        ls_node-name   = name.
        ls_node-kind   = `S`.
        INSERT ls_node INTO TABLE result.
        IF depth < 0.
          RETURN.
        ENDIF.
        lo_structure ?= type.
        rtti_type_node_comps( EXPORTING type   = lo_structure
                                        parent = ls_node-id
                                        depth  = depth - 1
                              CHANGING  result = result ).

      WHEN cl_abap_typedescr=>kind_table.
        ls_node-id     = lines( result ) + 1.
        ls_node-parent = parent.
        ls_node-name   = name.
        ls_node-kind   = `T`.
        INSERT ls_node INTO TABLE result.
        IF depth < 0.
          RETURN.
        ENDIF.
        lo_table ?= type.
        rtti_type_node_add( EXPORTING type   = lo_table->get_table_line_type( )
                                      parent = ls_node-id
                                      name   = ``
                                      depth  = depth - 1
                            CHANGING  result = result ).

      WHEN cl_abap_typedescr=>kind_elem.
        lo_element ?= type.
        ls_node-id       = lines( result ) + 1.
        ls_node-parent   = parent.
        ls_node-name     = name.
        ls_node-kind     = `E`.
        ls_node-decimals = lo_element->decimals.
        CASE lo_element->type_kind.
          WHEN cl_abap_typedescr=>typekind_char.
            ls_node-type   = `C`.
            ls_node-length = lo_element->output_length.
          WHEN cl_abap_typedescr=>typekind_num.
            ls_node-type   = `N`.
            ls_node-length = lo_element->output_length.
          WHEN cl_abap_typedescr=>typekind_packed.
            ls_node-type   = `P`.
            ls_node-length = lo_element->length.
          WHEN cl_abap_typedescr=>typekind_hex.
            ls_node-type   = `X`.
            ls_node-length = lo_element->length.
          WHEN cl_abap_typedescr=>typekind_date.
            ls_node-type = `D`.
          WHEN cl_abap_typedescr=>typekind_time.
            ls_node-type = `T`.
          WHEN cl_abap_typedescr=>typekind_float.
            ls_node-type = `F`.
          WHEN cl_abap_typedescr=>typekind_int.
            ls_node-type = `I`.
          WHEN cl_abap_typedescr=>typekind_int1.
            ls_node-type = `INT1`.
          WHEN cl_abap_typedescr=>typekind_int2.
            ls_node-type = `INT2`.
          WHEN cl_abap_typedescr=>typekind_string.
            ls_node-type = `STRING`.
          WHEN cl_abap_typedescr=>typekind_xstring.
            ls_node-type = `XSTRING`.
          WHEN cl_abap_typedescr=>typekind_decfloat16.
            ls_node-type = `DECFLOAT16`.
          WHEN cl_abap_typedescr=>typekind_decfloat34.
            ls_node-type = `DECFLOAT34`.
          " the kinds of INT8 and UTCLONG by their value: their constants
          " are younger than release 7.02
          WHEN '8'.
            ls_node-type = `INT8`.
          WHEN 'p'.
            ls_node-type = `UTCLONG`.
          WHEN OTHERS.
            CLEAR ls_node-type.
        ENDCASE.
        INSERT ls_node INTO TABLE result.

    ENDCASE.

  ENDMETHOD.

  METHOD rtti_type_node_comps.

    DATA lt_component TYPE cl_abap_structdescr=>component_table.
    DATA ls_component TYPE LINE OF cl_abap_structdescr=>component_table.
    DATA lo_include   TYPE REF TO cl_abap_structdescr.

    lt_component = type->get_components( ).
    LOOP AT lt_component INTO ls_component.
      IF ls_component-as_include = abap_true.
        " the components of an include are those of the structure
        lo_include ?= ls_component-type.
        rtti_type_node_comps( EXPORTING type   = lo_include
                                        parent = parent
                                        depth  = depth
                              CHANGING  result = result ).
      ELSE.
        rtti_type_node_add( EXPORTING type   = ls_component-type
                                      parent = parent
                                      name   = ls_component-name
                                      depth  = depth
                            CHANGING  result = result ).
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD rtti_create_data_by_nodes.

    DATA ls_node TYPE ty_s_type_node.
    DATA lo_type TYPE REF TO cl_abap_datadescr.

    LOOP AT val INTO ls_node WHERE parent = 0.
      EXIT.
    ENDLOOP.
    IF ls_node-id IS INITIAL.
      RETURN.
    ENDIF.
    lo_type = rtti_type_node_descr( val = val
                                    id  = ls_node-id ).
    CREATE DATA result TYPE HANDLE lo_type.

  ENDMETHOD.

  METHOD rtti_type_node_descr.

    DATA ls_node      TYPE ty_s_type_node.
    DATA ls_child     TYPE ty_s_type_node.
    DATA lt_component TYPE cl_abap_structdescr=>component_table.
    DATA ls_component TYPE LINE OF cl_abap_structdescr=>component_table.
    DATA lo_type      TYPE REF TO cl_abap_typedescr.
    DATA lv_length    TYPE i.
    DATA lv_type      TYPE string.
    " described by a variable: the one way to the type that every release
    " and the transpiled runtime have
    DATA lv_decfloat34 TYPE decfloat34.

    DATA temp10 LIKE sy-subrc.
    DATA temp11 LIKE sy-subrc.
    FIELD-SYMBOLS <temp12> LIKE LINE OF val.
    DATA temp13 LIKE sy-tabix.
          DATA temp14 TYPE string.
          DATA temp8 LIKE sy-subrc.
          DATA temp9 LIKE sy-subrc.
    temp11 = sy-subrc.
    READ TABLE val WITH KEY id = id TRANSPORTING NO FIELDS.
    temp10 = sy-subrc.
    sy-subrc = temp11.
    IF NOT temp10 = 0.
      result = cl_abap_elemdescr=>get_string( ).
      RETURN.
    ENDIF.
    temp13 = sy-tabix.
    READ TABLE val WITH KEY id = id ASSIGNING <temp12>.
    sy-tabix = temp13.
    IF sy-subrc <> 0.
      ASSERT 1 = 0.
    ENDIF.
    ls_node = <temp12>.

    CASE ls_node-kind.

      WHEN `S`.
        LOOP AT val INTO ls_child WHERE parent = ls_node-id.
          temp14 = to_upper( ls_child-name ).
          IF NOT ( ls_child-name IS INITIAL ).
            temp9 = sy-subrc.
            READ TABLE lt_component WITH KEY name = temp14 TRANSPORTING NO FIELDS.
            temp8 = sy-subrc.
            sy-subrc = temp9.
          ENDIF.
          IF ls_child-name IS INITIAL OR temp8 = 0.
            CONTINUE.
          ENDIF.
          CLEAR ls_component.
          ls_component-name = to_upper( ls_child-name ).
          ls_component-type = rtti_type_node_descr( val = val
                                                    id  = ls_child-id ).
          INSERT ls_component INTO TABLE lt_component.
        ENDLOOP.
        IF lt_component IS INITIAL.
          result = cl_abap_elemdescr=>get_string( ).
        ELSE.
          result = cl_abap_structdescr=>create( lt_component ).
        ENDIF.

      WHEN `T`.
        CLEAR ls_child.
        LOOP AT val INTO ls_child WHERE parent = ls_node-id.
          EXIT.
        ENDLOOP.
        IF ls_child-id IS NOT INITIAL.
          result = cl_abap_tabledescr=>create( rtti_type_node_descr( val = val
                                                                     id  = ls_child-id ) ).
        ELSE.
          result = cl_abap_tabledescr=>create( cl_abap_elemdescr=>get_string( ) ).
        ENDIF.

      WHEN `D`.
        lv_type = to_upper( ls_node-type ).
        cl_abap_typedescr=>describe_by_name( EXPORTING  p_name         = lv_type
                                             RECEIVING  p_descr_ref    = lo_type
                                             EXCEPTIONS type_not_found = 1
                                                        OTHERS         = 2 ).
        IF sy-subrc = 0 AND lo_type IS BOUND
            AND ( lo_type->kind = cl_abap_typedescr=>kind_elem
               OR lo_type->kind = cl_abap_typedescr=>kind_struct
               OR lo_type->kind = cl_abap_typedescr=>kind_table ).
          result ?= lo_type.
        ELSE.
          result = cl_abap_elemdescr=>get_string( ).
        ENDIF.

      WHEN OTHERS.
        lv_length = ls_node-length.
        lv_type = to_upper( ls_node-type ).
        " a length or a number of decimals the type does not have (P with 31
        " bytes, C beyond its maximum) is CX_PARAMETER_INVALID_RANGE, which
        " this method declares nowhere - a STRING then, as
        " rtti_create_data_by_nodes says of a type that cannot be created
        TRY.
            CASE lv_type.
              WHEN `C`.
                IF lv_length <= 0.
                  lv_length = 1.
                ENDIF.
                result = cl_abap_elemdescr=>get_c( lv_length ).
              WHEN `N`.
                IF lv_length <= 0.
                  lv_length = 1.
                ENDIF.
                result = cl_abap_elemdescr=>get_n( lv_length ).
              WHEN `X`.
                IF lv_length <= 0.
                  lv_length = 1.
                ENDIF.
                result = cl_abap_elemdescr=>get_x( lv_length ).
              WHEN `P`.
                IF lv_length <= 0.
                  lv_length = 8.
                ENDIF.
                result = cl_abap_elemdescr=>get_p( p_length   = lv_length
                                                   p_decimals = ls_node-decimals ).
              WHEN `D`.
                result = cl_abap_elemdescr=>get_d( ).
              WHEN `T`.
                result = cl_abap_elemdescr=>get_t( ).
              WHEN `F`.
                result = cl_abap_elemdescr=>get_f( ).
              WHEN `I`.
                result = cl_abap_elemdescr=>get_i( ).
              " the types rtti_get_t_type_node_by_name writes come back as they
              " were read - DECFLOAT34 was a STRING here, the integers an I.
              " DECFLOAT16 stays a STRING: the transpiled runtime has no
              " description of that type, and every way to one ends the run there
              WHEN `DECFLOAT34`.
                result ?= cl_abap_typedescr=>describe_by_data( lv_decfloat34 ).
              WHEN `INT1` OR `INT2` OR `INT8` OR `UTCLONG`.
                " cl_abap_elemdescr has no getter for these on every release:
                " described by their name. Where the system does not know the
                " name, the integers are an I and UTCLONG a STRING, as before
                cl_abap_typedescr=>describe_by_name( EXPORTING  p_name         = lv_type
                                                     RECEIVING  p_descr_ref    = lo_type
                                                     EXCEPTIONS type_not_found = 1
                                                                OTHERS         = 2 ).
                IF sy-subrc = 0 AND lo_type IS BOUND AND lo_type->kind = cl_abap_typedescr=>kind_elem.
                  result ?= lo_type.
                ELSEIF lv_type = `UTCLONG`.
                  result = cl_abap_elemdescr=>get_string( ).
                ELSE.
                  result = cl_abap_elemdescr=>get_i( ).
                ENDIF.
              WHEN `XSTRING`.
                result = cl_abap_elemdescr=>get_xstring( ).
              WHEN OTHERS.
                result = cl_abap_elemdescr=>get_string( ).
            ENDCASE.
          CATCH cx_root.
            result = cl_abap_elemdescr=>get_string( ).
        ENDTRY.

    ENDCASE.

  ENDMETHOD.

  METHOD rtti_describe_by_data_ref.

    " see the declaration: the one place this call is written
    cl_abap_typedescr=>describe_by_data_ref( EXPORTING  p_data_ref           = val
                                             RECEIVING  p_descr_ref          = result
                                             EXCEPTIONS reference_is_initial = 1
                                                        OTHERS               = 2 ).
    IF sy-subrc <> 0.
      CLEAR result.
    ENDIF.

  ENDMETHOD.

  METHOD rtti_check_typekind_number.

    CASE val.
      WHEN cl_abap_typedescr=>typekind_int
          OR cl_abap_typedescr=>typekind_int1
          OR cl_abap_typedescr=>typekind_int2
          OR cl_abap_typedescr=>typekind_packed
          OR cl_abap_typedescr=>typekind_float
          OR cl_abap_typedescr=>typekind_decfloat16
          OR cl_abap_typedescr=>typekind_decfloat34
          OR `8`.
        result = abap_true.
    ENDCASE.

  ENDMETHOD.

  METHOD ui5_msg_box_format.

    DATA lt_msg TYPE zabapdoc_cl_adoc_pdf_context=>ty_t_msg.
    DATA lv_lines TYPE i.
    DATA lv_type TYPE string.
    DATA lv_rank TYPE i.
    DATA temp15 LIKE LINE OF lt_msg.
    DATA lr_type LIKE REF TO temp15.
      DATA lv_type_row TYPE string.
      DATA temp16 TYPE i.
      DATA lv_rank_row LIKE temp16.
      FIELD-SYMBOLS <temp17> LIKE LINE OF lt_msg.
      DATA temp18 LIKE sy-tabix.
    DATA lt_detail_items TYPE string_table.
    DATA temp19 LIKE LINE OF lt_msg.
    DATA lr_msg LIKE REF TO temp19.
      DATA temp20 LIKE LINE OF lt_detail_items.
    lt_msg = msg_get_t( val ).

    " a structure that carries none of the message components maps to an
    " entry with no text at all - that is not a message, it is data, and it
    " used to reach the box as a popup with a blank line in it. Dropping it
    " here is what lets `skip` mean "nothing in here is a message" and lets
    " the caller fall back to ui5_data_box_format( )
    DELETE lt_msg WHERE text IS INITIAL.

    lv_lines = lines( lt_msg ).

    IF lv_lines = 0.
      result-skip = abap_true.
      RETURN.
    ENDIF.

    " the box takes its type/title from the MOST SEVERE message, also when
    " several are collapsed into one box below: a warning followed by an
    " error is an error box (it took the first message's type until
    " 2026-10, which opened [W, E] as a warning). Error over warning over
    " success and information, which rank the same - the first of them wins
    lv_type = ``.
    lv_rank = -1.
    LOOP AT lt_msg REFERENCE INTO lr_type.
      lv_type_row = ui5_get_msg_type( lr_type->type ).
      IF lv_type_row = cs_ui5_msg_type-e.
        temp16 = 2.
      ELSEIF lv_type_row = cs_ui5_msg_type-w.
        temp16 = 1.
      ELSE.
        temp16 = 0.
      ENDIF.
      lv_rank_row = temp16.
      IF lv_rank_row > lv_rank.
        lv_rank = lv_rank_row.
        lv_type = lv_type_row.
      ENDIF.
    ENDLOOP.
    result-title = lv_type.
    result-type  = to_lower( lv_type ).

    IF lv_lines = 1.
      temp18 = sy-tabix.
      READ TABLE lt_msg INDEX 1 ASSIGNING <temp17>.
      sy-tabix = temp18.
      IF sy-subrc <> 0.
        ASSERT 1 = 0.
      ENDIF.
      result-text = <temp17>-text.
      RETURN.
    ENDIF.

    " several messages: a counting headline plus every text as a bullet. No
    " blank around it - the box shows the text as written, and the template
    " used to carry one on either side
    result-text = |{ lv_lines } Messages found:|.
    " the texts are data inside markup, escaped like every sibling renderer
    " escapes its values: unescaped, `Enter a value for <MATNR>` lost its
    " token to the frontend sanitizer, which drops an unknown element
    LOOP AT lt_msg REFERENCE INTO lr_msg.
      temp20 = |<li>{ c_escape_html( lr_msg->text ) }</li>|.
      INSERT temp20 INTO TABLE lt_detail_items.
    ENDLOOP.
    result-details = html_get_list( lt_detail_items ).

  ENDMETHOD.

  METHOD ui5_data_box_format.

    " a character value is its own text, whatever is in it - an empty one
    " included, which is the shape message_box_display( lv_text ) has always
    " had and is not this method's to change
    IF rtti_check_clike( val ) = abap_true.
      IF html_check( val ) = abap_true.
        " markup in the box text would be shown as the tags it is written
        " with - a message box renders its text as plain text and its
        " DETAILS as formatted text, so that is where HTML belongs. The
        " plain text behind it stays as the headline
        result-text    = html_get_plain( val ).
        result-details = val.
      ELSE.
        result-text = val.
      ENDIF.
      RETURN.
    ENDIF.

    " a number, a date, a hex value: shown the way the runtime writes it
    IF rtti_check_printable( val ) = abap_true.
      result-text = data_get_string( val ).
      RETURN.
    ENDIF.

    " complex data that is initial stays silent. A caller that hands over
    " the result table of a call it just made expects no box when the call
    " returned nothing
    IF val IS INITIAL.
      result-skip = abap_true.
      RETURN.
    ENDIF.

    result-text    = data_get_headline( val ).
    result-details = data_render( val   = val
                                  depth = 0 ).

    IF result-text IS INITIAL AND result-details IS INITIAL.
      result-skip = abap_true.
    ENDIF.

  ENDMETHOD.

  METHOD data_render.

    " the recursion stops here rather than in every branch below, and says
    " in the output that it did
    IF depth > cv_data_max_depth.
      result = `<em>...</em>`.
      RETURN.
    ENDIF.

    CASE rtti_get_type_kind( val ).
      WHEN cl_abap_datadescr=>typekind_table.
        result = data_render_tab( val   = val
                                  depth = depth ).
      WHEN cl_abap_datadescr=>typekind_struct1 OR cl_abap_datadescr=>typekind_struct2.
        result = data_render_struc( val   = val
                                    depth = depth ).
      WHEN cl_abap_datadescr=>typekind_oref.
        result = data_render_oref( val   = val
                                   depth = depth ).
      WHEN cl_abap_datadescr=>typekind_dref.
        result = data_render_dref( val   = val
                                   depth = depth ).
      WHEN OTHERS.
        result = c_escape_html( data_get_string( val ) ).
    ENDCASE.

  ENDMETHOD.

  METHOD data_render_tab.

    DATA lt_item TYPE string_table.
    DATA lv_no   TYPE i.

    FIELD-SYMBOLS <tab> TYPE ANY TABLE.
    FIELD-SYMBOLS <row> TYPE ANY.
        DATA temp21 LIKE LINE OF lt_item.
      DATA temp22 LIKE LINE OF lt_item.

    " IS ASSIGNED, not sy-subrc - the unassign_data rule: on some releases a
    " successful ASSIGN leaves sy-subrc as it was, and the caller chain
    " (box_resolve -> ui5_msg_box_format's DELETE ... WHERE with no hit ->
    " here) arrives with a stale 4, which rendered "Table with N entries"
    " over an empty body. The symbol is declared fresh and assigned once
    ASSIGN val TO <tab>.
    IF <tab> IS NOT ASSIGNED.
      RETURN.
    ENDIF.

    LOOP AT <tab> ASSIGNING <row>.
      lv_no = lv_no + 1.
      IF lv_no > cv_data_max_rows.
        temp21 = |<li><em>... { lines( <tab> ) - cv_data_max_rows } more entries</em></li>|.
        INSERT temp21
               INTO TABLE lt_item.
        EXIT.
      ENDIF.
      temp22 = |<li>{ data_render( val = <row>
depth = depth + 1 ) }</li>|.
      INSERT temp22 INTO TABLE lt_item.
    ENDLOOP.

    result = html_get_list( items   = lt_item
                            ordered = abap_true ).

  ENDMETHOD.

  METHOD data_render_struc.

    DATA lt_item TYPE string_table.
    " declared, not CONV string( ) - see error_get_attributes
    DATA lv_name TYPE string.

    FIELD-SYMBOLS <comp> TYPE any.
        DATA lt_attri TYPE abap_component_tab.
    DATA temp23 LIKE LINE OF lt_attri.
    DATA lr_attri LIKE REF TO temp23.

    TRY.
        lt_attri = rtti_get_t_attri_by_any( val ).
      CATCH cx_root.
        " a structure RTTI cannot describe still has a value - the caller
        " keeps the headline, the details stay empty
        RETURN.
    ENDTRY.

    LOOP AT lt_attri REFERENCE INTO lr_attri.
      lv_name = lr_attri->name.
      ASSIGN COMPONENT lv_name OF STRUCTURE val TO <comp>.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      INSERT data_render_item( name  = lv_name
                               val   = <comp>
                               depth = depth ) INTO TABLE lt_item.
    ENDLOOP.

    result = html_get_list( lt_item ).

  ENDMETHOD.

  METHOD data_render_oref.

    DATA lo_obj  TYPE REF TO object.
    DATA lt_item TYPE string_table.
    " declared, not CONV string( ) - see error_get_attributes
    DATA lv_name TYPE string.

    FIELD-SYMBOLS <comp> TYPE any.
        DATA lt_attri TYPE abap_attrdescr_tab.
    DATA temp24 LIKE LINE OF lt_attri.
    DATA lr_attri LIKE REF TO temp24.

    TRY.
        lo_obj = val.
      CATCH cx_root.
        RETURN.
    ENDTRY.
    IF lo_obj IS NOT BOUND.
      RETURN.
    ENDIF.

    " an exception carries its own text, and that text is the whole story -
    " its attributes are the placeholders that are already substituted in it
    result = data_get_exc_text( lo_obj ).
    IF result IS NOT INITIAL.
      result = c_escape_html( result ).
      RETURN.
    ENDIF.

    TRY.
        lt_attri = rtti_get_t_attri_by_oref( lo_obj ).
      CATCH cx_root.
        RETURN.
    ENDTRY.

    " the public state is what an object can show of itself; a constant is
    " the type's, not this instance's, and a class attribute is nobody's
    LOOP AT lt_attri REFERENCE INTO lr_attri      "#EC CI_SORTSEQ
         WHERE visibility  = cv_objectdescr_public
           AND is_constant = abap_false
           AND is_class    = abap_false.
      lv_name = lr_attri->name.
      " UNASSIGN + IS ASSIGNED, not sy-subrc - the loop-carried case, see
      " error_get_attributes for why the difference matters here
      UNASSIGN <comp>.
      ASSIGN lo_obj->(lv_name) TO <comp>.
      IF <comp> IS NOT ASSIGNED.
        CONTINUE.
      ENDIF.
      INSERT data_render_item( name  = lv_name
                               val   = <comp>
                               depth = depth ) INTO TABLE lt_item.
    ENDLOOP.

    result = html_get_list( lt_item ).

  ENDMETHOD.

  METHOD data_render_dref.

    DATA lr_data TYPE REF TO data.

    FIELD-SYMBOLS <val> TYPE any.

    TRY.
        lr_data = val.
      CATCH cx_root.
        RETURN.
    ENDTRY.
    IF lr_data IS NOT BOUND.
      RETURN.
    ENDIF.

    " IS ASSIGNED, not sy-subrc - see data_render_tab and unassign_data
    ASSIGN lr_data->* TO <val>.
    IF <val> IS NOT ASSIGNED.
      RETURN.
    ENDIF.

    " a reference is no level of its own for the reader, but it is one for
    " the recursion: a structure that points at itself would otherwise
    " never reach the depth limit
    result = data_render( val   = <val>
                          depth = depth + 1 ).

  ENDMETHOD.

  METHOD data_render_item.

    DATA lv_val TYPE string.
    lv_val = data_render( val   = val
                                depth = depth + 1 ).

    result = |<li><strong>{ c_escape_html( name ) }</strong>: { lv_val }</li>|.

  ENDMETHOD.

  METHOD data_get_headline.

    FIELD-SYMBOLS <tab> TYPE ANY TABLE.
        DATA lv_lines TYPE i.
            DATA lt_attri TYPE abap_component_tab.
        DATA lo_obj TYPE REF TO object.

    CASE rtti_get_type_kind( val ).

      WHEN cl_abap_datadescr=>typekind_table.
        " guarded like data_render_tab, and for the same caller chain: a
        " table the ASSIGN cannot take leaves the symbol unassigned, and
        " lines( ) on it is a GETWA_NOT_ASSIGNED dump - the headline of a
        " message box is no reason to end a request. No headline then; the
        " box falls back the way it does for an undescribable structure
        ASSIGN val TO <tab>.
        IF <tab> IS NOT ASSIGNED.
          RETURN.
        ENDIF.
        lv_lines = lines( <tab> ).
        IF lv_lines = 1.
          result = `Table with 1 entry`.
        ELSE.
          result = |Table with { lv_lines } entries|.
        ENDIF.

      WHEN cl_abap_datadescr=>typekind_struct1 OR cl_abap_datadescr=>typekind_struct2.
        TRY.
            lt_attri = rtti_get_t_attri_by_any( val ).
            result = |Structure with { lines( lt_attri ) } fields|.
          CATCH cx_root.
            result = `Structure`.
        ENDTRY.

      WHEN cl_abap_datadescr=>typekind_oref.
        TRY.
            lo_obj = val.
            result = |Object { rtti_get_classname_by_ref( lo_obj ) }|.
          CATCH cx_root.
            result = `Object`.
        ENDTRY.

      WHEN OTHERS.
        result = `Data`.

    ENDCASE.

  ENDMETHOD.

  METHOD data_get_string.

    " the plain assignment is what turns an elementary value into its text
    " - the same trick get_comp_str( ) uses. A value the runtime refuses to
    " convert must not be the reason a box does not appear
    TRY.
        " a number through a string template: the assignment puts the sign
        " BEHIND it - -5 came out as `5-`, a packed -12.50 as `12.50-`
        IF rtti_check_typekind_number( rtti_get_type_kind( val ) ) = abap_true.
          result = |{ val }|.
        ELSE.
          result = val.
        ENDIF.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

    " a number reaches a character target right-aligned in the length its
    " type needs (` 12` for an i on some runtimes), and a CHAR field brings
    " its padding along - neither is what the value says
    result = c_trim( result ).

  ENDMETHOD.

  METHOD data_get_exc_text.
        DATA temp25 TYPE REF TO cx_root.

    TRY.
        temp25 ?= val.
        result = temp25->get_text( ).
      CATCH cx_root ##NO_HANDLER.
        " not an exception, or one that cannot render itself
    ENDTRY.

  ENDMETHOD.

  METHOD html_get_list.

    IF items IS INITIAL.
      RETURN.
    ENDIF.

    IF ordered = abap_true.
      result = |<ol>{ concat_lines_of( items ) }</ol>|.
    ELSE.
      result = |<ul>{ concat_lines_of( items ) }</ul>|.
    ENDIF.

  ENDMETHOD.

  METHOD html_check.

    " a closing tag is the one shape a business text does not produce by
    " accident; the void elements are the ones that have none. Each name
    " ends at a tag boundary: a bare CS `<br` took `Amount <Gross> missing`
    " (and `<hrs>`, `<image_id>`) for markup, and the box then cut the
    " placeholder out of the text. Case ignored, so `</DIV>` and `<BR/>`
    " count as well
    DATA temp2 TYPE xsdboolean.
    temp2 = boolc( find( val = val
regex = `</[a-z]|<(br|hr|img)([\s/>]|$)`
case = abap_false ) >= 0 ).
    result = temp2 ##REGEX_POSIX.

  ENDMETHOD.

  METHOD html_get_plain.
    DATA lv_open TYPE i.

    " one pass over the text: every tag becomes a blank (so that
    " `<td>a</td><td>b</td>` does not read as `ab`), and an unclosed tag
    " takes the rest of the text with it. The loop this used to be re-sliced
    " the remainder once per tag - quadratic over a long body, in the path
    " that renders an HTML message for the box. A tag starts with a letter,
    " `/` or `!` after its `<` and holds no other `<`: a `<` of the text
    " (`1 < 2<br>3`) ran to the `>` of the next tag and took the text
    " between with it, and the cut below took everything after it
    result = val.
    result = replace( val   = result
                      regex = `<[a-zA-Z/!][^<>]*>`
                      with  = ` `
                      occ   = 0 ) ##REGEX_POSIX.
    lv_open = find( val   = result
                          regex = `<[a-zA-Z/!][^>]*$` ) ##REGEX_POSIX.
    IF lv_open >= 0.
      result = |{ substring( val = result
                             len = lv_open ) } |.
    ENDIF.

    " the entities the stripped text would otherwise show as written
    result = replace( val = result sub = `&nbsp;` with = ` ` occ = 0 ).
    result = replace( val = result sub = `&lt;` with = `<` occ = 0 ).
    result = replace( val = result sub = `&gt;` with = `>` occ = 0 ).
    result = replace( val = result sub = `&quot;` with = `"` occ = 0 ).
    result = replace( val = result sub = `&#39;` with = `'` occ = 0 ).
    " last: `&amp;quot;` is the text `&quot;`
    result = replace( val = result sub = `&amp;` with = `&` occ = 0 ).
    result = condense( result ).

    IF strlen( result ) > cv_data_max_text.
      result = |{ substring( val = result
                             len = cv_data_max_text ) }...|.
    ENDIF.

  ENDMETHOD.

  METHOD rtti_check_table_standard.

    DATA lo_type TYPE REF TO cl_abap_typedescr.
        DATA temp26 TYPE REF TO cl_abap_tabledescr.
        DATA temp3 TYPE xsdboolean.
    lo_type = rtti_describe_by_data_ref( val ).
    IF lo_type IS NOT BOUND.
      RETURN.
    ENDIF.
    TRY.
        IF lo_type->kind <> cl_abap_typedescr=>kind_table.
          RETURN.
        ENDIF.
        temp26 ?= lo_type.
        temp3 = boolc( temp26->table_kind = cl_abap_tabledescr=>tablekind_std ).
        result = temp3.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD rtti_get_flat_components.

    DATA lo_type TYPE REF TO cl_abap_typedescr.
          DATA temp27 TYPE REF TO cl_abap_tabledescr.
        DATA temp28 TYPE REF TO cl_abap_structdescr.
        DATA lt_comp TYPE abap_component_view_tab.
        DATA temp29 LIKE LINE OF lt_comp.
        DATA lr_comp LIKE REF TO temp29.
          DATA temp30 TYPE ty_s_flat_comp.
          DATA ls_flat LIKE temp30.
    lo_type = rtti_describe_by_data_ref( val ).
    IF lo_type IS NOT BOUND.
      RETURN.
    ENDIF.
    TRY.
        IF lo_type->kind = cl_abap_typedescr=>kind_table.
          " a table of any kind: the row type is all that is asked here, and
          " a sorted or a hashed table has the same one. The answer was
          " empty for them until 2026-12, so a keyed table of thousands of
          " rows took the general road of its caller, or the caller asked
          " through a line of the table. What the answer does NOT say is
          " the table kind - a caller that types a field symbol for a
          " standard table asks rtti_check_table_standard
          temp27 ?= lo_type.
          lo_type = temp27->get_table_line_type( ).
        ENDIF.
        IF lo_type->kind <> cl_abap_typedescr=>kind_struct.
          RETURN.
        ENDIF.
        " the included view, not get_components( ): an include arrives
        " there as ONE component (as_include) that no cell can be read
        " by, and a row type with an include - an append, a reuse
        " structure, a DDIC table's .INCLUDE - is what many bound tables
        " are made of. The view lists every field under the name
        " ASSIGN COMPONENT takes, suffix applied and nested includes
        " resolved, and it is the very call ajson's convert_struc makes -
        " so the names are ajson's on every release, by construction. A
        " NESTED structure stays one component of a structure kind and
        " ends the fast path below, as before
        temp28 ?= lo_type.
        lt_comp = temp28->get_included_view( ).
        LOOP AT lt_comp REFERENCE INTO lr_comp.
          CLEAR temp30.
          temp30-name = lr_comp->name.
          ls_flat = temp30.
          IF lr_comp->type->kind <> cl_abap_typedescr=>kind_elem.
            CLEAR result.
            RETURN.
          ENDIF.
          ls_flat-json_kind = rtti_get_json_kind( lr_comp->type ).
          IF ls_flat-json_kind IS INITIAL.
            CLEAR result.
            RETURN.
          ENDIF.
          INSERT ls_flat INTO TABLE result.
        ENDLOOP.
      CATCH cx_root.
        CLEAR result.
    ENDTRY.

  ENDMETHOD.

  METHOD rtti_get_json_kind.
        DATA temp31 TYPE zabapdoc_cl_adoc_pdf_context=>ty_s_flat_comp-json_kind.

    " the same distinctions ajson's lcl_abap_to_json=>convert_value
    " makes, in the same order - a boolean by its type name first, so an
    " abap_bool (a CHAR 1) is not a string
    CASE val->absolute_name.
      WHEN `\TYPE-POOL=ABAP\TYPE=ABAP_BOOL` OR `\TYPE=ABAP_BOOLEAN` OR `\TYPE=XSDBOOLEAN`
          OR `\TYPE=FLAG` OR `\TYPE=XFELD`.
        result = `B`.
        RETURN.
      WHEN `\TYPE=TIMESTAMP`.
        result = `U`.
        RETURN.
      WHEN `\TYPE=TIMESTAMPL`.
        result = `L`.
        RETURN.
    ENDCASE.
    CASE val->type_kind.
      WHEN cl_abap_typedescr=>typekind_char OR cl_abap_typedescr=>typekind_num
          OR cl_abap_typedescr=>typekind_string OR cl_abap_typedescr=>typekind_hex
          OR cl_abap_typedescr=>typekind_xstring.
        result = `S`.
      WHEN cl_abap_typedescr=>typekind_date.
        result = `D`.
      WHEN cl_abap_typedescr=>typekind_time.
        result = `T`.
      WHEN cl_abap_typedescr=>typekind_int OR cl_abap_typedescr=>typekind_int1
          OR cl_abap_typedescr=>typekind_int2 OR cl_abap_typedescr=>typekind_float
          OR cl_abap_typedescr=>typekind_packed OR cl_abap_typedescr=>typekind_decfloat16
          OR cl_abap_typedescr=>typekind_decfloat34 OR `8`.
        " `8`: typekind_int8, a constant lower releases do not have
        IF rtti_check_wide_number( val ) = abap_true.
          temp31 = `P`.
        ELSE.
          temp31 = `N`.
        ENDIF.
        result = temp31.
    ENDCASE.

  ENDMETHOD.

  METHOD rtti_check_wide_number.
        DATA temp4 TYPE xsdboolean.

    CASE val->type_kind.
      WHEN cl_abap_typedescr=>typekind_packed.
        " 2n - 1 digits in n bytes: 8 bytes hold 15, 9 bytes 17. A
        " timestamp is wide by length and travels as ISO text - by name, as
        " ajson tells it apart
        temp4 = boolc( val->length > 8
AND val->absolute_name <> `\TYPE=TIMESTAMPL` ).
        result = temp4.
      WHEN cl_abap_typedescr=>typekind_decfloat16 OR cl_abap_typedescr=>typekind_decfloat34 OR `8`.
        " `8`: typekind_int8, a constant lower releases do not have
        result = abap_true.
    ENDCASE.

  ENDMETHOD.

  " ========== String Extras ==========

  METHOD c_pad_left.
    DATA lv_missing TYPE i.
    DATA temp32 TYPE string.
      DATA temp10 TYPE string.
    DATA lv_pad LIKE temp32.
    result = val.
    lv_missing = len - strlen( result ).
    IF lv_missing <= 0.
      RETURN.
    ENDIF.
    " pad is TYPE c - space value would be trimmed by && (same as c_pad_right fix)
    IF pad IS INITIAL.
      temp32 = ` `.
    ELSE.
      temp10 = pad.
      temp32 = temp10.
    ENDIF.
    lv_pad = temp32.
    " exactly the missing characters, also for a pad of several characters
    result = substring( val = repeat( val = lv_pad
                                      occ = lv_missing )
                        len = lv_missing ) && result.
  ENDMETHOD.

  METHOD c_pad_right.
    DATA lv_missing TYPE i.
    DATA temp33 TYPE string.
      DATA temp11 TYPE string.
    DATA lv_pad LIKE temp33.
    result = val.
    lv_missing = len - strlen( result ).
    IF lv_missing <= 0.
      RETURN.
    ENDIF.
    " pad is TYPE c - a space value IS INITIAL in ABAP and CONV string trims it.
    " Preserve the space explicitly via COND.
    IF pad IS INITIAL.
      temp33 = ` `.
    ELSE.
      temp11 = pad.
      temp33 = temp11.
    ENDIF.
    lv_pad = temp33.
    " exactly the missing characters, also for a pad of several characters
    result = result && substring( val = repeat( val = lv_pad
                                                occ = lv_missing )
                                  len = lv_missing ).
  ENDMETHOD.

  METHOD c_truncate.
    DATA lv_ellipsis_len TYPE i.

    result = val.
    IF strlen( result ) <= max.
      RETURN.
    ENDIF.
    lv_ellipsis_len = strlen( ellipsis ).
    IF max > lv_ellipsis_len.
      result = substring( val = result
                          len = max - lv_ellipsis_len ) && ellipsis.
    ELSEIF max > 0.
      result = substring( val = result
                          len = max ).
    ELSE.
      CLEAR result.
    ENDIF.

  ENDMETHOD.

  " ========== Number Formatting ==========

  " ========== i18n / Text Resolution ==========

  " ========== Itab Extras ==========

  " ========== Validation Helpers ==========

  " ========== Deep Comparison ==========

  " ========== Stopwatch ==========

  " ========== Authorization Check ==========

  " ========== Enum/Domain Helpers ==========

  " ========== Deep Field Access ==========

  " ========== BAL Extensions ==========

  " ========== Transport Extensions ==========

  " ========== Lock Extensions ==========

  " ========== Number Range ==========

  " ========== Change Documents ==========

  " ========== Background Job ==========

  " ========== Email ==========

  METHOD check_abap_cloud.

    IF gv_check_cloud_cached = abap_true.
      result = gv_check_cloud.
      RETURN.
    ENDIF.

    TRY.
        cl_abap_typedescr=>describe_by_name( `T100` ).
        gv_check_cloud = abap_false.
      CATCH cx_root.
        gv_check_cloud = abap_true.
    ENDTRY.
    gv_check_cloud_cached = abap_true.
    result = gv_check_cloud.

  ENDMETHOD.

  METHOD sy_get.

    result-datum = sy-datum.
    result-uzeit = sy-uzeit.
    result-uname = sy-uname.
    result-sysid = sy-sysid.
    result-saprl = sy-saprl.

  ENDMETHOD.

  METHOD conv_decode_x_base64.
    DATA lv_web_http_name TYPE c LENGTH 19.
    DATA classname        TYPE c LENGTH 15.

    " the line breaks and blanks of a wrapped encoding are no characters of it
    DATA lv_val TYPE string.
    lv_val = replace( val  = replace( val  = replace( val  = val
                                                             sub  = |\n|
                                                             with = ``
                                                             occ  = 0 )
                                             sub  = |\r|
                                             with = ``
                                             occ  = 0 )
                            sub  = ` `
                            with = ``
                            occ  = 0 ).

    TRY.

        lv_web_http_name = `CL_WEB_HTTP_UTILITY`.
        CALL METHOD (lv_web_http_name)=>(`DECODE_X_BASE64`)
          EXPORTING
            encoded = lv_val
          RECEIVING
            decoded = result.
        RETURN.

      CATCH cx_root ##NO_HANDLER.
        " not there - the classic class below
    ENDTRY.

    TRY.

        classname = `CL_HTTP_UTILITY`.
        CALL METHOD (classname)=>(`DECODE_X_BASE64`)
          EXPORTING
            encoded = lv_val
          RECEIVING
            decoded = result.
        RETURN.
      CATCH cx_root ##NO_HANDLER.
        " neither (the transpiled runtime) - plain ABAP below
    ENDTRY.

    result = conv_decode_x_base64_abap( lv_val ).

  ENDMETHOD.

  METHOD conv_encode_x_base64.
    DATA lv_web_http_name TYPE c LENGTH 19.
    DATA classname        TYPE c LENGTH 15.

    TRY.

        lv_web_http_name = `CL_WEB_HTTP_UTILITY`.
        CALL METHOD (lv_web_http_name)=>(`ENCODE_X_BASE64`)
          EXPORTING
            unencoded = val
          RECEIVING
            encoded   = result.
        RETURN.

      CATCH cx_root ##NO_HANDLER.
        " not there - the classic class below
    ENDTRY.

    TRY.

        classname = `CL_HTTP_UTILITY`.
        CALL METHOD (classname)=>(`ENCODE_X_BASE64`)
          EXPORTING
            unencoded = val
          RECEIVING
            encoded   = result.
        RETURN.
      CATCH cx_root ##NO_HANDLER.
        " neither (the transpiled runtime) - plain ABAP below
    ENDTRY.

    result = conv_encode_x_base64_abap( val ).

  ENDMETHOD.

  METHOD conv_get_string_by_xstring.

    DATA lv_invalid TYPE abap_bool.

    " UTF-8 through the code-page method: one implementation of the two
    " conversion APIs and their fallback, not two
    conv_get_string_by_xstring_cp( EXPORTING val      = val
                                             codepage = `UTF-8`
                                             encoding = `UTF-8`
                                   IMPORTING result   = result
                                             invalid  = lv_invalid ).
    IF lv_invalid = abap_true.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
        EXPORTING
          val = `INVALID_UTF8 - the bytes are no valid UTF-8`.
    ENDIF.

  ENDMETHOD.

  METHOD conv_get_bintab_by_xstring.

    DATA lr_line   TYPE REF TO data.
    DATA lv_len    TYPE i.
    DATA lv_total  TYPE i.
    DATA lv_offset TYPE i.
    DATA lv_chunk  TYPE i.
    FIELD-SYMBOLS <line>  TYPE any.
    FIELD-SYMBOLS <field> TYPE any.

    CLEAR result.

    CREATE DATA lr_line LIKE LINE OF result.
    ASSIGN lr_line->* TO <line>.

    " BAPICONTEN-LINE and the like: the bytes go into the first component
    ASSIGN COMPONENT 1 OF STRUCTURE <line> TO <field>.
    IF sy-subrc <> 0.
      ASSIGN <line> TO <field>.
    ENDIF.

    " the byte length - DESCRIBE FIELD is no statement of ABAP Cloud
    lv_len = cl_abap_typedescr=>describe_by_data( <field> )->length.
    IF lv_len <= 0.
      RETURN.
    ENDIF.

    lv_total = xstrlen( val ).
    WHILE lv_offset < lv_total.
      lv_chunk = nmin( val1 = lv_len
                       val2 = lv_total - lv_offset ).
      CLEAR <line>.
      <field> = val+lv_offset(lv_chunk).
      INSERT <line> INTO TABLE result.
      lv_offset = lv_offset + lv_chunk.
    ENDWHILE.

  ENDMETHOD.

  METHOD conv_get_xstring_by_string.

    DATA conv           TYPE REF TO object.
    DATA conv_codepage  TYPE c LENGTH 21.
    DATA conv_out_class TYPE c LENGTH 19.
    DATA lx_first       TYPE REF TO cx_root.

    TRY.

        conv_codepage = `CL_ABAP_CONV_CODEPAGE`.
        CALL METHOD (conv_codepage)=>create_out
          RECEIVING
            instance = conv.

        CALL METHOD conv->(`IF_ABAP_CONV_OUT~CONVERT`)
          EXPORTING
            source = val
          RECEIVING
            result = result.
        RETURN.

      CATCH cx_root INTO lx_first ##NO_HANDLER.
        " deliberate, same as conv_get_string_by_xstring: the capture is the
        " handling, the fall-through is the point
    ENDTRY.

    " Guarded for the same reason as its counterpart above: an unguarded
    " fallback let a raw dynamic-call exception out of a utility method.
    TRY.

        conv_out_class = `CL_ABAP_CONV_OUT_CE`.
        CALL METHOD (conv_out_class)=>create
          EXPORTING
            encoding = `UTF-8`
          RECEIVING
            conv     = conv.

        CALL METHOD conv->(`CONVERT`)
          EXPORTING
            data   = val
          IMPORTING
            buffer = result.

      CATCH cx_root.
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
          EXPORTING
            val      = |UNSUPPORTED_CODEPAGE_API - neither CL_ABAP_CONV_CODEPAGE | &&
                       |nor CL_ABAP_CONV_OUT_CE could convert here|
            previous = lx_first.
    ENDTRY.

  ENDMETHOD.

  METHOD uuid_get_c32.
    DATA lv_uuid      TYPE c LENGTH 32.
    DATA lv_classname TYPE string.
    DATA lv_fm        TYPE string.
        DATA lx_uuid TYPE REF TO cx_root.

    TRY.

        TRY.

            lv_classname = `CL_SYSTEM_UUID`.
            CALL METHOD (lv_classname)=>if_system_uuid_static~create_uuid_c32
              RECEIVING
                uuid = lv_uuid.

          CATCH cx_root.

            lv_fm = `GUID_CREATE`.
            " error_message: a message the module sends would otherwise end
            " the request, which no CATCH reaches
            CALL FUNCTION lv_fm
              IMPORTING
                ev_guid_32    = lv_uuid
              EXCEPTIONS
                error_message = 1
                OTHERS        = 2.
            IF sy-subrc <> 0.
              RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
                EXPORTING
                  val = `GUID_CREATE_FAILED`.
            ENDIF.

        ENDTRY.

        result = lv_uuid.

      CATCH cx_root INTO lx_uuid.
        " both UUID mechanisms failed - raise the framework exception so the
        " consumer's single top-level catch can turn it into a handled error.
        " ASSERT would raise the uncatchable ASSERTION_FAILED and bypass that
        " catch (short dump instead of a handled error response).
        " zabapdoc_cx_adoc_pdf_error reads a uuid when it renders its full report,
        " so a renderer running while the raise below is on its way would
        " re-enter this method. gv_uuid_failed makes that nested call return an
        " empty UUID instead of raising again.
        IF gv_uuid_failed = abap_true.
          RETURN.
        ENDIF.
        gv_uuid_failed = abap_true.
        TRY.
            RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
              EXPORTING
                val = lx_uuid.
          CLEANUP.
            CLEAR gv_uuid_failed.
        ENDTRY.
    ENDTRY.
  ENDMETHOD.

  METHOD msg_get_type_rank.

    DATA temp34 TYPE string.
    DATA temp1 TYPE string.
    temp34 = val.
    temp1 = to_upper( c_trim( temp34 ) ).
    CASE temp1.
      WHEN `E` OR `A` OR `X`.
        result = 4.
      WHEN `W`.
        result = 3.
      WHEN `S`.
        result = 2.
      WHEN `I`.
        result = 1.
      WHEN OTHERS.
        result = 0.
    ENDCASE.

  ENDMETHOD.

  METHOD msg_get_internal.
        FIELD-SYMBOLS <tab> TYPE ANY TABLE.
        DATA lt_attri TYPE abap_component_tab.
        DATA temp35 TYPE ty_s_msg.
        DATA ls_result LIKE temp35.
        DATA temp36 LIKE LINE OF lt_attri.
        DATA ls_attri LIKE REF TO temp36.
          FIELD-SYMBOLS <comp> TYPE any.
          DATA temp37 TYPE zabapdoc_cl_adoc_pdf_context=>ty_s_msg.

    CASE rtti_get_type_kind( val ).

      WHEN cl_abap_datadescr=>typekind_table.
        " guarded like data_render_tab and data_get_headline - handing an
        " UNASSIGNED symbol to the method below is a GETWA_NOT_ASSIGNED
        " dump. No messages then, which is what "nothing in here is a
        " message" means to the caller: it falls back to the data renderer
        ASSIGN val TO <tab>.
        IF <tab> IS NOT ASSIGNED.
          RETURN.
        ENDIF.
        result = msg_get_internal_tab( <tab> ).

      WHEN cl_abap_datadescr=>typekind_struct1 OR cl_abap_datadescr=>typekind_struct2.

        IF val IS INITIAL.
          RETURN.
        ENDIF.

        IF iv_check_rap = abap_true AND check_is_rap_struct( val ) = abap_true.
          result = msg_get_rap( val ).
          RETURN.
        ENDIF.

        lt_attri = rtti_get_t_attri_by_any( val ).

        CLEAR temp35.
        ls_result = temp35.
        LOOP AT lt_attri REFERENCE INTO ls_attri.
          ASSIGN COMPONENT ls_attri->name OF STRUCTURE val TO <comp>.
          IF sy-subrc <> 0.
            CONTINUE.
          ENDIF.

          " only an ITEM that can HOLD messages is the envelope's payload -
          " a table, a structure or an object (the BALI item). A plain
          " ITEM field (a position number) became the whole message and
          " dropped the structure's other fields
          IF ls_attri->name = `ITEM` AND check_msg_container( <comp> ) = abap_true.
            result = msg_get_internal( <comp> ).
            RETURN.
          ENDIF.
          ls_result = msg_map( name = ls_attri->name
                               val  = <comp>
                               msg  = ls_result ).

        ENDLOOP.
        " a T100 message is a class AND a number. A component called ID
        " alone is the key column of any business row - built into a
        " message, it gave `I:0001:` (a missing class still answers a text)
        " and the data never reached the data renderer it was meant for
        IF ls_result-text IS INITIAL AND ls_result-id IS NOT INITIAL AND ls_result-no IS NOT INITIAL.
          ls_result-id = to_upper( ls_result-id ).
          MESSAGE ID ls_result-id TYPE `I` NUMBER ls_result-no
                  WITH ls_result-v1 ls_result-v2 ls_result-v3 ls_result-v4
                  INTO ls_result-text.
        ENDIF.
        INSERT ls_result INTO TABLE result.

      WHEN cl_abap_datadescr=>typekind_oref.
        " an unbound reference carries no message - guarded like the struct
        " and table branches guard theirs. Unguarded it fell through the
        " three handlers of msg_get_by_oref into a describe on the null
        " reference, and message_box_display( unbound ) ended in a 500
        " instead of the documented silence
        IF val IS NOT INITIAL.
          result = msg_get_by_oref( val ).
        ENDIF.

      WHEN OTHERS.

        " skip an empty character value like the struct branch does -
        " otherwise msg_get_t's val2 fallback can never take over and the
        " caller renders a message box with blank text
        IF rtti_check_clike( val ) IS NOT INITIAL AND val IS NOT INITIAL.
          CLEAR temp37.
          temp37-text = val.
          INSERT temp37 INTO TABLE result.
        ENDIF.
    ENDCASE.

  ENDMETHOD.

  METHOD msg_get_by_oref.
        DATA temp38 TYPE REF TO cx_root.
        DATA lx LIKE temp38.
        DATA temp39 TYPE zabapdoc_cl_adoc_pdf_context=>ty_s_msg.
    DATA obj TYPE REF TO object.
    DATA lr_tab TYPE REF TO data.
    FIELD-SYMBOLS <tab> TYPE any.
    DATA temp40 TYPE zabapdoc_cl_adoc_pdf_context=>ty_s_msg.

    " four shapes, tried in turn and each on its own level - the nested
    " TRY/CATCH pyramid this used to be carried the attribute mapping twice,
    " three CATCH blocks deep, one fix away from drifting. Every attempt
    " that fails falls through to the next; the last one cannot fail
    " quietly, it maps whatever public attributes the object has

    " 1. an exception: its text, and its public attributes over it
    TRY.
        temp38 ?= val.
        lx = temp38.
        CLEAR temp39.
        temp39-type = `E`.
        temp39-text = lx->get_text( ).
        INSERT msg_get_by_oref_attri( io_obj = lx
                                      is_msg = temp39 ) INTO TABLE result.
        RETURN.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

    obj = val.

    " 2. an application log (IF_BALI_LOG)
    TRY.
        CREATE DATA lr_tab TYPE (`if_bali_log=>ty_item_table`).
        ASSIGN lr_tab->* TO <tab>.
        CALL METHOD obj->(`IF_BALI_LOG~GET_ALL_ITEMS`)
          RECEIVING
            item_table = <tab>.
        INSERT LINES OF msg_get_internal( <tab> ) INTO TABLE result.
        RETURN.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

    " 3. a logger (ZIF_LOGGER)
    TRY.
        CREATE DATA lr_tab TYPE (`BAPIRETTAB`).
        ASSIGN lr_tab->* TO <tab>.
        CALL METHOD obj->(`ZIF_LOGGER~EXPORT_TO_TABLE`)
          RECEIVING
            rt_bapiret = <tab>.
        INSERT LINES OF msg_get_internal( <tab> ) INTO TABLE result.
        RETURN.
      CATCH cx_root ##NO_HANDLER.
    ENDTRY.

    " 4. any object: whatever public attributes carry a message part
    CLEAR temp40.
    INSERT msg_get_by_oref_attri( io_obj = obj
                                  is_msg = temp40 ) INTO TABLE result.

  ENDMETHOD.

  METHOD msg_map.
    DATA lv_target TYPE string.

    result = msg.

    " the name first: most components of a business structure are no
    " message component, and the type of their value need not be asked
    lv_target = msg_map_target( name ).
    IF lv_target IS INITIAL.
      RETURN.
    ENDIF.

    " The value is a component of an ARBITRARY structure: msg_get_internal
    " walks whatever an app hands to message_box_display( ) and maps every
    " component BY NAME. A business structure with a component that happens
    " to be called TEXT, ID, TYPE or V1 and is a TABLE, a nested structure
    " or a reference is not a message part - and the assignments below are
    " no class-based exception for it, they are a MOVE type conflict
    " (OBJECTS_MOVE_NOT_SUPPORTED on a system, "table, no header line" in
    " the transpiled runtime). So the box that was supposed to REPORT a
    " problem was the crash: nothing between here and the app's own main( )
    " catches it, and the roundtrip ended as a 500.
    " Decided BEFORE anything is assigned, which is the same rule
    " z2ui5_cl_ui5_srv_model=>delta_apply_field follows for the same reason
    " - a runtime error cannot be caught after the fact. A skipped component
    " simply is not a message part: the entry ends up without a text,
    " ui5_msg_box_format drops it, and the caller falls back to the DATA
    " renderer, which shows the whole structure including that component
    IF rtti_check_printable( val ) = abap_false.
      RETURN.
    ENDIF.

    CASE lv_target.
      WHEN `ID`.
        result-id = val.
      WHEN `NO`.
        result-no = val.
      WHEN `TEXT`.
        result-text = val.
      WHEN `TYPE`.
        result-type = val.
      WHEN `V1`.
        result-v1 = val.
      WHEN `V2`.
        result-v2 = val.
      WHEN `V3`.
        result-v3 = val.
      WHEN `V4`.
        result-v4 = val.
      WHEN `TIMESTAMPL`.
        " the one target that is not a string: a printable but non-numeric
        " value (`2026-09-16 10:00` in a char field of that name) converts
        " into the packed timestamp with CX_SY_CONVERSION_NO_NUMBER, which
        " is catchable where the MOVE conflict above is not - caught, and
        " the entry keeps no timestamp rather than costing the whole box
        TRY.
            result-timestampl = val.
          CATCH cx_root ##NO_HANDLER.
        ENDTRY.
    ENDCASE.

  ENDMETHOD.

  METHOD msg_map_target.

    CASE name.
      WHEN `ID` OR `MSGID` OR `ARBGB`.
        result = `ID`.
      WHEN `NO` OR `NUMBER` OR `MSGNO` OR `TXTNR`.
        result = `NO`.
      WHEN `MESSAGE` OR `TEXT`.
        result = `TEXT`.
      WHEN `TYPE` OR `MSGTY` OR `M_SEVERITY`.
        result = `TYPE`.
      WHEN `MESSAGE_V1` OR `MSGV1` OR `V1`.
        result = `V1`.
      WHEN `MESSAGE_V2` OR `MSGV2` OR `V2`.
        result = `V2`.
      WHEN `MESSAGE_V3` OR `MSGV3` OR `V3`.
        result = `V3`.
      WHEN `MESSAGE_V4` OR `MSGV4` OR `V4`.
        result = `V4`.
      WHEN `TIME_STMP`.
        result = `TIMESTAMPL`.
    ENDCASE.

  ENDMETHOD.

  METHOD msg_check_struct.

    " the questions msg_get_internal and msg_map ask of every component of
    " every row, asked once of the components of one row: the name and the
    " kind of a component are the same in every row of a table
    DATA temp41 TYPE abap_component_tab.
    DATA temp12 LIKE LINE OF temp41.
    DATA lr_attri LIKE REF TO temp12.
      FIELD-SYMBOLS <comp> TYPE any.
    temp41 = rtti_get_t_attri_by_any( val ).
    LOOP AT temp41 REFERENCE INTO lr_attri.
      ASSIGN COMPONENT lr_attri->name OF STRUCTURE val TO <comp>.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      IF lr_attri->name = `ITEM` AND check_msg_container( <comp> ) = abap_true.
        result = abap_true.
        RETURN.
      ENDIF.
      IF msg_map_target( lr_attri->name ) IS NOT INITIAL AND rtti_check_printable( <comp> ) = abap_true.
        result = abap_true.
        RETURN.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD check_is_rap_struct.

    DATA lt_attri TYPE abap_component_tab.
    DATA temp42 LIKE LINE OF lt_attri.
    DATA ls_attri LIKE REF TO temp42.
          DATA temp43 TYPE REF TO cl_abap_tabledescr.
          DATA lo_line TYPE REF TO cl_abap_datadescr.
          DATA temp44 TYPE REF TO cl_abap_structdescr.
          DATA lt_comps TYPE abap_component_tab.
          DATA temp45 LIKE LINE OF lt_comps.
          DATA ls_comp LIKE REF TO temp45.
    lt_attri = rtti_get_t_attri_by_any( val ).

    LOOP AT lt_attri REFERENCE INTO ls_attri.
      CASE ls_attri->name.
        WHEN `%MSG` OR `%FAIL` OR `%OTHER`.
          result = abap_true.
          RETURN.
      ENDCASE.
    ENDLOOP.

    LOOP AT lt_attri REFERENCE INTO ls_attri.
      " the component's descriptor is already in the attribute table - no
      " ASSIGN and no describe_by_data per component
      IF ls_attri->type->kind <> cl_abap_typedescr=>kind_table.
        CONTINUE.
      ENDIF.

      TRY.
          temp43 ?= ls_attri->type.
          lo_line = temp43->get_table_line_type( ).
          IF lo_line->kind <> cl_abap_typedescr=>kind_struct.
            CONTINUE.
          ENDIF.
          temp44 ?= lo_line.
          lt_comps = temp44->get_components( ).
          LOOP AT lt_comps REFERENCE INTO ls_comp.
            IF ls_comp->name = `%MSG` OR ls_comp->name = `%FAIL`.
              result = abap_true.
              RETURN.
            ENDIF.
          ENDLOOP.
        CATCH cx_root ##NO_HANDLER.
      ENDTRY.
    ENDLOOP.

  ENDMETHOD.

  METHOD msg_get_rap.

    DATA lv_kind TYPE string.
    DATA lv_is_row TYPE abap_bool.
    DATA lt_attri TYPE abap_component_tab.
    DATA temp46 LIKE LINE OF lt_attri.
    DATA ls_attri LIKE REF TO temp46.
      FIELD-SYMBOLS <tab> TYPE any.
      FIELD-SYMBOLS <ftab> TYPE ANY TABLE.
      DATA temp47 TYPE REF TO cl_abap_tabledescr.
      DATA lo_line TYPE REF TO cl_abap_datadescr.
      FIELD-SYMBOLS <row> TYPE ANY.
    lv_kind = rtti_get_type_kind( val ).
    IF lv_kind <> cl_abap_datadescr=>typekind_struct1
        AND lv_kind <> cl_abap_datadescr=>typekind_struct2.
      RETURN.
    ENDIF.

    msg_get_rap_row( EXPORTING val         = val
                               entity_name = entity_name
                     IMPORTING messages    = result
                               is_row      = lv_is_row ).
    IF lv_is_row = abap_true.
      RETURN.
    ENDIF.

    lt_attri = rtti_get_t_attri_by_any( val ).
    LOOP AT lt_attri REFERENCE INTO ls_attri.
      ASSIGN COMPONENT ls_attri->name OF STRUCTURE val TO <tab>.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.
      IF rtti_get_type_kind( <tab> ) <> cl_abap_datadescr=>typekind_table.
        CONTINUE.
      ENDIF.

      " guarded like data_render_tab, msg_get_internal and
      " data_get_headline - and here the symbol is LOOP-CARRIED, so an
      " ASSIGN that fails leaves it on the PREVIOUS component's table and
      " the rows below would be read out of that one
      UNASSIGN <ftab>.
      ASSIGN <tab> TO <ftab>.
      IF <ftab> IS NOT ASSIGNED.
        CONTINUE.
      ENDIF.

      " the row kind is a property of the table TYPE - decided once per
      " table, not asked of every row (same idea as msg_get_internal_tab)
      temp47 ?= ls_attri->type.
      lo_line = temp47->get_table_line_type( ).
      LOOP AT <ftab> ASSIGNING <row>.
        IF lo_line->type_kind = cl_abap_datadescr=>typekind_oref.
          IF <row> IS NOT INITIAL.
            TRY.
                INSERT LINES OF msg_get_t( <row> ) INTO TABLE result.
              CATCH cx_root ##NO_HANDLER.
            ENDTRY.
          ENDIF.
        ELSE.
          INSERT LINES OF msg_get_rap( val         = <row>
                                       entity_name = ls_attri->name ) INTO TABLE result.
        ENDIF.
      ENDLOOP.
    ENDLOOP.

  ENDMETHOD.

  METHOD msg_get_rap_row.
    DATA lv_meta_built TYPE abap_bool.
    DATA lt_meta TYPE ty_t_name_value.
    FIELD-SYMBOLS <msg> TYPE any.
            DATA lt_one TYPE zabapdoc_cl_adoc_pdf_context=>ty_t_msg.
            FIELD-SYMBOLS <m> LIKE LINE OF lt_one.
    FIELD-SYMBOLS <fail> TYPE any.
      FIELD-SYMBOLS <cause> TYPE any.
        DATA lv_cause TYPE i.
        DATA lv_text TYPE string.
        DATA temp48 TYPE zabapdoc_cl_adoc_pdf_context=>ty_s_msg.
    CLEAR messages.
    is_row = abap_false.

    " the meta block is built LAZILY: msg_get_rap_meta walks the row's
    " components three times over (element/action/tky scans), and the
    " common row in a RAP response table carries neither a filled %MSG nor
    " a %FAIL - building the block up front threw that work away per row

    ASSIGN COMPONENT `%MSG` OF STRUCTURE val TO <msg>.
    IF sy-subrc = 0.
      is_row = abap_true.
      IF <msg> IS NOT INITIAL.
        lt_meta = msg_get_rap_meta( val ).
        lv_meta_built = abap_true.
        TRY.
            lt_one = msg_get_t( <msg> ).
            LOOP AT lt_one ASSIGNING <m>.
              <m>-t_meta = lt_meta.
            ENDLOOP.
            INSERT LINES OF lt_one INTO TABLE messages.
          CATCH cx_root ##NO_HANDLER.
        ENDTRY.
      ENDIF.
    ENDIF.

    ASSIGN COMPONENT `%FAIL` OF STRUCTURE val TO <fail>.
    IF sy-subrc = 0.
      is_row = abap_true.
      ASSIGN COMPONENT `CAUSE` OF STRUCTURE <fail> TO <cause>.
      IF sy-subrc = 0.
        IF lv_meta_built = abap_false.
          lt_meta = msg_get_rap_meta( val ).
        ENDIF.
        " %FAIL-CAUSE is the enumeration IF_ABAP_BEHV=>T_FAIL_CAUSE (base
        " type i). An enumerated value does not convert to i - a plain MOVE
        " is the runtime error UC_OBJECTS_NOT_CONVERTIBLE - so it is read by
        " its name (a string template writes the name) and mapped to the
        " base value. Type kind `k` is the enumeration (literal: the
        " constant typekind_enum does not exist on 7.02).
        IF cl_abap_typedescr=>describe_by_data( <cause> )->type_kind = `k`.
          lv_cause = msg_get_rap_cause_value( |{ <cause> }| ).
        ELSE.
          lv_cause = <cause>.
        ENDIF.
        lv_text = msg_get_rap_fail_text( lv_cause ).
        IF entity_name IS NOT INITIAL.
          lv_text = |{ entity_name }: { lv_text }|.
        ENDIF.
        CLEAR temp48.
        temp48-type = `E`.
        temp48-text = lv_text.
        temp48-t_meta = lt_meta.
        INSERT temp48 INTO TABLE messages.
      ENDIF.
    ENDIF.
  ENDMETHOD.

  METHOD get_comp_str.

    " printable first, then the assignment: the component comes out of a
    " structure this class did not declare, and a table or a nested
    " structure into a string is a MOVE type conflict, not an exception -
    " see msg_map, which learnt it the expensive way.
    " One chained AND and not the nested IFs z2ui5_cl_ui5_handler=>
    " request_context_info argues for: abaplint's if_in_if refuses the
    " nesting here (nothing sits between the two tests), and the second
    " operand is safe on a failed ASSIGN either way - ABAP evaluates a
    " logical expression left to right and stops once the result is decided
    FIELD-SYMBOLS <comp> TYPE any.
    ASSIGN COMPONENT comp OF STRUCTURE val TO <comp>.
    IF sy-subrc = 0 AND rtti_check_printable( <comp> ) = abap_true.
      result = <comp>.
    ENDIF.

  ENDMETHOD.

  METHOD scan_flag_prefix.

    DATA lv_kind TYPE string.
    DATA temp49 TYPE string.
    DATA lv_prefix LIKE temp49.
    DATA lv_off TYPE i.
      FIELD-SYMBOLS <sub> TYPE any.
    DATA lv_len TYPE i.
    DATA lt_attri TYPE abap_component_tab.
    DATA temp50 LIKE LINE OF lt_attri.
    DATA ls_attri LIKE REF TO temp50.
      FIELD-SYMBOLS <flag> TYPE any.
    lv_kind = rtti_get_type_kind( val ).
    IF lv_kind <> cl_abap_datadescr=>typekind_struct1
        AND lv_kind <> cl_abap_datadescr=>typekind_struct2.
      RETURN.
    ENDIF.

    " a `-` in the prefix is a path, not part of a component name - no
    " component name can contain one: %ELEMENT-<field> and
    " %OP-%ACTION-<name> are components of the NESTED structures %ELEMENT
    " and %OP-%ACTION. Compared against the row's own component names, the
    " two RAP prefixes never matched, and no message ever carried its
    " element or action
    temp49 = prefix.
    lv_prefix = temp49.
    lv_off = find( val = lv_prefix
                         sub = `-` ).
    IF lv_off >= 0.
      ASSIGN COMPONENT lv_prefix(lv_off) OF STRUCTURE val TO <sub>.
      IF sy-subrc <> 0.
        RETURN.
      ENDIF.
      result = scan_flag_prefix( val    = <sub>
                                 prefix = substring( val = lv_prefix
                                                     off = lv_off + 1 ) ).
      RETURN.
    ENDIF.

    lv_len = strlen( lv_prefix ).
    lt_attri = rtti_get_t_attri_by_any( val ).
    LOOP AT lt_attri REFERENCE INTO ls_attri.
      IF strlen( ls_attri->name ) <= lv_len.
        CONTINUE.
      ENDIF.
      IF NOT ( lv_len = 0 OR ls_attri->name(lv_len) = lv_prefix ).
        CONTINUE.
      ENDIF.
      ASSIGN COMPONENT ls_attri->name OF STRUCTURE val TO <flag>.
      IF sy-subrc <> 0 OR <flag> IS INITIAL.
        CONTINUE.
      ENDIF.
      INSERT ls_attri->name+lv_len INTO TABLE result.
    ENDLOOP.

  ENDMETHOD.

  METHOD msg_get_rap_element.

    DATA lt_suffix TYPE string_table.
    lt_suffix = scan_flag_prefix( val       = val
                                        prefix = `%ELEMENT-` ).
    result = concat_lines_of( table = lt_suffix
                              sep   = `, ` ).

  ENDMETHOD.

  METHOD msg_get_rap_state_area.

    result = get_comp_str( val     = val
                           comp = `%STATE_AREA` ).

  ENDMETHOD.

  METHOD msg_get_rap_action.

    DATA lt_suffix TYPE string_table.
    DATA temp51 TYPE string.
    DATA temp52 TYPE string.
    lt_suffix = scan_flag_prefix( val       = val
                                        prefix = `%OP-%ACTION-` ).
    CLEAR temp51.
    READ TABLE lt_suffix INTO temp52 INDEX 1.
    IF sy-subrc = 0.
      temp51 = temp52.
    ENDIF.
    result = temp51.

  ENDMETHOD.

  METHOD msg_get_rap_pid.

    result = get_comp_str( val     = val
                           comp = `%PID` ).

  ENDMETHOD.

  METHOD msg_get_rap_cid.

    result = get_comp_str( val     = val
                           comp = `%CID` ).

  ENDMETHOD.

  METHOD msg_get_rap_tky.

    FIELD-SYMBOLS <tky> TYPE any.
    ASSIGN COMPONENT `%TKY` OF STRUCTURE val TO <tky>.
    IF sy-subrc <> 0 OR <tky> IS INITIAL.
      RETURN.
    ENDIF.
    result = msg_get_rap_flatten( <tky> ).

  ENDMETHOD.

  METHOD msg_get_rap_flatten.

    DATA lv_kind TYPE string.
    DATA lt_attri TYPE abap_component_tab.
    DATA lt_part TYPE string_table.
    DATA temp53 LIKE LINE OF lt_attri.
    DATA ls_attri LIKE REF TO temp53.
      FIELD-SYMBOLS <comp> TYPE any.
      DATA lv_sub_kind TYPE string.
        DATA lv_sub TYPE string.
            DATA lv_str TYPE string.
            DATA temp54 LIKE LINE OF lt_part.
    lv_kind = rtti_get_type_kind( val ).
    IF lv_kind <> cl_abap_datadescr=>typekind_struct1
        AND lv_kind <> cl_abap_datadescr=>typekind_struct2.
      RETURN.
    ENDIF.

    lt_attri = rtti_get_t_attri_by_any( val ).

    LOOP AT lt_attri REFERENCE INTO ls_attri.
      ASSIGN COMPONENT ls_attri->name OF STRUCTURE val TO <comp>.
      IF sy-subrc <> 0.
        CONTINUE.
      ENDIF.

      lv_sub_kind = rtti_get_type_kind( <comp> ).
      IF lv_sub_kind = cl_abap_datadescr=>typekind_struct1
          OR lv_sub_kind = cl_abap_datadescr=>typekind_struct2.
        lv_sub = msg_get_rap_flatten( <comp> ).
        IF lv_sub IS NOT INITIAL.
          INSERT lv_sub INTO TABLE lt_part.
        ENDIF.
      ELSEIF <comp> IS NOT INITIAL AND rtti_check_printable( <comp> ) = abap_true.
        " the printable test does what the TRY around this could not: a
        " TABLE component into the string below is a MOVE type conflict and
        " therefore a runtime error, which no CATCH takes (see msg_map). The
        " TRY stays for the conversions that ARE class-based - a character
        " value the packed/numeric target refuses
        TRY.
            lv_str = <comp>.
            temp54 = |{ ls_attri->name }={ lv_str }|.
            INSERT temp54 INTO TABLE lt_part.
          CATCH cx_root ##NO_HANDLER.
        ENDTRY.
      ENDIF.
    ENDLOOP.

    result = concat_lines_of( table = lt_part
                              sep   = `, ` ).

  ENDMETHOD.

  METHOD msg_get_rap_meta.

    DATA lv TYPE string.
      DATA temp55 TYPE zabapdoc_cl_adoc_pdf_context=>ty_s_name_value.
      DATA temp56 TYPE zabapdoc_cl_adoc_pdf_context=>ty_s_name_value.
      DATA temp57 TYPE zabapdoc_cl_adoc_pdf_context=>ty_s_name_value.
      DATA temp58 TYPE zabapdoc_cl_adoc_pdf_context=>ty_s_name_value.
      DATA temp59 TYPE zabapdoc_cl_adoc_pdf_context=>ty_s_name_value.
      DATA temp60 TYPE zabapdoc_cl_adoc_pdf_context=>ty_s_name_value.

    lv = msg_get_rap_element( val ).
    IF lv IS NOT INITIAL.
      CLEAR temp55.
      temp55-n = `element`.
      temp55-v = lv.
      INSERT temp55 INTO TABLE result.
    ENDIF.

    lv = msg_get_rap_state_area( val ).
    IF lv IS NOT INITIAL.
      CLEAR temp56.
      temp56-n = `state_area`.
      temp56-v = lv.
      INSERT temp56 INTO TABLE result.
    ENDIF.

    lv = msg_get_rap_action( val ).
    IF lv IS NOT INITIAL.
      CLEAR temp57.
      temp57-n = `action`.
      temp57-v = lv.
      INSERT temp57 INTO TABLE result.
    ENDIF.

    lv = msg_get_rap_pid( val ).
    IF lv IS NOT INITIAL.
      CLEAR temp58.
      temp58-n = `pid`.
      temp58-v = lv.
      INSERT temp58 INTO TABLE result.
    ENDIF.

    lv = msg_get_rap_cid( val ).
    IF lv IS NOT INITIAL.
      CLEAR temp59.
      temp59-n = `cid`.
      temp59-v = lv.
      INSERT temp59 INTO TABLE result.
    ENDIF.

    lv = msg_get_rap_tky( val ).
    IF lv IS NOT INITIAL.
      CLEAR temp60.
      temp60-n = `tky`.
      temp60-v = lv.
      INSERT temp60 INTO TABLE result.
    ENDIF.

  ENDMETHOD.

  METHOD msg_get_rap_fail_text.
    " the base values of IF_ABAP_BEHV=>T_FAIL_CAUSE, read on an S/4HANA
    " system (2026-11-13) - HTTP-like codes, not a running number
    DATA temp61 TYPE string.
    CASE cause.
      WHEN 0.
        temp61 = `Operation failed`.
      WHEN 401.
        temp61 = `Authorization failure`.
      WHEN 404.
        temp61 = `Entity not found`.
      WHEN 409.
        temp61 = `Concurrent modification`.
      WHEN 423.
        temp61 = `Entity is locked`.
      WHEN 424.
        temp61 = `Dependent operation failed`.
      WHEN 501.
        temp61 = `Operation not implemented`.
      WHEN 4221.
        temp61 = `Operation disabled`.
      WHEN 4222.
        temp61 = `Entity is read-only`.
      WHEN OTHERS.
        temp61 = |Operation failed (cause code { cause })|.
    ENDCASE.
    result = temp61.
  ENDMETHOD.

  METHOD gzip_compress.

    DATA lv_class TYPE c LENGTH 12.
        DATA x TYPE REF TO cx_root.

    TRY.

        lv_class = `CL_ABAP_GZIP`.
        CALL METHOD (lv_class)=>compress_binary
          EXPORTING
            raw_in   = val
          IMPORTING
            gzip_out = result.

      CATCH cx_root INTO x.
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error EXPORTING val = x.
    ENDTRY.

  ENDMETHOD.

  METHOD gzip_decompress.

    DATA lv_class TYPE c LENGTH 12.
        DATA x TYPE REF TO cx_root.

    TRY.

        lv_class = `CL_ABAP_GZIP`.
        CALL METHOD (lv_class)=>decompress_binary
          EXPORTING
            gzip_in = val
          IMPORTING
            raw_out = result.

      CATCH cx_root INTO x.
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error EXPORTING val = x.
    ENDTRY.

  ENDMETHOD.

  METHOD zlib_compress.

    " an xstring has no append operator: the three parts in hex, then one
    " conversion (conv_get_xstring_by_bintab does the same)
    DATA lv_hex TYPE string.

    DATA temp62 TYPE string.
    DATA temp13 TYPE string.
    temp62 = gzip_compress( val ).
    temp13 = hash_adler32( val ).
    lv_hex = `789C` && temp62 && temp13.
    result = lv_hex.

  ENDMETHOD.

  METHOD zlib_decompress.

    DATA lv_cmf TYPE i.
    DATA lv_flg TYPE i.
    DATA lv_off TYPE i VALUE 2.

    DATA lv_len TYPE i.
    DATA lv_deflate TYPE xstring.
    lv_len = xstrlen( val ).
    IF lv_len < 6.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
        EXPORTING
          val = `ZLIB_DECOMPRESS: not a zlib stream`.
    ENDIF.

    " CMF: the low four bits name the method, 8 is DEFLATE. FLG: bit 5
    " announces a preset dictionary id of four bytes, and the two bytes
    " together are a multiple of 31
    lv_cmf = val(1).
    lv_flg = val+1(1).
    IF lv_cmf MOD 16 <> 8 OR ( lv_cmf * 256 + lv_flg ) MOD 31 <> 0.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
        EXPORTING
          val = `ZLIB_DECOMPRESS: not a zlib stream`.
    ENDIF.
    IF ( lv_flg DIV 32 ) MOD 2 = 1.
      lv_off = 6.
    ENDIF.

    lv_len = lv_len - lv_off - 4.
    IF lv_len <= 0.
      RETURN.
    ENDIF.
    lv_deflate = val+lv_off(lv_len).
    result = gzip_decompress( lv_deflate ).

  ENDMETHOD.

  METHOD hash_adler32.

    DATA lv_a    TYPE i VALUE 1.
    DATA lv_b    TYPE i.
    DATA lv_byte TYPE i.
    DATA lv_off  TYPE i.
    DATA lv_xa   TYPE x LENGTH 2.
    DATA lv_xb   TYPE x LENGTH 2.
    DATA lv_hex  TYPE string.

    " the modulo only every 2000 bytes: until then both sums stay below
    " 2^31 (b grows by at most 2000 * 575520), and the loop is half as long
    DATA lv_len TYPE i.
    DATA temp63 TYPE string.
    DATA temp14 TYPE string.
    lv_len = xstrlen( val ).
    WHILE lv_off < lv_len.
      lv_byte = val+lv_off(1).
      lv_a = lv_a + lv_byte.
      lv_b = lv_b + lv_a.
      lv_off = lv_off + 1.
      IF lv_off MOD 2000 = 0.
        lv_a = lv_a MOD 65521.
        lv_b = lv_b MOD 65521.
      ENDIF.
    ENDWHILE.

    lv_xa = lv_a MOD 65521.
    lv_xb = lv_b MOD 65521.
    temp63 = lv_xb.
    temp14 = lv_xa.
    lv_hex = temp63 && temp14.
    result = lv_hex.

  ENDMETHOD.

  METHOD c_get_codepoints.

    DATA lv_x     TYPE xstring.
    DATA lv_byte  TYPE i.
    DATA lv_cp    TYPE i.
    DATA lv_more  TYPE i.
    DATA lv_off   TYPE i.
    DATA lv_high  TYPE i.
    DATA lv_lines TYPE i.

    " the UTF-8 bytes, decoded by hand: the one conversion every release
    " and the transpiler have, and no character-code API is needed
    DATA temp64 TYPE string.
    DATA lv_len TYPE i.
    temp64 = val.
    lv_x = conv_get_xstring_by_string( temp64 ).
    lv_len = xstrlen( lv_x ).

    WHILE lv_off < lv_len.

      lv_byte = lv_x+lv_off(1).
      lv_off = lv_off + 1.
      IF lv_byte < 128.
        lv_cp = lv_byte.
        lv_more = 0.
      ELSEIF lv_byte < 224.
        lv_cp = lv_byte MOD 32.
        lv_more = 1.
      ELSEIF lv_byte < 240.
        lv_cp = lv_byte MOD 16.
        lv_more = 2.
      ELSE.
        lv_cp = lv_byte MOD 8.
        lv_more = 3.
      ENDIF.

      DO lv_more TIMES.
        IF lv_off >= lv_len.
          EXIT.
        ENDIF.
        lv_byte = lv_x+lv_off(1).
        lv_off = lv_off + 1.
        lv_cp = lv_cp * 64 + ( lv_byte MOD 64 ).
      ENDDO.

      " a converter that writes a surrogate pair as two three-byte
      " sequences (CESU-8): the low half joins the high half before it
      IF lv_cp >= 56320 AND lv_cp <= 57343 AND lv_high > 0.
        lv_cp = 65536 + ( lv_high - 55296 ) * 1024 + ( lv_cp - 56320 ).
        lv_lines = lines( result ).
        DELETE result INDEX lv_lines.
      ENDIF.
      IF lv_cp >= 55296 AND lv_cp <= 56319.
        lv_high = lv_cp.
      ELSE.
        lv_high = 0.
      ENDIF.

      INSERT lv_cp INTO TABLE result.

    ENDWHILE.

  ENDMETHOD.

  METHOD c_escape_html.

    " the ampersand first: escaping it afterwards would hit the ones the
    " replacements below have just written. The common value carries none
    " of the five characters - skip the copies then
    result = val.
    IF result NA `&<>"'`.
      RETURN.
    ENDIF.
    result = replace( val = result sub = `&` with = `&amp;` occ = 0 ).
    result = replace( val = result sub = `<` with = `&lt;` occ = 0 ).
    result = replace( val = result sub = `>` with = `&gt;` occ = 0 ).
    result = replace( val = result sub = `"` with = `&quot;` occ = 0 ).
    result = replace( val = result sub = `'` with = `&#39;` occ = 0 ).

  ENDMETHOD.

  METHOD c_escape_xml.
          DATA temp65 TYPE xstring.
      DATA lv_off TYPE i.
      DATA lv_len TYPE i.

    " one CA scan up front: replace( occ = 0 ) copies the whole string on
    " every call even when nothing matches, and a value without any special
    " character is the COMMON case - that made every attribute value pay for
    " seven full copies. A value that does carry one still runs all seven
    " replaces below, unchanged
    IF gv_xml_escape_specials IS INITIAL.
      " the XML-illegal control characters as one string, so the CA scan
      " stays a single statement; built from their UTF-8 bytes. Behind them
      " the two non-characters U+FFFE and U+FFFF (EF BF BE, EF BF BF): a
      " legacy long text through a broken codepage conversion carries them,
      " and the XMLView parser refuses the whole document for one of them
      TRY.
          temp65 = `000102030405060708` && `0B0C` && `0E0F101112131415161718191A1B1C1D1E1F`
&& `EFBFBE` && `EFBFBF`.
          gv_xml_escape_controls = conv_get_string_by_xstring(
              temp65 ).
        CATCH zabapdoc_cx_adoc_pdf_error.
          " No codepage API here (UNSUPPORTED_CODEPAGE_API). Degrade instead of
          " failing: the set stays empty, the CA scan below then matches no
          " control character and the drop loop never runs, while `&`, `<`, `>`,
          " `"`, newline, CR and tab are escaped exactly as before. Dropping
          " those 30 exotic bytes is a repair for legacy long texts, not a
          " correctness requirement of the view - so losing it must not cost
          " the render. Before this, a missing class raised out of the utility
          " and took down every view on the first escape of the process.
          CLEAR gv_xml_escape_controls.
      ENDTRY.
      gv_xml_escape_specials = |&<>"{ cv_char_util_newline }{ cv_char_util_cr_lf(1) }{ cv_char_util_horizontal_tab }| &&
          gv_xml_escape_controls.
    ENDIF.
    result = val.
    IF result NA gv_xml_escape_specials.
      RETURN.
    ENDIF.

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
    result = replace( val  = result
                      sub  = `"`
                      with = `&quot;`
                      occ  = 0 ).
    " whitespace as character references - a literal LF/CR/TAB in an attribute
    " value is turned into a plain space by XML attribute-value normalization,
    " so line breaks (e.g. a two-line noDataText) would silently disappear
    result = replace( val  = result
                      sub  = cv_char_util_newline
                      with = `&#xA;`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = cv_char_util_cr_lf(1)
                      with = `&#xD;`
                      occ  = 0 ).
    result = replace( val  = result
                      sub  = cv_char_util_horizontal_tab
                      with = `&#x9;`
                      occ  = 0 ).

    " what is left of the control range is illegal in XML 1.0 outright -
    " U+0000-U+0008, U+000B, U+000C, U+000E-U+001F cannot even be written
    " as character references, and UI5's XMLView parser rejects the whole
    " document over one such byte (a form feed or record separator out of a
    " legacy long text blanks the view). They carry no meaning in an
    " attribute value, so they are dropped. Only reached for a value that
    " passed the CA scan above - see gv_xml_escape_specials
    IF result CA gv_xml_escape_controls.
      " one replace per character, no regex: [[:cntrl:]] is not a class every
      " runtime this code runs on knows (the transpiled one left every byte
      " in place), and this branch is the rare one
      lv_off = 0.
      lv_len = strlen( gv_xml_escape_controls ).
      WHILE lv_off < lv_len.
        result = replace( val  = result
                          sub  = gv_xml_escape_controls+lv_off(1)
                          with = ``
                          occ  = 0 ).
        lv_off = lv_off + 1.
      ENDWHILE.
    ENDIF.

  ENDMETHOD.

  METHOD num_round.

    DATA lv_factor TYPE decfloat34 VALUE 1.
    DATA lv_sign TYPE decfloat34 VALUE 1.
    DATA lv_abs TYPE decfloat34.
    DATA lv_rounded TYPE decfloat34.
    DATA lv_half TYPE decfloat34 VALUE '0.5'.
    DATA temp66 TYPE string.
    DATA lv_mode TYPE string.
    DATA lv_frac TYPE decfloat34.

    DO decimals TIMES.
      lv_factor = lv_factor * 10.
    ENDDO.

    IF val < 0.
      lv_sign = -1.
    ENDIF.

    lv_abs = val * lv_sign * lv_factor.
    temp66 = mode.
    lv_mode = to_upper( temp66 ).

    lv_rounded = trunc( lv_abs ).

    lv_frac = frac( lv_abs ).

    CASE lv_mode.
      WHEN `UP`.
        IF lv_frac > 0.
          lv_rounded = lv_rounded + 1.
        ENDIF.
      WHEN `DOWN`.
        " truncation is already rounding toward zero
      WHEN `CEILING`.
        " toward plus infinity: away from zero for a positive value only
        IF lv_frac > 0 AND lv_sign > 0.
          lv_rounded = lv_rounded + 1.
        ENDIF.
      WHEN `FLOOR`.
        " toward minus infinity: away from zero for a negative value only
        IF lv_frac > 0 AND lv_sign < 0.
          lv_rounded = lv_rounded + 1.
        ENDIF.
      WHEN `HALF_DOWN`.
        IF lv_frac > lv_half.
          lv_rounded = lv_rounded + 1.
        ENDIF.
      WHEN `HALF_EVEN`.
        " the tie goes to the even neighbour
        IF lv_frac > lv_half
            OR ( lv_frac = lv_half AND frac( lv_rounded / 2 ) <> 0 ).
          lv_rounded = lv_rounded + 1.
        ENDIF.
      WHEN OTHERS.
        IF lv_frac >= lv_half.
          lv_rounded = lv_rounded + 1.
        ENDIF.
    ENDCASE.

    " no minus sign on a result that rounded to zero
    IF lv_rounded = 0.
      result = 0.
      RETURN.
    ENDIF.

    result = lv_rounded * lv_sign / lv_factor.

  ENDMETHOD.

  METHOD cur_get_decimals.

    " one answer to one question: this method had a read of its own that
    " said two for every currency where the table cannot be read, while
    " currency_get_decimals answers from ISO 4217 there (JPY 0, KWD 3)
    result = currency_get_decimals( val ).

  ENDMETHOD.

  METHOD cur_amount_to_external.

    DATA lv_dec LIKE decimals.
    DATA lv_factor TYPE decfloat34 VALUE 1.
    lv_dec = decimals.
    IF lv_dec < 0.
      lv_dec = cur_get_decimals( currency ).
    ENDIF.


    IF lv_dec < 2.
      DO 2 - lv_dec TIMES.
        lv_factor = lv_factor * 10.
      ENDDO.
      result = val * lv_factor.
    ELSEIF lv_dec > 2.
      DO lv_dec - 2 TIMES.
        lv_factor = lv_factor * 10.
      ENDDO.
      result = val / lv_factor.
    ELSE.
      result = val * lv_factor.
    ENDIF.

  ENDMETHOD.

  METHOD conv_get_text_by_user.

    DATA lv_value    TYPE decfloat34.
    DATA lv_rounded  TYPE decfloat34.
    DATA lv_decimals TYPE i.
    DATA lv_text     TYPE string.
    DATA lr_number   TYPE REF TO data.

    " typed numeric: the format NUMBER = is checked statically, not for TYPE any
    FIELD-SYMBOLS <number> TYPE p.

    DATA lv_kind TYPE string.
      DATA lv_date TYPE d.
      DATA lv_time TYPE t.
      DATA lv_dot TYPE i.
    lv_kind = rtti_get_type_kind( val ).

    IF lv_kind = cv_typedescr_typekind_date.
      lv_date = val.
      IF lv_date IS NOT INITIAL.
        result = |{ lv_date DATE = USER }|.
      ENDIF.
      RETURN.
    ENDIF.

    IF lv_kind = cv_typedescr_typekind_time.
      lv_time = val.
      result = |{ lv_time TIME = USER }|.
      RETURN.
    ENDIF.

    " a number, or a text that is one: what is no number stays as it is.
    " A string of blanks is as empty as a text field of blanks - converted,
    " it is the number 0 and was shown as `0`
    IF lv_kind = cv_typedescr_typekind_char OR lv_kind = cv_typedescr_typekind_string.
      lv_text = val.
      IF lv_text CO ` `.
        RETURN.
      ENDIF.
    ENDIF.
    TRY.
        lv_value = val.
      CATCH cx_root.
        result = |{ val }|.
        RETURN.
    ENDTRY.

    lv_decimals = decimals.
    IF currency IS NOT INITIAL.
      lv_value = cur_amount_to_external( val      = lv_value
                                         currency = currency ).
      IF lv_decimals < 0.
        lv_decimals = cur_get_decimals( currency ).
      ENDIF.
    ELSEIF unit IS NOT INITIAL AND lv_decimals < 0.
      lv_decimals = unit_get_decimals( unit ).
    ENDIF.

    IF lv_decimals < 0.
      " as many decimals as the value has, without the zeros at its end
      lv_text = |{ lv_value }|.
      lv_dot = find( val = lv_text
                           sub = `.` ).
      lv_decimals = 0.
      IF lv_dot >= 0 AND find( val = lv_text
                               sub = `E` ) < 0.
        lv_decimals = strlen( lv_text ) - lv_dot - 1.
      ENDIF.
    ENDIF.
    IF lv_decimals > 14.
      lv_decimals = 14.
    ENDIF.

    " a packed number of that many decimals: NUMBER = USER shows all of
    " them, with the separators of the user. It has 31 digits: a number
    " with more of them (20 digits and 14 decimals) does not fit and comes
    " back as it is, instead of leaving as an overflow. Rounded into a
    " variable of the same type first: an overflow while a RETURNING value
    " is handed over to its target is a runtime error no CATCH reaches
    CREATE DATA lr_number TYPE p LENGTH 16 DECIMALS lv_decimals.
    ASSIGN lr_number->* TO <number>.
    TRY.
        lv_rounded = num_round( val      = lv_value
                                decimals = lv_decimals ).
        <number> = lv_rounded.
        result = |{ <number> NUMBER = USER }|.
      CATCH cx_root.
        result = |{ lv_value }|.
    ENDTRY.

  ENDMETHOD.

  METHOD currency_get_decimals.

    DATA lr_row TYPE REF TO data.
    FIELD-SYMBOLS <row>  TYPE any.
    FIELD-SYMBOLS <comp> TYPE any.
    DATA lv_key TYPE string.
          DATA lv_tab TYPE string.

    result = 2.
    lv_key = to_upper( c_trim( currency ) ).
    IF lv_key IS INITIAL.
      RETURN.
    ENDIF.

    TRY.
        IF check_abap_cloud( ) = abap_true.
          lv_tab = `I_CURRENCY`.
        ELSE.
          lv_tab = `TCURX`.
        ENDIF.
        CREATE DATA lr_row TYPE (lv_tab).
        ASSIGN lr_row->* TO <row>.
        IF check_abap_cloud( ) = abap_true.
          SELECT SINGLE *
            FROM (lv_tab) INTO CORRESPONDING FIELDS OF <row>
            WHERE currency = lv_key.
        ELSE.
          SELECT SINGLE *
            FROM (lv_tab) INTO CORRESPONDING FIELDS OF <row>
            WHERE currkey = lv_key.
        ENDIF.
        IF sy-subrc <> 0.
          RETURN.
        ENDIF.
        ASSIGN COMPONENT `DECIMALS` OF STRUCTURE <row> TO <comp>.
        IF <comp> IS NOT ASSIGNED.
          ASSIGN COMPONENT `CURRDEC` OF STRUCTURE <row> TO <comp>.
        ENDIF.
        IF <comp> IS ASSIGNED.
          result = <comp>.
        ENDIF.
      CATCH cx_root.
        " no table to read (not released, not there): ISO 4217
        result = currency_iso_decimals( lv_key ).
    ENDTRY.

  ENDMETHOD.

  METHOD currency_iso_decimals.

    CASE currency.
      WHEN `BIF` OR `CLP` OR `DJF` OR `GNF` OR `ISK` OR `JPY` OR `KMF` OR `KRW` OR `PYG`
          OR `RWF` OR `UGX` OR `UYI` OR `VND` OR `VUV` OR `XAF` OR `XOF` OR `XPF`.
        result = 0.
      WHEN `BHD` OR `IQD` OR `JOD` OR `KWD` OR `LYD` OR `OMR` OR `TND`.
        result = 3.
      WHEN OTHERS.
        result = 2.
    ENDCASE.

  ENDMETHOD.

  METHOD unit_get_decimals.

    DATA lr_row TYPE REF TO data.
    FIELD-SYMBOLS <row>  TYPE any.
    FIELD-SYMBOLS <comp> TYPE any.
    DATA lv_key TYPE string.
          DATA lv_tab TYPE string.

    result = -1.
    lv_key = to_upper( c_trim( unit ) ).
    IF lv_key IS INITIAL.
      RETURN.
    ENDIF.

    TRY.
        IF check_abap_cloud( ) = abap_true.
          lv_tab = `I_UNITOFMEASURE`.
        ELSE.
          lv_tab = `T006`.
        ENDIF.
        CREATE DATA lr_row TYPE (lv_tab).
        ASSIGN lr_row->* TO <row>.
        IF check_abap_cloud( ) = abap_true.
          SELECT SINGLE *
            FROM (lv_tab) INTO CORRESPONDING FIELDS OF <row>
            WHERE unitofmeasure = lv_key.
        ELSE.
          SELECT SINGLE *
            FROM (lv_tab) INTO CORRESPONDING FIELDS OF <row>
            WHERE msehi = lv_key.
        ENDIF.
        IF sy-subrc <> 0.
          RETURN.
        ENDIF.
        " the decimals for display - the view names them one way, T006 another
        ASSIGN COMPONENT `UNITOFMEASUREDSPNMBROFDCMLS` OF STRUCTURE <row> TO <comp>.
        IF <comp> IS NOT ASSIGNED.
          ASSIGN COMPONENT `DECAN` OF STRUCTURE <row> TO <comp>.
        ENDIF.
        IF <comp> IS ASSIGNED.
          result = <comp>.
        ENDIF.
      CATCH cx_root ##NO_HANDLER.
        " no table to read - unknown
    ENDTRY.

  ENDMETHOD.

  METHOD hash_calculate.

    " a string, as IF_ALGORITHM is typed: a dynamic call does not convert its
    " actual parameters, and a C field there is CX_SY_DYN_CALL_ILLEGAL_TYPE
    DATA lv_class TYPE string.
    DATA lv_alg   TYPE string.
    DATA lv_data  TYPE string.

    lv_alg = to_upper( c_trim( algorithm ) ).
    lv_data = val.

    TRY.
        lv_class = `CL_ABAP_MESSAGE_DIGEST`.
        CALL METHOD (lv_class)=>(`CALCULATE_HASH_FOR_CHAR`)
          EXPORTING
            if_algorithm  = lv_alg
            if_data       = lv_data
          IMPORTING
            ef_hashstring = result.
      CATCH cx_root.
        x_raise( `HASH_CALCULATION_FAILED` ).
    ENDTRY.

  ENDMETHOD.

  METHOD hash_calculate_raw.

    " a string, as IF_ALGORITHM is typed: a dynamic call does not convert its
    " actual parameters, and a C field there is CX_SY_DYN_CALL_ILLEGAL_TYPE
    DATA lv_class TYPE string.
    DATA lv_alg   TYPE string.

    lv_alg = to_upper( c_trim( algorithm ) ).
    TRY.
        lv_class = `CL_ABAP_MESSAGE_DIGEST`.
        CALL METHOD (lv_class)=>(`CALCULATE_HASH_FOR_RAW`)
          EXPORTING
            if_algorithm   = lv_alg
            if_data        = val
          IMPORTING
            ef_hashxstring = result.
      CATCH cx_root.
        x_raise( `HASH_CALCULATION_FAILED` ).
    ENDTRY.

  ENDMETHOD.

  METHOD check_msg_container.

    DATA lv_kind TYPE string.
    DATA temp5 TYPE xsdboolean.
    lv_kind = rtti_get_type_kind( val ).
    temp5 = boolc( lv_kind = cl_abap_datadescr=>typekind_table
OR lv_kind = cl_abap_datadescr=>typekind_struct1
OR lv_kind = cl_abap_datadescr=>typekind_struct2
OR lv_kind = cl_abap_datadescr=>typekind_oref ).
    result = temp5.

  ENDMETHOD.

  METHOD msg_get_by_oref_attri.

    FIELD-SYMBOLS <comp> TYPE any.
    DATA lt_attri_o TYPE abap_attrdescr_tab.
    DATA temp67 LIKE LINE OF lt_attri_o.
    DATA ls_attri_o LIKE REF TO temp67.

    result = is_msg.
    lt_attri_o = rtti_get_t_attri_by_oref( io_obj ).
    " a constant is the class's, not this message's: one named TYPE or TEXT
    " replaced the severity and the text the exception itself gives
    LOOP AT lt_attri_o REFERENCE INTO ls_attri_o "#EC CI_SORTSEQ
         WHERE visibility  = cv_objectdescr_public
           AND is_constant = abap_false.
      " UNASSIGN + IS ASSIGNED, not sy-subrc - the loop-carried case (see
      " error_get_attributes). Here a stale 0 maps the PREVIOUS attribute's
      " value onto this one's name, i.e. a message id, number or placeholder
      " taken from the wrong attribute
      UNASSIGN <comp>.
      ASSIGN io_obj->(ls_attri_o->name) TO <comp>.
      IF <comp> IS NOT ASSIGNED.
        CONTINUE.
      ENDIF.
      " an attribute that holds nothing says nothing: an exception class
      " with a public attribute TEXT or TYPE it does not fill (the text
      " comes from its T100 key or text id) lost the get_text( ) and the
      " severity handed in with is_msg to that empty value - a message box
      " with no text. A part nothing was handed in for stays initial either
      " way
      IF <comp> IS INITIAL.
        CONTINUE.
      ENDIF.
      result = msg_map( name = ls_attri_o->name
                        val  = <comp>
                        msg  = result ).
    ENDLOOP.

  ENDMETHOD.

  METHOD msg_get_internal_tab.

    " the RAP shape is a property of the ROW TYPE: decided on the first
    " structured row and handed down, not asked of every row - the check
    " describes every table component of a row, which a business table of a
    " few thousand rows paid a few thousand times before the box even
    " decided it carries no message at all.
    " And so is "can a row carry a message": a row type without any of the
    " components msg_map looks for maps to an entry with nothing in it, row
    " by row - thousands of empty entries for a business table handed to a
    " message box, which every reader drops again before the data renderer
    " shows the first hundred rows. Such a table has no messages, and says
    " so before its first row is mapped
    DATA lv_rap LIKE abap_false.
    DATA lv_first LIKE abap_true.
    FIELD-SYMBOLS <row> TYPE ANY.
        DATA lv_row_kind TYPE string.
    lv_rap = abap_false.
    lv_first = abap_true.
    LOOP AT it_tab ASSIGNING <row>.
      IF lv_first = abap_true.
        lv_first = abap_false.
        lv_row_kind = rtti_get_type_kind( <row> ).
        IF lv_row_kind = cl_abap_datadescr=>typekind_struct1
            OR lv_row_kind = cl_abap_datadescr=>typekind_struct2.
          lv_rap = check_is_rap_struct( <row> ).
          IF lv_rap = abap_false AND msg_check_struct( <row> ) = abap_false.
            RETURN.
          ENDIF.
        ENDIF.
      ENDIF.
      IF lv_rap = abap_true AND <row> IS NOT INITIAL.
        INSERT LINES OF msg_get_rap( <row> ) INTO TABLE result.
      ELSE.
        INSERT LINES OF msg_get_internal( val          = <row>
                                          iv_check_rap = abap_false ) INTO TABLE result.
      ENDIF.
    ENDLOOP.

  ENDMETHOD.

  METHOD rtti_check_class_impl_intf.

    DATA lo_typedescr  TYPE REF TO cl_abap_typedescr.
    DATA lo_classdescr TYPE REF TO cl_abap_classdescr.
    DATA lv_class      TYPE string.
    DATA lv_intf       TYPE string.
    FIELD-SYMBOLS <ls_hit> TYPE zabapdoc_cl_adoc_pdf_context=>ty_s_class_impl_intf.
          DATA temp68 LIKE sy-subrc.
          DATA temp6 TYPE xsdboolean.
    DATA temp69 TYPE zabapdoc_cl_adoc_pdf_context=>ty_s_class_impl_intf.

    " cached per pair - see gt_class_impl_intf at the declaration
    lv_class = to_upper( class ).
    lv_intf  = to_upper( intf ).

    READ TABLE gt_class_impl_intf WITH KEY name = lv_class intf = lv_intf ASSIGNING <ls_hit>.
    IF <ls_hit> IS ASSIGNED.
      result = <ls_hit>-result.
      RETURN.
    ENDIF.

    " ONE describe: the non-functional form answers "no such class" with
    " sy-subrc rather than an exception, so the separate existence check
    " that used to run first (its own describe of the same class) is not
    " needed here
    TRY.
        cl_abap_classdescr=>describe_by_name( EXPORTING p_name          = lv_class
                                              RECEIVING p_descr_ref     = lo_typedescr
                                              EXCEPTIONS type_not_found = 1 ).
        IF sy-subrc = 0.
          " an interface or a data type carries the name too - the cast is
          " what says "class", and a failed one is a plain abap_false
          lo_classdescr ?= lo_typedescr.
          " a handful of rows per class - the read is not the cost here
          READ TABLE lo_classdescr->interfaces WITH KEY name = lv_intf TRANSPORTING NO FIELDS.
          temp68 = sy-subrc.
          temp6 = boolc( temp68 = 0 ).
          result = temp6. "#EC CI_SORTSEQ
        ENDIF.

      CATCH cx_sy_move_cast_error ##NO_HANDLER.
        " an interface or a data type - no class, a plain abap_false
      CATCH cx_root.
        " the descriptor failed - not cached, so a class fixed meanwhile is
        " checked anew; rtti_get_class_load_error( ) says why
        RETURN.
    ENDTRY.

    CLEAR temp69.
    temp69-name = lv_class.
    temp69-intf = lv_intf.
    temp69-result = result.
    INSERT temp69 INTO TABLE gt_class_impl_intf.

  ENDMETHOD.

  METHOD rtti_get_class_load_error.

    DATA lo_typedescr TYPE REF TO cl_abap_typedescr.

    TRY.
        cl_abap_classdescr=>describe_by_name( EXPORTING p_name          = to_upper( class )
                                              RECEIVING p_descr_ref     = lo_typedescr
                                              EXCEPTIONS type_not_found = 1 ).
        IF sy-subrc <> 0.
          " no such type at all - that is no load error
          CLEAR result.
        ENDIF.
      CATCH cx_root INTO result ##NO_HANDLER.
    ENDTRY.

  ENDMETHOD.

  METHOD rtti_get_ref_type_name.

    DATA lo_refdescr TYPE REF TO cl_abap_refdescr.
        DATA lx TYPE REF TO cx_root.

    TRY.
        " the relative name, not the absolute one: `\INTERFACE=ZIF_ANY` on a
        " system, `\CLASS=ZIF_ANY` in the transpiled runtime - the relative
        " name is `ZIF_ANY` on both
        lo_refdescr ?= cl_abap_typedescr=>describe_by_data( val ).
        result = lo_refdescr->get_referenced_type( )->get_relative_name( ).
      CATCH cx_root INTO lx.
        " not a reference variable - a programming error at the caller
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
          EXPORTING
            val      = `RTTI_NOT_AN_OBJECT_REFERENCE`
            previous = lx.
    ENDTRY.

  ENDMETHOD.

  METHOD time_get_iso_by_stamp.

    " the statements of ajson's format_timestamp, unchanged - the zone as
    " a C(6) constant, the date and the time initial before the
    " conversion, which leaves them alone for a time stamp it refuses
    CONSTANTS lc_utc TYPE c LENGTH 6 VALUE 'UTC'.

    DATA lv_date TYPE d.
    DATA lv_time TYPE t.

    CONVERT TIME STAMP val TIME ZONE lc_utc
      INTO DATE lv_date TIME lv_time.

    result = |{ lv_date+0(4) }-{ lv_date+4(2) }-{ lv_date+6(2) }T{ lv_time+0(2) }:{ lv_time+2(2) }:{ lv_time+4(2) }Z|.

  ENDMETHOD.

  METHOD time_get_iso_by_stampl.

    " the statements of ajson's format_timestampl, unchanged - see
    " time_get_iso_by_stamp; the fraction is taken from the rendered
    " number, not computed
    CONSTANTS lc_utc TYPE c LENGTH 6 VALUE 'UTC'.

    DATA lv_date TYPE d.
    DATA lv_time TYPE t.
    DATA lv_frac TYPE string.
    DATA lv_int  TYPE string.

    CONVERT TIME STAMP val TIME ZONE lc_utc
      INTO DATE lv_date TIME lv_time.

    SPLIT |{ val }| AT `.` INTO lv_int lv_frac.
    lv_frac = shift_right( val = lv_frac
                           sub = `0` ).
    lv_frac = shift_left( val = lv_frac
                          sub = ` ` ).
    IF lv_frac IS INITIAL.
      lv_frac = `0`.
    ENDIF.

    result = |{ lv_date+0(4) }-{ lv_date+4(2) }-{ lv_date+6(2) }T{ lv_time+0(2) }:{ lv_time+2(2) }:{ lv_time+4(2) }| &&
             |.{ lv_frac }Z|.

  ENDMETHOD.

  METHOD barcode_gs1_parse.

    DATA lv_gs TYPE string.
    DATA lv_value TYPE string.
    DATA lv_ai TYPE string.

    DATA temp70 TYPE xstring.
    DATA temp71 TYPE string.
    DATA lv_val LIKE temp71.
    DATA temp72 TYPE string.
    DATA lv_sep LIKE temp72.
    DATA temp73 TYPE d.
    DATA lv_ref_date LIKE temp73.
      TYPES temp1 TYPE STANDARD TABLE OF string WITH DEFAULT KEY.
DATA lt_part TYPE temp1.
      DATA lv_part LIKE LINE OF lt_part.
        DATA lv_close TYPE i.
        DATA ls_rule TYPE zabapdoc_cl_adoc_pdf_context=>ty_s_gs1_rule.
    DATA lv_len TYPE i.
    DATA lv_pos TYPE i.
      DATA lv_rest TYPE string.
      DATA lv_data TYPE string.
        DATA lv_end TYPE i.
    temp70 = `1D`.
    lv_gs = conv_get_string_by_xstring( temp70 ).
    temp71 = val.
    lv_val = temp71.
    temp72 = separator.
    lv_sep = temp72.
    IF lv_sep IS NOT INITIAL.
      lv_val = replace( val  = lv_val
                        sub  = lv_sep
                        with = lv_gs
                        occ  = 0 ).
    ENDIF.
    " scanners in keyboard mode end the scan with CR/LF
    lv_val = replace( val  = lv_val
                      sub  = cv_char_util_cr_lf
                      with = ``
                      occ  = 0 ).
    lv_val = replace( val  = lv_val
                      sub  = cv_char_util_newline
                      with = ``
                      occ  = 0 ).
    lv_val = c_trim( lv_val ).

    " symbology identifier: ]C1 GS1-128, ]e0 DataBar, ]d2 DataMatrix, ]Q3 QR
    IF strlen( lv_val ) >= 3 AND lv_val(1) = `]`.
      lv_val = substring( val = lv_val
                          off = 3 ).
    ENDIF.

    IF ref_date IS INITIAL.
      temp73 = sy-datum.
    ELSE.
      temp73 = ref_date.
    ENDIF.
    lv_ref_date = temp73.

    IF strlen( lv_val ) > 0 AND lv_val(1) = `(`.

      " human-readable form (AI)value(AI)value
      SPLIT lv_val AT `(` INTO TABLE lt_part.
      LOOP AT lt_part INTO lv_part.
        IF lv_part IS INITIAL.
          CONTINUE.
        ENDIF.
        lv_close = find( val = lv_part
                               sub = `)` ).
        IF lv_close <= 0.
          RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
            EXPORTING
              val = |GS1: missing closing bracket after ({ lv_part }|.
        ENDIF.
        lv_ai = lv_part(lv_close).
        lv_value = substring( val = lv_part
                              off = lv_close + 1 ).
        lv_value = replace( val  = lv_value
                            sub  = lv_gs
                            with = ``
                            occ  = 0 ).
        ls_rule = barcode_gs1_find_rule( lv_ai ).
        IF ls_rule IS INITIAL OR ls_rule-ai_len <> strlen( lv_ai ) OR lv_ai CN `0123456789`.
          RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
            EXPORTING
              val = |GS1: unknown application identifier ({ lv_ai })|.
        ENDIF.
        IF ls_rule-var = abap_false AND strlen( lv_value ) <> ls_rule-len.
          RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
            EXPORTING
              val = |GS1: AI ({ lv_ai }) needs exactly { ls_rule-len } characters|.
        ENDIF.
        INSERT barcode_gs1_get_element( rule        = ls_rule
                                        ai          = lv_ai
                                        value       = lv_value
                                        check_digit = check_digit
                                        ref_date    = lv_ref_date ) INTO TABLE result.
      ENDLOOP.
      RETURN.

    ENDIF.

    lv_len = strlen( lv_val ).
    lv_pos = 0.
    WHILE lv_pos < lv_len.

      " a separator at the start (FNC1 sent as GS) or after a fixed-length
      " field is allowed and carries no data
      IF substring( val = lv_val
                    off = lv_pos
                    len = 1 ) = lv_gs.
        lv_pos = lv_pos + 1.
        CONTINUE.
      ENDIF.

      lv_rest = substring( val = lv_val
                                 off = lv_pos ).
      ls_rule = barcode_gs1_find_rule( lv_rest ).
      IF ls_rule IS INITIAL OR strlen( lv_rest ) < ls_rule-ai_len.
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
          EXPORTING
            val = |GS1: unknown application identifier at position { lv_pos + 1 }: { c_truncate( val = lv_rest
                                                                                              max = 8 ) }|.
      ENDIF.
      lv_ai = lv_rest(ls_rule-ai_len).
      IF lv_ai CN `0123456789`.
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
          EXPORTING
            val = |GS1: unknown application identifier ({ lv_ai })|.
      ENDIF.
      lv_data = substring( val = lv_rest
                                 off = ls_rule-ai_len ).

      IF ls_rule-var = abap_false.
        IF strlen( lv_data ) < ls_rule-len.
          RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
            EXPORTING
              val = |GS1: AI ({ lv_ai }) needs { ls_rule-len } characters, only { strlen( lv_data ) } left|.
        ENDIF.
        lv_value = lv_data(ls_rule-len).
      ELSE.
        lv_end = find( val = lv_data
                             sub = lv_gs ).
        IF lv_end < 0.
          lv_value = lv_data.
        ELSE.
          lv_value = lv_data(lv_end).
        ENDIF.
      ENDIF.

      INSERT barcode_gs1_get_element( rule        = ls_rule
                                      ai          = lv_ai
                                      value       = lv_value
                                      check_digit = check_digit
                                      ref_date    = lv_ref_date ) INTO TABLE result.
      lv_pos = lv_pos + ls_rule-ai_len + strlen( lv_value ).

    ENDWHILE.

  ENDMETHOD.

  METHOD barcode_gs1_get_element.

    DATA lv_len TYPE i.
    DATA lv_key LIKE value.
    lv_len = strlen( value ).
    IF lv_len = 0.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
        EXPORTING
          val = |GS1: AI ({ ai }) has no value|.
    ENDIF.
    IF lv_len > rule-len.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
        EXPORTING
          val = |GS1: AI ({ ai }) allows at most { rule-len } characters, got { lv_len }|.
    ENDIF.
    IF lv_len < rule-min.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
        EXPORTING
          val = |GS1: AI ({ ai }) needs at least { rule-min } characters, got { lv_len }|.
    ENDIF.
    IF rule-numeric = abap_true AND value CN `0123456789`.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
        EXPORTING
          val = |GS1: AI ({ ai }) allows digits only: { value }|.
    ENDIF.
    lv_key = value.
    IF rule-key_len > 0.
      lv_key = value(rule-key_len).
    ENDIF.
    IF rule-check = abap_true AND check_digit = abap_true AND check_is_gs1_check_digit( lv_key ) = abap_false.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
        EXPORTING
          val = |GS1: wrong check digit in AI ({ ai }): { value }|.
    ENDIF.

    result-ai    = ai.
    result-title = rule-title.
    result-value = value.
    IF rule-decimals = abap_true.
      result-decimals = substring( val = ai
                                   off = 3
                                   len = 1 ).
    ENDIF.
    IF rule-is_date = abap_true.
      result-date = barcode_gs1_get_date( val      = value
                                          ref_date = ref_date ).
    ENDIF.

  ENDMETHOD.

  METHOD barcode_gs1_get_date.

    DATA lv_next TYPE d.

    DATA temp74 TYPE i.
    DATA lv_yy LIKE temp74.
    DATA temp75 TYPE i.
    DATA lv_mm LIKE temp75.
    DATA temp76 TYPE i.
    DATA lv_dd LIKE temp76.
    DATA temp77 TYPE i.
    DATA lv_ref_year LIKE temp77.
    DATA lv_century TYPE i.
    DATA lv_diff TYPE i.
    DATA lv_year TYPE i.
    DATA temp78 TYPE d.
    DATA lv_last LIKE temp78.
    DATA temp79 TYPE i.
    DATA lv_last_day LIKE temp79.
    temp74 = val(2).
    lv_yy = temp74.
    temp75 = val+2(2).
    lv_mm = temp75.
    temp76 = val+4(2).
    lv_dd = temp76.

    " GS1 General Specifications 7.12: a year more than 50 years ahead is in
    " the past century, one more than 49 years back in the next century
    temp77 = ref_date(4).
    lv_ref_year = temp77.
    lv_century = lv_ref_year - lv_ref_year MOD 100.
    lv_diff = lv_yy - lv_ref_year MOD 100.
    IF lv_diff >= 51.
      lv_century = lv_century - 100.
    ELSEIF lv_diff <= -50.
      lv_century = lv_century + 100.
    ENDIF.
    lv_year = lv_century + lv_yy.

    IF lv_mm < 1 OR lv_mm > 12.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
        EXPORTING
          val = |GS1: invalid date { val }|.
    ENDIF.

    " last day of the month = first day of the next month - 1
    IF lv_mm = 12.
      lv_next = |{ lv_year + 1 WIDTH = 4 ALIGN = RIGHT PAD = `0` }0101|.
    ELSE.
      lv_next = |{ lv_year WIDTH = 4 ALIGN = RIGHT PAD = `0` }{ lv_mm + 1 WIDTH = 2 ALIGN = RIGHT PAD = `0` }01|.
    ENDIF.
    temp78 = lv_next - 1.
    lv_last = temp78.
    temp79 = lv_last+6(2).
    lv_last_day = temp79.

    IF lv_dd = 0.
      result = lv_last.
    ELSEIF lv_dd > lv_last_day.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
        EXPORTING
          val = |GS1: invalid date { val }|.
    ELSE.
      result = |{ lv_year WIDTH = 4 ALIGN = RIGHT PAD = `0` }{ val+2(4) }|.
    ENDIF.

  ENDMETHOD.

  METHOD barcode_gs1_build.

    DATA lv_need_sep TYPE abap_bool.

    DATA temp80 TYPE string.
    DATA lv_sep LIKE temp80.
      DATA temp81 TYPE xstring.
    DATA ls_gs1 LIKE LINE OF t_gs1.
      DATA ls_rule TYPE zabapdoc_cl_adoc_pdf_context=>ty_s_gs1_rule.
      DATA temp82 TYPE i.
      DATA lv_key_len LIKE temp82.
      DATA temp7 TYPE xsdboolean.
    temp80 = separator.
    lv_sep = temp80.
    IF lv_sep IS INITIAL.
      temp81 = `1D`.
      lv_sep = conv_get_string_by_xstring( temp81 ).
    ENDIF.

    LOOP AT t_gs1 INTO ls_gs1.
      ls_rule = barcode_gs1_find_rule( ls_gs1-ai ).
      " a GDTI, GCN or GRAI may end with its key; behind the key of an ITIP
      " more has to follow, so one digit too few says nothing there
      IF ls_rule-key_len = 0.
        temp82 = ls_rule-len.
      ELSEIF ls_rule-var = abap_true.
        temp82 = ls_rule-key_len.
      ELSE.
        CLEAR temp82.
      ENDIF.
      lv_key_len = temp82.
      IF check_digit = abap_true AND ls_rule-check = abap_true AND ls_rule-ai_len = strlen( ls_gs1-ai )
          AND strlen( ls_gs1-value ) = lv_key_len - 1 AND ls_gs1-value CO `0123456789`.
        ls_gs1-value = ls_gs1-value && barcode_gs1_calc_check_digit( ls_gs1-value ).
      ENDIF.
      IF human_readable = abap_true.
        result = |{ result }({ ls_gs1-ai }){ ls_gs1-value }|.
        CONTINUE.
      ENDIF.
      IF ls_rule IS INITIAL OR ls_rule-ai_len <> strlen( ls_gs1-ai ).
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
          EXPORTING
            val = |GS1: unknown application identifier ({ ls_gs1-ai })|.
      ENDIF.
      IF lv_need_sep = abap_true.
        result = result && lv_sep.
      ENDIF.
      result = result && ls_gs1-ai && ls_gs1-value.
      " GS1 General Specifications 7.8.5: only the AIs that start with these
      " two digits go without a separator. A reader does not know the length
      " of any other, `(422)` with its three digits included
      temp7 = boolc( NOT ( ls_gs1-ai(2) BETWEEN `00` AND `04` OR ls_gs1-ai(2) BETWEEN `11` AND `20`
OR ls_gs1-ai(2) BETWEEN `31` AND `36` OR ls_gs1-ai(2) = `41` ) ).
      lv_need_sep = temp7.
    ENDLOOP.

  ENDMETHOD.

  METHOD barcode_gs1_calc_check_digit.

    DATA lv_sum TYPE i.

    DATA temp83 TYPE string.
    DATA lv_val TYPE string.
    DATA lv_weight TYPE i.
    DATA lv_pos TYPE i.
      DATA temp84 TYPE i.
    temp83 = val.
    lv_val = c_trim( temp83 ).
    IF lv_val IS INITIAL OR lv_val CN `0123456789`.
      RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
        EXPORTING
          val = |GS1: check digit needs digits only: { lv_val }|.
    ENDIF.

    " weights 3, 1, 3, 1, ... starting with the rightmost digit
    lv_weight = 3.
    lv_pos = strlen( lv_val ) - 1.
    WHILE lv_pos >= 0.
      temp84 = substring( val = lv_val
off = lv_pos
len = 1 ).
      lv_sum = lv_sum + temp84 * lv_weight.
      lv_weight = 4 - lv_weight.
      lv_pos = lv_pos - 1.
    ENDWHILE.

    result = |{ ( 10 - lv_sum MOD 10 ) MOD 10 }|.

  ENDMETHOD.

  METHOD check_is_gs1_check_digit.

    DATA temp85 TYPE string.
    DATA lv_val TYPE string.
    DATA lv_len TYPE i.
    DATA lv_body TYPE string.
    DATA lv_digit TYPE string.
    DATA temp8 TYPE xsdboolean.
    temp85 = val.
    lv_val = c_trim( temp85 ).
    lv_len = strlen( lv_val ).
    IF lv_len < 2 OR lv_val CN `0123456789`.
      result = abap_false.
      RETURN.
    ENDIF.

    lv_body = substring( val = lv_val
                               len = lv_len - 1 ).
    lv_digit = substring( val = lv_val
                                off = lv_len - 1 ).
    temp8 = boolc( barcode_gs1_calc_check_digit( lv_body ) = lv_digit ).
    result = temp8.

  ENDMETHOD.

  METHOD barcode_gs1_find_rule.
    DATA lv_len TYPE i.
        DATA lv_prefix TYPE string.

    IF gt_gs1_rule IS INITIAL.
      gt_gs1_rule = barcode_gs1_get_rules( ).
    ENDIF.

    " the longest prefix first: 4-digit AIs (7003), then the 3-digit ones and
    " the 3-digit prefixes of the measure AIs (310n), then the 2-digit AIs
    lv_len = 4.
    WHILE lv_len >= 2.
      IF strlen( val ) >= lv_len.
        lv_prefix = substring( val = val
                                     len = lv_len ).
        LOOP AT gt_gs1_rule INTO result WHERE prefix = lv_prefix.
          RETURN.
        ENDLOOP.
      ENDIF.
      lv_len = lv_len - 1.
    ENDWHILE.
    CLEAR result.

  ENDMETHOD.

  METHOD barcode_gs1_get_rules.

    " GS1 General Specifications, section 3 (application identifiers):
    " len = fixed length, or the maximum length with var = abap_true
    DATA temp86 TYPE zabapdoc_cl_adoc_pdf_context=>ty_t_gs1_rule.
    DATA temp87 LIKE LINE OF temp86.
    CLEAR temp86.
    CLEAR temp87.
    temp87-prefix = `00`.
    temp87-ai_len = 2.
    temp87-len = 18.
    temp87-numeric = abap_true.
    temp87-check = abap_true.
    temp87-title = `SSCC`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `01`.
    temp87-ai_len = 2.
    temp87-len = 14.
    temp87-numeric = abap_true.
    temp87-check = abap_true.
    temp87-title = `GTIN`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `02`.
    temp87-ai_len = 2.
    temp87-len = 14.
    temp87-numeric = abap_true.
    temp87-check = abap_true.
    temp87-title = `CONTENT`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `03`.
    temp87-ai_len = 2.
    temp87-len = 14.
    temp87-numeric = abap_true.
    temp87-check = abap_true.
    temp87-title = `MTO GTIN`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `10`.
    temp87-ai_len = 2.
    temp87-len = 20.
    temp87-var = abap_true.
    temp87-title = `BATCH/LOT`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `11`.
    temp87-ai_len = 2.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-is_date = abap_true.
    temp87-title = `PROD DATE`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `12`.
    temp87-ai_len = 2.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-is_date = abap_true.
    temp87-title = `DUE DATE`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `13`.
    temp87-ai_len = 2.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-is_date = abap_true.
    temp87-title = `PACK DATE`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `15`.
    temp87-ai_len = 2.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-is_date = abap_true.
    temp87-title = `BEST BEFORE or BEST BY`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `16`.
    temp87-ai_len = 2.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-is_date = abap_true.
    temp87-title = `SELL BY`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `17`.
    temp87-ai_len = 2.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-is_date = abap_true.
    temp87-title = `USE BY or EXPIRY`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `20`.
    temp87-ai_len = 2.
    temp87-len = 2.
    temp87-numeric = abap_true.
    temp87-title = `VARIANT`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `21`.
    temp87-ai_len = 2.
    temp87-len = 20.
    temp87-var = abap_true.
    temp87-title = `SERIAL`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `22`.
    temp87-ai_len = 2.
    temp87-len = 20.
    temp87-var = abap_true.
    temp87-title = `CPV`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `235`.
    temp87-ai_len = 3.
    temp87-len = 28.
    temp87-var = abap_true.
    temp87-title = `TPX`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `240`.
    temp87-ai_len = 3.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-title = `ADDITIONAL ID`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `241`.
    temp87-ai_len = 3.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-title = `CUST. PART No.`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `242`.
    temp87-ai_len = 3.
    temp87-len = 6.
    temp87-var = abap_true.
    temp87-numeric = abap_true.
    temp87-title = `MTO VARIANT`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `243`.
    temp87-ai_len = 3.
    temp87-len = 20.
    temp87-var = abap_true.
    temp87-title = `PCN`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `250`.
    temp87-ai_len = 3.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-title = `SECONDARY SERIAL`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `251`.
    temp87-ai_len = 3.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-title = `REF. TO SOURCE`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `253`.
    temp87-ai_len = 3.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-check = abap_true.
    temp87-key_len = 13.
    temp87-min = 13.
    temp87-title = `GDTI`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `254`.
    temp87-ai_len = 3.
    temp87-len = 20.
    temp87-var = abap_true.
    temp87-title = `GLN EXTENSION COMPONENT`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `255`.
    temp87-ai_len = 3.
    temp87-len = 25.
    temp87-var = abap_true.
    temp87-numeric = abap_true.
    temp87-check = abap_true.
    temp87-key_len = 13.
    temp87-min = 13.
    temp87-title = `GCN`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `30`.
    temp87-ai_len = 2.
    temp87-len = 8.
    temp87-var = abap_true.
    temp87-numeric = abap_true.
    temp87-title = `VAR. COUNT`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `310`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `NET WEIGHT (kg)`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `311`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `LENGTH (m)`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `312`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `WIDTH (m)`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `313`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `HEIGHT (m)`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `314`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `AREA (m2)`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `315`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `NET VOLUME (l)`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `316`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `NET VOLUME (m3)`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `320`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `NET WEIGHT (lb)`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `321`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `LENGTH (in)`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `322`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `LENGTH (ft)`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `323`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `LENGTH (yd)`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `324`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `WIDTH (in)`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `325`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `WIDTH (ft)`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `326`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `WIDTH (yd)`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `327`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `HEIGHT (in)`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `328`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `HEIGHT (ft)`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `329`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `HEIGHT (yd)`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `330`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `GROSS WEIGHT (kg)`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `331`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `LENGTH (m), log`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `332`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `WIDTH (m), log`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `333`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `HEIGHT (m), log`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `334`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `AREA (m2), log`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `335`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `VOLUME (l), log`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `336`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `VOLUME (m3), log`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `337`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `KG PER m2`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `340`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `GROSS WEIGHT (lb)`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `341`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `LENGTH (in), log`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `342`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `LENGTH (ft), log`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `343`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `LENGTH (yd), log`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `344`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `WIDTH (in), log`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `345`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `WIDTH (ft), log`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `346`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `WIDTH (yd), log`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `347`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `HEIGHT (in), log`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `348`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `HEIGHT (ft), log`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `349`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `HEIGHT (yd), log`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `350`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `AREA (in2)`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `351`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `AREA (ft2)`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `352`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `AREA (yd2)`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `353`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `AREA (in2), log`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `354`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `AREA (ft2), log`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `355`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `AREA (yd2), log`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `356`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `NET WEIGHT (t oz)`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `357`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `NET VOLUME (oz)`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `360`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `NET VOLUME (qt)`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `361`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `NET VOLUME (g)`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `362`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `VOLUME (qt), log`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `363`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `VOLUME (g), log`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `364`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `VOLUME (in3)`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `365`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `VOLUME (ft3)`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `366`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `VOLUME (yd3)`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `367`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `VOLUME (in3), log`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `368`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `VOLUME (ft3), log`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `369`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `VOLUME (yd3), log`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `37`.
    temp87-ai_len = 2.
    temp87-len = 8.
    temp87-var = abap_true.
    temp87-numeric = abap_true.
    temp87-title = `COUNT`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `390`.
    temp87-ai_len = 4.
    temp87-len = 15.
    temp87-var = abap_true.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `AMOUNT`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `391`.
    temp87-ai_len = 4.
    temp87-len = 18.
    temp87-var = abap_true.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-min = 4.
    temp87-title = `AMOUNT`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `392`.
    temp87-ai_len = 4.
    temp87-len = 15.
    temp87-var = abap_true.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `PRICE`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `393`.
    temp87-ai_len = 4.
    temp87-len = 18.
    temp87-var = abap_true.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-min = 4.
    temp87-title = `PRICE`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `394`.
    temp87-ai_len = 4.
    temp87-len = 4.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `PRCNT OFF`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `395`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-decimals = abap_true.
    temp87-title = `PRICE/UoM`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `400`.
    temp87-ai_len = 3.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-title = `ORDER NUMBER`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `401`.
    temp87-ai_len = 3.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-title = `GINC`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `402`.
    temp87-ai_len = 3.
    temp87-len = 17.
    temp87-numeric = abap_true.
    temp87-check = abap_true.
    temp87-title = `GSIN`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `403`.
    temp87-ai_len = 3.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-title = `ROUTE`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `410`.
    temp87-ai_len = 3.
    temp87-len = 13.
    temp87-numeric = abap_true.
    temp87-check = abap_true.
    temp87-title = `SHIP TO LOC`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `411`.
    temp87-ai_len = 3.
    temp87-len = 13.
    temp87-numeric = abap_true.
    temp87-check = abap_true.
    temp87-title = `BILL TO`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `412`.
    temp87-ai_len = 3.
    temp87-len = 13.
    temp87-numeric = abap_true.
    temp87-check = abap_true.
    temp87-title = `PURCHASE FROM`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `413`.
    temp87-ai_len = 3.
    temp87-len = 13.
    temp87-numeric = abap_true.
    temp87-check = abap_true.
    temp87-title = `SHIP FOR LOC`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `414`.
    temp87-ai_len = 3.
    temp87-len = 13.
    temp87-numeric = abap_true.
    temp87-check = abap_true.
    temp87-title = `LOC No.`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `415`.
    temp87-ai_len = 3.
    temp87-len = 13.
    temp87-numeric = abap_true.
    temp87-check = abap_true.
    temp87-title = `PAY TO`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `416`.
    temp87-ai_len = 3.
    temp87-len = 13.
    temp87-numeric = abap_true.
    temp87-check = abap_true.
    temp87-title = `PROD/SERV LOC`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `417`.
    temp87-ai_len = 3.
    temp87-len = 13.
    temp87-numeric = abap_true.
    temp87-check = abap_true.
    temp87-title = `PARTY`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `420`.
    temp87-ai_len = 3.
    temp87-len = 20.
    temp87-var = abap_true.
    temp87-title = `SHIP TO POST`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `421`.
    temp87-ai_len = 3.
    temp87-len = 12.
    temp87-var = abap_true.
    temp87-min = 4.
    temp87-title = `SHIP TO POST`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `422`.
    temp87-ai_len = 3.
    temp87-len = 3.
    temp87-numeric = abap_true.
    temp87-title = `ORIGIN`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `423`.
    temp87-ai_len = 3.
    temp87-len = 15.
    temp87-var = abap_true.
    temp87-numeric = abap_true.
    temp87-min = 3.
    temp87-title = `COUNTRY - INITIAL PROCESS.`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `424`.
    temp87-ai_len = 3.
    temp87-len = 3.
    temp87-numeric = abap_true.
    temp87-title = `COUNTRY - PROCESS.`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `425`.
    temp87-ai_len = 3.
    temp87-len = 15.
    temp87-var = abap_true.
    temp87-numeric = abap_true.
    temp87-min = 3.
    temp87-title = `COUNTRY - DISASSEMBLY`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `426`.
    temp87-ai_len = 3.
    temp87-len = 3.
    temp87-numeric = abap_true.
    temp87-title = `COUNTRY - FULL PROCESS`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `427`.
    temp87-ai_len = 3.
    temp87-len = 3.
    temp87-var = abap_true.
    temp87-title = `ORIGIN SUBDIVISION`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `4300`.
    temp87-ai_len = 4.
    temp87-len = 35.
    temp87-var = abap_true.
    temp87-title = `SHIP TO COMP`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `4301`.
    temp87-ai_len = 4.
    temp87-len = 35.
    temp87-var = abap_true.
    temp87-title = `SHIP TO NAME`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `4302`.
    temp87-ai_len = 4.
    temp87-len = 70.
    temp87-var = abap_true.
    temp87-title = `SHIP TO ADD1`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `4303`.
    temp87-ai_len = 4.
    temp87-len = 70.
    temp87-var = abap_true.
    temp87-title = `SHIP TO ADD2`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `4304`.
    temp87-ai_len = 4.
    temp87-len = 70.
    temp87-var = abap_true.
    temp87-title = `SHIP TO SUB`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `4305`.
    temp87-ai_len = 4.
    temp87-len = 70.
    temp87-var = abap_true.
    temp87-title = `SHIP TO LOC`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `4306`.
    temp87-ai_len = 4.
    temp87-len = 70.
    temp87-var = abap_true.
    temp87-title = `SHIP TO REG`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `4307`.
    temp87-ai_len = 4.
    temp87-len = 2.
    temp87-title = `SHIP TO COUNTRY`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `4308`.
    temp87-ai_len = 4.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-title = `SHIP TO PHONE`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `4309`.
    temp87-ai_len = 4.
    temp87-len = 20.
    temp87-numeric = abap_true.
    temp87-title = `SHIP TO GEO`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `4310`.
    temp87-ai_len = 4.
    temp87-len = 35.
    temp87-var = abap_true.
    temp87-title = `RTN TO COMP`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `4311`.
    temp87-ai_len = 4.
    temp87-len = 35.
    temp87-var = abap_true.
    temp87-title = `RTN TO NAME`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `4312`.
    temp87-ai_len = 4.
    temp87-len = 70.
    temp87-var = abap_true.
    temp87-title = `RTN TO ADD1`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `4313`.
    temp87-ai_len = 4.
    temp87-len = 70.
    temp87-var = abap_true.
    temp87-title = `RTN TO ADD2`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `4314`.
    temp87-ai_len = 4.
    temp87-len = 70.
    temp87-var = abap_true.
    temp87-title = `RTN TO SUB`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `4315`.
    temp87-ai_len = 4.
    temp87-len = 70.
    temp87-var = abap_true.
    temp87-title = `RTN TO LOC`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `4316`.
    temp87-ai_len = 4.
    temp87-len = 70.
    temp87-var = abap_true.
    temp87-title = `RTN TO REG`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `4317`.
    temp87-ai_len = 4.
    temp87-len = 2.
    temp87-title = `RTN TO COUNTRY`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `4318`.
    temp87-ai_len = 4.
    temp87-len = 20.
    temp87-var = abap_true.
    temp87-title = `RTN TO POST`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `4319`.
    temp87-ai_len = 4.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-title = `RTN TO PHONE`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `4320`.
    temp87-ai_len = 4.
    temp87-len = 35.
    temp87-var = abap_true.
    temp87-title = `SRV DESCRIPTION`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `4321`.
    temp87-ai_len = 4.
    temp87-len = 1.
    temp87-numeric = abap_true.
    temp87-title = `DANGEROUS GOODS`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `4322`.
    temp87-ai_len = 4.
    temp87-len = 1.
    temp87-numeric = abap_true.
    temp87-title = `AUTH LEAVE`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `4323`.
    temp87-ai_len = 4.
    temp87-len = 1.
    temp87-numeric = abap_true.
    temp87-title = `SIG REQUIRED`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `4324`.
    temp87-ai_len = 4.
    temp87-len = 10.
    temp87-numeric = abap_true.
    temp87-title = `NBEF DEL DT`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `4325`.
    temp87-ai_len = 4.
    temp87-len = 10.
    temp87-numeric = abap_true.
    temp87-title = `NAFT DEL DT`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `4326`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-is_date = abap_true.
    temp87-title = `REL DATE`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `4330`.
    temp87-ai_len = 4.
    temp87-len = 7.
    temp87-var = abap_true.
    temp87-min = 6.
    temp87-title = `MAX TEMP F`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `4331`.
    temp87-ai_len = 4.
    temp87-len = 7.
    temp87-var = abap_true.
    temp87-min = 6.
    temp87-title = `MAX TEMP C`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `4332`.
    temp87-ai_len = 4.
    temp87-len = 7.
    temp87-var = abap_true.
    temp87-min = 6.
    temp87-title = `MIN TEMP F`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `4333`.
    temp87-ai_len = 4.
    temp87-len = 7.
    temp87-var = abap_true.
    temp87-min = 6.
    temp87-title = `MIN TEMP C`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7001`.
    temp87-ai_len = 4.
    temp87-len = 13.
    temp87-numeric = abap_true.
    temp87-title = `NSN`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7002`.
    temp87-ai_len = 4.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-title = `MEAT CUT`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7003`.
    temp87-ai_len = 4.
    temp87-len = 10.
    temp87-numeric = abap_true.
    temp87-title = `EXPIRY TIME`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7004`.
    temp87-ai_len = 4.
    temp87-len = 4.
    temp87-var = abap_true.
    temp87-numeric = abap_true.
    temp87-title = `ACTIVE POTENCY`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7005`.
    temp87-ai_len = 4.
    temp87-len = 12.
    temp87-var = abap_true.
    temp87-title = `CATCH AREA`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7006`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-is_date = abap_true.
    temp87-title = `FIRST FREEZE DATE`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7007`.
    temp87-ai_len = 4.
    temp87-len = 12.
    temp87-var = abap_true.
    temp87-numeric = abap_true.
    temp87-min = 6.
    temp87-title = `HARVEST DATE`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7008`.
    temp87-ai_len = 4.
    temp87-len = 3.
    temp87-var = abap_true.
    temp87-title = `AQUATIC SPECIES`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7009`.
    temp87-ai_len = 4.
    temp87-len = 10.
    temp87-var = abap_true.
    temp87-title = `FISHING GEAR TYPE`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7010`.
    temp87-ai_len = 4.
    temp87-len = 2.
    temp87-var = abap_true.
    temp87-title = `PROD METHOD`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7011`.
    temp87-ai_len = 4.
    temp87-len = 10.
    temp87-var = abap_true.
    temp87-numeric = abap_true.
    temp87-min = 6.
    temp87-title = `TEST BY DATE`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7020`.
    temp87-ai_len = 4.
    temp87-len = 20.
    temp87-var = abap_true.
    temp87-title = `REFURB LOT`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7021`.
    temp87-ai_len = 4.
    temp87-len = 20.
    temp87-var = abap_true.
    temp87-title = `FUNC STAT`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7022`.
    temp87-ai_len = 4.
    temp87-len = 20.
    temp87-var = abap_true.
    temp87-title = `REV STAT`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7023`.
    temp87-ai_len = 4.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-title = `GIAI - ASSEMBLY`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7030`.
    temp87-ai_len = 4.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-min = 4.
    temp87-title = `PROCESSOR # 0`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7031`.
    temp87-ai_len = 4.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-min = 4.
    temp87-title = `PROCESSOR # 1`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7032`.
    temp87-ai_len = 4.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-min = 4.
    temp87-title = `PROCESSOR # 2`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7033`.
    temp87-ai_len = 4.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-min = 4.
    temp87-title = `PROCESSOR # 3`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7034`.
    temp87-ai_len = 4.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-min = 4.
    temp87-title = `PROCESSOR # 4`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7035`.
    temp87-ai_len = 4.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-min = 4.
    temp87-title = `PROCESSOR # 5`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7036`.
    temp87-ai_len = 4.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-min = 4.
    temp87-title = `PROCESSOR # 6`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7037`.
    temp87-ai_len = 4.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-min = 4.
    temp87-title = `PROCESSOR # 7`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7038`.
    temp87-ai_len = 4.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-min = 4.
    temp87-title = `PROCESSOR # 8`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7039`.
    temp87-ai_len = 4.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-min = 4.
    temp87-title = `PROCESSOR # 9`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7040`.
    temp87-ai_len = 4.
    temp87-len = 4.
    temp87-title = `UIC+EXT`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7041`.
    temp87-ai_len = 4.
    temp87-len = 4.
    temp87-var = abap_true.
    temp87-title = `UFRGT UNIT TYPE`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `710`.
    temp87-ai_len = 3.
    temp87-len = 20.
    temp87-var = abap_true.
    temp87-title = `NHRN PZN`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `711`.
    temp87-ai_len = 3.
    temp87-len = 20.
    temp87-var = abap_true.
    temp87-title = `NHRN CIP`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `712`.
    temp87-ai_len = 3.
    temp87-len = 20.
    temp87-var = abap_true.
    temp87-title = `NHRN CN`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `713`.
    temp87-ai_len = 3.
    temp87-len = 20.
    temp87-var = abap_true.
    temp87-title = `NHRN DRN`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `714`.
    temp87-ai_len = 3.
    temp87-len = 20.
    temp87-var = abap_true.
    temp87-title = `NHRN AIM`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `715`.
    temp87-ai_len = 3.
    temp87-len = 20.
    temp87-var = abap_true.
    temp87-title = `NHRN NDC`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `716`.
    temp87-ai_len = 3.
    temp87-len = 20.
    temp87-var = abap_true.
    temp87-title = `NHRN AIC`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `717`.
    temp87-ai_len = 3.
    temp87-len = 20.
    temp87-var = abap_true.
    temp87-title = `NHRN SRN`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7230`.
    temp87-ai_len = 4.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-min = 3.
    temp87-title = `CERT # 0`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7231`.
    temp87-ai_len = 4.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-min = 3.
    temp87-title = `CERT # 1`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7232`.
    temp87-ai_len = 4.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-min = 3.
    temp87-title = `CERT # 2`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7233`.
    temp87-ai_len = 4.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-min = 3.
    temp87-title = `CERT # 3`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7234`.
    temp87-ai_len = 4.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-min = 3.
    temp87-title = `CERT # 4`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7235`.
    temp87-ai_len = 4.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-min = 3.
    temp87-title = `CERT # 5`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7236`.
    temp87-ai_len = 4.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-min = 3.
    temp87-title = `CERT # 6`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7237`.
    temp87-ai_len = 4.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-min = 3.
    temp87-title = `CERT # 7`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7238`.
    temp87-ai_len = 4.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-min = 3.
    temp87-title = `CERT # 8`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7239`.
    temp87-ai_len = 4.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-min = 3.
    temp87-title = `CERT # 9`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7240`.
    temp87-ai_len = 4.
    temp87-len = 20.
    temp87-var = abap_true.
    temp87-title = `PROTOCOL`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7241`.
    temp87-ai_len = 4.
    temp87-len = 2.
    temp87-numeric = abap_true.
    temp87-title = `AIDC MEDIA TYPE`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7242`.
    temp87-ai_len = 4.
    temp87-len = 25.
    temp87-var = abap_true.
    temp87-title = `VCN`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7250`.
    temp87-ai_len = 4.
    temp87-len = 8.
    temp87-numeric = abap_true.
    temp87-title = `DOB`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7251`.
    temp87-ai_len = 4.
    temp87-len = 12.
    temp87-numeric = abap_true.
    temp87-title = `DOB TIME`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7252`.
    temp87-ai_len = 4.
    temp87-len = 1.
    temp87-numeric = abap_true.
    temp87-title = `BIO SEX`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7253`.
    temp87-ai_len = 4.
    temp87-len = 40.
    temp87-var = abap_true.
    temp87-title = `FAMILY NAME`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7254`.
    temp87-ai_len = 4.
    temp87-len = 40.
    temp87-var = abap_true.
    temp87-title = `GIVEN NAME`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7255`.
    temp87-ai_len = 4.
    temp87-len = 10.
    temp87-var = abap_true.
    temp87-title = `SUFFIX`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7256`.
    temp87-ai_len = 4.
    temp87-len = 90.
    temp87-var = abap_true.
    temp87-title = `FULL NAME`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7257`.
    temp87-ai_len = 4.
    temp87-len = 70.
    temp87-var = abap_true.
    temp87-title = `PERSON ADDR`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7258`.
    temp87-ai_len = 4.
    temp87-len = 3.
    temp87-title = `BIRTH SEQUENCE`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `7259`.
    temp87-ai_len = 4.
    temp87-len = 40.
    temp87-var = abap_true.
    temp87-title = `BABY`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `8001`.
    temp87-ai_len = 4.
    temp87-len = 14.
    temp87-numeric = abap_true.
    temp87-title = `DIMENSIONS`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `8002`.
    temp87-ai_len = 4.
    temp87-len = 20.
    temp87-var = abap_true.
    temp87-title = `CMT No.`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `8003`.
    temp87-ai_len = 4.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-check = abap_true.
    temp87-key_len = 14.
    temp87-min = 14.
    temp87-title = `GRAI`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `8004`.
    temp87-ai_len = 4.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-title = `GIAI`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `8005`.
    temp87-ai_len = 4.
    temp87-len = 6.
    temp87-numeric = abap_true.
    temp87-title = `PRICE PER UNIT`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `8006`.
    temp87-ai_len = 4.
    temp87-len = 18.
    temp87-numeric = abap_true.
    temp87-check = abap_true.
    temp87-key_len = 14.
    temp87-title = `ITIP`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `8007`.
    temp87-ai_len = 4.
    temp87-len = 34.
    temp87-var = abap_true.
    temp87-title = `IBAN`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `8008`.
    temp87-ai_len = 4.
    temp87-len = 12.
    temp87-var = abap_true.
    temp87-numeric = abap_true.
    temp87-min = 8.
    temp87-title = `PROD TIME`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `8009`.
    temp87-ai_len = 4.
    temp87-len = 50.
    temp87-var = abap_true.
    temp87-title = `OPTSEN`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `8010`.
    temp87-ai_len = 4.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-title = `CPID`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `8011`.
    temp87-ai_len = 4.
    temp87-len = 12.
    temp87-var = abap_true.
    temp87-numeric = abap_true.
    temp87-title = `CPID SERIAL`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `8012`.
    temp87-ai_len = 4.
    temp87-len = 20.
    temp87-var = abap_true.
    temp87-title = `VERSION`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `8013`.
    temp87-ai_len = 4.
    temp87-len = 25.
    temp87-var = abap_true.
    temp87-title = `GMN`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `8014`.
    temp87-ai_len = 4.
    temp87-len = 25.
    temp87-var = abap_true.
    temp87-title = `MUDI`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `8017`.
    temp87-ai_len = 4.
    temp87-len = 18.
    temp87-numeric = abap_true.
    temp87-check = abap_true.
    temp87-title = `GSRN - PROVIDER`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `8018`.
    temp87-ai_len = 4.
    temp87-len = 18.
    temp87-numeric = abap_true.
    temp87-check = abap_true.
    temp87-title = `GSRN - RECIPIENT`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `8019`.
    temp87-ai_len = 4.
    temp87-len = 10.
    temp87-var = abap_true.
    temp87-numeric = abap_true.
    temp87-title = `SRIN`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `8020`.
    temp87-ai_len = 4.
    temp87-len = 25.
    temp87-var = abap_true.
    temp87-title = `REF No.`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `8026`.
    temp87-ai_len = 4.
    temp87-len = 18.
    temp87-numeric = abap_true.
    temp87-check = abap_true.
    temp87-key_len = 14.
    temp87-title = `ITIP CONTENT`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `8030`.
    temp87-ai_len = 4.
    temp87-len = 90.
    temp87-var = abap_true.
    temp87-title = `DIGSIG`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `8040`.
    temp87-ai_len = 4.
    temp87-len = 15.
    temp87-numeric = abap_true.
    temp87-title = `IMEI`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `8041`.
    temp87-ai_len = 4.
    temp87-len = 15.
    temp87-numeric = abap_true.
    temp87-title = `IMEI2`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `8042`.
    temp87-ai_len = 4.
    temp87-len = 32.
    temp87-numeric = abap_true.
    temp87-title = `ESIM`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `8043`.
    temp87-ai_len = 4.
    temp87-len = 20.
    temp87-var = abap_true.
    temp87-numeric = abap_true.
    temp87-min = 18.
    temp87-title = `PSIM`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `8110`.
    temp87-ai_len = 4.
    temp87-len = 70.
    temp87-var = abap_true.
    temp87-title = `COUPON CODE`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `8111`.
    temp87-ai_len = 4.
    temp87-len = 4.
    temp87-numeric = abap_true.
    temp87-title = `POINTS`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `8112`.
    temp87-ai_len = 4.
    temp87-len = 70.
    temp87-var = abap_true.
    temp87-title = `COUPON POSITIVE OFFER`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `8200`.
    temp87-ai_len = 4.
    temp87-len = 70.
    temp87-var = abap_true.
    temp87-title = `PRODUCT URL`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `90`.
    temp87-ai_len = 2.
    temp87-len = 30.
    temp87-var = abap_true.
    temp87-title = `INTERNAL`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `91`.
    temp87-ai_len = 2.
    temp87-len = 90.
    temp87-var = abap_true.
    temp87-title = `INTERNAL`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `92`.
    temp87-ai_len = 2.
    temp87-len = 90.
    temp87-var = abap_true.
    temp87-title = `INTERNAL`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `93`.
    temp87-ai_len = 2.
    temp87-len = 90.
    temp87-var = abap_true.
    temp87-title = `INTERNAL`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `94`.
    temp87-ai_len = 2.
    temp87-len = 90.
    temp87-var = abap_true.
    temp87-title = `INTERNAL`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `95`.
    temp87-ai_len = 2.
    temp87-len = 90.
    temp87-var = abap_true.
    temp87-title = `INTERNAL`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `96`.
    temp87-ai_len = 2.
    temp87-len = 90.
    temp87-var = abap_true.
    temp87-title = `INTERNAL`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `97`.
    temp87-ai_len = 2.
    temp87-len = 90.
    temp87-var = abap_true.
    temp87-title = `INTERNAL`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `98`.
    temp87-ai_len = 2.
    temp87-len = 90.
    temp87-var = abap_true.
    temp87-title = `INTERNAL`.
    INSERT temp87 INTO TABLE temp86.
    CLEAR temp87.
    temp87-prefix = `99`.
    temp87-ai_len = 2.
    temp87-len = 90.
    temp87-var = abap_true.
    temp87-title = `INTERNAL`.
    INSERT temp87 INTO TABLE temp86.
    result = temp86.

  ENDMETHOD.

  METHOD conv_get_xstring_by_bintab.

    DATA lv_hex TYPE string.
    FIELD-SYMBOLS <line> TYPE any.
    FIELD-SYMBOLS <x>    TYPE x.
      DATA temp88 TYPE string.

    " the bytes of every line in hex, then one conversion: an xstring has no
    " append operator, and CONCATENATE ... IN BYTE MODE is not used here
    LOOP AT val ASSIGNING <line>.
      ASSIGN <line> TO <x> CASTING.
      temp88 = <x>.
      lv_hex = lv_hex && temp88.
    ENDLOOP.

    IF length > 0 AND strlen( lv_hex ) > length * 2.
      lv_hex = substring( val = lv_hex
                          len = length * 2 ).
    ENDIF.
    result = lv_hex.

  ENDMETHOD.

  METHOD msg_get_rap_cause_value.

    " the name of an IF_ABAP_BEHV=>T_FAIL_CAUSE value to its base value;
    " -1 for a name this release does not know, which the text keeps
    " the name in a variable: a SWITCH on to_upper( ) becomes a CASE on it
    " in the 7.02 downport, which 7.02 does not take
    DATA lv_cause TYPE string.
    DATA temp89 TYPE i.
    lv_cause = to_upper( name ).
    CASE lv_cause.
      WHEN `UNSPECIFIC`.
        temp89 = 0.
      WHEN `UNAUTHORIZED`.
        temp89 = 401.
      WHEN `NOT_FOUND`.
        temp89 = 404.
      WHEN `CONFLICT`.
        temp89 = 409.
      WHEN `LOCKED`.
        temp89 = 423.
      WHEN `DEPENDENCY`.
        temp89 = 424.
      WHEN `NOT_IMPLEMENTED`.
        temp89 = 501.
      WHEN `DISABLED`.
        temp89 = 4221.
      WHEN `READONLY`.
        temp89 = 4222.
      WHEN OTHERS.
        temp89 = -1.
    ENDCASE.
    result = temp89.

  ENDMETHOD.

  METHOD conv_get_string_by_xstring_cp.

    DATA conv          TYPE REF TO object.
    DATA conv_codepage TYPE c LENGTH 21.
    DATA conv_in_class TYPE c LENGTH 18.
    DATA lv_encoding   TYPE c LENGTH 20.
    DATA lx_first      TYPE REF TO cx_root.

    CLEAR result.
    invalid = abap_false.

    TRY.

        conv_codepage = `CL_ABAP_CONV_CODEPAGE`.
        CALL METHOD (conv_codepage)=>create_in
          EXPORTING
            codepage = codepage
          RECEIVING
            instance = conv.

        CALL METHOD conv->(`IF_ABAP_CONV_IN~CONVERT`)
          EXPORTING
            source = val
          RECEIVING
            result = result.
        RETURN.

      CATCH cx_sy_conversion_codepage.
        " the API is there and the bytes are not valid in this code page -
        " the classic API would reject them too
        CLEAR result.
        invalid = abap_true.
        RETURN.

      CATCH cx_root INTO lx_first ##NO_HANDLER.
        " deliberate: capturing the cause IS the handling - it is chained into
        " UNSUPPORTED_CODEPAGE_API below if the classic API fails too. Falling
        " through is the point; the modern class is absent on older releases,
        " which is the whole reason both paths exist. A code page the modern
        " class does not know (CX_PARAMETER_INVALID_RANGE) falls through too
    ENDTRY.

    " The classic API. Guarded by its own TRY since 2026-09: it used to be the
    " BODY of the CATCH above, so when it failed too the dynamic-call
    " exception left this method raw. On a release that has neither class -
    " and in any runtime that is not an SAP system, where a dynamic
    " CALL METHOD resolves nothing - that reached the caller as
    " CX_SY_DYN_CALL_ILLEGAL_CLASS, which nothing here catches by name.
    " The view builder is one of those callers and builds its
    " control-character set through this method, so a missing codepage class
    " took down every view render with an exception that named a kernel
    " class rather than the framework.
    TRY.

        conv_in_class = `CL_ABAP_CONV_IN_CE`.
        lv_encoding = encoding.
        CALL METHOD (conv_in_class)=>create
          EXPORTING
            encoding = lv_encoding
          RECEIVING
            conv     = conv.

        CALL METHOD conv->(`CONVERT`)
          EXPORTING
            input = val
          IMPORTING
            data  = result.

      CATCH cx_sy_conversion_codepage.
        CLEAR result.
        invalid = abap_true.

      CATCH cx_root.
        RAISE EXCEPTION TYPE zabapdoc_cx_adoc_pdf_error
          EXPORTING
            val      = |UNSUPPORTED_CODEPAGE_API - neither CL_ABAP_CONV_CODEPAGE | &&
                       |nor CL_ABAP_CONV_IN_CE could convert here|
            previous = lx_first.
    ENDTRY.

  ENDMETHOD.

  METHOD conv_decode_x_base64_abap.

    CONSTANTS lc_alphabet TYPE string VALUE `ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/`.
    DATA lv_byte  TYPE x LENGTH 1.
    DATA lv_bits  TYPE i.
    DATA lv_count TYPE i.
    DATA lv_power TYPE i.
    DATA lv_char  TYPE string.
    " the bytes as hex text, converted once at the end - an xstring has no
    " append operator but CONCATENATE ... IN BYTE MODE
    DATA lv_hex   TYPE string.

    DATA lv_len TYPE i.
    DATA lv_off TYPE i.
      DATA lv_value TYPE i.
        DATA temp90 TYPE string.
    lv_len = strlen( val ).
    lv_off = 0.
    WHILE lv_off < lv_len.
      lv_char = substring( val = val off = lv_off len = 1 ).
      lv_off = lv_off + 1.
      IF lv_char = `=`.
        EXIT.
      ENDIF.
      lv_value = find( val = lc_alphabet sub = lv_char ).
      IF lv_value < 0.
        " a line break of a wrapped encoding is no character of it
        IF lv_char = |\n| OR lv_char = |\r| OR lv_char = ` `.
          CONTINUE.
        ENDIF.
        EXIT.
      ENDIF.
      lv_bits = lv_bits * 64 + lv_value.
      lv_count = lv_count + 6.
      IF lv_count >= 8.
        lv_count = lv_count - 8.
        lv_power = 1.
        DO lv_count TIMES.
          lv_power = lv_power * 2.
        ENDDO.
        lv_byte = lv_bits DIV lv_power.
        lv_bits = lv_bits MOD lv_power.
        temp90 = lv_byte.
        lv_hex = lv_hex && temp90.
      ENDIF.
    ENDWHILE.
    result = lv_hex.

  ENDMETHOD.

  METHOD conv_encode_x_base64_abap.

    CONSTANTS lc_alphabet TYPE string VALUE `ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/`.
    DATA lt_part   TYPE string_table.
    DATA lv_byte   TYPE x LENGTH 1.
    DATA lv_off    TYPE i.
    DATA lv_rest   TYPE i.
    DATA lv_value  TYPE i.
    DATA lv_triple TYPE i.
    DATA lv_part   TYPE string.

    DATA lv_len TYPE i.
    lv_len = xstrlen( val ).
    WHILE lv_off < lv_len.
      lv_rest = lv_len - lv_off.
      lv_triple = 0.
      DO 3 TIMES.
        lv_triple = lv_triple * 256.
        IF sy-index <= lv_rest.
          lv_byte = val+lv_off(1).
          lv_value = lv_byte.
          lv_triple = lv_triple + lv_value.
          lv_off = lv_off + 1.
        ENDIF.
      ENDDO.
      lv_part = substring( val = lc_alphabet off = lv_triple DIV 262144 len = 1 )
             && substring( val = lc_alphabet off = ( lv_triple DIV 4096 ) MOD 64 len = 1 ).
      IF lv_rest > 1.
        lv_part = lv_part && substring( val = lc_alphabet off = ( lv_triple DIV 64 ) MOD 64 len = 1 ).
      ELSE.
        lv_part = lv_part && `=`.
      ENDIF.
      IF lv_rest > 2.
        lv_part = lv_part && substring( val = lc_alphabet off = lv_triple MOD 64 len = 1 ).
      ELSE.
        lv_part = lv_part && `=`.
      ENDIF.
      INSERT lv_part INTO TABLE lt_part.
    ENDWHILE.
    result = concat_lines_of( lt_part ).

  ENDMETHOD.

ENDCLASS.
