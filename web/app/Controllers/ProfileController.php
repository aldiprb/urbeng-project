<?php

namespace App\Controllers;

use App\Models\UserModel;
use App\Models\ReviewModel;
use Cloudinary\Configuration\Configuration;
use Cloudinary\Api\Upload\UploadApi;
use Throwable;

class ProfileController extends BaseController
{
    public function index()
    {
        $userId = session()->get('userId');
        
        $userModel = new UserModel();
        $reviewModel = new ReviewModel();

        $data = [
            'title' => 'Profil Saya',
            'user' => $userModel->find($userId),
            'myReviews' => $reviewModel->getMyReviews($userId)
        ];

        return view('profile', $data);
    }

    public function updateProfile()
    {
        $userId = session()->get('userId');
        $userModel = new UserModel();

        // Validasi input dasar
        $rules = [
            'username' => 'required|min_length[3]|max_length[120]',
        ];

        if ($this->request->getPost('password')) {
            $rules['password'] = 'min_length[8]';
        }

        if (! $this->validate($rules)) {
            return redirect()->back()->withInput()->with('error', 'Periksa kembali data yang diinput.');
        }

        try {
            $updateData = [
                'username' => trim((string) $this->request->getPost('username')),
            ];

            // Jika form password diisi, ikut update passwordnya
            if ($newPassword = $this->request->getPost('password')) {
                $updateData['password'] = password_hash((string) $newPassword, PASSWORD_DEFAULT);
            }

            // --- PROSES UPLOAD AVATAR ---
            $fileAvatar = $this->request->getFile('avatar');
            
            // Kode Error 4 artinya "Tidak ada file yang dipilih". 
            // Jika tidak sama dengan 4, berarti user ada memilih file foto.
            if ($fileAvatar && $fileAvatar->getError() !== 4) {
                
                // Jika file ada TAPI tidak valid (kemungkinan besar karena size > 2MB)
                if (! $fileAvatar->isValid()) {
                    // Paksa memunculkan error agar kita tahu apa masalah aslinya
                    throw new \RuntimeException($fileAvatar->getErrorString() . ' (Kemungkinan ukuran foto lebih dari 2MB batas bawaan server).');
                }

                // Cek apakah file benar-benar gambar
                $mime = $fileAvatar->getMimeType();
                if (!str_starts_with($mime, 'image/')) {
                    throw new \RuntimeException('File yang diunggah harus berupa gambar (JPG/PNG).');
                }

                // Kirim ke Cloudinary
                Configuration::instance(getenv('CLOUDINARY_URL'));
                $uploadApi = new UploadApi();
                
                $response = $uploadApi->upload($fileAvatar->getTempName(), [
                    'folder' => 'urbeng/avatar',
                    'gravity' => 'face', // AI Cloudinary akan memfokuskan potongan (crop) ke wajah
                    'crop' => 'thumb',
                    'width' => 400,
                    'height' => 400
                ]);
                
                $updateData['avatar'] = $response['secure_url'];
            }

            // Update database Supabase
            $userModel->update($userId, $updateData);
            
            // Perbarui nama di Navbar
            session()->set('name', $updateData['username']);

            return redirect()->to('/profile')->with('success', 'Profil berhasil diperbarui!');

        } catch (Throwable $exception) {
            log_message('error', 'Update profile gagal: ' . $exception->getMessage());
            // Tangkap pesan error dan tampilkan ke layar (Alert Merah)
            return redirect()->back()->with('error', 'Gagal menyimpan: ' . $exception->getMessage());
        }
    }
}