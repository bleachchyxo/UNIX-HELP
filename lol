Disposable Email API — Project Progress Report

Report Date: December 5, 2026
Project: Disposable Email API
Repository: https://github.com/bleachchyxo/disposable-email-api
Production URL: https://disposable-email-api.bleachchyxo.workers.dev
Current Status: Deployed and operational, with Cloudflare rate limiting configured.

1. Project Overview

The Disposable Email API is a lightweight public API designed to identify disposable email addresses and domains.

The application checks submitted email addresses or standalone domains against a locally bundled dataset of known disposable email providers.

The API is implemented in TypeScript and deployed using Cloudflare Workers.

The project has progressed from initial dataset research and local development to a functioning production API connected to GitHub.

2. Technology Stack
Technology	Purpose
TypeScript	Application implementation
Node.js	Development environment
npm	Dependency management
Cloudflare Workers	API hosting
Wrangler	Cloudflare development and deployment
Git	Version control
GitHub	Source code repository
tsx	Running automated tests
Cloudflare Rate Limiting	Request rate limiting

Installed development dependencies include:

@types/node
tsx
TypeScript
Wrangler
3. Disposable Email Dataset

The project uses the open-source dataset:

https://github.com/disposable/disposable-email-domains

The dataset is stored locally at:

data/domains.txt

Dataset statistics:

Total entries: 109,191
Unique entries: 109,191
Approximate file size: 1.7 MB
Format: One domain per line.

The dataset was checked for duplicate entries using Node.js.

The upstream dataset uses the MIT license.

Its license notice was preserved in:

licenses/disposable-email-domains-MIT.txt

Dataset attribution is included in the project documentation.

The application currently uses a bundled snapshot of the dataset.

4. API Implementation

The main application files are:

src/index.ts
src/checker.ts

The disposable domain dataset is loaded into a JavaScript Set when the Worker starts.

This allows efficient membership checks without repeatedly parsing the dataset for each request.

4.1 Health Endpoint

Endpoint:

GET /health

Example response:

json
{
  "status": "ok"
}


This endpoint is used to verify that the production API is operational.

4.2 Email and Domain Checking

Endpoint:

POST /v1/check

The API accepts either an email address or a standalone domain.

Email request:

json
{
  "email": "test@mailinator.com"
}


Domain request:

json
{
  "domain": "mailinator.com"
}


Disposable response:

json
{
  "disposable": true,
  "domain": "mailinator.com"
}


Legitimate domain response:

json
{
  "disposable": false,
  "domain": "gmail.com"
}

4.3 Implemented Functionality

The application currently supports:

Disposable email detection.
Standalone domain detection.
Lowercase normalization.
Whitespace trimming.
Trailing DNS root dot normalization.
Basic domain syntax validation.
Disposable-domain lookup using a Set.
JSON responses.
CORS headers.
OPTIONS preflight handling.
HTTP method validation.
Unknown-route handling.
Invalid JSON rejection.
Request body size limits.
Streaming request body reading.
Content-Length validation.
HTTP 400 responses for invalid requests.
HTTP 413 responses for oversized requests.
HTTP 405 responses for unsupported methods.
HTTP 404 responses for unknown routes.

The maximum accepted request body size is 4,096 bytes.

5. Automated Testing

Automated tests are located in:

tests/checker.test.ts

The current test suite contains six tests.

Test	Result
Detects disposable email	Passed
Detects disposable domain	Passed
Accepts legitimate domain	Passed
Normalizes uppercase input	Passed
Rejects malformed email	Passed
Rejects empty input	Passed

Latest test results:

Total tests: 6
Passed: 6
Failed: 0
Skipped: 0

Commands used:

bash
npm test
npm run typecheck


Both commands completed successfully.

Additional local API testing was performed using Wrangler and curl.

6. Local Performance Benchmarking

A benchmark script was created:

scripts/worker-benchmark.ts

The project was tested using sequential and concurrent requests.

Initial sequential benchmark
Category	Average latency	Throughput
Disposable email	4.86 ms	206 req/s
Legitimate email	7.58 ms	132 req/s
Concurrent benchmark

