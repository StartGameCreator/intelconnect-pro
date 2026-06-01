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

$demanda_id = (int)($_GET['demanda_id'] ?? 0);
$tecnico_id = $_SESSION['user_id'];

// Verificar se a demanda pertence a este técnico e está concluída
$stmt = $pdo->prepare("SELECT d.*, u.name AS cliente_nome FROM demandas d JOIN users u ON d.cliente_id = u.id WHERE d.id = ? AND d.tecnico_id = ? AND d.status = 'concluida'");
$stmt->execute([$demanda_id, $tecnico_id]);
$demanda = $stmt->fetch();

if (!$demanda) {
    die("<div class='alert alert-danger'>Acesso negado. Demanda não encontrada ou não está concluída.</div>");
}

// Verificar se já existe relatório
$stmt = $pdo->prepare("SELECT * FROM relatorios WHERE demanda_id = ?");
$stmt->execute([$demanda_id]);
$relatorio_existente = $stmt->fetch();

if ($relatorio_existente) {
    header("Location: tecnico_painel.php?msg=relatorio_ja_existe");
    exit;
}

// Salvar relatório
if ($_SERVER['REQUEST_METHOD'] === 'POST') {
    $descricao = trim($_POST['descricao_servico'] ?? '');
    $materiais = trim($_POST['materiais_utilizados'] ?? '');
    $obs = trim($_POST['observacoes'] ?? '');
    $assinatura = trim($_POST['assinatura_cliente'] ?? '');

    if (empty($descricao) || empty($assinatura)) {
        $erro = "Descrição do serviço e assinatura do cliente são obrigatórios.";
    } else {
        $pdo->prepare("INSERT INTO relatorios (demanda_id, tecnico_id, descricao_servico, materiais_utilizados, observacoes, assinatura_cliente, data_finalizacao) VALUES (?, ?, ?, ?, ?, ?, NOW())")
            ->execute([$demanda_id, $tecnico_id, $descricao, $materiais, $obs, $assinatura]);

        header("Location: tecnico_painel.php?msg=relatorio_ok");
        exit;
    }
}
?>
<!DOCTYPE html>
<html lang="pt-BR">
<head>
    <meta charset="UTF-8">
    <title>Relatório de Atendimento Técnico - RAT</title>
    <link href="https://cdn.jsdelivr.net/npm/bootstrap@5.3.0/dist/css/bootstrap.min.css" rel="stylesheet">
</head>
<body class="bg-light">
<div class="container mt-4">
    <div class="card shadow">
        <div class="card-header bg-success text-white">
            <h4>Relatório de Atendimento Técnico (RAT)</h4>
        </div>
        <div class="card-body">
            <p><strong>Demanda #<?php echo $demanda['id']; ?>:</strong> <?php echo htmlspecialchars($demanda['titulo']); ?></p>
            <p><strong>Cliente:</strong> <?php echo htmlspecialchars($demanda['cliente_nome']); ?></p>
            <p><strong>Endereço:</strong> <?php echo htmlspecialchars($demanda['endereco']); ?> - <?php echo $demanda['cidade']; ?>/<?php echo $demanda['estado']; ?></p>
            <p><strong>Data Conclusão:</strong> <?php echo date('d/m/Y H:i', strtotime($demanda['data_conclusao'])); ?></p>
            <hr>

            <?php if (isset($erro)): ?><div class="alert alert-danger"><?php echo $erro; ?></div><?php endif; ?>

            <form method="post">
                <div class="mb-3">
                    <label class="form-label fw-bold">Descrição do Serviço Realizado *</label>
                    <textarea name="descricao_servico" class="form-control" rows="5" required placeholder="Descreva detalhadamente o que foi feito..."></textarea>
                </div>
                <div class="mb-3">
                    <label class="form-label fw-bold">Materiais Utilizados</label>
                    <textarea name="materiais_utilizados" class="form-control" rows="3" placeholder="Liste os materiais, peças, equipamentos utilizados..."></textarea>
                </div>
                <div class="mb-3">
                    <label class="form-label fw-bold">Observações</label>
                    <textarea name="observacoes" class="form-control" rows="3" placeholder="Observações adicionais, pendências, recomendações..."></textarea>
                </div>
                <div class="mb-3">
                    <label class="form-label fw-bold">Assinatura do Cliente (Nome) *</label>
                    <input type="text" name="assinatura_cliente" class="form-control" required placeholder="Nome do cliente que aprovou o serviço">
                </div>
                <button type="submit" class="btn btn-success btn-lg">Gerar Relatório</button>
                <a href="tecnico_painel.php" class="btn btn-secondary btn-lg">Voltar</a>
            </form>
        </div>
    </div>
</div>
</body>
</html>