<?php

namespace App\Controllers;

use App\Models\BengkelModel;
use Throwable;
// WAJIB: Import library Cloudinary
use Cloudinary\Configuration\Configuration;
use Cloudinary\Api\Upload\UploadApi;

class WorkshopController extends BaseController
{
    public function find()
    {
        $bengkelModel = new BengkelModel();
        $search       = trim((string) $this->request->getGet('q'));

        $data = [
            'title'          => 'Find Workshop',
            'initialQuery'   => $search,
            'initialBengkel' => [],
            'setupWarning'   => null,
        ];

        try {
            $data['initialBengkel'] = $bengkelModel->getAllBengkel('verified', $search);
        } catch (Throwable $exception) {
            log_message('error', 'Find workshop load failed: {message}', ['message' => $exception->getMessage()]);
            $data['setupWarning'] = 'Data bengkel belum bisa dimuat. Pastikan koneksi Supabase aktif dan tabel sudah dibuat.';
        }

        return view('find_workshop', $data);
    }

    public function recommendation()
    {
        $bengkelModel = new BengkelModel();

        $data = [
            'title'          => 'Recommendation',
            'initialBengkel' => [],
            'setupWarning'   => null,
        ];

        try {
            $data['initialBengkel'] = $bengkelModel->getRecommendedBengkel(null, null, null, 8);
        } catch (Throwable $exception) {
            log_message('error', 'Recommendation load failed: {message}', ['message' => $exception->getMessage()]);
            $data['setupWarning'] = 'Rekomendasi belum tersedia karena database belum siap.';
        }

        return view('recommendation', $data);
    }

    public function yourWorkshop()
    {
        $bengkelModel = new BengkelModel();

        $data = [
            'title'         => 'Your Workshop',
            'mySubmissions' => [],
            'setupWarning'  => null,
        ];

        try {
            $pemilik = trim((string) session('name'));
            $data['mySubmissions'] = $pemilik !== '' ? $bengkelModel->getBengkelByPemilik($pemilik) : [];
        } catch (Throwable $exception) {
            log_message('error', 'Owner workshop list failed: {message}', ['message' => $exception->getMessage()]);
            $data['setupWarning'] = 'Daftar bengkel milikmu belum bisa dimuat sampai koneksi database aktif.';
        }

        return view('your_workshop', $data);
    }

