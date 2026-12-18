# Design

Client → loopback 8080 → proxy → backend port 80 on a project bridge. Only the proxy publishes a port. Docker DNS maps service names to replaceable endpoints. A variable in proxy_pass triggers runtime resolution with a short cache lifetime. Nginx writes request status and upstream diagnostics to Docker logs.

Host Bash probes sample HTTP, Docker state and Linux resources. A local lock serializes state updates. Recovery is opt-in and restricted to stopped lab services. Raw captures remain outside Git. Native checks use disposable loopback processes and cannot validate Docker DNS or isolation.
