# Fluxo de Caixa - Arquitetura híbrida no Azure

Migração de dois serviços que rodam em VMs on-premises (controle de lançamentos e consolidado diário) para o Azure, mantendo a integração híbrida por VPN.

## Serviços
| Serviço | Componentes | Responsabilidade |
|---|---|---|
| Controle de lançamentos | `lancamentos-api`, `outbox-relay` | Grava débito/crédito e o evento na mesma transação |
| Consolidado diário | `consolidado-worker`, `consolidado-api` | Atualiza o saldo a cada evento e responde consultas |

Fluxo: Application Gateway (WAF) → API Management (JWT do Entra ID) → AKS → PostgreSQL (VMs com Patroni) → Service Bus → consolidado → Azure Managed Redis.
Se o consolidado parar, os lançamentos continuam e os eventos ficam na fila. O Control-M faz o fechamento e a conciliação D-1.

## Resiliência (circuit breaker)
Aplicação prevista em ASP.NET Core com Polly / `Microsoft.Extensions.Http.Resilience`. Estados: CLOSED → OPEN → HALF-OPEN.
Abre com 50% de falhas (mínimo de 4 chamadas em 20 s) e permanece aberto por 15 s.
Ordem do pipeline: timeout total → retry → circuit breaker → timeout por tentativa.

| Dependência | Total / tentativa | Retry | Fallback |
|---|---|---|---|
| HTTP e Service Bus | 3 s / 1 s | 1 (150 ms) | Evento permanece no outbox |
| PostgreSQL | 3 s / 1 s | 1, somente leitura | Último saldo em cache, marcado como desatualizado |
| Redis (proposta) | 250 ms / 100 ms | 1 (20 ms) | Leitura no banco, máx. 20 simultâneas por pod |

No API Management, o backend abre com 50% de respostas 5xx em 20 s, por 15 s.
Parâmetros em `config/resilience.yaml`.

Regras: não repetir lançamento sem chave de idempotência; o fallback não confirma lançamento sem gravação nem apresenta saldo antigo como atual; alerta com circuito aberto por mais de 60 s.

### Exemplo para Redis (não compilado)
```csharp
// pacotes: Polly.Extensions, StackExchange.Redis
var falhas = new PredicateBuilder()
    .Handle<RedisConnectionException>()
    .Handle<RedisTimeoutException>()
    .Handle<TimeoutRejectedException>();

services.AddResiliencePipeline("redis", p => p
    .AddTimeout(TimeSpan.FromMilliseconds(250))
    .AddRetry(new RetryStrategyOptions {
        ShouldHandle = falhas, MaxRetryAttempts = 1, UseJitter = true,
        Delay = TimeSpan.FromMilliseconds(20), BackoffType = DelayBackoffType.Exponential })
    .AddCircuitBreaker(new CircuitBreakerStrategyOptions {
        ShouldHandle = falhas, FailureRatio = 0.5, MinimumThroughput = 4,
        SamplingDuration = TimeSpan.FromSeconds(20), BreakDuration = TimeSpan.FromSeconds(15) })
    .AddTimeout(TimeSpan.FromMilliseconds(100)));
```
Na chamada, use `.WaitAsync(cancellationToken)` para o timeout ter efeito e trate `BrokenCircuitException` com o fallback.

## Diagramas (`docs/diagramas`)
| Arquivo | Conteúdo |
|---|---|
| 1-Overview | Visão geral e fluxo por eventos |
| 2-IaaS | Hub-and-spoke, VMs de banco e balanceamento |
| 3-AKS | Componentes Kubernetes e circuit breaker |
| 4-Tabela | Inventário de recursos, funções e portas |
| 5-Custo | Custo mensal alinhado ao Terraform |
| 6-DevOps-CICD | Branches, pipelines e validação de resiliência |

## Custos (US$/mês, estimativa de dezembro/2026)
| DEV/QA | UAT | PROD | HUB | Total |
|---|---|---|---|---|
| 2.013 | 4.884 | 6.582 | 2.179 | **15.658** |

Com reserva de 1 ano nas VMs de PROD e HUB e desligamento das VMs/nós de DEV/QA e UAT fora do horário: cerca de **12.529**. O desligamento ainda não está automatizado no código.
Sem DR, ExpressRoute, DDoS, suporte, impostos e licenças. Confirmar no Azure Pricing Calculator para Brazil South.

