<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>SecureFiles - Document Management System</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            padding: 20px;
        }
        .container {
            max-width: 1200px;
            margin: 0 auto;
        }
        .header {
            background: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 10px 40px rgba(0,0,0,0.1);
            margin-bottom: 30px;
        }
        h1 {
            color: #667eea;
            margin-bottom: 10px;
        }
        .subtitle {
            color: #666;
            font-size: 14px;
        }
        .card {
            background: white;
            padding: 30px;
            border-radius: 10px;
            box-shadow: 0 10px 40px rgba(0,0,0,0.1);
            margin-bottom: 20px;
        }
        .card h2 {
            color: #333;
            margin-bottom: 20px;
            border-bottom: 2px solid #667eea;
            padding-bottom: 10px;
        }
        .feature-grid {
            display: grid;
            grid-template-columns: repeat(auto-fit, minmax(300px, 1fr));
            gap: 20px;
            margin-top: 20px;
        }
        .feature {
            padding: 20px;
            background: #f8f9fa;
            border-radius: 5px;
            border-left: 4px solid #667eea;
        }
        .feature h3 {
            color: #667eea;
            margin-bottom: 10px;
        }
        .upload-form {
            margin: 20px 0;
        }
        input[type="file"] {
            padding: 10px;
            border: 2px dashed #667eea;
            border-radius: 5px;
            width: 100%;
            margin-bottom: 10px;
        }
        button {
            background: #667eea;
            color: white;
            padding: 12px 30px;
            border: none;
            border-radius: 5px;
            cursor: pointer;
            font-size: 16px;
            transition: background 0.3s;
        }
        button:hover {
            background: #5568d3;
        }
        .warning {
            background: #fff3cd;
            border: 1px solid #ffc107;
            color: #856404;
            padding: 15px;
            border-radius: 5px;
            margin-top: 20px;
        }
        .files-list {
            margin-top: 20px;
        }
        .file-item {
            padding: 10px;
            background: #f8f9fa;
            margin-bottom: 5px;
            border-radius: 3px;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }
        .status {
            background: #28a745;
            color: white;
            padding: 5px 10px;
            border-radius: 3px;
            font-size: 12px;
        }
        .footer {
            text-align: center;
            color: white;
            margin-top: 30px;
            font-size: 14px;
        }
    </style>
</head>
<body>
    <div class="container">
        <div class="header">
            <h1>🔒 SecureFiles Document Management</h1>
            <p class="subtitle">Enterprise-grade document storage and management solution</p>
        </div>

        <div class="card">
            <h2>📤 File Upload</h2>
            <p>Upload your documents securely to our cloud storage system.</p>
            
            <form class="upload-form" action="upload.php" method="post" enctype="multipart/form-data">
                <input type="file" name="fileToUpload" id="fileToUpload" required>
                <button type="submit">Upload Document</button>
            </form>

            <div class="warning">
                ⚠️ <strong>Demo Environment:</strong> This is a demonstration system with intentional vulnerabilities for educational purposes only.
            </div>
        </div>

        <div class="card">
            <h2>✨ Features</h2>
            <div class="feature-grid">
                <div class="feature">
                    <h3>📁 Document Storage</h3>
                    <p>Secure storage for all your important documents with easy access anytime.</p>
                </div>
                <div class="feature">
                    <h3>🔍 Quick Search</h3>
                    <p>Find your documents instantly with our powerful search functionality.</p>
                </div>
                <div class="feature">
                    <h3>👥 Team Collaboration</h3>
                    <p>Share documents with your team and collaborate in real-time.</p>
                </div>
                <div class="feature">
                    <h3>🔐 Encryption</h3>
                    <p>All documents are encrypted at rest and in transit for maximum security.</p>
                </div>
            </div>
        </div>

        <div class="card">
            <h2>📊 Recent Uploads</h2>
            <div class="files-list">
                <?php
                $uploadDir = "uploads/";
                if (is_dir($uploadDir)) {
                    $files = scandir($uploadDir);
                    $hasFiles = false;
                    foreach ($files as $file) {
                        if ($file != "." && $file != "..") {
                            $hasFiles = true;
                            echo '<div class="file-item">';
                            echo '<span>📄 ' . htmlspecialchars($file) . '</span>';
                            echo '<span class="status">Uploaded</span>';
                            echo '</div>';
                        }
                    }
                    if (!$hasFiles) {
                        echo '<p style="color: #666;">No files uploaded yet. Upload your first document above!</p>';
                    }
                } else {
                    echo '<p style="color: #666;">Upload directory not found.</p>';
                }
                ?>
            </div>
        </div>

        <div class="footer">
            <p>SecureFiles v1.0 | &copy; 2025 | For Educational Security Research Only</p>
        </div>
    </div>
</body>
</html>

