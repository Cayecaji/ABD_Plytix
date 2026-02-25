SELECT * FROM DBA_USERS;
SELECT * FROM DBA_DATA_FILES;
SELECT * FROM dba_indexes WHERE OWNER = 'PLYTIX';
--1. CREACION DEL USUARIO Y TABLESPACES

--CREAR INDICES
CREATE TABLESPACE TS_PLYTIX DATAFILE 'C:\APP\ALUMNOS\ORADATA\ORCL\PLYTIX01.DBF'
SIZE 100M AUTOEXTEND ON;

CREATE TABLESPACE TS_INDICES DATAFILE 'C:\APP\ALUMNOS\ORADATA\ORCL\PLYTIX02.DBF'
SIZE 50M AUTOEXTEND ON;

--CREAR USUARIO
CREATE USER PLYTIX IDENTIFIED BY PLYTIX
DEFAULT TABLESPACE TS_PLYTIX
QUOTA 500M ON TS_PLYTIX
QUOTA 50M ON TS_INDICES;

--DAR PRIVILEGIOS
GRANT CREATE TABLE, CREATE VIEW, CREATE MATERIALIZED VIEW TO PLYTIX;
GRANT CREATE PROCEDURE, CREATE SEQUENCE TO PLYTIX;
GRANT CREATE PROFILE TO PLYTIX;
---Necesario para algunos procedimientos
GRANT CREATE USER TO plytix;
GRANT ALTER USER TO plytix;
GRANT DROP USER TO plytix;
GRANT CREATE ANY SYNONYM TO PLYTIX;
GRANT DROP ANY SYNONYM TO PLYTIX;
GRANT GRANT ANY ROLE TO plytix;
GRANT CREATE ANY CONTEXT TO PLYTIX;
GRANT CREATE JOB TO PLYTIX;


--2.CREAR ESQUEMA
-- Generado por Oracle SQL Developer Data Modeler 23.1.0.087.0806
--   en:        2025-04-02 11:45:42 CEST
--   sitio:      Oracle Database 11g
--   tipo:      Oracle Database 11g



-- predefined type, no DDL - MDSYS.SDO_GEOMETRY

-- predefined type, no DDL - XMLTYPE

CREATE TABLE activo (
    id        INTEGER NOT NULL,
    nombre    VARCHAR2(32 CHAR) NOT NULL,
    tama o    INTEGER NOT NULL,
    tipo      VARCHAR2(32 CHAR),
    url       VARCHAR2(128 CHAR),
    cuenta_id INTEGER NOT NULL
);

ALTER TABLE activo ADD CONSTRAINT activo_pk PRIMARY KEY ( cuenta_id ) USING INDEX TABLESPACE TS_INDICES;

CREATE TABLE atributo (
    id        INTEGER NOT NULL,
    nombre    VARCHAR2(32 CHAR) NOT NULL,
    tipo      VARCHAR2(32 CHAR),
    creado    DATE NOT NULL,
    cuenta_id INTEGER NOT NULL
);

ALTER TABLE atributo ADD CONSTRAINT atributo_pk PRIMARY KEY ( id, cuenta_id ) USING INDEX TABLESPACE TS_INDICES;

CREATE TABLE atributo_producto (
    valor         INTEGER NOT NULL,
    producto_gtin VARCHAR2(128) NOT NULL,
    producto_id   INTEGER NOT NULL,
    atributo_id   INTEGER NOT NULL,
    atributo_id1  INTEGER NOT NULL
);

ALTER TABLE atributo_producto
    ADD CONSTRAINT atributo_producto_pk PRIMARY KEY ( producto_gtin,
                                                      producto_id,
                                                      atributo_id,
                                                      atributo_id1 ) USING INDEX TABLESPACE TS_INDICES;

CREATE TABLE categoria (
    id        INTEGER NOT NULL,
    nombre    VARCHAR2(32) NOT NULL,
    cuenta_id INTEGER NOT NULL
);

ALTER TABLE categoria ADD CONSTRAINT categoria_pk PRIMARY KEY ( id,
                                                                cuenta_id ) USING INDEX TABLESPACE TS_INDICES;

