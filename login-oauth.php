<?php
session_start();

// Configurações OAuth
$google_client_id = 'SEU_GOOGLE_CLIENT_ID';
$google_client_secret = 'SEU_GOOGLE_CLIENT_SECRET';
$google_redirect_uri = 'http://localhost/intelconnect-pro/login-oauth.php?provider=google';

$microsoft_client_id = 'SEU_MICROSOFT_CLIENT_ID';
$microsoft_client_secret = 'SEU_MICROSOFT_CLIENT_SECRET';
$microsoft_redirect_uri = 'http://localhost/intelconnect-pro/login-oauth.php?provider=microsoft';

// Conexão com o banco
try {
    $pdo = new PDO("mysql:host=127.0.0.1;dbname=intelconnect_pro;charset=utf8mb4", "root", "", [
        PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION,
        PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC
    ]);
} catch (PDOException $e) {
    die("Erro de conexão.");
}

$provider = $_GET['provider'] ?? '';

// ========== FLUXO GOOGLE ==========
if ($provider === 'google') {
    // Se não tem code, redireciona para autorização
    if (!isset($_GET['code'])) {
        $auth_url = 'https://accounts.google.com/o/oauth2/v2/auth?' . http_build_query([
            'client_id' => $google_client_id,
            'redirect_uri' => $google_redirect_uri,
            'response_type' => 'code',
            'scope' => 'https://www.googleapis.com/auth/userinfo.email https://www.googleapis.com/auth/userinfo.profile',
            'access_type' => 'online',
            'prompt' => 'select_account',
        ]);
        header("Location: $auth_url");
        exit;
    }

    // Trocar code por token
    $token_url = 'https://oauth2.googleapis.com/token';
    $post_data = [
        'code' => $_GET['code'],
        'client_id' => $google_client_id,
        'client_secret' => $google_client_secret,
        'redirect_uri' => $google_redirect_uri,
        'grant_type' => 'authorization_code',
    ];

    $ch = curl_init($token_url);
    curl_setopt($ch, CURLOPT_POST, true);
    curl_setopt($ch, CURLOPT_POSTFIELDS, http_build_query($post_data));
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
    $token_response = json_decode(curl_exec($ch), true);
    curl_close($ch);

    if (isset($token_response['error'])) {
        die("Erro na autenticação Google: " . $token_response['error_description']);
    }

    $access_token = $token_response['access_token'];

    // Buscar dados do usuário
    $userinfo_url = 'https://www.googleapis.com/oauth2/v3/userinfo';
    $ch = curl_init($userinfo_url);
    curl_setopt($ch, CURLOPT_HTTPHEADER, ["Authorization: Bearer $access_token"]);
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
    $user_info = json_decode(curl_exec($ch), true);
    curl_close($ch);

    if (!isset($user_info['email'])) {
        die("Erro ao obter dados do Google.");
    }

    // Fazer login ou cadastrar
    $email = $user_info['email'];
    $name = $user_info['name'] ?? explode('@', $email)[0];
    $google_id = $user_info['sub'];

    loginOrRegister($pdo, $email, $name, 'google', $google_id);
}

// ========== FLUXO MICROSOFT ==========
elseif ($provider === 'microsoft') {
    if (!isset($_GET['code'])) {
        $auth_url = 'https://login.microsoftonline.com/common/oauth2/v2.0/authorize?' . http_build_query([
            'client_id' => $microsoft_client_id,
            'redirect_uri' => $microsoft_redirect_uri,
            'response_type' => 'code',
            'scope' => 'openid profile email',
            'response_mode' => 'query',
            'prompt' => 'select_account',
        ]);
        header("Location: $auth_url");
        exit;
    }

    // Trocar code por token
    $token_url = 'https://login.microsoftonline.com/common/oauth2/v2.0/token';
    $post_data = [
        'code' => $_GET['code'],
        'client_id' => $microsoft_client_id,
        'client_secret' => $microsoft_client_secret,
        'redirect_uri' => $microsoft_redirect_uri,
        'grant_type' => 'authorization_code',
        'scope' => 'openid profile email',
    ];

    $ch = curl_init($token_url);
    curl_setopt($ch, CURLOPT_POST, true);
    curl_setopt($ch, CURLOPT_POSTFIELDS, http_build_query($post_data));
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
    $token_response = json_decode(curl_exec($ch), true);
    curl_close($ch);

    if (isset($token_response['error'])) {
        die("Erro na autenticação Microsoft: " . $token_response['error_description']);
    }

    $access_token = $token_response['access_token'];

    // Buscar dados do usuário (Microsoft Graph)
    $graph_url = 'https://graph.microsoft.com/v1.0/me';
    $ch = curl_init($graph_url);
    curl_setopt($ch, CURLOPT_HTTPHEADER, ["Authorization: Bearer $access_token"]);
    curl_setopt($ch, CURLOPT_RETURNTRANSFER, true);
    $user_info = json_decode(curl_exec($ch), true);
    curl_close($ch);

    if (!isset($user_info['mail']) && !isset($user_info['userPrincipalName'])) {
        die("Erro ao obter dados da Microsoft.");
    }

    $email = $user_info['mail'] ?? $user_info['userPrincipalName'];
    $name = $user_info['displayName'] ?? explode('@', $email)[0];
    $ms_id = $user_info['id'];

    loginOrRegister($pdo, $email, $name, 'microsoft', $ms_id);
} else {
    die("Provedor inválido.");
}

// ========== FUNÇÃO COMUM ==========
function loginOrRegister($pdo, $email, $name, $provider, $provider_id) {
    // Verificar se já existe usuário com esse email
    $stmt = $pdo->prepare("SELECT * FROM users WHERE email = ?");
    $stmt->execute([$email]);
    $user = $stmt->fetch();

    if ($user) {
        // Se já existe mas não tinha provider, atualizar
        if (empty($user['provider'])) {
            $pdo->prepare("UPDATE users SET provider = ?, provider_id = ? WHERE id = ?")
                ->execute([$provider, $provider_id, $user['id']]);
        }
        // Login
        $_SESSION['user_id'] = $user['id'];
        $_SESSION['user_name'] = $user['name'];
        $_SESSION['user_email'] = $user['email'];
        $_SESSION['user_role'] = $user['role'];
        $_SESSION['logged_in'] = true;
    } else {
        // Criar novo usuário (role padrão 'client', depois pode ser alterado por admin)
        $stmt = $pdo->prepare("INSERT INTO users (name, email, password, role, provider, provider_id, email_verified_at, created_at, updated_at) VALUES (?, ?, '', 'client', ?, ?, NOW(), NOW(), NOW())");
        $stmt->execute([$name, $email, $provider, $provider_id]);
        $new_id = $pdo->lastInsertId();

        $_SESSION['user_id'] = $new_id;
        $_SESSION['user_name'] = $name;
        $_SESSION['user_email'] = $email;
        $_SESSION['user_role'] = 'client';
        $_SESSION['logged_in'] = true;
    }

    header('Location: dashboard.php');
    exit;
}
?>