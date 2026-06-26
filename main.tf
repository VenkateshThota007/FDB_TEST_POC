terraform {
  required_version = ">= 1.8, < 2.0"

  required_providers {
    fabric = {
      source  = "microsoft/fabric"
      version = "~> 1.11"
    }
  }
}

provider "fabric" {
  tenant_id = var.tenant_id
}

variable "tenant_id" {
  description = "Microsoft Entra tenant ID used by the Fabric provider."
  type        = string
}

variable "capacity_id" {
  description = "Fabric capacity ID to assign to the workspace. Lakehouse creation requires a workspace on a supported Fabric capacity."
  type        = string
}

variable "workspace_name" {
  description = "Unique display name for the Fabric workspace."
  type        = string
}

variable "lakehouse_name" {
  description = "Display name for the Fabric lakehouse."
  type        = string
  default     = "FDB_TF_Lakehouse"
}

variable "notebook_name" {
  description = "Display name for the Fabric notebook."
  type        = string
  default     = "FDB_TF_Test_Notebook"
}

variable "spark_job_name" {
  description = "Display name for the Fabric Spark job definition."
  type        = string
  default     = "FDB_TF_Test_SparkJob"
}

variable "pipeline_name" {
  description = "Display name for the Fabric data pipeline."
  type        = string
  default     = "FDB_TF_Test_Pipeline"
}

variable "sample_sql_database_name" {
  description = "Display name for the sample SQL database artifact."
  type        = string
  default     = "FDB_TF_Sample_SQL_DB"
}

variable "enable_github_integration" {
  description = "Set to true to connect the Fabric workspace to GitHub."
  type        = bool
  default     = false
}

variable "github_owner" {
  description = "GitHub owner or organization name for workspace Git integration."
  type        = string
  default     = ""
}

variable "github_repo" {
  description = "GitHub repository name for workspace Git integration."
  type        = string
  default     = ""
}

variable "github_branch" {
  description = "Git branch to sync with the Fabric workspace."
  type        = string
  default     = "main"
}

variable "github_directory" {
  description = "Folder inside the Git repository that should be used for Fabric items."
  type        = string
  default     = "/fabric"
}

variable "github_connection_id" {
  description = "Configured connection ID for the GitHub integration."
  type        = string
  default     = ""
}

locals {
  github_enabled = var.enable_github_integration && length(trimspace(var.github_owner)) > 0 && length(trimspace(var.github_repo)) > 0 && length(trimspace(var.github_connection_id)) > 0
}

resource "fabric_workspace" "test" {
  display_name = var.workspace_name
  capacity_id  = var.capacity_id
}

resource "fabric_lakehouse" "test" {
  display_name = var.lakehouse_name
  workspace_id = fabric_workspace.test.id

  configuration = {
    enable_schemas = true
  }
}

resource "fabric_notebook" "test" {
  display_name = var.notebook_name
  workspace_id = fabric_workspace.test.id
  format       = "ipynb"

  definition = {
    "notebook-content.ipynb" = {
      source = "${path.module}/notebook/notebook-content.ipynb"
    }
  }
}

resource "fabric_spark_job_definition" "test" {
  display_name = var.spark_job_name
  workspace_id = fabric_workspace.test.id
  format       = "SparkJobDefinitionV1"

  definition = {
    "SparkJobDefinitionV1.json" = {
      source = "${path.module}/sparkjob/SparkJobDefinitionV1.json"
    }
  }
}

resource "fabric_data_pipeline" "test" {
  display_name = var.pipeline_name
  workspace_id = fabric_workspace.test.id
  format       = "Default"

  definition = {
    "pipeline-content.json" = {
      source = "${path.module}/pipeline/pipeline-content.json"
    }
  }
}

resource "fabric_sql_database" "sample" {
  display_name = var.sample_sql_database_name
  workspace_id = fabric_workspace.test.id
  description  = "Sample SQL database for the Fabric demo workspace."

  configuration = {
    creation_mode         = "New"
    backup_retention_days = 7
    collation             = "SQL_Latin1_General_CP1_CI_AS"
  }
}

resource "fabric_workspace_git" "github" {
  count = local.github_enabled ? 1 : 0

  workspace_id            = fabric_workspace.test.id
  initialization_strategy = "PreferWorkspace"

  git_provider_details = {
    git_provider_type = "GitHub"
    owner_name        = var.github_owner
    repository_name   = var.github_repo
    branch_name       = var.github_branch
    directory_name    = var.github_directory
  }

  git_credentials = {
    source        = "ConfiguredConnection"
    connection_id = var.github_connection_id
  }
}

output "workspace_id" {
  value = fabric_workspace.test.id
}

output "lakehouse_id" {
  value = fabric_lakehouse.test.id
}

output "notebook_id" {
  value = fabric_notebook.test.id
}

output "spark_job_definition_id" {
  value = fabric_spark_job_definition.test.id
}

output "data_pipeline_id" {
  value = fabric_data_pipeline.test.id
}

output "sql_database_id" {
  value = fabric_sql_database.sample.id
}

output "github_integration_enabled" {
  value = local.github_enabled
}