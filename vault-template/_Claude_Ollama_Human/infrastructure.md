---
project: "_templates"
type: diagram
tags: [infrastructure]
---

# Infrastructure Diagram

```mermaid
graph TD
    User -->|Request| API[API Gateway]
    API -->|Process| Logic[Business Logic]
    Logic -->|Query| DB[(Database)]
    Logic -->|Cache| Redis[Redis Cache]

    style API fill:#f9f,stroke:#333,stroke-width:2px
    style DB fill:#bbf,stroke:#333,stroke-width:2px
```
