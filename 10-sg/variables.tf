variable "project_name" {
    default = "expense"
  
}

variable "environment" {
    default = "dev"
  
}

variable "common_tags" {
  type = map 
  default = {
    Project = "Expense"
    Environment = "Dev"
    Terraform = "true"
  }
  
}

variable "sg_tags"{
  type = map
  default = {
    Purpose = "Expense Application Security Groups"
    CreatedBy = "Terraform"
  }
}

