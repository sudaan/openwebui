# IAM role assumed by the LiteLLM pod (namespace litellm, SA litellm) via EKS Pod Identity.
# Only invoke permissions; cross-region inference profiles need both the profile and
# the underlying foundation models in every region the profile routes to.

data "aws_caller_identity" "current" {}

data "aws_iam_policy_document" "bedrock_invoke" {
  statement {
    sid = "InvokeBedrock"
    actions = [
      "bedrock:InvokeModel",
      "bedrock:InvokeModelWithResponseStream",
    ]
    resources = [
      "arn:aws:bedrock:*::foundation-model/*",
      "arn:aws:bedrock:*:${data.aws_caller_identity.current.account_id}:inference-profile/*",
    ]
  }
}

resource "aws_iam_role" "litellm" {
  name               = "${var.name}-litellm-bedrock"
  assume_role_policy = data.aws_iam_policy_document.pod_identity_trust.json
}

resource "aws_iam_role_policy" "litellm_bedrock" {
  name   = "bedrock-invoke"
  role   = aws_iam_role.litellm.id
  policy = data.aws_iam_policy_document.bedrock_invoke.json
}

resource "aws_eks_pod_identity_association" "litellm" {
  cluster_name    = module.eks.cluster_name
  namespace       = "litellm"
  service_account = "litellm"
  role_arn        = aws_iam_role.litellm.arn
}
