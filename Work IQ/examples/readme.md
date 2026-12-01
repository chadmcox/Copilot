# Work IQ MCP sample configs

Last verified: Tue Dec 1, 2026

Placeholders only. No tenant IDs, client IDs or secrets are stored in these files. Do not add them.

| File | Client | Where it goes | Status |
| --- | --- | --- | --- |
| [vscode-mcp.json](vscode-mcp.json) | GitHub Copilot in VS Code | `.vscode/mcp.json`, or **MCP: Open User Configuration** | Local stdio. Verify the `servers` format against current VS Code docs |
| [vscode-mcp-remote.json](vscode-mcp-remote.json) | GitHub Copilot in VS Code | Same file | **Verify.** Untested. Remote endpoint with OAuth discovery |
| [portable-mcp.json](portable-mcp.json) | Copilot CLI and other tools that read `mcpServers` | The client's MCP config file | The form shown on Microsoft's Work IQ CLI page. Verify the file path for your client |
| [claude-code.mcp.json](claude-code.mcp.json) | Claude Code | `.mcp.json` in the project root (or run `claude mcp add`) | Local stdio |
| [claude_desktop_config.json](claude_desktop_config.json) | Claude Desktop | macOS: `~/Library/Application Support/Claude/claude_desktop_config.json`. Windows: `%APPDATA%\Claude\claude_desktop_config.json` | Local stdio. Merge the `workiq` entry into an existing file |

See [GitHub Copilot setup](../mcp-github-copilot.md) and [Claude setup](../mcp-claude.md).