Test configuration:

2,000 requests per category.
10 concurrent requests.

Results:

Category	Throughput	p50	p95	p99
Disposable email	592 req/s	15.150 ms	25.212 ms	39.891 ms
Legitimate email	603 req/s	15.236 ms	25.061 ms	31.344 ms

These measurements were collected during local development.

They are not production Cloudflare performance measurements.

7. Cloudflare Configuration

The application uses:

wrangler.jsonc

Current configuration:

json
{
  "$schema": "node_modules/wrangler/config-schema.json",
  "name": "disposable-email-api",
  "main": "src/index.ts",
  "compatibility_date": "2026-12-04",
  "ratelimits": [
    {
      "name": "API_RATE_LIMITER",
      "namespace_id": "1001",
      "simple": {
        "limit": 60,
        "period": 60
      }
    }
  ]
}


The Worker is configured with a Cloudflare native Rate Limiting binding.

Binding name:

API_RATE_LIMITER

Configured threshold:

60 requests.
60-second period.

The application accesses this binding through its TypeScript Env interface.

The rate limiter uses the CF-Connecting-IP request header as its client identifier.

Requests without an identifiable client IP receive HTTP 503.

Requests rejected by the rate limiter receive HTTP 429.

8. Rate Limiting Implementation

Rate limiting was added to src/index.ts.

The implementation:

Identifies the client using the Cloudflare connecting IP header.
Rejects requests when the IP cannot be identified.
Calls the Cloudflare rate limiter.
Returns HTTP 429 when the limiter reports that the request should be rejected.
Continues normal request processing when the limiter allows the request.

The rate limiter is applied to the /v1/check endpoint.

The /health endpoint is not rate limited by this implementation.

Important testing observation

The Cloudflare deployment log confirms that the binding is available in production.

However, a test sending up to 70 requests did not receive HTTP 429. All observed requests returned HTTP 200.

Cloudflare's native rate limiter is approximate and distributed rather than an exact global request counter.

Therefore, rate-limit enforcement has not yet been conclusively demonstrated through the production test.

The implementation and binding are deployed, but this particular behavior remains unverified.

9. GitHub Integration

Repository:

https://github.com/bleachchyxo/disposable-email-api

Main branch:

main

The project is connected to Cloudflare through GitHub integration.

Cloudflare automatically retrieves the repository and executes the configured Wrangler deployment command when a deployment is triggered.

Latest Git commit

Commit:

ae2ac65ace7d0e229682e418cce8ceceefddeeab

Commit message:

Add Cloudflare API rate limiting

The commit was successfully pushed to GitHub.

The push output confirmed:

text
9c20327..ae2ac65  main -> main


The repository was successfully updated.

10. Production Deployment

The production Worker is hosted on Cloudflare Workers.

Worker name:

disposable-email-api

Production URL:

https://disposable-email-api.bleachchyxo.workers.dev

Latest deployment details

Version ID:

a3b1e4ce-2de9-4603-af5d-d822eef538d3

Deployment date:

December 4, 2026

Worker startup time:

66 ms

Uploaded bundle:

Approximately 1.73 MB

Compressed upload:

Approximately 649 KB

The Cloudflare deployment log confirmed:

text
Your Worker has access to the following bindings:

env.API_RATE_LIMITER (60 requests/60s)

Uploaded disposable-email-api
Deployed disposable-email-api triggers

Success: Deploy command completed
Success! Build completed.


The deployment completed successfully.

The Cloudflare deployment history also confirmed that the latest version was receiving 100% of traffic when checked.

11. Production API Verification

The deployed API was independently tested using curl.

11.1 Health Endpoint

Request:

bash
curl -i https://disposable-email-api.bleachchyxo.workers.dev/health


Result:

HTTP 200

Response:

json
{
  "status": "ok"
}


Status: PASSED.

11.2 Disposable Email Detection

Request:

bash
curl -i -X POST \
https://disposable-email-api.bleachchyxo.workers.dev/v1/check \
-H "Content-Type: application/json" \
-d '{"email":"test@mailinator.com"}'


