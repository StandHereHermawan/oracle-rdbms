-- Demo Pertemuan 6: View (membuat, mengubah, menghapus) dan Join (inner, left, right, full)
-- Jalankan sebagai PRAKTIKUM setelah @persiapan_praktikum_group_by.sql (26ai, FREEPDB1)
-- atau @persiapan_praktikum_group_by_11g.sql (11g XE).
-- Sebagian perintah sengaja menghasilkan error (ORA-00998, ORA-00955, ORA-04063,
-- ORA-01732, ORA-01402, ORA-42399, ORA-00942, ORA-01468).
-- Di 11g, DROP VIEW IF EXISTS [x3] menghasilkan ORA-00933 (perintah itu khusus 23ai/26ai).
-- Data yang diubah: satu mahasiswa baru (2601004 Dimas Pratama) lewat view v_mhs_baru.
-- Skrip boleh diulang: bagian awal menghapus view pertemuan ini dan data Dimas.
SET DEFINE OFF
SET SERVEROUTPUT ON
-- hapus view pertemuan ini dan data Dimas bila sudah ada
BEGIN
  FOR v IN (SELECT view_name FROM user_views
             WHERE view_name IN ('V_MHS_AKTIF', 'V_JML_PRODI', 'V_SALAH', 'V_KHS', 'V_MHS_BARU', 'V_DOSEN_WALI', 'V_REKAP_PRODI', 'V_BEBAN_MK', 'V_MHS_PRODI')) LOOP
    EXECUTE IMMEDIATE 'DROP VIEW ' || v.view_name;
  END LOOP;
END;
/
DELETE FROM mahasiswa WHERE nim = '2601004';
COMMIT;
SET LINESIZE 100
SET PAGESIZE 100
SET LONG 400
ALTER SESSION SET NLS_DATE_FORMAT = 'DD-MM-YYYY';
COLUMN nim FORMAT A7
COLUMN nama FORMAT A15
COLUMN mahasiswa_1 FORMAT A15
COLUMN mahasiswa_2 FORMAT A15
COLUMN nama_prodi FORMAT A23
COLUMN nama_mk FORMAT A29
COLUMN tahun_ajar FORMAT A10
COLUMN nilai_huruf FORMAT A11
COLUMN email FORMAT A20
COLUMN status FORMAT A12
COLUMN ket FORMAT A12
COLUMN sks FORMAT 99
COLUMN inner_j FORMAT 999999
COLUMN left_j FORMAT 999999
COLUMN right_j FORMAT 999999
COLUMN full_j FORMAT 999999
COLUMN object_name FORMAT A14
COLUMN view_name FORMAT A14
COLUMN text FORMAT A50 WORD_WRAPPED

-- [v1]
CREATE VIEW v_mhs_aktif AS
  SELECT nim, nama, kode_prodi, angkatan
    FROM mahasiswa
   WHERE status = 'AKTIF';

-- [v1q]
SELECT *
  FROM v_mhs_aktif
 WHERE kode_prodi = 'SI01'
 ORDER BY nim;

-- [v2err]
CREATE VIEW v_salah AS
  SELECT kode_prodi, COUNT(*)
    FROM mahasiswa
   GROUP BY kode_prodi;

-- [v2]
CREATE VIEW v_jml_prodi
  (kode_prodi, jumlah, aktif) AS
  SELECT kode_prodi, COUNT(*),
         SUM(CASE WHEN status = 'AKTIF'
                  THEN 1 ELSE 0 END)
    FROM mahasiswa
   GROUP BY kode_prodi;

-- [v2q]
SELECT * FROM v_jml_prodi
 ORDER BY kode_prodi;

-- [v3]
CREATE VIEW v_khs AS
  SELECT k.nim, m.nama, m.kode_prodi,
         k.kode_mk, mk.nama_mk, mk.sks,
         k.tahun_ajar, k.nilai_huruf
    FROM krs k
    JOIN mahasiswa m
      ON m.nim = k.nim
    JOIN mata_kuliah mk
      ON mk.kode_mk = k.kode_mk
  WITH READ ONLY;

-- [v3q]
SELECT tahun_ajar, nama_mk, nilai_huruf
  FROM v_khs
 WHERE nim = '2401001'
 ORDER BY tahun_ajar, nama_mk;

-- [d1a]
SET LINESIZE 52

-- [d1]
DESC v_mhs_aktif

-- [d1b]
SET LINESIZE 100

-- [d3]
SELECT view_name FROM user_views ORDER BY 1;

-- [d2]
SELECT text
  FROM user_views
 WHERE view_name = 'V_MHS_AKTIF';

-- [r1]
CREATE VIEW v_mhs_aktif AS
  SELECT nim, nama FROM mahasiswa;

