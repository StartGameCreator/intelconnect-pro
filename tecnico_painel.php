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
    die("Erro de conexão: " . $e->getMessage());
}

$tecnico_id = $_SESSION['user_id'];
$msg = '';

// CHECK-IN
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['checkin'])) {
    $demanda_id = (int)$_POST['demanda_id'];
    $pdo->prepare("UPDATE demandas SET status = 'checkin', data_checkin = NOW() WHERE id = ? AND tecnico_id = ? AND status = 'encaminhada'")
        ->execute([$demanda_id, $tecnico_id]);
    $pdo->prepare("INSERT INTO historico_status (demanda_id, status, usuario_id, data_registro) VALUES (?, 'checkin', ?, NOW())")
        ->execute([$demanda_id, $tecnico_id]);
    $msg = "Check-in registrado! Você chegou ao local.";
}

// INICIAR SERVIÇO
if (isset($_POST['iniciar'])) {
    $demanda_id = (int)$_POST['demanda_id'];
    $pdo->prepare("UPDATE demandas SET status = 'em_andamento' WHERE id = ? AND tecnico_id = ? AND status = 'checkin'")
        ->execute([$demanda_id, $tecnico_id]);
    $pdo->prepare("INSERT INTO historico_status (demanda_id, status, usuario_id, data_registro) VALUES (?, 'em_andamento', ?, NOW())")
        ->execute([$demanda_id, $tecnico_id]);
    $msg = "Serviço iniciado!";
}

// CONCLUIR (redireciona para relatório)
if (isset($_POST['concluir'])) {
    $demanda_id = (int)$_POST['demanda_id'];
    $pdo->prepare("UPDATE demandas SET status = 'concluida', data_conclusao = NOW() WHERE id = ? AND tecnico_id = ? AND status = 'em_andamento'")
        ->execute([$demanda_id, $tecnico_id]);
    $pdo->prepare("INSERT INTO historico_status (demanda_id, status, usuario_id, data_registro) VALUES (?, 'concluida', ?, NOW())")
        ->execute([$demanda_id, $tecnico_id]);
    header("Location: relatorio.php?demanda_id=" . $demanda_id);
    exit;
}

// UPLOAD DE MÍDIA (FOTO/VÍDEO)
if (isset($_POST['upload_midia'])) {
    $demanda_id = (int)$_POST['demanda_id'];
    $tipo = in_array($_POST['tipo'], ['foto', 'video']) ? $_POST['tipo'] : 'foto';
    $legenda = trim($_POST['legenda'] ?? '');

    if (isset($_FILES['arquivo']) && $_FILES['arquivo']['error'] === UPLOAD_ERR_OK) {
        $ext = strtolower(pathinfo($_FILES['arquivo']['name'], PATHINFO_EXTENSION));
        $permitidas = ['jpg', 'jpeg', 'png', 'gif', 'mp4', 'mov', 'avi'];

        if (in_array($ext, $permitidas)) {
            if (!is_dir('uploads')) mkdir('uploads', 0777, true);
            $nome = time() . '_' . uniqid() . '.' . $ext;
            $destino = 'uploads/' . $nome;
            move_uploaded_file($_FILES['arquivo']['tmp_name'], $destino);

            $pdo->prepare("INSERT INTO midias_servico (demanda_id, tipo, arquivo, legenda, data_upload) VALUES (?, ?, ?, ?, NOW())")
                ->execute([$demanda_id, $tipo, $destino, $legenda]);
            $msg = "Mídia enviada com sucesso!";
        } else {
            $msg = "Formato de arquivo não permitido.";
        }
    }
}

// CONTRAPROPOSTA
if (isset($_POST['contraproposta'])) {
    $demanda_id = (int)$_POST['demanda_id'];
    $valor = (float)str_replace(',', '.', str_replace('.', '', $_POST['valor']));
    $justificativa = trim($_POST['justificativa'] ?? '');

    if ($valor > 0) {
        $pdo->prepare("INSERT INTO contrapropostas (demanda_id, tecnico_id, valor, justificativa, data_envio) VALUES (?, ?, ?, ?, NOW())")
            ->execute([$demanda_id, $tecnico_id, $valor, $justificativa]);
        $pdo->prepare("UPDATE demandas SET valor_contraproposta = ? WHERE id = ?")
            ->execute([$valor, $demanda_id]);
        $msg = "Contraproposta enviada!";
    }
}