CREATE TABLE categoria_activo (
    id        INTEGER NOT NULL,
    nombre    VARCHAR2(32 CHAR) NOT NULL,
    cuenta_id INTEGER NOT NULL
);

ALTER TABLE categoria_activo ADD CONSTRAINT categoria_activo_pk PRIMARY KEY ( id,
                                                                              cuenta_id ) USING INDEX TABLESPACE TS_INDICES;

CREATE TABLE cuenta (
    id              INTEGER NOT NULL,
    nombre          VARCHAR2(32 CHAR) NOT NULL,
    direccionfiscal VARCHAR2(128 CHAR) NOT NULL,
    nif             VARCHAR2(32 CHAR) NOT NULL,
    fechaalta       DATE NOT NULL,
    plan_id         INTEGER NOT NULL,
    usuario_id      INTEGER
);

CREATE UNIQUE INDEX cuenta__idx ON
    cuenta (
        usuario_id
    ASC );

ALTER TABLE cuenta ADD CONSTRAINT cuenta_pk PRIMARY KEY ( id ) USING INDEX TABLESPACE TS_INDICES;

CREATE TABLE plan (
    id                 INTEGER NOT NULL,
    nombre             VARCHAR2(32) NOT NULL,
    productos          INTEGER,
    activos            INTEGER,
    almacenamiento     VARCHAR2(32 CHAR) NOT NULL,
    categoriasproducto INTEGER NOT NULL,
    categoriasactivos  INTEGER NOT NULL,
    relaciones         INTEGER NOT NULL,
    precio             INTEGER NOT NULL
);

ALTER TABLE plan ADD CONSTRAINT plan_pk PRIMARY KEY ( id ) USING INDEX TABLESPACE TS_INDICES;

CREATE TABLE producto (
    nombre     VARCHAR2(32 CHAR) NOT NULL,
    sku        VARCHAR2(128 CHAR) NOT NULL,
    gtin       VARCHAR2(128) NOT NULL,
    miniatura  BLOB,
    textocorto VARCHAR2(128 CHAR),
    creado     DATE,
    modificado DATE,
    cuenta_id  INTEGER NOT NULL
);

ALTER TABLE producto ADD CONSTRAINT producto_pk PRIMARY KEY ( gtin,
                                                              cuenta_id ) USING INDEX TABLESPACE TS_INDICES;

CREATE TABLE relacionado (
    nombre         VARCHAR2(32 CHAR) NOT NULL,
    sentido        VARCHAR2(32 CHAR),
    producto_gtin  VARCHAR2(128) NOT NULL,
    producto_gtin2 VARCHAR2(128) NOT NULL,
    producto_id2   INTEGER NOT NULL,
    producto_id    INTEGER NOT NULL
);

ALTER TABLE relacionado
    ADD CONSTRAINT relacionado_pk PRIMARY KEY ( producto_gtin,
                                                producto_id,
                                                producto_gtin2,
                                                producto_id2 ) USING INDEX TABLESPACE TS_INDICES;

CREATE TABLE relation_13 (
    producto_gtin VARCHAR2(128) NOT NULL,
    producto_id   INTEGER NOT NULL,
    activo_id1    INTEGER NOT NULL
);

ALTER TABLE relation_13
    ADD CONSTRAINT relation_13_pk PRIMARY KEY ( producto_gtin,
                                                producto_id,
                                                activo_id1 ) USING INDEX TABLESPACE TS_INDICES;

CREATE TABLE relation_17 (
    activo_cuenta_id     INTEGER NOT NULL,
    categoria_activo_id  INTEGER NOT NULL,
    categoria_activo_id1 INTEGER NOT NULL
);

ALTER TABLE relation_17
    ADD CONSTRAINT relation_17_pk PRIMARY KEY ( activo_cuenta_id,
                                                categoria_activo_id,
                                                categoria_activo_id1 ) USING INDEX TABLESPACE TS_INDICES;

CREATE TABLE relation_5 (
    producto_gtin VARCHAR2(128) NOT NULL,
    producto_id   INTEGER NOT NULL,
    categoria_id  INTEGER NOT NULL,
    categoria_id1 INTEGER NOT NULL
);

ALTER TABLE relation_5
    ADD CONSTRAINT relation_5_pk PRIMARY KEY ( producto_gtin,
                                               producto_id,
                                               categoria_id,
                                               categoria_id1 ) USING INDEX TABLESPACE TS_INDICES;