Result:

HTTP 200

Response:

json
{
  "disposable": true,
  "domain": "mailinator.com"
}


Status: PASSED.

11.3 Legitimate Email Detection

Request:

bash
curl -i -X POST \
https://disposable-email-api.bleachchyxo.workers.dev/v1/check \
-H "Content-Type: application/json" \
-d '{"email":"test@gmail.com"}'


Result:

HTTP 200

Response:

json
{
  "disposable": false,
  "domain": "gmail.com"
}


Status: PASSED.

11.4 Production Rate Limiting Test

A test was performed sending up to 70 consecutive requests to the production checking endpoint.

All observed requests returned HTTP 200.

No HTTP 429 response was observed.

The binding is confirmed in the deployment logs, but successful rate-limit enforcement has not been conclusively verified.

12. Current Project Structure

Relevant project files:

text
disposable-email-api/
│
├── data/
│   └── domains.txt
│
├── licenses/
│   └── disposable-email-domains-MIT.txt
│
├── research/
│   └── source-a-only.txt
│
├── scripts/
│   ├── benchmark.ts
│   ├── compare-sources.ts
│   ├── dataset-stats.ts
│   └── worker-benchmark.ts
│
├── src/
│   ├── assets.d.ts
│   ├── checker.ts
│   └── index.ts
│
├── tests/
│   └── checker.test.ts
│
├── .gitignore
├── package.json
├── package-lock.json
├── README.md
├── tsconfig.json
└── wrangler.jsonc

13. Verified Project Status
Component	Status
Disposable domain dataset	Completed
Dataset uniqueness verification	Completed
MIT license attribution	Completed
TypeScript checker	Implemented
Health endpoint	Working
Email checking endpoint	Working
Standalone domain checking	Implemented
Input normalization	Implemented
Request validation	Implemented
Request body size protection	Implemented
CORS handling	Implemented
Automated tests	6/6 passing
TypeScript typecheck	Passing
Local API testing	Successful
Local benchmarking	Completed
GitHub repository	Updated
GitHub integration	Connected
Cloudflare Worker deployment	Successful
Production health verification	Passed
Production disposable email verification	Passed
Production legitimate email verification	Passed
Cloudflare rate-limit binding	Deployed
Production rate-limit enforcement	Not conclusively verified
14. Current Production Information

Production API:

https://disposable-email-api.bleachchyxo.workers.dev

Health endpoint:

https://disposable-email-api.bleachchyxo.workers.dev/health

Checking endpoint:

POST https://disposable-email-api.bleachchyxo.workers.dev/v1/check

GitHub repository:

https://github.com/bleachchyxo/disposable-email-api

Latest commit:

ae2ac65

Latest Cloudflare version:

a3b1e4ce-2de9-4603-af5d-d822eef538d3

Final Summary

The Disposable Email API has been successfully implemented, committed to GitHub, connected to Cloudflare, and deployed to production.

The application uses a locally bundled dataset containing 109,191 unique disposable email domains.

The API supports health checks, email checking, standalone domain checking, input normalization, JSON responses, CORS, request validation, and request body size enforcement.

The initial automated test suite passes all six tests, TypeScript typechecking succeeds, and local benchmarks have been completed.

The production API has been independently verified:

The health endpoint returns HTTP 200.
Mailinator is correctly identified as disposable.
Gmail is correctly identified as non-disposable.

Cloudflare native rate limiting has also been implemented and deployed with a configured threshold of 60 requests per 60 seconds. Its binding is present in production, although the production enforcement test has not yet demonstrated an HTTP 429 response.

Overall status: A functioning, publicly accessible disposable email checking API is live on Cloudflare Workers, with its source code maintained in GitHub.

EOF


## Verify that the report was created

Run:

```bash
ls -lh PROJECT_PROGRESS_REPORT.md


To read it:

bash
less PROJECT_PROGRESS_REPORT.md


If less isn't installed, use:

bash
cat PROJECT_PROGRESS_REPORT.md


This report documents completed work and verified status only. It does not present future plans as accomplishments.
