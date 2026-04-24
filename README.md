# WAF Lab - Protecting API Gateway (ClickOps and Terraform)

## Overview

This project involves setting up a Web Application Firewall (WAF) for API Gateway to block malicious or suspicious requests before they reach Lambda. The WAF configuration was implemented using AWS Console for version 1 of the API, as AWS does not support WAF directly on API Gateway v2 (it requires attaching the WAF to an Application Load Balancer for v2).

## Proof of Concept

The solution was successfully implemented and tested as follows:

1. **Web ACL Creation**: 
   - Created a Web ACL with rules that block common attack patterns (SQL injection, bad headers, etc.) and rate limiting (100 requests per 5 minutes).
   - Configured the default action to "Allow," ensuring that only malicious requests are blocked.

2. **Tested API Gateway Integration**: 
   - The WAF was attached to the API Gateway, and tested with the following commands:
     - Normal request: 
       ```bash
       curl "$(terraform output -raw api_url)/python?name=Chewbacca"
       ```
     - Malicious input (expected 403 Forbidden):
       ```bash
       curl "$(terraform output -raw api_url)/python?name=<script>alert(1)</script>"
       ```

3. **Rate Limiting Test**:
   - Tested the rate-limiting rule by sending 150 requests:
     ```bash
     for i in {1..150}; do curl -s "$(terraform output -raw api_url)/python"; done
     ```
   - Expected behavior: After 100 requests within 5 minutes, requests beyond that threshold are blocked.

4. **Logs and Metrics**: 
   - Verified blocked and allowed request metrics from the WAF Overview page in AWS Console.

## Updates for API Version 2

The code was rewritten to use API Gateway version 1 since AWS API Gateway v2 does not support direct WAF attachment. For API v2, WAF must be attached to an Application Load Balancer (ALB).

## Key Learnings

- **Lambda Permissions**: Lambda permissions are required to invoke the Lambda function from API Gateway, ensuring secure execution.
- **Integration vs Route**: Integration defines how API Gateway connects to the backend (Lambda, for example), while routes define the endpoint paths.
- **WAF Position**: The WAF sits between the client and the API Gateway. It inspects incoming traffic and blocks malicious requests before they reach the API Gateway or Lambda.
- **Terraform vs ClickOps**: Terraform provides a more scalable and repeatable way of provisioning infrastructure as code. It is preferred over ClickOps for maintaining infrastructure consistency and versioning. As the saying goes, "If it’s not in code, it doesn’t exist."

## Conclusion

The WAF integration works as intended, blocking malicious traffic and rate-limiting requests. The implementation leverages Terraform for infrastructure management, proving that infrastructure can be declaratively rebuilt.

## Notes

- If using API Gateway v2, WAF must be attached to an ALB instead of the API Gateway.
- See the `proof.txt` for more detailed proof of the successful implementation and testing.