CREATE TABLE usuario (
    id             INTEGER NOT NULL,
    nombreusuario  VARCHAR2(64 CHAR) NOT NULL,
    nombrecompleto VARCHAR2(64 CHAR) NOT NULL,
    avatar         BLOB,
    email          VARCHAR2(32) ENCRYPT,
    telefono       VARCHAR2(64 CHAR) ENCRYPT,
    cuenta_id      INTEGER NOT NULL
);

CREATE INDEX usuario_idx 
ON usuario (cuenta_id ASC)
TABLESPACE TS_INDICES;


ALTER TABLE usuario ADD CONSTRAINT usuario_pk PRIMARY KEY ( id ) USING INDEX TABLESPACE TS_INDICES;

ALTER TABLE relation_17
    ADD CONSTRAINT "17_Categoria_Activo_FK" FOREIGN KEY ( categoria_activo_id,
                                                          categoria_activo_id1 )
        REFERENCES categoria_activo ( id,
                                      cuenta_id );

ALTER TABLE activo
    ADD CONSTRAINT activo_cuenta_fk FOREIGN KEY ( cuenta_id )
        REFERENCES cuenta ( id );

ALTER TABLE atributo
    ADD CONSTRAINT atributo_cuenta_fk FOREIGN KEY ( cuenta_id )
        REFERENCES cuenta ( id );

ALTER TABLE atributo_producto
    ADD CONSTRAINT atributo_producto_atributo_fk FOREIGN KEY ( atributo_id,
                                                               atributo_id1 )
        REFERENCES atributo ( id,
                              cuenta_id );

ALTER TABLE atributo_producto
    ADD CONSTRAINT atributo_producto_producto_fk FOREIGN KEY ( producto_gtin,
                                                               producto_id )
        REFERENCES producto ( gtin,
                              cuenta_id );

ALTER TABLE categoria_activo
    ADD CONSTRAINT categoria_activo_cuenta_fk FOREIGN KEY ( cuenta_id )
        REFERENCES cuenta ( id );

ALTER TABLE categoria
    ADD CONSTRAINT categoria_cuenta_fk FOREIGN KEY ( cuenta_id )
        REFERENCES cuenta ( id );

ALTER TABLE cuenta
    ADD CONSTRAINT cuenta_plan_fk FOREIGN KEY ( plan_id )
        REFERENCES plan ( id );

ALTER TABLE cuenta
    ADD CONSTRAINT cuenta_usuario_fk FOREIGN KEY ( usuario_id )
        REFERENCES usuario ( id );

ALTER TABLE producto
    ADD CONSTRAINT producto_cuenta_fk FOREIGN KEY ( cuenta_id )
        REFERENCES cuenta ( id );

ALTER TABLE relacionado
    ADD CONSTRAINT relacionado_producto_fk FOREIGN KEY ( producto_gtin,
                                                         producto_id )
        REFERENCES producto ( gtin,
                              cuenta_id );

ALTER TABLE relacionado
    ADD CONSTRAINT relacionado_producto_fkv2 FOREIGN KEY ( producto_gtin2,
                                                           producto_id2 )
        REFERENCES producto ( gtin,
                              cuenta_id );

ALTER TABLE relation_13
    ADD CONSTRAINT relation_13_activo_fk FOREIGN KEY ( activo_id1 )
        REFERENCES activo ( cuenta_id );

ALTER TABLE relation_13
    ADD CONSTRAINT relation_13_producto_fk FOREIGN KEY ( producto_gtin,
                                                         producto_id )
        REFERENCES producto ( gtin,
                              cuenta_id );

ALTER TABLE relation_17
    ADD CONSTRAINT relation_17_activo_fk FOREIGN KEY ( activo_cuenta_id )
        REFERENCES activo ( cuenta_id );

ALTER TABLE relation_5
    ADD CONSTRAINT relation_5_categoria_fk FOREIGN KEY ( categoria_id,
                                                         categoria_id1 )
        REFERENCES categoria ( id,
                               cuenta_id );

