<?php

namespace App\Controllers;

use App\Models\BengkelModel;
use App\Models\UserModel;
use CodeIgniter\Exceptions\PageNotFoundException;
use Throwable;

// WAJIB: Import library Cloudinary
use Cloudinary\Configuration\Configuration;
use Cloudinary\Api\Upload\UploadApi;

class AdminController extends BaseController
{
    public function index()
    {
        $bengkelModel = new BengkelModel();
        $userModel    = new UserModel();

        $data = [
            'title'          => 'Admin Dashboard',
            'stats'          => [
                'total_bengkel'    => 0,
                'verified_bengkel' => 0,
                'pending_bengkel'  => 0,
                'rata_rating'      => 0,
                'user_count'       => 0,
            ],
            'pendingBengkel' => [],
            'topRatedBengkel'=> [],
            'setupWarning'   => null,
        ];

        try {
            $data['stats']                = $bengkelModel->getStatistik();
            $data['stats']['user_count']  = $userModel->countAllResults();
            $data['pendingBengkel']       = array_slice($bengkelModel->getAllBengkel('pending'), 0, 5);
            $data['topRatedBengkel']      = $bengkelModel->getFeaturedBengkel(5);
        } catch (Throwable $exception) {
            log_message('error', 'Admin dashboard load failed: {message}', ['message' => $exception->getMessage()]);
            $data['setupWarning'] = 'Dashboard admin belum bisa dimuat. Pastikan database Supabase sudah tersambung dan tabel bengkel sudah tersedia.';
        }

        return view('admin/dashboard', $data);
    }

    public function workshops()
    {
        $bengkelModel = new BengkelModel();
        $status       = trim((string) $this->request->getGet('status'));
        $search       = trim((string) $this->request->getGet('q'));

        $data = [
            'title'        => 'Manage Bengkel',
            'statusFilter' => $status,
            'search'       => $search,
            'bengkel'      => [],
            'setupWarning' => null,
        ];

        try {
            $data['bengkel'] = $bengkelModel->getAllBengkel($status ?: null, $search ?: null);
        } catch (Throwable $exception) {
            log_message('error', 'Admin workshops load failed: {message}', ['message' => $exception->getMessage()]);
            $data['setupWarning'] = 'Data bengkel admin belum bisa dimuat.';
        }

        return view('admin/workshops', $data);
    }

    public function editWorkshop(int $workshopId)
    {
        $bengkelModel = new BengkelModel();
        $bengkel      = $bengkelModel->findBengkelById($workshopId);

        if (! $bengkel) {
            throw PageNotFoundException::forPageNotFound('Workshop tidak ditemukan.');
        }

        return view('admin/workshop_edit', [
            'title'   => 'Edit Workshop',
            'bengkel' => $bengkel,
        ]);
    }

