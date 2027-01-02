#!/usr/bin/env bash
# Place one test order in the shop and print its trace ID, to see which version
# of checkout handled it.
#
#   export SHOP_URL=https://shop.lab.example.com         # your own shop
#   ./scripts/test-order.sh
#
# To reach a canary of checkout, go behind the Gateway, which drops this header:
#   kubectl -n otel-demo port-forward svc/frontend-proxy 8080:8080
#   SHOP_URL=http://localhost:8080 ./scripts/test-order.sh 'baggage: kpg.canary=true'
#
# Look up the trace in Grafana > Explore > Tempo (TraceQL tab, paste the ID)
# and open a span of the checkout service: service.version shows the release.
set -euo pipefail

: "${SHOP_URL:?is not set, e.g. export SHOP_URL=https://shop.lab.example.com}"
EXTRA_HEADER="${1:-}"

TRACE_ID="$(openssl rand -hex 16)"
USER_ID="test-$(openssl rand -hex 6)"

# Sends one JSON request that belongs to our trace; prints the HTTP status
post() {
  local path="$1" body="$2"
  local args=(-sS -o /dev/null -w '%{http_code}' --max-time 20
    -H 'Content-Type: application/json'
    -H "traceparent: 00-${TRACE_ID}-$(openssl rand -hex 8)-01")
  [[ -n "$EXTRA_HEADER" ]] && args+=(-H "$EXTRA_HEADER")
  curl "${args[@]}" -d "$body" "${SHOP_URL}${path}"
}

cart_status="$(post /api/cart "{\"userId\":\"${USER_ID}\",\"item\":{\"productId\":\"OLJCESPC7Z\",\"quantity\":1}}")"

# Card number and address are the upstream demo's test data
order_status="$(post /api/checkout "{
  \"userId\": \"${USER_ID}\",
  \"email\": \"larry_sergei@example.com\",
  \"userCurrency\": \"USD\",
  \"address\": {\"streetAddress\": \"1600 Amphitheatre Parkway\", \"zipCode\": \"94043\", \"city\": \"Mountain View\", \"state\": \"CA\", \"country\": \"United States\"},
  \"creditCard\": {\"creditCardNumber\": \"4432-8015-6152-0454\", \"creditCardExpirationMonth\": 1, \"creditCardExpirationYear\": 2039, \"creditCardCvv\": 672}
}")"

echo "header : ${EXTRA_HEADER:-(none)}"
echo "cart   : HTTP ${cart_status}"
echo "order  : HTTP ${order_status}"
echo "trace  : ${TRACE_ID}"
[[ "$cart_status" == 200 && "$order_status" == 200 ]]
