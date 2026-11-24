-- Skrypty .sql z initdb.d obraz gvenzl/oracle-free wykonuje jako SYS (w CDB).
-- Dlatego najpierw łączymy się z kontem student w bazie FREEPDB1, a dopiero potem ładujemy dane.
CONNECT student/student@//localhost/FREEPDB1
SET DEFINE OFF
-- Pierwsze DROP-y w bdemobld.sql zakończą się błędem ORA-00942 (tabel jeszcze nie ma) — to normalne.
@/lab-sql/bdemobld.sql

-- Klucze klientów i pracowników nadawane automatycznie (oryginalny skrypt wymaga podawania ich ręcznie).
-- DEFAULT ON NULL: identyfikator z sekwencji, gdy kolumnę pominięto lub podano NULL; własna wartość nadal działa.
-- Zakresy: CUSTOMER_ID NUMBER(6) — od 1000, EMPLOYEE_ID NUMBER(4) — od 8000 (w danych maks. 7954).
CREATE SEQUENCE customer_seq START WITH 1000;
ALTER TABLE customer MODIFY (customer_id DEFAULT ON NULL customer_seq.NEXTVAL);
CREATE SEQUENCE employee_seq START WITH 8000 MAXVALUE 9999;
ALTER TABLE employee MODIFY (employee_id DEFAULT ON NULL employee_seq.NEXTVAL);
COMMIT;
