create or replace PACKAGE BODY PKG_ADMIN_PRODUCTOS AS

  FUNCTION F_OBTENER_PLAN_CUENTA(p_cuenta_id IN CUENTA.ID%TYPE) RETURN PLAN%ROWTYPE IS
    v_plan PLAN%ROWTYPE;
    v_plan_id PLAN.ID%TYPE;
    v_msg VARCHAR2(500);
    v_dummy NUMBER;

  BEGIN
     BEGIN
      SELECT 1 INTO v_dummy
      FROM CUENTA
      WHERE ID = p_cuenta_id
      AND ROWNUM = 1;
    EXCEPTION 
      WHEN NO_DATA_FOUND THEN
        INSERT INTO TRAZA VALUES (SYSDATE, USER, $$PLSQL_UNIT, 'Cuenta no válida para el usuario');
        COMMIT;
        RAISE;
    END;

    SELECT PLAN_ID INTO v_plan_id FROM CUENTA WHERE ID = p_cuenta_id;
    
    IF v_plan_id IS NULL THEN
      RAISE EXCEPTION_PLAN_NO_ASIGNADO;
    END IF;

    SELECT * INTO v_plan FROM PLAN WHERE ID = v_plan_id;
    RETURN v_plan;

  EXCEPTION
    WHEN NO_DATA_FOUND THEN
      INSERT INTO TRAZA VALUES (SYSDATE, USER, $$PLSQL_UNIT, 'Cuenta no encontrada o no pertenece al usuario');
      COMMIT;
      RAISE;
    WHEN EXCEPTION_PLAN_NO_ASIGNADO THEN
      INSERT INTO TRAZA VALUES (SYSDATE, USER, $$PLSQL_UNIT, 'Cuenta sin plan asociado');
      RAISE;
    WHEN OTHERS THEN
      v_msg := SUBSTR(SQLCODE || ' - ' || SQLERRM, 1, 500);
      INSERT INTO TRAZA VALUES (SYSDATE, USER, $$PLSQL_UNIT, v_msg);
      DBMS_OUTPUT.PUT_LINE(v_msg);
      COMMIT;
      RAISE;
  END F_OBTENER_PLAN_CUENTA;

  FUNCTION F_CONTAR_PRODUCTOS_CUENTA(p_cuenta_id IN CUENTA.ID%TYPE) RETURN NUMBER IS
    v_count NUMBER;
    v_msg VARCHAR2(500);
    v_dummy NUMBER;
  BEGIN
    BEGIN
      SELECT 1 INTO v_dummy
      FROM CUENTA
      WHERE ID = p_cuenta_id
      AND ROWNUM = 1;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        INSERT INTO TRAZA VALUES (SYSDATE, USER, $$PLSQL_UNIT, 'Cuenta no encontrada o no pertenece al usuario');
        COMMIT;
        RAISE;
    END;

    SELECT COUNT(*) INTO v_count FROM PRODUCTO WHERE CUENTA_ID = p_cuenta_id;
    RETURN v_count;

  EXCEPTION
    WHEN OTHERS THEN
      v_msg := SUBSTR(SQLCODE || '-' || SQLERRM, 1, 500);
      INSERT INTO TRAZA VALUES (SYSDATE, USER, $$PLSQL_UNIT, v_msg);
      DBMS_OUTPUT.PUT_LINE(v_msg);
      COMMIT;
      RAISE;
  END F_CONTAR_PRODUCTOS_CUENTA;

  FUNCTION F_VALIDAR_ATRIBUTOS_PRODUCTO(
    p_producto_gtin IN PRODUCTO.GTIN%TYPE,
    p_cuenta_id     IN PRODUCTO.CUENTA_ID%TYPE
  ) RETURN BOOLEAN IS
    v_total_attrs NUMBER;
    v_assigned_attrs NUMBER;
    v_msg VARCHAR2(500);
    v_dummy NUMBER;
  BEGIN
    -- Verificar si el producto y cuenta existen
    BEGIN
      SELECT 1 INTO v_dummy
      FROM PRODUCTO
      WHERE GTIN = p_producto_gtin AND CUENTA_ID = p_cuenta_id;
    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        INSERT INTO TRAZA VALUES (SYSDATE, USER, $$PLSQL_UNIT, 'Producto no encontrado o no pertenece a la cuenta');
        COMMIT;
        RAISE;
    END;

    SELECT COUNT(*) INTO v_total_attrs FROM ATRIBUTO WHERE CUENTA_ID = p_cuenta_id;

    SELECT COUNT(DISTINCT ATRIBUTO_ID)
    INTO v_assigned_attrs
    FROM ATRIBUTO_PRODUCTO
    WHERE PRODUCTO_GTIN = p_producto_gtin;

    RETURN v_total_attrs = v_assigned_attrs;

  EXCEPTION
    WHEN OTHERS THEN
      v_msg := SUBSTR(SQLCODE || ' ' || SQLERRM, 1, 500);
      INSERT INTO TRAZA VALUES (SYSDATE, USER, $$PLSQL_UNIT, v_msg);
      DBMS_OUTPUT.PUT_LINE(v_msg);
      RAISE;
      COMMIT;
  END F_VALIDAR_ATRIBUTOS_PRODUCTO;

  FUNCTION F_NUM_CATEGORIAS_CUENTA(p_cuenta_id IN CUENTA.ID%TYPE) RETURN NUMBER IS
    v_cuenta     INTEGER;
    v_categoria INTEGER;
    Vmensaje varchar2(500);
  BEGIN

    SELECT COUNT(*)
    INTO  v_cuenta
    FROM CUENTA
    WHERE ID = p_cuenta_id;

    IF v_cuenta = 0 THEN
        RAISE NO_DATA_FOUND;
    END IF;

    SELECT COUNT(*)
    INTO v_categoria
    FROM CATEGORIA
    WHERE CUENTA_ID = p_cuenta_id;
    
    RETURN v_categoria;
    
    EXCEPTION
        WHEN NO_DATA_FOUND THEN
        Vmensaje := SUBSTR(SQLCODE || ' - ' || SQLERRM, 1, 500);
        insert into traza values (sysdate,user, $$PLSQL_UNIT,Vmensaje);
        DBMS_OUTPUT.PUT_LINE('No existe la cuenta con identidicador: ' || p_cuenta_id);
        COMMIT;
        RAISE;
  END F_NUM_CATEGORIAS_CUENTA;

  PROCEDURE P_ACTUALIZAR_NOMBRE_PRODUCTO(
    p_producto_gtin   IN PRODUCTO.GTIN%TYPE,
    p_cuenta_id       IN PRODUCTO.CUENTA_ID%TYPE,
    p_nuevo_nombre    IN PRODUCTO.NOMBRE%TYPE
  ) IS
    v_producto INTEGER;
    Vmensaje varchar2(500);
  BEGIN
   
   
    IF p_nuevo_nombre IS NULL OR p_nuevo_nombre = '' THEN RAISE EXCEPTION_INVALID_DATA;
    END IF;

    SELECT COUNT(*) INTO v_producto FROM PRODUCTO WHERE GTIN = p_producto_gtin AND CUENTA_ID = p_cuenta_id;

    IF v_producto = 0 THEN RAISE NO_DATA_FOUND;
    END IF;

    UPDATE PRODUCTO SET NOMBRE = p_nuevo_nombre WHERE GTIN = p_producto_gtin AND CUENTA_ID = p_cuenta_id;
    
    COMMIT;

  EXCEPTION
    WHEN EXCEPTION_INVALID_DATA THEN
    Vmensaje := SUBSTR( SQLCODE ||' - '|| SQLERRM, 1, 500);
    ROLLBACK;
    insert into traza values (sysdate,user, $$PLSQL_UNIT,Vmensaje);
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('El nombre del producto no existe o es nulo');
    RAISE;

    WHEN NO_DATA_FOUND THEN
    Vmensaje := SUBSTR( SQLCODE ||' - '|| SQLERRM, 1, 500);
    ROLLBACK;
    insert into traza values (sysdate,user, $$PLSQL_UNIT,Vmensaje);
    COMMIT;
    DBMS_OUTPUT.PUT_LINE('No existe el producto asociado a la cuenta y gtin: ' || p_producto_gtin || ' ' || p_cuenta_id); 
     RAISE;
       
  END P_ACTUALIZAR_NOMBRE_PRODUCTO;
  