    public function store()
    {
        // 1. Validasi Input dan File
        $rules = [
            'nama_bengkel'    => 'required|min_length[3]|max_length[150]',
            'pemilik'         => 'required|min_length[3]|max_length[120]',
            'alamat'          => 'required|min_length[8]',
            'kecamatan'       => 'required|max_length[120]',
            'no_whatsapp'     => 'required|max_length[30]',
            'jenis_layanan'   => 'required|max_length[255]',
            'jam_operasional' => 'required|max_length[100]',
            // Memastikan thumbnail wajib diisi dan merupakan file gambar valid
            'thumbnail'       => 'uploaded[thumbnail]|is_image[thumbnail]',
            'latitude'        => 'required|decimal',
            'longitude'       => 'required|decimal',
        ];

        if (! $this->validate($rules)) {
            return redirect()->back()
                ->withInput()
                ->with('error', 'Form pengajuan bengkel belum lengkap, format file gambar salah, atau koordinat peta belum diisi.')
                ->with('errors', $this->validator->getErrors());
        }

        try {
            // 2. Konfigurasi Cloudinary dari file .env
            Configuration::instance(getenv('CLOUDINARY_URL'));
            $uploadApi = new UploadApi();

            $thumbnailUrl = null;
            $fotoLainnyaUrls = [];

            // 3. Proses Upload Thumbnail (1 Gambar Utama)
            $fileThumbnail = $this->request->getFile('thumbnail');
            if ($fileThumbnail && $fileThumbnail->isValid() && ! $fileThumbnail->hasMoved()) {
                $response = $uploadApi->upload($fileThumbnail->getTempName(), [
                    'folder' => 'urbeng/thumbnail'
                ]);
                $thumbnailUrl = $response['secure_url'];
            }

            // 4. Proses Upload Foto Galeri Lainnya (Banyak Gambar)
            if ($files = $this->request->getFiles()) {
                if (isset($files['foto_lainnya'])) {
                    // Pastikan ia berbentuk array (walaupun yang diunggah cuma 1)
                    $fotoFiles = is_array($files['foto_lainnya']) ? $files['foto_lainnya'] : [$files['foto_lainnya']];
                    
                    foreach ($fotoFiles as $img) {
                        // Cek apakah file benar-benar ada (isValid akan false jika input file kosong)
                        if ($img->isValid() && ! $img->hasMoved()) {
                            $response = $uploadApi->upload($img->getTempName(), [
                                'folder' => 'urbeng/galeri'
                            ]);
                            $fotoLainnyaUrls[] = $response['secure_url'];
                        }
                    }
                }
            }

            // 5. Simpan Data ke Database Supabase
            $bengkelModel = new BengkelModel();
            $bengkelModel->saveLocation([
                'nama_bengkel'      => trim((string) $this->request->getPost('nama_bengkel')),
                'pemilik'           => trim((string) $this->request->getPost('pemilik')),
                'alamat'            => trim((string) $this->request->getPost('alamat')),
                'kecamatan'         => trim((string) $this->request->getPost('kecamatan')),
                'no_whatsapp'       => trim((string) $this->request->getPost('no_whatsapp')),
                'jenis_layanan'     => trim((string) $this->request->getPost('jenis_layanan')),
                'jam_operasional'   => trim((string) $this->request->getPost('jam_operasional')),
                'status_verifikasi' => 'pending',
                'rating'            => 0,
                // Mengirim link hasil upload ke Cloudinary
                'thumbnail'         => $thumbnailUrl,
                'foto_lainnya'      => json_encode($fotoLainnyaUrls),
            ], (float) $this->request->getPost('latitude'), (float) $this->request->getPost('longitude'));

            return redirect()->to('/your-workshop')->with('success', 'Pengajuan bengkel beserta foto berhasil dikirim. Admin akan memverifikasi data sebelum ditampilkan ke publik.');

        } catch (Throwable $exception) {
            log_message('error', 'Gagal upload gambar/simpan data: ' . $exception->getMessage());
            return redirect()->back()
                ->withInput()
                ->with('error', 'Terjadi kesalahan sistem saat mengunggah foto. Silakan coba lagi. Pastikan koneksi internet stabil.');
        }
    }

    public function apiIndex()
    {
        $search = trim((string) $this->request->getGet('q'));
        $mode   = trim((string) ($this->request->getGet('mode') ?: 'nearest'));
        $limit  = max(1, min((int) ($this->request->getGet('limit') ?: 20), 50));

        $lat = $this->request->getGet('lat');
        $lng = $this->request->getGet('lng');

        $latitude  = is_numeric($lat) ? (float) $lat : null;
        $longitude = is_numeric($lng) ? (float) $lng : null;

        /*
        * Radius dari frontend dikirim dalam satuan kilometer:
        * radius=5  berarti 5 km
        * radius=10 berarti 10 km
        *
        * Lalu dikonversi ke meter untuk query spasial/PostGIS.
        */
        $radiusKm = (float) ($this->request->getGet('radius') ?: 5);

        if (! in_array($radiusKm, [5.0, 10.0], true)) {
            $radiusKm = 5.0;
        }

        $radiusMeter = (int) ($radiusKm * 1000);

        $bengkelModel = new BengkelModel();

        try {
            if ($mode === 'recommendation') {
                $bengkel = $bengkelModel->getRecommendedBengkel(
                    $latitude,
                    $longitude,
                    $search,
                    $limit
                );
            } elseif ($latitude !== null && $longitude !== null) {
                $bengkel = $bengkelModel->getBengkelTerdekat(
                    $latitude,
                    $longitude,
                    $radiusMeter,
                    $search
                );

                $bengkel = array_slice($bengkel, 0, $limit);
            } else {
                $bengkel = array_slice(
                    $bengkelModel->getAllBengkel('verified', $search),
                    0,
                    $limit
                );
            }

            return $this->response->setJSON([
                'bengkel' => $bengkel,
                'meta'    => [
                    'mode'            => $mode,
                    'usedGeolocation' => $latitude !== null && $longitude !== null,
                    'radiusKm'        => $radiusKm,
                    'radiusMeter'     => $radiusMeter,
                    'resultCount'     => count($bengkel),
                ],
            ]);
        } catch (Throwable $exception) {
            log_message('error', 'Workshop API failed: {message}', [
                'message' => $exception->getMessage(),
            ]);

            return $this->response
                ->setStatusCode(500)
                ->setJSON([
                    'message' => 'Data bengkel belum bisa dimuat. Periksa lagi konfigurasi database Supabase.',
                ]);
        }
    }

