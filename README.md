# ShopKart microservices learning project

An original demo storefront inspired by common online-shopping layouts. Not affiliated with Amazon.

## Services
- `storefront-service`: homepage on port 8080.
- `catalog-service`: product REST API on port 8081.
- One GitHub Actions workflow builds and tests both Maven modules.

## Requirements
Java 21 and Maven 3.9+.

## Build
From the repository root:
```bash
mvn clean verify
```

## Run locally
Terminal 1:
```bash
java -jar catalog-service/target/catalog-service-1.0.0.jar
```
Terminal 2:
```bash
java -jar storefront-service/target/storefront-service-1.0.0.jar
```
Open http://localhost:8080. API: http://localhost:8081/api/products.
Health checks: `/health` on storefront and `/api/products/health` on catalog.

Both services must run because the browser homepage fetches products directly from catalog port 8081.

## GitHub Actions
`.github/workflows/ci.yml` runs on pushes and pull requests to `main`, and manually from Actions > ShopKart CI > Run workflow. It builds/tests both modules and uploads both JARs as the `shopkart-jars` artifact.

## EC2 deployment (next stage)
Install Java 21, copy both JARs to EC2, start catalog on 8081 and storefront on 8080. For this demo the browser calls catalog directly, so both ports must be reachable from your test IP. Restrict inbound rules to your own IP while learning. Do not expose SSH to the whole internet. In production, put both services behind a reverse proxy/API gateway, use HTTPS, restrict CORS to the storefront origin, and keep the catalog private.

## Limitations
Product data is in memory; there is no database. Cart count is browser-only and resets on refresh. Images use external Unsplash URLs. The wildcard CORS policy is for this learning demo only, not production.