PROCEDURE P_ASOCIAR_ACTIVO_A_PRODUCTO(
    p_producto_gtin        IN PRODUCTO.GTIN%TYPE,
    p_producto_cuenta_id   IN PRODUCTO.CUENTA_ID%TYPE,
    p_activo_id            IN ACTIVO.ID%TYPE,
    p_activo_cuenta_id     IN ACTIVO.CUENTA_ID%TYPE
) IS
    v_dummy   NUMBER;
    Vmensaje  VARCHAR2(500);

    EXCEPTION_ASOCIACION_DUPLICADA EXCEPTION;
BEGIN
    -- Verificar que exista el producto
    SELECT 1 INTO v_dummy
    FROM PRODUCTO
    WHERE GTIN = p_producto_gtin AND CUENTA_ID = p_producto_cuenta_id;

    -- Verificar que exista el activo
    SELECT 1 INTO v_dummy
    FROM ACTIVO
    WHERE ID = p_activo_id AND CUENTA_ID = p_activo_cuenta_id;

    -- Verificar si la relacion ya existe
    BEGIN
        SELECT 1 INTO v_dummy
        FROM ACTIVO_PRODUCTO
        WHERE PRODUCTO_GTIN = p_producto_gtin
          AND PRODUCTO_CUENTA_ID = p_producto_cuenta_id
          AND ACTIVO_ID1 = p_activo_cuenta_id
          AND CUENTA_ACTIVO_ID = p_activo_id;
        
        -- Si encuentra la asociación, se lanza excepción
        RAISE EXCEPTION_ASOCIACION_DUPLICADA;

    EXCEPTION
        WHEN NO_DATA_FOUND THEN
            NULL; -- No existe, se puede continuar
    END;

    -- Si no hubo duplicado, insertamos
    INSERT INTO ACTIVO_PRODUCTO (
        PRODUCTO_GTIN,
        PRODUCTO_CUENTA_ID,
        ACTIVO_ID1,
        CUENTA_ACTIVO_ID
    ) VALUES (
        p_producto_gtin,
        p_producto_cuenta_id,
        p_activo_cuenta_id,
        p_activo_id
    );

    COMMIT;