    public function detail(int $id)
    {
        $bengkelModel = new BengkelModel();
        // Panggil ReviewModel yang baru kita buat
        $reviewModel  = new \App\Models\ReviewModel(); 

        // UBAH BARIS INI: Menggunakan findBengkelById agar lat & lon dari PostGIS ikut terekstrak
        $bengkel = $bengkelModel->findBengkelById($id);

        // Jika bengkel tidak ada, tampilkan halaman 404
        if (! $bengkel) {
            throw \CodeIgniter\Exceptions\PageNotFoundException::forPageNotFound('Bengkel tidak ditemukan.');
        }

        $data = [
            'title'   => $bengkel['nama_bengkel'],
            'bengkel' => $bengkel,
            'reviews' => $reviewModel->getReviewsWithUser($id), // Ambil semua review beserta username-nya
        ];

        return view('workshop_detail', $data);
    }

    public function submitReview(int $bengkelId)
    {
        // 1. Pastikan user sudah login (sesuaikan dengan nama session ID kamu, misal 'id' atau 'user_id')
        $userId = session()->get('userId'); 
        if (! $userId) {
            return redirect()->to('/login')->with('error', 'Kamu harus login terlebih dahulu untuk memberikan ulasan.');
        }

        // 2. Validasi input form
        $rules = [
            'rating' => 'required|in_list[1,2,3,4,5]',
            'ulasan' => 'required|min_length[5]|max_length[1000]',
        ];

        if (! $this->validate($rules)) {
            return redirect()->back()->withInput()->with('error', 'Gagal mengirim ulasan. Pastikan rating dipilih dan ulasan minimal 5 karakter.');
        }

        // 3. Simpan data review ke tabel 'reviews'
        $reviewModel = new \App\Models\ReviewModel();
        $reviewModel->insert([
            'bengkel_id' => $bengkelId,
            'user_id'    => $userId,
            'rating'     => (int) $this->request->getPost('rating'),
            'ulasan'     => trim((string) $this->request->getPost('ulasan')),
        ]);

        // 4. Hitung ulang rata-rata rating untuk bengkel tersebut
        $allReviews = $reviewModel->where('bengkel_id', $bengkelId)->findAll();
        $totalRating = 0;
        foreach ($allReviews as $rev) {
            $totalRating += $rev['rating'];
        }
        $averageRating = count($allReviews) > 0 ? ($totalRating / count($allReviews)) : 0;

        // 5. Update kolom rating di tabel bengkel
        $bengkelModel = new BengkelModel();
        $bengkelModel->update($bengkelId, [
            'rating' => $averageRating
        ]);

        return redirect()->back()->with('success', 'Terima kasih! Ulasan dan rating kamu berhasil disimpan.');
    }
}