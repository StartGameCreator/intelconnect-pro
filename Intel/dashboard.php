<?php
session_start();

if (!isset($_SESSION['logged_in']) || $_SESSION['logged_in'] !== true) {
    header('Location: index.php');
    exit;
}

// Redirecionar conforme o tipo de usuário
switch ($_SESSION['user_role']) {
    case 'admin':
        header('Location: admin_dashboard.php');
        exit;
    case 'technician':
        header('Location: tecnico_painel.php');
        exit;
    case 'client':
        header('Location: cliente_painel.php');
        exit;
    default:
        echo "Tipo de usuário desconhecido. Contate o suporte.";
        exit;
}
?>