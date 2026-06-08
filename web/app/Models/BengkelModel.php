<?php

namespace App\Models;

use CodeIgniter\Model;

class BengkelModel extends Model
{
    protected $table      = 'bengkel';
    protected $primaryKey = 'id';
    
    protected $allowedFields = [
        'nama_bengkel', 
        'pemilik', 
        'alamat', 
        'kecamatan', 
        'no_whatsapp', 
        'jenis_layanan', 
        'jam_operasional', 
        'status_verifikasi', 
        'rating', 
        'thumbnail', 
        'foto_lainnya',
        'lokasi',
        'deskripsi'
    ];

    protected $useTimestamps = true;
    protected $createdField  = 'created_at';
    protected $updatedField  = ''; 

    public function getAllBengkel(?string $status = null, ?string $keyword = null)
    {
        // PERBAIKAN: Menambahkan awalan "extensions." agar CodeIgniter tidak nyasar
        $sql = "
            SELECT *, 
                   CASE WHEN lokasi IS NOT NULL THEN extensions.ST_X(lokasi) END AS lon, 
                   CASE WHEN lokasi IS NOT NULL THEN extensions.ST_Y(lokasi) END AS lat 
            FROM bengkel
        ";

        $rows = $this->db->query($sql)->getResultArray();

        if ($status !== null && $status !== '') {
            $rows = array_values(array_filter($rows, static function (array $row) use ($status): bool {
                return strtolower((string) ($row['status_verifikasi'] ?? '')) === strtolower($status);
            }));
        }

        if ($keyword !== null && trim($keyword) !== '') {
            $needle = strtolower(trim($keyword));
            $rows   = array_values(array_filter($rows, static function (array $row) use ($needle): bool {
                $haystack = strtolower(implode(' ', [
                    (string) ($row['nama_bengkel'] ?? ''),
                    (string) ($row['pemilik'] ?? ''),
                    (string) ($row['alamat'] ?? ''),
                    (string) ($row['kecamatan'] ?? ''),
                    (string) ($row['jenis_layanan'] ?? ''),
                    (string) ($row['jam_operasional'] ?? ''),
                ]));

                return str_contains($haystack, $needle);
            }));
        }

        return $this->normalizeRows($rows);
    }

    public function getBengkelTerdekat($userLat, $userLon, $radius = 5000, ?string $keyword = null, string $status = 'verified')
    {
        // PERBAIKAN: Menambahkan ::extensions.geometry agar Supabase mengerti
        $point = sprintf("'SRID=4326;POINT(%F %F)'::extensions.geometry", (float)$userLon, (float)$userLat);
        
        $sql = "
            SELECT *,
                   extensions.ST_X(lokasi) AS lon, 
                   extensions.ST_Y(lokasi) AS lat,
                   extensions.ST_DistanceSphere(lokasi, $point) AS jarak_meter
            FROM bengkel
            WHERE extensions.ST_DistanceSphere(lokasi, $point) <= ?
            AND status_verifikasi = ?
            ORDER BY jarak_meter ASC
        ";

        $rows = $this->db->query($sql, [$radius, $status])->getResultArray();

        if ($keyword !== null && trim($keyword) !== '') {
            $needle = strtolower(trim($keyword));
            $rows   = array_values(array_filter($rows, static function (array $row) use ($needle): bool {
                $haystack = strtolower(implode(' ', [
                    (string) ($row['nama_bengkel'] ?? ''),
                    (string) ($row['alamat'] ?? ''),
                    (string) ($row['kecamatan'] ?? ''),
                    (string) ($row['jenis_layanan'] ?? ''),
                ]));

                return str_contains($haystack, $needle);
            }));
        }

        usort($rows, static function (array $left, array $right): int {
            $distance = ((float) ($left['jarak_meter'] ?? INF)) <=> ((float) ($right['jarak_meter'] ?? INF));
            if ($distance !== 0) {
                return $distance;
            }

            return ((float) ($right['rating'] ?? 0)) <=> ((float) ($left['rating'] ?? 0));
        });

        return $this->normalizeRows($rows);
    }

