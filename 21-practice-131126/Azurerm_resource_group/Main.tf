terraform {
  required_providers {

    azurerm = {
      source  = "hashicorp/azurerm"
      version = "5.14.0"
    }

    aws = {
      source  = "hashicorp/aws"
      version = "6.73.0"
    }

    google = {
      source  = "hashicorp/google"
      version = "8.11.0"
    }

    github = {
      source  = "integrations/github"
      version = "6.13.0"
    }

    oci = {
      source  = "oracle/oci"
      version = "9.13.0"
    }

    alicloud = {
      source = "aliyun/alicloud"
    }

    digitalocean = {
      source = "digitalocean/digitalocean"
    }

    ibm = {
      source = "IBM-Cloud/ibm"
    }

    cloudflare = {
      source = "cloudflare/cloudflare"
    }

    vsphere = {
      source = "vmware/vsphere"
    }

    openstack = {
      source = "terraform-provider-openstack/openstack"
    }

    kubernetes = {
      source = "hashicorp/kubernetes"
    }

    helm = {
      source = "hashicorp/helm"
    }

    nutanix = {
      source = "nutanix/nutanix"
    }

    proxmox = {
      source = "Telmate/proxmox"
    }
  }
}

provider "azurerm" {
  features {}
}

provider "aws" {}

provider "google" {}

provider "github" {}

provider "oci" {}

provider "alicloud" {}

provider "digitalocean" {}

provider "ibm" {}

provider "cloudflare" {}

provider "vsphere" {}

provider "openstack" {}

provider "kubernetes" {}

provider "helm" {}

provider "nutanix" {}

provider "proxmox" {}