ALTER TABLE relation_5
    ADD CONSTRAINT relation_5_producto_fk FOREIGN KEY ( producto_gtin,
                                                        producto_id )
        REFERENCES producto ( gtin,
                              cuenta_id );

ALTER TABLE usuario
    ADD CONSTRAINT usuario_cuenta_fk FOREIGN KEY ( cuenta_id )
        REFERENCES cuenta ( id );

ALTER TABLE usuario
    ADD CONSTRAINT usuario_cuenta_fkv2 FOREIGN KEY ( cuenta_id2 )
        REFERENCES cuenta ( id );



-- Informe de Resumen de Oracle SQL Developer Data Modeler: 
-- 
-- CREATE TABLE                            13
-- CREATE INDEX                             2
-- ALTER TABLE                             32
-- CREATE VIEW                              0
-- ALTER VIEW                               0
-- CREATE PACKAGE                           0
-- CREATE PACKAGE BODY                      0
-- CREATE PROCEDURE                         0
-- CREATE FUNCTION                          0
-- CREATE TRIGGER                           0
-- ALTER TRIGGER                            0
-- CREATE COLLECTION TYPE                   0
-- CREATE STRUCTURED TYPE                   0
-- CREATE STRUCTURED TYPE BODY              0
-- CREATE CLUSTER                           0
-- CREATE CONTEXT                           0
-- CREATE DATABASE                          0
-- CREATE DIMENSION                         0
-- CREATE DIRECTORY                         0
-- CREATE DISK GROUP                        0
-- CREATE ROLE                              0
-- CREATE ROLLBACK SEGMENT                  0
-- CREATE SEQUENCE                          0
-- CREATE MATERIALIZED VIEW                 0
-- CREATE MATERIALIZED VIEW LOG             0
-- CREATE SYNONYM                           0
-- CREATE TABLESPACE                        0
-- CREATE USER                              0
-- 
-- DROP TABLESPACE                          0
-- DROP DATABASE                            0
-- 
-- REDACTION POLICY                         0
-- 
-- ORDS DROP SCHEMA                         0
-- ORDS ENABLE SCHEMA                       0
-- ORDS ENABLE OBJECT                       0
-- 
-- ERRORS                                   0
-- WARNINGS                                 0

--Borrado del usuario plytix
--drop user PLYTIX cascade;
select 'drop table '||table_name||' cascade constraints;' from user_tables;

RENAME relation_13 to ACTIVO_PRODUCTO;
RENAME relation_17 to ACTIVO_CATEGORIA;
RENAME relation_5 to CATEGORIA_PRODUCTO;
ALTER TABLE ACTIVO_PRODUCTO ADD (CUENTA_ACTIVO_ID NUMBER);
ALTER TABLE ACTIVO_PRODUCTO RENAME COLUMN PRODUCTO_ID TO PRODUCTO_CUENTA_ID;
ALTER TABLE ATRIBUTO_PRODUCTO RENAME COLUMN PRODUCTO_ID TO CUENTA_ID;
ALTER TABLE CATEGORIA_PRODUCTO RENAME COLUMN PRODUCTO_ID TO CUENTA_ID;
ALTER TABLE RELACIONADO RENAME COLUMN PRODUCTO_ID TO CUENTA_ID;
ALTER TABLE RELACIONADO RENAME COLUMN PRODUCTO_ID2 TO CUENTA_ID2;

--3. Insercion de Datos
select * from plan;
select * from usuario;
select * from cuenta;

--4. Tablas Externas

/*
EJECUTARLO DESDE SYSTEM

create or replace directory directorio_ext as 'C:\app\alumnos\admin\orcl\dpdump';
grant read, write on directory directorio_ext to PLYTIX;
*/

CREATE TABLE productos_ext
(
    sku        VARCHAR2(50),
    nombre     VARCHAR2(255),
    textocorto VARCHAR2(4000),
    creado     DATE,
    cuenta_id  NUMBER
)
ORGANIZATION EXTERNAL (
    TYPE ORACLE_LOADER
    DEFAULT DIRECTORY directorio_ext
    ACCESS PARAMETERS (
        RECORDS DELIMITED BY NEWLINE
        SKIP 1
        CHARACTERSET UTF8
        FIELDS TERMINATED BY ';'
        OPTIONALLY ENCLOSED BY '"'
        MISSING FIELD VALUES ARE NULL
        (
            sku CHAR(50),
            nombre CHAR(255),
            textocorto CHAR(4000),
            creado CHAR(10) DATE_FORMAT DATE MASK "dd/mm/yyyy",
            cuenta_id CHAR(10)
        )
    )
    LOCATION ('productos.csv')
);


