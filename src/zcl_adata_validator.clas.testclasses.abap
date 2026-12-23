*"* use this source file for your ABAP unit test classes
CLASS ltc_validation_check DEFINITION FINAL FOR TESTING DURATION SHORT RISK LEVEL HARMLESS.
  PRIVATE SECTION.


    TYPES: BEGIN OF ty_case,
             field1 TYPE string,
             field2 TYPE dats,
             field3 TYPE uzeit,
             field4 TYPE n LENGTH 8,
             field5 TYPE int4,
             field6 TYPE string,
             field7 TYPE string,
             field8 TYPE string,
             field9 TYPE string,
           END OF ty_case.
    TYPES: ty_case_t TYPE STANDARD TABLE OF ty_case.

    TYPES: BEGIN OF ty_case_element,
             data    TYPE string,
             element TYPE rollname,
             expect  TYPE abap_bool,
           END OF ty_case_element.
    TYPES: ty_case_element_t TYPE STANDARD TABLE OF ty_case_element WITH EMPTY KEY.

    METHODS: deep_input FOR TESTING.
    METHODS: empty_input FOR TESTING.
    METHODS: regex_input FOR TESTING.
    METHODS: initial_input FOR TESTING.
    METHODS: error_input FOR TESTING.
    METHODS: no_error_input FOR TESTING.
    METHODS: class_check FOR TESTING.
    METHODS: class_not_exists FOR TESTING.
    METHODS: check_by_element FOR TESTING.
    METHODS: check_by_element_illegal_input FOR TESTING.
    METHODS: check_table_by_elements FOR TESTING.
    METHODS: check_table_with_wrong_type FOR TESTING.
    METHODS: elementary_table_input FOR TESTING.
    METHODS: nested_flat_struct_input FOR TESTING.
    METHODS: included_flat_struct_input FOR TESTING.
    METHODS: sorted_table_input FOR TESTING.
    METHODS: hashed_table_input FOR TESTING.
    METHODS: packed_not_timestamp_element FOR TESTING.

ENDCLASS.

