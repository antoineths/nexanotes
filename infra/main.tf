# Infrastructure de NexaNotes sur AWS
terraform {
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "eu-west-3"
}

# ---------------------------------------------------------------------------
# Variables
# ---------------------------------------------------------------------------
variable "admin_cidr" {
  description = "CIDR autorise a se connecter en SSH (reseau d'administration)"
  type        = string
}

# ---------------------------------------------------------------------------
# Bucket des exports de notes
# ---------------------------------------------------------------------------
resource "aws_s3_bucket" "exports" {
  bucket = "nexanotes-exports"
  # Pas d'ACL public-read : l'acces public est supprime et bloque ci-dessous.
}

resource "aws_s3_bucket_public_access_block" "exports" {
  bucket = aws_s3_bucket.exports.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# Chiffrement KMS
resource "aws_kms_key" "exports" {
  description         = "Cle KMS du bucket exports NexaNotes"
  enable_key_rotation = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "exports" {
  bucket = aws_s3_bucket.exports.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm     = "aws:kms"
      kms_master_key_id = aws_kms_key.exports.arn
    }
  }
}

# Versioning
resource "aws_s3_bucket_versioning" "exports" {
  bucket = aws_s3_bucket.exports.id

  versioning_configuration {
    status = "Enabled"
  }
}

# Cycle de vie
resource "aws_s3_bucket_lifecycle_configuration" "exports" {
  bucket = aws_s3_bucket.exports.id

  rule {
    id     = "expiration-exports"
    status = "Enabled"

    filter {}

    expiration {
      days = 90
    }

    noncurrent_version_expiration {
      noncurrent_days = 30
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }
}

# ---------------------------------------------------------------------------
# Journalisation des acces (bucket de logs dedie)
# ---------------------------------------------------------------------------
resource "aws_s3_bucket" "logs" {
  bucket = "nexanotes-exports-logs"
}

resource "aws_s3_bucket_public_access_block" "logs" {
  bucket = aws_s3_bucket.logs.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_logging" "exports" {
  bucket        = aws_s3_bucket.exports.id
  target_bucket = aws_s3_bucket.logs.id
  target_prefix = "access-logs/"
}

# ---------------------------------------------------------------------------
# Groupe de securite de la machine d'administration
# ---------------------------------------------------------------------------
resource "aws_security_group" "admin" {
  name        = "nexanotes-admin"
  description = "Groupe de securite de la machine d'administration NexaNotes"

  ingress {
    description = "SSH depuis le reseau d'administration uniquement"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.admin_cidr]
  }

  egress {
    description = "Sortie HTTPS uniquement"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["10.0.0.0/24"]
  }
}