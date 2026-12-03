locals {
  github_actions_integration_id = 15368
  deployment_automation_app_id  = 4527359

  super_admin_team = {
    id         = module.super_admins_team.id
    permission = "admin"
    bypass     = true
  }

  infrastructure_team_ids = {
    infra_iam_contributors = module.infra_iam_contributors_team.id
  }

  infrastructure_repositories = {
    infra-app-config = {
      required_check = "Terraform checks"
    }
    infra-aws-core = {
      required_check = "Terraform checks"
    }
    infra-dns = {
      required_check = "Terraform checks"
    }
    infra-gcp-core = {
      required_check = "Terraform checks"
    }
    infra-gh = {
      required_check = "Terraform checks"
    }
    infra-iam = {
      allow_auto_merge = false
      description      = "Manages SGF Devs human identities and access assignments."
      enable_ruleset   = false
      required_check   = "Terraform checks"
      visibility       = "private"
      additional_teams = [{
        key        = "infra_iam_contributors"
        permission = "push"
      }]
    }
    infra-k8s-apps = {
      required_check             = "checks / Kubernetes checks"
      review_exempt_integrations = [local.deployment_automation_app_id]
    }
    infra-vm-workloads = {
      required_check = "CI checks"
    }
  }
}

module "infrastructure_repository" {
  for_each = local.infrastructure_repositories

  source = "./modules/repository"

  name             = each.key
  description      = try(each.value.description, null)
  visibility       = try(each.value.visibility, "public")
  topics           = ["infra"]
  allow_auto_merge = try(each.value.allow_auto_merge, true)
  enable_ruleset   = try(each.value.enable_ruleset, true)
  required_checks = [{
    context        = each.value.required_check
    integration_id = local.github_actions_integration_id
  }]
  review_exempt_integrations = try(each.value.review_exempt_integrations, [])
  teams = concat(
    [
      {
        id         = module.infra_platform_admins_team.id
        permission = "admin"
        bypass     = true
      },
      {
        id         = module.infra_maintainers_team.id
        permission = "maintain"
      },
    ],
    [local.super_admin_team],
    [for team in try(each.value.additional_teams, []) : {
      id         = local.infrastructure_team_ids[team.key]
      permission = team.permission
    }],
  )
}

module "cms_methodconf_com_repository" {
  source = "./modules/repository"

  name        = "cms.methodconf.com"
  description = "MethodConf CMS"
  required_checks = [{
    context        = "CI checks"
    integration_id = local.github_actions_integration_id
  }]
  teams = concat(
    [{
      id         = module.methodconf_maintainers_team.id
      permission = "maintain"
    }],
    [local.super_admin_team],
  )
}

module "methodconf_com_repository" {
  source = "./modules/repository"

  name = "methodconf.com"
  required_checks = [{
    context        = "CI checks"
    integration_id = local.github_actions_integration_id
  }]
  teams = concat(
    [{
      id         = module.methodconf_maintainers_team.id
      permission = "maintain"
    }],
    [local.super_admin_team],
  )
}

module "sgf_dev_repository" {
  source = "./modules/repository"

  name   = "sgf.dev"
  topics = ["hacktoberfest"]
  required_checks = [{
    context        = "CI checks"
    integration_id = local.github_actions_integration_id
  }]
  teams = concat(
    [{
      id         = module.sgf_devs_website_maintainers_team.id
      permission = "maintain"
    }],
    [local.super_admin_team],
  )
}

module "hack4goodsgf_com_repository" {
  source = "./modules/repository"

  name        = "hack4goodsgf.com"
  description = "Custom WordPress image for hack4goodsgf.com"
  teams = concat(
    [{
      id         = module.hack4good_team.id
      permission = "push"
    }],
    [local.super_admin_team],
  )
}
