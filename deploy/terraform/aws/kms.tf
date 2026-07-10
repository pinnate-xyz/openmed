resource "aws_kms_key" "ebs" {
  description             = "KMS key for OpenMed EBS model cache volumes"
  deletion_window_in_days = 7
  enable_key_rotation     = true
}

resource "aws_kms_alias" "ebs" {
  name          = "alias/openmed-ebs-${var.environment}"
  target_key_id = aws_kms_key.ebs.key_id
}
