<?php
session_start();

$error = '';
$success = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $name = trim($_POST['name'] ?? '');
    $email = trim($_POST['email'] ?? '');
    $password = $_POST['password'] ?? '';
    $password_confirmation = $_POST['password_confirmation'] ?? '';
    $role = $_POST['role'] ?? '';
    
    if (empty($name) || empty($email) || empty($password) || empty($role)) {
        $error = 'Todos os campos são obrigatórios.';
    } elseif ($password !== $password_confirmation) {
        $error = 'As senhas não conferem.';
    } elseif (strlen($password) < 8) {
        $error = 'A senha deve ter no mínimo 8 caracteres.';
    } else {
        try {
            $pdo = new PDO(
                "mysql:host=127.0.0.1;port=3306;dbname=intelconnect_pro;charset=utf8mb4",
                "root",
                "",
                [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]
            );
            
            // Verificar email duplicado
            $stmt = $pdo->prepare("SELECT id FROM users WHERE email = :email");
            $stmt->execute(['email' => $email]);
            
            if ($stmt->fetch()) {
                $error = 'Este e-mail já está cadastrado.';
            } else {
                $hash = password_hash($password, PASSWORD_BCRYPT);
                
                $stmt = $pdo->prepare("
                    INSERT INTO users (name, email, password, role, email_verified_at, created_at, updated_at)
                    VALUES (:name, :email, :password, :role, NOW(), NOW(), NOW())
                ");
                $stmt->execute([
                    'name' => $name,
                    'email' => $email,
                    'password' => $hash,
                    'role' => $role,
                ]);
                
                $success = 'Cadastro realizado com sucesso! Redirecionando para o login...';
                header('Refresh: 2; URL=index.php');
            }
        } catch (PDOException $e) {
            $error = 'Erro: ' . $e->getMessage();
        }
    }
}
?>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>IntelConnect Pro - Cadastro</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Segoe UI', sans-serif;
            background: linear-gradient(135deg, #1A1A2E 0%, #0054A6 50%, #00A650 100%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
        }
        .container { width: 100%; max-width: 440px; }
        .logo-area { text-align: center; margin-bottom: 30px; }
        .logo-area h1 { font-size: 36px; color: white; font-weight: 800; }
        .logo-area h1 span { color: #FF6B00; }
        .logo-area p { color: #cbd5e1; font-size: 14px; }
        .card {
            background: white;
            border-radius: 16px;
            padding: 35px 30px;
            box-shadow: 0 20px 60px rgba(0,0,0,0.4);
        }
        .card h2 { text-align: center; margin-bottom: 25px; color: #1A1A2E; }
        .error { background: #fef2f2; color: #dc2626; padding: 12px; border-radius: 10px; margin-bottom: 20px; }
        .success { background: #f0fdf4; color: #16a34a; padding: 12px; border-radius: 10px; margin-bottom: 20px; }
        .form-group { margin-bottom: 20px; }
        .form-group label { display: block; font-size: 14px; font-weight: 600; margin-bottom: 8px; color: #374151; }
        .form-group input, .form-group select {
            width: 100%;
            padding: 14px;
            border: 2px solid #e5e7eb;
            border-radius: 10px;
            font-size: 15px;
            outline: none;
        }
        .form-group input:focus, .form-group select:focus {
            border-color: #0054A6;
            box-shadow: 0 0 0 4px rgba(0,84,166,0.1);
        }
        .btn-submit {
            width: 100%;
            padding: 15px;
            background: #00A650;
            color: white;
            border: none;
            border-radius: 10px;
            font-size: 16px;
            font-weight: 700;
            cursor: pointer;
        }
        .btn-submit:hover { background: #008040; }
        .link { text-align: center; margin-top: 20px; font-size: 14px; }
        .link a { color: #0054A6; font-weight: 600; text-decoration: none; }
    </style>
</head>
<body>
    <div class="container">
        <div class="logo-area">
            <h1>Intel<span>Connect</span> Pro</h1>
            <p>Crie sua conta gratuitamente</p>
        </div>
        <div class="card">
            <h2>Cadastro</h2>
            <?php if ($error): ?><div class="error"><?php echo $error; ?></div><?php endif; ?>
            <?php if ($success): ?><div class="success"><?php echo $success; ?></div><?php endif; ?>
            <form method="POST">
                <div class="form-group">
                    <label>Nome Completo</label>
                    <input type="text" name="name" required>
                </div>
                <div class="form-group">
                    <label>E-mail</label>
                    <input type="email" name="email" required>
                </div>
                <div class="form-group">
                    <label>Tipo de Conta</label>
                    <select name="role" required>
                        <option value="">Selecione...</option>
                        <option value="technician">Técnico / Instalador</option>
                        <option value="client">Cliente / Contratante</option>
                    </select>
                </div>
                <div class="form-group">
                    <label>Senha</label>
                    <input type="password" name="password" required minlength="8">
                </div>
                <div class="form-group">
                    <label>Confirmar Senha</label>
                    <input type="password" name="password_confirmation" required>
                </div>
                <button type="submit" class="btn-submit">Criar Conta</button>
            </form>
            <p class="link">Já tem conta? <a href="index.php">Faça login</a></p>
        </div>
    </div>
</body>
</html>