// Buscar minhas demandas
$stmt = $pdo->prepare("SELECT * FROM demandas WHERE tecnico_id = ? ORDER BY data_solicitacao DESC");
$stmt->execute([$tecnico_id]);
$demandas = $stmt->fetchAll();
?>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <title>Painel Técnico - IntelConnect Pro</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
</head>
<body>
<nav class="navbar navbar-dark bg-dark">
    <div class="container-fluid">
        <span class="navbar-brand"><i class="bi bi-tools"></i> Painel Técnico - <?php echo htmlspecialchars($_SESSION['user_name']); ?></span>
        <div>
            <a href="certificados.php" class="btn btn-outline-info btn-sm me-2"><i class="bi bi-patch-check"></i> Certificados</a>
            <a href="logout.php" class="btn btn-outline-light btn-sm">Sair</a>
        </div>
    </div>
</nav>

<div class="container mt-4">
    <h2>Minhas Demandas</h2>
    <?php if ($msg): ?><div class="alert alert-info"><?php echo $msg; ?></div><?php endif; ?>

    <?php if (empty($demandas)): ?>
        <div class="alert alert-warning">Nenhuma demanda atribuída a você ainda.</div>
    <?php endif; ?>

    <?php foreach ($demandas as $d): ?>
    <div class="card mb-4 shadow-sm">
        <div class="card-header d-flex justify-content-between align-items-center">
            <strong>#<?php echo $d['id']; ?> - <?php echo htmlspecialchars($d['titulo']); ?></strong>
            <span class="badge bg-<?php
                echo match($d['status']) {
                    'pendente' => 'secondary',
                    'encaminhada' => 'info',
                    'checkin' => 'primary',
                    'em_andamento' => 'warning',
                    'concluida' => 'success',
                    'cancelada' => 'danger',
                    default => 'dark'
                };
            ?>"><?php echo ucfirst(str_replace('_', ' ', $d['status'])); ?></span>
        </div>
        <div class="card-body">
            <p><strong>Descrição:</strong> <?php echo nl2br(htmlspecialchars($d['descricao'])); ?></p>
            <p><strong>Endereço:</strong> <?php echo htmlspecialchars($d['endereco']); ?> - <?php echo $d['cidade']; ?>/<?php echo $d['estado']; ?></p>
            <p><strong>Valor Oferecido:</strong> R$ <?php echo number_format($d['valor_oferecido'], 2, ',', '.'); ?></p>
            <?php if ($d['valor_contraproposta']): ?>
                <p><strong>Sua Contraproposta:</strong> R$ <?php echo number_format($d['valor_contraproposta'], 2, ',', '.'); ?></p>
            <?php endif; ?>

            <!-- Botões de ação conforme status -->
            <div class="btn-group mb-2">
                <?php if ($d['status'] === 'encaminhada'): ?>
                    <form method="post" class="me-1">
                        <input type="hidden" name="demanda_id" value="<?php echo $d['id']; ?>">
                        <button type="submit" name="checkin" class="btn btn-success"><i class="bi bi-geo-alt"></i> Cheguei ao Local</button>
                    </form>
                <?php elseif ($d['status'] === 'checkin'): ?>
                    <form method="post" class="me-1">
                        <input type="hidden" name="demanda_id" value="<?php echo $d['id']; ?>">
                        <button type="submit" name="iniciar" class="btn btn-warning"><i class="bi bi-play-circle"></i> Iniciar Serviço</button>
                    </form>
                <?php elseif ($d['status'] === 'em_andamento'): ?>
                    <form method="post" class="me-1">
                        <input type="hidden" name="demanda_id" value="<?php echo $d['id']; ?>">
                        <button type="submit" name="concluir" class="btn btn-danger"><i class="bi bi-check-circle"></i> Concluir Serviço</button>
                    </form>
                <?php endif; ?>
            </div>

            <!-- Contraproposta (se não concluída) -->
            <?php if (!in_array($d['status'], ['concluida', 'cancelada'])): ?>
                <button class="btn btn-outline-warning btn-sm me-1" data-bs-toggle="modal" data-bs-target="#contrapropostaModal<?php echo $d['id']; ?>">
                    <i class="bi bi-cash-coin"></i> Contraproposta
                </button>
            <?php endif; ?>

            <!-- Upload mídia -->
            <button class="btn btn-outline-info btn-sm" data-bs-toggle="modal" data-bs-target="#midiaModal<?php echo $d['id']; ?>">
                <i class="bi bi-camera"></i> Enviar Foto/Vídeo
            </button>

            <!-- Galeria de mídias -->
            <div class="mt-3">
                <?php
                $midias = $pdo->prepare("SELECT * FROM midias_servico WHERE demanda_id = ? ORDER BY data_upload DESC");
                $midias->execute([$d['id']]);
                $midias_list = $midias->fetchAll();
                ?>
                <?php if (!empty($midias_list)): ?>
                    <h6>Mídias do serviço:</h6>
                    <div class="d-flex flex-wrap gap-2">
                    <?php foreach ($midias_list as $m): ?>
                        <?php if ($m['tipo'] === 'foto'): ?>
                            <a href="<?php echo $m['arquivo']; ?>" target="_blank">
                                <img src="<?php echo $m['arquivo']; ?>" width="100" height="100" class="rounded border" style="object-fit: cover;" title="<?php echo htmlspecialchars($m['legenda']); ?>">
                            </a>
                        <?php else: ?>
                            <video width="150" height="100" controls class="rounded border">
                                <source src="<?php echo $m['arquivo']; ?>" type="video/mp4">
                            </video>
                        <?php endif; ?>
                    <?php endforeach; ?>
                    </div>
                <?php endif; ?>
            </div>
        </div>
    </div>

    <!-- Modal Contraproposta -->
    <div class="modal fade" id="contrapropostaModal<?php echo $d['id']; ?>" tabindex="-1">
        <div class="modal-dialog">
            <div class="modal-content">
                <form method="post">
                    <div class="modal-header">
                        <h5 class="modal-title">Contraproposta de Valor</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <input type="hidden" name="demanda_id" value="<?php echo $d['id']; ?>">
                        <div class="mb-3">
                            <label class="form-label">Valor que você cobra (R$)</label>
                            <input type="text" name="valor" class="form-control" required placeholder="Ex: 1500.00">
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Justificativa</label>
                            <textarea name="justificativa" class="form-control" rows="3" placeholder="Explique o motivo do valor..."></textarea>
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="submit" name="contraproposta" class="btn btn-primary">Enviar Contraproposta</button>
                    </div>
                </form>
            </div>
        </div>
    </div>

    <!-- Modal Upload Mídia -->
    <div class="modal fade" id="midiaModal<?php echo $d['id']; ?>" tabindex="-1">
        <div class="modal-dialog">
            <div class="modal-content">
                <form method="post" enctype="multipart/form-data">
                    <div class="modal-header">
                        <h5 class="modal-title">Enviar Mídia</h5>
                        <button type="button" class="btn-close" data-bs-dismiss="modal"></button>
                    </div>
                    <div class="modal-body">
                        <input type="hidden" name="demanda_id" value="<?php echo $d['id']; ?>">
                        <div class="mb-3">
                            <label class="form-label">Tipo</label>
                            <select name="tipo" class="form-select" required>
                                <option value="foto">Foto</option>
                                <option value="video">Vídeo</option>
                            </select>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Arquivo</label>
                            <input type="file" name="arquivo" class="form-control" accept="image/*,video/*" required>
                        </div>
                        <div class="mb-3">
                            <label class="form-label">Legenda (opcional)</label>
                            <input type="text" name="legenda" class="form-control" placeholder="Descreva a mídia...">
                        </div>
                    </div>
                    <div class="modal-footer">
                        <button type="submit" name="upload_midia" class="btn btn-info">Enviar</button>
                    </div>
                </form>
            </div>
        </div>
    </div>
    <?php endforeach; ?>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>