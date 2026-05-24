variable "security_group_name" {
  description = "Name of the AWS security group"
  type        = string
  default     = "my-security-group"
}

variable "ingress_rules" {
  description = "List of ingress rules"
  type        = list(any)
  default = [
    {
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    },
    {
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    },
  ]
}

variable "egress_rules" {
  description = "List of egress rules"
  type        = list(any)
  default = [
    {
      from_port   = 0
      to_port     = 65535
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    },
  ]
}