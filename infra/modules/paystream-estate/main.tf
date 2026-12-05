# main.tf -- the Paystream estate, as a REUSABLE module: a VPC, a public subnet,
# a way out to the internet, a firewall, and the EC2 instance. This is the same
# estate you wrote flat in Week 15, but now every name and tag is built from
# var.env, so the identical code can make dev, staging or prod.
#
# NOTE: there is NO provider block here. A module inherits its provider (and its
# region) from the environment that calls it. Providers live in the root, not in
# modules -- that is a rule worth remembering.

# Look up the latest Ubuntu 22.04 image, so no AMI id is hard-coded per region.
data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical
  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
  }
}

# The VPC: a private network for this environment.
resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  tags = {
    Name    = "paystream-${var.env}"
    Project = "paystream"
    Env     = var.env
  }
}

# A public subnet inside that VPC.
resource "aws_subnet" "public" {
  vpc_id                  = aws_vpc.this.id
  cidr_block              = var.subnet_cidr
  map_public_ip_on_launch = true
  tags = {
    Name = "paystream-${var.env}-public"
    Env  = var.env
  }
}

# The VPC's door to the internet.
resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.this.id
  tags = {
    Name = "paystream-${var.env}-igw"
    Env  = var.env
  }
}

# Send all outbound traffic through the internet gateway...
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.this.id
  route {
    cidr_block = "0.0.0.0/0"
    gateway_id = aws_internet_gateway.gw.id
  }
  tags = {
    Name = "paystream-${var.env}-public-rt"
    Env  = var.env
  }
}

# ...and attach it to the public subnet.
resource "aws_route_table_association" "public" {
  subnet_id      = aws_subnet.public.id
  route_table_id = aws_route_table.public.id
}

# The firewall: SSH only from your IP, HTTP from anywhere.
resource "aws_security_group" "web" {
  name        = "paystream-${var.env}-web"
  description = "SSH from my ip, HTTP from anywhere (${var.env})"
  vpc_id      = aws_vpc.this.id

  ingress {
    description = "SSH"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.my_ip]
  }

  ingress {
    description = "HTTP"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "all outbound"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "paystream-${var.env}-web"
    Env  = var.env
  }
}

# The EC2 instance that runs Paystream in this environment.
resource "aws_instance" "paystream" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  key_name               = var.key_name
  subnet_id              = aws_subnet.public.id
  vpc_security_group_ids = [aws_security_group.web.id]

  tags = {
    Name    = "paystream-${var.env}"
    Project = "paystream"
    Env     = var.env
  }
}