    public function updateWorkshop(int $workshopId)
    {
        // 1. Validasi Input Data
        $rules = [
            'nama_bengkel'      => 'required|min_length[3]|max_length[150]',
            'pemilik'           => 'required|min_length[3]|max_length[120]',
            'alamat'            => 'required|min_length[8]',
            'kecamatan'         => 'required|max_length[120]',
            'no_whatsapp'       => 'required|max_length[30]',
            'jenis_layanan'     => 'required|max_length[255]',
            'jam_operasional'   => 'required|max_length[100]',
            'status_verifikasi' => 'required|in_list[pending,verified,rejected]',
            'rating'            => 'required|decimal',
            // thumbnail bersifat opsional (permit_empty) di form Edit
            'thumbnail'         => 'permit_empty|is_image[thumbnail]', 
            'latitude'          => 'required|decimal',
            'longitude'         => 'required|decimal',
        ];

        if (! $this->validate($rules)) {
            return redirect()->back()
                ->withInput()
                ->with('error', 'Periksa kembali data bengkel yang diedit atau format foto yang diunggah.')
                ->with('errors', $this->validator->getErrors());
        }

        try {
            $bengkelModel = new BengkelModel();
            
            // Susun data teks yang akan di-update
            $updateData = [
                'nama_bengkel'      => trim((string) $this->request->getPost('nama_bengkel')),
                'pemilik'           => trim((string) $this->request->getPost('pemilik')),
                'alamat'            => trim((string) $this->request->getPost('alamat')),
                'kecamatan'         => trim((string) $this->request->getPost('kecamatan')),
                'no_whatsapp'       => trim((string) $this->request->getPost('no_whatsapp')),
                'jenis_layanan'     => trim((string) $this->request->getPost('jenis_layanan')),
                'jam_operasional'   => trim((string) $this->request->getPost('jam_operasional')),
                'status_verifikasi' => trim((string) $this->request->getPost('status_verifikasi')),
                'rating'            => (float) $this->request->getPost('rating'),
            ];

            // 2. Konfigurasi Cloudinary 
            Configuration::instance(getenv('CLOUDINARY_URL'));
            $uploadApi = new UploadApi();

            // 3. Proses Upload Thumbnail (jika ada file baru)
            $fileThumbnail = $this->request->getFile('thumbnail');
            if ($fileThumbnail && $fileThumbnail->isValid() && ! $fileThumbnail->hasMoved()) {
                $response = $uploadApi->upload($fileThumbnail->getTempName(), [
                    'folder' => 'urbeng/thumbnail'
                ]);
                $updateData['thumbnail'] = $response['secure_url'];
            }

            // 4. Proses Upload Foto Galeri Lainnya (jika ada file baru)
            if ($files = $this->request->getFiles()) {
                if (isset($files['foto_lainnya'])) {
                    $fotoLainnyaUrls = [];
                    $fotoFiles = is_array($files['foto_lainnya']) ? $files['foto_lainnya'] : [$files['foto_lainnya']];
                    
                    $hasNewGallery = false;
                    foreach ($fotoFiles as $img) {
                        if ($img->isValid() && ! $img->hasMoved()) {
                            $hasNewGallery = true;
                            $response = $uploadApi->upload($img->getTempName(), [
                                'folder' => 'urbeng/galeri'
                            ]);
                            $fotoLainnyaUrls[] = $response['secure_url'];
                        }
                    }
                    
                    // Jika ada gambar baru diunggah untuk galeri, maka timpa JSON lamanya
                    if ($hasNewGallery) {
                        $updateData['foto_lainnya'] = json_encode($fotoLainnyaUrls);
                    }
                }
            }

            // 5. Simpan Perubahan ke Database
            $bengkelModel->updateLocation(
                $workshopId, 
                $updateData, 
                (float) $this->request->getPost('latitude'), 
                (float) $this->request->getPost('longitude')
            );

            return redirect()->to('/admin/bengkel')->with('success', 'Data bengkel berhasil diperbarui.');

        } catch (Throwable $exception) {
            log_message('error', 'Gagal update bengkel/upload gambar: ' . $exception->getMessage());
            return redirect()->back()
                ->withInput()
                ->with('error', 'Terjadi kesalahan saat mengupdate data atau mengunggah foto. Pastikan koneksi internet stabil.');
        }
    }

    public function updateWorkshopStatus(int $workshopId)
    {
        $rules = [
            'status_verifikasi' => 'required|in_list[pending,verified,rejected]',
        ];

        if (! $this->validate($rules)) {
            return redirect()->back()->with('error', 'Status bengkel tidak valid.');
        }

        $bengkelModel = new BengkelModel();
        $bengkel      = $bengkelModel->findBengkelById($workshopId);

        if (! $bengkel) {
            return redirect()->back()->with('error', 'Data bengkel tidak ditemukan.');
        }

        $bengkelModel->update($workshopId, [
            'status_verifikasi' => trim((string) $this->request->getPost('status_verifikasi')),
        ]);

        return redirect()->back()->with('success', 'Status bengkel berhasil diperbarui.');
    }
}