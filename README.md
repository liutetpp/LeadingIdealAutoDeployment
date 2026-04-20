# LeadingIdeal Azure Infrastructure — Terraform

## 架构概览

采用 **Hub-Spoke** 网络拓扑，部署五个业务系统：

| 系统 | 拼音缩写 | VNet CIDR |
|------|---------|-----------|
| 账户系统 | zh | 10.1.0.0/16 |
| OTA 系统 | ota | 10.2.0.0/16 |
| 娱乐媒体系统 | yl | 10.3.0.0/16 |
| 销售订单系统 | xsdd | 10.4.0.0/16 |
| 售后服务系统 | shfw | 10.5.0.0/16 |

Hub VNet：`10.0.0.0/16`（Germany West Central）

---

## 命名规则

```
{业务缩写}-{资源类型}-{编号}-{区域}
```

示例：
- VM：`zh-vm-001-gwc`
- LB：`zh-lb-001-gwc`
- VNet：`vnet-zh-001-gwc`
- PostgreSQL：`zh-pg-001-gwc`
- Storage：`stzhXXXgwcXXXXXX`（含随机后缀，满足全局唯一）

## 标签规则

每个资源必须包含：

```hcl
tags = {
  Region = "gwc"      # 区域缩写
  System = "zh"       # 业务系统拼音缩写
  ManagedBy   = "Terraform"
  Environment = "prod"
  Project     = "LeadingIdeal"
}
```

---

## 目录结构

```
LeadingIdealtf/
├── main.tf                   # 根模块，调用所有子模块
├── variables.tf              # 全局变量声明
├── outputs.tf                # 根模块输出
├── providers.tf              # Provider 配置
├── terraform.tfvars          # 变量值（不提交到代码仓库）
├── .gitignore
└── modules/
    ├── network/              # VNet + 子网 + NSG
    │   ├── main.tf
    │   ├── variables.tf
    │   ├── outputs.tf
    │   └── peering/          # VNet 对等连接
    │       ├── main.tf
    │       ├── variables.tf
    │       └── outputs.tf
    ├── identity/             # Managed Identity + Key Vault + AAD
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    ├── vm/                   # Linux VM + 可用性集
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    ├── load_balancer/        # Internal Standard LB
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    ├── app_gateway/          # Application Gateway v2 + WAF Policy
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    ├── postgresql/           # PostgreSQL Flexible Server
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    ├── storage/              # Storage Account
    │   ├── main.tf
    │   ├── variables.tf
    │   └── outputs.tf
    └── managed_disk/         # Premium Managed Disk
        ├── main.tf
        ├── variables.tf
        └── outputs.tf
```

---

## 部署步骤

### 1. 准备环境

```bash
# 登录 Azure
az login
az account set --subscription "<subscription-id>"

# 创建 Terraform 状态存储后端（首次）
az group create -n rg-tfstate-gwc -l germanywestcentral
az storage account create -n stleadingtfstate -g rg-tfstate-gwc \
  -l germanywestcentral --sku Standard_LRS
az storage container create -n tfstate \
  --account-name stleadingtfstate
```

### 2. 配置变量

复制并编辑变量文件：
```bash
cp terraform.tfvars.example terraform.tfvars
# 填入真实的 subscription_id、tenant_id 和密码
```

### 3. 初始化并部署

```bash
terraform init
terraform plan -out=main.tfplan
terraform apply main.tfplan
```

### 4. 销毁资源

```bash
terraform destroy
```

---

## 安全说明

- 所有密码通过 `terraform.tfvars`（已在 `.gitignore` 中排除）传入，不应提交到代码仓库
- 生产环境建议使用 Azure Key Vault 或环境变量 `TF_VAR_*` 传入敏感值
- WAF 策略已启用 OWASP 3.2 + BotManager 规则集（Prevention 模式）
- Storage Account 默认拒绝公网访问，仅允许 AzureServices bypass
- Key Vault 启用了 RBAC 授权模式和软删除保护

---

## 区域说明

| 缩写 | Azure 区域 | 描述 |
|------|-----------|------|
| gwc | germanywestcentral | 德国西部（主区域） |
| we | westeurope | 西欧（次区域/DR） |