-- [r2]
CREATE OR REPLACE VIEW v_mhs_aktif AS
  SELECT nim, nama, email,
         kode_prodi, angkatan
    FROM mahasiswa
   WHERE status = 'AKTIF';

-- [r3a]
SET LINESIZE 52

-- [r3]
DESC v_mhs_aktif

-- [r3b]
SET LINESIZE 100

-- [f1]
CREATE FORCE VIEW v_dosen_wali AS
  SELECT nidn, nama FROM dosen;

-- [f3]
SELECT * FROM v_dosen_wali;

-- [f2]
SELECT object_name, status
  FROM user_objects
 WHERE object_type = 'VIEW'
 ORDER BY object_name;

-- [f4]
ALTER VIEW v_mhs_aktif COMPILE;

-- [m1]
UPDATE v_mhs_aktif
   SET email = 'vina@kampus.ac.id'
 WHERE nim = '2401007';

-- [m2]
SELECT nim, nama, email
  FROM mahasiswa          -- tabel asal
 WHERE nim = '2401007';

-- [m3]
ROLLBACK;

-- [m4]
UPDATE v_jml_prodi
   SET jumlah = 0
 WHERE kode_prodi = 'TI01';

-- [c1]
CREATE VIEW v_mhs_baru AS
  SELECT nim, nama, kode_prodi, angkatan
    FROM mahasiswa
   WHERE angkatan = 2026
  WITH CHECK OPTION;
-- mahasiswa pindahan, prodi belum ditetapkan
INSERT INTO v_mhs_baru
VALUES ('2601004', 'Dimas Pratama', NULL, 2026);
COMMIT;

-- [c2]
INSERT INTO v_mhs_baru VALUES
  ('2501010', 'Eka Wulandari',
   'SI01', 2025);

-- [c3]
SELECT * FROM v_mhs_baru ORDER BY nim;

-- [ro1]
UPDATE v_khs
   SET nilai_huruf = 'A'
 WHERE nim = '2401001';

-- [x1]
DROP VIEW v_dosen_wali;

-- [x2]
SELECT * FROM v_dosen_wali;

-- [x3] khusus Oracle 23ai/26ai (di 11g gunakan blok berikutnya)
DROP VIEW IF EXISTS v_dosen_wali;

-- [x4]
SELECT COUNT(*) AS jml
  FROM mahasiswa;

-- [x5] khusus Oracle 11g: hapus tanda komentar bila memakai 11g
-- BEGIN
--   EXECUTE IMMEDIATE 'DROP VIEW v_dosen_wali';
-- EXCEPTION WHEN OTHERS THEN
--   IF SQLCODE != -942 THEN RAISE; END IF;
-- END;
-- /

-- [dc1]
SELECT kode_prodi, nama_prodi FROM prodi ORDER BY kode_prodi;

-- [k1]
SELECT COUNT(*) AS jml
  FROM prodi
 CROSS JOIN v_mhs_baru;

-- [k2]
SELECT COUNT(*) AS jml
  FROM prodi, v_mhs_baru;

-- [ij1]
SELECT p.kode_prodi, p.nama_prodi,
       m.nim, m.nama
  FROM prodi p
 INNER JOIN v_mhs_baru m
    ON m.kode_prodi = p.kode_prodi
 ORDER BY p.kode_prodi;

-- [ij1b]
SELECT p.kode_prodi, m.nama
  FROM prodi p JOIN v_mhs_baru m
    ON m.kode_prodi = p.kode_prodi
 ORDER BY 1;

-- [ij2]
SELECT kode_prodi, m.nama
  FROM prodi p JOIN v_mhs_baru m
 USING (kode_prodi)
 ORDER BY 1;

-- [ij3]
SELECT p.kode_prodi, m.nama
  FROM prodi p, v_mhs_baru m
 WHERE m.kode_prodi = p.kode_prodi
 ORDER BY 1;

-- [ij4]
SELECT kode_prodi, nama
  FROM prodi NATURAL JOIN v_mhs_baru
 ORDER BY 1;

-- [ij5]
SELECT m.nama, p.nama_prodi,
       mk.nama_mk, k.tahun_ajar, k.nilai_huruf
  FROM krs k
  JOIN mahasiswa m    ON m.nim = k.nim
  JOIN prodi p        ON p.kode_prodi = m.kode_prodi
  JOIN mata_kuliah mk ON mk.kode_mk = k.kode_mk
 WHERE k.nim = '2401001'
   AND k.nilai_huruf IS NOT NULL
 ORDER BY k.tahun_ajar, mk.nama_mk;

