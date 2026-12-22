locals {
    common_tags = {
        environment = var.environment
        project = var.project
        terraform = "true"
    }

    all_tags = merge(local.common_tags, var.tags)
}