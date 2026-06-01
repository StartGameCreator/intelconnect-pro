<?php
session_start();

// Se já estiver logado, redireciona
if (isset($_SESSION['logged_in']) && $_SESSION['logged_in'] === true) {
    header('Location: dashboard.php');
    exit;
}

$db_host = '127.0.0.1';
$db_port = '3306';
$db_name = 'intelconnect_pro';
$db_user = 'root';
$db_pass = '';
$error = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $email = trim($_POST['email'] ?? '');
    $password = $_POST['password'] ?? '';

    if (empty($email) || empty($password)) {
        $error = 'Preencha todos os campos.';
    } else {
        try {
            $pdo = new PDO(
                "mysql:host=$db_host;port=$db_port;dbname=$db_name;charset=utf8mb4",
                $db_user,
                $db_pass,
                [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC]
            );

            $stmt = $pdo->prepare("SELECT * FROM users WHERE email = :email LIMIT 1");
            $stmt->execute(['email' => $email]);
            $user = $stmt->fetch();

            if ($user && password_verify($password, $user['password'])) {
                $_SESSION['user_id'] = $user['id'];
                $_SESSION['user_name'] = $user['name'];
                $_SESSION['user_email'] = $user['email'];
                $_SESSION['user_role'] = $user['role'];
                $_SESSION['logged_in'] = true;
                header('Location: dashboard.php');
                exit;
            } else {
                $error = 'E-mail ou senha incorretos.';
            }
        } catch (PDOException $e) {
            $error = 'Erro ao conectar ao banco de dados.';
        }
    }
}
?>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>IntelConnect Pro - Login</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #1A1A2E 0%, #0054A6 50%, #00A650 100%);
            min-height: 100vh;
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 20px;
        }
        .container { width: 100%; max-width: 440px; }
        .logo-area { text-align: center; margin-bottom: 30px; }
        .logo-circle {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            width: 80px;
            height: 80px;
            background: white;
            border-radius: 50%;
            margin-bottom: 15px;
            box-shadow: 0 10px 30px rgba(0,0,0,0.3);
            font-size: 40px;
        }
        .logo-area h1 { font-size: 36px; color: white; font-weight: 800; }
        .logo-area h1 span { color: #FF6B00; }
        .logo-area p { color: #cbd5e1; margin-top: 5px; font-size: 14px; }
        .login-card {
            background: rgba(255, 255, 255, 0.97);
            border-radius: 16px;
            padding: 35px 30px;
            box-shadow: 0 20px 60px rgba(0,0,0,0.4);
        }
        .login-card h2 { font-size: 22px; color: #1A1A2E; margin-bottom: 25px; text-align: center; }
        .error-message {
            background: #fef2f2;
            border: 1px solid #fecaca;
            color: #dc2626;
            padding: 12px 16px;
            border-radius: 10px;
            margin-bottom: 20px;
            font-size: 14px;
            display: <?php echo empty($error) ? 'none' : 'block'; ?>;
        }
        .form-group { margin-bottom: 20px; }
        .form-group label { display: block; font-size: 14px; font-weight: 600; color: #374151; margin-bottom: 8px; }
        .form-group input {
            width: 100%;
            padding: 14px;
            border: 2px solid #e5e7eb;
            border-radius: 10px;
            font-size: 15px;
            transition: all 0.2s;
            outline: none;
            color: #1f2937;
        }
        .form-group input:focus { border-color: #0054A6; box-shadow: 0 0 0 4px rgba(0,84,166,0.1); }
        .btn-login {
            width: 100%;
            padding: 15px;
            background: #0054A6;
            color: white;
            border: none;
            border-radius: 10px;
            font-size: 16px;
            font-weight: 700;
            cursor: pointer;
            transition: all 0.2s;
            margin-bottom: 25px;
        }
        .btn-login:hover { background: #004080; transform: translateY(-1px); }

        .divider {
            display: flex;
            align-items: center;
            text-align: center;
            margin: 20px 0;
            color: #9ca3af;
            font-size: 13px;
        }
        .divider::before, .divider::after { content: ''; flex: 1; border-bottom: 1px solid #e5e7eb; }
        .divider span { padding: 0 15px; }

        .social-buttons { display: flex; flex-direction: column; gap: 10px; margin-bottom: 20px; }
        .social-btn {
            display: flex;
            align-items: center;
            justify-content: center;
            padding: 12px;
            border: 2px solid #e5e7eb;
            border-radius: 10px;
            background: white;
            cursor: pointer;
            font-size: 15px;
            font-weight: 600;
            color: #374151;
            transition: all 0.2s;
            text-decoration: none;
        }
        .social-btn:hover { background: #f9fafb; border-color: #d1d5db; }
        .social-btn img { width: 20px; height: 20px; margin-right: 10px; }

        .register-link { text-align: center; font-size: 14px; color: #6b7280; }
        .register-link a { color: #0054A6; text-decoration: none; font-weight: 600; }
        .register-link a:hover { color: #FF6B00; }
        .footer-text { text-align: center; color: rgba(255,255,255,0.5); font-size: 12px; margin-top: 25px; }
    </style>
</head>
<body>
    <div class="container">
        <div class="logo-area">
            <div class="logo-circle">⚡</div>
            <h1>Intel<span>Connect</span> Pro</h1>
            <p>A maior rede de técnicos Intelbras do Brasil</p>
        </div>
        <div class="login-card">
            <h2>Acesse sua conta</h2>
            <div class="error-message"><?php echo htmlspecialchars($error); ?></div>
            <form method="POST" action="">
                <div class="form-group">
                    <label for="email">E-mail</label>
                    <input type="email" id="email" name="email" placeholder="seu@email.com" value="<?php echo isset($_POST['email']) ? htmlspecialchars($_POST['email']) : ''; ?>" required autofocus>
                </div>
                <div class="form-group">
                    <label for="password">Senha</label>
                    <input type="password" id="password" name="password" placeholder="••••••••" required>
                </div>
                <button type="submit" class="btn-login">Entrar</button>
            </form>

            <div class="divider"><span>ou continue com</span></div>

            <div class="social-buttons">
                <a href="login-oauth.php?provider=google" class="social-btn">
                    <img src="https://www.google.com/favicon.ico" alt="G"> Entrar com Google
                </a>
                <a href="login-oauth.php?provider=microsoft" class="social-btn">
                    <img src="https://www.microsoft.com/favicon.ico" alt="M"> Entrar com Microsoft
                </a>
            </div>

            <p class="register-link">Não tem uma conta? <a href="register.php">Cadastre-se gratuitamente</a></p>
        </div>
        <p class="footer-text">&copy; <?php echo date('Y'); ?> IntelConnect Pro. Todos os direitos reservados.</p>
    </div>
</body>
</html>