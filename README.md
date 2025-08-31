# IaC para Machine Learning na AWS (Terraform)

Este projeto demonstra como provisionar ambientes de **desenvolvimento**, **teste** e **produção** para aplicações de Machine Learning na AWS usando **Terraform**.

## 🚀 Recursos

- Criação de **buckets S3** para armazenamento de dados
- Provisionamento de instâncias E**C2** para **treinamento** e **inferência**
- Configuração de **variáveis** para **diferentes ambientes**

## Requisitos

- **Terraform** >= 1.5
- **AWS CLI configurado** (perfil com permissão administrativa para bootstrap)
- Conta **AWS** com **S3** e **DynamoDB** habilitados

## Visão geral

Três ambientes (**dev/test/prod**) com state remoto (**S3 + DynamoDB**), módulos reutilizáveis (**VPC, S3/ECR, IAM para SageMaker, Notebook SageMaker opcional**) e **pipeline GitHub Actions** com OIDC.

## Bootstrap do state remoto (uma vez por conta/region)

```bash
scripts/bootstrap_state.sh 
<aws_profile> <aws_region> 
<bucket_name> <dynamodb_table>
```

**Exemplo:**

```bash
scripts/bootstrap_state.sh 
default us-east-1 iac-ml-state-123456 tf-locks-ml
```

Anote os valores e preencha `envs/*/backend.hcl.`

## Inicialização por ambiente

```bash
cd envs/dev
terraform init -backend-config=backend.hcl
terraform plan -var-file=terraform.tfvars
terraform apply -var-file=terraform.tfvars
```

Repita para **test** e **prod**.

## Empacotar em .zip

`./scripts/package.sh`

# Gera iac-ml-aws.zip na raiz

## Limpeza

`terraform destroy -var-file=terraform.tfvars`
