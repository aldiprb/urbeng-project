<?php

namespace Config;

use CodeIgniter\Database\Config;

class Database extends Config
{
    public string $filesPath = APPPATH . 'Database' . DIRECTORY_SEPARATOR;

    public string $defaultGroup = 'default';

    /**
     * @var array<string, mixed>
     */
        public array $default = [
            'DSN'          => '',
            'hostname'     => 'aws-1-ap-northeast-1.pooler.supabase.com', // Disamakan dengan pooler
            'username'     => 'postgres.qkqebloevxsiuwxqpwyx',            // Disamakan dengan pooler
            'password'     => '2305181102purba',
            'database'     => 'postgres',
            'DBDriver'     => 'Postgre',
            'DBPrefix'     => '',
            'pConnect'     => false,
            'DBDebug'      => true,
            'charset'      => 'utf8',
            'DBCollat'     => '',
            'swapPre'      => '',
            'encrypt'      => false,
            'compress'     => false,
            'strictOn'     => false,
            'failover'     => [],
            'port'         => 6543,                                       // Disamakan dengan pooler
            'numberNative' => false,
            'foundRows'    => false,
            'sslmode'      => 'disable',
            'dateFormat'   => [
                'date'     => 'Y-m-d',
                'datetime' => 'Y-m-d H:i:s',
                'time'     => 'H:i:s',
            ],
        ];

    /**
     * @var array<string, mixed>
     */
    public array $tests = [
        'DSN'         => '',
        'hostname'    => '127.0.0.1',
        'username'    => '',
        'password'    => '',
        'database'    => ':memory:',
        'DBDriver'    => 'SQLite3',
        'DBPrefix'    => 'db_',
        'pConnect'    => false,
        'DBDebug'     => true,
        'charset'     => 'utf8',
        'DBCollat'    => '',
        'swapPre'     => '',
        'encrypt'     => false,
        'compress'    => false,
        'strictOn'    => true,
        'failover'    => [],
        'port'        => 3306,
        'foreignKeys' => true,
        'busyTimeout' => 1000,
        'synchronous' => null,
        'dateFormat'  => [
            'date'     => 'Y-m-d',
            'datetime' => 'Y-m-d H:i:s',
            'time'     => 'H:i:s',
        ],
    ];

    public function __construct()
    {
        parent::__construct();

        $this->default['DSN']      = env('database.default.DSN', $this->default['DSN']);
        $this->default['hostname'] = env('database.default.hostname', $this->default['hostname']);
        $this->default['username'] = env('database.default.username', $this->default['username']);
        $this->default['password'] = env('database.default.password', $this->default['password']);
        $this->default['database'] = env('database.default.database', $this->default['database']);
        $this->default['DBDriver'] = env('database.default.DBDriver', $this->default['DBDriver']);
        $this->default['DBDebug']  = filter_var(env('database.default.DBDebug', $this->default['DBDebug']), FILTER_VALIDATE_BOOLEAN);
        $this->default['charset']  = env('database.default.charset', $this->default['charset']);
        $this->default['DBCollat'] = env('database.default.DBCollat', $this->default['DBCollat']);
        $this->default['port']     = (int) env('database.default.port', (string) $this->default['port']);
        $this->default['sslmode']  = env('database.default.sslmode', $this->default['sslmode']);

        if (ENVIRONMENT === 'testing') {
            $this->defaultGroup = 'tests';
        }
    }
}
