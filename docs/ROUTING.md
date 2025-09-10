# Routing Guide

## Online

- Call `solveRoute({ stops, travelMode?, returnDirections? })`
- For optimized routes: `optimizeAndSolve({ stops, timeWindow?, constraints? })`

## Offline

- Requires network dataset in local packages.
- Use `solveOffline({ stops, localNetworkPath })` and subscribe to job events.
