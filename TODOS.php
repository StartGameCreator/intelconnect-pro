<?php
session_start();

// Verificar se está logado
if (!isset($_SESSION['logged_in']) || $_SESSION['logged_in'] !== true) {
    header('Location: index.php');
    exit;
}

// Conectar ao banco
try {
    $pdo = new PDO(
        "mysql:host=localhost;port=3306;dbname=intelconnect_pro;charset=utf8mb4",
        "root",
        "root",
        [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION]
    );
    
    // Buscar dados do perfil
    $stmt = $pdo->prepare("
        SELECT u.*, tp.ranking_score, tp.is_verified, tp.is_premium, tp.company_name
        FROM users u
        LEFT JOIN technician_profiles tp ON u.id = tp.user_id
        WHERE u.id = :id
    ");
    $stmt->execute(['id' => $_SESSION['user_id']]);
    $userData = $stmt->fetch();
    
} catch (PDOException $e) {
    die("Erro: " . $e->getMessage());
}

// Logout
// //if (isset($_GET['logout'])) {
// //   session_destroy();
// //   header('Location: index.php');
// //    exit;
// //}
?>



<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>IntelConnect Pro - Dashboard</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Segoe UI', sans-serif;
            background: #f1f5f9;
            min-height: 100vh;
        }
        .navbar {
            background: #1A1A2E;
            color: white;
            padding: 15px 30px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .navbar h1 { font-size: 20px; }
        .navbar h1 span { color: #FF6B00; }
        .navbar .user-info {
            display: flex;
            align-items: center;
            gap: 15px;
        }
        .navbar .badge {
            padding: 4px 12px;
            border-radius: 20px;
            font-size: 12px;
            font-weight: 600;
        }
        .badge-admin { background: #FF6B00; color: white; }
        .badge-technician { background: #0054A6; color: white; }
        .badge-client { background: #00A650; color: white; }
        .badge-premium { background: gold; color: #1A1A2E; }
        .badge-verified { background: #06b6d4; color: white; }
        .btn-logout {
            background: #dc2626;
            color: white;
            border: none;
            padding: 8px 20px;
            border-radius: 8px;
            cursor: pointer;
            font-weight: 600;
        }
        .btn-logout:hover { background: #b91c1c; }
        .container {
            max-width: 900px;
            margin: 40px auto;
            padding: 0 20px;
        }
        .welcome-card {
            background: white;
            border-radius: 16px;
            padding: 30px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.08);
        }
        .welcome-card h2 {
            font-size: 24px;
            color: #1A1A2E;
            margin-bottom: 20px;
        }
        .info-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 20px;
            margin-top: 20px;
        }
        .info-item {
            background: #f8fafc;
            padding: 20px;
            border-radius: 12px;
            border: 1px solid #e2e8f0;
        }
        .info-item .label {
            font-size: 12px;
            color: #64748b;
            text-transform: uppercase;
            letter-spacing: 0.5px;
        }
        .info-item .value {
            font-size: 20px;
            font-weight: 700;
            color: #1A1A2E;
            margin-top: 5px;
        }
        .ranking-score {
            text-align: center;
            padding: 30px;
        }
        .ranking-score .score {
            font-size: 64px;
            font-weight: 800;
            color: #FF6B00;
        }
    </style>
</head>
<body>
    <nav class="navbar">
        <h1>Intel<span>Connect</span> Pro</h1>
        <div class="user-info">
            <?php if ($userData['is_premium']): ?>
                <span class="badge badge-premium">PREMIUM</span>
            <?php endif; ?>
            <?php if ($userData['is_verified']): ?>
                <span class="badge badge-verified">✓ Verificado</span>
            <?php endif; ?>
            <span class="badge badge-<?php echo $userData['role']; ?>">
                <?php echo ucfirst($userData['role']); ?>
            </span>
            <span><?php echo htmlspecialchars($userData['name']); ?></span>
            <a href="?logout=1" class="btn-logout">Sair</a>
        </div>
    </nav>

    <div class="container">
        <div class="welcome-card">
            <h2>Bem-vindo, <?php echo htmlspecialchars($userData['name']); ?>!</h2>
            <p style="color: #64748b;">Você está logado como <strong><?php echo ucfirst($userData['role']); ?></strong></p>
            
            <div class="info-grid">
                <div class="info-item">
                    <div class="label">E-mail</div>
                    <div class="value" style="font-size: 16px;"><?php echo htmlspecialchars($userData['email']); ?></div>
                </div>
                <div class="info-item">
                    <div class="label">Cidade</div>
                    <div class="value" style="font-size: 16px;">
                        <?php echo htmlspecialchars($userData['city'] ?? 'Não informado'); ?>
                    </div>
                </div>
                <div class="info-item">
                    <div class="label">Estado</div>
                    <div class="value" style="font-size: 16px;">
                        <?php echo htmlspecialchars($userData['state'] ?? '--'); ?>
                    </div>
                </div>
                <?php if ($userData['role'] === 'technician'): ?>
                <div class="info-item">
                    <div class="label">Empresa</div>
                    <div class="value" style="font-size: 16px;">
                        <?php echo htmlspecialchars($userData['company_name'] ?? 'Não informado'); ?>
                    </div>
                </div>
                <div class="info-item ranking-score">
                    <div class="label">Ranking Score</div>
                    <div class="score"><?php echo (int)($userData['ranking_score'] ?? 0); ?></div>
                </div>
                <?php endif; ?>
            </div>
        </div>
    </div>
</body>
</html>