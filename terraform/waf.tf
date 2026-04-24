resource "aws_wafv2_web_acl" "waf" {
  name        = "chewbacca-waf"
  scope       = "REGIONAL"
  default_action {
    allow {}
  }

  rule {
    name     = "AWSCommonRules"
    priority = 1

    override_action {
      none {}
    }

    statement {
      managed_rule_group_statement {
        name        = "AWSManagedRulesCommonRuleSet"
        vendor_name = "AWS"
      }
    }

    visibility_config {
      cloudwatch_metrics_enabled = true
      metric_name                = "commonRules"
      sampled_requests_enabled   = true
    }
  }

  visibility_config {
    cloudwatch_metrics_enabled = true
    metric_name                = "waf"
    sampled_requests_enabled   = true
  }
}

# Attach WAF to API Gateway

# resource "aws_wafv2_web_acl_association" "api_assoc" {
#   resource_arn = aws_apigatewayv2_stage.prod.arn
#   web_acl_arn  = aws_wafv2_web_acl.waf.arn
# }

# resource "aws_wafv2_web_acl_association" "api_assoc" {
#   # Removed the "/" after the account ID
#   resource_arn = "arn:aws:apigateway:${data.aws_region.current.name}:${data.aws_caller_identity.current.account_id}:apis/${aws_apigatewayv2_api.api.id}/stages/${aws_apigatewayv2_stage.prod.id}"
  
#   web_acl_arn  = aws_wafv2_web_acl.waf.arn
# }



#because v1
resource "aws_wafv2_web_acl_association" "api_assoc" {
  resource_arn = "arn:aws:apigateway:${data.aws_region.current.region}::/restapis/${aws_api_gateway_rest_api.api.id}/stages/prod"
  web_acl_arn  = aws_wafv2_web_acl.waf.arn
}