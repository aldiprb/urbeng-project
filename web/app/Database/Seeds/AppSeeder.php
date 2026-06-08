<?php

namespace App\Database\Seeds;

use CodeIgniter\Database\Seeder;
use CodeIgniter\I18n\Time;

class AppSeeder extends Seeder
{
    public function run()
    {
        $now = Time::now()->toDateTimeString();

        $users = [
            [
                'username'      => 'Admin BengkelUrgent',
                'email'         => 'admin@bengkelurgent.test',
                'password'      => password_hash('Admin12345!', PASSWORD_DEFAULT),
                'role'          => 'admin',
                'created_at'    => $now,
            ],
            [
                'username'      => 'Rama Pratama',
                'email'         => 'rama@bengkelurgent.test',
                'password'      => password_hash('Member12345!', PASSWORD_DEFAULT),
                'role'          => 'user',
                'created_at'    => $now,
            ],
            [
                'username'      => 'Dinda Saputri',
                'email'         => 'dinda@bengkelurgent.test',
                'password'      => password_hash('Member12345!', PASSWORD_DEFAULT),
                'role'          => 'user',
                'created_at'    => $now,
            ],
        ];

        foreach ($users as $user) {
            $existingUser = $this->db->table('users')->where('email', $user['email'])->get()->getRowArray();

            if ($existingUser) {
                $this->db->table('users')
                    ->where('id', $existingUser['id'])
                    ->update([
                        'username' => $user['username'],
                        'password' => $user['password'],
                        'role'     => $user['role'],
                    ]);
            } else {
                $this->db->table('users')->insert($user);
            }
        }

        $bengkelList = [
            [
                'nama_bengkel'      => 'Bengkel Jaya Motor',
                'pemilik'           => 'Rama Pratama',
                'alamat'            => 'Jl. Gatot Subroto No. 120, Medan',
                'kecamatan'         => 'Medan Petisah',
                'no_whatsapp'       => '081211112222',
                'jenis_layanan'     => 'Servis rutin, tune up, ganti oli, penanganan darurat',
                'jam_operasional'   => '08:00 - 21:00',
                'status_verifikasi' => 'verified',
                'rating'            => 4.8,
                'foto_utama'        => '',
                'lat'               => 3.5951960,
                'lon'               => 98.6722260,
                'created_at'        => $now,
            ],
            [
                'nama_bengkel'      => 'Sinar Abadi Auto Care',
                'pemilik'           => 'Dinda Saputri',
                'alamat'            => 'Jl. Ringroad No. 88, Medan',
                'kecamatan'         => 'Medan Sunggal',
                'no_whatsapp'       => '081222223333',
                'jenis_layanan'     => 'Spesialis motor matic, injeksi, layanan antar jemput ringan',
                'jam_operasional'   => '09:00 - 22:00',
                'status_verifikasi' => 'verified',
                'rating'            => 4.9,
                'foto_utama'        => '',
                'lat'               => 3.6156200,
                'lon'               => 98.6514200,
                'created_at'        => $now,
            ],
            [
                'nama_bengkel'      => 'Maju Lancar Garage',
                'pemilik'           => 'Rama Pratama',
                'alamat'            => 'Jl. Setia Budi No. 43, Medan',
                'kecamatan'         => 'Medan Selayang',
                'no_whatsapp'       => '081233334444',
                'jenis_layanan'     => 'Spesialis motor sport, kaki-kaki, spooring ringan',
                'jam_operasional'   => '07:30 - 20:00',
                'status_verifikasi' => 'verified',
                'rating'            => 4.6,
                'foto_utama'        => '',
                'lat'               => 3.5713100,
                'lon'               => 98.6590400,
                'created_at'        => $now,
            ],
            [
                'nama_bengkel'      => 'Bengkel Putra Mandiri',
                'pemilik'           => 'Dinda Saputri',
                'alamat'            => 'Jl. Kapten Muslim No. 17, Medan',
                'kecamatan'         => 'Medan Helvetia',
                'no_whatsapp'       => '081244445555',
                'jenis_layanan'     => 'Layanan darurat ringan, ganti sparepart fast moving',
                'jam_operasional'   => '10:00 - 18:00',
                'status_verifikasi' => 'pending',
                'rating'            => 4.2,
                'foto_utama'        => '',
                'lat'               => 3.6177200,
                'lon'               => 98.6344700,
                'created_at'        => $now,
            ],
        ];

        foreach ($bengkelList as $bengkel) {
            $lat = (float) $bengkel['lat'];
            $lon = (float) $bengkel['lon'];

            unset($bengkel['lat'], $bengkel['lon']);

            $existingBengkel = $this->db->table('bengkel')
                ->where('nama_bengkel', $bengkel['nama_bengkel'])
                ->get()
                ->getRowArray();

            if ($existingBengkel) {
                $payload = $bengkel;
                unset($payload['created_at']);

                $builder = $this->db->table('bengkel');
                $builder->set($payload);
                // UBAH BARIS INI: Cukup hapus ::geometry di bagian akhir
                $builder->set('lokasi', sprintf("'SRID=4326;POINT(%F %F)'", $lon, $lat), false);
                $builder->where('id', $existingBengkel['id'])->update();
            } else {
                $builder = $this->db->table('bengkel');
                $builder->set($bengkel);
                // UBAH BARIS INI JUGA: Cukup hapus ::geometry di bagian akhir
                $builder->set('lokasi', sprintf("'SRID=4326;POINT(%F %F)'", $lon, $lat), false);
                $builder->insert();
            }
        }
    }
}