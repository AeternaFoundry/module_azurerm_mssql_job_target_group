variable "mssql_job_target_groups" {
  description = <<EOT
Map of mssql_job_target_groups, attributes below
Required:
    - job_agent_id
    - name
Optional:
    - job_target (block):
        - database_name (optional)
        - elastic_pool_name (optional)
        - job_credential_id (optional)
        - membership_type (optional)
        - server_name (required)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    job_agent_id = string
    name         = string
    job_target = optional(list(object({
      database_name     = optional(string)
      elastic_pool_name = optional(string)
      job_credential_id = optional(string)
      membership_type   = optional(string)
      server_name       = string
    })))
    timeouts = optional(object({
      create = optional(string)
      delete = optional(string)
      read   = optional(string)
      update = optional(string)
    }))
  }))
  validation {
    condition = alltrue([
      for k, v in var.mssql_job_target_groups : (
        length(v.name) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.mssql_job_target_groups : (
        v.job_target == null || alltrue([for item in v.job_target : (item.membership_type == null || (contains(["Exclude", "Include"], item.membership_type)))])
      )
    ])
    error_message = "must be one of: Exclude, Include"
  }
  # Note: 7 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

