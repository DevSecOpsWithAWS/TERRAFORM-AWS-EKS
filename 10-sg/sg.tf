module "mysql_sg" {
  source = "git::https://github.com/DevSecOpsWithAWS/aws-terraform-security-group-updated.git?ref=main"
  project_name = var.project_name
  environment  = var.environment
  sg_name      = "mysql"
  sg_description = "Security group for mysql"
  vpc_id       = data.aws_ssm_parameter.vpc_id.value
  common_tags  = var.common_tags
  sg_tags      = var.sg_tags
}


module "bastion_sg" {
  source = "git::https://github.com/DevSecOpsWithAWS/aws-terraform-security-group-updated.git?ref=main"
  project_name = var.project_name
  environment  = var.environment
  sg_name      = "Bastion"
  sg_description = "Security group for Bastion host"
  vpc_id       = data.aws_ssm_parameter.vpc_id.value
  common_tags  = var.common_tags
  sg_tags      = var.sg_tags
}

module "vpn_sg" {
  source = "git::https://github.com/DevSecOpsWithAWS/aws-terraform-security-group-updated.git?ref=main"
  project_name = var.project_name
  environment  = var.environment
  sg_name      = "VPN"
  sg_description = "Security group for VPN"
  vpc_id       = data.aws_ssm_parameter.vpc_id.value
  common_tags  = var.common_tags
  sg_tags      = var.sg_tags
}

module "eks_control_plane_sg" {
  source = "git::https://github.com/DevSecOpsWithAWS/aws-terraform-security-group-updated.git?ref=main"
  project_name = var.project_name
  environment  = var.environment
  sg_name      = "eks_control_plane"
  sg_description = "Security group for eks_control_plane"
  vpc_id       = data.aws_ssm_parameter.vpc_id.value
  common_tags  = var.common_tags
  sg_tags      = var.sg_tags
}
module "eks_node_sg" {
  source = "git::https://github.com/DevSecOpsWithAWS/aws-terraform-security-group-updated.git?ref=main"
  project_name = var.project_name
  environment  = var.environment
  sg_name      = "eks_node"
  sg_description = "Security group for eks node"
  vpc_id       = data.aws_ssm_parameter.vpc_id.value
  common_tags  = var.common_tags
  sg_tags      = var.sg_tags
}


module "alb_ingress_sg" {
  source = "git::https://github.com/DevSecOpsWithAWS/aws-terraform-security-group-updated.git?ref=main"
  project_name = var.project_name
  environment  = var.environment
  sg_name      = "app-alb"
  sg_description = "Security group for backend ALB"
  vpc_id       = data.aws_ssm_parameter.vpc_id.value
  common_tags  = var.common_tags
  sg_tags      = var.sg_tags
}

resource "aws_security_group_rule" "eks_control_plane_node" {
  type              = "ingress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1"
  source_security_group_id = module.eks_node_sg.sg_id
  security_group_id = module.eks_control_plane_sg.sg_id
}

resource "aws_security_group_rule" "eks_node_eks_control_plane_node" {
  type              = "ingress"
  from_port         = 0
  to_port           = 0
  protocol          = "-1" 
  source_security_group_id = module.eks_control_plane_sg.sg_id
  security_group_id = module.eks_node_sg.sg_id
}

resource "aws_security_group_rule" "node_alb_ingress" {
  type              = "ingress"
  from_port         = 30000
  to_port           = 32767
  protocol          = "tcp"
  source_security_group_id = module.alb_ingress_sg.sg_id
  security_group_id = module.eks_node_sg.sg_id
}

resource "aws_security_group_rule" "node_vpc" {
  type              = "ingress"
  from_port         = 0
  to_port           = 0
  protocol          = "tcp"
  cidr_blocks = ["10.0.0.0/16"]
  security_group_id = module.eks_node_sg.sg_id
}

resource "aws_security_group_rule" "node_bastion" {
  type              = "ingress"
  from_port         = 22
  to_port           = 22
  protocol          = "tcp"
  source_security_group_id = module.bastion_sg.sg_id
  security_group_id = module.eks_node_sg.sg_id
}

resource "aws_security_group_rule" "alb_ingress_bastion" {
  type              = "ingress"
  from_port         = 80
  to_port           = 80
  protocol          = "tcp"
  source_security_group_id = module.bastion_sg.sg_id
  security_group_id = module.alb_ingress_sg.sg_id
}

resource "aws_security_group_rule" "alb_ingress_bastion_https" {
  type              = "ingress"
  from_port         = 443
  to_port           = 443
  protocol          = "tcp"
  source_security_group_id = module.bastion_sg.sg_id
  security_group_id = module.alb_ingress_sg.sg_id
}

resource "aws_security_group_rule" "alb_ingress_public_https" {
  type              = "ingress"
  from_port         = 443
  to_port           = 443
  protocol          = "tcp"
  cidr_blocks = ["0.0.0.0/0"]
  security_group_id = module.alb_ingress_sg.sg_id
}

resource "aws_security_group_rule" "bastion_public" {
  type              = "ingress"
  from_port         = 22
  to_port           = 22
  protocol          = "tcp"
  cidr_blocks = ["0.0.0.0/0"]
  security_group_id = module.bastion_sg.sg_id
}


resource "aws_security_group_rule" "mysql_bastion" {
  type              = "ingress"
  from_port         = 3306
  to_port           = 3306
  protocol          = "tcp"
  source_security_group_id = module.bastion_sg.sg_id
  security_group_id = module.mysql_sg.sg_id
}

resource "aws_security_group_rule" "mysql_eks_node" {
  type              = "ingress"
  from_port         = 3306
  to_port           = 3306
  protocol          = "tcp"
  source_security_group_id = module.eks_node_sg.sg_id
  security_group_id = module.mysql_sg.sg_id
}

