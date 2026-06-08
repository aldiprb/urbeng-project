<?php

namespace App\Controllers;

use App\Models\UserModel;

class AuthController extends BaseController
{
    // =====================================================
    // CORS HELPER UNTUK API FLUTTER
    // =====================================================
    private function setCorsHeaders()
    {
        $this->response->setHeader('Access-Control-Allow-Origin', '*');
        $this->response->setHeader(
            'Access-Control-Allow-Headers',
            'Origin, X-Requested-With, Content-Type, Accept, Authorization'
        );
        $this->response->setHeader(
            'Access-Control-Allow-Methods',
            'GET, POST, PUT, PATCH, DELETE, OPTIONS'
        );

        return $this->response;
    }

    // =====================================================
    // WEB LOGIN PAGE
    // =====================================================
    public function login()
    {
        if (session('isLoggedIn')) {
            return redirect()->to(session('role') === 'admin' ? '/admin' : '/find-workshop');
        }

        return view('auth/login', [
            'title' => 'Login',
        ]);
    }

    // =====================================================
    // WEB REGISTER PAGE
    // =====================================================
    public function register()
    {
        if (session('isLoggedIn')) {
            return redirect()->to('/find-workshop');
        }

        return view('auth/register', [
            'title' => 'Register',
        ]);
    }

    // =====================================================
    // WEB REGISTER SUBMIT
    // =====================================================
    public function store()
    {
        $rules = [
            'username'              => 'required|min_length[3]|max_length[120]',
            'email'                 => 'required|valid_email|is_unique[users.email]',
            'password'              => 'required|min_length[8]',
            'password_confirmation' => 'required|matches[password]',
        ];

        if (! $this->validate($rules)) {
            return redirect()->back()
                ->withInput()
                ->with('error', 'Periksa kembali formulir pendaftaran.')
                ->with('errors', $this->validator->getErrors());
        }

        $userModel = new UserModel();

        $userModel->insert([
            'username' => trim((string) $this->request->getPost('username')),
            'email'    => strtolower(trim((string) $this->request->getPost('email'))),
            'password' => password_hash((string) $this->request->getPost('password'), PASSWORD_DEFAULT),
            'role'     => 'user',
        ]);

        return redirect()
            ->to('/login')
            ->with('success', 'Akun berhasil dibuat. Silakan login untuk mulai menggunakan aplikasi.');
    }

    // =====================================================
    // WEB LOGIN SUBMIT
    // =====================================================
    public function authenticate()
    {
        $rules = [
            'email'    => 'required|valid_email',
            'password' => 'required',
        ];

        if (! $this->validate($rules)) {
            return redirect()->back()
                ->withInput()
                ->with('error', 'Email dan password wajib diisi.')
                ->with('errors', $this->validator->getErrors());
        }

        $userModel = new UserModel();
        $user = $userModel->findByEmail((string) $this->request->getPost('email'));

        if (! $user || ! password_verify((string) $this->request->getPost('password'), (string) $user['password'])) {
            return redirect()->back()
                ->withInput()
                ->with('error', 'Email atau password tidak cocok.');
        }

        session()->set([
            'isLoggedIn' => true,
            'userId'     => (int) $user['id'],
            'name'       => $user['username'],
            'email'      => $user['email'],
            'role'       => $user['role'],
        ]);

        $intendedUrl = session('intended_url');
        session()->remove('intended_url');

        if (is_string($intendedUrl) && $intendedUrl !== '') {
            return redirect()
                ->to($intendedUrl)
                ->with('success', 'Selamat datang kembali.');
        }

        return redirect()
            ->to($user['role'] === 'admin' ? '/admin' : '/find-workshop')
            ->with('success', 'Selamat datang kembali.');
    }

