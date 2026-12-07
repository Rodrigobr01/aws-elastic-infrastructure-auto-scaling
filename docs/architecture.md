# Arquitetura e decisões

| Recurso | Configuração observada |
|---|---|
| VPC | Lab VPC, 10.0.0.0/16 |
| Sub-redes do ALB e ASG | 10.0.1.0/24 (2a), 10.0.3.0/24 (2b), públicas |
| Command Host | Amazon Linux 2, AWS CLI 1.18.147, IAM Role |
| Servidor de origem | WebServer, t3.micro, Apache 2.4.71, PHP 5.4.16 |
| AMI | WebServerAMI, available |
| ALB | WebServerELB, internet-facing, IPv4, HTTP:80 |
| Target Group | webserver-app, instâncias, HTTP1, porta 80 |
| Health Check | /index.php, 200, intervalo 30s, timeout 5s, íntegro 5, não íntegro 2 |
| Launch Template | WebServerTemplate, versão 1, t3.micro, chave existente |
| ASG | WebServerASG; min 2, desired inicial 2, max 4 |
| Política | WebServerScalingPolicy, CPU média 50%, warmup 300s |
| Health checks do ASG | EC2 + ELB, tolerância 300s |
| Tags | Name=WebServer |
| Monitoramento | Métricas de grupo habilitadas; detailed monitoring posteriormente nas três instâncias |

O ALB encaminha tráfego para IPs privados dos destinos registrados pelo ASG. O Command Host administra os recursos pela CLI; não participa do tráfego da aplicação. A AMI alimenta o Launch Template; o CloudWatch fornece métricas à política de escalabilidade.

## Diferenças em relação ao roteiro didático
O roteiro solicitava sub-redes privadas para o ASG (10.0.2.0/24 e 10.0.4.0/24), modelo web-app-launch-template, grupo Web App Auto Scaling Group, tag WebApp e nenhum par de chaves no modelo. O ambiente executado seguiu os valores da tabela, comprovados pela revisão do console. A arquitetura representa a execução real, não uma reprodução literal do roteiro.
