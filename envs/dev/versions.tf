terraform {
  required_version = ">= 1.5"

  backend "s3" {
    # Placeholders - real values come from backend config file
    bucket         = "placeholder"
    key            = "placeholder"
    region         = "placeholder"
    encrypt        = true
  }

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 6.0"
    }

    # kubernetes = {          
    #   source  = "hashicorp/kubernetes"
    #   version = "~> 2.0"
    # }

    # helm = {
    #   source  = "hashicorp/helm"
    #   version = "~> 2.0"
    # }

    # tls = {
    #   source  = "hashicorp/tls"
    #   version = "~> 4.0"
    # }
}
}