/*
CUANDO LEEMOS LA INFROAMCION DE LA TABLA CON EL SELECT NOS DA LA INFORMACION DE LA TABLA, PERO CUNADO TRATAMOS DE HACER UNA MODIFICACION EN ELLA
NOS DA ERROR YA QUE LA TABLA productos_ext ES UNA TABLA EXTERNA, ES DECIR QUE NO ESTA ALMACENADA EN ORACLE, SINO EN UN ARCHIVO EXTERNO.
*/
select * from productos_ext;

INSERT INTO productos_ext (sku, nombre, textocorto, creado, cuenta_id)
VALUES ('12345', 'Producto X', 'Descripci n X', TO_DATE('01/04/2024', 'DD/MM/YYYY'), 10);

UPDATE productos_ext 
SET nombre = 'Nuevo Nombre'
WHERE sku = '12345';

DELETE FROM productos_ext WHERE cuenta_id = 10;

--COMPLETAR LA TABLA PRODUCTO
INSERT INTO PRODUCTO (SKU, NOMBRE, TEXTOCORTO, CREADO, CUENTA_ID)
SELECT SKU, NOMBRE, TEXTOCORTO, CREADO, CUENTA_ID
FROM PRODUCTOS_EXT;

--5. INDICES

--El data modeler nos ha creado un indice sobre ese campo as  que hay que eliminarlo primero
DROP INDEX USUARIO_IDX;

--CREAR EL INDICE DE TIPO BITMAP
CREATE BITMAP INDEX usuario_cuenta_id ON USUARIO (cuenta_id)
TABLESPACE TS_INDICES;

--COMPROBAR EN EL DICCIONARIO QUE EL INDICE ES DE TIPO BITMAP
select * from USER_INDEXES;

--6. VISTA MATERIALIZADA

CREATE MATERIALIZED VIEW VM_PRODUCTOS
REFRESH FORCE START WITH SYSDATE NEXT TRUNC(SYSDATE + 1) + INTERVAL '0' HOUR
AS
SELECT * FROM PRODUCTO;

--7. SINONIMO
--DAR PRIVILEGIOS A USUARIO PLYTIX PARA CREAR SINONIMOS DESDE SYSTEM
GRANT CREATE PUBLIC SYNONYM TO PLYTIX;

CREATE PUBLIC SYNONYM S_PRODUCTOS FOR VM_PRODUCTOS;

--8. SECUENCIA

--CREAR SECUENCIA
CREATE SEQUENCE SEQ_PRODUCTOS;

--CREAR UN TRIGGER
create or replace trigger TR_PRODUCTOS
before insert on PRODUCTO for each row
begin
if :new.GTIN is null then
 :new.GTIN := SEQ_PRODUCTOS.NEXTVAL;
end if;
END tr_PRODUCTOS;

--OBTENER DATOS DE LA TABLA S_PRODUCTOS

INSERT INTO PRODUCTO (nombre, sku, gtin, textocorto, creado, modificado, cuenta_id)
SELECT nombre, sku, gtin, textocorto, creado, modificado, cuenta_id
FROM S_PRODUCTOS;

--POLITIICA VPD
--EJECUTAR DESDE SYS
--GRANT EXECUTE ON DBMS_RLS TO PLYTIX;

--EJECUTAR EN PLYTIX
CREATE OR REPLACE FUNCTION VPD_FUNCTION (
    p_schema VARCHAR2,
    p_obj    VARCHAR2
)
RETURN VARCHAR2
IS
    v_usuario VARCHAR2(100);