-- [ij6]
SELECT mk.kode_mk, mk.nama_mk,
       COUNT(*) AS peserta
  FROM mata_kuliah mk
  JOIN krs k
    ON k.kode_mk = mk.kode_mk
 WHERE k.tahun_ajar = '2025/2026'
 GROUP BY mk.kode_mk, mk.nama_mk
 ORDER BY mk.kode_mk;

-- [ij7]
SELECT a.nama AS mahasiswa_1,
       b.nama AS mahasiswa_2
  FROM mahasiswa a
  JOIN mahasiswa b
    ON b.kode_prodi = a.kode_prodi
   AND b.angkatan   = a.angkatan
   AND b.nim        > a.nim
 WHERE a.kode_prodi = 'TI01'
   AND a.angkatan   = 2025
 ORDER BY 1, 2;

-- [oj1]
SELECT p.kode_prodi, p.nama_prodi,
       m.nim, m.nama
  FROM prodi p
  LEFT JOIN v_mhs_baru m
    ON m.kode_prodi = p.kode_prodi
 ORDER BY p.kode_prodi;

-- [oj2]
SELECT p.kode_prodi, p.nama_prodi,
       m.nim, m.nama
  FROM prodi p
 RIGHT JOIN v_mhs_baru m
    ON m.kode_prodi = p.kode_prodi
 ORDER BY m.nim;

-- [oj3]
SELECT m.nim, m.nama, p.nama_prodi
  FROM v_mhs_baru m
  LEFT JOIN prodi p
    ON p.kode_prodi = m.kode_prodi
 ORDER BY m.nim;

-- [oj3r]
SELECT m.nim, m.nama, p.nama_prodi
  FROM prodi p
 RIGHT JOIN v_mhs_baru m
    ON m.kode_prodi = p.kode_prodi
 ORDER BY m.nim;

-- [oj4]
SELECT p.kode_prodi, p.nama_prodi,
       m.nim, m.nama
  FROM prodi p
  FULL OUTER JOIN v_mhs_baru m
    ON m.kode_prodi = p.kode_prodi
 ORDER BY p.kode_prodi, m.nim;

-- [oj5]
SELECT
 (SELECT COUNT(*) FROM prodi p JOIN v_mhs_baru m
     ON m.kode_prodi = p.kode_prodi) AS inner_j,
 (SELECT COUNT(*) FROM prodi p LEFT JOIN v_mhs_baru m
     ON m.kode_prodi = p.kode_prodi) AS left_j,
 (SELECT COUNT(*) FROM prodi p RIGHT JOIN v_mhs_baru m
     ON m.kode_prodi = p.kode_prodi) AS right_j,
 (SELECT COUNT(*) FROM prodi p FULL JOIN v_mhs_baru m
     ON m.kode_prodi = p.kode_prodi) AS full_j
  FROM dual;

-- [pl1]
SELECT p.kode_prodi, m.nama
  FROM prodi p, v_mhs_baru m
 WHERE m.kode_prodi(+) = p.kode_prodi
 ORDER BY p.kode_prodi;

-- [pl2]
SELECT p.kode_prodi, m.nama
  FROM prodi p, v_mhs_baru m
 WHERE m.kode_prodi(+) = p.kode_prodi(+);

-- [aj1]
SELECT mk.kode_mk, mk.nama_mk
  FROM mata_kuliah mk
  LEFT JOIN krs k
    ON k.kode_mk = mk.kode_mk
 WHERE k.id_krs IS NULL;

-- [aj2]
SELECT m.nim, m.nama, m.status
  FROM mahasiswa m
  LEFT JOIN krs k
    ON k.nim = m.nim
 WHERE k.id_krs IS NULL;

-- [tr1]
SELECT p.kode_prodi, m.nama
  FROM prodi p
  LEFT JOIN mahasiswa m
    ON m.kode_prodi = p.kode_prodi
 WHERE m.angkatan = 2026
 ORDER BY p.kode_prodi;

-- [tr2]
SELECT p.kode_prodi, m.nama
  FROM prodi p
  LEFT JOIN mahasiswa m
    ON m.kode_prodi = p.kode_prodi
   AND m.angkatan = 2026
 ORDER BY p.kode_prodi;

-- [tr3]
SELECT p.kode_prodi,
       COUNT(*)     AS salah,
       COUNT(m.nim) AS benar
  FROM prodi p
  LEFT JOIN mahasiswa m
    ON m.kode_prodi = p.kode_prodi
 GROUP BY p.kode_prodi
 ORDER BY p.kode_prodi;

-- [tr4]
SELECT p.kode_prodi,
       NVL(m.nama, '(belum ada)') AS nama
  FROM prodi p LEFT JOIN v_mhs_baru m
    ON m.kode_prodi = p.kode_prodi
 WHERE p.kode_prodi IN ('BD01', 'TI01');