    // =====================================================
    // API REGISTER UNTUK FLUTTER
    // POST /api/auth/register
    // Body JSON:
    // {
    //   "nama": "Aldi",
    //   "email": "aldi@gmail.com",
    //   "password": "12345678"
    // }
    // =====================================================
    public function apiRegister()
    {
        $this->setCorsHeaders();

        $json = $this->request->getJSON(true);

        if (! is_array($json)) {
            return $this->response
                ->setStatusCode(400)
                ->setJSON([
                    'success' => false,
                    'message' => 'Request harus berupa JSON.',
                ]);
        }

        $nama = trim((string) ($json['nama'] ?? $json['username'] ?? ''));
        $email = strtolower(trim((string) ($json['email'] ?? '')));
        $password = (string) ($json['password'] ?? '');

        if ($nama === '' || strlen($nama) < 3) {
            return $this->response
                ->setStatusCode(400)
                ->setJSON([
                    'success' => false,
                    'message' => 'Nama minimal 3 karakter.',
                ]);
        }

        if ($email === '' || ! filter_var($email, FILTER_VALIDATE_EMAIL)) {
            return $this->response
                ->setStatusCode(400)
                ->setJSON([
                    'success' => false,
                    'message' => 'Email tidak valid.',
                ]);
        }

        if ($password === '' || strlen($password) < 8) {
            return $this->response
                ->setStatusCode(400)
                ->setJSON([
                    'success' => false,
                    'message' => 'Password minimal 8 karakter.',
                ]);
        }

        $userModel = new UserModel();

        $existingUser = $userModel->findByEmail($email);

        if ($existingUser) {
            return $this->response
                ->setStatusCode(409)
                ->setJSON([
                    'success' => false,
                    'message' => 'Email sudah terdaftar.',
                ]);
        }

        try {
            $userModel->insert([
                'username' => $nama,
                'email'    => $email,
                'password' => password_hash($password, PASSWORD_DEFAULT),
                'role'     => 'user',
            ]);

            return $this->response
                ->setStatusCode(201)
                ->setJSON([
                    'success' => true,
                    'message' => 'Registrasi berhasil.',
                    'data' => [
                        'username' => $nama,
                        'email'    => $email,
                        'role'     => 'user',
                    ],
                ]);
        } catch (\Throwable $e) {
            return $this->response
                ->setStatusCode(500)
                ->setJSON([
                    'success' => false,
                    'message' => 'Gagal membuat akun.',
                    'error'   => $e->getMessage(),
                ]);
        }
    }

    // =====================================================
    // API LOGIN UNTUK FLUTTER
    // POST /api/auth/login
    // Body JSON:
    // {
    //   "email": "aldi@gmail.com",
    //   "password": "12345678"
    // }
    // =====================================================
    public function apiLogin()
    {
        $this->setCorsHeaders();

        $json = $this->request->getJSON(true);

        if (! is_array($json)) {
            return $this->response
                ->setStatusCode(400)
                ->setJSON([
                    'success' => false,
                    'message' => 'Request harus berupa JSON.',
                ]);
        }

        $email = strtolower(trim((string) ($json['email'] ?? '')));
        $password = (string) ($json['password'] ?? '');

        if ($email === '' || $password === '') {
            return $this->response
                ->setStatusCode(400)
                ->setJSON([
                    'success' => false,
                    'message' => 'Email dan password wajib diisi.',
                ]);
        }

        $userModel = new UserModel();
        $user = $userModel->findByEmail($email);

        if (! $user || ! password_verify($password, (string) $user['password'])) {
            return $this->response
                ->setStatusCode(401)
                ->setJSON([
                    'success' => false,
                    'message' => 'Email atau password salah.',
                ]);
        }

        $safeUser = [
            'id'         => (int) $user['id'],
            'username'   => $user['username'],
            'email'      => $user['email'],
            'role'       => $user['role'],
            'avatar'     => $user['avatar'] ?? null,
            'created_at' => $user['created_at'] ?? null,
        ];

        return $this->response
            ->setStatusCode(200)
            ->setJSON([
                'success' => true,
                'message' => 'Login berhasil.',
                'data'    => $safeUser,
            ]);
    }

    // =====================================================
    // WEB LOGOUT
    // =====================================================
    public function logout()
    {
        session()->destroy();

        return redirect()
            ->to('/login')
            ->with('success', 'Sesi login sudah ditutup.');
    }
}