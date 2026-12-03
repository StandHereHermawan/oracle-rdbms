-- statement menghapus schema atau user
DROP USER IF EXISTS KEL05_BENGKEL CASCADE;

CONNECT KEL05_BENGKEL/rahasia@localhost:1521

docker exec -it oracle-db-a1016-container sqlplus KEL05_BENGKEL/rahasia@localhost:1521

COLUMN OBJECT_NAME FORMAT A25;

SELECT OBJECT_NAME, OBJECT_TYPE, CREATED FROM user_objects where  OBJECT_TYPE = 'TABLE';



@/opt/oracle/manajemen-administrasi-rdbms-oracle/first_record.sql
@/opt/oracle/manajemen-administrasi-rdbms-oracle/second_record.sql
@/opt/oracle/manajemen-administrasi-rdbms-oracle/third_record.sql
@/opt/oracle/manajemen-administrasi-rdbms-oracle/fourth_record.sql
@/opt/oracle/manajemen-administrasi-rdbms-oracle/fifth_record.sql
@/opt/oracle/manajemen-administrasi-rdbms-oracle/all_record.sql

select * from service_order;
select * from detail_service_order;
select * from detail_service_order_sparepart;

-- script auto execute setiap session baru
docker cp /home/arief-karditya/Project-Belajar-In-Linux/Project/kuliah/semester-7/manajemen-administrasi-rdbms/pertemuan-7/script-execute-every-database-new-session/glogin.sql oracle-db-a1016-container:/opt/oracle/product/26ai/dbhomeFree/sqlplus/admin/



/home/arief-karditya/Project-Belajar-In-Linux/Project/kuliah/semester-7/manajemen-administrasi-rdbms/pertemuan-9/script/pertemuan_06_demo_view_join.sql
docker cp /home/arief-karditya/Project-Belajar-In-Linux/Project/kuliah/semester-7/manajemen-administrasi-rdbms/pertemuan-9/script/pertemuan_06_demo_view_join.sql oracle-db-a1016-container:/opt/oracle/manajemen-administrasi-rdbms-oracle

@/opt/oracle/manajemen-administrasi-rdbms-oracle/pertemuan_06_demo_view_join.sql