-- [lg1]
SELECT mk.kode_mk, mk.nama_mk,
       COUNT(k.id_krs) AS peserta
  FROM mata_kuliah mk
  LEFT JOIN krs k
    ON k.kode_mk = mk.kode_mk
   AND k.tahun_ajar = '2025/2026'
 GROUP BY mk.kode_mk, mk.nama_mk
 ORDER BY mk.kode_mk;

-- [so1]
SELECT m.nama, p.nama_prodi, k.nilai_huruf
  FROM krs k
  JOIN mahasiswa m ON m.nim = k.nim
  JOIN prodi p     ON p.kode_prodi = m.kode_prodi
 WHERE k.kode_mk = 'SBD01'
   AND k.tahun_ajar = '2025/2026'
 ORDER BY k.nilai_huruf, m.nama;

-- [so2]
SELECT m.nim, m.nama, m.status
  FROM mahasiswa m
  LEFT JOIN krs k
    ON k.nim = m.nim
   AND k.tahun_ajar = '2026/2027'
 WHERE k.id_krs IS NULL
 ORDER BY m.status, m.nim;

-- [so3]
SELECT NVL(a.kode_mk, b.kode_mk) AS kode_mk,
       NVL(a.jml, 0) AS th_lalu,
       NVL(b.jml, 0) AS th_ini,
       CASE WHEN a.kode_mk IS NULL
              THEN 'Baru dibuka'
            WHEN b.kode_mk IS NULL
              THEN 'Tidak dibuka'
            ELSE 'Lanjut' END AS ket
  FROM (SELECT kode_mk, COUNT(*) AS jml
          FROM krs
         WHERE tahun_ajar = '2025/2026'
         GROUP BY kode_mk) a
  FULL OUTER JOIN
       (SELECT kode_mk, COUNT(*) AS jml
          FROM krs
         WHERE tahun_ajar = '2026/2027'
         GROUP BY kode_mk) b
    ON b.kode_mk = a.kode_mk
 ORDER BY 1;

-- [sk1]
CREATE OR REPLACE VIEW v_rekap_prodi AS
  SELECT NVL(p.kode_prodi, '-') AS kode_prodi,
         NVL(p.nama_prodi, '(Belum ditetapkan)')
                                  AS nama_prodi,
         COUNT(m.nim)             AS total,
         SUM(CASE WHEN m.status = 'AKTIF'
                  THEN 1 ELSE 0 END) AS aktif
    FROM prodi p
    FULL OUTER JOIN mahasiswa m
      ON m.kode_prodi = p.kode_prodi
   GROUP BY p.kode_prodi, p.nama_prodi;

-- [sk1q]
SELECT * FROM v_rekap_prodi
 ORDER BY total DESC;

-- [sk2]
CREATE OR REPLACE VIEW v_beban_mk AS
  SELECT mk.kode_mk, mk.nama_mk,
         COUNT(k.id_krs) AS peserta,
         CASE WHEN COUNT(k.id_krs) = 0
                THEN 'Tidak dibuka'
              WHEN COUNT(k.id_krs) >= 10
                THEN 'Dua kelas'
              ELSE 'Satu kelas' END AS status
    FROM mata_kuliah mk
    LEFT JOIN krs k
      ON k.kode_mk = mk.kode_mk
     AND k.tahun_ajar = '2026/2027'
   GROUP BY mk.kode_mk, mk.nama_mk;

-- [sk2q]
SELECT kode_mk, peserta, status
  FROM v_beban_mk
 WHERE status <> 'Satu kelas'
 ORDER BY peserta DESC, kode_mk;

-- [lat1]
SELECT m.nama, mk.nama_mk, k.nilai_huruf
  FROM krs k
  JOIN mahasiswa m    ON m.nim = k.nim
  JOIN mata_kuliah mk ON mk.kode_mk = k.kode_mk
 WHERE k.nilai_huruf IN ('D', 'E')
 ORDER BY k.nilai_huruf, m.nama, mk.nama_mk;

-- [lat2]
SELECT p.kode_prodi, COUNT(m.nim) AS cuti
  FROM prodi p
  LEFT JOIN mahasiswa m
    ON m.kode_prodi = p.kode_prodi
   AND m.status = 'CUTI'
 GROUP BY p.kode_prodi
 ORDER BY p.kode_prodi;

-- [lat3]
CREATE OR REPLACE VIEW v_mhs_prodi AS
  SELECT m.nim, m.nama,
         NVL(p.nama_prodi, '(belum ditetapkan)') AS nama_prodi
    FROM prodi p
   RIGHT JOIN v_mhs_baru m
      ON m.kode_prodi = p.kode_prodi;
SELECT * FROM v_mhs_prodi ORDER BY nim;