BEGIN
    v_usuario := SYS_CONTEXT('USERENV', 'SESSION_USER');
    RETURN 'UPPER(NOMBREUSUARIO) = ''' || UPPER(v_usuario) || '''';
END;
/

BEGIN
    DBMS_RLS.ADD_POLICY (
        object_schema   => 'PLYTIX',
        object_name     => 'ATRIBUTO',
        policy_name     => 'VPD_USUARIO_POLICY',
        function_schema => 'PLYTIX',
        policy_function => 'VPD_FUNCTION',
        statement_types => 'SELECT, INSERT, UPDATE, DELETE',
        update_check    => TRUE
    );
END;
/

--CREAR UNA AUDITORIA
AUDIT INSERT, UPDATE, DELETE ON USUARIO;
-- CADA VEZ QUE SE HAGA UN INSERT, UPDATE O DELETE SOBRE LA TABLA USUARIO

--craecion TABLA TRAZA
create table TRAZA(
    Fecha Date,
    Usuario VARCHAR2(40),
    Causante VARCHAR2(40),
    Descripcion VARCHAR2(500)
);

--Comprobar Restricciones Semanticas
-- Comprobacion Cuenta
ALTER TABLE CUENTA
ADD CONSTRAINT chk_id_cuenta CHECK (ID>0);

-- Comprobaciones Producto

ALTER TABLE PRODUCTO
ADD CONSTRAINT chk_GTIN_producto CHECK (GTIN > 0);

ALTER TABLE PRODUCTO
ADD CONSTRAINT chk_nombre_producto CHECK (LENGTH(NOMBRE) BETWEEN 3 AND 100);

-- Comprobaciones Activo
ALTER TABLE ACTIVO
ADD CONSTRAINT chk_cuentaID_activo CHECK (CUENTA_ID > 0);

ALTER TABLE ACTIVO
ADD CONSTRAINT chk_url_activo CHECK (LENGTH(URL) < 2000);

ALTER TABLE ACTIVO
ADD CONSTRAINT chk_id_activo CHECK (ID > 0);

--Comprobaciones Usuario
ALTER TABLE USUARIO
ADD CONSTRAINT chk_nombre_usuario CHECK (LENGTH(NOMBREUSUARIO) BETWEEN 3 AND 30);

ALTER TABLE USUARIO
ADD CONSTRAINT chk_id_usuario CHECK (ID>0);

--Comprobaciones Plan
ALTER TABLE PLAN
ADD CONSTRAINT chk_precio_plan CHECK (PRECIO >= 0);

ALTER TABLE PLAN
ADD CONSTRAINT chk_id_plan CHECK (ID >= 0);

ALTER TABLE CATEGORIA_PRODUCTO
ADD CONSTRAINT chk_cuenta_id_categoriaproducto CHECK (CUENTA_ID = CATEGORIA_ID1);

ALTER TABLE ATRIBUTO_PRODUCTO
ADD CONSTRAINT chk_cuenta_id_atributoproducto CHECK (CUENTA_ID = ATRIBUTO_ID1);

ALTER TABLE ACTIVO_CATEGORIA
ADD CONSTRAINT chk_activocuentaID_activocategoria CHECK (ACTIVO_CUENTA_ID = CATEGORIA_ACTIVO_ID1);

ALTER TABLE ACTIVO_PRODUCTO
ADD CONSTRAINT chk_activoproducto CHECK (ACTIVO_ID1 = PRODUCTO_CUENTA_ID); 


--Procedimiento extra

CREATE OR REPLACE PROCEDURE crear_user_admin (
p_nombre      IN VARCHAR2(50)
) IS
BEGIN
  EXECUTE IMMEDIATE 
  'CREATE USER '|| p_nombre ||'_ADMIN IDENTIFIED BY ADMIN123
  DEFAULT TABLESPACE TS_PLYTIX
  QUOTA 50M ON TS_PLYTIX
  PROFILE PADMINISTRADOR';
EXECUTE IMMEDIATE
'GRANT ADMINISTRADOR_DEL_SISTEMA TO '|| p_nombre ||'_ADMIN'
END;
/

--Nuevo Trigger
CREATE OR REPLACE TRIGGER TRG_CHK_FECHAALTA_CUENTA
BEFORE INSERT OR UPDATE ON CUENTA
FOR EACH ROW
BEGIN
    IF :NEW.FECHAALTA > SYSDATE THEN
        RAISE_APPLICATION_ERROR(-20001, 'FECHAALTA no puede ser mayor que la fecha actual.');
    END IF;
END;
/