# Troubleshooting do CloudWatch

## Sintoma 1 — Scale-out não ocorria
Os dois alarmes estavam INSUFFICIENT_DATA. A política selecionava CPUUtilization10Sec, período 10s. As duas instâncias tinham Monitoring.State=disabled. A hipótese foi falta de métricas na resolução solicitada.

### Correção executada
Editar WebServerScalingPolicy e trocar para média de utilização da CPU convencional (CPUUtilization). Meta 50%, warmup 300s, scale-in habilitado. O novo AlarmHigh (60s, limite 50%) entrou em ALARM; o AlarmLow tinha limite 35%. O histórico confirmou expansão 2→3 às 00:29 UTC.

## Sintoma 2 — Scale-in demorava
Após parar o stress, CPU média de 0,2378% às 00:33 e 0,2749% às 00:38. O AlarmLow ainda estava OK e citava datapoints antigos acima de 35%. A configuração exigia 15 períodos de 60s para redução; o monitoramento básico das instâncias publicava com menor frequência. Não se presume causalidade exclusiva.

### Correção executada
```bash
aws ec2 monitor-instances --instance-ids "$INSTANCE_A" "$INSTANCE_B" "$INSTANCE_C"
aws ec2 describe-instances --instance-ids "$INSTANCE_A" "$INSTANCE_B" "$INSTANCE_C" \
  --query 'Reservations[*].Instances[*].[InstanceId,Monitoring.State]' --output table
```
Os três estados passaram de pending para enabled. Posteriormente foram observados pontos consecutivos de CPU em intervalos de 60s e o AlarmLow disparou às 00:46:54 UTC. A terceira instância foi encerrada automaticamente às 00:47:07 UTC.

## Lições aprendidas
- A coleta de métricas do grupo ASG não equivale ao Detailed Monitoring de EC2.
- Conferir métrica, período, StateReason e Cause, não apenas a capacidade atual.
- CPU média e CPU máxima são estatísticas distintas.
- Não manipular alarmes gerenciados pela política para forçar resultados.
- Incorporar Detailed Monitoring no Launch Template em futuras implantações; isso não foi realizado neste laboratório.
- Monitoramento detalhado pode gerar custos; verificar permissões e orçamento.

## Referências para estudo
- https://docs.aws.amazon.com/autoscaling/ec2/userguide/as-scaling-target-tracking.html
- https://docs.aws.amazon.com/AWSEC2/latest/UserGuide/using-cloudwatch-new.html
