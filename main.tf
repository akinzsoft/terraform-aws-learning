resource "aws_s3_bucket" "my_first_bucket" {
  bucket = "${var.project_name}-bucket-2026"

  tags = {
    Name        = "My First Terraform Bucket"
    Environment = var.environment
    Project     = var.project_name
    ManagedBy   = "terraform"
    Owner       = "ayotunde"
  }
}

resource "aws_s3_bucket_versioning" "my_first_bucket" {
  bucket = aws_s3_bucket.my_first_bucket.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_public_access_block" "my_first_bucket" {
  bucket = aws_s3_bucket.my_first_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

resource "aws_s3_bucket_server_side_encryption_configuration" "my_first_bucket" {
  bucket = aws_s3_bucket.my_first_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
    bucket_key_enabled = true
  }
}

resource "aws_s3_bucket_lifecycle_configuration" "my_first_bucket" {
  bucket = aws_s3_bucket.my_first_bucket.id

  rule {
    id     = "manage-old-versions"
    status = "Enabled"

    filter {}

    transition {
      days          = 30
      storage_class = "STANDARD_IA"
    }

    transition {
      days          = 90
      storage_class = "GLACIER_IR"
    }

    noncurrent_version_expiration {
      noncurrent_days = 30
    }

    expiration {
      expired_object_delete_marker = true
    }
  }
}