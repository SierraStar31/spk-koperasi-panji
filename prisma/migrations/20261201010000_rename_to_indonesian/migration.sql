BEGIN;

-- 1. Tabel
ALTER TABLE "users" RENAME TO "pengguna";
ALTER TABLE "applicants" RENAME TO "pengaju";
ALTER TABLE "calculations" RENAME TO "perhitungan";
ALTER TABLE "calculation_results" RENAME TO "hasil_perhitungan";

-- 2. Kolom (passwordHash sengaja tidak diubah)
ALTER TABLE "pengguna" RENAME COLUMN "createdAt" TO "dibuat_pada";
ALTER TABLE "pengguna" RENAME COLUMN "updatedAt" TO "diperbarui_pada";

ALTER TABLE "pengaju" RENAME COLUMN "pinjamanDiajukan" TO "pinjaman_diajukan";
ALTER TABLE "pengaju" RENAME COLUMN "createdAt" TO "dibuat_pada";
ALTER TABLE "pengaju" RENAME COLUMN "updatedAt" TO "diperbarui_pada";

ALTER TABLE "perhitungan" RENAME COLUMN "createdAt" TO "dibuat_pada";
ALTER TABLE "perhitungan" RENAME COLUMN "kriteriaBobot" TO "kriteria_bobot";

ALTER TABLE "hasil_perhitungan" RENAME COLUMN "calculationId" TO "id_perhitungan";
ALTER TABLE "hasil_perhitungan" RENAME COLUMN "rank" TO "peringkat";
ALTER TABLE "hasil_perhitungan" RENAME COLUMN "pinjamanDiajukan" TO "pinjaman_diajukan";
ALTER TABLE "hasil_perhitungan" RENAME COLUMN "createdAt" TO "dibuat_pada";

-- 3. Constraint pkey / fkey
ALTER TABLE "pengguna" RENAME CONSTRAINT "users_pkey" TO "pengguna_pkey";
ALTER TABLE "pengaju" RENAME CONSTRAINT "applicants_pkey" TO "pengaju_pkey";
ALTER TABLE "perhitungan" RENAME CONSTRAINT "calculations_pkey" TO "perhitungan_pkey";
ALTER TABLE "hasil_perhitungan" RENAME CONSTRAINT "calculation_results_pkey" TO "hasil_perhitungan_pkey";
ALTER TABLE "hasil_perhitungan" RENAME CONSTRAINT "calculation_results_calculationId_fkey" TO "hasil_perhitungan_id_perhitungan_fkey";

-- 3b. Unique index (bukan constraint) untuk users.username
ALTER INDEX "users_username_key" RENAME TO "pengguna_username_key";

-- 4. Constraint NOT NULL — dinamis agar tahan auto-rename saat RENAME COLUMN
DO $$
DECLARE r record;
BEGIN
  FOR r IN
    SELECT c.conname, c.conrelid::regclass::text AS tbl, a.attname AS col
    FROM pg_constraint c
    JOIN pg_attribute a ON a.attrelid = c.conrelid AND a.attnum = ANY (c.conkey)
    WHERE c.contype = 'n'
      AND c.connamespace = 'public'::regnamespace
      AND c.conrelid <> '_prisma_migrations'::regclass
  LOOP
    IF r.conname <> r.tbl || '_' || r.col || '_not_null' THEN
      EXECUTE format('ALTER TABLE %s RENAME CONSTRAINT %I TO %I',
                     r.tbl, r.conname, r.tbl || '_' || r.col || '_not_null');
    END IF;
  END LOOP;
END $$;

-- 5. Sequence (tidak ikut ter-rename otomatis oleh RENAME TABLE)
ALTER SEQUENCE "users_id_seq" RENAME TO "pengguna_id_seq";
ALTER SEQUENCE "applicants_id_seq" RENAME TO "pengaju_id_seq";
ALTER SEQUENCE "calculations_id_seq" RENAME TO "perhitungan_id_seq";
ALTER SEQUENCE "calculation_results_id_seq" RENAME TO "hasil_perhitungan_id_seq";

COMMIT;
