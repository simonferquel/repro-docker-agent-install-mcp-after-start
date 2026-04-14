# repro-docker-agent-install-mcp-after-start

Minimal reproduction for the docker-agent issue where an MCP CLI tool installed
**after** the agent has started is not picked up — you have to restart the agent.

## What's in this repo

| Path | Description |
|---|---|
| `mcp-hello/` | Tiny MCP server in Go (stdio transport, single `hello` tool) |
| `build.sh` | Builds the `mcp-hello` binary into `./bin/` |
| `agent.yaml` | docker-agent config that references `mcp-hello` as an MCP toolset |

## Repro steps

### 1. Ensure the binary is **not** on PATH

```bash
rm -rf bin/          # clean any previous build
which mcp-hello      # should fail
```

### 2. Start the agent

```bash
docker agent run agent.yaml
```

### 3. Try to use the tool → **fails** (expected, binary doesn't exist yet)

> "Use the hello tool to greet me"

### 4. Build & install the binary (in another terminal)

```bash
./build.sh
export PATH="$PWD/bin:$PATH"
which mcp-hello      # should succeed now
```

### 5. Try again in the running agent → **still fails** (BUG 🐛)

> "Use the hello tool to greet me"

The agent cannot discover the newly-available `mcp-hello` binary.

### 6. Restart the agent → works (WORKAROUND)

```bash
# Ctrl-C the agent, then:
docker agent run agent.yaml
```

> "Use the hello tool to greet me"
>
> → "Hello, World! 👋 The mcp-hello server is alive and well."

## Testing the MCP server standalone

You can verify the server works by piping JSON-RPC messages directly:

```bash
./build.sh
echo '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{}}' | ./bin/mcp-hello
echo '{"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}}' | ./bin/mcp-hello
echo '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"hello","arguments":{"name":"Docker"}}}' | ./bin/mcp-hello
```
