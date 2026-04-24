# output "api_url" {
#   value = aws_apigatewayv2_api.api.api_endpoint
# }

#v1
output "api_url" {
  value = "https://${aws_api_gateway_rest_api.api.id}.execute-api.${data.aws_region.current.region}.amazonaws.com/prod"
}