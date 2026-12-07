# Implementação passo a passo

## 1. Pré-requisitos
Ambiente AWS autorizado, VPC com duas sub-redes em AZs distintas, permissões IAM e AWS CLI configurada. No laboratório, a conexão por PuTTY ao Command Host funcionou mesmo quando inicialmente ele não aparecia no console. A autenticação usou IAM Role; não salvar chaves no repositório.

```bash
aws configure list
aws sts get-caller-identity
aws ec2 describe-key-pairs --query 'KeyPairs[*].KeyName'
```

## 2. Criar servidor e AMI
Defina as variáveis com recursos do próprio ambiente. O arquivo UserData.txt original foi fornecido pelo laboratório e não é redistribuído. Para uma demonstração independente, use scripts/user-data-example.sh em Amazon Linux 2023; ele não reproduz a aplicação de stress original.

```bash
export AWS_DEFAULT_REGION=us-west-2
# Defina KEYNAME, BASE_AMI, SG_ID, SUBNET_ID com valores reais do seu ambiente
INSTANCE_ID=$(aws ec2 run-instances --key-name "$KEYNAME" \
  --instance-type t3.micro --image-id "$BASE_AMI" \
  --user-data file://UserData.txt --security-group-ids "$SG_ID" \
  --subnet-id "$SUBNET_ID" --associate-public-ip-address \
  --tag-specifications 'ResourceType=instance,Tags=[{Key=Name,Value=WebServer}]' \
  --query 'Instances[0].InstanceId' --output text)
aws ec2 wait instance-running --instance-ids "$INSTANCE_ID"
DNS=$(aws ec2 describe-instances --instance-ids "$INSTANCE_ID" \
  --query 'Reservations[0].Instances[0].PublicDnsName' --output text)
curl -I "http://$DNS/index.php"
# Apenas após validar HTTP 200, criar a AMI
AMI_ID=$(aws ec2 create-image --name WebServerAMI --instance-id "$INSTANCE_ID" \
  --query ImageId --output text)
aws ec2 wait image-available --image-ids "$AMI_ID"
```

## 3. Target Group e ALB
No console EC2, criar target group webserver-app do tipo Instances, HTTP:80, IPv4, HTTP1, Lab VPC e health check /index.php. Não registrar instâncias manualmente. Criar ALB WebServerELB internet-facing, IPv4, duas sub-redes públicas, HTTPAccess, listener HTTP:80 encaminhando 100% ao target group. Não habilitar integrações opcionais.

Alternativa CLI (não executada no teste; exige variáveis VPC_ID, PUBLIC_SUBNET_A e PUBLIC_SUBNET_B):
```bash
TG_ARN=$(aws elbv2 create-target-group --name webserver-app --protocol HTTP \
  --port 80 --vpc-id "$VPC_ID" --target-type instance \
  --health-check-path /index.php --query 'TargetGroups[0].TargetGroupArn' --output text)
ALB_ARN=$(aws elbv2 create-load-balancer --name WebServerELB \
  --subnets "$PUBLIC_SUBNET_A" "$PUBLIC_SUBNET_B" --security-groups "$SG_ID" \
  --scheme internet-facing --type application \
  --query 'LoadBalancers[0].LoadBalancerArn' --output text)
aws elbv2 create-listener --load-balancer-arn "$ALB_ARN" --protocol HTTP --port 80 \
  --default-actions "Type=forward,TargetGroupArn=$TG_ARN"
```

## 4. Launch Template e ASG
No console, criar WebServerTemplate usando WebServerAMI, t3.micro, HTTPAccess, sem sub-rede/AZ fixa, sem novo User Data. Na execução real foi selecionada a chave vockey. Para uma nova implantação, habilitar Detailed Monitoring no modelo. Criar WebServerASG usando o modelo, duas AZs da Lab VPC, target group webserver-app, EC2 + ELB health checks, tolerância 300s, min 2, desired 2, max 4. Definir Target Tracking para CPUUtilization (métrica convencional), meta 50%, warmup 300s, scale-in habilitado. Tag Name=WebServer na execução real.

## 5. Testar e finalizar
Aguardar dois destinos healthy. Executar scripts/validate.sh com TG_ARN e ALB_DNS definidos. Na aplicação didática autorizada, iniciar stress; acompanhar alarmes e histórico. Interromper stress e aguardar redução. Não alterar a capacidade manualmente durante a validação. Guardar evidências e encerrar o laboratório pelo Vocareum. Não há confirmação de encerramento no histórico fornecido.