    public function saveLocation($data, $lat, $lon)
    {
        $builder = $this->builder();
        $builder->set($data);
        $builder->set('lokasi', sprintf("'SRID=4326;POINT(%F %F)'", (float) $lon, (float) $lat), false);

        return $builder->insert();
    }

    public function updateLocation(int $id, array $data, float $lat, float $lon): bool
    {
        $builder = $this->builder();
        $builder->set($data);
        $builder->set('lokasi', sprintf("'SRID=4326;POINT(%F %F)'", (float) $lon, (float) $lat), false);
        $builder->where('id', $id);

        return (bool) $builder->update();
    }

    public function findBengkelById(int $id): ?array
    {
        $rows = $this->getAllBengkel();

        foreach ($rows as $row) {
            if ((int) $row['id'] === $id) {
                return $row;
            }
        }

        return null;
    }

    public function getFeaturedBengkel(int $limit = 3): array
    {
        $rows = $this->getAllBengkel('verified');
        usort($rows, static function (array $left, array $right): int {
            $rating = ((float) ($right['rating'] ?? 0)) <=> ((float) ($left['rating'] ?? 0));
            if ($rating !== 0) {
                return $rating;
            }

            return strcmp((string) ($left['nama_bengkel'] ?? ''), (string) ($right['nama_bengkel'] ?? ''));
        });

        return array_slice($rows, 0, $limit);
    }

    public function getRecommendedBengkel(?float $userLat, ?float $userLon, ?string $keyword = null, int $limit = 8): array
    {
        if ($userLat !== null && $userLon !== null) {
            $rows = $this->getBengkelTerdekat($userLat, $userLon, 15000, $keyword, 'verified');
        } else {
            $rows = $this->getAllBengkel('verified', $keyword);
            usort($rows, static function (array $left, array $right): int {
                return ((float) ($right['rating'] ?? 0)) <=> ((float) ($left['rating'] ?? 0));
            });
        }

        return array_slice($rows, 0, $limit);
    }

    public function getStatistik(): array
    {
        $rows         = $this->getAllBengkel();
        $totalBengkel = count($rows);
        $verified     = count(array_filter($rows, static fn(array $row): bool => ($row['status_verifikasi'] ?? '') === 'verified'));
        $pending      = count(array_filter($rows, static fn(array $row): bool => ($row['status_verifikasi'] ?? '') === 'pending'));
        $ratingValues = array_map(static fn(array $row): float => (float) ($row['rating'] ?? 0), $rows);
        $avgRating    = $ratingValues === [] ? 0 : array_sum($ratingValues) / count($ratingValues);

        return [
            'total_bengkel'    => $totalBengkel,
            'verified_bengkel' => $verified,
            'pending_bengkel'  => $pending,
            'rata_rating'      => round($avgRating, 1),
        ];
    }

    public function getBengkelByPemilik(string $pemilik): array
    {
        $rows = $this->getAllBengkel();

        return array_values(array_filter($rows, static function (array $row) use ($pemilik): bool {
            return strtolower(trim((string) ($row['pemilik'] ?? ''))) === strtolower(trim($pemilik));
        }));
    }

    private function normalizeRows(array $rows): array
    {
        foreach ($rows as &$row) {
            $row['rating']      = round((float) ($row['rating'] ?? 0), 1);
            $row['lat']         = isset($row['lat']) ? (float) $row['lat'] : null;
            $row['lon']         = isset($row['lon']) ? (float) $row['lon'] : null;
            $row['jarak_meter'] = isset($row['jarak_meter']) ? (float) $row['jarak_meter'] : null;
            $row['jarak_km']    = $row['jarak_meter'] !== null ? round($row['jarak_meter'] / 1000, 2) : null;
            $row['thumbnail']  = trim((string) ($row['thumbnail'] ?? ''));
        }
        unset($row);

        return $rows;
    }
}