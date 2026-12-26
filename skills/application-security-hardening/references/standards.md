# Standards the domains draw on

The domain references are a working distillation, not a copy of any standard. When a finding needs an authoritative citation, or the user asks for a mapping, use the sources below. Editions change: if you have web access, check the current edition before quoting a number or a list; if you do not, cite the edition named here and say it may have been superseded.

## Where each domain comes from

| Domain | Main sources |
|---|---|
| 1 Authentication and sessions | OWASP ASVS (Authentication, Session Management); NIST SP 800-63B; OWASP cheat sheets: Authentication, Password Storage, Session Management, Forgot Password, Multifactor Authentication |
| 2 Federation, tokens and API keys | RFC 9700 (OAuth 2.0 security best current practice); RFC 8725 (JSON Web Token best current practices); OWASP ASVS (Self-contained Tokens, OAuth and OIDC); OWASP SAML Security Cheat Sheet |
| 3 Access control and tenant isolation | OWASP Top 10 (Broken Access Control); OWASP API Security Top 10 (object, property and function level authorization); OWASP ASVS (Authorization); OWASP Authorization and Multi-Tenant Security cheat sheets |
| 4 Injection and untrusted input | OWASP Top 10 (Injection); OWASP ASVS (Encoding and Sanitization, Validation and Business Logic, File Handling); OWASP cheat sheets: Injection Prevention, Cross Site Scripting Prevention, File Upload, Deserialization, XML External Entity Prevention |
| 5 Outbound requests and integrations | OWASP Server-Side Request Forgery Prevention Cheat Sheet; OWASP API Security Top 10 (Server Side Request Forgery, Unsafe Consumption of APIs) |
| 6 Business logic and abuse | OWASP Top 10 (Insecure Design, Mishandling of Exceptional Conditions); OWASP API Security Top 10 (Unrestricted Resource Consumption, Unrestricted Access to Sensitive Business Flows); OWASP Web Security Testing Guide (Business Logic Testing) |
| 7 Web client and transport | OWASP ASVS (Web Frontend Security, Secure Communication); OWASP cheat sheets: Content Security Policy, HTTP Headers, Cross-Site Request Forgery Prevention, Transport Layer Security |
| 8 Secrets, cryptography and data | OWASP Top 10 (Cryptographic Failures); OWASP ASVS (Cryptography, Data Protection, Configuration); OWASP Secrets Management and Cryptographic Storage cheat sheets |
| 9 Supply chain and pipeline | OWASP Top 10 (Software Supply Chain Failures, Software or Data Integrity Failures); SLSA; OpenSSF Scorecard; OWASP cheat sheets: CI/CD Security, Software Supply Chain Security, and the ecosystem-specific ones |
| 10 Infrastructure and runtime | OWASP Top 10 (Security Misconfiguration); CIS Benchmarks for the platform in use; OWASP Docker Security and Kubernetes Security cheat sheets; the cloud provider's own security baseline |
| 11 Detection, response and recovery | OWASP Top 10 (Security Logging and Alerting Failures); OWASP ASVS (Security Logging and Error Handling); OWASP Logging Cheat Sheet; NIST SP 800-61 (incident response); RFC 9116 (`security.txt`) |
| 12 AI and LLM features | OWASP Top 10 for LLM Applications; OWASP Top 10 for Agentic Applications; NIST AI Risk Management Framework |

## Editions at the time of writing

| Standard | Edition | Where |
|---|---|---|
| OWASP Top 10 | 2025 | owasp.org/Top10 |
| OWASP API Security Top 10 | 2023 | owasp.org/API-Security |
| OWASP Application Security Verification Standard (ASVS) | 5.0 (2025) | owasp.org/www-project-application-security-verification-standard |
| OWASP Web Security Testing Guide | check current | owasp.org/www-project-web-security-testing-guide |
| OWASP Cheat Sheet Series | living | cheatsheetseries.owasp.org |
| OWASP Top 10 for LLM Applications | 2026 | genai.owasp.org |
| OWASP Top 10 for Agentic Applications | 2026 | genai.owasp.org |
| NIST SP 800-63B (digital identity, authentication) | Revision 4 (2025) | pages.nist.gov/800-63-4 |
| RFC 9700, OAuth 2.0 security best current practice | 2025 | rfc-editor.org/rfc/rfc9700 |
| RFC 8725, JSON Web Token best current practices | 2020 | rfc-editor.org/rfc/rfc8725 |
| CISA Known Exploited Vulnerabilities catalogue | living | cisa.gov/known-exploited-vulnerabilities-catalog |
| EPSS, Exploit Prediction Scoring System | living | first.org/epss |
| CWE, Common Weakness Enumeration | living | cwe.mitre.org |

## OWASP Top 10:2025, for mapping findings

A01 Broken Access Control (now includes server-side request forgery) - A02 Security Misconfiguration - A03 Software Supply Chain Failures - A04 Cryptographic Failures - A05 Injection - A06 Insecure Design - A07 Authentication Failures - A08 Software or Data Integrity Failures - A09 Security Logging and Alerting Failures - A10 Mishandling of Exceptional Conditions.

## OWASP API Security Top 10 2023, for mapping findings

API1 Broken Object Level Authorization - API2 Broken Authentication - API3 Broken Object Property Level Authorization - API4 Unrestricted Resource Consumption - API5 Broken Function Level Authorization - API6 Unrestricted Access to Sensitive Business Flows - API7 Server Side Request Forgery - API8 Security Misconfiguration - API9 Improper Inventory Management - API10 Unsafe Consumption of APIs.

## Using a standard as the yardstick

If the user wants the assessment measured against a specific standard (an ASVS level, a customer's security questionnaire, a regulatory control set), fetch or ask for that standard's requirement list and add a column to the findings register for the requirement id. Do not claim conformance: say which requirements were checked, which passed with evidence, which failed, and which were not checked. Certification is given by auditors, not by this skill.

## Tools

Use what the project already has. If nothing is present, these widely used open-source tools cover the baseline; name the option and let the user decide before adding anything to the project:

| Need | Examples |
|---|---|
| Dependency vulnerabilities | the package manager's own audit command, OSV-Scanner, Trivy, Grype |
| Secrets in code and history | Gitleaks, TruffleHog |
| Static analysis | Semgrep, CodeQL, the language's security linter |
| Container and infrastructure-as-code | Trivy, Checkov, Hadolint |
| CI workflow analysis | zizmor, actionlint |
| Dynamic testing of a test environment | OWASP ZAP, Nuclei |

A tool's output is a list of leads. Each lead becomes a finding only after the checks in `method-findings.md`.