EXCEPTION
    WHEN NO_DATA_FOUND THEN
        Vmensaje := SUBSTR(SQLCODE || ' ' || SQLERRM, 1, 500);
        ROLLBACK;
        INSERT INTO traza VALUES (SYSDATE, USER, $$PLSQL_UNIT, Vmensaje);
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('No se encontró el producto o activo con los identificadores proporcionados.');
        RAISE;

    WHEN EXCEPTION_ASOCIACION_DUPLICADA THEN
        Vmensaje := 'Asociación duplicada entre producto y activo.';
        ROLLBACK;
        INSERT INTO traza VALUES (SYSDATE, USER, $$PLSQL_UNIT, Vmensaje);
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Ya existe una asociación entre el producto y el activo.');
        RAISE;

    WHEN OTHERS THEN
        Vmensaje := SUBSTR(SQLCODE || ' ' || SQLERRM, 1, 500);
        ROLLBACK;
        INSERT INTO traza VALUES (SYSDATE, USER, $$PLSQL_UNIT, Vmensaje);
        COMMIT;
        DBMS_OUTPUT.PUT_LINE('Error inesperado: ' || Vmensaje);
        RAISE;

END P_ASOCIAR_ACTIVO_A_PRODUCTO;



PROCEDURE P_ELIMINAR_PRODUCTO_Y_ASOCIACIONES(
    p_producto_gtin IN PRODUCTO.GTIN%TYPE,
    p_cuenta_id     IN PRODUCTO.CUENTA_ID%TYPE
) IS
    v_dummy   NUMBER;
    Vmensaje  VARCHAR2(500);
