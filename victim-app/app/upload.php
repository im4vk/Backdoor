<?php
/**
 * VULNERABLE FILE UPLOAD HANDLER
 * 
 * This file contains INTENTIONAL SECURITY VULNERABILITIES for educational purposes.
 * 
 * Vulnerabilities present:
 * 1. No file type validation
 * 2. No file size restrictions
 * 3. Arbitrary file upload to web-accessible directory
 * 4. No authentication required
 * 5. Predictable file paths
 */

$target_dir = "uploads/";
$uploadOk = 1;
$message = "";
$messageType = "error";

// Create upload directory if it doesn't exist
if (!file_exists($target_dir)) {
    mkdir($target_dir, 0777, true);
}

if ($_SERVER["REQUEST_METHOD"] == "POST") {
    if (isset($_FILES["fileToUpload"])) {
        $target_file = $target_dir . basename($_FILES["fileToUpload"]["name"]);
        
        // VULNERABILITY: No file type checking
        // VULNERABILITY: No file size checking
        // VULNERABILITY: No authentication
        
        // Attempt to upload file
        if (move_uploaded_file($_FILES["fileToUpload"]["tmp_name"], $target_file)) {
            $message = "File ". htmlspecialchars(basename($_FILES["fileToUpload"]["name"])). " has been uploaded successfully.";
            $messageType = "success";
            $uploadOk = 1;
            
            // Log the upload (this creates a log that can be analyzed)
            $logEntry = date("Y-m-d H:i:s") . " - Uploaded: " . basename($_FILES["fileToUpload"]["name"]) . 
                       " - Size: " . $_FILES["fileToUpload"]["size"] . 
                       " - Type: " . $_FILES["fileToUpload"]["type"] . 
                       " - IP: " . $_SERVER['REMOTE_ADDR'] . "\n";
            file_put_contents("/var/log/apache2/uploads.log", $logEntry, FILE_APPEND);
        } else {
            $message = "Sorry, there was an error uploading your file.";
            $uploadOk = 0;
        }
    } else {
        $message = "No file was selected for upload.";
        $uploadOk = 0;
    }
}
?>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Upload Result - SecureFiles</title>
    <style>
        * { margin: 0; padding: 0; box-sizing: border-box; }
        body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: linear-gradient(135deg, #667eea 0%, #764ba2 100%);
            min-height: 100vh;
            padding: 20px;
            display: flex;
            align-items: center;
            justify-content: center;
        }
        .result-container {
            background: white;
            padding: 40px;
            border-radius: 10px;
            box-shadow: 0 10px 40px rgba(0,0,0,0.1);
            max-width: 600px;
            width: 100%;
            text-align: center;
        }
        .success {
            color: #28a745;
        }
        .error {
            color: #dc3545;
        }
        .icon {
            font-size: 64px;
            margin-bottom: 20px;
        }
        h1 {
            margin-bottom: 20px;
            color: #333;
        }
        .message {
            padding: 20px;
            border-radius: 5px;
            margin: 20px 0;
            font-size: 18px;
        }
        .success-message {
            background: #d4edda;
            border: 1px solid #c3e6cb;
            color: #155724;
        }
        .error-message {
            background: #f8d7da;
            border: 1px solid #f5c6cb;
            color: #721c24;
        }
        .btn {
            display: inline-block;
            background: #667eea;
            color: white;
            padding: 12px 30px;
            border: none;
            border-radius: 5px;
            text-decoration: none;
            margin: 10px;
            transition: background 0.3s;
        }
        .btn:hover {
            background: #5568d3;
        }
        .file-info {
            background: #f8f9fa;
            padding: 15px;
            border-radius: 5px;
            margin: 20px 0;
            text-align: left;
        }
        .file-info strong {
            color: #667eea;
        }
    </style>
</head>
<body>
    <div class="result-container">
        <?php if ($uploadOk == 1): ?>
            <div class="icon success">✅</div>
            <h1 class="success">Upload Successful!</h1>
            <div class="message success-message">
                <?php echo $message; ?>
            </div>
            <div class="file-info">
                <p><strong>File Location:</strong> <?php echo htmlspecialchars($target_file); ?></p>
                <p><strong>File Size:</strong> <?php echo isset($_FILES["fileToUpload"]) ? number_format($_FILES["fileToUpload"]["size"]) : '0'; ?> bytes</p>
                <p><strong>MIME Type:</strong> <?php echo isset($_FILES["fileToUpload"]) ? htmlspecialchars($_FILES["fileToUpload"]["type"]) : 'unknown'; ?></p>
            </div>
        <?php else: ?>
            <div class="icon error">❌</div>
            <h1 class="error">Upload Failed</h1>
            <div class="message error-message">
                <?php echo $message; ?>
            </div>
        <?php endif; ?>
        
        <a href="index.php" class="btn">Back to Home</a>
        <a href="uploads/" class="btn">View Uploads</a>
    </div>
</body>
</html>

