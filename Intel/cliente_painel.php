<?php
session_start();
if (!isset($_SESSION['logged_in']) || $_SESSION['user_role'] !== 'client') {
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

$cliente_id = $_SESSION['user_id'];
$msg = '';
$erro = '';

// SOLICITAR SERVIÇO
if ($_SERVER['REQUEST_METHOD'] === 'POST' && isset($_POST['solicitar'])) {
    $titulo = trim($_POST['titulo'] ?? '');
    $descricao = trim($_POST['descricao'] ?? '');
    $categoria = $_POST['categoria'] ?? '';
    $endereco = trim($_POST['endereco'] ?? '');
    $cidade = trim($_POST['cidade'] ?? '');
    $estado = strtoupper(trim($_POST['estado'] ?? ''));
    $valor = (float)str_replace(',', '.', str_replace('.', '', $_POST['valor_oferecido'] ?? '0'));

    if (empty($titulo) || empty($descricao) || empty($endereco) || $valor <= 0) {
        $erro = "Preencha todos os campos obrigatórios.";
    } else {
        $pdo->prepare("INSERT INTO demandas (cliente_id, titulo, descricao, categoria, endereco, cidade, estado, valor_oferecido, status, data_solicitacao) VALUES (?, ?, ?, ?, ?, ?, ?, ?, 'pendente', NOW())")
            ->execute([$cliente_id, $titulo, $descricao, $categoria, $endereco, $cidade, $estado, $valor]);
        $msg = "Solicitação enviada! Um administrador vai atribuir um técnico.";
    }
}

// AVALIAR TÉCNICO
if (isset($_POST['avaliar'])) {
    $tecnico_id = (int)$_POST['tecnico_id'];
    $demanda_id = (int)$_POST['demanda_id'];
    $nota = (int)$_POST['nota'];
    $comentario = trim($_POST['comentario'] ?? '');

    if ($nota >= 1 && $nota <= 5 && $tecnico_id > 0) {
        $pdo->prepare("INSERT INTO reviews (technician_id, client_id, quality_rating, service_rating, deadline_rating, organization_rating, knowledge_rating, comment, created_at, updated_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, NOW(), NOW())")
            ->execute([$tecnico_id, $cliente_id, $nota, $nota, $nota, $nota, $nota, $comentario]);
        $msg = "Avaliação enviada com sucesso! Obrigado.";
    }
}

// Minhas demandas
$stmt = $pdo->prepare("SELECT d.*, u.name AS tecnico_nome FROM demandas d LEFT JOIN users u ON d.tecnico_id = u.id WHERE d.cliente_id = ? ORDER BY d.data_solicitacao DESC");
$stmt->execute([$cliente_id]);
$demandas = $stmt->fetchAll();
?>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <title>Painel Cliente - IntelConnect Pro</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootstrap-icons@1.11.3/font/bootstrap-icons.min.css">
</head>
<body>
<nav class="navbar navbar-dark bg-dark">
    <div class="container-fluid">
        <span class="navbar-brand"><i class="bi bi-house"></i> Painel Cliente - <?php echo htmlspecialchars($_SESSION['user_name']); ?></span>
        <a href="logout.php" class="btn btn-outline-light btn-sm">Sair</a>
    </div>
</nav>

<div class="container mt-4">
    <?php if ($msg): ?><div class="alert alert-success"><?php echo $msg; ?></div><?php endif; ?>
    <?php if ($erro): ?><div class="alert alert-danger"><?php echo $erro; ?></div><?php endif; ?>

    <!-- Formulário de solicitação -->
    <div class="card mb-4 shadow">
        <div class="card-header bg-primary text-white"><h5>Solicitar Novo Serviço</h5></div>
        <div class="card-body">
            <form method="post">
                <div class="row">
                    <div class="col-md-6 mb-3">
                        <label class="form-label">Título do Serviço *</label>
                        <input type="text" name="titulo" class="form-control" required placeholder="Ex: Instalação de painel solar">
                    </div>
                    <div class="col-md-6 mb-3">
                        <label class="form-label">Categoria</label>
                        <select name="categoria" class="form-select">
                            <option value="Energia Solar">Energia Solar</option>
                            <option value="CFTV">CFTV</option>
                            <option value="Automação Residencial">Automação Residencial</option>
                            <option value="Controle de Acesso">Controle de Acesso</option>
                            <option value="Redes">Redes</option>
                            <option value="Alarmes">Alarmes</option>
                            <option value="Interfonia">Interfonia</option>
                            <option value="Smart Home">Smart Home</option>
                            <option value="Cabeamento Estruturado">Cabeamento Estruturado</option>
                        </select>
                    </div>
                </div>
                <div class="mb-3">
                    <label class="form-label">Descrição do Serviço *</label>
                    <textarea name="descricao" class="form-control" rows="3" required placeholder="Descreva o serviço que precisa..."></textarea>
                </div>
                <div class="row">
                    <div class="col-md-8 mb-3">
                        <label class="form-label">Endereço *</label>
                        <input type="text" name="endereco" class="form-control" required placeholder="Rua, número, bairro">
                    </div>
                    <div class="col-md-4 mb-3">
                        <label class="form-label">Cidade *</label>
                        <input type="text" name="cidade" class="form-control" required>
                    </div>
                </div>
                <div class="row">
                    <div class="col-md-2 mb-3">
                        <label class="form-label">Estado</label>
                        <input type="text" name="estado" class="form-control" maxlength="2" placeholder="UF">
                    </div>
                    <div class="col-md-4 mb-3">
                        <label class="form-label">Valor Oferecido (R$) *</label>
                        <input type="text" name="valor_oferecido" class="form-control" required placeholder="Ex: 1500.00">
                    </div>
                </div>
                <button type="submit" name="solicitar" class="btn btn-primary btn-lg">Enviar Solicitação</button>
            </form>
        </div>
    </div>

    <!-- Minhas demandas -->
    <h2>Minhas Demandas</h2>
    <?php if (empty($demandas)): ?>
        <div class="alert alert-info">Você ainda não tem solicitações.</div>
    <?php endif; ?>

    <?php foreach ($demandas as $d): ?>
    <div class="card mb-3 shadow-sm">
        <div class="card-header d-flex justify-content-between">
            <strong>#<?php echo $d['id']; ?> - <?php echo htmlspecialchars($d['titulo']); ?></strong>
            <span class="badge bg-<?php echo $d['status'] === 'concluida' ? 'success' : 'info'; ?>"><?php echo $d['status']; ?></span>
        </div>
        <div class="card-body">
            <p><strong>Técnico:</strong> <?php echo htmlspecialchars($d['tecnico_nome'] ?? 'Aguardando atribuição'); ?></p>
            <p><strong>Valor Oferecido:</strong> R$ <?php echo number_format($d['valor_oferecido'], 2, ',', '.'); ?></p>
            <?php if ($d['valor_contraproposta']): ?>
                <p><strong>Contraproposta do Técnico:</strong> R$ <?php echo number_format($d['valor_contraproposta'], 2, ',', '.'); ?></p>
            <?php endif; ?>

            <?php if ($d['status'] === 'concluida' && $d['tecnico_id']): ?>
                <button class="btn btn-warning" data-bs-toggle="modal" data-bs-target="#avaliarModal<?php echo $d['id']; ?>">
                    <i class="bi bi-star"></i> Avaliar Técnico
                </button>

                <!-- Modal Avaliar -->
                <div class="modal fade" id="avaliarModal<?php echo $d['id']; ?>" tabindex="-1">
                    <div class="modal-dialog">
                        <div class="modal-content">
                            <form method="post">
                                <div class="modal-header"><h5>Avaliar Técnico</h5></div>
                                <div class="modal-body">
                                    <input type="hidden" name="tecnico_id" value="<?php echo $d['tecnico_id']; ?>">
                                    <input type="hidden" name="demanda_id" value="<?php echo $d['id']; ?>">
                                    <label class="form-label">Nota (1 a 5)</label>
                                    <input type="number" name="nota" min="1" max="5" class="form-control mb-2" required>
                                    <label class="form-label">Comentário</label>
                                    <textarea name="comentario" class="form-control" rows="3"></textarea>
                                </div>
                                <div class="modal-footer">
                                    <button type="submit" name="avaliar" class="btn btn-primary">Enviar Avaliação</button>
                                </div>
                            </form>
                        </div>
                    </div>
                </div>
            <?php endif; ?>
        </div>
    </div>
    <?php endforeach; ?>
</div>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/js/bootstrap.bundle.min.js"></script>
</body>
</html>