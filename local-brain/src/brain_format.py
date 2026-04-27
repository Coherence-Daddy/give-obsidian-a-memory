import sys
import json

def format_search_results(results, query):
    """Formats raw Qdrant search results into the user's preferred breathable style."""
    if not results:
        return "\n**No results found in the brain.**\n"

    output = ["\n**🧠 LOCAL BRAIN SYSTEM**\n"]
    output.append(f"Query: \"{query}\"\n")
    output.append("\n---\n")

    for i, res in enumerate(results):
        prefix = "✨ TOP MATCH" if i == 0 else f"🔹 MATCH {i+1}"

        output.append(f"**{prefix}**\n")
        output.append(f"Vault: [{res.get('vault', 'unknown').upper()}]\n")

        path = res.get('file_path', 'unknown')
        short_path = path.split('/')[-2:] if '/' in path else path
        output.append(f"Path: .../{'/'.join(short_path)}\n")
        output.append("\n")
        output.append(f"\"{res.get('content', 'No content')}\"\n")
        output.append("\n---\n")

    if len(results) > 1:
        output.append("\n**🔗 SEMANTIC CONNECTIONS**\n")
        for res in results[1:3]:
            path = res.get('file_path', 'unknown')
            filename = path.split('/')[-1]
            output.append(f"- {res.get('vault', 'unknown').capitalize()} → {filename}\n")
        output.append("\n---\n")

    return "".join(output)

def format_status(status_data):
    output = ["\n**🧠 LOCAL BRAIN STATUS**\n"]
    output.append("\n---\n")
    for key, value in status_data.items():
        output.append(f"**{key}**: {value}\n")
        output.append("\n")
    output.append("\n---\n")
    return "".join(output)

def format_sync(message):
    output = ["\n**🧠 LOCAL BRAIN SYNC**\n"]
    output.append("\n---\n")
    output.append(f"{message}\n")
    output.append("\n---\n")
    return "".join(output)

if __name__ == "__main__":
    if len(sys.argv) < 3:
        sys.exit(1)

    mode = sys.argv[1]
    try:
        # Handle JSON input more robustly
        data_str = sys.argv[2]
        data = json.loads(data_str)
    except json.JSONDecodeError:
        # Fallback for non-json simple messages (like sync)
        data = sys.argv[2]

    if mode == "search":
        query = sys.argv[3] if len(sys.argv) > 3 else "Unknown"
        print(format_search_results(data, query))
    elif mode == "status":
        print(format_status(data))
    elif mode == "sync":
        print(format_sync(data))
    else:
        print(data)