## Terraform
```
terraform/
├── modules/   # um módulo por função; todos os recursos ficam aqui
├── stacks/
│   ├── hub/        # rede compartilhada, firewall, VPN, Bastion, DNS, ACR, runner
│   └── workload/   # spoke de cada ambiente
└── envs/      # hub, devqa, uat, prod (.tfvars) e comum.tfvars.example
```
As stacks só chamam módulos. A mesma stack `workload` atende devqa, uat e prod; as diferenças estão nos `.tfvars`.
Tags padrão (módulo `tags`): `projeto`, `ambiente`, `owner`, `cost-center`, `criticidade`, `classificacao-dados`, `gerenciado-por`. `extra_tags` acrescenta outras, sem sobrescrever as padrão.
PROD pode usar assinatura própria: defina `subscription_id`, `hub_subscription_id` e `enable_defender = true`.

## Branches
`feature/*` → `devqa` → `uat` → `prod`, sempre por Pull Request. `hotfix/*` sai de `prod` e volta para `uat` e `devqa`.
Configure a proteção das três branches e os Environments `devqa`, `uat` e `prod` (com aprovação em `prod`).

## Pré-requisitos (manuais)
1. Resource group, Storage Account e container `tfstate`.
2. Identidade do pipeline com credencial federada (OIDC) e permissão para criar recursos, atribuir papéis e registrar aplicações no Entra ID.
3. Certificado TLS em um Key Vault e identidade gerenciada do App Gateway com acesso a ele.
4. Endereço público e faixas do firewall on-premises, e chave da VPN.

## Implantação
O hub é aplicado primeiro, manualmente (o runner ainda não existe):

    cd terraform/stacks/hub
    terraform init -backend-config=resource_group_name=... -backend-config=storage_account_name=... -backend-config=container_name=tfstate -backend-config=key=hub.tfstate
    terraform apply -var-file=../../envs/hub.tfvars   # informar também as variáveis sem valor

Um ambiente:

    cd terraform/stacks/workload
    terraform init ... -backend-config=key=devqa.tfstate
    terraform apply -var-file=../../envs/devqa.tfvars -var-file=../../envs/comum.tfvars

Depois registre o runner na VM `vm-hub-runner` (Azure CLI, Git e unzip). No GitHub, crie os Environments `hub`, `devqa`, `uat`, `prod` (com aprovação) e `hub-plan`, `devqa-plan`, `uat-plan`, `prod-plan` (sem aprovação), e cadastre as variáveis usadas no workflow.
Após a primeira aplicação, defina `apim_public_network_access = false`.

### Gateway do AKS
- Troque `internal_domain` em `envs/hub.tfvars` por um domínio seu.
- Instale no gateway um certificado de autoridade pública para `<ambiente>.<internal_domain>`.
- O Service do gateway deve usar as anotações `azure-load-balancer-internal: "true"`, `azure-load-balancer-internal-subnet: "ilb"` e `azure-load-balancer-ipv4` com o valor da saída `aks_gateway_ip` (prefixo `service.beta.kubernetes.io/`).

## Testes do Terraform
    terraform -chdir=terraform/modules/tags test
    terraform -chdir=terraform/stacks/workload test -var-file=../../envs/prod.tfvars

Os testes usam provider simulado. O módulo AKS é substituído no teste do workload; ele passa apenas pelo `validate`.

## Testes de resiliência (homologação)
503 forçado abre o circuito; latência aciona timeout; removida a falha, HALF-OPEN leva a CLOSED; exclusão de pod e perda de zona não interrompem o serviço; sob carga, o HPA escala sem amplificar retries.

## Estado atual e pendências
Validado com `terraform validate` (Terraform 1.17.2, azurerm 5.16.0). **Ainda não houve `plan` nem `apply` em uma assinatura.**

- Código das aplicações (.NET) e pipeline de build/deploy.
- Ansible para PostgreSQL, Patroni, etcd e PgBouncer.
- Manifests Kubernetes (Gateway, HPA, KEDA, PDB, NetworkPolicy).
- Checkov roda sem bloquear o pipeline; há apontamentos a tratar ou justificar.
- Workflow ainda não executado no GitHub.
- Emissão do certificado do gateway do AKS.
- Região de DR, RTO e RPO.
- Zona redundante do APIM Standard v2.
- APIM Standard v2 também em devqa; Developer seria mais barato.
