# AWS Elastic Infrastructure | EC2 Auto Scaling

**Projeto de portfólio — Rodrigo Pereira Brizola**  
AWS re/Start • Escola da Nuvem • Laboratório Linux • 06–07/12/2026 (UTC)

Implementação e validação de uma infraestrutura web elástica em duas zonas de disponibilidade, utilizando EC2, AMI personalizada, Application Load Balancer, Auto Scaling e CloudWatch.

## Resultados comprovados

| Indicador | Resultado observado |
|---|---|
| Capacidade inicial | 2 instâncias |
| Scale-out automático | 2 → 3 (+50%) |
| Scale-in automático | 3 → 2 |
| Capacidade máxima configurada | 4 (não atingida no teste documentado) |
| CPU média alvo | 50% |
| Pico de CPU observado | 100% (máximo, não média) |
| Aplicação via ALB | HTTP 200 OK antes da expansão |
| Destinos íntegros após expansão | 3/3 |
| Região | us-west-2 |
| Zonas | us-west-2a e us-west-2b |

![Arquitetura implementada](architecture/architecture.svg)

## Diferencial técnico

O teste inicial não expandia porque a política usava CPUUtilization10Sec e os alarmes permaneciam sem dados suficientes. A substituição pela métrica CPUUtilization permitiu o scale-out. A ativação posterior do monitoramento detalhado nas três instâncias antecedeu a redução automática. O histórico de atividades confirma que ambas as ações foram disparadas pela política, não por ajuste manual.

![Capacidade desejada observada](architecture/scaling.svg)

## Tecnologias

- Linux, Bash, AWS CLI, IAM Role
- Amazon EC2, AMI, Launch Template, VPC
- Application Load Balancer e Target Group
- EC2 Auto Scaling, Target Tracking, Amazon CloudWatch
- Apache, PHP e aplicação didática de stress

## Documentação e reprodução

- [Implementação passo a passo](docs/deployment.md)
- [Diagnóstico e correção](docs/troubleshooting.md)
- [Arquitetura e decisões](docs/architecture.md)
- [Evidências reais anonimizadas](evidence/README.md)
- [Comandos de validação](scripts/validate.sh)
- [Consulta de métricas](scripts/metrics.sh)
- [Preparação de servidor demonstrativo](scripts/user-data-example.sh)

## Estrutura

```text
architecture/   Diagramas SVG e fontes
docs/           Documentação técnica
evidence/       Transcrições anonimizadas e CSV
scripts/        Comandos reutilizáveis
README.md
.gitignore
```

## Limitações e segurança

Ambiente educacional temporário, não produção. O laboratório executado utilizou sub-redes públicas para o ASG, diferentemente do roteiro original (privadas), e nomes de recursos distintos. Não foi comprovado failover por indisponibilidade de uma AZ. O monitoramento detalhado foi habilitado nas instâncias em execução, não no Launch Template. A validação HTTP após o scale-in não foi fornecida. Nenhuma credencial, endereço público, ID de conta ou ARN real é publicado. As evidências são transcrições dos resultados fornecidos, não uma auditoria independente.

Para produção: sub-redes privadas, HTTPS, grupos de segurança separados, sistema e PHP suportados, IAM de privilégio mínimo e monitoramento consistente no modelo. Recursos AWS podem gerar custos.

**Autor:** Rodrigo Pereira Brizola — [GitHub](https://github.com/Rodrigobr01) | [LinkedIn](https://www.linkedin.com/in/rodrigobrizola/)
