<?php

namespace Database\Seeders;

use App\Models\Certificate;
use App\Models\TechnicianProfile;
use App\Models\User;
use Illuminate\Database\Seeder;
use Illuminate\Support\Facades\Hash;

class TestDataSeeder extends Seeder
{
    public function run(): void
    {
        // Admin
        $admin = User::create([
            'name' => 'Admin IntelConnect',
            'email' => 'admin@intelconnect.com',
            'password' => Hash::make('admin123'),
            'role' => 'admin',
            'city' => 'São Paulo',
            'state' => 'SP',
        ]);

        // Técnico 1
        $tech1 = User::create([
            'name' => 'Carlos Silva',
            'email' => 'carlos@email.com',
            'password' => Hash::make('12345678'),
            'role' => 'technician',
            'city' => 'São Paulo',
            'state' => 'SP',
            'bio' => 'Especialista em energia solar e automação residencial com mais de 10 anos de experiência. Certificado Intelbras e NR10.',
            'whatsapp' => '11999999999',
            'instagram' => 'carlossolar',
        ]);

        TechnicianProfile::create([
            'user_id' => $tech1->id,
            'company_name' => 'Silva Solar Tech',
            'experience_years' => 10,
            'specialties' => ['solar_energy', 'home_automation', 'smart_home'],
            'is_verified' => true,
            'is_premium' => true,
            'total_installations' => 150,
            'average_rating' => 4.8,
            'service_radius' => 100,
        ]);

        Certificate::create([
            'user_id' => $tech1->id,
            'title' => 'Instalador Solar Intelbras',
            'issuer' => 'Intelbras',
            'certificate_number' => 'INT-2024-001',
            'file_path' => 'certificates/sample.pdf',
            'status' => 'approved',
            'issue_date' => '2024-01-15',
        ]);

        Certificate::create([
            'user_id' => $tech1->id,
            'title' => 'NR10 - Segurança em Instalações Elétricas',
            'issuer' => 'SENAI',
            'certificate_number' => 'NR10-2023-089',
            'file_path' => 'certificates/sample.pdf',
            'status' => 'approved',
            'issue_date' => '2023-06-20',
        ]);

        // Técnico 2
        $tech2 = User::create([
            'name' => 'Ana Oliveira',
            'email' => 'ana@email.com',
            'password' => Hash::make('12345678'),
            'role' => 'technician',
            'city' => 'Rio de Janeiro',
            'state' => 'RJ',
            'bio' => 'Integradora de sistemas de segurança e CFTV. Certificada Intelbras com mais de 7 anos de experiência.',
            'whatsapp' => '21988888888',
        ]);

        TechnicianProfile::create([
            'user_id' => $tech2->id,
            'company_name' => 'Oliveira Security',
            'experience_years' => 7,
            'specialties' => ['cctv', 'access_control', 'alarms'],
            'is_verified' => true,
            'total_installations' => 89,
            'average_rating' => 4.6,
        ]);

        Certificate::create([
            'user_id' => $tech2->id,
            'title' => 'Instalador CFTV Intelbras',
            'issuer' => 'Intelbras',
            'certificate_number' => 'INT-2024-045',
            'file_path' => 'certificates/sample.pdf',
            'status' => 'approved',
            'issue_date' => '2024-02-10',
        ]);

        // Técnico 3 (pendente de verificação)
        $tech3 = User::create([
            'name' => 'Pedro Santos',
            'email' => 'pedro@email.com',
            'password' => Hash::make('12345678'),
            'role' => 'technician',
            'city' => 'Belo Horizonte',
            'state' => 'MG',
            'bio' => 'Técnico em redes e cabeamento estruturado.',
            'whatsapp' => '31977777777',
        ]);

        TechnicianProfile::create([
            'user_id' => $tech3->id,
            'company_name' => 'Santos Telecom',
            'experience_years' => 3,
            'specialties' => ['networks', 'structured_cabling'],
            'total_installations' => 25,
            'average_rating' => 4.0,
        ]);

        // Cliente
        User::create([
            'name' => 'Roberto Cliente',
            'email' => 'roberto@email.com',
            'password' => Hash::make('12345678'),
            'role' => 'client',
            'city' => 'São Paulo',
            'state' => 'SP',
        ]);

        $this->command->info('Dados de teste criados com sucesso!');
        $this->command->info('Logins de teste:');
        $this->command->info('Admin: admin@intelconnect.com / admin123');
        $this->command->info('Técnico 1: carlos@email.com / 12345678');
        $this->command->info('Técnico 2: ana@email.com / 12345678');
        $this->command->info('Técnico 3: pedro@email.com / 12345678');
        $this->command->info('Cliente: roberto@email.com / 12345678');
    }
}
