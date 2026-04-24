#API Gateway

# resource "aws_apigatewayv2_integration" "python" {
#   api_id           = aws_apigatewayv2_api.api.id
#   integration_type = "AWS_PROXY"
#   integration_uri  = aws_lambda_function.python.invoke_arn
# }

# resource "aws_apigatewayv2_integration" "node" {
#   api_id           = aws_apigatewayv2_api.api.id
#   integration_type = "AWS_PROXY"
#   integration_uri  = aws_lambda_function.node.invoke_arn
# }


# resource "aws_apigatewayv2_api" "api" {
#   name          = "Class7_Endpoint"
#   protocol_type = "HTTP"
#   description   = "My simple HTTP API for Lambda integrations"
  
#   # CORS Configuration (optional)
#   # cors_configuration {
#   #   allow_origins = ["*"]
#   #   allow_methods = ["GET", "POST", "DELETE", "PUT"]
#   #   allow_headers = ["Content-Type"]
#   #   max_age       = 3600
#   # }

#   # Tags (optional)
#   tags = {
#     Environment = "production"
#     Application = "Class7_Endpoint"
#   }
# }

# resource "aws_api_gateway_rest_api" "api" {
#   name        = "Class7_REST_Endpoint"
#   description = "My REST API for Lambda integrations"
  
#   endpoint_configuration {
#     types = ["REGIONAL"]
#   }
# }

# # Integrations

# resource "aws_apigatewayv2_integration" "python" {
#   api_id           = aws_apigatewayv2_api.api.id
#   integration_type = "AWS_PROXY"
#   integration_uri  = aws_lambda_function.python.invoke_arn
# }

# resource "aws_apigatewayv2_integration" "node" {
#   api_id           = aws_apigatewayv2_api.api.id
#   integration_type = "AWS_PROXY"
#   integration_uri  = aws_lambda_function.node.invoke_arn
# }

# # Routes

# resource "aws_apigatewayv2_route" "python" {
#   api_id    = aws_apigatewayv2_api.api.id
#   route_key = "GET /python"
#   target    = "integrations/${aws_apigatewayv2_integration.python.id}"
# }

# resource "aws_apigatewayv2_route" "node" {
#   api_id    = aws_apigatewayv2_api.api.id
#   route_key = "GET /node"
#   target    = "integrations/${aws_apigatewayv2_integration.node.id}"
# }

# #Stage

# resource "aws_apigatewayv2_stage" "prod" {
#   api_id      = aws_apigatewayv2_api.api.id
#   name        = "prod"
#   auto_deploy = true
# }


# # Permissions

# resource "aws_lambda_permission" "api_python" {
#   statement_id  = "AllowAPIGatewayInvokePython"
#   action        = "lambda:InvokeFunction"
#   function_name = aws_lambda_function.python.function_name
#   principal     = "apigateway.amazonaws.com"
# }

# resource "aws_lambda_permission" "api_node" {
#   statement_id  = "AllowAPIGatewayInvokeNode"
#   action        = "lambda:InvokeFunction"
#   function_name = aws_lambda_function.node.function_name
#   principal     = "apigateway.amazonaws.com"
# }



###V1 because V2 (nttp only) not supported by WAF
# API Gateway v1

resource "aws_api_gateway_rest_api" "api" {
  name        = "Class7_REST_Endpoint"
  description = "My REST API for Lambda integrations"
}

###### Python resource and method

resource "aws_api_gateway_resource" "python" {
  rest_api_id = aws_api_gateway_rest_api.api.id
  parent_id   = aws_api_gateway_rest_api.api.root_resource_id
  path_part   = "python"
}

resource "aws_api_gateway_method" "python_get" {
  rest_api_id   = aws_api_gateway_rest_api.api.id
  resource_id   = aws_api_gateway_resource.python.id
  http_method   = "GET"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "python" {
  rest_api_id             = aws_api_gateway_rest_api.api.id
  resource_id             = aws_api_gateway_resource.python.id
  http_method             = aws_api_gateway_method.python_get.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.python.invoke_arn
}





####### Node resource and method

resource "aws_api_gateway_resource" "node" {
  rest_api_id = aws_api_gateway_rest_api.api.id
  parent_id   = aws_api_gateway_rest_api.api.root_resource_id
  path_part   = "node"
}

resource "aws_api_gateway_method" "node_get" {
  rest_api_id   = aws_api_gateway_rest_api.api.id
  resource_id   = aws_api_gateway_resource.node.id
  http_method   = "GET"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "node" {
  rest_api_id             = aws_api_gateway_rest_api.api.id
  resource_id             = aws_api_gateway_resource.node.id
  http_method             = aws_api_gateway_method.node_get.http_method
  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.node.invoke_arn
}






####### Deployment

resource "aws_api_gateway_deployment" "prod_deployment" {
  rest_api_id = aws_api_gateway_rest_api.api.id
  depends_on  = [
    aws_api_gateway_integration.python,
    aws_api_gateway_integration.node
  ]
}

#### Stage Resource

resource "aws_api_gateway_stage" "prod" {
  stage_name    = "prod"
  rest_api_id   = aws_api_gateway_rest_api.api.id
  deployment_id = aws_api_gateway_deployment.prod_deployment.id
}

#### Lambda Permissions

resource "aws_lambda_permission" "api_python" {
  statement_id  = "AllowAPIGatewayInvokePython"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.python.function_name
  principal     = "apigateway.amazonaws.com"
}

resource "aws_lambda_permission" "api_node" {
  statement_id  = "AllowAPIGatewayInvokeNode"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.node.function_name
  principal     = "apigateway.amazonaws.com"
}