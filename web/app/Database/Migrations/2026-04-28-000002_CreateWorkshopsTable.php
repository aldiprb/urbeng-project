<?php

namespace App\Database\Migrations;

use CodeIgniter\Database\Migration;

class CreateWorkshopsTable extends Migration
{
    public function up()
    {
        $this->db->query('CREATE EXTENSION IF NOT EXISTS postgis');

        $this->db->query("
            CREATE TABLE IF NOT EXISTS bengkel (
                id SERIAL PRIMARY KEY,
                nama_bengkel VARCHAR(150) NOT NULL,
                pemilik VARCHAR(120) NOT NULL,
                alamat TEXT NOT NULL,
                kecamatan VARCHAR(120) NOT NULL,
                no_whatsapp VARCHAR(30) NOT NULL,
                jenis_layanan VARCHAR(255) NOT NULL,
                jam_operasional VARCHAR(100) NOT NULL,
                status_verifikasi VARCHAR(20) NOT NULL DEFAULT 'pending',
                rating NUMERIC(3,1) NOT NULL DEFAULT 0,
                foto_utama TEXT NULL,
                lokasi geometry(Point, 4326) NULL,
                created_at TIMESTAMP NULL DEFAULT CURRENT_TIMESTAMP,
                CONSTRAINT bengkel_status_verifikasi_check CHECK (status_verifikasi IN ('pending', 'verified', 'rejected')),
                CONSTRAINT bengkel_rating_check CHECK (rating >= 0 AND rating <= 5)
            )
        ");

        $this->db->query('CREATE INDEX IF NOT EXISTS bengkel_status_verifikasi_idx ON bengkel (status_verifikasi)');
        $this->db->query('CREATE INDEX IF NOT EXISTS bengkel_pemilik_idx ON bengkel (pemilik)');
        $this->db->query('CREATE INDEX IF NOT EXISTS bengkel_lokasi_gist_idx ON bengkel USING GIST (lokasi)');
    }

    public function down()
    {
        $this->db->query('DROP TABLE IF EXISTS bengkel');
    }
}
