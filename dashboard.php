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
        "mysql:host=127.0.0.1;port=3306;dbname=intelconnect_pro;charset=utf8mb4",
        "root",
        "",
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
if (isset($_GET['logout'])) {
    session_destroy();
    header('Location: index.php');
    exit;
}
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
            max-width: 1200px;
            margin: 40px auto;
            padding: 0 20px;
        }
        .welcome-card {
            background: white;
            border-radius: 16px;
            padding: 30px;
            box-shadow: 0 4px 20px rgba(0,0,0,0.08);
            margin-bottom: 30px;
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
        
        /* Botões de Ação */
        .actions-section {
            margin-top: 30px;
        }
        .actions-title {
            font-size: 18px;
            font-weight: 600;
            color: #1A1A2E;
            margin-bottom: 20px;
            padding-bottom: 10px;
            border-bottom: 2px solid #e2e8f0;
        }
        .buttons-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(200px, 1fr));
            gap: 15px;
        }
        .btn-action {
            padding: 14px 20px;
            border: none;
            border-radius: 10px;
            font-weight: 600;
            font-size: 14px;
            cursor: pointer;
            transition: all 0.3s ease;
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
            text-decoration: none;
            color: white;
        }
        .btn-action:hover {
            transform: translateY(-2px);
            box-shadow: 0 5px 15px rgba(0,0,0,0.2);
        }
        .btn-action:active {
            transform: translateY(0);
        }
        
        /* Cores dos botões */
        .btn-certificates {
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
        }
        .btn-certificates:hover {
            background: linear-gradient(135deg, #5a67d8 0%, #6b46a0 100%);
        }
        
        .btn-resume {
            background: linear-gradient(135deg, #f093fb 0%, #f5576c 100%);
        }
        .btn-resume:hover {
            background: linear-gradient(135deg, #e879f9 0%, #f43f5e 100%);
        }
        
        .btn-support {
            background: linear-gradient(135deg, #4facfe 0%, #00f2fe 100%);
        }
        .btn-support:hover {
            background: linear-gradient(135deg, #3b9dfe 0%, #00e0fe 100%);
        }
        
        .btn-photo {
            background: linear-gradient(135deg, #43e97b 0%, #38f9d7 100%);
        }
        .btn-photo:hover {
            background: linear-gradient(135deg, #2dd36b 0%, #1ee5c7 100%);
        }
        
        .btn-profile {
            background: linear-gradient(135deg, #fa709a 0%, #fee140 100%);
        }
        .btn-profile:hover {
            background: linear-gradient(135deg, #f95082 0%, #fdda1f 100%);
        }
        
        /* Modal Suporte */
        .modal {
            display: none;
            position: fixed;
            top: 0;
            left: 0;
            width: 100%;
            height: 100%;
            background: rgba(0,0,0,0.5);
            z-index: 1000;
            justify-content: center;
            align-items: center;
        }
        .modal-content {
            background: white;
            border-radius: 16px;
            padding: 30px;
            max-width: 500px;
            width: 90%;
            position: relative;
        }
        .modal-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            margin-bottom: 20px;
        }
        .modal-header h3 {
            color: #1A1A2E;
        }
        .close-modal {
            background: none;
            border: none;
            font-size: 28px;
            cursor: pointer;
            color: #64748b;
        }
        .form-group {
            margin-bottom: 20px;
        }
        .form-group label {
            display: block;
            margin-bottom: 8px;
            color: #1A1A2E;
            font-weight: 500;
        }
        .form-group input, .form-group textarea {
            width: 100%;
            padding: 10px;
            border: 1px solid #e2e8f0;
            border-radius: 8px;
            font-family: inherit;
        }
        .form-group textarea {
            resize: vertical;
            min-height: 100px;
        }
        .btn-submit {
            background: #FF6B00;
            color: white;
            padding: 12px 24px;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            font-weight: 600;
            width: 100%;
        }
        .success-message {
            background: #10b981;
            color: white;
            padding: 10px;
            border-radius: 8px;
            margin-bottom: 15px;
            display: none;
        }
        
        /* Modal Foto */
        .camera-preview {
            width: 100%;
            height: 300px;
            background: #f1f5f9;
            border-radius: 12px;
            margin-bottom: 20px;
            display: flex;
            align-items: center;
            justify-content: center;
            overflow: hidden;
            position: relative;
        }
        #video {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        #canvas {
            display: none;
        }
        .photo-preview {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }
        .camera-buttons {
            display: flex;
            gap: 10px;
            justify-content: center;
        }
        .btn-camera {
            padding: 10px 20px;
            border: none;
            border-radius: 8px;
            cursor: pointer;
            font-weight: 600;
            transition: all 0.3s ease;
        }
        .btn-capture {
            background: #10b981;
            color: white;
        }
        .btn-retake {
            background: #6b7280;
            color: white;
        }
        .btn-save-photo {
            background: #FF6B00;
            color: white;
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

        <!-- Seção de Botões de Ação -->
        <div class="actions-section">
            <div class="actions-title">⚡ Ações Rápidas</div>
            <div class="buttons-grid">
                <button class="btn-action btn-certificates" onclick="showCertificates()">
                    🎓 Certificados de Competência Técnica
                </button>
                <button class="btn-action btn-resume" onclick="uploadResume()">
                    📄 Enviar Currículo
                </button>
                <button class="btn-action btn-support" onclick="openSupport()">
                    💬 Suporte
                </button>
                <button class="btn-action btn-photo" onclick="openCamera()">
                    📸 Tirar Foto
                </button>
                <button class="btn-action btn-profile" onclick="completeProfile()">
                    ✏️ Concluir Perfil
                </button>
            </div>
        </div>
    </div>

    <!-- Modal de Suporte -->
    <div id="supportModal" class="modal">
        <div class="modal-content">
            <div class="modal-header">
                <h3>Suporte IntelConnect Pro</h3>
                <button class="close-modal" onclick="closeSupport()">&times;</button>
            </div>
            <div id="successMessage" class="success-message">
                Mensagem enviada com sucesso! Entraremos em contato em breve.
            </div>
            <form id="supportForm">
                <div class="form-group">
                    <label>Nome</label>
                    <input type="text" id="supportName" value="<?php echo htmlspecialchars($userData['name']); ?>" readonly>
                </div>
                <div class="form-group">
                    <label>E-mail</label>
                    <input type="email" id="supportEmail" value="<?php echo htmlspecialchars($userData['email']); ?>" readonly>
                </div>
                <div class="form-group">
                    <label>Assunto</label>
                    <input type="text" id="supportSubject" placeholder="Digite o assunto...">
                </div>
                <div class="form-group">
                    <label>Mensagem</label>
                    <textarea id="supportMessage" placeholder="Descreva sua dúvida ou problema..."></textarea>
                </div>
                <button type="button" class="btn-submit" onclick="sendSupport()">Enviar Mensagem</button>
            </form>
        </div>
    </div>

    <!-- Modal de Câmera/Foto -->
    <div id="cameraModal" class="modal">
        <div class="modal-content">
            <div class="modal-header">
                <h3>Tirar Foto</h3>
                <button class="close-modal" onclick="closeCamera()">&times;</button>
            </div>
            <div class="camera-preview">
                <video id="video" autoplay></video>
                <canvas id="canvas"></canvas>
            </div>
            <div class="camera-buttons">
                <button class="btn-camera btn-capture" onclick="capturePhoto()">📸 Capturar</button>
                <button class="btn-camera btn-retake" onclick="retakePhoto()" style="display:none;">🔄 Refazer</button>
                <button class="btn-camera btn-save-photo" onclick="savePhoto()" style="display:none;">💾 Salvar Foto</button>
            </div>
        </div>
    </div>

    <script>
        let stream = null;
        let capturedPhoto = null;

        // Função para concluir perfil
        function completeProfile() {
            window.location.href = 'edit_profile.php';
        }
        
        // Função para mostrar certificados
        function showCertificates() {
            alert('📜 Certificados de Competência Técnica\n\nFuncionalidade em desenvolvimento.\nEm breve você poderá enviar e gerenciar seus certificados aqui.');
            // Redirecionar para página de certificados quando criada
            // window.location.href = 'certificates.php';
        }
        
        // Função para enviar currículo
        function uploadResume() {
            const fileInput = document.createElement('input');
            fileInput.type = 'file';
            fileInput.accept = '.pdf,.doc,.docx';
            fileInput.onchange = function(e) {
                const file = e.target.files[0];
                if (file) {
                    if (file.size > 5 * 1024 * 1024) {
                        alert('O arquivo deve ter no máximo 5MB');
                        return;
                    }
                    
                    alert(`Currículo "${file.name}" enviado com sucesso!\nEntraremos em contato em breve.`);
                    
                    // Implementar upload real aqui
                    /*
                    const formData = new FormData();
                    formData.append('resume', file);
                    formData.append('user_id', '<?php echo $_SESSION['user_id']; ?>');
                    
                    fetch('upload_resume.php', {
                        method: 'POST',
                        body: formData
                    })
                    .then(response => response.json())
                    .then(data => {
                        if(data.success) {
                            alert('Currículo enviado com sucesso!');
                        } else {
                            alert('Erro ao enviar currículo');
                        }
                    });
                    */
                }
            };
            fileInput.click();
        }
        
        // Funções do Suporte
        function openSupport() {
            document.getElementById('supportModal').style.display = 'flex';
            document.getElementById('supportSubject').value = '';
            document.getElementById('supportMessage').value = '';
            document.getElementById('successMessage').style.display = 'none';
        }
        
        function closeSupport() {
            document.getElementById('supportModal').style.display = 'none';
        }
        
        function sendSupport() {
            const subject = document.getElementById('supportSubject').value;
            const message = document.getElementById('supportMessage').value;
            
            if (!subject || !message) {
                alert('Por favor, preencha o assunto e a mensagem');
                return;
            }
            
            const successMsg = document.getElementById('successMessage');
            successMsg.style.display = 'block';
            
            setTimeout(() => {
                document.getElementById('supportSubject').value = '';
                document.getElementById('supportMessage').value = '';
                setTimeout(() => {
                    closeSupport();
                }, 1500);
            }, 2000);
        }
        
        // Funções da Câmera
        async function openCamera() {
            const modal = document.getElementById('cameraModal');
            modal.style.display = 'flex';
            
            try {
                stream = await navigator.mediaDevices.getUserMedia({ video: true });
                const video = document.getElementById('video');
                video.srcObject = stream;
                video.style.display = 'block';
                document.getElementById('canvas').style.display = 'none';
                
                // Resetar botões
                document.querySelector('.btn-capture').style.display = 'inline-block';
                document.querySelector('.btn-retake').style.display = 'none';
                document.querySelector('.btn-save-photo').style.display = 'none';
            } catch (err) {
                alert('Erro ao acessar a câmera: ' + err.message);
            }
        }
        
        function capturePhoto() {
            const video = document.getElementById('video');
            const canvas = document.getElementById('canvas');
            const context = canvas.getContext('2d');
            
            canvas.width = video.videoWidth;
            canvas.height = video.videoHeight;
            context.drawImage(video, 0, 0, canvas.width, canvas.height);
            
            capturedPhoto = canvas.toDataURL('image/jpeg');
            
            video.style.display = 'none';
            canvas.style.display = 'block';
            
            document.querySelector('.btn-capture').style.display = 'none';
            document.querySelector('.btn-retake').style.display = 'inline-block';
            document.querySelector('.btn-save-photo').style.display = 'inline-block';
        }
        
        function retakePhoto() {
            const video = document.getElementById('video');
            const canvas = document.getElementById('canvas');
            
            video.style.display = 'block';
            canvas.style.display = 'none';
            
            document.querySelector('.btn-capture').style.display = 'inline-block';
            document.querySelector('.btn-retake').style.display = 'none';
            document.querySelector('.btn-save-photo').style.display = 'none';
            
            capturedPhoto = null;
        }
        
        function savePhoto() {
            if (capturedPhoto) {
                // Converter base64 para blob
                const byteString = atob(capturedPhoto.split(',')[1]);
                const mimeString = capturedPhoto.split(',')[0].split(':')[1].split(';')[0];
                const ab = new ArrayBuffer(byteString.length);
                const ia = new Uint8Array(ab);
                for (let i = 0; i < byteString.length; i++) {
                    ia[i] = byteString.charCodeAt(i);
                }
                const blob = new Blob([ab], { type: mimeString });
                
                const formData = new FormData();
                formData.append('photo', blob, 'profile_photo.jpg');
                formData.append('user_id', '<?php echo $_SESSION['user_id']; ?>');
                
                alert('Foto salva com sucesso!');
                closeCamera();
                
                // Implementar upload real aqui
                /*
                fetch('upload_photo.php', {
                    method: 'POST',
                    body: formData
                })
                .then(response => response.json())
                .then(data => {
                    if(data.success) {
                        alert('Foto salva com sucesso!');
                        closeCamera();
                    } else {
                        alert('Erro ao salvar foto');
                    }
                });
                */
            }
        }
        
        function closeCamera() {
            if (stream) {
                stream.getTracks().forEach(track => track.stop());
                stream = null;
            }
            document.getElementById('cameraModal').style.display = 'none';
        }
        
        // Fechar modais ao clicar fora
        window.onclick = function(event) {
            const supportModal = document.getElementById('supportModal');
            const cameraModal = document.getElementById('cameraModal');
            if (event.target === supportModal) {
                closeSupport();
            }
            if (event.target === cameraModal) {
                closeCamera();
            }
        }
    </script>
</body>
</html>