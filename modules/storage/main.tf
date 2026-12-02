data "aws_caller_identity" "current" {}

locals {
  name_prefix = "${var.project_name}-${var.environment}"
  # Le nom d'un bucket S3 est unique dans le monde : on ajoute l'identifiant du compte.
  bucket_name = "${local.name_prefix}-storage-${data.aws_caller_identity.current.account_id}"
  bucket_arn  = "arn:aws:s3:::${local.bucket_name}"
  bucket_tags = merge(var.tags, { Name = local.bucket_name })
}

# ---------------------------------------------------------------------------
# Creation du bucket par la CLI AWS.
#
# La ressource aws_s3_bucket lit systematiquement la configuration Object Lock
# apres la creation. La politique (SCP) d'AWS Academy interdit cette lecture
# (s3:GetBucketObjectLockConfiguration) et fait echouer l'apply. Le bucket est
# donc cree et supprime par la CLI, puis configure par les ressources
# aws_s3_bucket_* ci-dessous. Meme methode que le bucket de l'etat Terraform
# (script de bootstrap).
# ---------------------------------------------------------------------------
resource "terraform_data" "bucket" {
  input = {
    name   = local.bucket_name
    region = var.aws_region
    force  = var.force_destroy
  }

  provisioner "local-exec" {
    interpreter = ["/bin/bash", "-c"]

    environment = {
      BUCKET = self.input.name
      REGION = self.input.region
      TAGS   = jsonencode({ TagSet = [for k, v in local.bucket_tags : { Key = k, Value = v }] })
    }

    command = <<-EOT
      set -e
      if ! aws s3api head-bucket --bucket "$BUCKET" 2>/dev/null; then
        if [ "$REGION" = "us-east-1" ]; then
          aws s3api create-bucket --bucket "$BUCKET" --region "$REGION"
        else
          aws s3api create-bucket --bucket "$BUCKET" --region "$REGION" --create-bucket-configuration LocationConstraint="$REGION"
        fi
      fi
      aws s3api put-bucket-tagging --bucket "$BUCKET" --tagging "$TAGS" || echo "WARN: tags du bucket refuses par la politique du compte"
    EOT
  }

  provisioner "local-exec" {
    when        = destroy
    interpreter = ["/bin/bash", "-c"]

    environment = {
      BUCKET = self.input.name
      FORCE  = tostring(self.input.force)
    }

    command = <<-EOT
      if [ "$FORCE" = "true" ]; then
        aws s3 rb "s3://$BUCKET" --force
      else
        aws s3 rb "s3://$BUCKET"
      fi
    EOT
  }
}

# Aucun acces public (section 8)
resource "aws_s3_bucket_public_access_block" "this" {
  bucket = local.bucket_name

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true

  depends_on = [terraform_data.bucket]
}

resource "aws_s3_bucket_ownership_controls" "this" {
  bucket = local.bucket_name

  rule {
    object_ownership = "BucketOwnerEnforced"
  }

  depends_on = [terraform_data.bucket]
}

resource "aws_s3_bucket_versioning" "this" {
  bucket = local.bucket_name

  versioning_configuration {
    status = "Enabled"
  }

  depends_on = [terraform_data.bucket]
}

# Chiffrement au repos (section 8)
resource "aws_s3_bucket_server_side_encryption_configuration" "this" {
  bucket = local.bucket_name

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }

  depends_on = [terraform_data.bucket]
}

# Cycle de vie : anciennes versions, journaux et envois incomplets
resource "aws_s3_bucket_lifecycle_configuration" "this" {
  bucket = local.bucket_name

  rule {
    id     = "expire-noncurrent-versions"
    status = "Enabled"

    filter {}

    noncurrent_version_expiration {
      noncurrent_days = var.noncurrent_version_expiration_days
    }

    abort_incomplete_multipart_upload {
      days_after_initiation = 7
    }
  }

  rule {
    id     = "expire-logs"
    status = "Enabled"

    filter {
      prefix = "logs/"
    }

    expiration {
      days = var.logs_expiration_days
    }
  }

  depends_on = [aws_s3_bucket_versioning.this]
}

# Refuse tout acces non chiffre en transit (HTTP)
data "aws_iam_policy_document" "tls_only" {
  statement {
    sid     = "DenyInsecureTransport"
    effect  = "Deny"
    actions = ["s3:*"]

    resources = [
      local.bucket_arn,
      "${local.bucket_arn}/*",
    ]

    principals {
      type        = "*"
      identifiers = ["*"]
    }

    condition {
      test     = "Bool"
      variable = "aws:SecureTransport"
      values   = ["false"]
    }
  }
}

resource "aws_s3_bucket_policy" "tls_only" {
  bucket = local.bucket_name
  policy = data.aws_iam_policy_document.tls_only.json

  depends_on = [aws_s3_bucket_public_access_block.this]
}
