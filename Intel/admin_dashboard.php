<?php
session_start();
if (!isset($_SESSION['logged_in']) || $_SESSION['user_role'] !== 'admin') {
    header('Location: index.php');
    exit;
}

try {
    $pdo = new PDO(
        "mysql:host=127.0.0.1;port=3306;dbname=intelconnect_pro;charset=utf8mb4",
        "root",
        "",
        [PDO::ATTR_ERRMODE => PDO::ERRMODE_EXCEPTION, PDO::ATTR_DEFAULT_FETCH_MODE => PDO::FETCH_ASSOC]
    );
} catch (PDOException $e) {
    die("Erro de conexão: " . $e->getMessage());
}

$msg = '';

// Atribuir técnico a demanda
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['atribuir_tecnico'])) {
    $demanda_id = (int)$_POST['demanda_id'];
    $tecnico_id = (int)$_POST['tecnico_id'];

    if ($demanda_id > 0 && $tecnico_id > 0) {
        $pdo->prepare("UPDATE demandas SET tecnico_id = ?, status = 'encaminhada' WHERE id = ? AND status = 'pendente'")
            ->execute([$tecnico_id, $demanda_id]);

        $pdo->prepare("INSERT INTO historico_status (demanda_id, status, usuario_id, data_registro) VALUES (?, 'encaminhada', ?, NOW())")
            ->execute([$demanda_id, $_SESSION['user_id']]);

        $msg = "Técnico atribuído com sucesso!";
    }
}

// Aprovar certificado
if (isset($_GET['aprovar_cert']) && is_numeric($_GET['aprovar_cert'])) {
    $cert_id = (int)$_GET['aprovar_cert'];
    $pdo->prepare("UPDATE certificates SET status = 'approved', reviewed_by = ?, reviewed_at = NOW() WHERE id = ?")
        ->execute([$_SESSION['user_id'], $cert_id]);
    $msg = "Certificado aprovado!";
}

// Rejeitar certificado
if (isset($_GET['rejeitar_cert']) && is_numeric($_GET['rejeitar_cert'])) {
    $cert_id = (int)$_GET['rejeitar_cert'];
    $pdo->prepare("UPDATE certificates SET status = 'rejected', reviewed_by = ?, reviewed_at = NOW() WHERE id = ?")
        ->execute([$_SESSION['user_id'], $cert_id]);
    $msg = "Certificado rejeitado.";
}