BEGIN
    -- Verificar que el producto exista
    SELECT 1 INTO v_dummy
    FROM PRODUCTO
    WHERE GTIN = p_producto_gtin AND CUENTA_ID = p_cuenta_id;

    -- Borrar asociaciones en orden correcto para evitar violaciones de constraints

    DELETE FROM ACTIVO_PRODUCTO
    WHERE PRODUCTO_GTIN = p_producto_gtin
      AND PRODUCTO_CUENTA_ID = p_cuenta_id;

    DELETE FROM ATRIBUTO_PRODUCTO
    WHERE PRODUCTO_GTIN = p_producto_gtin
      AND CUENTA_ID = p_cuenta_id;

    DELETE FROM CATEGORIA_PRODUCTO
    WHERE PRODUCTO_GTIN = p_producto_gtin
      AND CUENTA_ID = p_cuenta_id;

    DELETE FROM RELACIONADO
    WHERE (PRODUCTO_GTIN = p_producto_gtin AND CUENTA_ID = p_cuenta_id);

    -- Finalmente eliminar el producto
    DELETE FROM PRODUCTO
    WHERE GTIN = p_producto_gtin
      AND CUENTA_ID = p_cuenta_id;

    DBMS_OUTPUT.PUT_LINE('Producto y asociaciones eliminadas correctamente.');
    COMMIT;

  EXCEPTION
    WHEN NO_DATA_FOUND THEN
        Vmensaje := 'Producto no encontrado: ' || p_producto_gtin || ', cuenta: ' || p_cuenta_id;
        ROLLBACK;
        INSERT INTO traza VALUES (SYSDATE, USER, $$PLSQL_UNIT, Vmensaje);
        DBMS_OUTPUT.PUT_LINE(Vmensaje);
        COMMIT;
        RAISE;
  END P_ELIMINAR_PRODUCTO_Y_ASOCIACIONES;



  PROCEDURE P_ACTUALIZAR_PRODUCTOS(p_cuenta_id IN CUENTA.ID%TYPE) IS
  CURSOR c_productos IS
    SELECT sku, nombre, textocorto, creado, gtin
    FROM producto
    WHERE cuenta_id = p_cuenta_id;

    v_nombre_actual producto.nombre%TYPE;
    Vmensaje VARCHAR2(500);
  
  BEGIN
  -- 1. Insertar o actualizar productos desde PRODUCTOS_EXT
  FOR r IN c_productos LOOP
    BEGIN
      SELECT nombre INTO v_nombre_actual
      FROM producto
      WHERE sku = r.sku AND cuenta_id = p_cuenta_id;

      -- Si el nombre cambió, actualizamos
      
    
      IF v_nombre_actual != r.nombre THEN
        P_ACTUALIZAR_NOMBRE_PRODUCTO(
          p_producto_gtin => r.gtin,
          p_cuenta_id => p_cuenta_id,
          p_nuevo_nombre => r.nombre
        );
      END IF;

    EXCEPTION
      WHEN NO_DATA_FOUND THEN
        -- No existe, se inserta el producto
        INSERT INTO producto (sku, nombre, textocorto, creado, cuenta_id)
        VALUES (r.sku, r.nombre, r.textocorto, r.creado, p_cuenta_id);
    END;
  END LOOP;

  -- 2. Eliminar productos que ya no están en PRODUCTOS_EXT
  FOR r_prod IN (
    SELECT p.gtin
    FROM PRODUCTO p
    WHERE p.cuenta_id = p_cuenta_id
      AND NOT EXISTS (
        SELECT 1
        FROM productos_ext pe
        WHERE pe.cuenta_id = p_cuenta_id
          AND pe.sku = p.sku
      )
  ) LOOP
    P_ELIMINAR_PRODUCTO_Y_ASOCIACIONES(r_prod.gtin, p_cuenta_id);
  END LOOP;
  

  EXCEPTION
    WHEN OTHERS THEN
      Vmensaje := SUBSTR(SQLCODE || ' - ' || SQLERRM, 1, 500);
      ROLLBACK;
      INSERT INTO traza (fecha, usuario, causante, descripcion)
      VALUES (SYSDATE, USER, $$PLSQL_UNIT, Vmensaje);
      COMMIT;
      RAISE;
  END P_ACTUALIZAR_PRODUCTOS;




  
  PROCEDURE P_CREAR_USUARIO( 
    p_usuario IN USUARIO%ROWTYPE,
    p_rol     IN VARCHAR,
    p_password IN VARCHAR
  ) AS
    e_Usuario_Existe EXCEPTION;
    PRAGMA EXCEPTION_INIT(e_Usuario_Existe, -01920); -- Usuario ya existe

    Vmensaje VARCHAR2(500);
  BEGIN
