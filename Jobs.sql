CREATE OR REPLACE PROCEDURE limpia_traza IS
BEGIN
  DELETE FROM TRAZA 
  WHERE FECHA < ADD_MONTHS(SYSDATE, -12); 
  
  COMMIT;
END;
/
--El job
BEGIN
  DBMS_SCHEDULER.CREATE_JOB (
    job_name        => 'J_LIMPIA_TRAZA',
    job_type        => 'STORED_PROCEDURE',
    job_action      => 'limpia_traza',
    start_date      => SYSTIMESTAMP, --el job empieza en la fecha actual
    repeat_interval => 'FREQ=WEEKLY;BYDAY=MON;BYHOUR=2', -- Todas las semanas, los lunes a las 2 AM
    enabled         => TRUE, --el job esta activado
    comments        => 'Una vez a la semana (los lunes a las 2) elimina los elementos de la tabla TRAZA que tengan mas de un año de antiguedad'
  );
END;
/

--El procedimiento
CREATE OR REPLACE PROCEDURE ACTUALIZAR_PROD IS

CURSOR c_productos_ext IS
        SELECT CUENTA_ID
        FROM PRODUCTOS_EXT;
        
    BEGIN

        FOR rec IN c_productos_ext LOOP
        PKG_ADMIN_PRODUCTOS.P_ACTUALIZAR_PRODUCTOS(rec.CUENTA_ID);
        END LOOP;

END;
/
-- El job
BEGIN
    DBMS_SCHEDULER.CREATE_JOB(
        job_name                => 'J_ACTUALIZA_PRODUCTOS',
        job_type                => 'STORED_PROCEDURE',
        job_action              => 'ACTUALIZAR_PROD',
        start_date              => SYSTIMESTAMP,
        repeat_interval         => 'FREQ=WEEKLY;BYDAY=MON;BYHOUR=2',
        enabled                 => TRUE,
        comments                => 'Una vez a la semana llama al procedimiento P_ACTUALIZAR_PRODUCTOS para cada uno de los productos de la tabla PROD_EXT'
    );
END;
/