// Buscar demandas pendentes
$demandas_pendentes = $pdo->query("
    SELECT d.*, u.name AS cliente_nome
    FROM demandas d
    JOIN users u ON d.cliente_id = u.id
    WHERE d.status = 'pendente'
    ORDER BY d.data_solicitacao DESC
")->fetchAll();

// Técnicos disponíveis
$tecnicos = $pdo->query("SELECT id, name, city, state FROM users WHERE role = 'technician' ORDER BY name")->fetchAll();

// Certificados pendentes
$cert_pendentes = $pdo->query("
    SELECT c.*, u.name AS tecnico_nome
    FROM certificates c
    JOIN users u ON c.user_id = u.id
    WHERE c.status = 'pending'
    ORDER BY c.created_at DESC
")->fetchAll();

// Todas as demandas (para visão geral)
$todas_demandas = $pdo->query("
    SELECT d.*, u1.name AS cliente_nome, u2.name AS tecnico_nome
    FROM demandas d
    JOIN users u1 ON d.cliente_id = u1.id
    LEFT JOIN users u2 ON d.tecnico_id = u2.id
    ORDER BY d.data_solicitacao DESC
    LIMIT 50
")->fetchAll();
?>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <title>Painel Administrador - IntelConnect Pro</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
</head>
<body class="bg-light">
<nav class="navbar navbar-dark bg-dark">
    <div class="container-fluid">
        <span class="navbar-brand"><i class="bi bi-shield-lock"></i> Painel Administrador</span>
        <div>
            <span class="text-light me-3"><?php echo htmlspecialchars($_SESSION['user_name']); ?></span>
            <a href="logout.php" class="btn btn-outline-light btn-sm">Sair</a>
        </div>
    </div>
</nav>

<div class="container-fluid mt-4">
    <?php if ($msg): ?>
        <div class="alert alert-success alert-dismissible fade show"><?php echo $msg; ?><button type="button" class="btn-close" data-bs-dismiss="alert"></button></div>
    <?php endif; ?>

    <ul class="nav nav-tabs" id="adminTabs">
        <li class="nav-item"><a class="nav-link active" data-bs-toggle="tab" href="#pendentes">Demandas Pendentes</a></li>
        <li class="nav-item"><a class="nav-link" data-bs-toggle="tab" href="#certificados">Certificados</a></li>
        <li class="nav-item"><a class="nav-link" data-bs-toggle="tab" href="#todas">Todas as Demandas</a></li>
    </ul>

    <div class="tab-content mt-3">
        <!-- Aba Demandas Pendentes -->
        <div class="tab-pane fade show active" id="pendentes">
            <h3>Demandas Aguardando Atribuição</h3>
            <table class="table table-bordered table-striped table-hover">
                <thead class="table-dark">
                    <tr><th>ID</th><th>Data</th><th>Cliente</th><th>Serviço</th><th>Categoria</th><th>Valor</th><th>Atribuir Técnico</th></tr>
                </thead>
                <tbody>
                <?php if (empty($demandas_pendentes)): ?>
                    <tr><td colspan="7" class="text-center">Nenhuma demanda pendente.</td></tr>
                <?php else: ?>
                    <?php foreach ($demandas_pendentes as $d): ?>
                    <tr>
                        <td>#<?php echo $d['id']; ?></td>
                        <td><?php echo date('d/m/Y H:i', strtotime($d['data_solicitacao'])); ?></td>
                        <td><?php echo htmlspecialchars($d['cliente_nome']); ?></td>
                        <td><strong><?php echo htmlspecialchars($d['titulo']); ?></strong><br><small><?php echo htmlspecialchars(substr($d['descricao'], 0, 80)); ?>...</small></td>
                        <td><?php echo htmlspecialchars($d['categoria']); ?></td>
                        <td>R$ <?php echo number_format($d['valor_oferecido'], 2, ',', '.'); ?></td>
                        <td>
                            <form method="post" class="d-flex gap-1">
                                <input type="hidden" name="demanda_id" value="<?php echo $d['id']; ?>">
                                <select name="tecnico_id" class="form-select form-select-sm" required>
                                    <option value="">Selecione...</option>
                                    <?php foreach ($tecnicos as $t): ?>
                                        <option value="<?php echo $t['id']; ?>"><?php echo htmlspecialchars($t['name']); ?> (<?php echo $t['city']; ?>/<?php echo $t['state']; ?>)</option>
                                    <?php endforeach; ?>
                                </select>
                                <button type="submit" name="atribuir_tecnico" class="btn btn-primary btn-sm">Atribuir</button>
                            </form>
                        </td>
                    </tr>
                    <?php endforeach; ?>
                <?php endif; ?>
                </tbody>
            </table>
        </div>

        <!-- Aba Certificados -->
        <div class="tab-pane fade" id="certificados">
            <h3>Certificados Pendentes de Aprovação</h3>
            <table class="table table-bordered table-striped">
                <thead class="table-dark">
                    <tr><th>ID</th><th>Técnico</th><th>Título</th><th>Emitente</th><th>Data</th><th>Ações</th></tr>
                </thead>
                <tbody>
                <?php if (empty($cert_pendentes)): ?>
                    <tr><td colspan="6" class="text-center">Nenhum certificado pendente.</td></tr>
                <?php else: ?>
                    <?php foreach ($cert_pendentes as $c): ?>
                    <tr>
                        <td><?php echo $c['id']; ?></td>
                        <td><?php echo htmlspecialchars($c['tecnico_nome']); ?></td>
                        <td><?php echo htmlspecialchars($c['title']); ?></td>
                        <td><?php echo htmlspecialchars($c['issuer']); ?></td>
                        <td><?php echo date('d/m/Y', strtotime($c['created_at'])); ?></td>
                        <td>
                            <a href="?aprovar_cert=<?php echo $c['id']; ?>" class="btn btn-success btn-sm" onclick="return confirm('Aprovar este certificado?')">Aprovar</a>
                            <a href="?rejeitar_cert=<?php echo $c['id']; ?>" class="btn btn-danger btn-sm" onclick="return confirm('Rejeitar este certificado?')">Rejeitar</a>
                            <a href="<?php echo $c['file_path']; ?>" target="_blank" class="btn btn-info btn-sm">Ver</a>
                        </td>
                    </tr>
                    <?php endforeach; ?>
                <?php endif; ?>
                </tbody>
            </table>
        </div>

        <!-- Aba Todas as Demandas -->
        <div class="tab-pane fade" id="todas">
            <h3>Visão Geral de Demandas</h3>
            <table class="table table-bordered table-striped">
                <thead class="table-dark">
                    <tr><th>ID</th><th>Cliente</th><th>Técnico</th><th>Serviço</th><th>Status</th><th>Valor</th></tr>
                </thead>
                <tbody>
                <?php foreach ($todas_demandas as $d): ?>
                    <tr>
                        <td>#<?php echo $d['id']; ?></td>
                        <td><?php echo htmlspecialchars($d['cliente_nome']); ?></td>
                        <td><?php echo htmlspecialchars($d['tecnico_nome'] ?? '--'); ?></td>
                        <td><?php echo htmlspecialchars($d['titulo']); ?></td>
                        <td><span class="badge bg-<?php echo $d['status'] == 'concluida' ? 'success' : ($d['status'] == 'em_andamento' ? 'warning' : 'info'); ?>"><?php echo $d['status']; ?></span></td>
                        <td>R$ <?php echo number_format($d['valor_oferecido'], 2, ',', '.'); ?></td>
                    </tr>
                <?php endforeach; ?>
                </tbody>
            </table>
        </div>
    </div>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>