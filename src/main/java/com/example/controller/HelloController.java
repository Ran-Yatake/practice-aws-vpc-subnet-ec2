package com.example.controller;

import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.RestController;
import java.time.LocalDateTime;
import java.time.format.DateTimeFormatter;

@RestController
public class HelloController {

    @GetMapping("/")
    public String index() {
        return """
                <!DOCTYPE html>
                <html>
                <head>
                    <title>Simple Spring App</title>
                    <style>
                        body {
                            font-family: Arial, sans-serif;
                            max-width: 800px;
                            margin: 50px auto;
                            padding: 20px;
                            background-color: #f5f5f5;
                        }
                        .container {
                            background: white;
                            padding: 30px;
                            border-radius: 10px;
                            box-shadow: 0 2px 10px rgba(0,0,0,0.1);
                        }
                        h1 {
                            color: #333;
                            border-bottom: 3px solid #4CAF50;
                            padding-bottom: 10px;
                        }
                        .success {
                            color: #4CAF50;
                            font-size: 1.2em;
                            margin: 20px 0;
                        }
                        .info {
                            background-color: #e8f5e9;
                            padding: 15px;
                            border-radius: 5px;
                            margin: 15px 0;
                        }
                    </style>
                </head>
                <body>
                    <div class="container">
                        <h1>🎉 Spring Boot on EC2</h1>
                        <p class="success">✅ アプリケーションは正常に動作しています!</p>
                        <div class="info">
                            <p><strong>現在時刻:</strong> """ + getCurrentTime() + """
                            </p>
                            <p><strong>サーバー:</strong> EC2 Instance on AWS VPC</p>
                            <p><strong>フレームワーク:</strong> Spring Boot 3.2.0</p>
                        </div>
                        <p>このアプリケーションは、VPCとサブネットの練習用に作成されました。</p>
                    </div>
                </body>
                </html>
                """;
    }

    @GetMapping("/api/hello")
    public ResponseMessage hello() {
        return new ResponseMessage(
            "Hello from Spring Boot on EC2!",
            getCurrentTime(),
            "success"
        );
    }

    @GetMapping("/api/health")
    public ResponseMessage health() {
        return new ResponseMessage(
            "Application is running healthy",
            getCurrentTime(),
            "healthy"
        );
    }

    private String getCurrentTime() {
        return LocalDateTime.now()
            .format(DateTimeFormatter.ofPattern("yyyy-MM-dd HH:mm:ss"));
    }

    record ResponseMessage(String message, String timestamp, String status) {}
}
