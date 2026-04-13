CREATE TRIGGER trg_auditoria_donacion
AFTER UPDATE ON donaciones
FOR EACH ROW
BEGIN
   INSERT INTO auditoria (accion)
   VALUES ('update');
END;