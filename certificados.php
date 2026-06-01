<?php
session_start();
if (!isset($_SESSION['logged_in']) || $_SESSION['user_role'] !== 'technician') {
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
    die("Erro de conexão.");
}

$msg = '';
$erro = '';

if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['upload_cert'])) {
    $titulo = trim($_POST['titulo'] ?? '');
    $emissor = trim($_POST['emissor'] ?? 'Intelbras');
    $numero = trim($_POST['numero'] ?? '');

    if (empty($titulo)) {
        $erro = "O título do certificado é obrigatório.";
    } elseif (!isset($_FILES['arquivo']) || $_FILES['arquivo']['error'] !== UPLOAD_ERR_OK) {
        $erro = "Selecione um arquivo válido.";
    } else {
        $ext = strtolower(pathinfo($_FILES['arquivo']['name'], PATHINFO_EXTENSION));
        if (!in_array($ext, ['pdf', 'jpg', 'jpeg', 'png'])) {
            $erro = "Formato não permitido. Use PDF, JPG ou PNG.";
        } else {
            if (!is_dir('uploads/certificados')) mkdir('uploads/certificados', 0777, true);
            $nome = 'cert_' . time() . '_' . uniqid() . '.' . $ext;
            $destino = 'uploads/certificados/' . $nome;
            move_uploaded_file($_FILES['arquivo']['tmp_name'], $destino);

            $pdo->prepare("INSERT INTO certificates (user_id, title, issuer, certificate_number, file_path, status, created_at, updated_at) VALUES (?, ?, ?, ?, ?, 'pending', NOW(), NOW())")
                ->execute([$_SESSION['user_id'], $titulo, $emissor, $numero, $destino]);

            $msg = "Certificado enviado para análise! Aguarde aprovação do administrador.";
        }
    }
}

// Buscar certificados do técnico
$stmt = $pdo->prepare("SELECT * FROM certificates WHERE user_id = ? ORDER BY created_at DESC");
$stmt->execute([$_SESSION['user_id']]);
$certificados = $stmt->fetchAll();
?>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <title>Meus Certificados - IntelConnect Pro</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body>
<nav class="navbar navbar-dark bg-dark">
    <div class="container-fluid">
        <span class="navbar-brand"><i class="bi bi-patch-check"></i> Meus Certificados</span>
        <a href="tecnico_painel.php" class="btn btn-outline-light btn-sm">Voltar ao Painel</a>
    </div>
</nav>

<div class="container mt-4">
    <?php if ($msg): ?><div class="alert alert-success"><?php echo $msg; ?></div><?php endif; ?>
    <?php if ($erro): ?><div class="alert alert-danger"><?php echo $erro; ?></div><?php endif; ?>

    <div class="card mb-4 shadow">
        <div class="card-header bg-primary text-white">Enviar Novo Certificado</div>
        <div class="card-body">
            <form method="post" enctype="multipart/form-data">
                <div class="mb-3">
                    <label class="form-label">Título do Certificado *</label>
                    <input type="text" name="titulo" class="form-control" required placeholder="Ex: Instalador Solar Intelbras">
                </div>
                <div class="mb-3">
                    <label class="form-label">Emitente</label>
                    <input type="text" name="emissor" class="form-control" value="Intelbras" placeholder="Ex: Intelbras, SENAI, etc.">
                </div>
                <div class="mb-3">
                    <label class="form-label">Número do Certificado</label>
                    <input type="text" name="numero" class="form-control" placeholder="Opcional">
                </div>
                <div class="mb-3">
                    <label class="form-label">Arquivo (PDF, JPG, PNG) *</label>
                    <input type="file" name="arquivo" class="form-control" accept=".pdf,.jpg,.jpeg,.png" required>
                </div>
                <button type="submit" name="upload_cert" class="btn btn-primary">Enviar para Análise</button>
            </form>
        </div>
    </div>

    <h3>Meus Certificados</h3>
    <table class="table table-bordered table-striped">
        <thead class="table-dark">
            <tr><th>Título</th><th>Emitente</th><th>Número</th><th>Status</th><th>Data Envio</th><th>Arquivo</th></tr>
        </thead>
        <tbody>
        <?php if (empty($certificados)): ?>
            <tr><td colspan="6" class="text-center">Nenhum certificado enviado ainda.</td></tr>
        <?php else: ?>
            <?php foreach ($certificados as $c): ?>
            <tr>
                <td><?php echo htmlspecialchars($c['title']); ?></td>
                <td><?php echo htmlspecialchars($c['issuer']); ?></td>
                <td><?php echo htmlspecialchars($c['certificate_number'] ?? '--'); ?></td>
                <td>
                    <span class="badge bg-<?php echo $c['status'] === 'approved' ? 'success' : ($c['status'] === 'rejected' ? 'danger' : 'warning'); ?>">
                        <?php echo $c['status'] === 'approved' ? 'Aprovado' : ($c['status'] === 'rejected' ? 'Rejeitado' : 'Pendente'); ?>
                    </span>
                </td>
                <td><?php echo date('d/m/Y', strtotime($c['created_at'])); ?></td>
                <td><a href="<?php echo $c['file_path']; ?>" target="_blank" class="btn btn-sm btn-info">Visualizar</a></td>
            </tr>
            <?php endforeach; ?>
        <?php endif; ?>
        </tbody>
    </table>
</div>
</body>
</html>