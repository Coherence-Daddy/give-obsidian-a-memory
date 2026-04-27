---
description: Local brain health (containers + vector count)
---

Report brain status. Run in parallel:

1. `docker ps --filter name=local-brain --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"`
2. `curl -s http://localhost:6333/collections/local_brain | python3 -c 'import sys,json; d=json.load(sys.stdin); print("vectors:", d["result"]["points_count"])'`
3. `curl -s http://localhost:8001/health || echo "embed: no /health endpoint"`

Summarize: containers up?, vector count, last index time (mtime of `/Users/exe/local-brain/qdrant_storage`).
