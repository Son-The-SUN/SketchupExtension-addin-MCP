# SketchUp Extension MCP bridge

See the [root README](../README.md) for installation, agent configuration, and the authoring workflow.

The Ruby extension in `sketchup_extension_mcp/` listens for length-prefixed JSON-RPC on SketchUp's UI thread. The Python server in `src/sketchup_mcp/` exposes the SketchUp tools over stdio. Its automatic connection targets port `9877`. The Ruby plugin has its own loader, module, and preference section. Ruby evaluation is off by default.

## Source

This copy is based on [Son-The-SUN/sketchup-mcp at d98c738](https://github.com/Son-The-SUN/sketchup-mcp/tree/d98c738d63fd0c769596480555e8e68822be3e34), which is based on [zinin/sketchup-mcp2](https://github.com/zinin/sketchup-mcp2). See [LICENSE](LICENSE) and [NOTICE](NOTICE) for attribution and terms. The Python package retains its upstream name and runs locally from this checkout.

## Verify bridge changes

From this folder:

```text
uv run --locked --extra dev pytest -q
gem install rubyzip
ruby test/run_all.rb
```

The upstream [Ruby API cookbook](docs/sketchup-ruby-cookbook.md) has examples for extension authors. The [smoke scripts](examples/) cover modeling operations on a disposable SketchUp model.
