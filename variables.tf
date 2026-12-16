variable "container_app_environment_dapr_components" {
  description = <<EOT
Map of container_app_environment_dapr_components, attributes below
Required:
    - component_type
    - container_app_environment_id
    - name
    - version
Optional:
    - ignore_errors
    - init_timeout
    - scopes
    - metadata (block):
        - name (required)
        - secret_name (optional)
        - value (optional)
    - secret (block):
        - identity (optional)
        - key_vault_secret_id (optional)
        - name (required)
        - value (optional)
    - timeouts (block):
        - create (optional)
        - delete (optional)
        - read (optional)
        - update (optional)
EOT

  type = map(object({
    component_type               = string
    container_app_environment_id = string
    name                         = string
    version                      = string
    ignore_errors                = optional(bool)
    init_timeout                 = optional(string)
    scopes                       = optional(list(string))
    metadata = optional(list(object({
      name        = string
      secret_name = optional(string)
      value       = optional(string)
    })))
    secret = optional(list(object({
      identity            = optional(string)
      key_vault_secret_id = optional(string)
      name                = string
      value               = optional(string)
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
      for k, v in var.container_app_environment_dapr_components : (
        can(regex("^(/[^/]+/[^/]+)+$", v.container_app_environment_id))
      )
    ])
    error_message = "must be a valid Azure resource ID"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environment_dapr_components : (
        length(v.component_type) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environment_dapr_components : (
        length(v.version) > 0
      )
    ])
    error_message = "must not be empty"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environment_dapr_components : (
        v.init_timeout == null || (can(regex("^[0-9]+[smh]$", v.init_timeout)))
      )
    ])
    error_message = "[from validate.InitTimeout: must match ^[0-9]+[smh]$]"
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environment_dapr_components : (
        v.secret == null || alltrue([for item in v.secret : (item.identity == null || ((can(regex("^(/[^/]+/[^/]+)+$", item.identity))) || (contains(["System"], item.identity))))])
      )
    ])
    error_message = "any of: must be a valid Azure resource ID; must be one of: \"System\""
  }
  validation {
    condition = alltrue([
      for k, v in var.container_app_environment_dapr_components : (
        v.metadata == null || alltrue([for item in v.metadata : (length(item.name) > 0)])
      )
    ])
    error_message = "must not be empty"
  }
  # Note: 7 additional provider-side validators are enforced at apply time but not mirrored as validation{} blocks here (bespoke or non-mechanically-translatable).
}