CLASS ltc_validation_check IMPLEMENTATION.


  METHOD deep_input.

    DATA: deep_table TYPE zcl_adata_validator=>ty_result_t.
    DATA: rules TYPE zcl_adata_validator=>ty_rules_t.
    DATA(adata_validation) = NEW zcl_adata_validator( ).
    TRY.
        DATA(result) = adata_validation->validate(
             rules   = rules
             data    = deep_table
        ).
      CATCH zcx_adv_exception INTO DATA(ex).
        DATA(msg) = ex->get_text( ).
    ENDTRY.

    IF ex IS NOT BOUND.
      cl_abap_unit_assert=>fail( msg = 'Table with deep structure should be not supported. ' ).
    ENDIF.
  ENDMETHOD.

  METHOD empty_input.

    DATA: rules TYPE zcl_adata_validator=>ty_rules_t.
    DATA: input TYPE STANDARD TABLE OF sflight WITH EMPTY KEY.

    rules = VALUE #(
      ( fname = 'CARRID' required = abap_true  user_type = '' )
      ( fname = 'CONNID' required = abap_true  user_type = '' )
    ).

    DATA(adata_validation) = NEW zcl_adata_validator( ).
    TRY.
        DATA(result) = adata_validation->validate(
             rules   = rules
             data    = input
        ).
      CATCH zcx_adv_exception INTO DATA(ex).
        DATA(msg) = ex->get_text( ).
    ENDTRY.

    IF ex IS BOUND OR result IS NOT INITIAL.
      cl_abap_unit_assert=>fail( msg = 'No exception should be raised with empty input' ).
    ENDIF.

  ENDMETHOD.

  METHOD error_input.

    DATA: rules TYPE zcl_adata_validator=>ty_rules_t.

    DATA: cases TYPE ty_case_t.

    cases = VALUE #(
        ( field1 = '19000000' field6 = 'ZZZ@...' )
        ( field1 = '202011321' field6 = 'ZZZ2gmail.com' )
        ( field1 = '' field2 = '20220101' field6 = '' )
    ).

    rules = VALUE #(
      ( fname = 'FIELD1' required = abap_true                                user_type = zcl_adata_validator=>c_type_date regex = '^[20100101]$' )
      ( fname = 'FIELD2'                       initial_or_empty = abap_true  user_type = zcl_adata_validator=>c_type_date )
      ( fname = 'FIELD6' required = abap_true                                user_type = zcl_adata_validator=>c_type_email )
    ).


    DATA(adata_validation) = NEW zcl_adata_validator( ).
    TRY.
        DATA(result) = adata_validation->validate(
             rules   = rules
             data    = cases
        ).
      CATCH zcx_adv_exception INTO DATA(ex).
        DATA(msg) = ex->get_text( ).
    ENDTRY.

    IF ex IS BOUND .
      cl_abap_unit_assert=>fail( msg = 'No exception should be raised' ).
    ENDIF.

    READ TABLE result WITH KEY row = 1 fname = 'FIELD1' error = abap_true TRANSPORTING NO FIELDS.
    IF sy-subrc <> 0.
      cl_abap_unit_assert=>fail( msg = |Result of row '1' fname 'FIELD1' should be error. | ).
    ENDIF.

    READ TABLE result WITH KEY row = 1 fname = 'FIELD6' error = abap_true TRANSPORTING NO FIELDS.
    IF sy-subrc <> 0.
      cl_abap_unit_assert=>fail( msg = |Result of row '1' fname 'FIELD6' s should be error. | ).
    ENDIF.

    READ TABLE result WITH KEY row = 2 fname = 'FIELD2' error = abap_true TRANSPORTING NO FIELDS.
    IF sy-subrc = 0.
      cl_abap_unit_assert=>fail( msg = |Result of row '2' fname 'FIELD2' should not be error. | ).
    ENDIF.

    READ TABLE result WITH KEY row = 3 fname = 'FIELD2' error = abap_true TRANSPORTING NO FIELDS.
    IF sy-subrc <> 0.
      cl_abap_unit_assert=>fail( msg = |Result of row '3' fname 'FIELD6' should be error. | ).
    ENDIF.

  ENDMETHOD.

  METHOD initial_input.

    DATA: rules TYPE zcl_adata_validator=>ty_rules_t.

    DATA: cases TYPE ty_case_t.

    rules = VALUE #(
      ( fname = 'FIELD1' required = abap_true                                user_type = zcl_adata_validator=>c_type_date )
      ( fname = 'FIELD2'                       initial_or_empty = abap_true  user_type = zcl_adata_validator=>c_type_date )
      ( fname = 'FIELD6' required = abap_true                                user_type = zcl_adata_validator=>c_type_email )
    ).


    DATA(adata_validation) = NEW zcl_adata_validator( ).
    TRY.
        DATA(result) = adata_validation->validate(
             rules   = rules
             data    = cases
        ).
      CATCH zcx_adv_exception INTO DATA(ex).
        DATA(msg) = ex->get_text( ).
    ENDTRY.

    IF ex IS BOUND .
      cl_abap_unit_assert=>fail( msg = 'No exception should be raised' ).
    ENDIF.

    IF result IS NOT INITIAL.
      cl_abap_unit_assert=>fail( msg = 'No error should be raised' ).
    ENDIF.

  ENDMETHOD.

  METHOD no_error_input.
    DATA: rules TYPE zcl_adata_validator=>ty_rules_t.

    DATA: cases TYPE ty_case_t.

    cases = VALUE #(
        ( field1 = '19680101' field6 = 'ZZZ@sf.com' )
        ( field1 = '20000229' field6 = 'ZZ.Z2@gmail.com.cn' )
        ( field1 = '99991231' field2 = '' field6 = 'moe@moe.xyz' )
    ).

    rules = VALUE #(
      ( fname = 'FIELD1' required = abap_true                                user_type = zcl_adata_validator=>c_type_date )
      ( fname = 'FIELD2'                       initial_or_empty = abap_true  user_type = zcl_adata_validator=>c_type_date )
      ( fname = 'FIELD6' required = abap_true                                user_type = zcl_adata_validator=>c_type_email )
    ).


    DATA(adata_validation) = NEW zcl_adata_validator( ).
    TRY.
        DATA(result) = adata_validation->validate(
             rules   = rules
             data    = cases
         ).
      CATCH zcx_adv_exception INTO DATA(ex).
        DATA(msg) = ex->get_text( ).
    ENDTRY.

    IF ex IS BOUND .
      cl_abap_unit_assert=>fail( msg = 'No exception should be raised' ).
    ENDIF.

    IF result IS NOT INITIAL.
      cl_abap_unit_assert=>fail( msg = 'No error should be raised' ).
    ENDIF.
  ENDMETHOD.

  METHOD regex_input.

    DATA: rules TYPE zcl_adata_validator=>ty_rules_t.

    DATA: cases TYPE ty_case_t.

    cases = VALUE #(
        ( field6 = 'ZZ.Z2@gmail.com' )
        ( field6 = 'ZZ.Z2@gmail.com.cn' )
        ( field6 = '' )
    ).

    rules = VALUE #(
      ( fname = 'FIELD6' user_type = zcl_adata_validator=>c_type_email regex = 'gmail\.com$' regex_msg = 'Only gmail supported' )
    ).

    TRY.
        DATA(result) = NEW zcl_adata_validator( )->validate(
             rules   = rules
             data    = cases
        ).
      CATCH zcx_adv_exception INTO DATA(ex).
        DATA(msg) = ex->get_text( ).
    ENDTRY.


    IF ex IS BOUND .
      cl_abap_unit_assert=>fail( msg = 'No exception should be raised' ).
    ENDIF.

    READ TABLE result WITH KEY row = 1 fname = 'FIELD6' error = abap_true TRANSPORTING NO FIELDS.
    IF sy-subrc = 0.
      cl_abap_unit_assert=>fail( msg = |Result of row '1' fname 'FIELD6' should not be error. | ).
    ENDIF.

    READ TABLE result WITH KEY row = 2 fname = 'FIELD6' error = abap_true TRANSPORTING NO FIELDS.
    IF sy-subrc <> 0.
      cl_abap_unit_assert=>fail( msg = |Result of row '2' fname 'FIELD6' should be error. | ).

    ENDIF.

    READ TABLE result WITH KEY row = 3 fname = 'FIELD6' error = abap_true TRANSPORTING NO FIELDS.
    IF sy-subrc = 0.
      cl_abap_unit_assert=>fail( msg = |Result of row '3' fname 'FIELD6' should not be error. | ).
    ENDIF.

  ENDMETHOD.


  METHOD class_check.
    DATA: rules TYPE zcl_adata_validator=>ty_rules_t.

    DATA: cases TYPE ty_case_t.

    rules = VALUE #(
      ( fname = 'FIELD1' user_type = zcl_adata_validator=>c_type_date      )
      ( fname = 'FIELD2' user_type = zcl_adata_validator=>c_type_email     )
      ( fname = 'FIELD3' user_type = zcl_adata_validator=>c_type_time      )
      ( fname = 'FIELD4' user_type = zcl_adata_validator=>c_type_int4      )
      ( fname = 'FIELD5' user_type = zcl_adata_validator=>c_type_regex     )
      ( fname = 'FIELD6' user_type = zcl_adata_validator=>c_type_timestamp )
      ( fname = 'FIELD7' user_type = zcl_adata_validator=>c_type_url       )
      ( fname = 'FIELD8' user_type = zcl_adata_validator=>c_type_hex       )
      ( fname = 'FIELD9' user_type = zcl_adata_validator=>c_type_imei      )
    ).

    cases = VALUE #( ( field1 = 'A$$' ) ).

    TRY.
        DATA(result) = NEW zcl_adata_validator( )->validate(
             rules   = rules
             data    = cases
        ).
      CATCH zcx_adv_exception INTO DATA(ex).
        DATA(msg) = ex->get_text( ).
        cl_abap_unit_assert=>fail( msg = msg ).
    ENDTRY.

  ENDMETHOD.

  METHOD class_not_exists.

    DATA: rules TYPE zcl_adata_validator=>ty_rules_t.

    DATA: cases TYPE ty_case_t.

    rules = VALUE #(
      ( fname = 'FIELD1' user_type = zcl_adata_validator=>c_type_date      )
      ( fname = 'FIELD2' user_type = zcl_adata_validator=>c_type_email     )
      ( fname = 'FIELD3' user_type = zcl_adata_validator=>c_type_time      )
      ( fname = 'FIELD4' user_type = zcl_adata_validator=>c_type_int4      )
      ( fname = 'FIELD5' user_type = zcl_adata_validator=>c_type_regex     )
      ( fname = 'FIELD6' user_type = zcl_adata_validator=>c_type_timestamp )
      ( fname = 'FIELD7' user_type = zcl_adata_validator=>c_type_url       )
      ( fname = 'FIELD8' user_type = zcl_adata_validator=>c_type_hex       )
      ( fname = 'FIELD9' user_type = zcl_adata_validator=>c_type_imei      )
    ).

    cases = VALUE #(
      ( field1 = 'A$$' )
      ( field2 = 'A$$' )
    ).

    DATA: check_class_config TYPE zcl_adata_validator=>ty_check_config_t.

    check_class_config = VALUE #( ( type = zcl_adata_validator=>c_type_date  class = 'ZCL_ADATA_VALIDATOR' ) ).

    TRY.
        DATA(result) = NEW zcl_adata_validator( check_class_conifg = check_class_config )->validate(
             rules   = rules
             data    = cases
         ).
      CATCH zcx_adv_exception INTO DATA(ex).
        DATA(msg) = ex->get_text( ).
    ENDTRY.

    IF ex IS NOT BOUND.
      cl_abap_unit_assert=>fail( msg = 'exception expected for ZCL_ADATA_VALIDATOR' ).
    ENDIF.


    check_class_config = VALUE #( ( type = zcl_adata_validator=>c_type_email class = 'ZCL_ADV_XXX_CHECK' ) ).

    TRY.
        DATA(result2) = NEW zcl_adata_validator( check_class_conifg = check_class_config )->validate(
             rules   = rules
             data    = cases
        ).
      CATCH zcx_adv_exception INTO DATA(ex2).
        DATA(msg2) = ex2->get_text( ).
    ENDTRY.

    IF ex2 IS NOT BOUND.
      cl_abap_unit_assert=>fail( msg = 'exception expected for ZCL_ADV_XXX_CHECK' ).
    ENDIF.


  ENDMETHOD.

  METHOD check_by_element.

    DATA: cases TYPE ty_case_element_t.

    cases = VALUE #(
        ( data = 'XX'                               element = 'GUID'                         expect = abap_false )
        ( data = 'ZZZ'                              element = 'INT4'                         expect = abap_false )
        ( data = 'XX'                               element = 'RAW128'                       expect = abap_false )
        ( data = 'XX'                               element = 'DATUM'                        expect = abap_false )
        ( data = 'XX'                               element = 'UZEIT'                        expect = abap_false )
        ( data = '20190101000000X'                  element = 'TIMESTAMP'                    expect = abap_false )
        ( data = 'XX'                               element = 'ANZMS'                        expect = abap_false )
        ( data = '1000.00'                          element = 'ANZMS'                        expect = abap_false )
        ( data = '667F98FDC91D46CF90629A879F18EA0D' element = 'GUID'                         expect = abap_true  )
        ( data = '2147483647'                       element = 'INT4'                         expect = abap_true  )
        ( data = '667F98FDC91D46CF90629A879F18EA0D' &&
                 '667F98FDC91D46CF90629A879F18EA0D' &&
                 '667F98FDC91D46CF90629A879F18EA0D' &&
                 '667F98FDC91D46CF90629A879F18EA0D' &&
                 '667F98FDC91D46CF90629A879F18EA0D' &&
                 '667F98FDC91D46CF90629A879F18EA0D' &&
                 '667F98FDC91D46CF90629A879F18EA0D' &&
                 '667F98FDC91D46CF90629A879F18EA0D'
                                                    element = 'RAW128'                       expect = abap_true  )
        ( data = '20200228'                         element = 'DATUM'                        expect = abap_true  )
        ( data = '235959'                           element = 'UZEIT'                        expect = abap_true  )
        ( data = '20190101000000'                   element = 'TIMESTAMP'                    expect = abap_true  )
        ( data = '20190101000000'                   element = 'LXE_SNO_DE_TIME_LAST_CHANGED' expect = abap_true  )
        ( data = '33'                               element = 'ANZMS'                        expect = abap_true  )
        ( data = '999.99-'                          element = 'ANZMS'                        expect = abap_true  )
        ( data = '+999.99'                          element = 'ANZMS'                        expect = abap_true  )
    ).

    DATA(validator) = NEW zcl_adata_validator( ).

    LOOP AT cases ASSIGNING FIELD-SYMBOL(<case>).

      TRY.
          DATA(result) = validator->validate_by_element(
            data    = <case>-data
            element = <case>-element
          ).
        CATCH zcx_adv_exception INTO DATA(ex).
          DATA(msg) = ex->get_text( ).
          cl_abap_unit_assert=>fail( msg = 'unexpected exception' ).
      ENDTRY.

      cl_abap_unit_assert=>assert_equals(
        act = result-valid
        exp = <case>-expect
        msg = |Result of data: '{ <case>-data }' type: '{ result-type }' should be '{ <case>-expect }'|
      ).

    ENDLOOP.

  ENDMETHOD.

  METHOD check_table_by_elements.

    DATA: rules TYPE zcl_adata_validator=>ty_rules_t.

    DATA: cases TYPE ty_case_t.

    cases = VALUE #(
        ( field1 = '19000000'  )
        ( field1 = '202011321' )
        ( field1 = '20201121'  )
    ).

    rules = VALUE #( ( fname = 'FIELD1' required = abap_true ref_element = 'DATUM' ) ).

    DATA(validator) = NEW zcl_adata_validator( ).
    TRY.
        DATA(result) = validator->validate(
             rules   = rules
             data    = cases
        ).
      CATCH zcx_adv_exception INTO DATA(ex).
        DATA(msg) = ex->get_text( ).
    ENDTRY.

    IF ex IS BOUND .
      cl_abap_unit_assert=>fail( msg = 'No exception should be raised' ).
    ENDIF.

    READ TABLE result WITH KEY row = 1 fname = 'FIELD1' error = abap_true TRANSPORTING NO FIELDS.
    IF sy-subrc <> 0.
      cl_abap_unit_assert=>fail( msg = |Result of row '1' fname 'FIELD1' should be error. | ).
    ENDIF.

    READ TABLE result WITH KEY row = 2 fname = 'FIELD1' error = abap_true TRANSPORTING NO FIELDS.
    IF sy-subrc <> 0.
      cl_abap_unit_assert=>fail( msg = |Result of row '2' fname 'FIELD1' should be error. | ).
    ENDIF.

    READ TABLE result WITH KEY row = 3 fname = 'FIELD1' error = abap_true TRANSPORTING NO FIELDS.
    IF sy-subrc = 0.
      cl_abap_unit_assert=>fail( msg = |Result of row '3' fname 'FIELD1' should not be error. | ).
    ENDIF.

  ENDMETHOD.

  METHOD check_by_element_illegal_input.

    DATA: cases TYPE ty_case_element_t.

    cases = VALUE #(
        ( data = 'XX'  element = ''        expect = abap_false )
        ( data = 'ZZZ' element = 'MY TEST' expect = abap_false )
        ( data = 'ZZZ' element = 'SFLIGHT' expect = abap_false )
    ).

    DATA(validator) = NEW zcl_adata_validator( ).

    LOOP AT cases ASSIGNING FIELD-SYMBOL(<case>).

      TRY.
          DATA(result) = validator->validate_by_element(
            data    = <case>-data
            element = <case>-element
          ).
        CATCH zcx_adv_exception INTO DATA(ex).
          DATA(msg) = ex->get_text( ).
      ENDTRY.

      IF ex IS BOUND.
        cl_abap_unit_assert=>fail( msg = 'exception should never be thrown' ).
        FREE ex.
      ENDIF.

      IF result-type <> zcl_adata_validator=>c_type_invalid.
        cl_abap_unit_assert=>fail( msg = |result-type should be '{ zcl_adata_validator=>c_type_invalid }'| ).
      ENDIF.

    ENDLOOP.

  ENDMETHOD.

  METHOD check_table_with_wrong_type.

    DATA: rules TYPE zcl_adata_validator=>ty_rules_t.

    DATA: cases TYPE ty_case_t.

    cases = VALUE #(
        ( field1 = '20200101'  )
        ( field1 = '202011321' )
    ).

    rules = VALUE #( ( fname = 'FIELD1' required = abap_true user_type = 'some type' ) ).


    DATA(validator) = NEW zcl_adata_validator( ).
    TRY.
        DATA(result) = validator->validate(
             rules   = rules
             data    = cases
        ).
      CATCH zcx_adv_exception INTO DATA(ex).
        DATA(msg) = ex->get_text( ).
    ENDTRY.

    IF ex IS BOUND .
      cl_abap_unit_assert=>fail( msg = 'No exception should be raised' ).
    ENDIF.

    READ TABLE result WITH KEY row = 1 fname = 'FIELD1' type = zcl_adata_validator=>c_type_invalid error = abap_true TRANSPORTING NO FIELDS.
    IF sy-subrc <> 0.
      cl_abap_unit_assert=>fail( msg = |Result of row '1' fname 'FIELD1' should be error. | ).
    ENDIF.

    READ TABLE result WITH KEY row = 2 fname = 'FIELD1' type = zcl_adata_validator=>c_type_invalid error = abap_true TRANSPORTING NO FIELDS.
    IF sy-subrc <> 0.
      cl_abap_unit_assert=>fail( msg = |Result of row '2' fname 'FIELD1' should be error. | ).
    ENDIF.

  ENDMETHOD.

  METHOD elementary_table_input.

    DATA: elem_table TYPE STANDARD TABLE OF string WITH EMPTY KEY,
          rules      TYPE zcl_adata_validator=>ty_rules_t.

    elem_table = VALUE #( ( `20200101` ) ).

    DATA(validator) = NEW zcl_adata_validator( ).
    TRY.
        DATA(result) = validator->validate(
          rules = rules
          data  = elem_table
        ).
      CATCH zcx_adv_exception INTO DATA(ex).
    ENDTRY.

    cl_abap_unit_assert=>assert_bound(
      act = ex
      msg = 'Table with elementary line type should raise zcx_adv_exception.'
    ).

  ENDMETHOD.

  METHOD nested_flat_struct_input.

    TYPES: BEGIN OF ty_sub,
             a TYPE char10,
           END OF ty_sub,
           BEGIN OF ty_nested,
             field1 TYPE char10,
             sub    TYPE ty_sub,
           END OF ty_nested.

    DATA: nested_table TYPE STANDARD TABLE OF ty_nested WITH EMPTY KEY,
          rules        TYPE zcl_adata_validator=>ty_rules_t.

    nested_table = VALUE #( ( field1 = '20200101' sub = VALUE #( a = 'X' ) ) ).

    DATA(validator) = NEW zcl_adata_validator( ).
    TRY.
        DATA(result) = validator->validate(
          rules = rules
          data  = nested_table
        ).
      CATCH zcx_adv_exception INTO DATA(ex).
    ENDTRY.

    cl_abap_unit_assert=>assert_bound(
      act = ex
      msg = 'Table with nested flat structure component should raise zcx_adv_exception.'
    ).

  ENDMETHOD.

  METHOD included_flat_struct_input.

    TYPES: BEGIN OF ty_inc,
             inc_date TYPE char8,
           END OF ty_inc,
           BEGIN OF ty_with_inc,
             field1 TYPE string.
             INCLUDE TYPE ty_inc.
    TYPES: END OF ty_with_inc.

    DATA: inc_table TYPE STANDARD TABLE OF ty_with_inc WITH EMPTY KEY,
          rules     TYPE zcl_adata_validator=>ty_rules_t.

    inc_table = VALUE #(
      ( field1 = '20200101' inc_date = '20200229' )
      ( field1 = '20200101' inc_date = '20190229' )
    ).

    rules = VALUE #(
      ( fname = 'INC_DATE' required = abap_true user_type = zcl_adata_validator=>c_type_date )
    ).

    DATA(validator) = NEW zcl_adata_validator( ).
    TRY.
        DATA(result) = validator->validate(
          rules = rules
          data  = inc_table
        ).
      CATCH zcx_adv_exception INTO DATA(ex).
        cl_abap_unit_assert=>fail( msg = ex->get_text( ) ).
    ENDTRY.

    cl_abap_unit_assert=>assert_equals( act = lines( result ) exp = 1 ).
    READ TABLE result WITH KEY row = 2 fname = 'INC_DATE' error = abap_true TRANSPORTING NO FIELDS.
    cl_abap_unit_assert=>assert_subrc( act = sy-subrc exp = 0 ).

  ENDMETHOD.

  METHOD sorted_table_input.

    DATA: sorted_cases TYPE SORTED TABLE OF ty_case WITH NON-UNIQUE KEY field1,
          rules        TYPE zcl_adata_validator=>ty_rules_t.

    sorted_cases = VALUE #(
      ( field1 = '19000000' field6 = 'valid@example.com' )
      ( field1 = '20200229' field6 = 'invalid_email' )
    ).

    rules = VALUE #(
      ( fname = 'FIELD1' required = abap_true user_type = zcl_adata_validator=>c_type_date )
      ( fname = 'FIELD6' required = abap_true user_type = zcl_adata_validator=>c_type_email )
    ).

    DATA(validator) = NEW zcl_adata_validator( ).
    TRY.
        DATA(result) = validator->validate(
          rules = rules
          data  = sorted_cases
        ).
      CATCH zcx_adv_exception INTO DATA(ex).
        cl_abap_unit_assert=>fail( msg = ex->get_text( ) ).
    ENDTRY.

    cl_abap_unit_assert=>assert_equals( act = lines( result ) exp = 2 ).
    READ TABLE result WITH KEY row = 1 fname = 'FIELD1' error = abap_true TRANSPORTING NO FIELDS.
    cl_abap_unit_assert=>assert_subrc( act = sy-subrc exp = 0 ).
    READ TABLE result WITH KEY row = 2 fname = 'FIELD6' error = abap_true TRANSPORTING NO FIELDS.
    cl_abap_unit_assert=>assert_subrc( act = sy-subrc exp = 0 ).

  ENDMETHOD.

  METHOD hashed_table_input.

    DATA: hashed_cases TYPE HASHED TABLE OF ty_case WITH UNIQUE KEY field1,
          rules        TYPE zcl_adata_validator=>ty_rules_t.

    hashed_cases = VALUE #(
      ( field1 = '19000000' field6 = 'bad1' )
      ( field1 = '20201132' field6 = 'bad2' )
    ).

    rules = VALUE #(
      ( fname = 'FIELD1' required = abap_true user_type = zcl_adata_validator=>c_type_date )
      ( fname = 'FIELD6' required = abap_true user_type = zcl_adata_validator=>c_type_email )
    ).

    DATA(validator) = NEW zcl_adata_validator( ).
    TRY.
        DATA(result) = validator->validate(
          rules = rules
          data  = hashed_cases
        ).
      CATCH zcx_adv_exception INTO DATA(ex).
        cl_abap_unit_assert=>fail( msg = ex->get_text( ) ).
    ENDTRY.

    cl_abap_unit_assert=>assert_equals( act = lines( result ) exp = 4 ).
    READ TABLE result WITH KEY row = 1 fname = 'FIELD1' error = abap_true TRANSPORTING NO FIELDS.
    cl_abap_unit_assert=>assert_subrc( act = sy-subrc exp = 0 ).
    READ TABLE result WITH KEY row = 2 fname = 'FIELD1' error = abap_true TRANSPORTING NO FIELDS.
    cl_abap_unit_assert=>assert_subrc( act = sy-subrc exp = 0 ).
    READ TABLE result WITH KEY row = 1 fname = 'FIELD6' error = abap_true TRANSPORTING NO FIELDS.
    cl_abap_unit_assert=>assert_subrc( act = sy-subrc exp = 0 ).
    READ TABLE result WITH KEY row = 2 fname = 'FIELD6' error = abap_true TRANSPORTING NO FIELDS.
    cl_abap_unit_assert=>assert_subrc( act = sy-subrc exp = 0 ).

  ENDMETHOD.

  METHOD packed_not_timestamp_element.

    DATA(validator) = NEW zcl_adata_validator( ).

    DATA(res_dec) = validator->validate_by_element(
      data    = '12345'
      element = 'APPSK'
    ).
    cl_abap_unit_assert=>assert_equals(
      act = res_dec-type
      exp = zcl_adata_validator=>c_type_packed
      msg = 'APPSK (DEC 15,0) should be detected as PACKED, not TIMESTAMP.'
    ).
    cl_abap_unit_assert=>assert_equals( act = res_dec-valid exp = abap_true ).

    DATA(res_quan_dec) = validator->validate_by_element(
      data    = '12.345'
      element = 'JBAMENGE'
    ).
    cl_abap_unit_assert=>assert_equals(
      act = res_quan_dec-type
      exp = zcl_adata_validator=>c_type_packed
      msg = 'JBAMENGE (QUAN 15,5) should be detected as PACKED, not TIMESTAMP.'
    ).
    cl_abap_unit_assert=>assert_equals( act = res_quan_dec-valid exp = abap_true ).

    DATA(res_quan_time) = validator->validate_by_element(
      data    = '123'
      element = 'MCWM_AE_AQ'
    ).
    cl_abap_unit_assert=>assert_equals(
      act = res_quan_time-type
      exp = zcl_adata_validator=>c_type_packed
      msg = 'MCWM_AE_AQ (QUAN 15,0 with TIME in domain) should be detected as PACKED, not TIMESTAMP.'
    ).
    cl_abap_unit_assert=>assert_equals( act = res_quan_time-valid exp = abap_true ).

  ENDMETHOD.

ENDCLASS.