-- Crear el usuario
    EXECUTE IMMEDIATE 'CREATE USER ' || p_usuario.NOMBREUSUARIO || 
                      ' IDENTIFIED BY "' || p_password || '"';

    -- Asignar el rol
    EXECUTE IMMEDIATE 'GRANT ' || p_rol || ' TO ' || p_usuario.NOMBREUSUARIO;

   -- Sinonimos
   FOR t IN (
    SELECT COLUMN_VALUE AS nombre_tabla
    FROM TABLE(SYS.ODCIVARCHAR2LIST(
      'ACTIVO', 'ACTIVO_CATEGORIA', 'ACTIVO_PRODUCTO', 'ATRIBUTO', 'ATRIBUTO_PRODUCTO',
      'CATEGORIA', 'CATEGORIA_ACTIVO', 'CATEGORIA_PRODUCTO', 'CUENTA', 'PLAN',
      'PRODUCTO', 'PRODUCTOS_EXT', 'RELACIONADO', 'TRAZA', 'USUARIO', 'VM_PRODUCTOS'
    ))
  ) LOOP
    
    EXECUTE IMMEDIATE 'CREATE OR REPLACE SYNONYM ' || p_usuario.NOMBREUSUARIO || '.' || t.nombre_tabla ||
                          ' FOR plytix.' || t.nombre_tabla;
  END LOOP;
  
  -- Asignar perfil de Usuario ESTANDAR
  EXECUTE IMMEDIATE 'ALTER USER ' || p_usuario.NOMBREUSUARIO || ' PROFILE PUSUARIO_ESTANDAR';
  -- Asignar cuota de 100M en tablespace plytix
  EXECUTE IMMEDIATE 'ALTER USER ' || p_usuario.NOMBREUSUARIO || ' QUOTA 100M ON TS_PLYTIX';

  --Guardar informacion en tabla usuario
 INSERT INTO USUARIO VALUES p_usuario;

  COMMIT;

  

  EXCEPTION
    WHEN e_Usuario_Existe THEN
      Vmensaje := 'Usuario ya existe: ' || p_usuario.NOMBREUSUARIO;
      ROLLBACK;
      INSERT INTO TRAZA (fecha, usuario, causante, descripcion)
      VALUES (SYSDATE, user, $$PLSQL_UNIT, Vmensaje);
      COMMIT;
      RAISE;
    WHEN OTHERS THEN
      Vmensaje := SUBSTR(SQLCODE || ' - ' || SQLERRM, 1, 500);
      ROLLBACK;
      INSERT INTO TRAZA (fecha, usuario, causante, descripcion)
      VALUES (SYSDATE, USER, $$PLSQL_UNIT, Vmensaje);
      COMMIT;
      RAISE;
  END P_CREAR_USUARIO;



END PKG_ADMIN_PRODUCTOS;