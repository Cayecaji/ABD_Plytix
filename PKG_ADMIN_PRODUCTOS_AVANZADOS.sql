create or replace PACKAGE BODY PKG_ADMIN_PRODUCTOS_AVANZADO AS

  FUNCTION F_VALIDAR_PLAN_SUFICIENTE(p_cuenta_id IN CUENTA.ID%TYPE)
  RETURN VARCHAR2 IS
    -- Variables para conteos actuales
    v_num_productos           NUMBER;
    v_num_activos             NUMBER;
    v_num_categorias_producto NUMBER;
    v_num_categorias_activo   NUMBER;
    v_num_relaciones          NUMBER;

    -- Variables para límites del plan
    v_plan_id                 PLAN.ID%TYPE;
    v_lim_productos           PLAN.PRODUCTOS%TYPE;
    v_lim_activos             PLAN.ACTIVOS%TYPE;
    v_lim_cat_producto        PLAN.CATEGORIASPRODUCTO%TYPE;
    v_lim_cat_activo          PLAN.CATEGORIASACTIVOS%TYPE;
    v_lim_relaciones          PLAN.RELACIONES%TYPE;

     v_mensaje VARCHAR2(500);
    
    -- Excepción personalizada
    EXCEPTION_PLAN_NO_ASIGNADO EXCEPTION;
    PRAGMA EXCEPTION_INIT(EXCEPTION_PLAN_NO_ASIGNADO, -20001);

  BEGIN
    -- Obtener ID del plan
    SELECT plan_id INTO v_plan_id
    FROM cuenta
    WHERE id = p_cuenta_id;

    -- Si el plan es NULL, lanzar excepción
    IF v_plan_id IS NULL THEN
      RAISE EXCEPTION_PLAN_NO_ASIGNADO;
    END IF;

    -- Obtener límites del plan
    SELECT productos, activos, categoriasproducto, categoriasactivos, relaciones
    INTO v_lim_productos, v_lim_activos, v_lim_cat_producto, v_lim_cat_activo, v_lim_relaciones
    FROM plan
    WHERE id = v_plan_id;

    -- Contar recursos actuales
    SELECT COUNT(*) INTO v_num_productos
    FROM producto
    WHERE cuenta_id = p_cuenta_id;

    SELECT COUNT(*) INTO v_num_activos
    FROM activo
    WHERE cuenta_id = p_cuenta_id;

    SELECT COUNT(*) INTO v_num_categorias_producto
    FROM categoria_producto
    WHERE cuenta_id = p_cuenta_id;

    SELECT COUNT(*) INTO v_num_categorias_activo
    FROM categoria_activo
    WHERE cuenta_id = p_cuenta_id;

    SELECT COUNT(*) INTO v_num_relaciones
    FROM relacionado
    WHERE cuenta_id = p_cuenta_id;

    -- Comparar límites
    IF v_num_productos > v_lim_productos THEN
      RETURN 'INSUFICIENTE: PRODUCTOS';
    ELSIF v_num_activos > v_lim_activos THEN
      RETURN 'INSUFICIENTE: ACTIVOS';
    ELSIF v_num_categorias_producto > v_lim_cat_producto THEN
      RETURN 'INSUFICIENTE: CATEGORIASPRODUCTO';
    ELSIF v_num_categorias_activo > v_lim_cat_activo THEN
      RETURN 'INSUFICIENTE: CATEGORIAS_ACTIVOS';
    ELSIF v_num_relaciones > v_lim_relaciones THEN
      RETURN 'INSUFICIENTE: RELACIONES';
    ELSE
      RETURN 'SUFICIENTE';
    END IF;

    EXCEPTION
    
    WHEN NO_DATA_FOUND THEN
      v_mensaje := SUBSTR(SQLCODE || ' - ' || SQLERRM, 1, 500);
        INSERT INTO traza (fecha, usuario, causante, descripcion)
        VALUES (SYSDATE, USER, $$PLSQL_UNIT, v_mensaje);
        COMMIT;
      RAISE;
    WHEN EXCEPTION_PLAN_NO_ASIGNADO THEN
      RAISE_APPLICATION_ERROR(-20001, 'La cuenta no tiene un plan asignado.');
    WHEN OTHERS THEN
      BEGIN
        v_mensaje := SUBSTR(SQLCODE || ' - ' || SQLERRM, 1, 500);
        INSERT INTO traza (fecha, usuario, causante, descripcion)
        VALUES (SYSDATE, USER, $$PLSQL_UNIT, v_mensaje);
        COMMIT;
        RAISE;
      END;
  END F_VALIDAR_PLAN_SUFICIENTE;



  FUNCTION F_LISTA_CATEGORIAS_PRODUCTO(p_producto_gtin IN PRODUCTO.GTIN%TYPE,
  p_cuenta_id IN PRODUCTO.CUENTA_ID%TYPE) RETURN VARCHAR2 IS
  v_cadena VARCHAR2(500);
   Vmensaje varchar2(500);
   v_contador NUMBER;
  
  CURSOR c_categorias is
    SELECT C.NOMBRE FROM CATEGORIA_PRODUCTO CP
    JOIN CATEGORIA C ON C.ID = CP.CATEGORIA_ID
    WHERE  CP.CUENTA_ID = p_cuenta_id;
  
  
  BEGIN
    SELECT COUNT(*)
    INTO  v_contador
    FROM PRODUCTO
    WHERE GTIN = p_producto_gtin AND CUENTA_ID = p_cuenta_id;

    IF v_contador = 0 THEN
        RAISE NO_DATA_FOUND;
    END IF;
    
  FOR l_categoria IN c_categorias LOOP
        v_cadena := v_cadena || l_categoria.NOMBRE || ';';
    END LOOP;
    RETURN v_cadena;

  EXCEPTION
        WHEN NO_DATA_FOUND THEN
        Vmensaje := SUBSTR(SQLCODE || ' - ' || SQLERRM, 1, 500);
        insert into traza values (sysdate,user, $$PLSQL_UNIT,Vmensaje);
        DBMS_OUTPUT.PUT_LINE('No existe el producto o cuenta con identidicador: ' || p_producto_gtin || ' ' || p_cuenta_id);
        COMMIT;
        RAISE;
  
  END F_LISTA_CATEGORIAS_PRODUCTO;

  PROCEDURE P_MIGRAR_PRODUCTOS_A_CATEGORIA(
    p_cuenta_id IN CUENTA.ID%TYPE,
    p_categoria_origen_id IN CATEGORIA.ID%TYPE, 
    p_categoria_destino_id IN CATEGORIA.ID%TYPE
  ) IS
    v_dummy number;
    Vmensaje varchar(500);
    
    -- Cursor explícito para productos de la categoría de origen de la cuenta dada
    CURSOR c_productos IS
        SELECT PRODUCTO_GTIN
        FROM CATEGORIA_PRODUCTO 
        WHERE CATEGORIA_ID = p_categoria_origen_id AND CUENTA_ID = p_cuenta_id
        FOR UPDATE;
    
  BEGIN
    BEGIN
    -- Verificar que la cuenta exista
    SELECT 1 INTO v_dummy
    FROM CUENTA
    WHERE ID = p_cuenta_id;

    -- Verificar que exista la categoria origen
    SELECT 1 INTO v_dummy
    FROM CATEGORIA
    WHERE ID = p_categoria_origen_id AND CUENTA_ID = p_cuenta_id;

    -- Verificar que exista la categoria destino
    SELECT 1 INTO v_dummy
    FROM CATEGORIA
    WHERE ID = p_categoria_destino_id
      AND CUENTA_ID = p_cuenta_id;

    -- Modificar la categoria de los productos por la categoria destino
    FOR rec IN c_productos LOOP
        UPDATE CATEGORIA_PRODUCTO
        SET CATEGORIA_ID = p_categoria_destino_id
        WHERE PRODUCTO_GTIN = rec.PRODUCTO_GTIN
          AND CATEGORIA_ID = p_categoria_origen_id;
    END LOOP;

    COMMIT;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        Vmensaje := SUBSTR(SQLCODE || ' - ' || SQLERRM, 1, 500);
        ROLLBACK;
        insert into TRAZA values (sysdate,user, $$PLSQL_UNIT,Vmensaje);
        DBMS_OUTPUT.PUT_LINE('La cuenta, categoria de origen o categoria de destino 
        no exiten');
        COMMIT;
        RAISE;
    
END;
    
  END P_MIGRAR_PRODUCTOS_A_CATEGORIA;

PROCEDURE P_REPLICAR_ATRIBUTOS(
    p_cuenta_id             IN CUENTA.ID%TYPE,
    p_producto_gtin_origen  IN PRODUCTO.GTIN%TYPE,
    p_producto_gtin_destino IN PRODUCTO.GTIN%TYPE
) IS
    v_count       INTEGER;
    v_mensaje     VARCHAR2(500);
BEGIN
    -- Verificar existencia del producto origen
    SELECT COUNT(*) INTO v_count FROM PRODUCTO 
    WHERE GTIN = p_producto_gtin_origen AND CUENTA_ID = p_cuenta_id;
    IF v_count = 0 THEN
        RAISE NO_DATA_FOUND;
    END IF;

    -- Verificar existencia del producto destino
    SELECT COUNT(*) INTO v_count FROM PRODUCTO 
    WHERE GTIN = p_producto_gtin_destino AND CUENTA_ID = p_cuenta_id;
    IF v_count = 0 THEN
        RAISE NO_DATA_FOUND;
    END IF;

    -- Iterar sobre los atributos del producto origen
    FOR r IN (
        SELECT ap.ATRIBUTO_ID, ap.VALOR
        FROM ATRIBUTO_PRODUCTO ap
        WHERE ap.PRODUCTO_GTIN = p_producto_gtin_origen
    ) LOOP
        -- Verificar si ya existe el atributo para el producto destino
        SELECT COUNT(*) INTO v_count
        FROM ATRIBUTO_PRODUCTO
        WHERE PRODUCTO_GTIN = p_producto_gtin_destino
          AND ATRIBUTO_ID = r.ATRIBUTO_ID;

        IF v_count = 0 THEN
            -- Insertar nuevo atributo
            INSERT INTO ATRIBUTO_PRODUCTO (
                PRODUCTO_GTIN,
                ATRIBUTO_ID,
                VALOR
            ) VALUES (
                p_producto_gtin_destino,
                r.ATRIBUTO_ID,
                r.VALOR
            );
        ELSE
            -- Actualizar valor del atributo existente
            UPDATE ATRIBUTO_PRODUCTO
            SET VALOR = r.VALOR
            WHERE PRODUCTO_GTIN = p_producto_gtin_destino
              AND ATRIBUTO_ID = r.ATRIBUTO_ID;
        END IF;
    END LOOP;

    COMMIT;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        v_mensaje := SUBSTR(SQLCODE || ' - ' || SQLERRM, 1, 500);
        INSERT INTO TRAZA VALUES (SYSDATE, USER, $$PLSQL_UNIT, v_mensaje);
        DBMS_OUTPUT.PUT_LINE('No existe el producto o cuenta con identificador: ' || 
            p_producto_gtin_origen || ' o ' || p_producto_gtin_destino || 
            ' / cuenta: ' || p_cuenta_id);
        COMMIT;
        RAISE;

    WHEN OTHERS THEN
        v_mensaje := SUBSTR(SQLCODE || ' - ' || SQLERRM, 1, 500);
        ROLLBACK;
        INSERT INTO TRAZA VALUES (SYSDATE, USER, $$PLSQL_UNIT, v_mensaje);
        DBMS_OUTPUT.PUT_LINE('Error inesperado: ' || v_mensaje);
        COMMIT;
        RAISE;
END;


END PKG_ADMIN_PRODUCTOS_AVANZADO;